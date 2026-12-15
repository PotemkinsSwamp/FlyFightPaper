-- Shared Snow Day pose. The only networked movement is one committed swing.
local Pose = {}
Pose.windup = 1
Pose.stroke = .42
Pose.returnTime = 1.12
Pose.cooldown = 2.25
Pose.finish = Pose.windup + Pose.stroke + Pose.returnTime
local CF, V = CFrame, Vector3
local function smooth(t)
	t = math.clamp(t,0,1)
	return t*t*(3-2*t)
end
local function wrap(a)
	return math.atan2(math.sin(a),math.cos(a))
end
local function polar(yaw,pitch)
	local h = math.cos(pitch)
	return CF.lookAt(V.zero,V.new(math.sin(yaw)*h,math.sin(pitch),math.cos(yaw)*h))
end

-- Read the shoulder and palm from the approved model. No second set of arm lengths.
function Pose.rig(model)
	local torso=model:WaitForChild("01 Packed snow")
	local base=torso:WaitForChild("Base").CFrame
	local rig={base=base, head=torso:WaitForChild("Head").Position,model=model,arms={}}
	for _,side in {-1,1} do
		local stick=model:WaitForChild(if side<0 then "06 Raised yardstick" else "07 Low yardstick")
		local glove=model:WaitForChild(if side<0 then "08 High mitten" else "09 Low mitten")
		local wood=stick:WaitForChild("Wood ruler")
		local cuff=glove:WaitForChild("Wool cuff")
		local shoulder=base:PointToObjectSpace(wood.Position-wood.CFrame.RightVector*(wood.Size.X/2-1))
		local center=base:PointToObjectSpace(cuff.Position+cuff.CFrame.UpVector*cuff.Size.Y*2.4)
		rig.arms[side]={stick=stick,glove=glove,center=center,shoulder=shoulder,
			length=(center-shoulder).Magnitude,rest=CF.lookAt(shoulder,center).Rotation}
	end
	return rig
end

function Pose.choose(rig,position,velocity)
	local p=rig.base:PointToObjectSpace(position)
	if p.Magnitude>245 then return nil end
	local v=rig.base:VectorToObjectSpace(velocity)
	local lead=v*(Pose.windup+Pose.stroke*.5)
	if lead.Magnitude>145 then lead=lead.Unit*145 end
	local goal=p+lead
	local flat=V.new(goal.X,0,goal.Z)
	if goal.Y<10 or goal.Y>132 or flat.Magnitude<22 or flat.Magnitude>124 then return nil end
	if p.X*v.X+p.Z*v.Z>0 and p.X*p.X+p.Z*p.Z>110*110 then return nil end
	local bearing=math.atan2(flat.X,flat.Z)
	local side=if bearing<0 then -1 else 1
	local arm=rig.arms[side]
	local turn=wrap(bearing-side*math.rad(62))
	local target=CF.Angles(0,-turn,0)*goal-arm.shoulder
	local radius=target.Magnitude
	if radius>arm.length+5 or radius<arm.length-24 then return nil end
	local pitch=math.asin(math.clamp(target.Y/radius,-1,1))
	if pitch<-.63 or pitch>1.2 then return nil end
	return {side=side,turn=turn,aim=math.atan2(target.X,target.Z),
		pitch=math.clamp(pitch,-.43,1.05)}, math.abs(radius-arm.length)
end

function Pose.timing(plan,t)
	local age=t-plan.at
	local after=age-Pose.windup-Pose.stroke
	local weight=smooth(age/.82)*(1-smooth((after-.08)/(Pose.returnTime-.08)))
	local arc=1-2*smooth((age-Pose.windup)/Pose.stroke)
	return weight,arc,age
end

function Pose.turn(rig,plan,t)
	if not plan then return CF.identity end
	local weight=Pose.timing(plan,t)
	return rig.base*CF.Angles(0,plan.turn*weight,0)*rig.base:Inverse()
end

-- A rotation about the buried end of the ruler keeps cuff and palm together.
-- All of stance, windup, contact and recovery are functions of server time.
function Pose.arm(rig,side,plan,t)
	local arm=rig.arms[side]
	local frame=arm.rest
	local turn,weight,arc=0,0,0
	if plan then
		weight,arc=Pose.timing(plan,t)
		turn=plan.turn*weight
	end
	local idle=CF.Angles(.045*math.cos(t*1.85),.07*math.sin(t*1.35+side),
		.08*math.sin(t*1.9+side))
	if plan and side==plan.side then
		local pitch=math.clamp(plan.pitch+arc*.61,-.47,1.22)
		local cocked=polar(plan.aim+side*arc*.83,pitch)
		frame=(idle*arm.rest):Lerp(cocked,weight)
	else
		frame=CF.Angles(0,side*weight*.28,-side*weight*.15)*idle*arm.rest
	end
	local joint=rig.base*CF.Angles(0,turn,0)*CF.new(arm.shoulder)
	return joint*frame*arm.rest:Inverse()*CF.new(-arm.shoulder)*rig.base:Inverse()
end

function Pose.palm(rig,plan,t)
	local arm=rig.arms[plan.side]
	return Pose.arm(rig,plan.side,plan,t)*(rig.base*arm.center)
end

function Pose.head(rig,plan,t)
	local weight,arc=0,0
	if plan then weight,arc=Pose.timing(plan,t) end
	local glance=math.sin(t*1.12)*.18
	local twist=if plan then math.clamp(plan.aim-.42,-1.08,1.08) else 0
	local pitch=if plan then math.clamp(-plan.pitch*.42+.16,-.3,.36) else 0
	local axis=CF.new(rig.head)*rig.base.Rotation
	local rotation=CF.Angles(pitch*weight+.055*math.cos(t*2.4),
		(1-weight)*glance+twist*weight,.07*math.sin(t*1.83)+weight*arc*.11)
	return Pose.turn(rig,plan,t)*axis*rotation*axis:Inverse()
end

return Pose
