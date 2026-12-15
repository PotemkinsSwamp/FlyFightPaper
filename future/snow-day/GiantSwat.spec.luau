-- Studio server, local Snow Day round. Test against a copy of the equipped hull.
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
local r=game.ReplicatedStorage.FlyFightPaper
local P=require(r.Trial.GiantPose)
local S=require(r.Trial.GiantSwat)
local giant=workspace.Arena.PondGiant
local rig=P.rig(giant)
local base=rig.base
local epoch=r:GetAttribute('SnowRound')
local orig=workspace.Planes:FindFirstChild(tostring(game.Players:GetPlayers()[1].UserId))

assert(epoch and orig and orig:GetAttribute("Health")>0,"Join a live round and test from the desk")
local pilot=orig:Clone()
pilot:SetAttribute("State","FLYING")
pilot.PrimaryPart=pilot.Root
for _,v in pilot:GetDescendants() do
	if v:IsA("BasePart") then v.Anchored=true end
end
-- Isolate the animation attributes from the live round.
rig.model=Instance.new("Model")
local p={model=pilot,body={},protected=false}
local f={pilots={p},hits=0}
function f:protected(q) return q.protected end
function f:damage(q,damage,cause,walls,how)
	assert(q==p and damage>0 and damage==q.model:GetAttribute("Health"))
	assert(not walls and cause=="collision" and how.kind=="pondGiant")
	self.hits+=1
	return damage
end
local function run(side,hz,evade,angle)
	local dt=1/hz
	local frame=base*CFrame.Angles(0,angle or 0,0)
	local start=frame*Vector3.new(side*168,60,144)
	local velocity=frame:VectorToWorldSpace(Vector3.new(-side*81,0,-68))
	local function path(t)
		local pos=start+velocity*t
		if evade and t>.25 then
			local rate=math.rad(100)
			local bend=math.min(t-.25,.64)
			local angle=rate*bend
			local exit=velocity*math.cos(angle)+Vector3.yAxis*velocity.Magnitude*math.sin(angle)
			pos=start+velocity*(.25+math.sin(angle)/rate)
				+Vector3.yAxis*(velocity.Magnitude*(1-math.cos(angle))/rate)+exit*(t-.25-bend)
			return CFrame.lookAt(pos,pos+exit)
		end
		return CFrame.lookAt(pos,pos+velocity)
	end
	f.hits=0
	f.giant={rig=rig,epoch=epoch,nextAt=0}
	p.body.AssemblyLinearVelocity=velocity
	pilot:SetAttribute("PondWarningUntil",nil)
	local fixed
	for k=0,math.ceil(3*hz) do
		local t=k*dt
		p.lastCFrame=path(t-dt)
		p.body.CFrame=path(t)
		p.body.Position=p.body.CFrame.Position
		pilot:PivotTo(p.body.CFrame)
		S.step(f,dt,epoch+t,epoch)
		if t<P.windup then assert(f.hits==0,"early contact") end
		if k==0 then
			local plan=assert(f.giant.plan,"no warning")
			assert(pilot:GetAttribute("PondWarningUntil")>epoch+1)
			fixed=P.palm(rig,plan,epoch+P.windup+P.stroke*.5)
		elseif f.giant.plan then
			assert((P.palm(rig,f.giant.plan,epoch+P.windup+P.stroke*.5)-fixed).Magnitude<.001)
		end
	end
	assert(not f.giant.contact and not f.giant.plan)
	assert(f.hits==(evade and 0 or 1),tostring(side).." "..hz.." "..tostring(evade).." hits "..f.hits)
end
for _,hz in {10,30,60} do
	for _,side in {-1,1} do
		run(side,hz,false)
		run(side,hz,true)
	end
end
run(1,30,false,math.pi)
run(-1,30,true,math.pi)
assert(not P.choose(rig,base*Vector3.new(0,200,0),Vector3.zero))
assert(not P.choose(rig,base*Vector3.new(0,62,170),base:VectorToWorldSpace(Vector3.zAxis*95)))
p.body.Position=base*Vector3.new(168,60,144)
p.body.AssemblyLinearVelocity=base:VectorToWorldSpace(Vector3.new(-81,0,-68))
p.protected=true
S.step(f,.02,epoch+9,epoch)
assert(not f.giant.plan)
p.protected=false
pilot:SetAttribute("State","TAKEOFF")
S.step(f,.02,epoch+10,epoch)
assert(not f.giant.plan)
pilot:SetAttribute("State","FLYING")
S.step(f,.02,epoch+11,epoch)
assert(f.giant.plan)
S.step(f,.02,epoch+11.1,nil)
assert(not f.giant and not pilot:GetAttribute("PondWarningUntil"))
local flight=require(game.ServerScriptService.FlyFightPaper.FlightService)
local function servicePass(bank)
	local record={deaths=0,collisionDeaths=0}
	local start=base*Vector3.new(168,60,144)
	local v=base:VectorToWorldSpace(Vector3.new(-81,0,-68))
	local actor={id=1,model=pilot,body=pilot.Root,drive={},orientation={}}
	local service=setmetatable({pilots={actor},records={record},
		giant={rig=rig,epoch=epoch,nextAt=0}},{__index=flight})
	local function frame(t)
		local pos=start+v*t
		if bank then pos+=Vector3.new(0,70*math.max(t-.25,0),0) end
		return CFrame.lookAt(pos,pos+v)
	end
	for i=0,90 do
		if pilot:GetAttribute("State")=="DESTROYED" then break end
		actor.lastCFrame=frame((i-1)/60)
		pilot:PivotTo(frame(i/60))
		actor.body.AssemblyLinearVelocity=v
		S.step(service,1/60,epoch+i/60,epoch)
		if i==0 then assert(service.giant.plan,"no service windup") end
	end
	if bank then
		assert(record.deaths==0 and pilot:GetAttribute("State")=="FLYING")
	else
		assert(record.deaths==1 and record.collisionDeaths==1)
		assert(pilot:GetAttribute("State")=="DESTROYED" and pilot:GetAttribute("Health")==0)
		assert(pilot:GetAttribute("DeathCause")=="collision" and actor.respawnAt)
		assert(string.find(pilot:GetAttribute("Message"),"snowman"))
	end
	S.reset(service)
end
servicePass(true)
servicePass(false)
rig.model:Destroy()
pilot:Destroy()
return "Passed"
