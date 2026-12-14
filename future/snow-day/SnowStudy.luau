-- Client-only stand-alone preview. Geometry comes from the offline asset.
local Run = game:GetService("RunService")
if not Run:IsStudio() or game.PlaceId~=0 then return end
local assets = game:GetService("AssetService")
local encoding = game:GetService("EncodingService")
local folder = Instance.new("Folder")
folder.Name = "SnowDay"
folder.Parent = workspace
local built, meshes = {}, {}

local function decode(source)
    local parts = {}
    for i=1,#source:GetChildren() do
        parts[i]=source:WaitForChild(source.Name..i).Value
    end
    local b=encoding:Base64Decode(buffer.fromstring(table.concat(parts)))
    local function vec(i)
        return Vector3.new(buffer.readf32(b,i),buffer.readf32(b,i+4),buffer.readf32(b,i+8))
    end
    local nv,nf=buffer.readu16(b,12),buffer.readu16(b,14)
    assert(buffer.len(b)==16+18*nv+6*nf,"Invalid winter surface")
    local v,n,c,palette={},{},{},{}
    local mesh=assert(assets:CreateEditableMesh(),"No editable space for "..source.Name)
    local ok,result=pcall(function()
        local at=16
        for j=0,nv-1 do
            v[j]=mesh:AddVertex(vec(at))
            n[j]=mesh:AddNormal(Vector3.new(buffer.readi8(b,at+12),buffer.readi8(b,at+13),buffer.readi8(b,at+14)).Unit)
            local r,g,blue=buffer.readu8(b,at+15),buffer.readu8(b,at+16),buffer.readu8(b,at+17)
            local key=r*65536+g*256+blue
            if not palette[key] then palette[key]=mesh:AddColor(Color3.fromRGB(r,g,blue),1) end
            c[j]=palette[key]
            at+=18
        end
        for j=1,nf do
            local a,d,e=buffer.readu16(b,at),buffer.readu16(b,at+2),buffer.readu16(b,at+4)
            local face=mesh:AddTriangle(v[a],v[d],v[e])
            mesh:SetFaceNormals(face,{n[a],n[d],n[e]})
            mesh:SetFaceColors(face,{c[a],c[d],c[e]})
            at+=6
        end
        return assert(assets:CreateEditableMeshAsync(Content.fromObject(mesh),{FixedSize=true}))
    end)
    mesh:Destroy()
    if not ok then error(result) end
    table.insert(meshes,result)
    local part=assets:CreateMeshPartAsync(Content.fromObject(result),{CollisionFidelity=Enum.CollisionFidelity.Box})
    local ice=source.Name=="Eaves" or source.Name=="Basin" or source.Name=="Glaze"
    part.Name=source.Name
    part.Color=Color3.new(1,1,1)
    part.Material=if ice then Enum.Material.Ice else Enum.Material.Snow
    part.Reflectance=if ice then .025 else 0
    part.Anchored=true
    part.CanCollide=false
    part.CanTouch=false
    part.CanQuery=false
    part.CastShadow=false
    part.CFrame=CFrame.new(vec(0))
    part:SetAttribute("Triangles",nf)
    return part
end

local function show()
    local focus=script:GetAttribute("Only")
    for _,part in built do
        part.Parent=if not focus or focus==part.Name then folder else nil
    end
end

local function clear()
    for _,part in built do part:Destroy() end
    for _,mesh in meshes do mesh:Destroy() end
    table.clear(built)
    table.clear(meshes)
    folder:Destroy()
end

local ok,err=pcall(function()
    for _,source in script:GetChildren() do
        table.insert(built,decode(source))
        Run.Heartbeat:Wait()
    end
end)
if not ok then
    clear()
    error(err)
end
script.Destroying:Connect(clear)
script:GetAttributeChangedSignal("Only"):Connect(show)
show()
folder:SetAttribute("Ready",true)
