local p=_G.PXTest
local rs=game:GetService("RunService")
local player=game.Players.LocalPlayer
local id=tostring(player.UserId)
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local rgb=Color3.fromRGB
local function smooth(x) x=math.clamp(x,0,1) return x*x*(3-2*x) end
if p.stop then p.stop() end
local folder=Instance.new("Folder",workspace)
folder.Name="BeamRingsLocalReview"
local ship=p.ship
ship.Parent=folder
local function visual(o)
 o.Anchored=true o.CanCollide=false o.CanQuery=false o.CanTouch=false o.CastShadow=false
 o.Transparency=1 o.Parent=folder
 return o
end
-- Each ripple is a closed circle normal to the flight path at emission.
local assets=game:GetService("AssetService")
local mesh=assets:CreateEditableMesh()
local vertices={}
local N,M=56,6
for i=0,N-1 do
 for j=0,M-1 do
  local a,b=i*2*math.pi/N,j*2*math.pi/M
  local r=.49+.010*math.cos(b)
  vertices[i*M+j]=mesh:AddVertex(V(r*math.cos(a),r*math.sin(a),.010*math.sin(b)))
 end
end
local function vertex(i,j) return vertices[(i%N)*M+j%M] end
for i=0,N-1 do for j=0,M-1 do
 local a,b,c,d=vertex(i,j),vertex(i+1,j),vertex(i+1,j+1),vertex(i,j+1)
 mesh:AddTriangle(a,b,c) mesh:AddTriangle(a,c,d)
end end
p.ringMesh=mesh
local template=visual(assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box}))
template.Material=Enum.Material.Neon template.Color=rgb(79,255,141)
local rings={}
local rate=14
for i=1,rate+1 do rings[i]=visual(template:Clone()) end
local anchor=visual(Instance.new("Part"))
anchor.Size=V(.01,.01,.01)
local function particles(texture,rate,speed,size,alpha)
 local e=Instance.new("ParticleEmitter")
 e.Enabled=false e.Texture="rbxasset://textures/particles/"..texture
 e.Rate=rate e.Lifetime=NumberRange.new(1) e.Speed=speed
 e.SpreadAngle=Vector2.new(180,180) e.LightInfluence=0 e.LightEmission=.65
 e.Color=ColorSequence.new(rgb(74,255,156),rgb(49,244,110))
 e.Size=size e.Transparency=alpha e.Parent=anchor
 return e
end
local K,S=NumberSequenceKeypoint.new,NumberSequence.new
local mist=particles("smoke_main.dds",290,NumberRange.new(0,.12),
 S({K(0,1.6),K(.34,3.8),K(1,6.3)}),S({K(0,.90),K(.4,.95),K(1,1)}))
local dust=particles("sparkles_main.dds",185,NumberRange.new(.45,3.7),S(.14,.045),S(.04,1))
local colors={milk=rgb(255,255,242),ink=rgb(28,22,35),pink=rgb(255,135,165),gold=rgb(255,225,146),rose=rgb(244,103,134),plum=rgb(94,32,53)}
local cow={}
for _,row in p.cow do
 local o=visual(Instance.new("Part"))
 o.Name=row[1]
 o.Shape=Enum.PartType.Block
 o.Material=Enum.Material.SmoothPlastic o.Color=colors[row[2]]
 cow[#cow+1]={o,C(V(row[3],row[4],row[5])/32)*A(math.rad(row[10]),0,math.rad(row[9])),V(row[6],row[7],row[8])/32}
end
local light=Instance.new("PointLight",anchor)
light.Color=rgb(68,255,128) light.Range=4 light.Brightness=1.7
local fill=Instance.new("PointLight",cow[1][1])
fill.Color=rgb(180,255,204) fill.Range=3.4 fill.Brightness=1.2
local hidden,history={},{}
local mode,clock,active=0,0,false
local key=game:GetService("UserInputService").InputBegan:Connect(function(i,processed)
 if not processed and i.KeyCode==Enum.KeyCode.J then mode=(mode+1)%3 end
end)
p.setView=function(v) mode=v end
local function restore()
 for o,v in hidden do if o.Parent then o.LocalTransparencyModifier=v end end
 table.clear(hidden)
end
p.stop=function()
 rs:UnbindFromRenderStep("BeamRingsLocalReview")
 key:Disconnect() restore() ship.Parent=nil folder:Destroy()
end
local function path(t)
 for i=#history,2,-1 do
  local a,b=history[i-1],history[i]
  if t>=a[1] then return a[2]:Lerp(b[2],math.clamp((t-a[1])/(b[1]-a[1]),0,1)) end
 end
 return history[1][2]
end
-- History tells us which way the wake bends. Never use the spacing
-- of network samples to decide how far the cow is from the outlet.
local bearing=Vector3.zAxis
local function lift(now,phase,dt)
 local progress=.55*phase+.45*smooth(phase)
 local distance=17-8.8*progress
 local aim=Vector3.zAxis
 for i=#history-1,1,-1 do
  local older=now:PointToObjectSpace(history[i][2].Position)
  if older.Magnitude>=distance then
   local newer=now:PointToObjectSpace(history[i+1][2].Position)
   local span=older.Magnitude-newer.Magnitude
   local point=newer:Lerp(older,(distance-newer.Magnitude)/span)
   if point.Magnitude>.001 then aim=point.Unit end
   break
  end
 end
 local blended=bearing:Lerp(aim,1-math.exp(-dt/.10))
 bearing=blended.Magnitude>.001 and blended.Unit or aim
 return now*C(bearing*distance)*A(.10,-.83+.62*phase,.24+.17*math.sin(phase*5))
end
local function step(dt)
 local planes=workspace:FindFirstChild("Planes")
 local plane=planes and planes:FindFirstChild(id)
 local root=plane and plane:FindFirstChild("Root")
 local app=plane and plane:FindFirstChild("Appearance")
 local state=plane and plane:GetAttribute("State")
 local visible=root and app and not plane:GetAttribute("InHand") and (state=="DESK" or state=="FLYING" or state=="TAKEOFF")
 ship.Transparency=visible and 0 or 1
 if visible then
  for _,o in app:GetDescendants() do
   if o:IsA("BasePart") or o:IsA("Decal") then
    if hidden[o]==nil then hidden[o]=o.LocalTransparencyModifier end
    o.LocalTransparencyModifier=1
   end
  end
  ship.CFrame=root.CFrame*C(p.em:GetCenter())
 elseif next(hidden) then restore() end
 local flying=visible and state=="FLYING" or false
 local now=visible and root.CFrame*C(0,.47,8.31)
 if visible then anchor.CFrame=now end
 light.Enabled=flying
 if flying~=active or dt>.4 or (flying and #history>0 and (now.Position-history[#history][2].Position).Magnitude>65) then
  active=flying clock=0 bearing=Vector3.zAxis table.clear(history)
  for _,e in {mist,dust} do e.Enabled=flying e:Clear() end
 end
 if flying then
  clock+=dt
  table.insert(history,{clock,now})
  while #history>2 and history[2][1]<clock-1 do table.remove(history,1) end
 end
 for i,o in rings do
  local born=(math.floor(clock*rate)-i+1)/rate
  local age=clock-born
  if flying and born>=0 and age<1 then
   local width=1.34+5.4*(1-math.exp(-3.2*age))
   o.Size=V(width,width,.021*width)
   o.CFrame=path(born)
   o.Transparency=1-smooth(age/.036)*(1-smooth(age))*.93
  else o.Transparency=1 end
 end
 -- One two-second lift, then a second of clear beam.
 local phase=((clock+.05)%3)/2
 local show=flying and phase<1 and clock>.18
 fill.Enabled=show
 local alpha=1-smooth(phase/.18)*(1-smooth((phase-.76)/.24))
 local base
 if show then base=lift(now,phase,dt) else bearing=Vector3.zAxis end
 for _,v in cow do
  v[1].Transparency=show and alpha or 1
  if show then
   local size=2.24-.35*phase
   v[1].Size=v[3]*size
   v[1].CFrame=base*C(v[2].Position*size)*v[2].Rotation
  end
 end
 if flying and mode>0 then
  local cam=workspace.CurrentCamera
  local back,side=root.CFrame.ZVector,root.CFrame.RightVector
  local aim=root.Position
  if mode==1 then cam.CFrame=C(aim+back*30+V(0,4.5,0),aim)
  else
   local tail=path(clock-.82).Position
   local mid=aim:Lerp(tail,.44)
   cam.CFrame=C(mid+side*math.max(29,(aim-tail).Magnitude*.36)+V(0,16,0)+back*10,mid)
  end
 end
 p.status={state=state,mode=mode,phase=phase,clock=clock,cow=show,dt=dt}
end
rs:BindToRenderStep("BeamRingsLocalReview",Enum.RenderPriority.Last.Value-1,function(dt)
 local ok,err=pcall(step,dt)
 if not ok then p.error=tostring(err) end
end)
p.error=nil
return "ready"
