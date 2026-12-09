-- Local Mech study. Two warm vents, rolling steam and the original FBX pieces.
local p=_G.PXTest
if p.stop then p.stop() end
local rs=game:GetService("RunService")
local id=tostring(game.Players.LocalPlayer.UserId)
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local rgb=Color3.fromRGB
local white=rgb(255,255,255)
local function smooth(x) x=math.clamp(x,0,1) return x*x*(3-2*x) end
local folder=Instance.new("Folder",workspace)
folder.Name="MechSteamLocalReview"
local ship=p.mech.ship
ship.Color=white ship.Transparency=1 ship.Parent=folder
local function part(size,color)
 local o=Instance.new("Part")
 o.Size=size o.Color=color o.Material=Enum.Material.Neon
 o.Anchored=true o.CanCollide=false o.CanTouch=false o.CanQuery=false o.CastShadow=false
 o.Transparency=1 o.Parent=folder
 return o
end
local anchor=part(V(.01,.01,.01),white)
local vents={}
for _,side in {-1,1} do
 local rim=part(V(.53,.46,.045),rgb(255,105,8))
 local hot=part(V(.39,.31,.055),rgb(255,211,101))
 local light=Instance.new("PointLight",hot)
 light.Color=rgb(255,141,42) light.Range=2.2 light.Brightness=2.5
 table.insert(vents,{side=side,rim=rim,hot=hot,light=light})
end
-- Integrate light through irregular lobes. The tops catch sky light and the
-- lower halves stay cool grey. Several rotations overlap along each vent.
local function cloud(seed)
 local n=96
 local img=game.AssetService:CreateEditableImage({Size=Vector2.new(n,n)})
 local buf=buffer.create(n*n*4)
 local lobes={{0,0,.56}}
 for j=1,6 do
  local a=j*1.047+seed
  table.insert(lobes,{.36*math.cos(a),.32*math.sin(a),.27+.11*math.sin(seed*5+j*3.7)})
 end
 local function density(x,y)
  local warp=.16*math.noise(x*3,y*3,seed)+.058*math.noise(x*9,y*9,seed+.7)
  local h=0
  for _,l in lobes do
   local r=l[3]+warp
   local q=r*r-(x-l[1])^2-(y-l[2])^2
   h=math.max(h,q)
  end
  return math.sqrt(h)
 end
 for y=0,n-1 do
  for x=0,n-1 do
   local u,v=(x+.5)*2/n-1,(y+.5)*2/n-1
   local h=density(u,v)
   local slope=density(u+.075,v+.13)-density(u-.075,v-.13)
   local light=math.clamp(.51-.49*v-.9*slope+.14*math.noise(6*u,6*v,seed),0,1)
   local alpha=smooth(h/.35)*smooth((1-math.max(math.abs(u),math.abs(v)))/.14)
   local k=4*(y*n+x)
   buffer.writeu8(buf,k,132+123*light)
   buffer.writeu8(buf,k+1,145+110*light)
   buffer.writeu8(buf,k+2,168+87*light)
   buffer.writeu8(buf,k+3,255*alpha)
  end
 end
 img:WritePixelsBuffer(Vector2.zero,img.Size,buf)
 return img
end
p.clouds=p.clouds or {cloud(.32),cloud(1.67),cloud(3.44)}
local steam={}
for i=1,252 do
 local at=Instance.new("Attachment",anchor)
 local b=Instance.new("BillboardGui",at)
 b.Enabled=false b.LightInfluence=0 b.Brightness=1.22
 local img=Instance.new("ImageLabel",b)
 img.BackgroundTransparency=1 img.Size=UDim2.fromScale(1,1)
 img.ImageContent=Content.fromObject(p.clouds[i%3+1])
 steam[i]={at=at,b=b,img=img}
end
-- Keep Claude's geometry. Shade the bore and the thread valleys so the
-- silhouettes remain readable against pale steam at chase distance.
local function steel(asset,nut)
 local m=asset.em
 local swatches={}
 local function shade(n)
  n=math.clamp(math.floor(n+.5),0,15)
  if not swatches[n] then
   swatches[n]=m:AddColor(rgb(43,53,73):Lerp(rgb(249,251,255),n/15),1)
  end
  return swatches[n]
 end
 for _,face in m:GetFaces() do
  local ids=m:GetFaceVertices(face)
  local a,b,c=m:GetPosition(ids[1]),m:GetPosition(ids[2]),m:GetPosition(ids[3])
  local normal=(b-a):Cross(c-a).Unit
  local centre=(a+b+c)/3
  local radial=nut and V(centre.X,0,centre.Z) or V(centre.X,centre.Y,0)
  local endFace=math.abs(nut and normal.Y or normal.Z)>.85
  local level=endFace and 15 or 10+4*math.sin(3*normal.X+5*normal.Y+2*normal.Z)
  if nut and normal:Dot(radial)<-.03 then level=1 end
  if not nut and not endFace and radial.Magnitude<.112 then level*=.68 end
  local colors={}
  for j,id in ids do
   local v=m:GetPosition(id)
   colors[j]=shade(level+(v.X+v.Y+v.Z)*3)
  end
  m:SetFaceColors(face,colors)
 end
end
if not p.steel then steel(p.nut,true) steel(p.screw_bolt,false) p.steel=true end
local hardware={}
for i=1,24 do
 local nut=i%2==0
 local o=(nut and p.nut or p.screw_bolt).ship:Clone()
 o.Name=nut and "Nut" or "Bolt"
 o.TextureContent=Content.none o.Material=Enum.Material.SmoothPlastic
 o.Color=white o.Reflectance=.10 o.CastShadow=false
 o.Transparency=1 o.Parent=folder
 hardware[i]={o=o,nut=nut,size=o.Size}
end
local sparks={}
for i=1,64 do
 local o=part(V(.039,.039,.18),rgb(255,143,29))
 local b=Instance.new("BillboardGui",o)
 b.Size=UDim2.fromScale(.52,.52) b.LightInfluence=0 b.Enabled=false
 local halo=Instance.new("ImageLabel",b)
 halo.Size=UDim2.fromScale(1,1) halo.BackgroundTransparency=1
 halo.Image="rbxasset://textures/particles/smoke_main.dds"
 halo.ImageColor3=rgb(255,118,16)
 sparks[i]={o=o,b=b,halo=halo}
end
local hidden,history={},{}
local mode,clock,travel=0,0,0
local function restore()
 for o,v in hidden do if o.Parent then o.LocalTransparencyModifier=v end end
 table.clear(hidden)
end
local function reset()
 clock=0 travel=0 table.clear(history)
 for _,s in steam do s.b.Enabled=false end
 for _,h in hardware do h.o.Transparency=1 end
 for _,s in sparks do s.o.Transparency=1 s.b.Enabled=false end
end
local key=game:GetService("UserInputService").InputBegan:Connect(function(i,processed)
 if not processed and i.KeyCode==Enum.KeyCode.J then mode=(mode+1)%3 end
end)
p.setView=function(v) mode=v end
p.stop=function()
 rs:UnbindFromRenderStep("MechSteamLocalReview")
 key:Disconnect() restore() ship.Parent=nil folder:Destroy()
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
local LENGTH=52
local function fade(d,age)
 return (1-smooth((d-19)/(LENGTH-19)))*(1-smooth((age-.65)/.35))
end
local function draw()
 local eye=workspace.CurrentCamera.CFrame.Position
 local total=0
 for i,s in steam do
  local side=i%2==0 and 1 or -1
  local d=((i-1)*.21+clock*26)%(#steam*.21)
  local cf,age=path(d)
  s.b.Enabled=cf~=nil and d<LENGTH
  if s.b.Enabled then
   local grow=smooth(d/8)
   local curl=d*.79-clock*4+i*.07
   local r=.05+.20*grow
   local x=side*(.46+.17*grow)+r*math.sin(curl+i*4.7)
   local y=r*math.cos(curl+i*3.2)+.16*math.sin(.46*d-clock*2)*grow
   local pos=cf:PointToWorldSpace(V(x,y,0))
   s.at.WorldPosition=pos+(pos-eye).Unit*1.35
   local size=(.73+.98*smooth(d/5)+.65*smooth(d/36))*(1+.13*math.sin(i*7.21+d*.6))
   s.b.Size=UDim2.fromScale(size,size*.95)
   s.img.Rotation=28*math.sin(i*3.6+clock*1.5)
   s.img.ImageColor3=rgb(255,201,144):Lerp(white,smooth(d/1.6))
   s.img.ImageTransparency=1-(.61-.25*grow)*smooth(d/.55)*fade(d,age)
  end
 end
 for i,h in hardware do
  local d=((i-1)*2.85+clock*24+.54*math.sin(i*2.13))%(#hardware*2.85)
  local cf,age=path(d)
  if cf and d<LENGTH then
   local side=(i%4<2) and 1 or -1
   local x=side*(.46+(.28+.43*math.sin(i*5.1))*smooth(d/7))
   local y=.25+.40*math.sin(i*7.4)-.00072*d*d
   local spin=i*4.18+d*(.19+.055*math.sin(i))
   local orientation=h.nut and A(1.13+.67*math.sin(spin),spin*.39,spin) or A(spin,.6*math.sin(spin),spin*.85)
   h.o.CFrame=cf*C(x,y,d*.001)*orientation
   local scale=(h.nut and .68 or 1.02)*(1+.14*math.sin(i*4.1))
   h.o.Size=h.size*scale*(.52+.48*smooth(d/1.9))
   h.o.Transparency=1-smooth(d/1.2)*fade(d,age)
   if d<15 then total+=1 end
  else h.o.Transparency=1 end
 end
 for i,s in sparks do
  local d=(i*.87+clock*(31+i%7))%(#sparks*.87)
  local cf,age=path(d)
  s.b.Enabled=cf~=nil and d<29
  if s.b.Enabled then
   local a=i*2.4
   local r=.18+(.8+.64*math.sin(i*7.2))*smooth(d/5)
   local x=(i%2==0 and .46 or -.46)+r*math.cos(a)
   local y=r*math.sin(a)-d*.012
   local f=smooth(d/.5)*(1-smooth((d-5)/24))*(.74+.26*math.sin(clock*19+i))
   s.o.CFrame=cf*C(x,y,0)*A(-y*.13,x*.13,0)
   s.o.Size=V(.048,.048,.15+.17*f)
   s.o.Color=rgb(255,84,9):Lerp(rgb(255,178,46),f)
   s.o.Transparency=1-f s.halo.ImageTransparency=1-.81*f
  else s.o.Transparency=1 end
 end
 return total
end

local function step(dt)
 local planes=workspace:FindFirstChild("Planes")
 local plane=planes and planes:FindFirstChild(id)
 local root=plane and plane:FindFirstChild("Root")
 local app=plane and plane:FindFirstChild("Appearance")
 local state=plane and plane:GetAttribute("State")
 local visible=root and app and not plane:GetAttribute("InHand") and (state=="DESK" or state=="FLYING" or state=="TAKEOFF")
 ship.Transparency=visible and 0 or 1
 if visible then ship.CFrame=root.CFrame end
 if visible then
  for _,o in app:GetDescendants() do
   if o:IsA("BasePart") or o:IsA("Decal") then
    if hidden[o]==nil then hidden[o]=o.LocalTransparencyModifier end
    o.LocalTransparencyModifier=1
   end
  end
 elseif next(hidden) then restore() end
 local flying=visible and state=="FLYING" or false
 for _,v in vents do
  v.rim.Transparency=flying and 0 or 1
  v.hot.Transparency=flying and 0 or 1
  v.light.Enabled=flying
  if flying then
   v.rim.CFrame=root.CFrame*C(v.side*.46,1.46,7.28)
   v.hot.CFrame=v.rim.CFrame
  end
 end
 local count=0
 if flying then
  local now=root.CFrame*C(0,1.46,7.31)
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
    local tail=(path(math.min(49,travel-history[1].s)) or history[1].cf).Position
    local mid=aim:Lerp(tail,.39)
    cam.CFrame=C(mid+root.CFrame.RightVector*math.max(17,(aim-tail).Magnitude*.38)+V(0,9,0)+back*5,mid)
   end
  end
  count=draw()
 elseif #history>0 then reset() end
 p.status={state=state,mode=mode,clock=clock,nearPieces=count}
end
rs:BindToRenderStep("MechSteamLocalReview",Enum.RenderPriority.Last.Value-1,function(dt)
 local ok,err=pcall(step,dt)
 if not ok then p.error=tostring(err) end
end)
p.error=nil
return "ready"
