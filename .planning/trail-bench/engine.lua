-- What one thing costs the engine: 5,040 small glowing cubes in view, one kind of change at a time.
local RS,Stats,AS=game:GetService("RunService"),game:GetService("Stats"),game:GetService("AssetService")
local cam=workspace.CurrentCamera local keep,kt=cam.CFrame,cam.CameraType
local box=Instance.new("Folder") box.Archivable=false box.Parent=cam
local centre=Vector3.new(0,900,0)
cam.CameraType=Enum.CameraType.Scriptable cam.CFrame=CFrame.lookAt(centre+Vector3.new(0,10,75),centre)
local N,out=5040,{}
local rnd=Random.new(1)
local at,size={},{}
for i=1,N do at[i]=centre+Vector3.new(rnd:NextNumber(-45,45),rnd:NextNumber(-20,20),rnd:NextNumber(-30,30)) size[i]=rnd:NextNumber(.2,.5) end
local cols={Color3.fromRGB(255,6,166),Color3.fromRGB(0,215,255),Color3.fromRGB(255,197,0)}
local parts={}
local function build(where)
 for i=1,N do local p=Instance.new("Part") p.Anchored=true p.CanCollide,p.CanQuery,p.CanTouch,p.CastShadow=false,false,false,false p.Material=Enum.Material.Neon p.Size=Vector3.one*size[i] p.Color=cols[i%3+1] p.CFrame=CFrame.new(at[i]) p.Parent=box parts[i]=p if i%840==0 then task.wait() end end
end
local function run(name,f)
 local spent,frames,wall,cpu,t0,k=0,0,0,0,os.clock(),0
 local c=RS.PreRender:Connect(function(dt) k+=1 local a=os.clock() if f then f(k,a-t0) end if a-t0>.5 then spent+=os.clock()-a frames+=1 wall+=dt cpu+=Stats.RenderCPUFrameTime end end)
 task.wait(1.7) c:Disconnect()
 table.insert(out,string.format("%-52s frame %6.2f ms   script %6.2f   draw CPU %6.2f",name,wall/frames*1000,spent/frames*1000,cpu/frames*1000)) task.wait(.1)
end
local ok,err=pcall(function()
 run("nothing on screen")
 build()
 run("5,040 parts standing still in view")
 local spin=function(i,t) return CFrame.new(at[i])*CFrame.Angles(t*2+i,i,0) end
 run("only the sums, nothing written",function(_,t) for i=1,N do local _=spin(i,t) end end)
 run("each moved with .CFrame",function(_,t) for i=1,N do parts[i].CFrame=spin(i,t) end end)
 local cf=table.create(N)
 run("all moved with one BulkMoveTo",function(_,t) for i=1,N do cf[i]=spin(i,t) end workspace:BulkMoveTo(parts,cf,Enum.BulkMoveMode.FireCFrameChanged) end)
 run("each resized",function(k) for i=1,N do parts[i].Size=Vector3.one*(size[i]+(k%2)*.01) end end)
 run("each recoloured",function(k) for i=1,N do parts[i].Color=cols[(i+k)%3+1] end end)
 run("each see-through changed",function(k) for i=1,N do parts[i].Transparency=.3+(k%2)*.1 end end)
 for i=1,N do parts[i].Transparency=0 end
 local away=cam.CFrame cam.CFrame=CFrame.lookAt(away.Position,away.Position*2-centre)
 run("all moved with BulkMoveTo, out of view",function(_,t) for i=1,N do cf[i]=spin(i,t) end workspace:BulkMoveTo(parts,cf,Enum.BulkMoveMode.FireCFrameChanged) end)
 cam.CFrame=away
 for i=1,N do parts[i]:Destroy() if i%1000==0 then task.wait() end end
 -- the same cubes as 12 meshes of 420
 local quads={{1,2,4,3},{5,7,8,6},{1,5,6,2},{3,4,8,7},{1,3,7,5},{2,6,8,4}}
 local meshes={}
 for m=1,12 do
  local e=AS:CreateEditableMesh() local ids,ci={}, {}
  local pos=table.create(420*8,Vector3.zero) local v=e:BatchAdd(Enum.MeshAttribute.Vertex,pos)
  local cc,aa={},{} for q=1,420 do cc[q]=cols[q%3+1] aa[q]=1 end
  local c=e:BatchAdd(Enum.MeshAttribute.Color,cc,aa)
  local faces,fc={},{}
  for q=0,419 do for _,f in quads do local a,b,d,g=v[q*8+f[1]],v[q*8+f[2]],v[q*8+f[3]],v[q*8+f[4]] table.insert(faces,{a,b,d}) table.insert(faces,{a,d,g}) table.insert(fc,{c[q+1],c[q+1],c[q+1]}) table.insert(fc,{c[q+1],c[q+1],c[q+1]}) end end
  local fi=e:BatchAdd(Enum.MeshAttribute.Face,faces) e:BatchSetFaceAttributes(fi,fc)
  -- give it its full size first, so the part's box is right
  for q=0,419 do local i=(m-1)*420+q+1 for k=1,8 do pos[q*8+k]=at[i]-centre+Vector3.new(k%2,k%4<2 and 1 or 0,k>4 and 1 or 0)*size[i] end end
  e:BatchSetValues(v,pos)
  local p=AS:CreateMeshPartAsync(Content.fromObject(e),{CollisionFidelity=Enum.CollisionFidelity.Box})
  p.Anchored,p.CanCollide,p.CanQuery,p.CanTouch,p.CastShadow=true,false,false,false,false p.Material=Enum.Material.Neon p.CFrame=CFrame.new(centre) p.Parent=box
  meshes[m]={e=e,v=v,c=c,pos=pos}
 end
 task.wait(.3)
 run("the same cubes as 12 meshes, still")
 local function corners(m,t) local pos=m.pos for q=0,419 do local i=(m.n-1)*420+q+1 local f=spin(i,t) local s=size[i]*.5 local x,y,z=f.XVector*s,f.YVector*s,f.ZVector*s local o=f.Position-centre local a,b,c,d=o-x-y,o+x-y,o-x+y,o+x+y local k=q*8 pos[k+1],pos[k+2],pos[k+3],pos[k+4],pos[k+5],pos[k+6],pos[k+7],pos[k+8]=a-z,b-z,c-z,d-z,a+z,b+z,c+z,d+z end end
 for n,m in meshes do m.n=n end
 run("12 meshes, every corner moved, one batch call each",function(_,t) for _,m in meshes do corners(m,t) m.e:BatchSetValues(m.v,m.pos) end end)
 run("12 meshes, every corner moved one by one",function(_,t) for _,m in meshes do corners(m,t) local e,v,p=m.e,m.v,m.pos for j=1,#v do e:SetPosition(v[j],p[j]) end end end)
 run("12 meshes, batch, 1 of 12 a frame",function(k,t) local m=meshes[k%12+1] corners(m,t) m.e:BatchSetValues(m.v,m.pos) end)
end)
cam.CameraType=kt cam.CFrame=keep box:Destroy()
return (ok and "" or "STOPPED "..tostring(err).."\n")..table.concat(out,"\n")
