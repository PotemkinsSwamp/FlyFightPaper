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
 local c=RS.PreRender:Connect(function(dt) k+=1 local a=os.clock() if f then f(k,a-t0) end if a-t0>.4 then spent+=os.clock()-a frames+=1 wall+=dt cpu+=Stats.RenderCPUFrameTime end end)
 task.wait(1.4) c:Disconnect()
 table.insert(out,string.format("%-52s frame %6.2f ms   script %6.2f   draw CPU %6.2f",name,wall/frames*1000,spent/frames*1000,cpu/frames*1000)) task.wait(.1)
end
local ok,err=pcall(function()
 run("nothing on screen")
 build()
 local spin=function(i,t) return CFrame.new(at[i])*CFrame.Angles(t*2+i,i,0) end
 local cf=table.create(N)
 local function bulk(_,t) for i=1,N do cf[i]=spin(i,t) end workspace:BulkMoveTo(parts,cf,Enum.BulkMoveMode.FireCFrameChanged) end
 for i=1,N do parts[i].Transparency=.3 end task.wait(.3)
 run("half see-through, standing still")
 run("half see-through, all moved in one call",bulk)
 run("half see-through, see-through changed on 1 in 10",function(k) for i=k%10+1,N,10 do parts[i].Transparency=.3+(math.floor(k/10)%2)*.1 end end)
 run("half see-through, changed + moved",function(k,t) bulk(k,t) for i=1,N do parts[i].Transparency=.3+(k%2)*.1 end end)
 run("same, by LocalTransparencyModifier",function(k) for i=1,N do parts[i].LocalTransparencyModifier=(k%2)*.1 end end)
 for i=1,N do parts[i].LocalTransparencyModifier=0 parts[i].Transparency=0 end task.wait(.3)
 run("solid, moved + resized",function(k,t) bulk(k,t) for i=1,N do parts[i].Size=Vector3.one*(size[i]+(k%2)*.01) end end)
 run("on/off (0 to 1), 1 in 10 a frame",function(k) for i=k%10+1,N,10 do parts[i].Transparency=math.floor(k/10)%2 end end)
 for i=1,N do parts[i]:Destroy() if i%1000==0 then task.wait() end end
 -- a mesh reshaped every frame: what matters, how many meshes or how many points?
 local function sheet(points)
  local w=math.sqrt(points)//1 local e=AS:CreateEditableMesh() local pos={} for y=0,w-1 do for x=0,w-1 do table.insert(pos,Vector3.new(x/w*20-10,y/w*20-10,0)) end end
  local v=e:BatchAdd(Enum.MeshAttribute.Vertex,pos) local f={} for y=0,w-2 do for x=0,w-2 do local a=y*w+x+1 table.insert(f,{v[a],v[a+1],v[a+w]}) table.insert(f,{v[a+1],v[a+w+1],v[a+w]}) end end
  e:BatchAdd(Enum.MeshAttribute.Face,f)
  local p=AS:CreateMeshPartAsync(Content.fromObject(e),{CollisionFidelity=Enum.CollisionFidelity.Box}) p.Anchored,p.CanCollide,p.CanQuery,p.CanTouch,p.CastShadow=true,false,false,false,false p.CFrame=CFrame.new(at[1+points%97]) p.Parent=box
  return {e=e,v=v,pos=pos,p=p}
 end
 for _,c in {{12,100},{12,400},{12,1600},{4,1600},{4,400}} do
  local list={} for i=1,c[1] do list[i]=sheet(c[2]) end task.wait(.2)
  run(c[1].." meshes of "..c[2].." points reshaped",function(k) for _,m in list do m.pos[1]=Vector3.new(-10,-10,(k%2)*.1) m.e:BatchSetValues(m.v,m.pos) end end)
  if c[2]==400 and c[1]==12 then run("  same 12, only ONE point changed",function(k) for _,m in list do m.e:SetPosition(m.v[1],Vector3.new(-10,-10,(k%2)*.1)) end end)
   run("  same 12, only the part moved",function(k,t) for i,m in list do m.p.CFrame=CFrame.new(at[i])*CFrame.Angles(0,t,0) end end)
   cam.CFrame=CFrame.lookAt(cam.CFrame.Position,cam.CFrame.Position*2-centre)
   run("  same 12 reshaped, out of view",function(k) for _,m in list do m.pos[1]=Vector3.new(-10,-10,(k%2)*.1) m.e:BatchSetValues(m.v,m.pos) end end)
   cam.CFrame=CFrame.lookAt(centre+Vector3.new(0,10,75),centre) end
  for _,m in list do m.p:Destroy() m.e:Destroy() end
 end
 -- picture cards, as Shard Dust has them (1,000 a plane)
 local cards={} for i=1,1000 do local a=Instance.new("Attachment") a.Parent=workspace.Terrain a.WorldPosition=at[i] local b=Instance.new("BillboardGui") b.Size=UDim2.fromScale(1,1) b.LightInfluence=0 b.Parent=a local im=Instance.new("ImageLabel") im.BackgroundTransparency=1 im.Size=UDim2.fromScale(1,1) im.Image="rbxasset://textures/particles/smoke_main.dds" im.Parent=b cards[i]={a=a,b=b,i=im} end
 shared.ClaudeCards=cards task.wait(.4)
 run("1,000 picture cards, still")
 run("1,000 picture cards, moved",function(k) for i=1,1000 do cards[i].a.WorldPosition=at[i]+Vector3.new(0,(k%2)*.1,0) end end)
 run("1,000 picture cards, resized",function(k) for i=1,1000 do cards[i].b.Size=UDim2.fromScale(1+(k%2)*.1,1) end end)
 run("1,000 picture cards, tinted + faded",function(k) for i=1,1000 do cards[i].i.ImageTransparency=.3+(k%2)*.1 cards[i].i.ImageColor3=cols[(i+k)%3+1] end end)
 for _,c in cards do c.a:Destroy() end shared.ClaudeCards=nil
end)
cam.CameraType=kt cam.CFrame=keep box:Destroy() for _,c in shared.ClaudeCards or {} do c.a:Destroy() end shared.ClaudeCards=nil
return (ok and "" or "STOPPED "..tostring(err).."\n")..table.concat(out,"\n")
