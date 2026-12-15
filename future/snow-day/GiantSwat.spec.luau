-- Server during a local Snow Day match. Run from the desk on a healthy plane.
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
local r=game.ReplicatedStorage.FlyFightPaper
local P=require(r.Trial.GiantPose)
local C=require(r.Trial.GiantContact)
local S=require(r.Trial.GiantSwat)
local epoch=assert(r:GetAttribute("SnowRound"))
local orig=workspace.Planes:FindFirstChild(tostring(game.Players:GetPlayers()[1].UserId))
assert(orig and orig:GetAttribute("Health")>0)
local pilot=orig:Clone()
pilot.PrimaryPart=pilot.Root
for _,v in pilot:GetDescendants() do
	if v:IsA("BasePart") then v.Anchored=true end
end
pilot.Parent=game.ServerStorage
local p={model=pilot,body=pilot.Root,drive={},orientation={},id=1}
local service=require(game.ServerScriptService.FlyFightPaper.FlightService)
local f=setmetatable({room=workspace.Arena,pilots={p},records={{deaths=0,collisionDeaths=0}}},{__index=service})
local s=S.start(f,epoch)
local rig=s.rig
local base=rig.base
-- Isolate all gesture attributes from the running match.
rig.model=Instance.new("Model")
s.random=Random.new(45)
s.nextClean=math.huge
local function move(pos,vel,dt)
	local cf=CFrame.lookAt(pos,pos+(if vel.Magnitude>.01 then vel else Vector3.zAxis))
	p.lastCFrame=cf-vel*dt
	pilot:PivotTo(cf)
	p.body.AssemblyLinearVelocity=vel
end
local function start()
	pilot:SetAttribute("Health",120)
	pilot:SetAttribute("State","FLYING")
	s.plan,s.target,s.ball,s.angryUntil=nil,nil,nil,nil
	s.nextSwipe,s.nextThrow,s.nextReact=0,0,0
end
local function finish()
	S.reset(f)
	rig.model:Destroy()
	pilot:Destroy()
end
local function dead() return pilot:GetAttribute("State")=="DESTROYED" end
start()
local zero=Vector3.zero
-- Every visible group at rest, including the light face hardware, bucket,
-- yardsticks and near-stationary mittens. No hit in empty air.
local t=epoch+10
local function check(pos,plan,expected,time)
	move(pos,zero,.01)
	local hit,_,name=C.touch(s.contact,p,plan,.001,time or t,epoch,nil)
	assert(hit==expected,tostring(hit).." / "..tostring(name).." wanted "..tostring(expected))
end
local body=f.room.PondGiant["01 Packed snow"]
check(body.Base.Position,nil,"foot")
check(body.Middle.Position,nil,"coat")
check(P.head(rig,nil,t)*body.Head.Position,nil,"head")
check(P.head(rig,nil,t)*f.room.PondGiant["04 Bucket"]["Bottom of bucket"].Position,nil,"head")
check(P.head(rig,nil,t)*f.room.PondGiant["03 Gym cone"]["Open tip"].Position,nil,"head")
check(base*Vector3.new(51,24,43),nil,nil)
check(base*Vector3.new(0,168,0),nil,nil)
local scarf=f.room.PondGiant["05 Scarf"]
local tail
for _,part in scarf:GetChildren() do
	if part.Name=="Scarf tail" and (not tail or (part.Position-base.Position).Magnitude>(tail.Position-base.Position).Magnitude) then tail=part end
end
check(P.scarf(rig,CFrame.identity,t,0)*tail.Position,nil,"tails")
for _,side in {-1,1} do
	local key=if side<0 then "left" else "right"
	local arm=rig.arms[side]
	local a=P.arm(rig,side,nil,t)
	check(a*(base*arm.center),nil,key)
	check(a*arm.stick["Wood ruler"].Position,nil,key)
	local plan={kind="swat",at=t-.28,duration=.86,side=side,turn=1.1,pitch=.15}
	for _,other in {-1,1} do
		local palm=P.arm(rig,other,plan,t)*(base*rig.arms[other].center)
		check(palm,plan,if other<0 then "left" else "right")
	end
end
local swats=0
for _,hz in {10,30,60} do
	for i=1,8 do
		start()
		s.nextThrow=math.huge
		local frame=base*CFrame.Angles(0,math.pi*i/4,0)
		local v=frame:VectorToWorldSpace(Vector3.new(0,0,-106))
		local saw=false
		for j=0,3*hz do
			move(frame*Vector3.new(75,55,180-106*j/hz),v,1/hz)
			S.step(f,1/hz,epoch+j/hz,epoch)
			saw=saw or (s.plan and s.plan.kind=="swat")
			if dead() then
				assert(pilot:GetAttribute("DeathCause")=="collision" and p.respawnAt)
				swats+=1
				break
			end
		end
		assert(saw,"no swing")
	end
end
assert(swats==24,swats)
start()
move(body.Head.Position,zero,.02)
p.spawnProtectionUntil=workspace:GetServerTimeNow()+60
S.step(f,.02,epoch,epoch)
assert(not s.plan and not dead())
p.spawnProtectionUntil=nil
pilot:SetAttribute("State","TAKEOFF")
S.step(f,.02,epoch,epoch)
assert(not s.plan and not dead())
pilot:SetAttribute("State","FLYING")
S.step(f,.02,epoch,epoch)
assert(dead())

for _,speed in {90,106,120} do
 start()
 local launched=false
 for i=0,180 do
  local pos=base.Position+P.city*(390-speed*i/60)+Vector3.yAxis*(160-base.Position.Y)
  move(pos,-P.city*speed,1/60)
  S.step(f,1/60,epoch+i/60,epoch)
  if s.ball then launched=true end
  if dead() then break end
 end
 assert(launched and dead() and p.how.kind=="pondBall")
end

local city=P.city
for _,side in {-1,1} do
	for n=-1125,1125,450 do
		for z=520,920,20 do
			assert(not P.inLane(rig,Vector3.new(n,109,side*z)))
		end
	end
end
local function lane(d)
	return base.Position+city*d+Vector3.yAxis*(116-base.Position.Y)
end
start()
move(lane(250),zero,.02)
S.step(f,.02,t,epoch)
assert(s.plan and s.plan.kind=="throw")
move(lane(250)-Vector3.zAxis*240,zero,.02)
S.step(f,.02,t+P.release+.01,epoch)
assert(not s.ball,"threw behind the pond")
start()
move(lane(250),zero,.02)
S.step(f,.02,t,epoch)
move(lane(90),zero,.02)
S.step(f,.02,t+.25,epoch)
assert(s.plan.kind=="swat" and not s.target)
start()
move(lane(250),zero,.02)
for i=0,90 do
	S.step(f,1/30,t+i/30,epoch)
	if dead() then break end
end
assert(dead() and p.how.kind=="pondBall")
start()
move(lane(390),zero,.02)
S.step(f,.02,t,epoch)
assert(not s.plan,"should see cover")
start()
local origin=base*Vector3.new(0,0,99)
local path=base:VectorToWorldSpace(Vector3.new(0,0,-101))
assert(not S.react(f,origin,path,1,t,{Distance=20},nil))
assert(not S.react(f,origin,path,1,t,nil,.08))
assert(S.react(f,origin,path,1,t))
local previous=s.variant
assert(not S.react(f,origin,path,1,t+.04))
S.step(f,.02,t,epoch)
assert(s.plan.kind=="rage" and not dead())
assert(S.react(f,origin,path,1,t+1.5) and s.variant~=previous)
f.safe=true
S.step(f,.02,t+2,epoch)
assert(not f.giant and not s.contact.world.Parent and not rig.model:GetAttribute("SwatPlan") and not rig.model:GetAttribute("PondMood"))
finish()
return "Passed",swats
