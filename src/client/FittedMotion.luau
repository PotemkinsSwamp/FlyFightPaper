-- Pose the approved panels in the fitted plane's frame. The same stroke, light
-- and cloth functions drive the Studio review, the hangar and ordinary flight.
local Flight=require(script.Parent.FlightMotion)
local Panel=require(script.Parent.PanelMotion)
local Pirate=require(script.Parent.PirateCloth)
local Phantom=require(script.Parent.PhantomCloth)
local InView=require(game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper").Shared.InView)
local assets=game:GetService("AssetService")
local C,V=CFrame.new,Vector3.new
local units=16.83/8.4
local worn={}
local grids=setmetatable({},{__mode="k"}) -- a part whose cloth moves -> its points and the meshes that follow them
local Motion={}

local function box(piece)
 local a,b=V(table.unpack(piece.min)),V(table.unpack(piece.max))
 return (a+b)*(.5*units),(b-a)*units
end

-- FBX splits UV seams and reorders vertices. Match each imported copy to its
-- original cloth point once. Pose in the same units as the approved cloth rig.
-- A point a torn hole added (PaperBites) has no original: it goes along with the nearest one, at its own distance.
-- Waits. Returns the bending copy of `content`: { mesh, links, part }.
local function bind(grid,content)
 local mesh=assets:CreateEditableMeshAsync(content,{FixedSize=true})
 assert(mesh,"No editable memory for cloth")
 local links,known,new={},{},0 -- (known: a torn hole's corners share their spots)
 for n,v in mesh:GetVertices() do
  if n%1200==0 then task.wait() end
  local p=mesh:GetPosition(v)*units+grid.center
  local k=grid.key(p)
  local best,dist=nil,.012
  local function near(cell)
   for _,i in grid.bins[cell] or {} do
    local d=(p-grid.points[i]).Magnitude
    if d<dist then best,dist=i,d end
   end
  end
  near(k)
  if dist>.002 and not known[k] then for x=-1,1 do for y=-1,1 do for z=-1,1 do near(k+V(x,y,z)) end end end end
  local off=Vector3.zero
  if not best then
   best=known[k]
   if not best then
    dist=math.huge
    local function try(i) local d=(p-grid.points[i]).Magnitude if d<dist then best,dist=i,d end end
    local c=V(p.X//1,p.Y//1,p.Z//1)
    for x=-1,1 do for y=-1,1 do for z=-1,1 do for _,i in grid.wide[c+V(x,y,z)] or {} do try(i) end end end end
    if not best then for i in grid.points do try(i) end end
    known[k]=best
    new+=1
    if new%300==0 then task.wait() end
   end
   off=p-grid.points[best]
  end
  links[best]=links[best] or {}
  table.insert(links[best],{v,off})
 end
 local part=assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
 return {mesh=mesh,links=links,part=part}
end

local function wearCopy(part,set)
 local size=part.Size
 part:ApplyMesh(set.part)
 part.Size=size
 set.part:Destroy()
end

local function clothGrid(w,name,rest)
 local part=w.parts[name]
 local center=box(w.shape.pieces[name])
 local ids,points,bins,wide={},{},{},{} -- (wide: the same points by whole units, for one with no original)
 local function key(p) return V(math.round(p.X*100),math.round(p.Y*100),math.round(p.Z*100)) end
 for i,xyz in rest do
  local p=V(table.unpack(xyz))
  ids[i],points[i]=i,p
  local k=key(p)
  bins[k]=bins[k] or {}
  table.insert(bins[k],i)
  local c=V(p.X//1,p.Y//1,p.Z//1)
  wide[c]=wide[c] or {}
  table.insert(wide[c],i)
 end
 local given=part:Clone()
 given:ClearAllChildren()
 local grid={w=w,center=center,points=points,bins=bins,wide=wide,key=key,given=given,sets={},now={}}
 local set=bind(grid,part.MeshContent)
 if w.closed then set.mesh:Destroy() return end
 grid.sets[1]=set
 wearCopy(part,set)
 grids[part]=grid
 table.insert(w.grids,grid)
 return {
  GetVertices=function() return ids end,
  GetPosition=function(_,i) return points[i] end,
  SetPosition=function(_,i,p)
   grid.now[i]=p
   for _,one in grid.sets do
    for _,link in one.links[i] or {} do one.mesh:SetPosition(link[1],(p+link[2]-center)/units) end
   end
  end,
 }
end

-- A part whose cloth moves, as it was before it moved (nil for any other part): what PaperBites cuts.
function Motion.painted(part) return grids[part] and grids[part].given end
-- Put another mesh on such a part, and its torn edge on `rim`: made first, in the pose the cloth is in, then swapped in one go.
-- Waits. False when this part's cloth doesn't move or the plane went.
function Motion.swap(part,paper,rim)
 local grid=grids[part]
 if not grid then return false end
 local sets={bind(grid,paper.MeshContent)}
 if rim then sets[2]=bind(grid,rim.MeshContent) end
 if grid.w.closed or not part.Parent then for _,set in sets do set.mesh:Destroy() end return false end
 for _,set in sets do
  for i,links in set.links do
   local p=grid.now[i] or grid.points[i]
   for _,link in links do set.mesh:SetPosition(link[1],(p+link[2]-grid.center)/units) end
  end
 end
 local old=grid.sets
 grid.sets=sets
 wearCopy(part,sets[1])
 if rim then wearCopy(rim,sets[2]) end
 for _,set in old do set.mesh:Destroy() end
 return true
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
 for _,grid in w.grids do for _,set in grid.sets do set.mesh:Destroy() end end
end

function Motion.wear(model,shape,parts,placed,looks,preview)
 local kind=shape.motionKind
 local center,span=box(shape.pieces.body)
 local scale=parts.body.Size.Z/span.Z
 local origin=placed.body[1]*C(-center*scale)
 local w={kind=kind,parts=parts,shape=shape,scale=scale,origin=origin,preview=preview,
  grids={},carried={},rest=placed.body[1]:Inverse(),drive=Flight.new(),applied=placed.body[1],poses={},welds={}}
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
  -- (after the start above, so a cloth is built before it is first looked at)
  -- (only a plane in the world can be out of the camera's view)
  if not w.step or (not w.preview and model:IsDescendantOf(workspace) and not InView.sees(body.Position,40)) then continue end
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
