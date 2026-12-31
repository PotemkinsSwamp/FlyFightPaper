    -- Same route, hit volumes and warning. Change only fully grown, still points.
    local function setShape(r,far)
        if far==(r.far==true) then return end
        for _,piece in r.pieces do
            local part=piece.part
            local size=part.Size
            part:ApplyMesh(if far then winter.assets.Ice else template)
            part.Size=size
        end
        r.far=far
    end
    local checkAt=0
