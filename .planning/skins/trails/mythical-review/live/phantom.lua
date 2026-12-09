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
end
local anchor=Instance.new("Part")
anchor.Anchored=true anchor.CanCollide=false anchor.CanQuery=false anchor.CanTouch=false
anchor.Transparency=1 anchor.Size=V(.01,.01,.01) anchor.Parent=folder
local light=Instance.new("PointLight",anchor)
light.Range=4 light.Brightness=1.1 light.Color=Color3.fromRGB(58,250,45)
if not p.field then
 p.field=assets:CreateEditableImage({Size=Vector2.new(256,1024)})
 p.field:WritePixelsBuffer(Vector2.zero,p.field.Size,buffer.fromstring(table.concat(p.smoke)))
 p.smoke=nil
end
if p.veil then
 p.outer=assets:CreateEditableImage({Size=Vector2.new(256,1024)})
 p.outer:WritePixelsBuffer(Vector2.zero,p.outer.Size,buffer.fromstring(table.concat(p.veil)))
 p.veil=nil
end
-- Each layer has a full circumference. The same geometry is visible
-- from every direction, including along the flight path.
local N,M,LENGTH=60,9,38
local function volume(name,opacity,emission)
 local mesh=assert(assets:CreateEditableMesh(),"No editable mesh memory for "..name)
 local rows={}
 for i=0,N do
  local row={tint=mesh:AddColor(white,1)}
  rows[i]=row
  for j=0,M do
   local a=j*2*math.pi/M
   local v=j==M and row[0].v or mesh:AddVertex(V(math.cos(a),math.sin(a),LENGTH*i/N))
   row[j]={v=v,uv=mesh:AddUV(Vector2.new(j/M,i/N))}
  end
  if i>0 then
   local prev=rows[i-1]
   local function tri(a,b,c,ca,cb,cc)
    local f=mesh:AddTriangle(a.v,b.v,c.v)
    mesh:SetFaceUVs(f,{a.uv,b.uv,c.uv})
    mesh:SetFaceColors(f,{ca,cb,cc})
   end
   for j=0,M-1 do
    tri(prev[j],prev[j+1],row[j+1],prev.tint,prev.tint,row.tint)
    tri(prev[j],row[j+1],row[j],prev.tint,row.tint,row.tint)
   end
  end
 end
 local o=assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
 o.Name=name o.Anchored=true o.CanCollide=false o.CanTouch=false o.CanQuery=false o.CastShadow=false
 o.DoubleSided=true o.Color=white o.Transparency=1
 local surface=Instance.new("SurfaceAppearance")
 surface.AlphaMode=Enum.AlphaMode.Transparency
 local texture=(name=="Vapour" or name=="Countercurl") and p.outer or p.field
 surface.ColorMapContent=Content.fromObject(texture)
 surface.EmissiveMaskContent=Content.fromObject(texture)
 surface.EmissiveStrength=emission
 if name=="Curl" then surface.Color=Color3.fromRGB(72,174,162) end
 surface.Parent=o o.Parent=folder
 return {mesh=mesh,rows=rows,o=o,opacity=opacity}
end
local layers={volume("Spirit",.91,.83),volume("Curl",.64,.36),
 volume("Countercurl",.43,.26),volume("Vapour",.34,.18)}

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
for i=1,24 do
 local o=p.wisp.ship:Clone()
 o.Material=Enum.Material.Neon o.Color=white o.CastShadow=false
 o.Transparency=1 o.Parent=folder
 o.TextureContent=Content.none
 o.Color=Color3.fromRGB(106,255,65)
 local halo=Instance.new("BillboardGui",o)
 halo.LightInfluence=0 halo.Size=UDim2.fromScale(1.45,1.45)
 halo.StudsOffsetWorldSpace=V(0,.04,0)
 local soft=Instance.new("ImageLabel",halo)
 soft.Size=UDim2.fromScale(1,1) soft.BackgroundTransparency=1
 soft.Image="rbxasset://textures/particles/smoke_main.dds"
 soft.ImageColor3=Color3.fromRGB(111,255,69)
 soft.ImageTransparency=1
 local glow=Instance.new("PointLight",o)
 glow.Color=Color3.fromRGB(58,250,45) glow.Range=1.6 glow.Brightness=.65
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
 local t=d*.54-clock*6.4
 local grow=smooth(d/5)
 return V((.24*math.sin(t)+.12*math.sin(t*.53))*grow,.19*math.cos(t*.79)*grow,0),t
end
local function wake(now)
 local length=math.min(LENGTH,travel-history[1].s)
 for _,l in layers do l.o.CFrame=now l.o.Transparency=1-l.opacity end
 for i=0,N do
  local u=i/N
  local d=length*u
  local cf,age=path(d)
  if not cf then cf=history[1].cf age=1 end
  local relative=now:ToObjectSpace(cf)
  local offset,t=bend(d)
  local fade=smooth(d/1.9)*(1-smooth((d-14)/24))*(1-smooth((age-.6)/.4))
  local width=(.29+.71*smooth(d/5.4))*(1-.79*smooth((d-16)/22))
  if i==0 or i==N then width=0 fade=0 end
  for k,l in layers do
   local row=l.rows[i]
   local a=t*.85+(k-2)*math.pi+.36*math.sin(t*.71+k)
   local orbit=(k==2 or k==3) and .62 or .06
   local centre=offset+V(math.cos(a),math.sin(a),0)*(orbit*width)
   local radius=(k==1 and .53 or k==4 and 1.42 or .59)*width
   local v=d/(18+2*k)-(clock*(1.06+.07*k))%1
   l.mesh:SetColorAlpha(row.tint,fade)
   for j=0,M do
    local q=j/M
    if j<M then
     local angle=2*math.pi*q+.21*math.sin(t+k)
     local r=radius*(1+.19*math.sin(3*angle+t)+.15*math.cos(2*angle-t*.7+k))
     local point=centre+V(math.cos(angle)*r,math.sin(angle)*r*.91,0)
     l.mesh:SetPosition(row[j].v,relative:PointToWorldSpace(point))
    end
    l.mesh:SetUV(row[j].uv,Vector2.new(q+k*.21+.08*math.sin(a),v))
   end
  end
 end
end
local function drift()
 local count=0
 for i,w in wisps do
  local serial=math.floor((clock*21-i)/#wisps)*#wisps+i
  local age=clock-serial/21
  local d=age*(32+5*math.sin(serial*7))
  local cf=path(d)
  local visible=serial>=0 and age<1 and cf~=nil and d<LENGTH
  w.glow.Enabled=visible and serial%4==0
  if visible then
   local offset,t=bend(d)
   local peel=serial%4==0
   local angle=serial*2.4+age*2.3
   local radius=(.32+.64*smooth(d/5))*(peel and 1+1.04*smooth(d/14) or .60+.88*((serial*37)%101)/100)
   local pos=offset+V(math.cos(angle)*radius,math.sin(angle)*radius+.26*age,0)
   local flicker=.88+.08*math.sin(31*age+serial)+.04*math.sin(47*age)
   local fade=smooth(d/2.3)*(1-smooth((d-14)/23))*(1-smooth((age-.65)/.35))
   w.o.CFrame=cf*C(pos)*A(.26*math.sin(t+angle),.33*math.cos(angle),serial*.91+age*2)
   local scale=(peel and 1.45 or .83)+.21*math.sin(serial*4)
   w.o.Size=w.size*scale*flicker*(.48+.52*fade)
   w.o.Transparency=1-fade*flicker
   w.glow.Brightness=.35*fade*flicker
   w.soft.ImageTransparency=1-.53*fade*flicker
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
    local tail=(path(math.min(36,travel-history[1].s)) or history[1].cf).Position
    local mid=aim:Lerp(tail,.39)
    cam.CFrame=C(mid+root.CFrame.RightVector*math.max(17,(aim-tail).Magnitude*.38)+V(0,9,0)+back*5,mid)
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
