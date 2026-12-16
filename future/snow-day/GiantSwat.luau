-- Snow Day only. Server owns all encounters. Local poses share the same clock.
local Http=game:GetService("HttpService")
local Pose=require(script.Parent.GiantPose)
local Contact=require(script.Parent.GiantContact)
local Swat={}
local function exposed(flight,p,now)
	return not (p.held or p.pin or p.drill or p.lessonPlayer or p.gentle)
		and p.model:GetAttribute("State")=="FLYING" and not flight:protected(p,now)
end

function Swat.reset(flight)
	local s=flight.giant
	if not s then return end
	s.contact.world:Destroy()
	for _,key in {"SwatPlan","PondBall","PondMood","PondHit"} do s.rig.model:SetAttribute(key,nil) end
	flight.giant=nil
end

function Swat.start(flight,epoch)
	local rig=Pose.rig(flight.room.PondGiant)
	local wall=RaycastParams.new()
	wall.FilterType=Enum.RaycastFilterType.Include
	wall.FilterDescendantsInstances={flight.room}
	wall.RespectCanCollide=true
	local s={rig=rig,contact=Contact.new(rig),epoch=epoch,wall=wall,random=Random.new(),
		nextThrow=0,nextSwipe=0,nextReact=0,nextClean=0}
	flight.giant=s
	return s
end

function Swat.react(flight,origin,delta,radius,now,wall,plane)
	local s=flight.giant
	if not s or now<s.nextReact or flight.safe then return false end
	local cap=math.min(plane or 1,if wall then wall.Distance/math.max(.001,delta.Magnitude) else 1)
	if not Contact.brushed(s.contact,s.plan,now,s.epoch,origin,delta*cap,radius) then return false end
	local variant=((s.variant or 0)+s.random:NextInteger(1,2)-1)%3+1
	s.variant=variant
	s.nextReact=now+1.05
	s.angryUntil=now+1.65
	s.rig.model:SetAttribute("PondMood",Vector3.new(now-s.epoch,variant,s.random:NextNumber()))
	return true
end

local function begin(s,plan,t)
	plan.at=t
	plan.epoch=s.epoch
	plan.side=if s.random:NextNumber()<.5 then -1 else 1
	if plan.kind=="throw" then
		-- Prefer a release point that faces away from the launch strip.
		local palm=Pose.held(s.rig,plan,t+Pose.release)
		if palm.Z< -486 then plan.side=-plan.side end
	end
	if s.plan then plan.from=s.plan end
	s.plan=plan
	s.rig.model:SetAttribute("SwatPlan",Http:JSONEncode(plan))
end

local function visible(s,pos)
	local head=s.rig.head
	if not workspace:Raycast(head,pos-head,s.wall) then return true end
	local forward=((pos-head)*Vector3.new(1,0,1)).Unit
	local offset=forward:Cross(Vector3.yAxis)*16
	local front=head+forward*34+Vector3.yAxis*5
	for _,eye in {front-offset,front+offset} do
		if not workspace:Raycast(eye,pos-eye,s.wall) then return true end
	end
	return false
end

local function choose(flight,s,t)
	if s.plan and s.plan.kind=="swat" then return end
	local best,near,target,range=nil,math.huge,nil,math.huge
	for _,p in pairs(flight.pilots) do
		if not exposed(flight,p,t) then continue end
		local pos=p.body.Position
		local v=p.body.AssemblyLinearVelocity
		local swing,d=Pose.choose(s.rig,pos,v)
		if swing and d<near then best,near=swing,d end
		if not s.plan and not s.ball and t>=s.nextThrow and Pose.inLane(s.rig,pos) then
			local dist=(pos-s.rig.base.Position).Magnitude
			if dist<range and visible(s,pos) then
				target,range=p,dist
			end
		end
	end
	if best and t>=s.nextSwipe then
		begin(s,best,t)
		s.target,s.aim=nil,nil
		s.nextSwipe=t+best.duration+s.random:NextNumber(.03,.22)
	elseif s.plan then return
	elseif s.angryUntil and s.angryUntil>t then
		begin(s,{kind="rage",turn=s.random:NextNumber(-.55,.55),variant=s.variant,duration=1.12},t)
		s.angryUntil=nil
	elseif target then
		local q=s.rig.base:PointToObjectSpace(target.body.Position)
		begin(s,{kind="throw",turn=math.atan2(q.X,q.Z),duration=1.98},t)
		s.target,s.aim=target,nil
		s.nextThrow=t+s.random:NextNumber(3.3,5.2)
	end
end

-- Take one imperfect look during the backswing. A pilot can change course
-- after that without dragging the throw around. Never aim into the desks.
local function lock(s,p)
	local plan=s.plan
	local origin=Pose.held(s.rig,plan,plan.at+Pose.release)
	local pos=p.body.Position
	if not Pose.inLane(s.rig,pos) then return end
	local v=p.body.AssemblyLinearVelocity
	local wait=Pose.release-Pose.lock
	local line=((pos-s.rig.base.Position)*Vector3.new(1,0,1)).Unit
	local toward=line*math.clamp(line:Dot(v),-130,100)
	local across=v-toward
	local travel=math.clamp(((pos-origin).Magnitude+toward:Dot(line)*wait)
		/(Pose.speed-math.min(toward:Dot(line),36)),1.05,4.9)
	local lead=toward*math.min(wait+travel,3.6)+across*(wait+.46*travel)
	local offset=Vector3.new(s.random:NextNumber(-20,20),s.random:NextNumber(-13,13),s.random:NextNumber(-20,20))
	local goal=pos+lead+offset
	if not Pose.inLane(s.rig,goal) then goal=pos+offset end
	if not Pose.inLane(s.rig,goal) then goal=pos end
	local dv=goal-origin
	if dv:Dot(Pose.city)<0 or math.abs(origin.Z)>=491 then return end
	travel=math.max(1.05,dv.Magnitude/Pose.speed)
	return {at=plan.at+Pose.release,origin=origin,velocity=dv/travel+Vector3.yAxis*(.5*Pose.gravity*travel),life=travel+.32}
end

local function release(flight,s,t)
	local p,ball=s.target,s.aim
	s.target,s.aim=nil,nil
	if not ball or not p.model.Parent or not exposed(flight,p,t) or math.abs(p.body.Position.Z)>=484 then return end
	local at,origin=ball.at,ball.origin
	-- Clip the complete arc to the room before showing it. A roof or the
	-- edge of the protected strip also stops a miss.
	local prev=origin
	local endAt=ball.life
	local samples=math.ceil(endAt*24)
	for i=1,samples do
		local nextPoint=Pose.path(ball,at+endAt*i/samples)
		local delta=nextPoint-prev
		local wall=workspace:Spherecast(prev,Pose.ballRadius,delta,s.wall)
		if wall or math.abs(nextPoint.Z)>=491 then
			ball.life=endAt*(i-1+(if wall then wall.Distance/delta.Magnitude else 0))/samples
			break
		end
		prev=nextPoint
	end
	if ball.life<.045 then return end
	s.ball=ball
	s.rig.model:SetAttribute("PondBall",Http:JSONEncode({epoch=s.epoch,at=at,
		origin={origin.X,origin.Y,origin.Z},velocity={ball.velocity.X,ball.velocity.Y,ball.velocity.Z},life=ball.life}))
end

function Swat.step(flight,dt,now,epoch)
	local s=flight.giant
	if s and (s.epoch~=epoch or flight.safe) then Swat.reset(flight) s=nil end
	if not epoch or flight.safe or dt<=0 then return end
	s=s or Swat.start(flight,epoch)
	if now>=s.nextClean then Contact.clean(s.contact) s.nextClean=now+3 end
	if s.plan and now>=s.plan.at+s.plan.duration then
		s.rig.model:SetAttribute("SwatPlan",nil)
		s.plan,s.target,s.aim=nil,nil,nil
	end
	choose(flight,s,now)
	if s.target and now>=s.plan.at+Pose.lock and not s.plan.locked then
		s.plan.locked=true
		if s.target.model.Parent and exposed(flight,s.target,now) then s.aim=lock(s,s.target) end
	end
	if s.target and now>=s.plan.at+Pose.release then release(flight,s,now) end
	for _,p in pairs(flight.pilots) do
		if not exposed(flight,p,now) then continue end
		local hit=Contact.touch(s.contact,p,s.plan,dt,now,epoch,s.ball)
		if hit then
			local snow=hit=="snowball"
			local kind=if snow or hit=="packed" then "pondBall" elseif hit=="left" or hit=="right" then "pondGiant" else "pondBump"
			local damage=flight:damage(p,if snow then 276 else p.model:GetAttribute("Health"),"collision",false,{kind=kind})
			if damage>0 then
				if snow then
					s.rig.model:SetAttribute("PondBall",nil)
					s.ball=nil
				end
				s.rig.model:SetAttribute("PondHit",p.body.Position)
			end
		end
	end
	if s.ball and now>=s.ball.at+s.ball.life then
		s.rig.model:SetAttribute("PondBall",nil)
		s.ball=nil
	end
end
return Swat
