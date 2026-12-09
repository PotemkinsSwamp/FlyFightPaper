-- Cosmetic responses shared by fitted hulls and the Studio skin reviews.
-- Sample the rendered frame so remote planes and locally flown planes agree.
local Motion = {}
local clamp = math.clamp
function Motion.new()
	return {speed=0, wind=0, push=0, brake=0, turn=0, phase=0, time=0}
end

function Motion.sample(s, frame, dt, flying)
	if dt <= 0 then return end
	local old = s.frame
	s.frame = frame
	local speed, turn = 0, 0
	if flying and old and dt < .25 then
		local travel = (frame.Position-old.Position).Magnitude
		if travel < 450*dt+3 then
			speed = math.min(260,travel/dt)
			turn = clamp(old:VectorToObjectSpace(frame.LookVector).X/dt,-2,2)
		end
	end
	dt = math.min(dt,.1)
	local follow = 1-math.exp(-9*dt)
	local change = (speed-s.speed)*follow
	s.speed += change
	s.wind = clamp(s.speed/145,0,1.25)
	s.turn += (turn-s.turn)*follow
	local accel = if flying then change/dt/160 else 0
	s.push += (clamp(accel,0,1)-s.push)*follow
	s.time += dt
end

-- Hinges measured on whole-08, in fractions of hull length from its origin.
-- Both pairs stay attached. The smaller rear pair trails the leading stroke.
function Motion.beePose(s, length, dt, apply)
	s.phase = (s.phase+dt*2*math.pi*(3.4+4.1*s.wind+1.6*s.push))%(2*math.pi)
	local swing = math.rad(5+5*s.wind+2*s.push)
	for _, side in {-1,1} do
		local suffix = if side==1 then "R" else "L"
		for i, name in {"forewing","hindwing"} do
			local pivot = (if i==1 then Vector3.new(side*.047,.123,-.084)
				else Vector3.new(side*.061,.101,-.109))*length
			local stroke = math.sin(s.phase-(i-1)*.68)*swing
			local roll = side*(stroke+.035-side*s.turn*.022)
			apply(name..suffix,CFrame.new(pivot)*CFrame.Angles(0,0,roll)*CFrame.new(-pivot))
		end
	end
end
function Motion.bee(s,pieces,base,length,dt)
	Motion.beePose(s,length,dt,function(name,cf) pieces[name].ship.CFrame=base*cf end)
end
return Motion
