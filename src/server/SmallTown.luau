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
-- The classroom's own pictures on each wall, spread evenly: behind the two desks, and along the two sides.
local PICTURES={
 {"DrawingCat","PlaneGarland","DrawingBeach"},{"PlaneParts","StarPilots","DrawingHouse"},
 {"Shapes","DrawingRocket","PlaneHallOfFame","DrawingDino","Birthdays","HandprintTree"},
 {"GiraffeChart","PaperButterflies","FoldAPlane","SolarSystem","ClassRules","ReadingCorner","WeatherChart"},
}
-- Not things that stand on the rug: the desks' own, and what hangs from the ceiling.
local function stands(toy)
 local n=toy.Name
 return not KIT[n] and not n:find("^monorail") and not n:find("^Monorail") and not n:find("^paper%-") and n~="cardboard-tube" and n~="thread" and n~="ceiling-light"
  and n~="ceiling-ring" and n~="saturn"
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
 for i,t in map.trees or {} do
  local tree=one["tree-bushy"]
  put(tree,turn*CFrame.new(t[1],tree.Position.Y,t[2])*CFrame.Angles(0,i*2,0)*tree.CFrame.Rotation)
 end

 -- The room: floor, walls and ceiling like the classroom's.
 local wide,deep,high=right-left,bottom-top,map.ceiling
 local middle=Vector3.new((left+right)/2,0,(top+bottom)/2)
 local function sized(piece,size,frame) local copy=put(piece,turn*frame);copy.Size=size;return copy end
 sized(arena.Floor,Vector3.new(wide,10,deep),CFrame.new(middle-Vector3.new(0,5,0)))
 for _,w in {{wide,WALL,0,-1},{wide,WALL,0,1},{WALL,deep+2*WALL,-1,0},{WALL,deep+2*WALL,1,0}} do
  sized(arena.Wall,Vector3.new(w[1],high,w[2]),CFrame.new(middle+Vector3.new(w[3]*(wide+WALL)/2,high/2,w[4]*(deep+WALL)/2)))
 end
 local decor=arena.ClassroomDecor
 local function wall(at,inward) return CFrame.lookAt(at,at+inward) end
 for i,w in {{Vector3.new(left,0,middle.Z),Vector3.xAxis,deep},{Vector3.new(right,0,middle.Z),-Vector3.xAxis,deep},{Vector3.new(middle.X,0,top),Vector3.zAxis,wide},{Vector3.new(middle.X,0,bottom),-Vector3.zAxis,wide}} do
  local here,long=wall(w[1],w[2]),w[3]
  for _,name in {"Wainscot","Baseboard","ChairRail"} do
   local trim=decor[name]
   sized(trim,Vector3.new(trim.Size.X,trim.Size.Y,long),here*CFrame.new(0,trim.Position.Y,-trim.Size.X/2)*CFrame.Angles(0,math.pi/2,0))
  end
  for n,name in PICTURES[i] do
   local picture=decor["Picture"..name];local p=picture.Position
   local there=if math.abs(p.X)>1350 then wall(Vector3.new(math.sign(p.X)*1400,0,p.Z),Vector3.new(-math.sign(p.X),0,0)) else wall(Vector3.new(p.X,0,math.sign(p.Z)*1100),Vector3.new(0,0,-math.sign(p.Z)))
   local down=math.max(0,p.Y+picture.Size.Y/2+20-high) -- (this ceiling is lower)
   local move=here*CFrame.new(((n-.5)/#PICTURES[i]-.5)*long,-down,0)*there:Inverse()
   put(picture,turn*move*picture.CFrame)
   for _,frame in decor:GetChildren() do if frame.Name=="PictureFrame" and (frame.Position-p).Magnitude<5 then put(frame,turn*move*frame.CFrame) end end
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
 local desks={}
 for i,d in map.desks do
  local side,z,out=d[1],d[2],DESK_OUT+(d[3] or 0)
  local spot=turn*Vector3.new(side<0 and x0-out or x1+out,0,z)
  local frame=CFrame.new(spot)*CFrame.Angles(0,side<0 and 0 or math.pi,0)
  local id=(side<0 and "South" or "North")..(serial*10+i) -- (no two desks anywhere share a name)
  for _,piece in kit do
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
