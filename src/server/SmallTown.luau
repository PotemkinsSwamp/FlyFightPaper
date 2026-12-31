-- Puts up a small map (shared/SmallMaps) far outside the classroom, from copies of the real town's own pieces, for the people who play in it
-- and nobody else (streamed only to them: FlightService:openArea). Taken away when the last of them leaves.
-- The map is turned a quarter: its left desk faces north like the classroom's DeskSouth row and its right desk south like the DeskNorth
-- row, so everything that knows a desk by that name works here too.
local Root=game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Gameplay=require(Root.Generated.Gameplay)
local MonorailRules=require(Root.Shared.MonorailRules)
local Maps=require(Root.Shared.SmallMaps)
local SmallTown={}

local TILE=100
local DESK_OUT,SIDE,END=175,425,110 -- studs: from the rug to a desk's middle, to the wall behind it, and to the walls beside the town
local WALL=8
local KIT={["school-desk"]=true,["school-chair"]=true,["desk-hangar"]=true,["desk-runway-droop"]=true,["landing-ring"]=true,["runway-light"]=true,["runway-light-tip"]=true}
-- What hangs on the four walls: a name, how far along the wall (0: its middle) and, for some, how much lower than in the classroom.
-- 1 and 2: behind the left and right desks; 3: the train's side; 4: across from it. No windows, shelves or flags: a plain room (Alan 2026-12-30:
-- "It was kind of okay being kind of liminal. I just wanted a door", and the chalkboard).
local WALLS={
 {{"PicturePlaneParts",.3},{"PictureSolarSystem",-.32}},
 {{"WorldMap",.26},{"PictureStarPilots",-.12},{"PictureDrawingRocket",-.4}},
 {{"Chalkboard",0,15}},
 {{"classroom-door",.4},{"PictureFoldAPlane",.1},{"PictureHandprintTree",-.15},{"PicturePaperButterflies",-.42}},
}
-- Not things that stand on the rug: the desks' own, and what hangs from the ceiling.
local function stands(toy)
 local n=toy.Name
 return not KIT[n] and not n:find("^monorail") and not n:find("^Monorail") and not n:find("^paper%-") and n~="cardboard-tube" and n~="thread" and n~="ceiling-light"
  and n~="ceiling-ring" and n~="saturn" and not n:find("^classroom") and not n:find("cubby") and n~="bulletin-board"
end
-- How far a part reaches from its middle along the world's axes, however it is turned.
local function reach(part)
 local size,x,y,z=part.Size/2,part.CFrame.RightVector,part.CFrame.UpVector,part.CFrame.LookVector
 return x:Abs()*size.X+y:Abs()*size.Y+z:Abs()*size.Z
end
local function cell(x,z) return math.floor(x/TILE)..","..math.floor(z/TILE) end

-- name: a map's key; at: the world place of its floor's middle; serial: its number, for its desks' names. arena, rug: the real ones.
-- show(model): called for each piece of it once it is whole, to put it in the world. It is made over several frames beside a running match
-- (it yields), in small models of BIT things each: one model of 4,000 things put in at once is a long frame for everybody. The main one,
-- `model`, holds the desks and the train, and stands for the whole. `turn`: the town's places -> the world.
-- Returns {map, model, bits, turn, desks, fans, boundsCF, boundsSize, train={from,to}}.
local BIT,BITE=120,.003 -- things in one; seconds of a frame
function SmallTown.build(name,at,serial,arena,rug,show)
 local map=Maps[name]
 local x0,z0,x1,z1=table.unpack(map.rug)
 local further={[-1]=0,[1]=0}
 for _,d in map.desks do further[d[1]]=math.max(further[d[1]],d[3] or 0) end
 local left,right,top,bottom=x0-SIDE-further[-1],x1+SIDE+further[1],z0-(map.edge or END),z1+(map.edge or END)
 local turn=CFrame.new(at)*CFrame.Angles(0,math.pi/2,0)*CFrame.new(-(left+right)/2,0,-(top+bottom)/2) -- the town's places -> the world
 local model=Instance.new("Model");model.Name=map.name..serial;model.ModelStreamingMode=Enum.ModelStreamingMode.PersistentPerPlayer
 local bits,bit,held,clock,main={},nil,0,os.clock(),false
 local function whole() if bit then show(bit);bit,held=nil,0 end end
 local function hold(copy)
  if main then
   copy.Parent=model
   if os.clock()-clock>BITE then task.wait();clock=os.clock() end
   return copy
  end
  if not bit then bit=Instance.new("Model");bit.Name=map.name.." piece";bit.ModelStreamingMode=Enum.ModelStreamingMode.PersistentPerPlayer;table.insert(bits,bit) end
  copy.Parent=bit;held+=1
  if held>=BIT then whole() end
  if os.clock()-clock>BITE then task.wait();clock=os.clock() end
  return copy
 end
 local function put(piece,frame) local copy=piece:Clone();copy.CFrame=frame;return hold(copy) end
 local function plain(label,size,frame,color)
  local part=Instance.new("Part");part.Name,part.Anchored,part.CanTouch,part.Size,part.CFrame,part.Color=label,true,false,size,turn*frame,color
  part.TopSurface,part.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth;return hold(part)
 end

 -- The ground: which tile of the real rug lies on each place, and so how far each toy on it moves.
 local from,laid={},{}
 for _,s in map.swap or {} do from[cell(s.to[1],s.to[2])]=Vector3.new(s.from[1],0,s.from[2]) end
 for x=x0,x1-TILE,TILE do for z=z0,z1-TILE,TILE do
  local to=Vector3.new(x,0,z);local source=from[cell(x,z)] or to
  local key=cell(source.X,source.Z);laid[key]=laid[key] or {};table.insert(laid[key],to-source)
 end end
 for _,tile in rug:GetChildren() do
  if tile:IsA("MeshPart") then for _,move in laid[cell(tile.Position.X,tile.Position.Z)] or {} do put(tile,turn*(tile.CFrame+move)) end end
 end
 local green=Color3.fromRGB(34,92,22)
 for _,e in {{(x0+x1)/2,z0-4,x1-x0+16,8},{(x0+x1)/2,z1+4,x1-x0+16,8},{x0-4,(z0+z1)/2,8,z1-z0},{x1+4,(z0+z1)/2,8,z1-z0}} do
  local hem=plain("RugHem",Vector3.new(e[3],.8,e[4]),CFrame.new(e[1],.4,e[2]),green);hem.Material=Enum.Material.Fabric;hem.CanCollide,hem.CanQuery,hem.CastShadow=false,false,false
 end

 -- The town on it: the buildings that stay, whole, and the toys on each tile. (`beam`, `tree` and the rest: one of each to copy.)
 local keep,one={}, {}
 for _,b in map.keep do keep[b]=true end
 local cleared={} -- the plots newly built on: the toys that stood there go
 for _,m in map.move or {} do
  local pieces,low,far={},Vector3.one*math.huge,-Vector3.one*math.huge
  for _,toy in arena.CityToys:GetChildren() do
   if toy:IsA("BasePart") and toy.Name:match("^(.-)/")==m[1] then table.insert(pieces,toy);local half=reach(toy);low=low:Min(toy.Position-half);far=far:Max(toy.Position+half) end
  end
  local place=CFrame.new(m[2],0,m[3])*CFrame.Angles(0,(m[4] or 0)*math.pi/2,0)*CFrame.new(-(low.X+far.X)/2,0,-(low.Z+far.Z)/2)
  for _,piece in pieces do put(piece,turn*place*piece.CFrame) end
  local w,d=(far.X-low.X)/2+4,(far.Z-low.Z)/2+4;if (m[4] or 0)%2==1 then w,d=d,w end
  table.insert(cleared,{m[2],m[3],w,d})
 end
 for _,f in map.fans or {} do
  for _,toy in arena.CityToys:GetChildren() do if toy.Name:find("^floor%-fan") and toy.Position.X<0 then put(toy,turn*(toy.CFrame+Vector3.new(f[1]+600,0,f[2]))) end end
  table.insert(cleared,{f[1],f[2],82,82})
 end
 local function gone(p) for _,c in cleared do if math.abs(p.X-c[1])<c[3] and math.abs(p.Z-c[2])<c[4] then return true end end return false end
 for _,toy in arena.CityToys:GetChildren() do
  if not toy:IsA("BasePart") then continue end
  local building=toy.Name:match("^(.-)/")
  if building then
   if keep[building] then put(toy,turn*toy.CFrame) end
   continue
  end
  local known=one[toy.Name]
  if not known or toy.Name=="monorail-beam" and toy.Size.Z>known.Size.Z then one[toy.Name]=toy end
  if stands(toy) then for _,move in laid[cell(toy.Position.X,toy.Position.Z)] or {} do if not gone(toy.Position+move) then put(toy,turn*(toy.CFrame+move)) end end end
 end
 for i,t in map.trees or {} do
  local tree=one["tree-bushy"]
  put(tree,turn*CFrame.new(t[1],tree.Position.Y,t[2])*CFrame.Angles(0,i*2,0)*tree.CFrame.Rotation)
 end

 -- The room: floor, walls and ceiling like the classroom's.
 local wide,deep,high=right-left,bottom-top,map.ceiling
 local middle=Vector3.new((left+right)/2,0,(top+bottom)/2)
 local function sized(piece,size,frame) local copy=put(piece,turn*frame);copy.Size=size;return copy end
 sized(arena.Floor,Vector3.new(wide,10,deep),CFrame.new(middle-Vector3.new(0,5,0)))
 local decor=arena.ClassroomDecor
 local function wall(at,inward) return CFrame.lookAt(at,at+inward) end
 -- A thing of the classroom's, a part or a model, moved by `move` in the town's places.
 local function carry(thing,move)
  if thing:IsA("Model") then local copy=thing:Clone();copy:PivotTo(turn*move*thing:GetPivot());hold(copy) else put(thing,turn*move*thing.CFrame) end
 end
 local function spot(thing) return if thing:IsA("Model") then (thing:GetBoundingBox()).Position else thing.Position end
 -- The classroom's wall a thing is at, as seen from it: x along the wall, straight ahead into the room.
 local function against(p)
  if math.abs(p.X)>1250 then return wall(Vector3.new(math.sign(p.X)*1400,0,p.Z),Vector3.new(-math.sign(p.X),0,0)) end
  return wall(Vector3.new(p.X,0,math.sign(p.Z)*1100),Vector3.new(0,0,-math.sign(p.Z)))
 end
 for i,w in {{Vector3.new(left,0,middle.Z),Vector3.xAxis,deep},{Vector3.new(right,0,middle.Z),-Vector3.xAxis,deep},{Vector3.new(middle.X,0,top),Vector3.zAxis,wide},{Vector3.new(middle.X,0,bottom),-Vector3.zAxis,wide}} do
  local here,long=wall(w[1],w[2]),w[3]
  local function piece(width,low,tall,along) sized(arena.Wall,Vector3.new(width,tall-low,WALL),here*CFrame.new(along,(low+tall)/2,WALL/2)) end
  piece(long+(i>2 and 2*WALL or 0),0,high,0)
  for _,name in {"Wainscot","Baseboard","ChairRail"} do
   local trim=decor[name];local thick=math.min(trim.Size.X,trim.Size.Z) -- (whichever wall this one is from: its length for its thickness once filled the room 160 studs high)
   sized(trim,Vector3.new(thick,trim.Size.Y,long),here*CFrame.new(0,trim.Position.Y,-thick/2)*CFrame.Angles(0,math.pi/2,0))
  end
  for _,q in WALLS[i] do
   local things={}
   if q[1]=="Chalkboard" then for _,part in arena:GetChildren() do if part.Name:find("^Chalkboard") then table.insert(things,part) end end
   else things[1]=decor:FindFirstChild(q[1]) or one[q[1]] end
   local p=if q[1]=="Chalkboard" then Vector3.new(0,0,-1100) else spot(things[1])
   local move=here*CFrame.new(q[2]*long,-(q[3] or 0),0)*against(p):Inverse()
   for _,thing in things do carry(thing,move) end
   for _,frame in decor:GetChildren() do if frame.Name=="PictureFrame" and (frame.Position-p).Magnitude<5 then carry(frame,move) end end
  end
 end
 for _,h in map.hang or {} do
  local thing=decor:FindFirstChild(h[1]) or one[h[1]]
  local p,tall=spot(thing),if thing:IsA("Model") then select(2,thing:GetBoundingBox()).Y else thing.Size.Y
  local y=h[5] or p.Y-(Gameplay.world.height_studs-high)
  local place=CFrame.new(h[2],y,h[3])*CFrame.Angles(0,math.rad(h[4] or 0),0)
  carry(thing,place*CFrame.new(-p))
  local gap=high-y-tall/2
  if gap>8 then
   for _,z in if h[1]=="cardboard-tube" then {-70,70} else {0} do
    local axis=if h[1]=="cardboard-tube" then CFrame.new((thing.CFrame.LookVector*z)) else CFrame.identity
    sized(one.thread,Vector3.new(gap+4,one.thread.Size.Y,one.thread.Size.Z),place*axis*CFrame.new(0,tall/2+gap/2,0)*CFrame.Angles(0,0,math.pi/2))
   end
  end
 end
 sized(arena.Ducts.Ceiling,Vector3.new(wide,WALL,deep),CFrame.new(middle+Vector3.new(0,high+WALL/2,0)))
 local lamp,glow=one["ceiling-light"],arena.CeilingLight
 for _,sx in {-.25,.25} do for _,sz in {-.25,.25} do
  local spot=middle+Vector3.new(sx*wide,high,sz*deep)
  put(lamp,turn*CFrame.new(spot-Vector3.new(0,Gameplay.world.height_studs-lamp.Position.Y,0))*lamp.CFrame.Rotation)
  put(glow,turn*CFrame.new(spot-Vector3.new(0,Gameplay.world.height_studs-glow.Position.Y,0))*glow.CFrame.Rotation)
 end end

 -- The monorail: straight in through one wall and out through the other.
 local train
 if map.train then
  local beam,pylon=one["monorail-beam"],one["monorail-pylon"]
  local step=beam.Size.Z-1
  for x=left+step/2,right,step do put(beam,turn*CFrame.new(x,beam.Position.Y,map.train)*CFrame.Angles(0,math.pi/2,0)) end
  for x=left+60,right-30,100 do put(pylon,turn*CFrame.new(x,pylon.Position.Y,map.train)*CFrame.Angles(0,math.pi/2,0)) end
  for _,x in {left,right} do
   plain("TrainDoorFrame",Vector3.new(14,48,40),CFrame.new(x,136,map.train),Color3.fromRGB(120,84,52)).Material=Enum.Material.Wood
   plain("TrainDoor",Vector3.new(16,40,32),CFrame.new(x,136,map.train),Color3.fromRGB(24,20,18)).Material=Enum.Material.SmoothPlastic
  end
  local cars=arena.CityToys:FindFirstChild("MonorailTrain",true)
  if cars then cars:Clone().Parent=model end
  train={from=turn*Vector3.new(left,0,map.train),to=turn*Vector3.new(right,0,map.train)}
  model:SetAttribute("TrainFrom",train.from);model:SetAttribute("TrainTo",train.to)
 end

 -- The desks: the classroom's DeskSouth3 with its chair, hangar, runway, ring and lights.
 local source=arena.DeskSouth3
 local base=CFrame.new(source.Position.X,0,source.Position.Z)
 local kit={arena.DeskSouth3,arena.DeskSouth3Base,arena.ChairSouth3}
 for _,toy in arena.CityToys:GetChildren() do
  if KIT[toy.Name] and math.abs(toy.Position.X-base.X)<=source.Size.X/2+5 and math.abs(toy.Position.Z-base.Z)<300 then table.insert(kit,toy) end
 end
 for _,thing in decor:GetChildren() do
  if (thing.Name:find("^PencilCup") or thing.Name:find("^Backpack")) and math.abs(spot(thing).X-base.X)<200 and spot(thing).Z>0 then table.insert(kit,thing) end
 end
 local fans={}
 local function blow(fan,x,z)
  local size=Vector3.new(table.unpack(fan.halfsize))*2;local tall=math.min(size.Y,high-20)
  local place=turn*Vector3.new(x,20+tall/2,z)
  table.insert(fans,{Name=fan.id..#fans,upward=fan.kind=="upward",Position=place,Size=Vector3.new(size.X,tall,size.Z),Direction=Vector3.new(table.unpack(fan.direction)).Unit})
  model:SetAttribute("Fan"..#fans,place);model:SetAttribute("FanSize"..#fans,Vector3.new(size.X,tall,size.Z))
 end
 for _,fan in Gameplay.world.fans do
  local x,z=fan.center[1],fan.center[3]
  if x>x0 and x<x1 and z>z0 and z<z1 then blow(fan,x,z) end
 end
 for _,f in map.fans or {} do blow(Gameplay.world.fans[1],f[1],f[2]) end
 local desks={}
 whole();main=true;show(model) -- (in the world from here on, filled a little a frame. The fans are on it already: FanWind reads them as it arrives. Its Slot, set last by FlightService, says it is all there)
 for i,d in map.desks do
  local side,z,out=d[1],d[2],DESK_OUT+(d[3] or 0)
  local spot=turn*Vector3.new(side<0 and x0-out or x1+out,0,z)
  local frame=CFrame.new(spot)*CFrame.Angles(0,side<0 and 0 or math.pi,0)
  local id=(side<0 and "South" or "North")..(serial*10+i) -- (no two desks anywhere share a name)
  for _,piece in kit do
   if piece:IsA("Model") then carry(piece,turn:Inverse()*frame*base:Inverse());continue end
   local copy=piece:Clone();copy.CFrame=frame*base:ToObjectSpace(piece.CFrame)
   copy.Name=piece.Name:gsub("South3",id)
   if piece==source then copy:SetAttribute("TallyMarks",nil);table.insert(desks,copy) end
   hold(copy)
  end
 end

 local count=#model:GetDescendants()
 for _,b in bits do count+=#b:GetDescendants() end
 model:SetAttribute("Pieces",count);model:SetAttribute("Turn",turn);model:SetAttribute("Map",name);model:SetAttribute("Bit",map.name.." piece");model:SetAttribute("Bits",#bits);model:SetAttribute("Middle",at+Vector3.new(0,high/2,0));model:SetAttribute("Room",Vector3.new(deep,high,wide))
 return {map=map,model=model,bits=bits,turn=turn,desks=desks,fans=fans,train=train,boundsCF=CFrame.new(at+Vector3.new(0,high/2,0)),boundsSize=Vector3.new(deep,high,wide),
  cars=train and function(now) return MonorailRules.straight(train.from,train.to,now) end or nil}
end
return SmallTown
