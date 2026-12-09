-- Spirit Wake. Continuous textured surfaces follow the last second of flight.
local p=_G.PXTest
if p.stop then p.stop() end
local rs=game:GetService("RunService")
local assets=game:GetService("AssetService")
local id=tostring(game.Players.LocalPlayer.UserId)
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local white=Color3.new(1,1,1)
local function smooth(x) x=math.clamp(x,0,1) return x*x*(3-2*x) end
local folder=Instance.new("Folder",workspace)
folder.Name="SpiritWakeLocalReview"
for _,m in {p.phantom,p.flames} do
 m.ship.Color=white m.ship.Transparency=1 m.ship.Parent=folder
 local img=m.img
 local copy=assets:CreateEditableImage({Size=img.Size})
 copy:WritePixelsBuffer(Vector2.zero,img.Size,img:ReadPixelsBuffer(Vector2.zero,img.Size))
 m.img=copy m.ship.TextureContent=Content.fromObject(copy)
end
local anchor=Instance.new("Part")
anchor.Anchored=true anchor.CanCollide=false anchor.CanQuery=false anchor.CanTouch=false
anchor.Transparency=1 anchor.Size=V(.01,.01,.01) anchor.Parent=folder
local light=Instance.new("PointLight",anchor)
light.Range=4 light.Brightness=1.1 light.Color=Color3.fromRGB(58,255,146)
if not p.field then
 p.field=assets:CreateEditableImage({Size=Vector2.new(256,1024)})
 p.field:WritePixelsBuffer(Vector2.zero,p.field.Size,buffer.fromstring(table.concat(p.smoke)))
 p.smoke=nil
end
local N=164
local function ribbon(name,opacity)
 local mesh=assets:CreateEditableMesh()
 local rows={}
 for i=0,N do
  local row={}
  rows[i]=row
  row.tint=mesh:AddColor(white,1)
  for j=0,1 do
   row[j]={v=mesh:AddVertex(V((j-.5)*4,.001*i,i)),uv=mesh:AddUV(Vector2.new(j,i/N))}
  end
  if i>0 then
   local prev=rows[i-1]
   local function tri(a,b,c,ca,cb,cc)
    local f=mesh:AddTriangle(a.v,b.v,c.v)
    mesh:SetFaceUVs(f,{a.uv,b.uv,c.uv})
    mesh:SetFaceColors(f,{ca,cb,cc})
   end
   tri(prev[0],row[0],row[1],prev.tint,row.tint,row.tint)
   tri(prev[0],row[1],prev[1],prev.tint,row.tint,prev.tint)
  end
 end
 local o=assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
 o.Name=name o.Anchored=true o.CanCollide=false o.CanTouch=false o.CanQuery=false o.CastShadow=false
 o.DoubleSided=true o.Color=white o.Transparency=1
 local surface=Instance.new("SurfaceAppearance")
 surface.AlphaMode=Enum.AlphaMode.Transparency
 surface.ColorMapContent=Content.fromObject(p.field)
 surface.EmissiveMaskContent=Content.fromObject(p.field)
 surface.EmissiveStrength=1.14
 surface.Parent=o o.Parent=folder
 return {mesh=mesh,rows=rows,o=o,opacity=opacity}
end
local layers={ribbon("Shroud",.94),ribbon("Drift",.48)}
local function luminous(o,img,strength)
 local surface=Instance.new("SurfaceAppearance")
 surface.ColorMapContent=Content.fromObject(img)
 surface.EmissiveMaskContent=Content.fromObject(img)
 surface.EmissiveStrength=strength
 surface.Parent=o
end
local old=p.flames.ship:FindFirstChildOfClass("SurfaceAppearance")
if old then old:Destroy() end
luminous(p.flames.ship,p.flames.img,1.6)
local wisps={}
for i=1,7 do
 local o=p.wisp.ship:Clone()
 o.Material=Enum.Material.Neon o.Color=white o.CastShadow=false
 o.Transparency=1 o.Parent=folder
 luminous(o,p.wisp.img,4.5)
 local halo=Instance.new("BillboardGui",o)
 halo.LightInfluence=0 halo.Size=UDim2.fromScale(1.45,1.45)
 halo.StudsOffsetWorldSpace=V(0,.04,0)
 local soft=Instance.new("ImageLabel",halo)
 soft.Size=UDim2.fromScale(1,1) soft.BackgroundTransparency=1
 soft.Image="rbxasset://textures/particles/smoke_main.dds"
 soft.ImageColor3=Color3.fromRGB(79,255,154)
 soft.ImageTransparency=1
 local glow=Instance.new("PointLight",o)
 glow.Color=Color3.fromRGB(71,255,122) glow.Range=1.6 glow.Brightness=.65
 wisps[i]={o=o,size=o.Size,glow=glow,soft=soft}
end
local hidden,history={},{}
local mode,clock,travel=0,0,0
local function restore()
 for o,v in hidden do if o.Parent then o.LocalTransparencyModifier=v end end
 table.clear(hidden)
end
local function reset()
 clock=0 travel=0 table.clear(history)
 for _,l in layers do l.o.Transparency=1 end
 for _,w in wisps do w.o.Transparency=1 w.glow.Enabled=false w.soft.ImageTransparency=1 end
end
local key=game:GetService("UserInputService").InputBegan:Connect(function(i,processed)
 if not processed and i.KeyCode==Enum.KeyCode.J then mode=(mode+1)%3 end
end)
p.setView=function(v) mode=v end
p.stop=function()
 rs:UnbindFromRenderStep("SpiritWakeLocalReview")
 key:Disconnect() restore()
 p.phantom.ship.Parent=nil p.flames.ship.Parent=nil
 folder:Destroy()
 for _,l in layers do l.mesh:Destroy() end
end

-- Locate a distance on this second of flight, including through turns.
local function path(d)
 local target=travel-d
 if target<history[1].s then return nil end
 local lo,hi=1,#history
 while hi-lo>1 do
  local mid=math.floor((lo+hi)/2)
  if history[mid].s<target then lo=mid else hi=mid end
 end
 local a,b=history[lo],history[hi]
 local u=math.clamp((target-a.s)/math.max(.00001,b.s-a.s),0,1)
 return a.cf:Lerp(b.cf,u),clock-(a.t+(b.t-a.t)*u)
end
local function bend(d)
 local t=d*.58-clock*3.1
 local grow=smooth(d/6)
 return V((.31*math.sin(t)+.18*math.sin(t*.53))*grow,.20*math.cos(t*.79)*grow,0),t
end
local function wake(now)
 local eye=workspace.CurrentCamera.CFrame.Position
 local length=travel-history[1].s
 for _,l in layers do l.o.CFrame=now l.o.Transparency=1-l.opacity end
 local lastRight=nil
 for i=0,N do
  local u=i/N
  local d=length*(.24*u+.76*u*u)
  local cf,age=path(d)
  if not cf then cf=history[1].cf age=1 end
  local offset,t=bend(d)
  local centre=cf:PointToWorldSpace(offset)
  local view=eye-centre
  local right=cf.ZVector:Cross(view)
  if right.Magnitude<.01 then right=lastRight or cf.RightVector else right=right.Unit end
  if lastRight and right:Dot(lastRight)<0 then right=-right end
  lastRight=right
  local fade=smooth(d/2.6)*(1-smooth((age-.60)/.40))
  local width=(.34+.66*smooth(d/6))*(1-.68*smooth((age-.64)/.36))
  for k,l in layers do
   local row=l.rows[i]
   local outer=k==2
   local spread=(outer and 2.65 or 2.17)*width*(1+.12*math.sin(t*.82+k))
   local mid=centre+right*(outer and .37*math.sin(t*1.12) or 0)
   if outer then mid+=cf.UpVector*(.22*math.cos(t)-.13) end
   local axis=right+cf.UpVector*(.19*math.sin(t*.7+k))
   local v=d/(outer and 27 or 22)-(clock*(outer and .22 or .31))%1
   l.mesh:SetColorAlpha(row.tint,fade)
   for j=0,1 do
    l.mesh:SetPosition(row[j].v,now:PointToObjectSpace(mid+axis*((2*j-1)*spread)))
    l.mesh:SetUV(row[j].uv,Vector2.new(outer and 1-j or j,v))
   end
  end
 end
end
local function drift()
 local count=0
 for i,w in wisps do
  local serial=math.floor((clock*4-i)/#wisps)*#wisps+i
  local age=clock-serial/4
  local d=age*(30+5*math.sin(serial*7))
  local cf=path(d)
  local visible=serial>=0 and age<1 and cf~=nil
  w.glow.Enabled=visible
  if visible then
   local side=serial%2==0 and 1 or -1
   local offset,t=bend(d)
   local lift=smooth(age/.38)
   local flicker=.91+.06*math.sin(31*age+serial)+.03*math.sin(47*age)
   local fade=smooth(age/.17)*(1-smooth((age-.59)/.41))
   local x=side*(.48+2.12*lift+.15*math.sin(t))
   local y=.35*math.sin(serial*3.7)+.66*age+.14*math.cos(t)
   w.o.CFrame=cf*C(offset+V(x,y,0))*A(.24*math.sin(t),side*(.65-.44*lift),serial*.91+age)
   w.o.Size=w.size*(1.36+.18*math.sin(serial*4))*flicker*(.42+.58*fade)
   w.o.Transparency=1-fade*flicker
   w.glow.Brightness=.75*fade*flicker
   w.soft.ImageTransparency=1-.40*fade*flicker
   count+=1
  else w.o.Transparency=1 w.soft.ImageTransparency=1 end
 end
 return count
end
local function step(dt)
 local planes=workspace:FindFirstChild("Planes")
 local plane=planes and planes:FindFirstChild(id)
 local root=plane and plane:FindFirstChild("Root")
 local app=plane and plane:FindFirstChild("Appearance")
 local state=plane and plane:GetAttribute("State")
 local visible=root and app and not plane:GetAttribute("InHand") and (state=="DESK" or state=="FLYING" or state=="TAKEOFF")
 for _,m in {p.phantom,p.flames} do
  m.ship.Transparency=visible and 0 or 1
  if visible then m.ship.CFrame=root.CFrame end
 end
 if visible then
  for _,o in app:GetDescendants() do
   if o:IsA("BasePart") or o:IsA("Decal") then
    if hidden[o]==nil then hidden[o]=o.LocalTransparencyModifier end
    o.LocalTransparencyModifier=1
   end
  end
 elseif next(hidden) then restore() end
 local flying=visible and state=="FLYING" or false
 light.Enabled=flying
 local count=0
 if flying then
  local now=root.CFrame*C(0,.101,4.59)
  anchor.CFrame=now
  local delta=#history>0 and (now.Position-history[#history].cf.Position).Magnitude or 0
  if dt>.4 or delta>60 then reset() delta=0 end
  clock+=dt travel+=delta
  table.insert(history,{s=travel,t=clock,cf=now})
  while #history>2 and history[2].t<clock-1 do table.remove(history,1) end
  if mode>0 then
   local cam=workspace.CurrentCamera
   local aim,back=root.Position,root.CFrame.ZVector
   if mode==1 then cam.CFrame=C(aim+back*30+V(0,4.5,0),aim)
   else
    local tail=history[1].cf.Position
    local mid=aim:Lerp(tail,.39)
    cam.CFrame=C(mid+root.CFrame.RightVector*math.max(27,(aim-tail).Magnitude*.31)+V(0,16,0)+back*11,mid)
   end
  end
  wake(now)
  count=drift()
 elseif #history>0 then reset() end
 p.status={state=state,mode=mode,clock=clock,wisps=count}
end
rs:BindToRenderStep("SpiritWakeLocalReview",Enum.RenderPriority.Last.Value-1,function(dt)
 local ok,err=pcall(step,dt)
 if not ok then p.error=tostring(err) end
end)
p.error=nil
return "ready"
