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
assert(total==47,total)
for i=1,20 do assert(nodes:FindFirstChild(i.."A") and nodes:FindFirstChild(i.."B")) end

local now=workspace:GetServerTimeNow()
local route={top=Vector3.new(400,125,-489),duration=.9,height=22,width=16,
	node=Instance.new("Folder"),yaw=0,lane=17}
local state={routes={route},epoch=now-10,blocked={}}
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
assert(ice.disturb(mock,route.top))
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
ice.step(mock,.1,now,nil)
assert(not state.epoch and not route.node:GetAttribute("broken"))
route.node:Destroy()
p.model:Destroy()
q.model:Destroy()
return "Passed"
