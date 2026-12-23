-- Edit: how far does Roblox draw right now? 6,000 tiny triangles held at a distance; the triangle count jumps by 6,000 when they are drawn. 2026-12-23
-- can a script tell how far Roblox draws? A speck of 6,000 tiny triangles held at a set distance ahead: does the triangle count jump?
local A,RS,S,R,cam=game:GetService("AssetService"),game:GetService("RunService"),game:GetService("Stats"),settings().Rendering,workspace.CurrentCamera
local V=Vector3.new
local em=A:CreateEditableMesh()
for i=1,3000 do local o=(i%2==0 and 1 or -1)*V(20,20,0) local x,y,z=em:AddVertex(o),em:AddVertex(o+V(.02,0,0)),em:AddVertex(o+V(0,.02,0)) em:AddTriangle(x,y,z) em:AddTriangle(x,z,y) end
local p=A:CreateMeshPartAsync(Content.fromObject(em),{CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Precise})
p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false p.Archivable=false p.Name="Probe"
local oc,ot=cam.CFrame,cam.CameraType
p.Parent=workspace task.wait(1)
cam.CameraType=Enum.CameraType.Scriptable
local out={}
local ok,err=pcall(function()
 for _,view in {{V(-1200,420,-900),V(1200,380,900),"across the room"},{V(-1200,420,900),V(-1100,200,-900),"along a wall"}} do
  cam.CFrame=CFrame.lookAt(view[1],view[2])
  for _,l in {1,2,3,4,7,10} do R.EditQualityLevel=Enum.QualityLevel[("Level%02d"):format(l)] task.wait(0.5)
   local row={}
   for _,d in {450,650,900,1250,1700} do
    local on,off={},{}
    for k=1,3 do
     p.CFrame=cam.CFrame*CFrame.new(0,0,-d) for _=1,4 do RS.Heartbeat:Wait() end on[k]=S.SceneTriangleCount
     p.CFrame=cam.CFrame*CFrame.new(0,0,300) for _=1,4 do RS.Heartbeat:Wait() end off[k]=S.SceneTriangleCount end
    table.sort(on) table.sort(off) row[#row+1]=("%d:%+d"):format(d,on[2]-off[2]) end
   out[#out+1]=view[3].." level "..l.."  "..table.concat(row,"  ") end end
end)
p:Destroy() R.EditQualityLevel=Enum.QualityLevel.Level21 cam.CameraType=ot cam.CFrame=oc
return (ok and "" or tostring(err)).."\n"..table.concat(out,"\n")
