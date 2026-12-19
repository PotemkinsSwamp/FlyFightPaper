-- Read only the current lab's exported tube centerlines. No town dependencies.
local Fog = {}
local Cloud=require(script.Parent.LabCloud)
local Events=require(script.Parent.LabEvents)
local Lines = require(script.Parent.Lines)
Lines.ways.labFog = {"{v} stayed in the fog too long"}
local config
local function load()
    if workspace:GetAttribute("ActiveMap")=="Town" then return nil end
    if config then return config end
    local arena = workspace:FindFirstChild("Arena")
    local ice = arena and arena:FindFirstChild("Dry ice")
    local raw = ice and ice:FindFirstChild("Airways")
    if not raw then return nil end
    config = game:GetService("HttpService"):JSONDecode(raw.Value)
    for i,n in config.runs do
        local a = Vector3.new(n[1],n[2],n[3])
        local b = Vector3.new(n[4],n[5],n[6])
        local d = b-a
        local r = n[7]
        config.runs[i] = {a=a,d=d,inv=1/d:Dot(d),radius=r,
            minX=math.min(a.X,b.X)-r,maxX=math.max(a.X,b.X)+r,
            minZ=math.min(a.Z,b.Z)-r,maxZ=math.max(a.Z,b.Z)+r}
    end
    return config
end

function Fog.insideTube(pos)
    local map = load()
    if not map then return false end
    -- The open space between the two curved walls of each three-way junction.
    for _,j in map.forks do
        local x,z,r=pos.X-j[1],pos.Z-j[3],j[6]
        if math.abs(pos.Y-j[2])<=27 and math.abs(x)<=2*r and math.abs(z)<=2*r then
            local across=math.abs(x*j[5]-z*j[4])
            local along=x*j[4]+z*j[5]
            if across<=r and along>=0 and along<=r and (r-across)^2+(r-along)^2>=r*r then
                return true
            end
        end
    end
    for _,s in map.runs do
        if pos.X >= s.minX and pos.X <= s.maxX and pos.Z >= s.minZ and pos.Z <= s.maxZ then
            local v = pos-s.a
            if (v-s.d*math.clamp(v:Dot(s.d)*s.inv,0,1)).Magnitude <= s.radius then return true end
        end
    end
    return false
end

Cloud.setFogTest(function(pos)
    local map=load()
    return map and pos.Y<map.top and not Fog.insideTube(pos)
end)
task.spawn(Events.start)

-- Server. One second to dip in, then drain a full plane by the exposure limit.
-- A clean exit stops the damage immediately. Lost health stays lost.
function Fog.step(flight,p,dt,state)
    local map = load()
    if not map then return false end
    local pos = p.body.Position
    local sheltered=pos.Y<=map.tubeTop and Fog.insideTube(pos)
    if Events.step(flight,p,dt,state,map.top,sheltered) then return true end
    if state~="FLYING" or p.held or p.drill or p.pin or flight.safe or pos.Y>=map.top or sheltered then
        p.fogTime=nil
        return false
    end
    local before = p.fogTime or 0
    p.fogTime=before+dt
    local wet=p.fogTime-math.max(1,before)
    if wet>0 then
        local damage = if p.fogTime>=map.limit then p.model:GetAttribute("Health") else wet*p.stats.health/(map.limit-1)
        flight:damage(p,damage,"collision",true,{kind="labFog",part="dry ice fog"})
    end
    return p.model:GetAttribute("State")=="DESTROYED"
end

function Fog.watch(current)
    local Run=game:GetService("RunService")
    local light=game:GetService("Lighting")
    local wash=Instance.new("ColorCorrectionEffect")
    wash.Name="Cold mist"
    wash.Parent=light
    local saved
    local textures={}
    local function bank(panel)
        -- The opaque backing hides the glass pipe. Soft banks rise above it.
        if panel.Transparency~=0 or panel.Size.X*panel.Size.Z<7200 then return end
        local mist=Instance.new("ParticleEmitter")
        mist.Texture="rbxasset://textures/particles/smoke_main.dds"
        mist.Size=NumberSequence.new(32,64)
        mist.Transparency=NumberSequence.new({
            NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.32,.58),
            NumberSequenceKeypoint.new(.72,.68),NumberSequenceKeypoint.new(1,1)})
        mist.Color=ColorSequence.new(Color3.fromRGB(186,215,225),Color3.fromRGB(244,251,255))
        mist.LightInfluence=.32
        mist.Rate=panel.Size.X*panel.Size.Z/58000
        mist.Lifetime=NumberRange.new(5,8)
        mist.Rotation=NumberRange.new(-180,180)
        mist.RotSpeed=NumberRange.new(-10,10)
        mist.Speed=NumberRange.new(.6,2.5)
        mist.Acceleration=Vector3.new(.7,0,.2)
        mist.Parent=panel
        mist:Emit(math.ceil(mist.Rate*4))
    end
    local timer,opacity=0,0
    local function restore()
        if not saved then return end
        light.FogColor=saved.color
        light.FogStart=saved.start
        light.FogEnd=saved.finish
        if saved.sky then saved.sky.Parent=light end
        saved=nil
        wash.Enabled=false
    end
    Run.Heartbeat:Connect(function(dt)
        timer+=dt
        if timer<.05 then return end
        local step=timer
        timer=0
        local map=load()
        local plane=current()
        local root=plane and plane.Parent and plane:FindFirstChild("Root")
        if not map or not workspace.Arena:FindFirstChild("Dry ice") then opacity=0 restore() return end
        if #textures==0 then
            for _,tex in workspace.Arena["Dry ice"]:GetDescendants() do
                if tex:IsA("BasePart") then bank(tex) end
                if tex:IsA("Texture") then
                    table.insert(textures,{tex,tex.OffsetStudsU,tex.OffsetStudsV,tex.StudsPerTileU>600})
                end
            end
        end
        local t=time()
        for _,a in textures do
            a[1].OffsetStudsU=a[2]+(t*(a[4] and 6 or -2))%a[1].StudsPerTileU
            a[1].OffsetStudsV=a[3]+(t*(a[4] and 2 or 1))%a[1].StudsPerTileV
        end
        -- The podium camera can fly through the powder bank. Restore the
        -- normal view while the winners are on screen, leaving the floor
        -- mist and the server's cloud and damage rules alone.
        if workspace:FindFirstChild("WinnerStage") then
            opacity=0
            restore()
            return
        end
        local cam=workspace.CurrentCamera
        local powder=cam and Cloud.inside(cam.CFrame.Position)
        local pos=root and plane:GetAttribute("State")=="FLYING" and root.Position
        local target=if not pos or pos.Y>=map.top or Fog.insideTube(pos) then 0 else math.clamp((map.top-pos.Y)/10,.3,1)
        opacity+=math.clamp(target-opacity,-step*7,step*5)
        if opacity<=.001 and not powder then restore() return end
        if not saved then
            saved={color=light.FogColor,start=light.FogStart,finish=light.FogEnd,sky=light:FindFirstChildOfClass("Atmosphere")}
            if saved.sky then saved.sky.Parent=nil end
        end
        wash.Enabled=true
        -- One owner for Atmosphere and classic fog, even on a dive through powder.
        if powder and opacity<=.001 then
            -- Powder conceals labels and targeting, but the pilot still
            -- needs to see the room and nearby aircraft to fly through it.
            wash.Saturation=-.2
            wash.Contrast=-.09
            wash.Brightness=.025
            light.FogColor=Color3.fromRGB(232,245,251)
            light.FogStart=52
            light.FogEnd=1390
            return
        end
        wash.Saturation=-.5*opacity
        wash.Contrast=-.24*opacity
        wash.Brightness=.08*opacity
        light.FogColor=Color3.fromRGB(202,225,239)
        light.FogStart=9
        light.FogEnd=55/opacity
    end)
end

return Fog
