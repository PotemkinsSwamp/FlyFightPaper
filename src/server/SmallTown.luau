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
-- What stands and hangs along the four walls, as in the classroom: a name, how far along the wall (0: its middle) and, for some, how much lower
-- than there. 1 and 2: behind the left and right desks; 3: the windows' side (WINDOWS), the train's; 4: the blackboard's side.
local WALLS={
 {{"PicturePlaneParts",.3},{"PictureSolarSystem",-.32},{"classroom-bookshelf",-.25},{"FloorPlant1",-.43}},
 {{"WorldMap",.26},{"PictureStarPilots",-.12},{"PictureDrawingRocket",-.4},{"cubby-shelf",.22},{"FloorPlant1",.43}},
 {},
 {{"Chalkboard",0,15},{"classroom-door",.4},{"WallClock",.4,15},{"PicturePaperButterflies",-.42}},
}
local WINDOWS,PANE,SILL,HEAD=490,370,220,500 -- studs: from one window's middle to the next, one's width, its foot and its top
-- Not things that stand on the rug: the desks' own, and what hangs from the ceiling.
local function stands(toy)
 local n=toy.Name
 return not KIT[n] and not n:find("^monorail") and not n:find("^Monorail") and not n:find("^paper%-") and n~="cardboard-tube" and n~="thread" and n~="ceiling-light"
  and n~="ceiling-ring" and n~="saturn" and not n:find("^classroom") and not n:find("cubby") and n~="bulletin-board"
end
local function cell(x,z) return math.floor(x/TILE)..","..math.floor(z/TILE) end

-- name: a map's key; at: the world place of its floor's middle; serial: its number, for its desks' names. arena, rug: the real ones.
-- Returns {model, desks, fans, boundsCF, boundsSize, train={from,to}}.
function SmallTown.build(name,at,serial,arena,rug)
 local map=Maps[name]
 local x0,z0,x1,z1=table.unpack(map.rug)
 local further={[-1]=0,[1]=0}
 for _,d in map.desks do further[d[1]]=math.max(further[d[1]],d[3] or 0) end
 local left,right,top,bottom=x0-SIDE-further[-1],x1+SIDE+further[1],z0-END,z1+END
 local turn=CFrame.new(at)*CFrame.Angles(0,math.pi/2,0)*CFrame.new(-(left+right)/2,0,-(top+bottom)/2) -- the town's places -> the world
 local model=Instance.new("Model");model.Name=map.name..serial;model.ModelStreamingMode=Enum.ModelStreamingMode.PersistentPerPlayer
 local function put(piece,frame) local copy=piece:Clone();copy.CFrame=frame;copy.Parent=model;return copy end
 local function plain(label,size,frame,color)
  local part=Instance.new("Part");part.Name,part.Anchored,part.CanTouch,part.Size,part.CFrame,part.Color=label,true,false,size,turn*frame,color
  part.TopSurface,part.BottomSurface=Enum.SurfaceType.Smooth,Enum.SurfaceType.Smooth;part.Parent=model;return part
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
 for _,toy in arena.CityToys:GetChildren() do
  if not toy:IsA("BasePart") then continue end
  local building=toy.Name:match("^(.-)/")
  if building then
   if keep[building] then put(toy,turn*toy.CFrame) end
   continue
  end
  local known=one[toy.Name]
  if not known or toy.Name=="monorail-beam" and toy.Size.Z>known.Size.Z then one[toy.Name]=toy end
  if stands(toy) then for _,move in laid[cell(toy.Position.X,toy.Position.Z)] or {} do put(toy,turn*(toy.CFrame+move)) end end
 end
 for _,m in map.move or {} do
  local pieces,low,far={},Vector3.one*math.huge,-Vector3.one*math.huge
  for _,toy in arena.CityToys:GetChildren() do
   if toy:IsA("BasePart") and toy.Name:match("^(.-)/")==m[1] then table.insert(pieces,toy);low=low:Min(toy.Position);far=far:Max(toy.Position) end
  end
  local by=Vector3.new(m[2]-(low.X+far.X)/2,0,m[3]-(low.Z+far.Z)/2)
  for _,piece in pieces do put(piece,turn*(piece.CFrame+by)) end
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
  if thing:IsA("Model") then local copy=thing:Clone();copy:PivotTo(turn*move*thing:GetPivot());copy.Parent=model else put(thing,turn*move*thing.CFrame) end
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
  if i~=3 then piece(long+(i>2 and 2*WALL or 0),0,high,0) else
   piece(long+2*WALL,0,SILL,0);piece(long+2*WALL,HEAD,high,0)
   local many=math.floor(long/WINDOWS);local edge=-long/2-WALL
   for n=1,many do
    local along=(n-(many+1)/2)*WINDOWS
    piece(along-PANE/2-edge,SILL,HEAD,(edge+along-PANE/2)/2);edge=along+PANE/2
    for _,part in arena:GetChildren() do
     if (part.Name=="WindowFrame" or part.Name=="WindowGlass") and math.abs(part.Position.Z-250)<200 then carry(part,here*CFrame.new(along,0,0)*wall(Vector3.new(-1400,0,250),Vector3.xAxis):Inverse()) end
    end
   end
   piece(long/2+WALL-edge,SILL,HEAD,(edge+long/2+WALL)/2)
  end
  for _,name in {"Wainscot","Baseboard","ChairRail"} do
   local trim=decor[name]
   sized(trim,Vector3.new(trim.Size.X,trim.Size.Y,long),here*CFrame.new(0,trim.Position.Y,-trim.Size.X/2)*CFrame.Angles(0,math.pi/2,0))
  end
  for x=-long/2+200,long/2-170,350 do -- the paper flags all round
   local flags=one["paper-bunting"];carry(flags,here*CFrame.new(x,high-Gameplay.world.height_studs,0)*against(flags.Position):Inverse())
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
 local desks={}
 for i,d in map.desks do
  local side,z,out=d[1],d[2],DESK_OUT+(d[3] or 0)
  local spot=turn*Vector3.new(side<0 and x0-out or x1+out,0,z)
  local frame=CFrame.new(spot)*CFrame.Angles(0,side<0 and 0 or math.pi,0)
  local id=(side<0 and "South" or "North")..(serial*10+i) -- (no two desks anywhere share a name)
  for _,piece in kit do
   if piece:IsA("Model") then carry(piece,turn:Inverse()*frame*base:Inverse());continue end
   local copy=put(piece,frame*base:ToObjectSpace(piece.CFrame))
   copy.Name=piece.Name:gsub("South3",id)
   if piece==source then copy:SetAttribute("TallyMarks",nil);table.insert(desks,copy) end
  end
 end

 local fans={}
 for _,fan in Gameplay.world.fans do
  local c=Vector3.new(table.unpack(fan.center))
  if c.X>x0 and c.X<x1 and c.Z>z0 and c.Z<z1 then
   local size=Vector3.new(table.unpack(fan.halfsize))*2;local tall=math.min(size.Y,high-20)
   local place=turn*Vector3.new(c.X,20+tall/2,c.Z)
   table.insert(fans,{Name=fan.id,upward=fan.kind=="upward",Position=place,Size=Vector3.new(size.X,tall,size.Z),Direction=Vector3.new(table.unpack(fan.direction)).Unit})
   model:SetAttribute("Fan"..#fans,place);model:SetAttribute("FanSize"..#fans,Vector3.new(size.X,tall,size.Z))
  end
 end
 model:SetAttribute("Pieces",#model:GetDescendants())
 return {model=model,desks=desks,fans=fans,train=train,boundsCF=CFrame.new(at+Vector3.new(0,high/2,0)),boundsSize=Vector3.new(deep,high,wide),
  cars=train and function(now) return MonorailRules.straight(train.from,train.to,now) end or nil}
end
return SmallTown
