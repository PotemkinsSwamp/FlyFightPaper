local pieces,groups={},{}
assert(arena:FindFirstChild("Clear tubes") and arena:FindFirstChild("Volcano"))
for _,group in arena:GetChildren() do
    if not group:IsA("Model") or keepLab[group.Name] or group.Name:match("^Desk kit") then continue end
    for _,part in group:GetChildren() do
        if not labEligible(part) then continue end
        assert(math.abs(part.Position.X)<1640 and math.abs(part.Position.Z)<1310,group.Name)
        groups[group.Name]=(groups[group.Name] or 0)+1
        table.insert(pieces,part)
    end
end
assert(#pieces>18000,"Unexpected Lab layout: "..#pieces)
if _G.FFP_LAB_DRAFT then
    for _,row in _G.FFP_LAB_DRAFT.made do row.part:Destroy(); row.mesh:Destroy() end
    _G.FFP_LAB_DRAFT=nil
end
