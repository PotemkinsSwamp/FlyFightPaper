-- Exact snow contact for cosmetic powder. The uploaded mesh draws the surface.
-- Keep the original triangle coordinates for hits, with no editable render mesh.
local bucket=48
local function snowContact(data,nv,nf)
    local cells={}
    local offsets=16+18*nv
    local function vertex(offset)
        local i=16+18*buffer.readu16(data,offset)
        return Vector3.new(buffer.readf32(data,i),buffer.readf32(data,i+4),buffer.readf32(data,i+8))
    end
    local function index()
        for i=offsets,offsets+nf*6-1,6 do
            local a,b,c=vertex(i),vertex(i+2),vertex(i+4)
            local lo,hi=a:Min(b,c)/bucket,a:Max(b,c)/bucket
            for x=math.floor(lo.X),math.floor(hi.X) do
                for z=math.floor(lo.Z),math.floor(hi.Z) do
                    local key=x*1024+z
                    local cell=cells[key]
                    if not cell then cell={} cells[key]=cell end
                    table.insert(cell,i)
                end
            end
        end
    end
    local ready=false
    return function(origin,delta)
        if not ready then index() ready=true end
        local finish=origin+delta
        local lo,hi=origin:Min(finish)/bucket,origin:Max(finish)/bucket
        local nearest=math.huge
        for x=math.floor(lo.X),math.floor(hi.X) do
            for z=math.floor(lo.Z),math.floor(hi.Z) do
                local cell=cells[x*1024+z]
                if not cell then continue end
                for _,i in cell do
                    local a=vertex(i)
                    local e1,e2=vertex(i+2)-a,vertex(i+4)-a
                    local h=delta:Cross(e2)
                    local det=e1:Dot(h)
                    if math.abs(det)<1e-8 then continue end
                    local dir=origin-a
                    local u=dir:Dot(h)/det
                    if u<0 or u>1 then continue end
                    local q=dir:Cross(e1)
                    local v=delta:Dot(q)/det
                    if v<0 or u+v>1 then continue end
                    local t=e2:Dot(q)/det
                    if t>=0 and t<=1 and t<nearest then nearest=t end
                end
            end
        end
        if nearest<=1 then return true,origin+nearest*delta end
        return false
    end
end
