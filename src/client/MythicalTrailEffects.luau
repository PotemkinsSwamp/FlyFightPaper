-- Shared by flight and the hangar. Each instance owns its motion history.
-- A stationary display advances a short virtual flight path behind the tail.
local Trails = {}
local assets = game:GetService("AssetService")
-- (The second place is where the live-editing tool, hot.py, loads this file from.)
local compact = require(script.Parent:FindFirstChild("CompactMesh") or script.Parent.Parent:FindFirstChild("CompactMesh"))
local finished = require(script.Parent:FindFirstChild("FinishedShape") or script.Parent.Parent:FindFirstChild("FinishedShape"))
local Thrift = require(script.Parent:FindFirstChild("EffectThrift") or script.Parent.Parent:FindFirstChild("EffectThrift"))
local breathe = require(script.Parent:FindFirstChild("Breathe") or script.Parent.Parent:FindFirstChild("Breathe"))
local V,C,A = Vector3.new,CFrame.new,CFrame.Angles
local rgb,white = Color3.fromRGB,Color3.new(1,1,1)
local AWAY = C(0,1e5,0)
local function smooth(x)
 x=math.clamp(x,0,1)
 return x*x*(3-2*x)
end
local function visual(folder,template)
 local o=if template then template:Clone() else Instance.new("Part")
 o.Anchored=true
 o.CanCollide,o.CanQuery,o.CanTouch,o.CastShadow=false,false,false,false
 o.Transparency=1
 o.Parent=folder
 return o
end
local function pool(folder,shape)
 local parts,used={},0
 local function draw(cf,size,col,alpha,ball)
  used+=1
  local o=parts[used]
  if not o then
   o=visual(folder,shape and shape.part)
   if ball then o.Shape=Enum.PartType.Ball end
   o.Material=Enum.Material.Neon
   parts[used]=o
  end
  o.CFrame,o.Size,o.Color,o.Transparency=cf,size,col,alpha or 0
 end
 return draw,function()
  for i=used+1,#parts do parts[i].Transparency=1 end
  used=0
 end
end

local PIXELS={rgb(255,6,166),rgb(0,215,255),rgb(255,197,0)}
-- Pixel Burst's j-th burst, `a` of a second old: every cube's place, width, colour, how solid, turn. Two cubes part only while wider than `least`.
local function burst(j,a,least,each)
 local ease=smooth
 local x,y=math.sin(j*4.7),math.cos(j*7.4)
 -- Four founders orbit an irregular centre. Each division starts
 -- with coincident children, then separates them as their size falls.
 for n=1,4 do
  local seed=j*7.129+n*13.37
  local function wave(h) return math.sin(seed*h+h*3.17) end
  local theta=j*2.4+n*1.5708+.27*wave(2)
  local age=a/(.91+.08*wave(3))
  if age>=1 then continue end
  local opacity=ease((age-.025*(1+wave(8)))/.115)*(1-ease((age-.60)/.40))
  local light=opacity*(.88+.12*math.cos(age*12+seed))
  if light<=.015 then continue end
  local radius=.44+.10*wave(4)+.45*age
  local origin=V(math.cos(theta)*radius+.16*x,math.sin(theta)*radius+.16*y,.57*wave(5)+.22*wave(6)*age)
  local tint=PIXELS[(j+n+(n==4 and j%3 or 0))%3+1]
  local spin=A(.17,.24+age*.31,.13*wave(9))
  local shrink=1.50*(1-.32*ease((age-.76)/.24))
  local function divide(pos,d,level,key,leaf)
   local split=.19+(level-1)*.24+.078*math.sin(key*7.13)
   if level<=3 and age>split and d*shrink>least then
    local angle=theta+level*1.96+math.sin(key*4.3)*1.6
    local f=ease((age-split)/.14)
    local offset=V(math.cos(angle),math.sin(angle),.7*math.sin(key*2.7))*d*(.48*f+.82*(age-split))
    local child=d*(1-.33*f)
    divide(pos+offset,child,level+1,key+2.41,leaf*2)
    divide(pos-offset,child,level+1,key-1.71,leaf*2+1)
   else each(n*16+leaf,pos,d*shrink,tint,light,spin) end -- (this founder's cubes: 1, then 2 and 3, then 4 to 7, then 8 to 15)
  end
  divide(origin,.35+.055*wave(7),1,seed,1)
 end
end

-- The same bursts as ready-made shapes: about 260 dividing cubes and 420 crumbs a plane, each told where it is many times a second, were
-- nearly all this trail cost (docs/research/ENGINE-COSTS-2026-12-20.md). A burst always divides the same way, so each of three is built
-- once at every thirtieth of its second, and in flight one shape takes the last one's place. The crumbs are built in clumps of fourteen.
local BURSTS,POSES,CRUMBS,CRUMB_LONG,CRUMB_WIDE=3,30,14,3.5,1.25
local shapes,building=nil,false
local corners={{-1,-1},{1,-1},{1,1},{-1,1}}
local function addCube(mesh,at,size,color)
 breathe()
 local seen={}
 local function corner(...)
  local x,y,z=...
  local key=x*9+y*3+z
  seen[key]=seen[key] or mesh:AddVertex(at*(V(x,y,z)*size/2))
  return seen[key]
 end
 for axis=1,3 do
  for side=-1,1,2 do
   local ids={}
   for i,c in corners do
    local p={0,0,0}
    p[axis],p[axis%3+1],p[(axis+1)%3+1]=side,c[1]*side,c[2]
    ids[i]=corner(p[1],p[2],p[3])
   end
   mesh:SetFaceColors(mesh:AddTriangle(ids[1],ids[2],ids[3]),{color,color,color})
   mesh:SetFaceColors(mesh:AddTriangle(ids[1],ids[3],ids[4]),{color,color,color})
  end
 end
end
local function shape(fill)
 local mesh=assert(assets:CreateEditableMesh(),"no editable mesh memory")
 fill(mesh)
 local part
 if #mesh:GetVertices()>0 then
  part=finished(mesh)
  part.Color=white -- (its own colour dims the ones painted on it)
 else mesh:Destroy() end
 return part
end
local function buildBursts()
 local made={bursts={},crumbs={}}
 for v=0,2 do
  made.crumbs[v]=shape(function(mesh)
   for i=0,CRUMBS-1 do
    local j=v*CRUMBS+i
    addCube(mesh,C(math.sin(j*37)*CRUMB_WIDE,math.cos(j*23)*.73*CRUMB_WIDE,((i+.5)/CRUMBS-.5)*CRUMB_LONG)*A(j,j*6,0),.055+.13*math.sin(j)^2,mesh:AddColor(PIXELS[j%3+1],1))
   end
  end)
 end
 for j=0,BURSTS-1 do
  for k=0,POSES-1 do
   made.bursts[j*POSES+k]=shape(function(mesh)
    burst(j,(k+.5)/POSES,0,function(_,pos,size,tint,light,spin) addCube(mesh,C(pos)*spin,size,mesh:AddColor(tint,light)) end)
   end)
  end
 end
 shapes=made
end

local function pixels(folder,anchor,preview)
 local ease=smooth
 local palette=PIXELS
 if not preview and not building then
  building=true
  task.spawn(function()
   local ok,why=pcall(buildBursts)
   if not ok then warn("Pixel Burst using loose cubes: "..tostring(why)) end
  end)
 end
 if not preview then
  local holder=anchor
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
 e.Enabled=true e.Texture="rbxasset://textures/particles/SquareParticle.png"
 e.Color=ColorSequence.new(col) e.LightInfluence=0 e.LightEmission=.32
 e.Rate=350 e.Lifetime=NumberRange.new(1) e.Speed=NumberRange.new(.3,2.1)
 e.SpreadAngle=Vector2.new(180,180) e.Rotation=NumberRange.new(0,90) e.RotSpeed=NumberRange.new(-90,90)
 e.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.082,.035),NumberSequenceKeypoint.new(.44,.068,.03),NumberSequenceKeypoint.new(1,0)})
 e.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.03),NumberSequenceKeypoint.new(.72,.08),NumberSequenceKeypoint.new(1,1)})
 table.insert(dust,e)
end
local haze=Instance.new("ParticleEmitter",attach(0))
haze.Enabled=true haze.Texture="rbxasset://textures/particles/smoke_main.dds" haze.Rate=210
haze.Lifetime=NumberRange.new(1) haze.Speed=NumberRange.new(0) haze.LightEmission=.65 haze.LightInfluence=0
haze.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.86),NumberSequenceKeypoint.new(.12,2.5),NumberSequenceKeypoint.new(.55,2.4),NumberSequenceKeypoint.new(1,0)})
haze.Transparency=NumberSequence.new(.88,1) haze.Color=ColorSequence.new(Color3.fromRGB(54,193,255),Color3.fromRGB(209,75,255))
table.insert(dust,haze)

 end
 -- Every cube keeps its own part from birth to end, so its colour and size are sent once (EffectThrift).
 local cubes,turn={},0
 local function put(key,cf,size,col,alpha,coarse)
  local q=cubes[key]
  if not q then q={part=visual(folder)} q.part.Material=Enum.Material.Neon cubes[key]=q end
  q.turn=turn
  Thrift.pose(q.part,cf,Vector3.one*size,alpha,col,coarse)
 end
 -- Where the tail was when a piece came out: looked up while it is fresh, then kept. (The hangar's path never moves on.)
 local births={}
 local function birth(key,j,age,path)
  local b=births[key]
  if not b or b.j~=j or b.fresh or preview then
   local cf=path(age*100,true)
   b=cf and {j=j,cf=cf,fresh=age<.06} or nil
   births[key]=b
  end
  return b and b.cf
 end
 -- The ready-made shapes: seventeen bursts and thirty-odd clumps of crumbs, told only what changed.
 local bursts,clumps,poses={},{},{}
 local function joined(clock,path)
  local newest=math.floor(clock*16)
  for j=newest-16,newest do
   local a=clock-j/16
   local cf=birth(-1-j%17,j,a,path)
   local key=j%BURSTS*POSES+math.floor(a*POSES)
   local part=if cf and a<1 then poses[key] else nil
   if cf and a<1 and not part and shapes.bursts[key] then
    part=visual(folder,shapes.bursts[key])
    part.Material,part.Transparency=Enum.Material.Neon,.02 -- (not 0: its cubes fade one by one)
    poses[key]=part
   end
   local q=bursts[j%17]
   if not q then q={} bursts[j%17]=q end
   if q.part and q.part~=part then Thrift.pose(q.part,AWAY) end
   if part and (q.part~=part or q.cf~=cf) then Thrift.pose(part,cf*A(0,0,math.pi/2*(j//BURSTS%4))) end
   q.part,q.cf=part,cf
  end
  local last=math.floor(clock*30)
  for c=last-32,last do
   local q=clumps[c%33]
   if not q then
    q={part=visual(folder,shapes.crumbs[c%3]),full=shapes.crumbs[c%3].Size}
    q.part.Material=Enum.Material.Neon
    clumps[c%33]=q
   end
   if q.c~=c then q.c,q.middle,q.set,q.wide=c,nil,false,nil end
   local young=math.max(0,clock-(c+1)/30)
   if not q.set then -- while it is fresh it grows out of the tail; then it hangs where it was left
    local from,to=path((clock-c/30)*100,true),path(young*100,true)
    q.middle=from and to and from:Lerp(to,.5)
    q.long=if q.middle then math.max((from.Position-to.Position).Magnitude,.1)/CRUMB_LONG else 0
    q.set=young>.06
   end
   local age=math.max(0,clock-(c+.5)/30)
   local fade=1-ease((age-.48)/.52)
   local wide=(.32+.93*ease(age/.085))*fade/CRUMB_WIDE
   if not q.middle or fade<=0 then Thrift.hide(q.part) q.wide=nil
   elseif not q.set or q.wide~=wide then
    q.wide=wide
    Thrift.pose(q.part,q.middle,q.full*V(wide,wide,q.long),1-fade)
   end
  end
 end
 return function(clock,path,scale,_,_,_,_,pixelsPerStud)
  if shapes and not preview then
   for _,q in cubes do q.part:Destroy() end
   table.clear(cubes)
   joined(clock,path)
   return
  end
  turn+=1
  local px=pixelsPerStud or 1e9
  local function rough(size) return if size*px<4 then 3 else 1 end -- a cube of a few pixels may change in bigger steps
  local newest=math.floor(clock*16)
  for j=newest-16,newest do
   local a=clock-j/16
   local cf=birth(-1-j%17,j,a,path)
   if not cf then continue end
   -- (a cube of a pixel or so stays one: its halves could not be told apart)
   burst(j,a,1.5/px/scale,function(leaf,pos,size,tint,light,spin)
    size*=scale
    put((j%17)*64+leaf,cf*C(pos*scale)*spin,size,tint,1-light,rough(size))
   end)
  end
  -- Small cubes keep depth when viewed across the wake. The binder
  -- cannot draw emitters, so it uses the same scattered cubes.
  local rate=if preview then 95 else 420
  local last=math.floor(clock*rate)
  local least=.5/(pixelsPerStud or 1e9) -- smaller than half a pixel: nobody can see it
  for j=last-rate+1,last do
   local size=(.055+.13*math.sin(j)^2)*scale
   if size<least then continue end
   local age=clock-j/rate
   local key=2000+j%rate
   local was=cubes[key]
   if was and was.j==j and age>.1 and clock<was.next and not preview then was.turn=turn continue end -- it hangs there and only spins: 30 looks a second
   local cf=birth(key,j,age,path)
   if not cf then continue end
   local fade=1-ease((age-.48)/.52)
   local radius=(.32+.93*ease(age/.085))*fade
   put(key,cf*C(math.sin(j*37)*radius*scale,math.cos(j*23)*radius*.73*scale,0)*A(j+age*2,j*6+age,0),size,palette[j%3+1],1-fade,2)
   was=cubes[key] was.j=j was.next=clock+1/30
  end
  for _,q in cubes do if q.turn~=turn then Thrift.hide(q.part) end end
 end
end

local function beam(folder,anchor,preview,ring,cowModel)
 local rings,cow={},{}
 for i=1,15 do
  local o=visual(folder,ring.part)
  o.Material=Enum.Material.Neon
  o.Color=rgb(79,255,141)
  rings[i]=o
 end
 if cowModel then
  for _,part in cowModel:GetChildren() do
   table.insert(cow,{visual(folder,part),part.CFrame,part.Size})
  end
 end
 if not preview then
local function particles(texture,rate,speed,size,alpha)
 local e=Instance.new("ParticleEmitter")
 e.Enabled=true e.Texture="rbxasset://textures/particles/"..texture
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

 end
 local bearing=Vector3.zAxis
 return function(clock,path,scale,dt,now)
  for i,o in rings do
   local age=clock-(math.floor(clock*14)-i+1)/14
   local cf=path(age*100,true)
   if cf then
    local width=(1.34+5.4*(1-math.exp(-3.2*age)))*scale
    Thrift.pose(o,cf*A(math.pi/2,0,0),V(width,(if preview then .055 else .021)*width,width),1-smooth(age/.036)*(1-smooth(age))*.93)
   else Thrift.hide(o) end
  end
  local phase=((clock+.05)%3)/2
  local progress=.55*phase+.45*smooth(phase)
  local distance=17-8.8*progress
  local cf=path(distance)
  local aim=cf and now:PointToObjectSpace(cf.Position) or Vector3.zAxis
  if aim.Magnitude>.001 then bearing=bearing:Lerp(aim.Unit,1-math.exp(-dt/.10)) end
  local dir=if bearing.Magnitude>.001 then bearing.Unit else Vector3.zAxis
  local base=now*C(dir*distance*scale)*A(.10,-.83+.62*phase,.24+.17*math.sin(phase*5))
  local alpha=1-smooth(phase/.18)*(1-smooth((phase-.76)/.24))
  for _,v in cow do
   v[1].Transparency=alpha
   if alpha<1 then
    local size=(2.24-.35*phase)*scale
    v[1].Size=v[3]*size
    v[1].CFrame=base*C(v[2].Position*size)*v[2].Rotation
   end
  end
 end
end

-- Shard Dust's mist: a small square for every puff. Built once, a little a frame, then copied for each plane (building it
-- anew at every takeoff held the game up for a tenth of a second).
local mistMade,mistBusy
local function copyMist(mist)
 while mistBusy do task.wait() end
 if not mistMade then
  mistBusy=true
  local ok,made=pcall(function()
   local mesh=assert(assets:CreateEditableMesh(),"No editable mesh memory for the mist")
   local uv=mesh:BatchAdd(Enum.MeshAttribute.UV,{Vector2.new(0,1),Vector2.new(1,1),Vector2.new(1,0),Vector2.new(0,0)})
   local ids={}
   for i,row in mist do
    local at,hues,clear,faces,uvs,inks={},{},{},{},{},{}
    for k=1,5 do
     for _,x in {{-1,-1},{1,-1},{1,1},{-1,1}} do table.insert(at,V(x[1],x[2],row.d)) end
     hues[k],clear[k]=row[k].hue,0
    end
    local v,ink=mesh:BatchAdd(Enum.MeshAttribute.Vertex,at),mesh:BatchAdd(Enum.MeshAttribute.Color,hues,clear)
    ids[i]={}
    for k=1,5 do
     local q={v[k*4-3],v[k*4-2],v[k*4-1],v[k*4],ink=ink[k]}
     ids[i][k]=q
     for _,t in {{1,2,3},{1,3,4}} do
      table.insert(faces,{q[t[1]],q[t[2]],q[t[3]]}) table.insert(uvs,{uv[t[1]],uv[t[2]],uv[t[3]]}) table.insert(inks,{q.ink,q.ink,q.ink})
     end
    end
    local f=mesh:BatchAdd(Enum.MeshAttribute.Face,faces)
    mesh:BatchSetFaceAttributes(f,uvs) mesh:BatchSetFaceAttributes(f,inks)
    breathe()
   end
   return {mesh=compact(mesh),ids=ids}
  end)
  mistBusy=false
  if not ok then error(made,0) end
  mistMade=made
 end
 for i,row in mist do for k=1,5 do local from=mistMade.ids[i][k] local q=row[k] q[1],q[2],q[3],q[4],q.ink=from[1],from[2],from[3],from[4],from.ink end end
 return assert(assets:CreateEditableMeshAsync(Content.fromObject(mistMade.mesh),{FixedSize=true}),"No editable mesh memory for the mist")
end

-- Its glitter: 140 plain white squares in one shape of their own (as picture cards they cost as much as the mist, 2026-12-23; in the
-- mist's shape its soft picture left them all but clear).
local speckMade
local function copySpecks()
 if not speckMade then
  local mesh,ids=assert(assets:CreateEditableMesh(),"No editable mesh memory for the glitter"),{}
  for i=1,140 do
   local q={}
   for c,x in corners do q[c]=mesh:AddVertex(V(x[1],x[2],i)) end
   q.ink=mesh:AddColor(white,0)
   for _,f in {{1,2,3},{1,3,4}} do mesh:SetFaceColors(mesh:AddTriangle(q[f[1]],q[f[2]],q[f[3]]),{q.ink,q.ink,q.ink}) end
   ids[i]=q
  end
  speckMade={mesh=compact(mesh),ids=ids}
 end
 return assert(assets:CreateEditableMeshAsync(Content.fromObject(speckMade.mesh),{FixedSize=true}),"No editable mesh memory for the glitter"),speckMade.ids
end

local function crystal(folder,anchor,preview,chip)
 local clock,path,travel,scale=0,nil,0,1
local palette={rgb(26,255,255),rgb(11,176,255),rgb(64,75,255),rgb(156,44,255),rgb(255,73,206)}
local function tint(d)
 local q=math.clamp(d/3.35,0,3.999)
 local k=math.floor(q)
 return palette[k+1]:Lerp(palette[k+2],q-k)
end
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

 -- The hangar's window draws no BillboardGuis, so there the mist and glitter are thin parts with the same pictures on
 -- their fronts, turned to the window's camera (Alan 2026-12-11: its stand-in of plain balls "does not really
 -- represent what it looks like in game").
 local function card(texture)
  local o=visual(folder)
  o.Size=V(1,1,.02)
  local d=Instance.new("Decal")
  d.Face=Enum.NormalId.Front d.Texture="rbxasset://textures/particles/"..texture d.Transparency=1 d.Parent=o
  return {o=o,d=d}
 end
 local mist={}
 local distance=0
 while distance<(if preview then 38 else 105) do
  local row={d=distance}
  for k=1,5 do
   if preview then row[k]=card("smoke_main.dds") continue end
   local core,outer=k==1,k>3
   local wide=.40+.60*smooth(distance/4.8) -- (helix's own width and colour at this distance: they never change)
   local cool,warm=math.min(distance*.52,10.3),math.min(distance*1.72,13.4)
   row[k]={hue=tint(if core then distance elseif k%2==0 then cool else warm),
    wide=(core and 2.65 or outer and 2.12 or 1.06)*wide*(distance>18 and 1.22 or 1),reach=if core then 0 else .84*wide,
    solid=(core and .10 or outer and .18 or .60)*(distance>18 and 1.7 or 1),push=core and 1.8 or .72}
  end
  table.insert(mist,row)
  distance+=if preview then (distance<18 and .5 or 1.2) else (distance<18 and .30 or .85)
 end
 -- In flight the mist is one mesh: a small square for every puff, turned to the camera, with the smoke picture on it.
 -- (About 800 picture cards a plane cost more than the rest of the match together.) No room for a mesh: cards again.
 local sheet,closed
 local function puffs()
  for _,row in mist do for k=1,5 do row[k].b=billboard(anchor) row[k].at=row[k].b.Parent row[k].i=image(row[k].b,"smoke_main.dds") end end
  sheet=false
 end
 if not preview then task.spawn(function()
  local mesh,o,dots,specks,ids
  local ok,err=pcall(function()
   mesh=copyMist(mist)
   dots,ids=copySpecks()
   specks=assets:CreateMeshPartAsync(Content.fromObject(dots),{CollisionFidelity=Enum.CollisionFidelity.Box})
   specks.Name="ShardGlitter" specks.Anchored=true specks.CanCollide=false specks.CanTouch=false specks.CanQuery=false specks.CastShadow=false
   specks.DoubleSided=true specks.Color=white specks.Material=Enum.Material.Neon specks.Transparency=.04
   o=assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
   o.Name="ShardMist" o.Anchored=true o.CanCollide=false o.CanTouch=false o.CanQuery=false o.CastShadow=false
   o.DoubleSided=true o.Color=white o.Material=Enum.Material.Neon o.Transparency=.04
   o.TextureContent=Content.fromUri("rbxasset://textures/particles/smoke_main.dds")
  end)
  if closed or not folder.Parent then for _,d in {o or false,specks or false,mesh or false,dots or false} do if d then d:Destroy() end end return end
  if not ok then warn("Shard Dust using picture cards: "..tostring(err)) for _,d in {mesh or false,dots or false,specks or false} do if d then d:Destroy() end end puffs() return end
  o.CFrame=anchor.CFrame o.Parent=folder
  specks.CFrame=anchor.CFrame specks.Parent=folder
  sheet={mesh=Thrift.sheet(mesh),o=o,dots=Thrift.sheet(dots),specks=specks,ids=ids}
 end) end
 local chips,glitter={},{}
 local function fill() -- (in flight on its own thread, a few a frame: all 260 pieces at once were a 15 to 28 ms frame)
 local made={}
 for i=1,(if preview then 36 else 120) do
  if not preview then breathe() if closed then return end end
  local o=visual(folder,chip.part)
  o.Color=rgb(201,204,222)
  if preview then o.Material=Enum.Material.Neon end -- (the window's light left them dark specks on the page)
  made[i]={o=o,size=chip.unit*.90}
 end
 chips=made -- (all or none: a chip's place in the list is its place on the path)
 for i=1,(if preview then 70 else 140) do
  if not preview then breathe() if closed then return end end
  if preview then -- a white speck; every fifth also a star of two crossed bars, as the flight's
   local function lit(ball)
    local o=visual(folder)
    o.Material=Enum.Material.Neon o.Color=white
    if ball then o.Shape=Enum.PartType.Ball end
    return o
   end
   glitter[i]={dot=lit(true),bars=i%5==0 and {lit(),lit()} or nil}
   continue
  end
  glitter[i]={star=i%5==0 and star(anchor) or nil}
 end
 end
 if preview then fill() else task.spawn(fill) end
local function helix(d,side)
 local a=d*.80-clock*1.85+side*math.pi
 local width=.40+.60*smooth(d/4.8)
 local offset=V(math.cos(a),math.sin(a),0)*(.84*width)
 local cool=math.min(d*.52,10.3)
 local warm=math.min(d*1.72,13.4)
 local color=tint(side==0 and cool or warm)
 return offset,color,width,a
end
-- A soft picture is told its size, turn, tint and see-through only when they moved enough to be seen.
local function tell(q,width,turn,color,clear)
 if not q.width or math.abs(width-q.width)>=.02*q.width then q.b.Size=UDim2.fromScale(width,width) q.width=width end
 if turn and (not q.turn or math.abs(turn-q.turn)>=4) then q.i.Rotation=turn q.turn=turn end
 if not q.color or math.abs(color.R-q.color.R)+math.abs(color.G-q.color.G)+math.abs(color.B-q.color.B)>=.03 then q.i.ImageColor3=color q.color=color end
 if not q.clear or math.abs(clear-q.clear)>=.04 then q.i.ImageTransparency=clear q.clear=clear end
end
local function aura(now)
 local camera=workspace.CurrentCamera.CFrame
 local eye=camera.Position
 local right,up=now:VectorToObjectSpace(camera.RightVector),now:VectorToObjectSpace(camera.UpVector)
 if sheet then sheet.o.CFrame=now sheet.specks.CFrame=now end
 for _,row in (sheet==nil and {} or mist) do
  local d=row.d
  local cf,age=path(d)
  local fade=age and (1-smooth((age-.58)/.42)) or 0
  if cf and (cf.Position-eye):Dot(camera.LookVector)<-3 then fade=0 end
  if fade<.01 then
   if row.shown then
    row.shown=false
    for k=1,5 do if sheet then sheet.mesh:SetColorAlpha(row[k].ink,0) else row[k].b.Enabled=false end end
   end
   continue
  end
  if not row.shown and not sheet then for k=1,5 do row[k].b.Enabled=true end end
  row.shown=true
  local a=d*.80-clock*1.85
  local x,y=math.cos(a),math.sin(a)
  for k=1,5 do
   local q=row[k]
   local side=k%2==0 and q.reach or -q.reach -- the two strands stand opposite each other
   local pos=cf*V(x*side,y*side,0)
   pos+=(pos-eye).Unit*q.push
   local turn=(a+(k%2)*math.pi)*.29
   if sheet then
    local at=now:PointToObjectSpace(pos)
    local w=q.wide*.5
    local c,n=math.cos(turn)*w,math.sin(turn)*w
    local h,v=right*c-up*n,right*n+up*c
    local mesh=sheet.mesh
    mesh:SetPosition(q[1],at-h-v) mesh:SetPosition(q[2],at+h-v) mesh:SetPosition(q[3],at+h+v) mesh:SetPosition(q[4],at-h+v)
    mesh:SetColorAlpha(q.ink,fade*q.solid)
   else
    q.at.WorldPosition=pos
    tell(q,q.wide,math.deg(turn),q.hue,1-fade*q.solid)
   end
  end
 end
 for j,v in (if sheet==nil then {} else glitter) do
  local d=(j*.173+clock*(8.8+(j%5)*.56))%24
  local cf=path(d)
  local pulse=.24+.76*(.5+.5*math.sin(j*31+clock*(4+j%5)))^3
  pulse*=smooth(d/.55)*(1-smooth((d-20)/4))
  local on=cf~=nil and pulse>.02
  if not sheet then
   if not v.b then v.b=billboard(anchor) v.i=image(v.b,"smoke_main.dds") end
   v.b.Enabled=on
  elseif not on and v.on then sheet.dots:SetColorAlpha(sheet.ids[j].ink,0) end
  v.on=on
  if v.star then v.star.Enabled=on and pulse>.40 end
  if on then
   local offset,color,wide,a=helix(d,j%2)
   local angle=j*2.4+a
   local scatter=V(math.cos(angle),math.sin(angle),0)*wide*(.06+.36*((j*37)%101)/100)
   local pos=cf:PointToWorldSpace(offset+scatter)
   pos+=(eye-pos).Unit*.36
   if v.star and pulse>.40 then
    v.star.Parent.WorldPosition=pos
    local span=.24*pulse
    v.star.Size=UDim2.fromScale(span,span)
   end
   local w=.085+.135*pulse
   local shade=color:Lerp(white,.86)
   if sheet then
    local mesh,q=sheet.dots,sheet.ids[j]
    local at,h,n=now:PointToObjectSpace(pos),right*(w*.28),up*(w*.28)
    mesh:SetPosition(q[1],at-h-n) mesh:SetPosition(q[2],at+h-n) mesh:SetPosition(q[3],at+h+n) mesh:SetPosition(q[4],at-h+n)
    local was=v.color
    if not was or math.abs(shade.R-was.R)+math.abs(shade.G-was.G)+math.abs(shade.B-was.B)>=.03 then mesh:SetColor(q.ink,shade) v.color=shade end
    mesh:SetColorAlpha(q.ink,.18*math.sqrt(pulse)) -- (smaller and fainter than asked, as the soft round picture was)
   else
    v.b.Parent.WorldPosition=pos
    tell(v,w,nil,shade,1-math.sqrt(pulse))
   end
  end
 end
 if sheet then sheet.mesh:flush() sheet.dots:flush() end
end
-- aura() for the hangar's window: the same curves and colours on the cards. GLINT: the glitter drawn bigger, or it
-- is a pixel at the page's size.
local GLINT,BODY,CHIP,WIDE=4.5,4.5,2.6,1.6
local function auraCards(eye)
 for _,row in mist do
  local d=row.d
  local cf,age=path(d)
  local fade=cf and (1-smooth((age-.58)/.42)) or 0
  for k=1,5 do
   local c=row[k]
   if fade<.01 then c.d.Transparency=1 continue end
   local core,outer=k==1,k>3
   local offset,color,wide,a=helix(d,k%2)
   if core then offset=Vector3.zero color=tint(d) end
   local pos=cf:PointToWorldSpace(offset*scale)
   pos+=(pos-eye).Unit*(core and 1.8 or .72)*scale
   local width=(core and 2.65 or outer and 2.12 or 1.06)*wide*(d>18 and 1.22 or 1)*scale*WIDE
   c.o.Size=V(width,width,.02)
   c.o.CFrame=CFrame.lookAt(pos,eye)*A(0,0,a*.29)
   c.d.Color3=color
   c.d.Transparency=1-math.min(1,fade*BODY*(core and .10 or outer and .18 or .60)*(d>18 and 1.7 or 1))
  end
 end
 for j,v in glitter do
  local d=(j*.346+clock*(8.8+(j%5)*.56))%24
  local cf=path(d)
  local pulse=.24+.76*(.5+.5*math.sin(j*31+clock*(4+j%5)))^3
  pulse*=smooth(d/.55)*(1-smooth((d-20)/4))
  local on=cf~=nil and pulse>.02
  v.dot.Transparency=1
  if v.bars then v.bars[1].Transparency=1 v.bars[2].Transparency=1 end
  if on then
   local offset,color,wide,a=helix(d,j%2)
   local angle=j*2.4+a
   local scatter=V(math.cos(angle),math.sin(angle),0)*wide*(.06+.36*((j*37)%101)/100)
   local pos=cf:PointToWorldSpace((offset+scatter)*scale)
   pos+=(eye-pos).Unit*.36*scale
   local w=(.085+.135*pulse)*scale*GLINT*.5
   v.dot.Size=Vector3.one*w
   v.dot.CFrame=C(pos)
   v.dot.Color=color:Lerp(white,.86)
   v.dot.Transparency=1-math.sqrt(pulse)
   if v.bars and pulse>.40 then
    local span=.24*pulse*scale*GLINT
    local face=CFrame.lookAt(pos,eye)
    v.bars[1].Size=V(span*.09,span,.02) v.bars[2].Size=V(span*.79,span*.09,.02)
    v.bars[1].CFrame=face v.bars[2].CFrame=face
    v.bars[1].Transparency=0 v.bars[2].Transparency=0
   end
  end
 end
end
local function fragments()
 if #chips==0 then return 0 end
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
   Thrift.pose(v.o,cf*C(pos*scale)*A(v.a+spin,1.7*v.a+spin*.82,v.a*.47-spin*.5),v.size*scale*v.scale*(.56+.44*fade)*(if preview then CHIP else 1),1-fade)
   if d<15 then count+=1 end
  else Thrift.hide(v.o) end
 end
 return count
end

 return function(t,sample,width,dt,now,dist,eye)
  clock,path,scale,travel=t,sample,width,dist
  if preview then auraCards((eye or workspace.CurrentCamera.CFrame).Position) else aura(now) end
  fragments()
 end,function()
  closed=true
  if sheet then sheet.mesh:Destroy() sheet.dots:Destroy() end
 end,function(frame) if sheet then sheet.o.CFrame=frame sheet.specks.CFrame=frame end end
end

-- looks: Assets.TrailSpirit, one finished SurfaceAppearance a layer (assets/models/trails/spirit-looks.rbxmx). A game
-- script may not set a SurfaceAppearance's pictures (found in Play 2026-12-10: every flight drew the plain mist).
local function spirit(folder,anchor,preview,wisp,looks,soul)
 local clock,path,travel,scale=0,nil,0,1
 local N,M,LENGTH=60,9,38
 local layers={}
 local meshes={}
local function volume(name,opacity)
 local mesh=assert(assets:CreateEditableMesh(),"No editable mesh memory for "..name)
 table.insert(meshes,mesh)
 local rows={}
 for i=0,N do
  breathe()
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
 mesh=compact(mesh) -- built: from here its points only move
 meshes[#meshes]=mesh
 if not folder.Parent then mesh:Destroy() error("closed") end
 local o=assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
 if not folder.Parent then o:Destroy() error("closed") end
 o.Name=name o.Anchored=true o.CanCollide=false o.CanTouch=false o.CanQuery=false o.CastShadow=false
 o.DoubleSided=true o.Color=white o.Transparency=1
 assert(looks,"no TrailSpirit looks")[name]:Clone().Parent=o
 o.Parent=folder
 return {mesh=Thrift.sheet(mesh),rows=rows,o=o,opacity=opacity}
end

 local closed=false
 task.spawn(function()
  local ok,result=pcall(function()
   return {volume("Spirit",.91),volume("Curl",.64),
    volume("Countercurl",.43),volume("Vapour",.34)}
  end)
  if ok and not closed then layers=result
  elseif not closed then warn("Spirit Wake using simple mist: "..tostring(result)) end
 end)
local wisps={}
for i=1,24 do
 local o=visual(folder,wisp.part)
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
 wisps[i]={o=o,size=wisp.unit*.858,glow=glow,soft=soft}
end
local function bend(d)
 local t=d*.54-clock*6.4
 local grow=smooth(d/5)
 return V((.24*math.sin(t)+.12*math.sin(t*.53))*grow,.19*math.cos(t*.79)*grow,0),t
end
local function wake(now)
 local length=math.min(LENGTH,travel)
 for _,l in layers do l.o.CFrame=now l.o.Transparency=1-l.opacity end
 for i=0,N do
  local u=i/N
  local d=length*u
  local cf,age=path(d)
  if not cf then cf=now age=1 end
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
     l.mesh:SetPosition(row[j].v,relative:PointToWorldSpace(point*scale))
    end
    l.mesh:SetUV(row[j].uv,Vector2.new(q+k*.21+.08*math.sin(a),v))
   end
  end
 end
 for _,l in layers do l.mesh:flush() end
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
   local amount=(peel and 1.45 or .83)+.21*math.sin(serial*4)
   Thrift.pose(w.o,cf*C(pos*scale)*A(.26*math.sin(t+angle),.33*math.cos(angle),serial*.91+age*2),w.size*scale*amount*flicker*(.48+.52*fade),1-fade*flicker)
   w.glow.Brightness=.35*fade*flicker
   w.soft.ImageTransparency=1-.53*fade*flicker
   count+=1
  else Thrift.hide(w.o) w.soft.ImageTransparency=1 end
 end
 return count
end
-- Souls trapped in the wake (Alan, 2026-12-10, watching it fly: "they should be swirling around the plume like they
-- are trapped in a vortex", and they came out too fast). Each soul circles the plume as it slides slowly back along
-- it, head first round the circle; now and then it strains outward and is pulled back in. The mesh
-- (meshes.spirit_soul) looks along +X with its crown at +Y and its tail behind and below.
local SOULS,SOUL_EVERY,SOUL_SLIDE,SOUL_TURNS,SOUL_TALL,SOUL_OPACITY=8,.6,7.5,.75,1.1,.32
-- In the hangar's window a soul is drawn bigger and less see-through, or it cannot be made out at the page's size
-- (Alan 2026-12-11: "you can't see the spirits"); `eye` is that window's camera.
local SOUL_SHOW,SOUL_SOLID=if preview then 2.4 else 1,if preview then 3 else 1
local eye
local souls={}
if soul then
 for i=1,SOULS do
  local o=visual(folder,soul.part)
  -- Green over the mesh's own colours: left white, the pale head glows out to a white blob.
  o.Material=Enum.Material.Neon o.Color=rgb(96,240,128)
  souls[i]=o
 end
end
local function escape()
 for i,o in souls do
  local serial=math.floor((clock/SOUL_EVERY-i)/SOULS)*SOULS+i
  local age=clock-serial*SOUL_EVERY
  local d=1.5+age*(SOUL_SLIDE+1.2*math.sin(serial*5))
  local cf=path(d)
  if serial>=0 and cf and d<LENGTH then
   local offset=bend(d)
   local width=(.29+.71*smooth(d/5.4))*(1-.79*smooth((d-16)/22))
   local way=serial%2==0 and 1 or -1
   local angle=serial*2.4+way*age*2*math.pi*SOUL_TURNS
   local out=V(math.cos(angle),math.sin(angle),0)
   local strain=math.max(0,math.sin(age*1.7+serial*1.3))^3
   local pos=offset+out*(width*(1.15+.55*strain)+.25)
   local crown=(V(-math.sin(angle),math.cos(angle),0)*way+out*(.15+.6*strain)).Unit
   -- Alan: "their faces should still be facing the player's pov": each face turns to whoever is watching.
   local look=cf:PointToObjectSpace((eye or workspace.CurrentCamera.CFrame).Position)-pos*scale
   local face=look-crown*look:Dot(crown)
   face=if face.Magnitude>.01 then face.Unit else out
   local fade=smooth((d-1.5)/3)*(1-smooth((d-22)/14))
   Thrift.pose(o,cf*CFrame.fromMatrix(pos*scale,face,crown),soul.unit*SOUL_TALL*SOUL_SHOW*scale*(.45+.55*smooth(d/8)),1-math.min(1,SOUL_OPACITY*SOUL_SOLID)*fade)
  else Thrift.hide(o) end
 end
end
-- The hangar's window draws no glow, lights or BillboardGuis, and the plume came out thin and grey there: a row of
-- soft green pictures down the plume stands in for the wisps' halos.
local glows={}
if preview then
 for i=1,44 do
  local o=visual(folder)
  o.Size=V(1,1,.02)
  local d=Instance.new("Decal")
  d.Face=Enum.NormalId.Front d.Texture="rbxasset://textures/particles/smoke_main.dds" d.Transparency=1 d.Parent=o
  glows[i]={o=o,d=d}
 end
end
local function halo()
 local at=eye.Position
 for i,g in glows do
  local d=1+(i-1)*.62
  local cf=path(d)
  if not cf then g.d.Transparency=1 continue end
  local offset=bend(d)
  local width=(.29+.71*smooth(d/5.4))*(1-.79*smooth((d-16)/22))
  local fade=smooth(d/1.9)*(1-smooth((d-14)/24))
  local pos=cf:PointToWorldSpace(offset*scale)
  pos+=(pos-at).Unit*.8*scale
  local w=3*width*scale
  g.o.Size=V(w,w,.02)
  g.o.CFrame=CFrame.lookAt(pos,at)*A(0,0,i*2.4+clock*.4)
  g.d.Color3=rgb(120,255,70):Lerp(rgb(30,190,90),smooth(d/22))
  g.d.Transparency=1-.85*fade
 end
end

 local draw,finish=pool(folder)
 return function(t,sample,width,dt,now,dist,camera)
  clock,path,scale,travel,eye=t,sample,width,dist,camera
  if #layers>0 then wake(now)
  else
   for i=1,55 do
    local d=i*.68
    local cf=path(d)
    if cf then
     local offset=bend(d)
     local fade=smooth((d-14)/24)
     draw(cf*C(offset*scale),Vector3.one*1.5*scale,rgb(99,253,54),.38+.62*fade,true)
     draw(cf*C(offset*scale),Vector3.one*2.6*scale,rgb(7,91,67),.86+.14*fade,true)
    end
   end
  end
  finish()
  drift()
  escape()
  if preview and eye then halo() end
 end,function()
  closed=true
  for _,mesh in meshes do mesh:Destroy() end
 end,function(frame) for _,l in layers do l.o.CFrame=frame end end
end

function Trails.supports(kind)
 return kind=="pixel_burst" or kind=="beam_rings" or kind=="shard_dust" or kind=="spirit_wake"
end

-- Look up a distance down the actual curved flight path. Pixels and
-- ripples instead sample elapsed time, as in the approved flight studies.
local function sample(s,d,timed)
 if s.previewSpeed then
  if d>s.displayRange then return nil end
  return s.frame*C(0,0,d*s.displayScale),d/s.displayRange
 end
 local h=s.history
 local newest=h[#h]
 local key=if timed then "time" else "distance"
 local target=newest[key]-(if timed then d/100 else d)
 if target<h[1][key] then return nil end
 local lo,hi=1,#h
 while hi-lo>1 do
  local mid=math.floor((lo+hi)/2)
  if h[mid][key]<target then lo=mid else hi=mid end
 end
 local a,b=h[lo],h[hi]
 local u=math.clamp((target-a[key])/math.max(.00001,b[key]-a[key]),0,1)
 return a.frame:Lerp(b.frame,u),newest.time-(a.time+(b.time-a.time)*u)
end

function Trails.step(s,now,frame)
 local preview=s.previewSpeed
 local dt=math.max(.001,now-(s.lastTime or now))
 s.lastTime=now
 if not s.draw then
  local folder=s.anchor
  local kind=s.kind
  s.displayRange=if kind=="spirit_wake" or kind=="shard_dust" then 38 else 100
  -- (Shard Dust and Spirit Wake fade out over their last third, so their run is stretched to fill the page's.)
  s.displayScale=if preview then math.min(1,preview*(if s.displayRange==38 then 1.12 else .65)/s.displayRange) else 1
  s.sample=function(d,timed) return sample(s,d,timed) end
  local anchor=visual(folder)
  anchor.Size=Vector3.one*.01
  if kind=="pixel_burst" then s.draw=pixels(folder,anchor,preview)
  elseif kind=="beam_rings" and s.shapes.beam_ring then
   s.draw=beam(folder,anchor,preview,s.shapes.beam_ring,s.assets and s.assets:FindFirstChild("TrailCow"))
  elseif kind=="shard_dust" and s.shapes.crystal_chip then
   s.draw,s.closeSpirit,s.ride=crystal(folder,anchor,preview,s.shapes.crystal_chip)
  elseif kind=="spirit_wake" and s.shapes.spirit_wisp then
   s.draw,s.closeSpirit,s.ride=spirit(folder,anchor,preview,s.shapes.spirit_wisp,s.assets and s.assets:FindFirstChild("TrailSpirit"),s.shapes.spirit_soul)
  end
  if not s.draw then anchor:Destroy() return end
  s.emitter=anchor
 end
 s.emitter.CFrame=frame
 local elapsed=now-s.start
 local dist=if preview then 38+elapsed*14 else s.history[#s.history].distance
 -- Compress the path to fit the card, but keep individual objects legible.
 local width=if preview then math.clamp(s.displayScale*4,.48,if s.kind=="spirit_wake" then 1 else .75) else 1
 s.draw(elapsed,s.sample,width,dt,frame,dist,s.previewEye,s.pixels)
end

return Trails
