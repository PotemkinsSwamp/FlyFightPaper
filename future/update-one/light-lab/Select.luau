-- Used by both the Studio bake and the client. Only original, opaque, static scenery.
local keepLab = {
    ["Eruption kit"]=true, ["Dry ice"]=true, ["Strip lights"]=true, ["Planet cradle"]=true,
    ["Fire extinguisher"]=true, ["CityToys"]=true, ["Lab shell"]=true, ["North courtyard"]=true,
    ["Blackboard"]=true, ["Science prints"]=true, ["Elements"]=true, ["Fair board"]=true,
    ["Habitat"]=true, ["Fair pennants"]=true, ["Spectrum"]=true,
}
local movingLab = {["Lava pool"]=true, ["Glass bubble"]=true, Effervescence=true, Bubble=true, Meniscus=true, Surface=true}
local function labEligible(part)
    if not (part:IsA("Part") or part:IsA("WedgePart")) or not part.Anchored or part.Transparency~=0 then return false end
    if movingLab[part.Name] or part.Name:match("^Paper art") or part.Material==Enum.Material.Neon then return false end
    if #part:GetChildren()>0 or next(part:GetAttributes())  then return false end
    for _,tag in part:GetTags() do if tag~="FlyFightPreload" then return false end end
    return true
end
local function labDeskType(part)
    return if math.abs(part.Position.Z)>700 then "desk" else "neutral"
end
local function labBelongs(part,cf,kind)
    local at=cf:PointToObjectSpace(part.Position)
    return math.abs(at.X)<(if kind=="desk" then 140 else 47.5) and at.Z > -120 and at.Z < 310
end
