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
local REACT,END,RELEASE,RECOVER=.39,.54,.92,1.27
local TRIGGER,REACH,GRIP=52,27,13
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
        if Run:IsServer() and arena:GetAttribute("GerbilMood") then arena:SetAttribute("GerbilMood",nil) end
        active={epoch=epoch,plan=Route.plan(network,epoch)}
    end
    return active
end
local function position(state,t)
    return Route.pose(network,state.plan,t,state.move and state.move.pause)
end
function Pet.where(now)
    if not network then return end
    local state=sync()
    return position(state,math.max(0,now-state.epoch)).Position
end
local function publish(state)
    arena:SetAttribute("GerbilMove",Http:JSONEncode(state.move))
end

-- A short lead commits the animal to a place, never to the pilot's later position.
function Pet.aim(center,pos,velocity,tube)
    local delta=pos-center
    if delta.Magnitude>TRIGGER then return end
    if velocity.Magnitude>1 then
        -- Meet cruising planes at closure. Cap anticipation so a fast pass
        -- can outrun the paws and a turn can still beat the committed guess.
        if delta:Dot(velocity)>0 and delta.Magnitude>GRIP then return end
        delta+=velocity.Unit*math.min(39,velocity.Magnitude*REACT)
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
            if lost>0 and p.model:GetAttribute("State")=="DESTROYED" and flight.onMilestone then
                flight.onMilestone(p,"gerbilCaught")
            end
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

local function gesture(motion,t)
    local age=motion and t-motion.at or math.huge
    if age<0 or age>=RECOVER then return end
    local origin,goal=vec(motion.origin),vec(motion.goal)
    local target=motion.caught and vec(motion.caught) or goal
    local v=goal-origin
    local dir=V(v.X,0,v.Z)
    if dir.Magnitude<.1 then dir=Vector3.xAxis end
    local face=CFrame.lookAt(origin,origin+dir.Unit)
    local reach=smooth((age-.17)/(REACT-.17))
    local press=smooth((age-(motion.closed or REACT+.05))/.22)
    local h=target.Y-origin.Y
    local spring=motion.tube and 0 or 2.6*math.sin(math.pi*clamp((age-.17)/.6,0,1))
    local rise=motion.tube and .29 or .76
    local length=(target-origin):Dot(dir.Unit)
    local extend=clamp(length-14,-9,13)
    local tilt=clamp(math.atan2(h,15)+.46,.12,1.18)
    local lean=face*CF(0,1,1)*CFrame.Angles(rise,0,0)
    local lunge=face*CF(0,clamp(h-6+spring,0,17),-extend)*CFrame.Angles(tilt,0,0)
    return {frame=lean:Lerp(lunge,reach),flat=face.Rotation,target=target,grip=press,
        weight=smooth(age/.17)*(1-smooth((age-RELEASE)/(RECOVER-RELEASE))),
        reach=reach,pitch=-.63*rise*(1-reach)-.72*tilt*reach}
end

-- Cosmetic only. Test the part of a paper shot's path visible before its
-- first impact. The cage has a clear plane barrier across the wire gaps.
function Pet.react(a,d,r,now,obstacle,planeFraction)
    if not network or a.Y>260+d.Magnitude or d.Magnitude<.001 then return false end
    local data=sync()
    local t=now-data.epoch
    if data.epoch==0 or t<0 then return false end
    if data.sampleAt~=now then
        local cf,s=position(data,t)
        local swat=gesture(data.move,t)
        if swat then cf=cf:Lerp(swat.frame,swat.weight) end
        data.sampleAt=now
        data.face=cf:PointToWorldSpace(V(0,4,-11))
        data.back=cf:PointToWorldSpace(V(0,0,4))
        data.rest=s.mode=="Rest"
    end
    local part=obstacle and obstacle.Instance
    local cage=data.rest and part and part.Name=="Wall" and part.Parent==arena:FindFirstChild("Habitat") and not planeFraction
    if (a-data.back).Magnitude>d.Magnitude+(cage and 190 or 32)+r then return false end
    local cap=math.min(planeFraction or 1,1)
    if obstacle then
        if cage then
            -- A knock on the invisible wall may startle the pet behind it.
            -- No gameplay impact can travel through that wall.
            cap=(obstacle.Distance+158)/d.Magnitude
            local start=obstacle.Position+d.Unit*2
            local block=workspace:Raycast(start,d.Unit*156,ray)
            if block then cap=(obstacle.Distance+2+block.Distance)/d.Magnitude end
        else
            cap=math.min(cap,obstacle.Distance/d.Magnitude)
        end
    end
    local function near(c,radius)
        local along=clamp((c-a):Dot(d)/d:Dot(d),0,cap)
        return (a+d*along-c).Magnitude<=radius+r
    end
    if not near(data.face,10.6) and not near(data.back,10.4) then return false end
    local since=t-(data.lastHit or -10)
    data.lastHit=t
    if since>2.6 then data.count=0 end
    data.count=math.min(3,(data.count or 0)+1)
    if t>=(data.nextFlinch or 0) or (data.count>=2 and not data.angry) then
        data.angry=data.count>=2
        data.nextFlinch=t+(data.angry and 1.14 or .65)
        data.side=-(data.side or 1)
        arena:SetAttribute("GerbilMood",V(t,data.count,data.side))
    end
    return true
end

local function animate()
    local moveBody=require(script.Parent.LabMotion).new(script.Parent:WaitForChild("LabHamster"))
    local function receive()
        local raw=arena:GetAttribute("GerbilMove")
        local data=sync()
        local move=raw and Http:JSONDecode(raw)
        data.move=move and data.epoch==move.epoch and move or nil
        if data.move and workspace:GetServerTimeNow()-data.epoch-move.at<.3 then
            require(script.Parent.LabSound).play("labScuff",vec(move.origin),420,.7)
        end
    end
    arena:GetAttributeChangedSignal("GerbilMove"):Connect(receive)
    arena:GetAttributeChangedSignal("LabStart"):Connect(receive)
    receive()
    Run.PreSimulation:Connect(function()
        local state=sync()
        local now=workspace:GetServerTimeNow()
        local t=state.epoch>0 and now-state.epoch or 0
        local pose,seg,travel,_,rail=position(state,t)
        moveBody(pose,now,seg,travel,t,gesture(state.move,t),rail,arena:GetAttribute("GerbilMood"))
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
