    -- Retain the actual snow body, brows, effects and the server's original rig.
    -- Accessories use the same four transforms as the detailed human-scale parts.
    local distant=false
    local originals={}
    for _,group in model:GetChildren() do
        local id=tonumber(group.Name:sub(1,2))
        if group==tails or id and id>=2 then
            for _,p in group:GetChildren() do
                if p:IsA("BasePart") and p.Name~="Paper brow" and p.Name~="Knit fold" then
                    originals[p]=p.LocalTransparencyModifier
                end
            end
        end
    end
    local origin=CFrame.new(rig.base.Position)
    local function setDistant(want)
        if distant==want then return end
        local parts=winter.assets
        if want and not (parts.Head and parts.Tails and parts.Left and parts.Right) then return end
        for p,alpha in originals do p.LocalTransparencyModifier=if want then 1 else alpha end
        for _,key in {"Head","Tails","Left","Right"} do
            parts[key].Parent=if want then model else nil
        end
        distant=want
    end
