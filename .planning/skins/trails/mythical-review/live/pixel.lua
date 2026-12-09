local p=_G.PXTest
local rs=game:GetService("RunService")
local input=game:GetService("UserInputService")
local player=game.Players.LocalPlayer
local id=tostring(player.UserId)
local ship=p.ship
local V,C=Vector3.new,CFrame.new
local palette={Color3.fromRGB(255,6,166),Color3.fromRGB(0,215,255),Color3.fromRGB(255,197,0)}
local function ease(t) t=math.clamp(t,0,1) return t*t*(3-2*t) end
if p.stop then p.stop() end
local folder=Instance.new("Folder",workspace) folder.Name="PixelBurstLocalReview"
ship.Parent=folder
local function face(top)
 local img=game.AssetService:CreateEditableImage({Size=Vector2.new(64,64)})
 local buf=buffer.create(64*64*4)
 for y=0,63 do for x=0,63 do
  local u,v=math.abs((x-31.5)/32),math.abs((y-31.5)/32)
  local r=math.max(u,v)
  local edge=math.exp(-45*(1-r))
  local glow=math.exp(-(top and 21 or 4)*r*r)
  local white=top or r>.93
  local a=white and math.min(1,.9*edge+(top and glow or 0)) or .38*(1-glow)
  local k=4*(y*64+x)
  buffer.writeu32(buf,k,(white and 16777215 or 0)+math.floor(a*255)*16777216)
 end end
 img:WritePixelsBuffer(Vector2.zero,img.Size,buf)
 return img
end
local top,side=face(true),face(false)
p.faces={top,side}
local function part(detailed)
 local o=Instance.new("Part")
 o.Anchored=true o.CanCollide=false o.CanQuery=false o.CanTouch=false o.CastShadow=false
 o.Material=Enum.Material.Neon
 if detailed then
  for _,f in Enum.NormalId:GetEnumItems() do
   local d=Instance.new("Decal")
   d.Face=f d.ColorMapContent=Content.fromObject(f==Enum.NormalId.Top and top or side) d.Parent=o
  end
 end
 o.Parent=folder
 return o
end
local holder=part(false) holder.Transparency=1 holder.Size=V(.01,.01,.01)
local function attach(x)
 local a=Instance.new("Attachment",holder) a.Position=V(x,0,0) return a
end
local line=Instance.new("Trail",holder)
line.Attachment0=attach(-.035) line.Attachment1=attach(.035) line.FaceCamera=true
line.Color=ColorSequence.new(palette[2]) line.Lifetime=1 line.LightEmission=.75 line.LightInfluence=0
line.Transparency=NumberSequence.new(.05,1) line.WidthScale=NumberSequence.new(1,0)
local dust={}
for i,col in palette do
 local e=Instance.new("ParticleEmitter",attach(0))
 e.Enabled=false e.Texture="rbxasset://textures/particles/SquareParticle.png"
 e.Color=ColorSequence.new(col) e.LightInfluence=0 e.LightEmission=.32
 e.Rate=350 e.Lifetime=NumberRange.new(1) e.Speed=NumberRange.new(.3,2.1)
 e.SpreadAngle=Vector2.new(180,180) e.Rotation=NumberRange.new(0,90) e.RotSpeed=NumberRange.new(-90,90)
 e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.082,.035),NumberSequenceKeypoint.new(.44,.068,.03),NumberSequenceKeypoint.new(1,0)})
 e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.03),NumberSequenceKeypoint.new(.72,.08),NumberSequenceKeypoint.new(1,1)})
 table.insert(dust,e)
end
local haze=Instance.new("ParticleEmitter",attach(0))
haze.Enabled=false haze.Texture="rbxasset://textures/particles/smoke_main.dds" haze.Rate=210
haze.Lifetime=NumberRange.new(1) haze.Speed=NumberRange.new(0) haze.LightEmission=.65 haze.LightInfluence=0
haze.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.86),NumberSequenceKeypoint.new(.12,2.5),NumberSequenceKeypoint.new(.55,2.4),NumberSequenceKeypoint.new(1,0)})
haze.Transparency=NumberSequence.new(.88,1) haze.Color=ColorSequence.new(Color3.fromRGB(54,193,255),Color3.fromRGB(209,75,255))
table.insert(dust,haze)
local pools={{},{}}
local used={0,0}
local objects,frames={},{}
local function cube(cf,size,col,detailed,alpha)
 if size<.018 then return end
 local k=detailed and 1 or 2
 local i=used[k]+1 used[k]=i
 local o=pools[k][i]
 if not o then o=part(detailed) pools[k][i]=o end
 if math.abs(o.Size.X-size)>.003 then o.Size=Vector3.one*size end
 o.Transparency=alpha or 0
 if o.Color~=col then o.Color=col end
 objects[#objects+1]=o frames[#frames+1]=cf
end
local history={}
local hidden={}
local mode=0
local key=input.InputBegan:Connect(function(i,processed)
 if not processed and i.KeyCode==Enum.KeyCode.J then mode=(mode+1)%3 p.mode=mode end
end)
p.setView=function(v) mode=v p.mode=v end
local function restore()
 for o,v in hidden do if o.Parent then o.LocalTransparencyModifier=v end end
 table.clear(hidden)
end
p.stop=function()
 rs:UnbindFromRenderStep("PixelBurstLocalReview")
 key:Disconnect() restore() ship.Parent=nil folder:Destroy()
end
local last,clock,active=nil,0,false
local function emit(t,prev,now,dt,g,rate,kind)
 for j=math.floor((t-dt)*rate)+1,math.floor(t*rate) do
  local born=j/rate
  local cf=prev:Lerp(now,math.clamp(1-(t-born)/dt,0,1))
  local r=Random.new(j*997+kind*31)
  history[#history+1]={born,cf,g,kind,j,r:NextNumber(-1,1),r:NextNumber(-1,1),r:NextNumber(),r:NextNumber()}
 end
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
  ship.CFrame=root.CFrame*C(0,1.30257,0)
 elseif next(hidden) then restore() end
 local flying=visible and state=="FLYING"
 local now=visible and root.CFrame*C(0,.631,7.468)
 if flying then holder.CFrame=now end
 if not not flying~=active then
  active=not not flying
  line.Enabled=active line:Clear()
  for _,e in dust do e.Enabled=active e:Clear() end
 end
 table.clear(objects) table.clear(frames)
 local old1,old2=used[1],used[2] used[1]=0 used[2]=0
 if not flying or not last or dt>.3 or (last.Position-now.Position).Magnitude>65 then
  table.clear(history) last=flying and now or nil clock=0
 else
  clock+=dt
  local speed=(last.Position-now.Position).Magnitude/math.max(dt,.001)
  local g=1+.30*math.clamp((speed-105)/42,0,1)
  emit(clock,last,now,dt,g,16,1)

  emit(clock,last,now,dt,g,420,3)
  emit(clock,last,now,dt,g,780,4)
  last=now
  local keep=0
  for _,q in history do
   local a=clock-q[1] local cf,s,k,j,x,y,z,w=q[2],q[3],q[4],q[5],q[6],q[7],q[8],q[9]
   if a>=1 or (k==4 and a>.21) then continue end
   keep+=1 history[keep]=q
   local col=palette[(k==1 and -j or j)%3+1]
   local fade=1-ease((a-.48)/.52)
   if k==1 then
    -- Four founders orbit an irregular centre. Each division starts
    -- with coincident children, then separates them as their size falls.
    for n=1,4 do
     local seed=j*7.129+n*13.37
     local function wave(h) return math.sin(seed*h+h*3.17) end
     local theta=j*2.4+n*1.5708+.27*wave(2)
     local age=a/(.91+.08*wave(3))
     if age>=1 then continue end
     local radius=(.44+.10*wave(4)+.45*age)*s
     local origin=V(math.cos(theta)*radius+.16*x,math.sin(theta)*radius+.16*y,.57*wave(5)+.22*wave(6)*age)
     local size=(.35+.055*wave(7))*s
     local opacity=ease((age-.025*(1+wave(8)))/.115)*(1-ease((age-.60)/.40))
     local tint=palette[(j+n+(n==4 and j%3 or 0))%3+1]
     local function divide(pos,d,level,key)
      local angle=theta+level*1.96+math.sin(key*4.3)*1.6
      local split=.19+(level-1)*.24+.078*math.sin(key*7.13)
      if level<=3 and age>split then
       local f=ease((age-split)/.14)
       local offset=V(math.cos(angle),math.sin(angle),.7*math.sin(key*2.7))*d*(.48*f+.82*(age-split))
       local child=d*(1-.33*f)
       divide(pos+offset,child,level+1,key+2.41)
       divide(pos-offset,child,level+1,key-1.71)
      else
       local light=opacity*(.88+.12*math.cos(age*12+seed))
       if light>.015 then
        cube(cf*C(pos)*CFrame.Angles(.17,.24+age*.31,.13*wave(9)),1.50*d*(1-.32*ease((age-.76)/.24)),tint,false,1-light)
       end
      end
     end
     divide(origin,size,1,seed)
    end
   else
    local radius=(.32+.93*ease(a/.085))*fade
    local d=(k==4 and (.045+.10*z)*(1-ease(a/.20)) or (.055+.13*z*z)*fade)*s
    cube(cf*C((x<0 and -1 or 1)*(.42+.58*math.abs(x))*radius,y*radius*.73,0)*CFrame.Angles(j+a*2,w*6+a,0),d,col,false)
   end
  end
  for i=#history,keep+1,-1 do history[i]=nil end
  if mode>0 then
   local cam=workspace.CurrentCamera
   local back=root.CFrame.ZVector
   local side=root.CFrame.RightVector
   local up=Vector3.yAxis
   local aim=now.Position-back*4
   if mode==1 then cam.CFrame=C(aim+back*30+up*4.5,aim)
   else
    local endPos=history[1] and history[1][2].Position or now.Position+back*100
    local mid=root.Position:Lerp(endPos,.39)
    cam.CFrame=C(mid+side*math.max(27,(root.Position-endPos).Magnitude*.31)+up*16+back*11,mid)
   end
  end
 end
 for k,n in {old1,old2} do
  for i=used[k]+1,n do objects[#objects+1]=pools[k][i] frames[#frames+1]=C(0,-5000,0) end
 end
 if #objects>0 then workspace:BulkMoveTo(objects,frames,Enum.BulkMoveMode.FireCFrameChanged) end
 p.status={state=state,count=used[1]+used[2],mode=mode,dt=dt,position=tostring(ship.Position),clock=clock}
end
rs:BindToRenderStep("PixelBurstLocalReview",Enum.RenderPriority.Last.Value-1,function(dt)
 local ok,err=pcall(step,dt)
 if not ok then p.error=tostring(err) end
end)
p.error=nil
return "ready"
