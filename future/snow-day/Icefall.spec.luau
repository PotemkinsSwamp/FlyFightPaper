-- Run through the Studio server connection in a local Snow Day match.
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
local root=game.ReplicatedStorage.FlyFightPaper
local ice=require(root.Trial.Icefall)
local nodes=root.IceRoutes
local total=0
for _,node in nodes:GetChildren() do
	local top=node:GetAttribute("top")
	assert(top.Y<628 and (math.abs(top.Z)<=505 or top.Y<80))
	assert(node:GetAttribute("duration")>.2)
	total+=1
end
assert(total>80,total)
for i=1,20 do
	if i~=11 then assert(nodes:FindFirstChild(i.."A") and nodes:FindFirstChild(i.."B")) end
end
for i=1,4 do
	for n=-1,1 do
		local arch=nodes:FindFirstChild("11Arch"..i.."_"..n)
		assert(arch and arch:GetAttribute("Root5"))
	end
end
local left=nodes["1A"]
assert(math.abs(left:GetAttribute("Root1").Y-left:GetAttribute("Root5").Y)>1)

local now=workspace:GetServerTimeNow()
local route={top=Vector3.new(400,125,-489),duration=.9,height=22,width=16,
	node=Instance.new("Folder"),yaw=0,lane=17}
local folder=Instance.new("Folder")
folder.Name="IceContactTest"
local function make(r)
	local base=r.top
	local upper=Instance.new("Part")
	upper.Size=Vector3.new(5,11,5)
	upper.CFrame=CFrame.new(base-Vector3.yAxis*5.5)
	upper.Anchored=true upper.CanCollide=false upper.Transparency=1
	local lower=upper:Clone()
	lower.CFrame=upper.CFrame-Vector3.yAxis*11
	upper.Parent=folder lower.Parent=folder
	r.pieces={{base=base,length=22,diameter=6,boxes={upper,lower}}}
	r.scale=24
end
local second={top=route.top+Vector3.xAxis*24,duration=.9,height=22,width=16,node=Instance.new("Folder"),yaw=0,lane=17}
make(route)
make(second)
local state={routes={route,second},epoch=now-10,nextAt=now+80,blocked={}}
local mock={snowRoutes=state,pilots={},hits=0}
function mock:protected(p) return p.protected end
function mock:damage(p,amount)
	assert(amount==30)
	self.hits+=1
	self.victim=p
end
local function pilot(id,from,to)
	local m=Instance.new("Model")
	m:SetAttribute("State","FLYING")
	local p={model=m,lastPosition=from,body={Position=to},stats={health=120}}
	mock.pilots[id]=p
	return p
end
assert(not ice.disturb(mock,route.top+Vector3.xAxis*80))
assert(ice.disturb(mock,route.top-Vector3.yAxis*21))
assert(ice.disturb(mock,second.top-Vector3.yAxis*10))
second.release=nil
assert(not ice.disturb(mock,route.top))
local at=ice.center(route,.4)
local p=pilot(1,at-Vector3.zAxis*18,at+Vector3.zAxis*18)
local q=pilot(2,at,at)
route.release=now-.45
q.protected=true
ice.fall(mock,route,now,.1,state.epoch)
assert(mock.hits==1 and mock.victim==p and not route.release)
assert(not ice.disturb(mock,route.top))
route.release=now-.45
p.model:SetAttribute("State","TAKEOFF")
ice.fall(mock,route,now,.1,state.epoch)
assert(mock.hits==1)
p.model:SetAttribute("State","FLYING")
p.lastPosition=Vector3.new(400,-8,-489)
p.body.Position=p.lastPosition
route.release=now-1
ice.fall(mock,route,now,.2,state.epoch)
assert(mock.hits==1 and not route.release)
route.top=require(root.Trial.Frost).sites[1]+Vector3.yAxis*200
route.release=now-.5
ice.fall(mock,route,now,.2,state.epoch)
assert(not route.release and mock.hits==1)
-- Cross a hanging tip between updates. The body misses but a wing overlaps.
state.lookup={}
for _,part in second.pieces[1].boxes do state.lookup[part]=second end
state.sweep=RaycastParams.new()
state.sweep.FilterType=Enum.RaycastFilterType.Include
state.sweep.FilterDescendantsInstances={folder}
state.overlap=OverlapParams.new()
state.overlap.FilterType=Enum.RaycastFilterType.Include
state.overlap.FilterDescendantsInstances={folder}
local colliders=Instance.new("Folder")
colliders.Name="Colliders"
colliders.Parent=p.model
local wing=Instance.new("Part")
wing.Anchored=true wing.CanCollide=false wing.Transparency=1
wing.Size=Vector3.new(8,1,1)
wing.Position=second.top+Vector3.new(0,-18,12)
wing.Parent=colliders
p.body.Position=wing.Position+Vector3.xAxis*9
p.lastPosition=p.body.Position-Vector3.zAxis*24
p.model.Parent=folder
folder.Parent=workspace
ice.step(mock,.1,now+2,state.epoch)
folder.Parent=nil
assert(mock.hits==2 and second.scale==0 and not second.release,mock.hits)
assert(ice.growthAt(now,now+11)==0 and ice.growthAt(now,now+19)==1)
ice.step(mock,.1,now,nil)
folder:Destroy()
second.node:Destroy()
assert(not state.epoch and not route.node:GetAttribute("broken"))
route.node:Destroy()
p.model:Destroy()
q.model:Destroy()
return "Passed"
