local p=_G.PXTest.loading or _G.PXTest
local a=game:GetService("AssetService")
local data=buffer.fromstring(table.concat(p.chunks))
local em=a:CreateEditableMesh()
local v={}
local function f(i) return buffer.readf32(data,i) end
for i=0,p.nv-1 do
 local k=i*12
 v[i]=em:AddVertex(Vector3.new(f(k),f(k+4),f(k+8))*16.83)
end
local first=p.nv*12
local uv=first+p.nt*6
for i=0,p.nt-1 do
 local j=first+i*6
 local face=em:AddTriangle(v[buffer.readu16(data,j)],v[buffer.readu16(data,j+2)],v[buffer.readu16(data,j+4)])
 local ids={}
 for h=0,2 do local k=uv+24*i+8*h ids[h+1]=em:AddUV(Vector2.new(f(k),f(k+4))) end
 em:SetFaceUVs(face,ids)
 local n=em:AddNormal()
 em:SetFaceNormals(face,{n,n,n})
 if i%500==0 then task.wait() end
end
local side=p.side or 1024
local image=a:CreateEditableImage({Size=Vector2.new(side,side)})
local pixels=buffer.create(4*side*side)
buffer.copy(pixels,0,data,uv+24*p.nt,4*side*side)
image:WritePixelsBuffer(Vector2.zero,image.Size,pixels)
p.chunks=nil
p.em=em p.img=image
local ship=a:CreateMeshPartAsync(Content.fromObject(em),{CollisionFidelity=Enum.CollisionFidelity.Box})
ship.TextureContent=Content.fromObject(image)
ship.Name="Local skin preview"
ship.Anchored=true ship.CanCollide=false ship.CanTouch=false ship.CanQuery=false
ship.Material=Enum.Material.SmoothPlastic
p.ship=ship
return {size=tostring(ship.Size),center=tostring(em:GetCenter()),faces=#em:GetFaces()}
