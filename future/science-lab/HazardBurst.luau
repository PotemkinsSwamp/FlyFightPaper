-- ThreeMaps only. The server consumes the original hazard and owns all six
-- contacts. Clients reconstruct the short arcs from a single burst message.
local Run=game:GetService("RunService")
local Root=game.ReplicatedStorage.FlyFightPaper
local Pose=require(script.Parent.GiantPose)
local Rules=require(Root.Shared.CombatRules)
local Lab=require(Root.Shared.LabEvents)
local Burst={}
local COUNT,POWER=6,276
local GRAVITY=Vector3.new(0,-106,0)
local LIFE=1.14
local function point(p,t)
    return p.origin+p.speed*t+GRAVITY*(.5*t*t)
end

-- Earliest contact along two simultaneous moves, including initial overlap.
local function cross(origin,travel,radius)
    local c=origin:Dot(origin)-radius*radius
    if c<=0 then return 0 end
    local a,b=travel:Dot(travel),origin:Dot(travel)
    if a<1e-8 or b>=0 then return end
    local disc=b*b-a*c
    if disc<0 then return end
    local u=(-b-math.sqrt(disc))/a
    if u<=1 then return u end
end

-- The time interval is clipped to the actual flight of the moving object.
-- A wall, plane or paper sign nearer than the object wins.
function Burst.trace(shot,delta,now,limit,ball,stones,first,last,vent,gravity)
    local best,which,center,velocity,index
    local dt=now-(shot.travelAt or shot.born)
    if dt<=0 then return end
    local function consider(item,i,at,origin,speed,g,r)
        local lo=math.max(0,1-(now-at)/dt)
        local hi=math.min(1,1-(now-at-item.life)/dt,limit)
        if hi<lo then return end
        local t=now-at-(1-lo)*dt
        local span=dt*(hi-lo)
        -- Meteors ease through the crest. Convert both endpoints to the
        -- same clock as the visible rock, never the snowman's throws.
        local q,step=t,span
        if i then
            q=Lab.arcTime(item,t)
            step=Lab.arcTime(item,t+span)-q
        end
        local start=origin+speed*q+g*(.5*q*q)
        local move=(speed+g*(q+.5*step))*step
        local f=cross(shot.position+delta*lo-start,delta*(hi-lo)-move,shot.radius+r)
        if not f then return end
        local u=lo+f*(hi-lo)
        if u>=limit or (best and u>=best) then return end
        best,which,index=u,item,i
        local phase,rate=t+span*f,1
        if i then phase,rate=Lab.arcTime(item,phase) end
        center=origin+speed*phase+g*(.5*phase*phase)
        velocity=(speed+g*phase)*rate
    end
    if ball then
        consider(ball,nil,ball.at,ball.origin,ball.velocity,-Vector3.yAxis*Pose.gravity,Pose.ballRadius)
    elseif stones then
        -- Rapid fire can leave many pellets in flight together. Cache each
        -- rock's endpoint once per server step, then reject distant paths.
        local middle=shot.position+delta*.5
        local reach=delta.Magnitude*.5+shot.radius
        for i=first,last do
            local s=stones[i]
            if not s or not s.life or s.hit or now<s.birth or now-dt>=s.birth+s.life then continue end
            if s.checkedAt~=now then
                local q=Lab.arcTime(s,math.min(now-s.birth,s.life))
                s.endpoint=vent+s.speed*q+gravity*(.5*q*q)
                -- Upper bound over the entire arc, even during a slow frame.
                s.maxSpeed=s.maxSpeed or math.max(s.speed.Magnitude,
                    (s.speed+gravity*Lab.arcTime(s,s.life)).Magnitude)
                s.checkedAt=now
            end
            local radius=12*s.scale
            if (s.endpoint-middle).Magnitude<=reach+radius+s.maxSpeed*dt then
                consider(s,i,s.birth,vent,s.speed,gravity,radius)
            end
        end
    end
    if best then
        return {item=which,index=index,pos=center,speed=velocity,u=best,at=now-dt*(1-best),
            contact=shot.position+delta*best}
    end
end

-- Paperclips keep their normal path and range, including targets behind
-- the hazard. Exclude them before comparing any weather contact distances.
local function passesThrough(shot)
    return shot.weapon.id=="paperclip"
end

function Burst.find(combat,shot,delta,now,limit)
    if passesThrough(shot) or not combat.enabled or combat.flight.safe then return end
    local flight=combat.flight
    local owner=flight.byId[shot.owner]
    if not owner or owner.practice or owner.life~=shot.life then return end
    local room=workspace:GetAttribute("ActiveRoom")
    if room=="Snow" then
        local s=flight.giant
        if s and s.ball and s.epoch==Root:GetAttribute("SnowRound") then
            return Burst.trace(shot,delta,now,limit,s.ball)
        end
    elseif room=="Lab" then
        return Burst.trace(shot,delta,now,limit,nil,Lab.airborne(now,now-(shot.travelAt or shot.born)))
    end
end

function Burst.new(combat)
    local remote=Instance.new("RemoteEvent")
    remote.Name="WeatherPieces"
    remote.Parent=Root
    local walls=RaycastParams.new()
    walls.FilterType=Enum.RaycastFilterType.Include
    walls.RespectCanCollide=true
    walls.FilterDescendantsInstances={combat.flight.room}
    local ray=RaycastParams.new()
    ray.FilterType=Enum.RaycastFilterType.Include
    local overlap=OverlapParams.new()
    overlap.FilterType=Enum.RaycastFilterType.Include
    overlap.MaxParts=1
    return {pieces={},walls=walls,ray=ray,overlap=overlap,remote=remote,random=Random.new(),serial=0}
end

local function epoch(snow)
    return if snow then Root:GetAttribute("SnowRound") else workspace.Arena:GetAttribute("LabStart")
end

-- A true return consumes the shot, even when the object is still airborne.
-- Each new throw and rock has a fresh server table. No client damage reports.
function Burst.split(combat,shot,hit)
    local state,flight=combat.weather,combat.flight
    local snow=not hit.index
    local round=epoch(snow)
    local item=hit.item
    if passesThrough(shot) or not round or item.hit or flight.safe or not combat.enabled then return false end
    local giant=flight.giant
    if snow and (not giant or giant.ball~=item or giant.epoch~=round) then return false end
    local amount=Rules.shotDamage(shot.weapon,(hit.contact-shot.origin).Magnitude)
    local damage=(item.chipDamage or 0)+amount
    -- One Stubby Crayon hit, even if its damage is retuned later.
    local threshold=flight.catalog:get("crayon").damage
    if damage<threshold-1e-6 then
        item.chipDamage=damage
        state.remote:FireAllClients(-1,hit.contact,hit.at,snow,nil,round)
        return true
    end
    if snow then
        giant.ball=nil
        giant.rig.model:SetAttribute("PondBall",nil)
    elseif not Lab.shatter(hit.index,hit.item,hit.at) then return false end
    local pilot=flight.byId[shot.owner]
    if pilot and flight.onMilestone and pilot.life==shot.life then
        flight.onMilestone(pilot,snow and "snowBroken" or "rocksBroken")
    end
    local rng=state.random
    local drift=hit.speed*.32
    -- Three opposed pairs, tilted afresh for each impact. Nothing homes.
    local axes=CFrame.fromOrientation(rng:NextNumber(-1.4,1.4),rng:NextNumber(-3,3),rng:NextNumber(-3,3))
    local speeds={}
    for _,axis in {axes.RightVector,axes.UpVector,axes.LookVector} do
        local scatter=axis*rng:NextNumber(91,132)
        table.insert(speeds,drift+scatter)
        table.insert(speeds,drift-scatter)
    end
    state.serial+=1
    local id=state.serial
    for i,speed in speeds do
        table.insert(state.pieces,{id=id,i=i,snow=snow,round=round,at=hit.at,age=0,
            origin=hit.pos,speed=speed,radius=snow and 3.1 or 3.6,owner=flight.byId[shot.owner],weapon=shot.weapon.id})
    end
    state.remote:FireAllClients(id,hit.pos,hit.at,snow,speeds,round)
    return true
end

local function contact(state,p,a,b,r,prev)
    local root=p.body.CFrame
    local last=prev or root
    if (last.Position-root.Position).Magnitude>100 then last=root end
    local d=b-a
    local reach=(p.model:GetAttribute("ContactSize") or p.body.Size).Magnitude*.5+r
    if (root.Position-a).Magnitude>reach+d.Magnitude+(root.Position-last.Position).Magnitude then return end
    local parts={p.model:FindFirstChild("Colliders") or p.body}
    state.ray.FilterDescendantsInstances=parts
    state.overlap.FilterDescendantsInstances=parts
    local from=root:PointToWorldSpace(last:PointToObjectSpace(a))
    -- Spherecasts omit initial overlaps. Check the real parts at the start.
    if not state.probe then
        local probe=Instance.new("Part")
        probe.Name="Weather contact"
        probe.Shape=Enum.PartType.Ball
        probe.Anchored=true
        probe.Transparency=1
        probe.CanCollide,probe.CanTouch,probe.CanQuery=false,false,false
        probe.Parent=workspace
        state.probe=probe
    end
    state.probe.Size=Vector3.one*(2*r)
    state.probe.Position=from
    if #workspace:GetPartsInPart(state.probe,state.overlap)>0 then return 0 end
    local path=b-from
    if path.Magnitude<.001 or path.Magnitude>1000 then return end
    local result=workspace:Spherecast(from,r,path,state.ray)
    if result then return result.Distance/path.Magnitude end
end

local function advance(combat,piece,now)
    local state,flight=combat.weather,combat.flight
    local owner=piece.owner
    if piece.round~=epoch(piece.snow) or flight.byId[owner.id]~=owner then
        state.remote:FireAllClients(piece.id,piece.i)
        return true
    end
    local age=math.min(now-piece.at,LIFE)
    if age<=piece.age then return false end
    local a,b=point(piece,piece.age),point(piece,age)
    local d=b-a
    local wall=d.Magnitude>.001 and workspace:Spherecast(a,piece.radius,d,state.walls)
    local limit=wall and wall.Distance/d.Magnitude or 1.001
    if piece.snow and math.abs(b.Z)>=491 then
        limit=math.min(limit,math.clamp((491-math.abs(a.Z))/math.max(.001,math.abs(d.Z)),0,1))
    end
    local victim
    for _,p in pairs(flight.pilots) do
        if p.held or p.pin or p.drill or p.lessonPlayer or p.practice or p.gentle
            or p.model:GetAttribute("State")~="FLYING" or flight:protected(p,now)
            or (p~=owner and not combat:enemy(owner,p)) then continue end
        local u=contact(state,p,a,b,piece.radius,state.previous[p])
        if u and u<limit and (piece.snow or not Lab.sheltered(p.body.Position)) then
            victim,limit=p,u
        end
    end
    piece.age=age
    if limit<=1 then
        local pos=a+d*limit
        if victim then
            local reason=piece.snow and "snowPiece" or "rockPiece"
            if victim==owner then
                flight:damage(victim,POWER/COUNT,"collision",false,{kind=reason})
            else
                combat:hit(owner,victim,POWER/COUNT,now,pos,piece.weapon,false,false,reason)
            end
        end
        state.remote:FireAllClients(piece.id,piece.i,pos)
        return true
    end
    return age>=LIFE
end

function Burst.step(combat,now)
    local s=combat.weather
    if not combat.enabled or combat.flight.safe then
        if #s.pieces>0 then table.clear(s.pieces) s.remote:FireAllClients(0) end
        s.previous=nil
        return
    end
    if #s.pieces==0 then s.previous=nil return end
    s.previous=s.previous or {}
    for i=#s.pieces,1,-1 do
        if advance(combat,s.pieces[i],now) then table.remove(s.pieces,i) end
    end
    table.clear(s.previous)
    for _,p in pairs(combat.flight.pilots) do
        if p.model:GetAttribute("State")=="FLYING" then s.previous[p]=p.body.CFrame end
    end
end

-- Local art. Reuse the actual clinker and the same packed snow as the giant.
-- The little sparks and powder never enter the contact test.
local function fragment(snow,pos)
    local model,core
    if snow then
        core=Instance.new("Part")
        core.Name="Snow chunk"
        core.Shape=Enum.PartType.Ball
        core.Size=Vector3.one*6.2
        core.Material=Enum.Material.Snow
        core.Color=Color3.fromRGB(236,248,255)
        core.Anchored=true
        core.CanCollide,core.CanQuery,core.CanTouch=false,false,false
        model=core
    else
        local kit=workspace.Arena:FindFirstChild("Eruption kit")
        if not kit then return end
        model=kit:Clone()
        model.Name="Clinker fragment"
        core=model.Core
        model.PrimaryPart=core
        model:ScaleTo(7.2/23)
        for _,v in model:GetDescendants() do
            if v:IsA("BasePart") then
                v.Transparency=0
                v.CanCollide,v.CanQuery,v.CanTouch=false,false,false
                v.Anchored=true
            end
        end
    end
    local particles=Instance.new("ParticleEmitter")
    particles.Texture=if snow then "rbxasset://textures/particles/SquareParticle.png"
        else "rbxasset://textures/particles/sparkles_main.dds"
    particles.Color=if snow then ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(140,209,255))
        else ColorSequence.new(Color3.fromRGB(255,228,67),Color3.fromRGB(255,65,6))
    particles.Size=NumberSequence.new(snow and 2.6 or 3.3,0)
    particles.Speed=NumberRange.new(6,27)
    particles.Rotation=NumberRange.new(0,360)
    particles.SpreadAngle=Vector2.new(175,175)
    particles.Lifetime=NumberRange.new(.1,.24)
    particles.Transparency=NumberSequence.new(.03,1)
    particles.LightEmission=snow and .14 or .8
    particles.Rate=38
    particles.Parent=core
    model:PivotTo(CFrame.new(pos))
    model.Parent=workspace
    particles:Emit(9)
    return model
end

-- A small, brief impact cue. The six dangerous pieces only appear on break.
local function chip(pos,snow)
    local camera=workspace.CurrentCamera
    if not camera or (camera.CFrame.Position-pos).Magnitude>900 then return end
    local host=Instance.new("Attachment")
    host.Name="Weather chip"
    host.Parent=workspace.Terrain
    host.WorldPosition=pos
    local p=Instance.new("ParticleEmitter")
    p.Enabled=false
    p.Texture=if snow then "rbxasset://textures/particles/SquareParticle.png"
        else "rbxasset://textures/particles/sparkles_main.dds"
    p.Color=if snow then ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(156,221,255))
        else ColorSequence.new(Color3.fromRGB(255,247,148),Color3.fromRGB(255,124,32))
    p.LightEmission=snow and .25 or .9
    p.Size=NumberSequence.new(3.3,0)
    p.SpreadAngle=Vector2.new(180,180)
    p.Speed=NumberRange.new(37,80)
    p.Lifetime=NumberRange.new(.12,.25)
    p.Parent=host
    p:Emit(10)
    game:GetService("Debris"):AddItem(host,.35)
end

function Burst.watch()
    local live={}
    local function clear(id,i)
        local group=live[id]
        if not group or not group[i] then return end
        group[i].model:Destroy()
        group[i]=nil
        if not next(group) then live[id]=nil end
    end
    local function reset()
        for id,group in live do for i in group do clear(id,i) end end
    end
    workspace:GetAttributeChangedSignal("ActiveRoom"):Connect(reset)
    Root:WaitForChild("WeatherPieces").OnClientEvent:Connect(function(id,origin,at,snow,speeds,round)
        if id==0 then reset() return end
        if type(origin)=="number" then clear(id,origin) return end
        if epoch(snow)~=round or workspace:GetServerTimeNow()>=at+LIFE then return end
        if id==-1 then chip(origin,snow) return end
        local group={}
        for i,speed in speeds do
            local model=fragment(snow,origin)
            if model then group[i]={at=at,speed=speed,origin=origin,model=model} end
        end
        if next(group) then live[id]=group end
    end)
    Run.PreRender:Connect(function()
        if not next(live) then return end
        local now=workspace:GetServerTimeNow()
        for id,group in live do
            for i,piece in group do
                local age=math.max(0,now-piece.at)
                if age>=LIFE then clear(id,i)
                else piece.model:PivotTo(CFrame.new(point(piece,age))*CFrame.Angles(age*6,i+age*8,age*4)) end
            end
        end
    end)
end
return Burst
