-- Both sides use the place clock. The server moves only the two colliders.
local Run = game:GetService("RunService")
local client = Run:IsClient()
local Events = {}
local function cradle(arena)
    local rail = arena:WaitForChild("Planet cradle")
    local ends = {}
    for side,label in {[-1]="West ",[1]="East "} do
        local eye = rail:WaitForChild(label.."Eyelet")
        local hinge = rail:WaitForChild("Rail")
        local pivot = CFrame.new(eye.Position.X,hinge.Position.Y,eye.Position.Z)
        local parts,offsets = {},{}
        for _,part in rail:GetChildren() do
            if string.sub(part.Name,1,#label)==label and (client or part.CanCollide) then
                table.insert(parts,part)
                -- The server may already be swinging the sphere when a player joins.
                local rest = part.CanCollide and CFrame.new(eye.Position.X,eye.Position.Y-29.35,eye.Position.Z) or part.CFrame
                table.insert(offsets,pivot:ToObjectSpace(rest))
            end
        end
        ends[side]={hinge=pivot,parts=parts,offsets=offsets,frames={}}
    end
    local function sweep(t)
        -- At zero the returning ball stops and the opposite ball leaves at
        -- the same speed. The three middle spheres stay in contact.
        local phase = math.sin(t*math.pi/1.48)
        for side,e in ends do
            local angle = side*.74*math.max(0,phase*side)
            if angle~=e.previous then
                e.previous=angle
                local frame=e.hinge*CFrame.Angles(0,0,angle)
                for i,offset in e.offsets do e.frames[i]=frame*offset end
                workspace:BulkMoveTo(e.parts,e.frames,Enum.BulkMoveMode.FireCFrameChanged)
            end
        end
    end
    local signal=client and Run.PreRender or Run.PreSimulation
    signal:Connect(function() sweep(workspace:GetServerTimeNow()) end)
end

local Lines=require(script.Parent.Lines)
Lines.ways.labMeteor={"{v} got caught in the eruption"}
local WARN,COUNT,INTERVAL,PERIOD=4,225,.11,82
local PACE=1.55
local DURATION=WARN+COUNT*INTERVAL
local HALF_G=57*PACE^2
local WARNING="Volcano! Dodge the falling rocks!"
local arena,vent,rock,params,probe
local sweep=RaycastParams.new()
sweep.FilterType=Enum.RaycastFilterType.Include
local overlap=OverlapParams.new()
overlap.FilterType=Enum.RaycastFilterType.Include
overlap.MaxParts=1
local stoneList={}
local epoch
local function point(s,t)
    return vent+s.speed*t-Vector3.yAxis*(HALF_G*t*t)
end

local function pattern(start)
    local rand=Random.new(math.floor(start*100)%2147483647)
    local phase=rand:NextNumber(0,math.pi*2)
    local list={}
    for i=1,COUNT do
        -- Change direction between throws so successive shots spread over the lab.
        local a=phase+i*2.4+rand:NextNumber(-.42,.42)
        local speed=rand:NextNumber(78,222)
        local rise=rand:NextNumber(204,292)
        list[i]={birth=start+WARN+(i-1)*INTERVAL,
            speed=Vector3.new(math.cos(a)*speed,rise,math.sin(a)*speed)*PACE,
            scale=rand:NextNumber(.8,1.38),spin=rand:NextNumber(-4,4)}
    end
    return list
end

-- A short series of casts, once per stone on the server. Replicate the first
-- contact time so the plume, impact burst and damage all end at the same place.
local function stopAt(s,top)
    local radius=12*s.scale
    local floor=top+radius
    local life=(s.speed.Y+math.sqrt(s.speed.Y^2+4*HALF_G*(vent.Y-floor)))/(2*HALF_G)
    local prev=vent
    local n=math.ceil(life*PACE/.1)
    for i=1,n do
        local pos=point(s,life*i/n)
        local diff=pos-prev
        local hit=workspace:Spherecast(prev,radius,diff,params)
        if hit then return life*(i-1+hit.Distance/diff.Magnitude)/n end
        prev=pos
    end
    return life
end

local function serverTick(now)
    local start=arena:GetAttribute("EruptionAt")
    if start~=epoch then
        epoch=start
        stoneList=start and pattern(start) or {}
    end
    if not epoch or now<epoch or now>epoch+DURATION then return end
    for i,s in stoneList do
        if not s.life and now>=s.birth-.6 then
            s.life=stopAt(s,arena:GetAttribute("MistLevel"))
            rock:SetAttribute("Stop"..i,s.life)
        end
    end
end

local function near(s,age,dt,p)
    -- Cast against the same wing, hull and tail pieces used for plane contact.
    -- Map each endpoint into the current pose to account for banking.
    local from=math.max(0,age-dt)
    local untilTime=math.min(s.life,age)
    if untilTime<from then return false end
    local root=p.body.CFrame
    local last=p.lastCFrame or root
    local function relative(t)
        local pose=last:Lerp(root,math.clamp(1-(age-t)/dt,0,1))
        return root:PointToWorldSpace(pose:PointToObjectSpace(point(s,t)))
    end
    local a,b=relative(from),relative(untilTime)
    local d=b-a
    local radius=12*s.scale
    local reach=(p.model:GetAttribute("ContactSize") or p.body.Size).Magnitude*.5
    local u=math.clamp((root.Position-a):Dot(d)/math.max(1e-6,d:Dot(d)),0,1)
    if (a+d*u-root.Position).Magnitude>radius+reach then return false end
    local filter={p.model:FindFirstChild("Colliders") or p.body}
    if d.Magnitude>.001 then
        sweep.FilterDescendantsInstances=filter
        if workspace:Spherecast(a,radius,d,sweep) then return true end
    end
    -- Roblox casts omit an overlap at the start of a sweep.
    overlap.FilterDescendantsInstances=filter
    probe.Size=Vector3.one*(2*radius)
    probe.Position=a
    return #workspace:GetPartsInPart(probe,overlap)>0
end

function Events.step(flight,p,dt,state,top,insideTube)
    if not rock then return false end
    if flight.safe then
        if arena:GetAttribute("EruptionAt") then arena:SetAttribute("EruptionAt",nil) end
        return false
    end
    if state~="FLYING" or p.held or p.drill or p.pin or p.gentle or dt<=0 then return false end
    local now=workspace:GetServerTimeNow()
    local start=arena:GetAttribute("EruptionAt")
    if not start or now-start>=PERIOD then
        start=now+(start and 0 or 1)
        arena:SetAttribute("MistLevel",top)
        arena:SetAttribute("EruptionAt",start)
    end
    local age=now-start
    if age>=WARN and p.model:GetAttribute("Message")==WARNING then
        p.model:SetAttribute("Message","")
    end
    if age<0 or age>DURATION+7 then return false end
    if p.warnedAt~=start and age<WARN then
        p.warnedAt=start
        p.model:SetAttribute("Message",WARNING)
    end
    if age<WARN or epoch~=start or p.body.Position.Y<top or insideTube then return false end
    local last=math.min(COUNT,1+math.floor((age-WARN)/INTERVAL))
    for i=math.max(1,last-math.ceil((4.5+dt)/INTERVAL)),last do
        local s=stoneList[i]
        local t=now-s.birth
        if s.life and t>=0 and t<=s.life+dt and not s.hit and near(s,t,dt,p) then
            local lost=flight:damage(p,p.model:GetAttribute("Health"),"collision",false,{kind="labMeteor"})
            if lost>0 then
                s.hit=true
                rock:SetAttribute("Stop"..i,t)
                return p.model:GetAttribute("State")=="DESTROYED"
            end
        end
    end
    return false
end

local rgb=Color3.fromRGB
local function envelope(a,b,c,d)
    return NumberSequence.new({NumberSequenceKeypoint.new(0,a),NumberSequenceKeypoint.new(.18,b),
        NumberSequenceKeypoint.new(.58,c),NumberSequenceKeypoint.new(1,d)})
end
local function emitter(host,name,color,finish,size,alpha,speed,life,spread,gravity,glow)
    local e=Instance.new("ParticleEmitter")
    e.Name=name
    e.Texture="rbxasset://textures/particles/smoke_main.dds"
    e.Rate=0
    e.LightEmission=glow
    e.LightInfluence=0
    e.Color=ColorSequence.new(color,finish)
    e.Size=size
    e.Transparency=alpha
    e.Lifetime=NumberRange.new(life*.72,life)
    e.Speed=NumberRange.new(speed*.66,speed)
    e.Acceleration=Vector3.new(0,gravity,0)
    e.Rotation=NumberRange.new(-180,180)
    e.RotSpeed=NumberRange.new(-62,62)
    e.SpreadAngle=Vector2.new(spread,spread)
    e.Parent=host
    return e
end

local function visuals(pool)
    local host=Instance.new("Attachment")
    host.Parent=pool
    host.WorldCFrame=CFrame.new(vent)
    local ash=emitter(host,"Ash",rgb(57,39,47),rgb(86,79,90),envelope(46,112,158,206),
        envelope(1,.09,.22,1),128,3.5,24,-11,.02)
    ash.Acceleration=Vector3.new(9,-7,0)
    local flare=emitter(host,"Fountain",rgb(255,206,43),rgb(255,45,7),envelope(42,47,23,4),
        envelope(.04,.06,.22,1),259,1.23,12,-120,.47)
    local spray=emitter(host,"Spray",rgb(255,220,48),rgb(255,58,6),envelope(6,10,7,1),
        envelope(.04,0,0,1),209,2.26,31,-182,.6)
    spray.Texture="rbxasset://textures/particles/sparkles_main.dds"
    local jets={}
    for i=1,5 do
        local a=math.pi*2*i/5
        local pin=Instance.new("Attachment")
        pin.Parent=pool
        pin.WorldCFrame=CFrame.new(vent+Vector3.new(21*math.sin(a),-14,21*math.cos(a)))*
            CFrame.Angles(0,a,0)*CFrame.Angles(.08+.035*i,0,0)
        local stream=emitter(pin,"Molten drops",rgb(255,176,23),rgb(255,40,2),
            envelope(13,18,10,3),envelope(.02,.04,.14,1),202+9*i,1.57,6,-177,.45)
        stream.Orientation=Enum.ParticleOrientation.VelocityParallel
        stream.Squash=NumberSequence.new(-.48)
        table.insert(jets,stream)
    end
    local light=Instance.new("PointLight")
    light.Range=60
    light.Color=rgb(255,109,18)
    light.Brightness=0
    light.Parent=host
    local tint=Instance.new("ColorCorrectionEffect")
    tint.Name="Eruption sky"
    tint.Parent=game:GetService("Lighting")
    local base=pool.Color
    local stash={}
    local function spawnStone(s)
        local prop=table.remove(stash)
        if not prop then
            prop=rock:Clone()
            prop.Name="Flying clinker"
            prop.PrimaryPart=prop.Core
            local e=emitter(prop.Core,"Fire tail",rgb(255,212,61),rgb(255,49,7),
                envelope(21,24,13,2),envelope(.15,.05,.28,1),6,.34,180,0,.63)
            e.Rate=55
            local smoke=emitter(prop.Core,"Cinders",rgb(62,35,40),rgb(98,76,74),
                envelope(14,19,27,39),envelope(.86,.42,.65,1),9,.62,180,5,0)
            smoke.Rate=26
            local burst=emitter(prop.Core,"Impact",rgb(255,187,55),rgb(255,76,5),envelope(15,18,10,0),
                envelope(0,0,.2,1),110,.53,180,-126,.64)
            burst.Texture="rbxasset://textures/particles/sparkles_main.dds"
        end
        prop:ScaleTo(s.scale)
        prop:PivotTo(CFrame.new(vent))
        for _,p in prop:GetDescendants() do
            if p:IsA("BasePart") then p.Transparency=0
            elseif p:IsA("ParticleEmitter") then p:Clear() p.Enabled=true end
        end
        prop.Parent=workspace
        s.model=prop
    end
    local function release(s)
        if not s.model then return end
        s.model.Parent=nil
        table.insert(stash,s.model)
        s.model=nil
    end
    local start,shots=nil,{}
    local sleeping=true
    Run.PreRender:Connect(function()
        local at=arena:GetAttribute("EruptionAt")
        if start~=at then
            sleeping=false
            for _,s in shots do release(s) end
            start=at
            shots=start and pattern(start) or {}
        end
        local now=workspace:GetServerTimeNow()
        local elapsed=start and now-start or -1
        if sleeping then return end
        if not start or elapsed>DURATION+8 then
            for _,s in shots do release(s) end
            sleeping=true
        end
        local hot=math.clamp(math.min(elapsed/4,(DURATION+1-elapsed)/2),0,1)
        local pulse=.81+.19*math.sin(elapsed*8)
        for i,jet in jets do jet.Rate=hot*hot*(14+50*math.max(0,math.sin(elapsed*5+i*2.4))) end
        ash.Rate=hot*28
        flare.Rate=hot^2*pulse*89
        spray.Rate=hot^2*210
        light.Brightness=hot*pulse*12
        pool.Color=base:Lerp(rgb(255,204,31),hot*pulse)
        tint.TintColor=rgb(255,255,255):Lerp(rgb(255,216,191),hot)
        tint.Contrast=hot*.09
        if elapsed<WARN then return end
        for i,s in shots do
            local t=now-s.birth
            if t<0 then break end
            if sleeping or s.done then continue end
            local life=rock:GetAttribute("Stop"..i)
            if not life then continue end
            if t<life then
                if not s.model then spawnStone(s) end
                s.model:PivotTo(CFrame.new(point(s,t))*CFrame.Angles(t*s.spin,t*3,t*2))
            elseif s.model and not s.burst then
                s.burst=true
                s.model:PivotTo(CFrame.new(point(s,life)))
                for _,p in s.model:GetDescendants() do
                    if p:IsA("BasePart") then p.Transparency=1
                    elseif p:IsA("ParticleEmitter") then p.Enabled=false end
                end
                s.model.Core.Impact:Emit(32)
            elseif t>life+.7 then
                release(s)
                s.done=true
            end
        end
    end)
end
function Events.start()
    arena=workspace:WaitForChild("Arena")
    task.spawn(cradle,arena)
    local pool=arena:WaitForChild("Volcano"):WaitForChild("Lava pool")
    vent=pool.Position+Vector3.yAxis*43
    params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances={arena}
    params.RespectCanCollide=true
    rock=arena:WaitForChild("Eruption kit")
    if client then
        visuals(pool)
    else
        probe=rock.Core:Clone()
        probe.Name="Meteor overlap"
        probe.Transparency=1
        probe.Parent=workspace
        Run.Heartbeat:Connect(function() serverTick(workspace:GetServerTimeNow()) end)
    end
end
return Events
