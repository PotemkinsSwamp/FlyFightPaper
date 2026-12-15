-- Snow Day only. Never move a pilot or drag a glove after a dodge.
local Http=game:GetService("HttpService")
local Pose=require(script.Parent.GiantPose)
local Swat={}
local storage=game:GetService("ServerStorage")
local function exposed(flight,p,now)
	return not (p.held or p.pin or p.drill or p.lessonPlayer or p.gentle)
		and p.model:GetAttribute("State")=="FLYING" and not flight:protected(p,now)
end

-- Check motion in a private world. The mitten stays at rest there and we
-- move the plane relative to it. Nothing here collides in the live classroom.
local function contactWorld(rig,side)
	local world=Instance.new("WorldModel")
	world.Name="PondContact"
	world.Parent=storage
	local hand=Instance.new("Folder")
	hand.Parent=world
	for _,part in rig.arms[side].glove:GetChildren() do
		if part.Name=="Palm" or part.Name=="Heel" or part.Name=="Palm heel" or part.Name=="Thumb" then
			local copy=part:Clone()
			if part.Name=="Thumb" then copy.Size*=Vector3.new(.82,.83,1) end
			copy.CanQuery=true
			copy.Parent=hand
		end
	end
	local params=OverlapParams.new()
	params.FilterType=Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances={hand}
	return {world=world,params=params,copies={}}
end

local function copyHull(contact,hulls)
	local list=contact.copies[hulls]
	if list then return list end
	list={}
	for _,part in hulls:GetChildren() do
		if part:IsA("BasePart") then
			local ghost=part:Clone()
			ghost:ClearAllChildren()
			ghost.Anchored=true
			ghost.Parent=contact.world
			table.insert(list,{part,ghost})
		end
	end
	contact.copies[hulls]=list
	return list
end

local function discard(state)
	if state.contact then state.contact.world:Destroy() state.contact=nil end
end

function Swat.reset(flight)
	local state=flight.giant
	if not state then return end
	discard(state)
	state.rig.model:SetAttribute("SwatPlan",nil)
	for _,p in pairs(flight.pilots) do
		if p.model then p.model:SetAttribute("PondWarningUntil",nil) end
	end
	flight.giant=nil
end

function Swat.start(flight,epoch)
	local rig=Pose.rig(flight.room.PondGiant)
	flight.giant={rig=rig,epoch=epoch,nextAt=0}
	return flight.giant
end

local function begin(flight,state,now)
	local best,closest,pilot=nil,math.huge,nil
	for _,p in pairs(flight.pilots) do
		if not exposed(flight,p,now) then continue end
		local plan,distance=Pose.choose(state.rig,p.body.Position,p.body.AssemblyLinearVelocity)
		if plan and distance<closest then best,closest,pilot=plan,distance,p end
	end
	if not best then return end
	best.at,best.epoch=now,state.epoch
	state.plan=best
	state.rig.model:SetAttribute("SwatPlan",Http:JSONEncode(best))
	local at=now+Pose.windup+Pose.stroke*.5
	local point=Pose.palm(state.rig,best,at)
	for _,p in pairs(flight.pilots) do
		if exposed(flight,p,now) then
			local future=p.body.Position+p.body.AssemblyLinearVelocity*(at-now)
			if p==pilot or (future-point).Magnitude<100 or (p.body.Position-point).Magnitude<85 then
				p.model:SetAttribute("PondWarningUntil",at+Pose.stroke*.5)
			end
		end
	end
end

-- Sweep both the plane and glove between consecutive server updates. Check
-- native hulls, so an empty corner of the mitten's bounding box is safe.
function Swat.sweep(flight,state,dt,now)
	local plan=state.plan
	local strike=plan.at+Pose.windup
	local first,last=math.max(now-dt,strike),math.min(now,strike+Pose.stroke)
	if first>last or dt<=0 then return end
	if not state.contact then state.contact=contactWorld(state.rig,plan.side) end
	local contact=state.contact
	local near={}
	for _,p in pairs(flight.pilots) do
		if not exposed(flight,p,now) then continue end
		local current=p.body.CFrame
		local prev=p.lastCFrame or current
		local d=(current.Position-prev.Position).Magnitude
		if d>math.max(45,dt*440) then continue end
		if (current.Position-state.rig.base.Position).Magnitude>200+d then continue end
		local colliders=p.model:FindFirstChild("Colliders")
		if not colliders then continue end
		table.insert(near,{p=p,old=prev,current=current,parts=colliders})
	end
	if #near==0 then return end
	local steps=math.max(1,math.ceil((last-first)*150))
	for i=0,steps do
		local at=first+(last-first)*i/steps
		local alpha=math.clamp(1-(now-at)/dt,0,1)
		local hand=Pose.arm(state.rig,plan.side,plan,at)
		local center=hand*(state.rig.base*state.rig.arms[plan.side].center)
		for _,entry in near do
			local pose=entry.old:Lerp(entry.current,alpha)
			if (pose.Position-center).Magnitude>57 then continue end
			local relative=hand:Inverse()*pose*entry.current:Inverse()
			for _,pair in copyHull(contact,entry.parts) do
				local original,ghost=pair[1],pair[2]
				ghost.CFrame=relative*original.CFrame
				if #contact.world:GetPartsInPart(ghost,contact.params)>0 then
					local p=entry.p
					local lost=flight:damage(p,p.model:GetAttribute("Health"),"collision",false,{kind="pondGiant"})
					if lost>0 then
						plan.hit=at
						state.rig.model:SetAttribute("SwatPlan",Http:JSONEncode(plan))
						return
					end
				end
			end
		end
	end
end

function Swat.step(flight,dt,now,epoch)
	local state=flight.giant
	if state and (state.epoch~=epoch or flight.safe) then Swat.reset(flight) state=nil end
	if not epoch or flight.safe or dt<=0 then return end
	state=state or Swat.start(flight,epoch)
	local plan=state.plan
	if not plan then
		if now>=state.nextAt then begin(flight,state,now) end
		return
	end
	local age=now-plan.at
	if not plan.hit then Swat.sweep(flight,state,dt,now) end
	if plan.hit or age>Pose.windup+Pose.stroke then discard(state) end
	if age>=Pose.finish then
		state.rig.model:SetAttribute("SwatPlan",nil)
		state.plan=nil
		state.nextAt=now+Pose.cooldown
	end
end
return Swat
