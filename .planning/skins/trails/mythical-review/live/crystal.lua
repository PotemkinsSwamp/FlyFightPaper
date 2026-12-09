-- Shard Dust. Distances are measured back from the outlet along the flight path.
local p=_G.PXTest
if p.stop then p.stop() end
local rs=game:GetService("RunService")
local id=tostring(game.Players.LocalPlayer.UserId)
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local rgb=Color3.fromRGB
local white=rgb(255,255,255)
local function smooth(x) x=math.clamp(x,0,1) return x*x*(3-2*x) end
local palette={rgb(26,255,255),rgb(11,176,255),rgb(64,75,255),rgb(156,44,255),rgb(255,73,206)}
local function tint(d)
 local q=math.clamp(d/3.35,0,3.999)
 local k=math.floor(q)
 return palette[k+1]:Lerp(palette[k+2],q-k)
end
local folder=Instance.new("Folder",workspace)
folder.Name="ShardDustLocalReview"
for _,m in {p.crystal,p.stones} do
 m.ship.Color=white m.ship.Transparency=1 m.ship.Parent=folder
 -- Refresh the local texture after transferring the model between Play previews.
 local img=m.img
 local copy=game.AssetService:CreateEditableImage({Size=img.Size})
 copy:WritePixelsBuffer(Vector2.zero,img.Size,img:ReadPixelsBuffer(Vector2.zero,img.Size))
 m.img=copy m.ship.TextureContent=Content.fromObject(copy)
end
local anchor=Instance.new("Part")
anchor.Anchored=true anchor.CanCollide=false anchor.CanQuery=false anchor.CanTouch=false
anchor.Transparency=1 anchor.Size=V(.01,.01,.01) anchor.Parent=folder
local light=Instance.new("PointLight",anchor)
light.Range=3.6 light.Brightness=2 light.Color=palette[1]
local function billboard(parent)
 if parent==anchor then parent=Instance.new("Attachment",anchor) end
 local b=Instance.new("BillboardGui")
 b.LightInfluence=0 b.AlwaysOnTop=false b.Enabled=false b.Parent=parent
 return b
end
local function image(b,texture)
 local i=Instance.new("ImageLabel")
 i.BackgroundTransparency=1 i.Size=UDim2.fromScale(1,1)
 i.Image="rbxasset://textures/particles/"..texture
 i.Parent=b
 return i
end
local function star(parent)
 local b=billboard(parent)
 local halo=image(b,"smoke_main.dds")
 halo.ImageTransparency=.18
 for _,dim in {{.055,1},{.79,.055},{.24,.24}} do
  local f=Instance.new("Frame")
  f.AnchorPoint=Vector2.new(.5,.5) f.Position=UDim2.fromScale(.5,.5)
  f.Size=UDim2.fromScale(dim[1],dim[2]) f.BorderSizePixel=0 f.BackgroundColor3=white
  if dim[1]==dim[2] then f.Rotation=45 end
  local min=Instance.new("UISizeConstraint",f) min.MinSize=Vector2.new(1,1)
  f.Parent=b
 end
 return b
end
-- Overlapping broad colour fields. Their transitions rotate through the mist.
-- Sample the near section more closely because it fills the player's view.
local mist={}
local distance=0
while distance<155 do
 local row={d=distance}
 for k=1,5 do
  local b=billboard(anchor)
  local i=image(b,"smoke_main.dds")
  row[k]={b=b,i=i}
 end
 table.insert(mist,row)
 distance+=distance<18 and .30 or .85
end
p.chip.ship.TextureContent=Content.fromObject(p.crystal.img)
local chips={}
for i=1,164 do
 local o=p.chip.ship:Clone()
 o.CastShadow=false o.Transparency=1 o.Parent=folder
 o.Color=rgb(201,204,222)
 o.Reflectance=0
 chips[i]={o=o,size=o.Size}
end
local glitter={}
for i=1,140 do
 local b=billboard(anchor)
 local dot=image(b,"smoke_main.dds")
 glitter[i]={b=b,i=dot,star=i%5==0 and star(anchor) or nil}
end
local hidden,history={},{}
local mode,clock,travel=0,0,0
local function restore()
 for o,v in hidden do if o.Parent then o.LocalTransparencyModifier=v end end
 table.clear(hidden)
end
local function reset()
 clock=0 travel=0 table.clear(history)
 for _,row in mist do for k=1,5 do row[k].b.Enabled=false end end
 for _,v in chips do v.id=nil v.o.Transparency=1 end
 for _,v in glitter do v.b.Enabled=false if v.star then v.star.Enabled=false end end
end
local key=game:GetService("UserInputService").InputBegan:Connect(function(i,processed)
 if not processed and i.KeyCode==Enum.KeyCode.J then mode=(mode+1)%3 end
end)
p.setView=function(v) mode=v end
p.stop=function()
 rs:UnbindFromRenderStep("ShardDustLocalReview")
 key:Disconnect() restore()
 p.crystal.ship.Parent=nil p.stones.ship.Parent=nil
 folder:Destroy()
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
-- Two broad coloured lobes orbit the same centre. A soft outer layer
-- shares each lobe's colour. Glitter follows the very same 3D curves.
local function helix(d,side)
 local a=d*.80-clock*1.85+side*math.pi
 local width=.40+.60*smooth(d/4.8)
 local offset=V(math.cos(a),math.sin(a),0)*(.84*width)
 local cool=math.min(d*.52,10.3)
 local warm=math.min(d*1.72,13.4)
 local color=tint(side==0 and cool or warm)
 return offset,color,width,a
end
local function aura()
 local camera=workspace.CurrentCamera.CFrame
 local eye=camera.Position
 for _,row in mist do
  local d=row.d
  local cf,age=path(d)
  local fade=age and (1-smooth((age-.58)/.42)) or 0
  if cf and (cf.Position-eye):Dot(camera.LookVector)<-3 then fade=0 end
  if fade<.01 then
   if row[1].b.Enabled then for k=1,5 do row[k].b.Enabled=false end end
   continue
  end
  for k=1,5 do
   local b,i=row[k].b,row[k].i
   local core,outer=k==1,k>3
   local offset,color,wide,a=helix(d,k%2)
   if core then offset=Vector3.zero color=tint(d) end
   local pos=cf:PointToWorldSpace(offset)
   b.Enabled=true
   b.Parent.WorldPosition=pos+(pos-eye).Unit*(core and 1.8 or .72)
   local width=(core and 2.65 or outer and 2.12 or 1.06)*wide*(d>18 and 1.22 or 1)
   b.Size=UDim2.fromScale(width,width)
   i.Rotation=math.deg(a*.29)
   i.ImageColor3=color
   local opacity=core and .10 or outer and .18 or .60
   i.ImageTransparency=1-fade*opacity*(d>18 and 1.7 or 1)
  end
 end
 for j,v in glitter do
  local d=(j*.173+clock*(4.4+(j%5)*.28))%24
  local cf=path(d)
  local pulse=.24+.76*(.5+.5*math.sin(j*31+clock*(4+j%5)))^3
  pulse*=smooth(d/.55)*(1-smooth((d-20)/4))
  v.b.Enabled=cf~=nil and pulse>.02
  if v.star then v.star.Enabled=v.b.Enabled and pulse>.40 end
  if v.b.Enabled then
   local offset,color,wide,a=helix(d,j%2)
   local angle=j*2.4+a
   local scatter=V(math.cos(angle),math.sin(angle),0)*wide*(.06+.36*((j*37)%101)/100)
   local pos=cf:PointToWorldSpace(offset+scatter)
   v.b.Parent.WorldPosition=pos+(eye-pos).Unit*.36
   if v.star then
    v.star.Parent.WorldPosition=v.b.Parent.WorldPosition
    local span=.24*pulse
    v.star.Size=UDim2.fromScale(span,span)
   end
   local w=.085+.135*pulse
   v.b.Size=UDim2.fromScale(w,w)
   v.i.ImageColor3=color:Lerp(white,.86)
   v.i.ImageTransparency=1-math.sqrt(pulse)
  end
 end
end
local function fragments()
 -- Keep about 17 chips in the first 15 studs regardless of flight speed.
 local newest=math.floor(travel/.86)
 local count=0
 for j=newest-math.min(newest,#chips-1),newest do
  local v=chips[j%#chips+1]
  local d=travel-j*.86
  local cf,age=path(d)
  if cf and age<1 and (d<25 or j%2==0) then
   if v.id~=j then
    local r=Random.new(1709*j+51)
    v.id=j v.a=j*2.4+r:NextNumber(-.55,.55)
    v.radius=r:NextNumber(.40,1.22)
    v.spin=r:NextNumber(2,5)*(j%2==0 and 1 or -1)
    v.scale=r:NextNumber(.37,.72)
    end
   local fade=smooth(d/.85)*(1-smooth((age-.62)/.38))*(j%2==0 and 1 or 1-smooth((d-16)/9))
   local r=v.radius*(.37+.63*smooth(d/4))
   local t=v.a+age*.61
   local pos=V(r*math.cos(t),r*.74*math.sin(t)-.32*age*age,0)
   local spin=v.spin*age
   v.o.CFrame=cf*C(pos)*A(v.a+spin,1.7*v.a+spin*.82,v.a*.47-spin*.5)
   v.o.Size=v.size*v.scale*(.56+.44*fade)
   v.o.Transparency=1-fade
   if d<15 then count+=1 end
  else v.o.Transparency=1 end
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
 for _,m in {p.crystal,p.stones} do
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
  local now=root.CFrame*C(0,.091,7.90)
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
  aura()
  count=fragments()
 elseif #history>0 then reset() end
 p.status={state=state,mode=mode,clock=clock,nearChips=count}
end
rs:BindToRenderStep("ShardDustLocalReview",Enum.RenderPriority.Last.Value-1,function(dt)
 local ok,err=pcall(step,dt)
 if not ok then p.error=tostring(err) end
end)
p.error=nil
return "ready"
