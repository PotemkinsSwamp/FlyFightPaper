-- Each ghost uses its own pool key, so a regular aircraft never inherits the tint.
local Ghost={}
local prepared,loading={},false
local path="rbxasset://textures/firstfold_vault_paper/CursedPlush/PAW_GHOST/"
local asset=game:GetService("AssetService")
function Ghost.prepare()
    if loading then return end
    loading=true
    task.spawn(function()
        for _,v in require(Root.Generated.Catalog).weapons do
            local ok,mesh=pcall(function()
                return asset:CreateMeshPartAsync(Content.fromUri(path..v.id..".mesh"),{CollisionFidelity=Enum.CollisionFidelity.Box})
            end)
            if ok then
                mesh.TextureID=path.."Spirit.png"
                prepared[v.id]=mesh
            else
                warn("Plush spirit texture unavailable",v.id)
            end
        end
    end)
end
MythicalMotion.preparePaw=Ghost.prepare
local haze=ColorSequence.new({
    ColorSequenceKeypoint.new(0,Color3.fromRGB(238,175,255)),
    ColorSequenceKeypoint.new(.37,Color3.fromRGB(165,65,255)),
    ColorSequenceKeypoint.new(1,Color3.fromRGB(97,34,211))
})
-- Recycle local impacts. The bright core flashes once and loose violet
-- fibers fly outward. Target damage still sheds its own paper or stuffing.
local pops,cursor={},0
local function impactSource()
    local point=Instance.new("Attachment")
    point.Name="PlushImpact"
    point.Parent=workspace.Terrain
    local glow=Instance.new("ParticleEmitter")
    glow.Name="Heart"
    glow.Texture="PALM_CORE"
    glow.Rate=0
    glow.LightEmission=.9
    glow.LightInfluence=0
    glow.Color=haze
    glow.Lifetime=NumberRange.new(.16)
    glow.Speed=NumberRange.new(0)
    glow.Transparency=NumberSequence.new(.04,1)
    glow.Parent=point
    local plume=glow:Clone()
    plume.Name="Afterglow"
    plume.Texture="PALM_AURA"
    plume.Lifetime=NumberRange.new(.22)
    plume.RotSpeed=NumberRange.new(-360,360)
    plume.Rotation=NumberRange.new(0,360)
    plume.Parent=point
    local fleck=glow:Clone()
    fleck.Name="Stitches"
    fleck.Orientation=Enum.ParticleOrientation.VelocityParallel
    fleck.Squash=NumberSequence.new(1.6)
    fleck.SpreadAngle=Vector2.new(180,180)
    fleck.Lifetime=NumberRange.new(.14,.32)
    fleck.Drag=5
    fleck.Acceleration=Vector3.new(0,7,0)
    fleck.Parent=point
    return point
end
function Ghost.pop(position,weapon)
    if not position or not workspace.CurrentCamera or (workspace.CurrentCamera.CFrame.Position-position).Magnitude>580 then return end
    local row=weapon and Catalog:get(weapon)
    local scale=if row and row.homing then 2.1 elseif row and row.class=="heavy" then 1.6 elseif row and row.class=="medium" then 1.15 else .84
    cursor=cursor%12+1
    local point=pops[cursor] or impactSource()
    pops[cursor]=point
    point.WorldPosition=position
    point.Heart.Size=NumberSequence.new(2.5*scale,0)
    point.Afterglow.Size=NumberSequence.new(1.8*scale,5.4*scale)
    point.Stitches.Size=NumberSequence.new(.51*scale,0)
    point.Stitches.Speed=NumberRange.new(8*scale,16*scale)
    point.Heart:Emit(1)
    point.Afterglow:Emit(1)
    point.Stitches:Emit(math.ceil(scale*(Root:GetAttribute("Quality")=="Low" and 3 or 6)))
end

function Ghost.apply(part,rotation,weapon)
    if not part:GetAttribute("SpiritArt") and prepared[weapon] and part:IsA("MeshPart") then
        local size=part.Size
        part:ApplyMesh(prepared[weapon])
        part.Size=size
        part.DoubleSided=true
        part.TextureID=path.."Spirit.png"
        part:SetAttribute("SpiritArt",true)
    end
    if not part:GetAttribute("Spectral") then
        part:SetAttribute("Spectral",true)
        if part:IsA("MeshPart") and not part:GetAttribute("SpiritArt") then part.TextureID="" end
        for _,child in part:GetChildren() do
            if child:IsA("SurfaceAppearance") or child:IsA("Decal") then child:Destroy() end
        end
        local aura=Instance.new("ParticleEmitter")
        aura.Name="ThreadLight"
        aura.Texture="PALM_AURA"
        aura.LightEmission=.76
        aura.LightInfluence=0
        aura.LockedToPart=true
        aura.Enabled=false
        aura.Rate=if weapon=="eraser" then 9 else 5
        aura.Speed=NumberRange.new(0)
        aura.Lifetime=NumberRange.new(.24)
        aura.Rotation=NumberRange.new(0,360)
        aura.RotSpeed=NumberRange.new(120)
        aura.Color=ColorSequence.new(Color3.fromRGB(183,95,255))
        local span=math.clamp(part.Size.Magnitude*.85,1.9,5)
        aura.Size=NumberSequence.new(span*.78,span)
        aura.Transparency=NumberSequence.new(.2,1)
        aura.Parent=part.StreakStart
        local w=part.Streak
        w.Transparency=NumberSequence.new({
            NumberSequenceKeypoint.new(0,.18),NumberSequenceKeypoint.new(.42,.48),NumberSequenceKeypoint.new(1,1)
        })
        w.Segments=8
        w.LightInfluence=0
        w.LightEmission=.64
        local size=math.clamp(part.Size.Magnitude*.095,.12,.32)
        w.Width0=size
        w.Width1=.008
        local second=w:Clone()
        second.Name="Wisp"
        second.Width0=size*.76
        second.Width1=.02
        second.Color=haze
        second.Parent=part

    end
    part.Material=Enum.Material.SmoothPlastic
    part.Color=if part:GetAttribute("SpiritArt") then Color3.new(1,1,1) else Color3.fromRGB(166,69,255)
    part.Reflectance=.035
    part.Transparency=.19
    part.Streak.Color=haze
    part.Wisp.Enabled=false
    part.StreakStart.ThreadLight:Clear()
    part.StreakStart.ThreadLight.Enabled=true
    part.StreakStart.ThreadLight:Emit(1)
end
function Ghost.move(part,now)
    local length=part.StreakEnd.Position.Magnitude
    part.Wisp.Enabled=part.Streak.Enabled and length>.01
    if not part.Wisp.Enabled then return end
    local r=math.min(.22+part.Streak.Width0*1.23,length*.13)
    local spin=now*9
    local inv=(part:GetAttribute("EffectRotation") or CFrame.identity):Inverse()
    part.StreakStart.CFrame=inv*CFrame.Angles(0,0,spin)
    part.StreakEnd.CFrame=CFrame.new(part.StreakEnd.Position)*inv*CFrame.Angles(0,0,spin+1.4)
    local curl=r*math.sin(21*now)
    part.Streak.CurveSize0=r+curl*.6
    part.Streak.CurveSize1=r*1.55-curl
    part.Wisp.CurveSize0=-r*.95+curl*.35
    part.Wisp.CurveSize1=-r*1.45-curl
end
return Ghost
