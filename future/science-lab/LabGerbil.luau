-- One class pet. Both sides play the route on the shared match clock.
-- Only the server chooses a fixed intercept and decides whether a plane crossed it.
local Run=game:GetService("RunService")
local Http=game:GetService("HttpService")
local Route=require(script.Parent.LabRoute)
local Lines=require(script.Parent.Lines)
Lines.ways.labGerbil={"{v} got snatched by the class gerbil"}
local Pet={}
local V,CF,Y=Vector3.new,CFrame.new,Vector3.yAxis
local clamp=math.clamp
local REACT,END,RELEASE,RECOVER=.46,.61,.97,1.32
local TRIGGER,REACH,GRIP=48,27,13
local arena,network,active,ray
local function smooth(t)
    t=clamp(t,0,1)
    return t*t*(3-2*t)
end
local function values(v) return {v.X,v.Y,v.Z} end
local function vec(a) return V(a[1],a[2],a[3]) end
local function sync()
    local epoch=arena:GetAttribute("LabStart") or 0
    if not active or active.epoch~=epoch then
        active={epoch=epoch,plan=Route.plan(network,epoch)}
    end
    return active
end
local function position(state,t)
    return Route.pose(network,state.plan,t,state.move and state.move.pause)
end
local function publish(state)
    arena:SetAttribute("GerbilMove",Http:JSONEncode(state.move))
end

-- A short lead commits the animal to a place, never to the pilot's later position.
function Pet.aim(center,pos,velocity,tube)
    local delta=pos-center
    if delta.Magnitude>TRIGGER then return end
    if velocity.Magnitude>1 then
        local v=velocity.Unit
        delta+=v*clamp(-delta:Dot(v),0,32)
    end
    if tube then
        delta=V(delta.X,math.max(-3,delta.Y),delta.Z)
    else
        delta=V(delta.X,math.max(6,delta.Y),delta.Z)
    end
    if delta.Magnitude<.001 then return center end
    return center+delta.Unit*math.min(REACH,delta.Magnitude)
end

-- Only the part of the plane path inside the actual closing-paw window counts.
function Pet.catch(a,b,t0,t1,goal)
    if t1<REACT or t0>END or t1<=t0 or (b-a).Magnitude>100 then return false end
    local u=clamp((REACT-t0)/(t1-t0),0,1)
    local v=clamp((END-t0)/(t1-t0),0,1)
    local d=b-a
    local f=clamp((goal-a):Dot(d)/math.max(.0001,d:Dot(d)),u,v)
    return (a+d*f-goal).Magnitude<=GRIP
end
local function clear(a,b)
    return not workspace:Raycast(a,b-a,ray)
end
function Pet.step(flight,p,dt,state,inTube,now)
    if not network or state~="FLYING" or flight.safe or p.held or p.practice or p.drill or p.pin or p.gentle or dt<=0 then
        p.petPrevious=nil
        return false
    end
    local data=sync()
    local t=now-data.epoch
    if data.epoch==0 or t<0 then return false end
    local pos=p.body.Position
    local last=p.petPrevious or pos
    p.petPrevious=pos
    if pos.Y>218 then return false end
    local motion=data.move
    inTube=inTube and pos.Y<network.ports[1].p.Y
    if motion and t-motion.at<2.3 then
        local age=t-motion.at
        if data.target~=p.model or motion.caught or inTube~=motion.tube then return false end
        if Pet.catch(last,pos,age-dt,age,vec(motion.goal)) and clear(vec(motion.origin),pos) then
            local lost=flight:damage(p,p.model:GetAttribute("Health"),"collision",false,{kind="labGerbil"})
            if lost>0 then
                motion.caught=values(pos)
                motion.closed=age
                data.target=nil
                publish(data)
                return true
            end
        end
        return false
    end
    local cf,s,_,elapsed=position(data,t)
    local tube=s.mode=="Crawl"
    if tube then
        -- No blind grabs through the roof, around a vertical elbow or at a fork wall.
        if not inTube or cf.Y>21 or math.abs(cf.LookVector.Y)>.16 or s.finish-t<4 then return false end
    elseif s.mode~="Watch" or inTube or t-s.start<.85 or s.finish-t<2.2 then
        return false
    end
    if (pos-cf.Position).Magnitude>TRIGGER or flight:protected(p,now) then return false end
    if not clear(cf.Position,pos) then return false end
    local goal=Pet.aim(cf.Position,pos,p.body.AssemblyLinearVelocity,tube)
    if not goal or not clear(cf.Position,goal) then return false end
    data.move={at=t,epoch=data.epoch,origin=values(cf.Position),goal=values(goal),tube=tube}
    if tube then
        -- Freeze only this leg, then recover the delay before the next stop.
        data.move.pause={start=s.start,at=t,elapsed=elapsed,resume=t+RECOVER}
    end
    data.target=p.model
    publish(data)
    return false
end

local function animate()
    local moveBody=require(script.Parent.LabMotion).new(script.Parent:WaitForChild("LabHamster"))
    local function receive()
        local raw=arena:GetAttribute("GerbilMove")
        local data=sync()
        local move=raw and Http:JSONDecode(raw)
        data.move=move and data.epoch==move.epoch and move or nil
    end
    arena:GetAttributeChangedSignal("GerbilMove"):Connect(receive)
    arena:GetAttributeChangedSignal("LabStart"):Connect(receive)
    receive()
    Run.PreSimulation:Connect(function()
        local state=sync()
        local now=workspace:GetServerTimeNow()
        local t=state.epoch>0 and now-state.epoch or 0
        local pose,seg,travel=position(state,t)
        local motion=state.move
        local age=motion and t-motion.at or math.huge
        local swat
        if age>=0 and age<RECOVER then
            local origin,goal=vec(motion.origin),vec(motion.goal)
            local target=motion.caught and vec(motion.caught) or goal
            local v=goal-origin
            local dir=V(v.X,0,v.Z)
            if dir.Magnitude<.1 then dir=Vector3.xAxis end
            local face=CFrame.lookAt(origin,origin+dir.Unit)
            local reach=smooth((age-.24)/(REACT-.24))
            local press=smooth((age-(motion.closed or .51))/.22)
            local h=target.Y-origin.Y
            local spring=motion.tube and 0 or 3.2*math.sin(math.pi*clamp((age-.24)/.64,0,1))
            local rise=motion.tube and .29 or 1.10
            local length=(target-origin):Dot(dir.Unit)
            local extend=clamp(length-14,-12,13)
            local tilt=clamp(math.atan2(h,15)+.46,.12,1.28)
            local lean=face*CF(0,1,2)*CFrame.Angles(rise,0,0)
            local lunge=face*CF(0,clamp(h-6+spring,0,17),-extend)*CFrame.Angles(tilt,0,0)
            swat={frame=lean:Lerp(lunge,reach),flat=face.Rotation,target=target,grip=press,
                weight=smooth(age/.24)*(1-smooth((age-RELEASE)/(RECOVER-RELEASE))),
                reach=reach,pitch=-.63*rise*(1-reach)-.72*tilt*reach}
        end
        moveBody(pose,now,seg,travel,t,swat)
    end)
end
function Pet.start(room)
    arena=room
    local raw=room:WaitForChild("Dry ice"):WaitForChild("Airways")
    network=Route.new(Http:JSONDecode(raw.Value))
    if Run:IsClient() then
        task.spawn(animate)
    else
        ray=RaycastParams.new()
        ray.FilterType=Enum.RaycastFilterType.Include
        ray.FilterDescendantsInstances={room}
        ray.RespectCanCollide=true
    end
end
return Pet
