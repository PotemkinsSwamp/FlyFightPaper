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
function Ghost.apply(part,rotation,weapon)
    if not part:GetAttribute("SpiritArt") and prepared[weapon] and part:IsA("MeshPart") then
        local size=part.Size
        part:ApplyMesh(prepared[weapon])
        part.Size=size
        part.TextureID=path.."Spirit.png"
        part:SetAttribute("SpiritArt",true)
    end
    if not part:GetAttribute("Spectral") then
        part:SetAttribute("Spectral",true)
        if part:IsA("MeshPart") and not part:GetAttribute("SpiritArt") then part.TextureID="" end
        for _,child in part:GetChildren() do
            if child:IsA("SurfaceAppearance") or child:IsA("Decal") then child:Destroy() end
        end
        local w=part.Streak
        w.Transparency=NumberSequence.new({
            NumberSequenceKeypoint.new(0,.18),NumberSequenceKeypoint.new(.42,.48),NumberSequenceKeypoint.new(1,1)
        })
        w.Segments=8
        w.LightInfluence=0
        w.LightEmission=.64
        w.Width0=.114
        w.Width1=.008
        local second=w:Clone()
        second.Name="Wisp"
        second.Width0=.08
        second.Width1=.02
        second.Color=haze
        second.Parent=part
        -- Curl along the model's local flight axis even for a turned mesh.
        local tilt=rotation:Inverse()*CFrame.Angles(0,0,math.pi/2)
        part.StreakStart.CFrame=tilt
        part.StreakEnd.CFrame=tilt
    end
    part.Material=Enum.Material.SmoothPlastic
    part.Color=if part:GetAttribute("SpiritArt") then Color3.new(1,1,1) else Color3.fromRGB(166,69,255)
    part.Reflectance=.035
    part.Transparency=.235
    part.Streak.Color=haze
    part.Wisp.Enabled=true
end
function Ghost.move(part,now)
    local r=math.min(.43,part.StreakEnd.Position.Magnitude*.13)
    local curl=r*math.sin(21*now)
    part.Streak.CurveSize0=r+curl*.6
    part.Streak.CurveSize1=r*1.55-curl
    part.Wisp.CurveSize0=-r*.95+curl*.35
    part.Wisp.CurveSize1=-r*1.45-curl
end
return Ghost
