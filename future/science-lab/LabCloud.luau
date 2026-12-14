-- Room 14 only. Use the town's sight-line rules with a lab-sized powder bank.
local Run=game:GetService("RunService")
local Cloud={}
local inFog
function Cloud.setFogTest(test) inFog=test end
-- The long axis crosses the magnet aisle. The narrow one ends before the desks.
local radii=Vector3.new(800,350,550)
local drift=Vector3.new(-30,110,-95)
local fade=12
local spec={seconds=30+fade,cooldown_seconds=75}
-- Server and clients sample the same clock, including a late join.
function Cloud.strength(untilAt,now)
    local u=math.clamp(((untilAt or 0)-now)/fade,0,1)
    return u*u*(3-2*u)
end
local function room() return workspace:FindFirstChild("Arena") end

local function reset(a)
    for _,k in {"CloudUntil","CloudAt","CloudReadyAt"} do a:SetAttribute(k,nil) end
end

function Cloud.bind(a)
    reset(a)
    a:GetAttributeChangedSignal("LabStart"):Connect(function() reset(a) end)
end

function Cloud.contact(part,now)
    local a=room()
    if not a or not a:GetAttribute("LabStart") or now<(a:GetAttribute("CloudReadyAt") or 0) then return false end
    local can=a:FindFirstChild("Fire extinguisher")
    if not can or not part:IsDescendantOf(can) then return false end
    -- Cover the crossing between the crater and both project lanes.
    a:SetAttribute("CloudAt",can.Nozzle.Position+drift)
    a:SetAttribute("CloudReadyAt",now+spec.cooldown_seconds)
    a:SetAttribute("CloudUntil",now+spec.seconds)
    return true
end

-- Scale the segment into a unit sphere. A camera inside loses markers even
-- when the target is beyond the bank. A tangent outside keeps its markers.
local function crosses(a,from,to)
    local center=a:GetAttribute("CloudAt")
    if not center then return false end
    local size=Cloud.strength(a:GetAttribute("CloudUntil"),workspace:GetServerTimeNow())
    if size<=0 then return false end
    local start=(from-center)/radii
    local delta=(to-from)/radii
    local length2=delta:Dot(delta)
    local u=if length2>1e-9 then math.clamp(-start:Dot(delta)/length2,0,1) else 0
    return (start+delta*u).Magnitude<size
end

function Cloud.inside(point)
    local a=room()
    return a and a:GetAttribute("LabStart")~=nil and
        crosses(a,point,point)
end

function Cloud.blocks(from,to)
    local a=room()
    if not a or not a:GetAttribute("LabStart") then return false end
    -- The dry ice also hides tags and target markers across its surface.
    -- Keep an unobstructed view down the length of a clear tube.
    if inFog and (inFog(from) or inFog(to)) then return true end
    return crosses(a,from,to)
end

local function smoke(parent)
    local e=Instance.new("ParticleEmitter")
    e.Texture="rbxasset://textures/particles/smoke_main.dds"
    e.Color=ColorSequence.new(Color3.fromRGB(249,254,255),Color3.fromRGB(196,220,238))
    e.LightInfluence=.28
    e.Rotation=NumberRange.new(0,360)
    e.RotSpeed=NumberRange.new(-25,25)
    e.Transparency=NumberSequence.new({
        NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.06,.06),
        NumberSequenceKeypoint.new(.55,.17),NumberSequenceKeypoint.new(1,1)})
    e.Enabled=false
    e.Parent=parent
    return e
end

function Cloud.start()
    local a=workspace:WaitForChild("Arena")
    local can=a:WaitForChild("Fire extinguisher")
    local planes=workspace:WaitForChild("Planes")
    local bank=Instance.new("Part")
    bank.Name="Powder bank"
    bank.Anchored=true
    bank.CanCollide=false
    bank.CanTouch=false
    bank.CanQuery=false
    bank.CastShadow=false
    bank.Transparency=1
    bank.Parent=workspace
    -- Emit in three dimensions. Unlocked particles stay behind when the
    -- attachment moves. This also works on devices that render a sphere
    -- emitter as a ball even when its parent is stretched.
    local outlet=Instance.new("Attachment")
    outlet.Parent=bank
    local dust=smoke(outlet)
    local random=Random.new()
    local function scatter(count,scale)
        for _=1,count do
            local d=random:NextUnitVector()*random:NextNumber()^(1/3)
            outlet.Position=d*(radii-Vector3.one*83)*scale
            dust:Emit(1)
        end
    end
    dust.Lifetime=NumberRange.new(.95,1.65)
    dust.Speed=NumberRange.new(2,10)
    local nozzle=Instance.new("Attachment")
    nozzle.Name="Powder outlet"
    nozzle.Parent=can:WaitForChild("Nozzle")
    nozzle.WorldCFrame=CFrame.lookAt(can.Nozzle.Position,can.Nozzle.Position+drift)
    local jet=smoke(nozzle)
    jet.EmissionDirection=Enum.NormalId.Front
    jet.SpreadAngle=Vector2.new(24,24)
    jet.Lifetime=NumberRange.new(.35,.56)
    jet.Speed=NumberRange.new(230,295)
    jet.Size=NumberSequence.new(8,94)
    local ticks={}
    for i=1,5 do ticks[i]=can:WaitForChild("Charge "..i) end
    local seen,hidden,lastCharge=nil,{},-1
    local elapsed=0
    Run.Heartbeat:Connect(function(dt)
        elapsed+=dt
        if elapsed<.05 then return end
        local step=math.min(.12,elapsed)
        elapsed=0
        local now=workspace:GetServerTimeNow()
        local left=(a:GetAttribute("CloudReadyAt") or 0)-now
        local charge=math.clamp(math.floor(5-5*left/spec.cooldown_seconds),0,5)
        if charge~=lastCharge then
            lastCharge=charge
            for i,tick in ticks do
                tick.Color=if i>charge then Color3.fromRGB(46,59,70) elseif charge<5 then Color3.fromRGB(255,187,45) else Color3.fromRGB(101,255,172)
                tick.Material=if i>charge then Enum.Material.SmoothPlastic else Enum.Material.Neon
            end
        end
        local untilAt=a:GetAttribute("CloudUntil")
        local center=a:GetAttribute("CloudAt")
        local radius=Cloud.strength(untilAt,now)
        local camera=workspace.CurrentCamera
        if not camera then return end
        local at=camera.CFrame.Position
        if radius>0 and center and a:GetAttribute("LabStart") then
            local age=now-untilAt+spec.seconds
            local growth=math.clamp(age/.78,.06,1)
            local size=radius*growth*(2-growth)
            local fresh=seen~=untilAt
            seen=untilAt
            if fresh and age<.4 then require(script.Parent.LabSound).play("labGas",can.Nozzle.Position,600,1) end
            bank.Position=center
            dust.Size=NumberSequence.new(size*224,size*400)
            if Cloud.inside(at) then
                dust:Clear()
                jet:Clear()
            else
                if age<.65 then jet:Emit(math.ceil(115*step)) end
                local count=if fresh and age>.8 then 190 else step*(if age<1.1 then 365 else 225)
                scatter(math.floor(count*radius+random:NextNumber()),size)
            end
        elseif seen then
            dust:Clear()
            jet:Clear()
            seen=nil
        end
        for _,plane in planes:GetChildren() do
            local body=plane:FindFirstChild("Root")
            local tag=body and body:FindFirstChild("PilotName")
            if tag and tag.Enabled and Cloud.blocks(at,body.Position) then
                hidden[tag]=true
                tag.Enabled=false
            end
        end
        for tag in hidden do
            if not tag.Parent then hidden[tag]=nil
            elseif not Cloud.blocks(at,tag.Parent.Position) then tag.Enabled=true hidden[tag]=nil end
        end
    end)
end
return Cloud
