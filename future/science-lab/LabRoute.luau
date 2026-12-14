-- Route along the same measured center lines that shelter planes from fog.
-- Every fork has two curved joins. A turn through the back of a join is illegal.
local Route={}
local Y=Vector3.yAxis
local V=Vector3.new
local CF=CFrame.new
local clamp=math.clamp
local function smooth(x)
    x=clamp(x,0,1)
    return x*x*(3-2*x)
end
local function path(a,b)
    local queue={{at=a,cost=0}}
    local seen={}
    while #queue>0 do
        local best=1
        for i,v in queue do if v.cost<queue[best].cost then best=i end end
        local s=table.remove(queue,best)
        if s.at==b then
            local nodes={}
            local t=s
            while t do
                table.insert(nodes,1,{p=t.at.p,d=t.cost})
                t=t.prev
            end
            local function heading(i,step)
                local j=i+step
                while math.abs(nodes[j].p.Y-30)>.01 do j+=step end
                local vec=nodes[j+step].p-nodes[j].p
                return vec.Unit*step
            end
            return {nodes=nodes,length=s.cost,down=heading(1,1),up=heading(#nodes,-1)}
        end
        for _,q in s.at.links do
            local delta=q.p-s.at.p
            if not seen[q] then seen[q]={} end
            if not seen[q][s.at] and (not s.prev or (s.at.p-s.prev.at.p):Dot(delta)>0) then
                seen[q][s.at]=true
                table.insert(queue,{at=q,cost=s.cost+delta.Magnitude,prev=s})
            end
        end
    end
    error("Disconnected habitat opening")
end

function Route.new(map)
    local graph,ports={},{}
    local function node(x,y,z)
        local k=Vector3.new(x,y,z)
        if not graph[k] then graph[k]={p=k,links={}} end
        return graph[k]
    end
    for _,r in map.runs do
        local a,b=node(r[1],r[2],r[3]),node(r[4],r[5],r[6])
        table.insert(a.links,b)
        table.insert(b.links,a)
    end
    for _,n in graph do
        if #n.links==1 then table.insert(ports,n) end
    end
    table.sort(ports,function(a,b)
        if a.p.Y~=b.p.Y then return a.p.Y<b.p.Y end
        if a.p.X~=b.p.X then return a.p.X<b.p.X end
        return a.p.Z<b.p.Z
    end)
    assert(#ports==6 and ports[6].p.Y>ports[5].p.Y)
    local paths={}
    for i,a in ports do
        paths[i]={}
        for j,b in ports do
            if i~=j then paths[i][j]=path(a,b) end
        end
    end
    return {ports=ports,paths=paths}
end

-- Three outings per eight-minute match. Each of the five mouths gets a visit.
-- Two outings also make a shorter stop. Avoid racing across opposite corners.
function Route.plan(network,epoch)
    local random=Random.new(math.floor(epoch*1000)%2147483647)
    local order={1,2,3,4,5}
    local paths=network.paths
    local function distance(i,j)
        return paths[6][i].length+paths[i][j].length+paths[j][6].length
    end
    local best,cost
    for _=1,32 do
        for n=5,2,-1 do
            local j=random:NextInteger(1,n)
            order[n],order[j]=order[j],order[n]
        end
        local total=math.max(distance(order[1],order[2]),distance(order[3],order[4]))
        if not cost or total<cost then best,cost=table.clone(order),total end
        if cost<7900 then break end
    end
    local single=random:NextInteger(1,3)
    local list={}
    local k=1
    for n=1,3 do
        local visits=n==single and {best[5]} or {best[k],best[k+1]}
        if n~=single then k+=2 end
        local short=random:NextInteger(1,2)
        local total=#visits==1 and paths[6][visits[1]].length*2 or distance(visits[1],visits[2])
        local speed=total/(120-3-60-(#visits==2 and 9 or 0))
        local start=(n-1)*150
        local function add(mode,duration,index,leg)
            local finish=start+duration
            table.insert(list,{mode=mode,start=start,finish=finish,index=index,leg=leg,seed=random:NextNumber(-3,3)})
            start=finish
        end
        add("Rest",30,6)
        add("Dive",1.5,6,paths[6][visits[1]])
        local last=6
        for i,mouth in visits do
            local leg=paths[last][mouth]
            add("Crawl",leg.length/speed,mouth,leg)
            add("Watch",#visits==2 and i==short and 9 or 60,mouth,leg)
            last=mouth
        end
        local home=paths[last][6]
        add("Crawl",home.length/speed,6,home)
        add("Return",1.5,6,home)
    end
    table.insert(list,{mode="Rest",start=450,finish=math.huge,index=6})
    return list
end

local function sample(leg,d)
    local nodes=leg.nodes
    local i,j=1,#nodes
    while i+1<j do
        local m=math.floor((i+j)/2)
        if nodes[m].d<=d then i=m else j=m end
    end
    return nodes[i].p:Lerp(nodes[j].p,clamp((d-nodes[i].d)/(nodes[j].d-nodes[i].d),0,1))
end
function Route.walk(leg,d)
    local pos=sample(leg,d)
    local dir=(sample(leg,d+13)-sample(leg,d-13)).Unit
    local flat=V(dir.X,0,dir.Z)
    local heading=flat.Magnitude>.001 and flat.Unit or (d<leg.length/2 and leg.down or leg.up)
    local up=heading:Cross(Y):Cross(dir).Unit
    local foot=(1-math.abs(dir.Y))*12.6
    local center=pos-up*foot
    return CFrame.lookAt(center,center+dir,up)
end

local function bed(home,t,blend)
    local h=home+V(43,9.4,15)
    local yaw=.064*math.sin(t*.89)
    return CFrame.lookAt(h,h+V(-1,0,-.38))*CFrame.Angles(.03*math.sin(t*3.7)*(blend or 1),yaw*(blend or 1),0)
end
local function doorstep(leg,entering,u)
    local endPose=Route.walk(leg,entering and 0 or leg.length)
    local high=endPose.Position+Y*17
    local rest=bed(endPose.Position,0)
    local near=CFrame.lookAt(high,high+V(-1,0,-.34)*(entering and 1 or -1))
    if u<.59 then
        local walk=smooth(u/.59)
        local turn=entering and rest or rest*CFrame.Angles(0,math.pi*smooth(u/.43),0)
        return turn:Lerp(near,walk)+Y*(.68*math.sin(18*u))
    end
    return near:Lerp(endPose,smooth((u-.59)/.41))
end

function Route.pose(net,plan,time,pause)
    local s=plan[#plan]
    for _,part in plan do if time<part.finish then s=part break end end
    local t=time-s.start
    local length=s.finish-s.start
    local home=net.ports[6].p
    if s.mode=="Rest" then
        return bed(home,t,math.min(1,(length-t)*2)),s,0
    elseif s.mode=="Dive" or s.mode=="Return" then
        local entering=s.mode=="Dive"
        return doorstep(s.leg,entering,entering and t/length or 1-t/length),s,t*37
    elseif s.mode=="Watch" then
        -- Settle astride the far side, facing across the opening. Keep a fixed
        -- rail frame so breathing and head turns cannot drag the toes sideways.
        local pos=net.ports[s.index].p
        local yaw=math.atan2(pos.X,pos.Z)+.18*math.sin(s.seed)
        local rail=CF(pos)*CFrame.Angles(0,yaw,0)
        local watch=rail*CF(0,13.75,23.2)*CFrame.Angles(.45,0,0)
        if t<.8 or length-t<.8 then
            local out=net.paths[s.index][6]
            local shaft=t<.8 and Route.walk(s.leg,s.leg.length) or Route.walk(out,0)
            local u=smooth(math.min(t,length-t)/.8)
            return shaft:Lerp(watch,u)+Y*(9*math.sin(math.pi*u)),s,0,nil,rail
        end
        return watch,s,0,nil,rail
    end
    if pause and pause.start==s.start and time>=pause.at then
        t=pause.elapsed+math.max(0,time-pause.resume)*(length-pause.elapsed)/(s.finish-pause.resume)
    end
    local ease=math.min(.82,length*.15)
    local u=t<ease and t*t/(2*ease) or t>length-ease and length-ease-(length-t)^2/(2*ease) or t-ease/2
    local d=s.leg.length*u/(length-ease)
    return Route.walk(s.leg,d),s,d,t
end
return Route
