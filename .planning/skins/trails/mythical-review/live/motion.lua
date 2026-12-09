-- Pose the original round 11 cloth weights on the local editable mesh.
local p=_G.PXTest
if p.stopMotion then p.stopMotion() end
local rs=game:GetService("RunService")
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local function vec(a) return V(a[1],a[2],a[3]) end
local function limit(v,r) return v.Magnitude>r and v.Unit*r or v end
local function approach(dt,tau) return 1-math.exp(-dt/tau) end
local rig=p.rig
local body,fire=p.phantom.em,p.flames.em
local ids,flameIds=body:GetVertices(),fire:GetVertices()
assert(#ids==3040 and #flameIds==4*rig.stride)
local cloth,flames,bones={},{},{}
for name,point in rig.bones do bones[name]=vec(point) end
for _,entry in rig.weights do
 local id=ids[entry[1]]
 table.insert(cloth,{id=id,rest=body:GetPosition(id),weights=entry[2]})
end
for i=1,4 do
 local root=vec(rig.anchors[i])
 local axis=V(math.sin(rig.yaw[i]),0,math.cos(rig.yaw[i]))
 local points={}
 local length=0
 for j=1,rig.stride do
  local id=flameIds[(i-1)*rig.stride+j]
  local rest=fire:GetPosition(id)
  local d=(rest-root):Dot(axis)
  length=math.max(length,d)
  points[j]={id=id,rest=rest,d=d}
 end
 assert(length>.1)
 for _,v in points do v.u=math.clamp(v.d/length,0,1) end
 local at=Instance.new("Attachment",p.flames.ship)
 local halo=Instance.new("BillboardGui",at)
 halo.LightInfluence=0 halo.Size=UDim2.fromScale(1.42,1.42)
 local soft=Instance.new("ImageLabel",halo)
 soft.Size=UDim2.fromScale(1,1) soft.BackgroundTransparency=1
 soft.Image="rbxasset://textures/particles/smoke_main.dds"
 soft.ImageColor3=Color3.fromRGB(94,255,79)
 flames[i]={root=root,axis=axis,points=points,lag=Vector3.zero,velocity=Vector3.zero,halo=at,soft=soft}
end
local function pivot(point,angles)
 return C(point)*angles*C(-point)
end
local phase={OuterL=-1.35,MidL=-.66,Centre=0,MidR=.77,OuterR=1.61,HemL=-2,HemR=2}
local t,wind,speed,slow=0,0,0,0
local previous,follow=nil,nil
local poses={}
local function poseCloth(turn)
 for name,delay in phase do
  local hem=string.sub(name,1,3)=="Hem"
  local amplitude=(hem and .42 or 1)*(.26+.74*wind)
  local a=t*5.1+delay
  local lift=.16*math.sin(a)+.051*math.sin(1.69*a+.8)
  local sweep=.085*math.sin(.76*t*5.1+delay*.64)+turn.X*.19
  local roll=.085*math.sin(a-.5)
  local one,two=name.."1",name.."2"
  local first=A(amplitude*(lift-turn.Y*.19),amplitude*sweep,amplitude*roll)
  local second=A(amplitude*(.26*math.sin(a-1.24)+.07*math.sin(1.81*a)-turn.Y*.26),
                 amplitude*(.14*math.sin(t*3.88+delay*.64-1.13)+turn.X*.23),
                 amplitude*.16*math.sin(a-1.51))
  poses[one]=pivot(bones[one],first)
  poses[two]=poses[one]*pivot(bones[two],second)
 end
 for _,v in cloth do
  local pos=v.rest
  for _,w in v.weights do
   pos+=(poses[w[1]]:PointToWorldSpace(v.rest)-v.rest)*w[2]
  end
  body:SetPosition(v.id,pos)
 end
end
local function poseFlames(dt,cf,turn)
 local largest=0
 for i,f in flames do
  local a=t*(2.24+.13*i)+i*2.17
  local drift=cf:VectorToObjectSpace(follow:VectorToWorldSpace(f.root))-f.root
  local target=limit(drift*.60+turn*.68+V(0,0,(speed-slow)*.014),1.18)
  if f.root.Z>3 then
   local tip=poses[f.root.X<0 and "OuterL2" or "MidR2"]
   target+=limit(tip:PointToWorldSpace(f.root)-f.root,.8)*.42
  end
  -- Analytic critically damped spring. No frame-dependent overshoot.
  local omega=8.5
  local error=f.lag-target
  local v=f.velocity+error*omega
  local decay=math.exp(-omega*dt)
  f.lag=target+(error+v*dt)*decay
  f.velocity=(f.velocity-v*(omega*dt))*decay
  largest=math.max(largest,f.lag.Magnitude)
  local hover=V(.12*math.sin(a*.73),.23*math.sin(a)+.05*math.sin(a*2.3),.10*math.cos(a*.91))
  local root=f.root+f.lag+hover
  f.halo.Position=root+f.axis*.28
  f.soft.ImageTransparency=.65+.07*math.sin(3*a)
  local lateral=V(f.axis.Z,0,-f.axis.X)
  local stretch=.14*math.sin(2.7*a)+.38*wind
  for _,vtx in f.points do
   local u=vtx.u
   local wave=a*3.1-u*3.8
   local curl=lateral*(.16*math.sin(wave)+.045*math.sin(wave*2.1))
              +V(0,.18*math.cos(wave*.92)+.11*u,0)+turn*.29
   local along=f.axis*vtx.d
   local cross=vtx.rest-f.root-along
   local pos=root+along*(1+stretch*u)+cross*(1+.09*math.sin(wave))
              +curl*(u*u)-f.velocity*(.024*u*u)
   fire:SetPosition(vtx.id,pos)
  end
 end
 return largest
end
local function step(dt)
 if p.phantom.ship.Transparency>=1 then previous=nil return end
 local cf=p.phantom.ship.CFrame
 if not previous or dt>.35 or (cf.Position-previous.Position).Magnitude>55 then
  previous=cf follow=cf.Rotation speed=0 slow=0
  for _,f in flames do f.lag=Vector3.zero f.velocity=Vector3.zero end
 end
 local raw=(cf.Position-previous.Position).Magnitude/math.max(dt,.001)
 previous=cf
 speed+=(raw-speed)*approach(dt,.15)
 slow+=(speed-slow)*approach(dt,.42)
 wind+=(math.clamp(speed/95,0,1)-wind)*approach(dt,.23)
 t+=dt*(.56+.44*wind)
 follow=follow:Lerp(cf.Rotation,approach(dt,.19))
 local delta=cf:VectorToObjectSpace(follow.ZVector)
 local turn=limit(V(delta.X,delta.Y,0)*2.7,1)
 poseCloth(turn)
 local lag=poseFlames(dt,cf,turn)
 local tip=vec(rig.bones.Centre2)+V(0,0,2.4)
 p.motion={cloth=#cloth,flames=#flames,lag=lag,tip=poses.Centre2:PointToWorldSpace(tip).Y}
end
local oldStop=p.stop
p.stopMotion=function()
 rs:UnbindFromRenderStep("PhantomCloth")
 for _,v in cloth do body:SetPosition(v.id,v.rest) end
 for _,f in flames do f.halo:Destroy() for _,v in f.points do fire:SetPosition(v.id,v.rest) end end
 p.stop=oldStop p.stopMotion=nil
end
p.stop=function() p.stopMotion() oldStop() end
p.motionError=nil
rs:BindToRenderStep("PhantomCloth",Enum.RenderPriority.Last.Value,function(dt)
 local ok,err=pcall(step,dt)
 if not ok then p.motionError=tostring(err) end
end)
return "ready"
