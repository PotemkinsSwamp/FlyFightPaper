-- Pose the approved panels in the fitted plane's frame. The same stroke, light
-- and cloth functions drive the Studio review, the hangar and ordinary flight.
local Flight=require(script.Parent.FlightMotion)
local Panel=require(script.Parent.PanelMotion)
local Pirate=require(script.Parent.PirateCloth)
local Phantom=require(script.Parent.PhantomCloth)
local assets=game:GetService("AssetService")
local C,V=CFrame.new,Vector3.new
local units=16.83/8.4
local worn={}
local Motion={}

local function box(piece)
 local a,b=V(table.unpack(piece.min)),V(table.unpack(piece.max))
 return (a+b)*(.5*units),(b-a)*units
end

-- FBX splits UV seams and reorders vertices. Match each imported copy to its
-- original cloth point once. Pose in the same units as the approved cloth rig.
local function clothGrid(w,name,rest)
 local part=w.parts[name]
 local center=box(w.shape.pieces[name])
 local mesh=assets:CreateEditableMeshAsync(part.MeshContent,{FixedSize=true})
 assert(mesh,"No editable memory for cloth")
 if w.closed then mesh:Destroy() return end
 table.insert(w.meshes,mesh)
 local ids,points,bins,links={},{},{},{}
 local function key(p) return V(math.round(p.X*100),math.round(p.Y*100),math.round(p.Z*100)) end
 for i,xyz in rest do
  local p=V(table.unpack(xyz))
  ids[i],points[i]=i,p
  local k=key(p)
  bins[k]=bins[k] or {}
  table.insert(bins[k],i)
 end
 for _,v in mesh:GetVertices() do
  local p=mesh:GetPosition(v)*units+center
  local k=key(p)
  local best,dist=nil,.012
  for x=-1,1 do for y=-1,1 do for z=-1,1 do
   local bucket=bins[k+V(x,y,z)]
   if bucket then
    for _,i in bucket do
     local d=(p-points[i]).Magnitude
     if d<dist then best,dist=i,d end
    end
   end
  end end end
  assert(best,"Imported cloth does not match its source")
  links[best]=links[best] or {}
  table.insert(links[best],v)
 end
 local copy=assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
 if not w.closed then
  local size=part.Size
  part:ApplyMesh(copy)
  part.Size=size
 end
 copy:Destroy()
 return {
  GetVertices=function() return ids end,
  GetPosition=function(_,i) return points[i] end,
  SetPosition=function(_,i,p)
   local copies=links[i]
   if copies then
    local q=(p-center)/units
    for _,v in copies do mesh:SetPosition(v,q) end
   end
  end,
 }
end

local function cloth(w,data)
 local rig=game.HttpService:JSONDecode(data.Value)
 local body=clothGrid(w,"body",rig.rest)
 if w.closed then return end
 if w.kind=="pirate" then
  local state=Pirate.new(body,rig)
  w.step=function(frame,dt,flying) Pirate.step(state,frame,dt,flying) end
 else
  local fire=clothGrid(w,"flames",rig.fireRest)
  if w.closed then return end
  local p={rig=rig,phantom={em=body,ship=w.parts.body},flames={em=fire,ship=w.parts.flames},
   fireCenter=box(w.shape.pieces.flames),scale=w.scale}
  local step,clear=Phantom(p)
  w.cleanup=clear
  w.step=function(frame,dt) p.frame=frame step(dt) end
 end
end

function Motion.clear(model)
 local w=worn[model]
 if not w then return end
 worn[model]=nil
 w.closed=true
 if w.cleanup then w.cleanup() end
 for _,mesh in w.meshes do mesh:Destroy() end
end

function Motion.wear(model,shape,parts,placed,looks,preview)
 local kind=shape.motionKind
 local center,span=box(shape.pieces.body)
 local scale=parts.body.Size.Z/span.Z
 local origin=placed.body[1]*C(-center*scale)
 local w={kind=kind,parts=parts,shape=shape,scale=scale,origin=origin,preview=preview,
  meshes={},carried={},rest=placed.body[1]:Inverse(),drive=Flight.new(),applied=placed.body[1],poses={},welds={}}
 worn[model]=w
 for name,part in parts do
  w.poses[name]=placed[name][1]
  w.welds[name]=part:FindFirstChildOfClass("Weld")
 end
 local function pose(name,cf)
  w.poses[name]=origin*(cf.Rotation+cf.Position*scale)*origin:Inverse()*placed[name][1]
 end
 if kind=="pirate" or kind=="phantom" then
  w.start=function()
   local ok,err=pcall(cloth,w,looks.Cloth)
   if not ok and not w.closed then warn("Cloth "..kind..": "..tostring(err)) end
  end
 elseif kind=="bee" then
  w.step=function(_,dt) Flight.beePose(w.drive,16.83,dt,pose) end
 else
  local groups={}
  for name in parts do
   -- Only moving pieces have pivots. The crystal core changes colour
   -- independently of the six orbiting stones.
   local key=if kind=="mech" then name:match("^panel(.+)$") else tonumber((name:match("^stone(%d+)$")))
   if key then
    local c,size=box(shape.pieces[name])
    groups[key]={center=c,span=size,pose=function(cf) pose(name,cf) end}
   end
  end
  local function tint(key,value)
   local surface=parts["panel"..key]:FindFirstChildOfClass("SurfaceAppearance")
   if surface then
    surface.Color=Color3.new(value,value,value)
    surface.EmissiveStrength=shape.glow.strength*value*value
   end
  end
  local panel=Panel.new(kind,{ship=parts.body},{},nil,{center=center,scale=scale,groups=groups,tint=tint})
  w.step=function(frame,dt,flying)
   local shifted=Panel.step(panel,w.drive,frame,dt,flying and model:GetAttribute("Braking"))
   if kind=="ufo" then
    local delta=origin*frame:ToObjectSpace(shifted)*origin:Inverse()
    for name in parts do w.poses[name]=delta*placed[name][1] end
   end
  end
 end
end

function Motion.step(now,eye,near)
 for model,w in worn do
  local body=w.parts.body
  if not model.Parent or not body.Parent then Motion.clear(model) continue end
  if model:GetAttribute("Still") then continue end
  local dt=math.clamp(now-(w.last or now),0,.1)
  w.last=now
  if dt<=0 or (not w.preview and (body.Position-eye).Magnitude>near) then continue end
  if w.preview then
   local view=model:FindFirstAncestorWhichIsA("ViewportFrame")
   if view and not view.Visible then continue end
  end
  if w.start then
   local start=w.start
   w.start=nil
   task.spawn(start)
  end
  if not w.step then continue end
  local root=model:FindFirstChild("Root")
  local base=if root and not w.preview then root.CFrame else body.CFrame*w.applied:Inverse()
  local frame=base*w.origin
  local state=model:GetAttribute("State")
  local flying=not w.preview and (state=="FLYING" or state=="TAKEOFF")
  Flight.sample(w.drive,frame,dt,flying)
  w.step(frame,dt,flying)
  for name,cf in w.poses do
   local weld=w.welds[name]
   if weld then
    if weld.C0~=cf then weld.C0=cf end
   elseif w.parts[name].CFrame~=base*cf then
    w.parts[name].CFrame=base*cf
   end
  end
  for part,at in w.carried do
   local cf=w.poses.body*w.rest*at[1]
   if at[2] then at[2].C0=cf else part.CFrame=base*cf end
  end
  w.applied=w.poses.body
 end
end

-- The UFO hovers as a whole: what is fixed to its hull (its ray guns, their tip glow, its booster) goes with it.
function Motion.carry(model,part,cf,weld)
 local w=worn[model]
 if w then w.carried[part]={cf,weld} end
end

-- How far the hull is from its place, in the world: the drawn shot leaves from the gun you see.
function Motion.lifted(model,root)
 local w=worn[model]
 return if w and root then root.CFrame:VectorToWorldSpace((w.poses.body*w.rest).Position) else Vector3.zero
end
return Motion
