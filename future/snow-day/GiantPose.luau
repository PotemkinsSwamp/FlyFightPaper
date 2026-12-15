-- Shared Snow Day pose. The only networked movement is one committed swing.
local Pose = {}
Pose.lock=.58
Pose.release=1.10
Pose.speed=158
Pose.gravity=48
Pose.ballRadius=10
Pose.reach=119
Pose.city=Vector3.new(533,0,511).Unit
local CF, V = CFrame, Vector3
local function smooth(t)
	t = math.clamp(t,0,1)
	return t*t*(3-2*t)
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
			grip=base:PointToObjectSpace(cuff.CFrame*(V.new(-side*10,34,8)*(cuff.Size.Y/9.6))),
			rest=CF.lookAt(shoulder,center).Rotation}
	end
	return rig
end

local function level(v) return V.new(v.X,0,v.Z) end

-- Face the rug. The extra strip beyond the cone protects both sets of desks.
function Pose.inLane(rig,pos)
	local d=level(pos-rig.base.Position)
	return d.Magnitude>=155 and d.Magnitude<=820 and d:Dot(Pose.city)>=d.Magnitude*.64
		and math.abs(pos.Z)<484 and pos.Y>22 and pos.Y<420
end

function Pose.choose(rig,pos,v)
	local d=pos-rig.base.Position
	local flat=level(d)
	if d.Y< -23 or d.Y>140 or flat.Magnitude>168 then return end
	local ahead=math.clamp((flat.Magnitude-77)/math.max(80,level(v).Magnitude),.08,.38)
	local q=rig.base:PointToObjectSpace(pos+v*ahead)
	if math.min(flat.Magnitude,level(q).Magnitude)>Pose.reach then return end
	local bearing=math.atan2(q.X,q.Z)
	return {kind="swat",turn=bearing,pitch=math.clamp(math.atan2(q.Y-46,math.max(34,level(q).Magnitude)),-.88,1.12),
		duration=.86},flat.Magnitude
end

function Pose.timing(plan,t)
	if not plan then return 0,0 end
	local age=t-plan.at
	local wind=if plan.kind=="throw" then .4 elseif plan.kind=="swat" then .235 else .16
	local recover=if plan.kind=="throw" then .46 else .28
	return smooth(age/wind)*smooth((plan.duration-age)/recover),age
end

local function angle(plan,t)
	if not plan then return 0 end
	local weight=Pose.timing(plan,t)
	local turn=plan.turn*weight
	if plan.from then
		local f=1-smooth((t-plan.at)/.235)
		turn+=plan.from.turn*Pose.timing(plan.from,math.min(t,plan.at))*f
	end
	return turn
end

function Pose.turn(rig,plan,t)
	if not plan then return CF.identity end
	return rig.base*CF.Angles(0,angle(plan,t),0)*rig.base:Inverse()
end

-- Keep both yardsticks pivoted at their buried ends. The second hand
-- trails the first, closing across the escape path from the other side.
local function gesture(plan,side,age)
	local lead=side==plan.side
	if plan.kind=="swat" then
		local swing=smooth((age-(lead and .13 or .23))/.32)
		return side*(1.17-1.59*swing),plan.pitch+(lead and 1 or -1)*(.47-.82*swing)
	elseif plan.kind=="throw" then
		local draw=smooth((age-.28)/.46)
		local drive=smooth((age-.79)/.43)
		local finish=smooth((age-1.15)/.31)
		if lead then
			-- Lift outside the bucket, wind behind the shoulder, then follow
			-- through across the chest. The other hand points and retracts.
			return side*(1.04+1.34*draw-2.30*drive-.65*finish),
				.17+.48*draw+.60*math.sin(drive*math.pi)-.37*drive-.59*finish
		end
		return side*(1.36-.99*draw+1.12*drive),-.22+.44*draw-.50*drive
	end
	local pulse=math.sin(age*16+side*.9)
	if plan.variant==1 then return side*(1.28+pulse*.26),.9+.46*pulse end
	if plan.variant==2 then return side*(.77+.36*pulse),.66+.53*math.cos(age*18) end
	return side*(1.48+.27*pulse),if lead then .68+.63*pulse else -.29+.21*pulse
end

function Pose.arm(rig,side,plan,t)
	local arm=rig.arms[side]
	local weight,age=Pose.timing(plan,t)
	local idle=CF.Angles(.045*math.cos(t*1.85),.07*math.sin(t*1.35+side),.08*math.sin(t*1.9+side))
	local frame=idle*arm.rest
	if plan and plan.from and age<.235 then
		local yaw,pitch=gesture(plan.from,side,math.min(t,plan.at)-plan.from.at)
		local previous=Pose.timing(plan.from,math.min(t,plan.at))
		frame=frame:Lerp(polar(yaw,pitch),previous)
		if age<0 then weight=0 end
	end
	if plan and weight>0 then
		local yaw,pitch=gesture(plan,side,age)
		local roll=if plan.kind=="throw" then .45*side else .34*side
		frame=frame:Lerp(polar(yaw,math.clamp(pitch,-1.24,1.39))*CF.Angles(0,0,roll),weight)
	end
	local joint=rig.base*CF.Angles(0,angle(plan,t),0)*CF.new(arm.shoulder)
	return joint*frame*arm.rest:Inverse()*CF.new(-arm.shoulder)*rig.base:Inverse()
end

function Pose.head(rig,plan,t)
	local weight,age=Pose.timing(plan,t)
	local glance=math.sin(t*1.12)*.18
	local pitch,shake,tilt=0,0,0
	if plan then
		if plan.kind=="throw" then
			local drive=smooth((age-.79)/.43)
			pitch=-.08+.18*drive
			tilt=plan.side*(.12-.23*drive)
			shake=plan.side*(.16-.25*drive)
		elseif plan.kind=="swat" then pitch=-plan.pitch*.45
		else
			shake=math.sin(age*22)*.37
			tilt=math.sin(age*14)*.19
			pitch=.12+.18*math.sin(age*16)
		end
	end
	local axis=CF.new(rig.head)*rig.base.Rotation
	local rotation=CF.Angles(pitch*weight+.055*math.cos(t*2.4),
		(1-weight)*glance+(shake-.42)*weight,.07*math.sin(t*1.83)+weight*tilt)
	return Pose.turn(rig,plan,t)*axis*rotation*axis:Inverse()
end

function Pose.scarf(rig,turn,t,wind)
	local knot=rig.base*CF.new(0,54,28)
	local twitch=math.sin(t*3.6)*.062+wind*math.sin(t*8.4)*.10
	return turn*knot*CF.Angles(.03*math.cos(t*2.5),twitch*.64,twitch)*knot:Inverse()
end

function Pose.held(rig,plan,t)
	local arm=rig.arms[plan.side]
	local hand=Pose.arm(rig,plan.side,plan,t)
	return hand*(rig.base*arm.grip),Pose.ballRadius*smooth((t-plan.at-.20)/.22)
end

function Pose.path(ball,t)
	local age=math.clamp(t-ball.at,0,ball.life)
	return ball.origin+ball.velocity*age-V.yAxis*(.5*Pose.gravity*age*age)
end

return Pose
