local Root = game:GetService("ReplicatedStorage").FlyFightPaper
local Rules = require(Root.Shared.FlightRules)
local Flight = require(Root.Generated.Gameplay).flight
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
function Spec.run()
	local result, test = Suite.new()
	local function fly(turn,aim,seconds,heading)
		local dt,bank,angles=1/60,0,{}
		heading=heading or Vector3.new(0,0,-1)
		for _=1,math.floor(seconds*60) do
			local before=heading
			heading,bank=Rules.autopilot(heading,bank,aim,turn,turn,dt)
			assert(math.acos(math.clamp(before:Dot(heading),-1,1))<=math.rad(turn)*dt+1e-4,"turned faster than the loadout allows")
			table.insert(angles,math.deg(math.acos(math.clamp(heading:Dot(aim),-1,1))))
		end
		return angles,bank
	end
	local function settle(angles,within)
		for i,angle in ipairs(angles) do if angle<within then return i/60 end end
		return math.huge
	end
	local behind=Vector3.new(.02,0,1).Unit
	test("starter reverses in under two seconds and heavy is clearly slower",function()
		local starter=settle(fly(116.9,behind,5),3)
		local heavy=settle(fly(72.45,behind,6),3)
		-- Alan asked for faster turn-arounds than the plan's 2-2.5 s (2026-10-07).
		assert(starter>=1.5 and starter<=1.9,"starter reversal "..starter)
		assert(heavy>=starter*1.4,"heavy reversal "..heavy)
	end)
	test("the nose eases onto the aim without overshoot or wobble",function()
		local aim=Vector3.new(1,.3,-1).Unit
		local angles=fly(116.9,aim,4)
		for i=2,#angles do assert(angles[i]<=angles[i-1]+1e-3,"angle grew at frame "..i) end
		assert(angles[#angles]<.1)
	end)
	test("big turns bank hard; aim near the nose levels the wings",function()
		local _,hard=fly(116.9,Vector3.new(1,0,-.2).Unit,.3)
		assert(hard<-math.rad(40),"right turn should bank right")
		local _,level=fly(116.9,Vector3.new(.03,0,-1).Unit,2)
		assert(math.abs(level)<math.rad(2),"near-nose aim should be wings level")
	end)
	test("a fast head-on pass between checks still counts as touching (Alan 2026-11-07)",function()
		-- 300 studs/s closing: one check 10 studs before, the next 10 studs after; the centres crossed 1 stud apart.
		local relative=Vector3.new(0,0,300)
		assert(Rules.closestPass(Vector3.new(1,0,10),relative,.1)<1.01,"crossed in the window")
		assert(Rules.closestPass(Vector3.new(6,0,10),relative,.1)>5.9,"a wide pass stays a miss")
		assert(Rules.closestPass(Vector3.new(0,0,-40),relative,.1)>9.9,"still 10+ studs apart before the pass")
		assert(math.abs(Rules.closestPass(Vector3.new(3,4,0),Vector3.zero,.1)-5)<1e-9,"side by side: just the distance")
	end)
	test("server turn and empty-Lift climb checks allow honest flight only",function()
		assert(Rules.turnAllowed(Vector3.zAxis,Vector3.xAxis,1,116.9))
		assert(not Rules.turnAllowed(Vector3.zAxis,-Vector3.zAxis,.25,116.9))
		-- cruise 110 empty at y 100 (up to 1.25x from a dive): speed buys (137.5^2 - 77^2) / 120 = 108 studs;
		-- the sink allowance is 6 per second
		assert(Rules.climbAllowed(200,100,110,1,0), "a zoom climb paid for with dive speed")
		assert(not Rules.climbAllowed(230,100,110,1,0), "higher than the speed could carry")
		assert(not Rules.climbAllowed(100,100,110,30,0), "holding height for 30 s without Lift")
		assert(Rules.climbAllowed(100,100,110,30,80), "a fan updraft lifts the limit")
	end)
	test("the drift: brake held at speed whips the nose round, and fades as the speed is spent", function()
		local turn, follow = Rules.drift(100, 100, 90)
		assert(math.abs(turn - Flight.brake_drift_turn_factor) < 1e-6 and math.abs(follow - Flight.brake_drift_response) < 1e-6, "full speed, hard turn: the whole drift")
		for _, still in { { 100 * Flight.brake_speed_factor, 90 }, { 100, 0 }, { 0, 90 } } do -- speed spent; flying straight; stopped
			turn, follow = Rules.drift(still[1], 100, still[2])
			assert(math.abs(turn - Flight.brake_turn_factor) < 1e-6 and math.abs(follow - Flight.velocity_response) < 1e-6, "the brake as it was")
		end
		assert(Rules.drift(80, 100, 90) < Rules.drift(90, 100, 90) and Rules.drift(90, 100, 10) < Rules.drift(90, 100, 20), "more speed or a harder turn, more drift")
	end)
	test("empty Lift: diving gains speed, climbing spends it, and a dive buys a climb", function()
		local glide = Rules.glide(nil, Vector3.new(0, -1, 1), 100, 1)
		assert(glide > 100, "starts at cruise and a dive builds past it")
		assert(Rules.glide(100, Vector3.new(0, -1, 0), 100, 10) == 150, "up to 1.5 times cruise")
		local slow = Rules.glide(100, Vector3.zAxis, 100, 1)
		assert(slow < 100 and slow > 70, "level flight slowly bleeds speed")
		assert(Rules.glide(70, Vector3.new(0, 1, 1), 100, 1) == 70, "at stall a climb gains nothing")
		local dived = Rules.glide(70, Vector3.new(0, -1, 1), 100, 1)
		assert(dived > 90, "a steep dive gets the speed back")
		local up = Rules.velocity(Vector3.new(0, 1, 1).Unit, 100, 0, 0, dived, 100)
		assert(up.Y > 0, "and that speed carries a climb")
		assert(Rules.velocity(Vector3.new(0, 1, 1).Unit, 100, 0, 0, 70, 100).Y == -12, "stalled: sink only")
		-- No switch: the turn slowdown (a lower `speed`) must not change the glide, and speed changes it smoothly.
		local level = Vector3.new(0, 0, -1)
		assert(Rules.velocity(level, 100, 0, 0, 72, 100) == Rules.velocity(level, 93, 0, 0, 72, 100), "turning doesn't flip the glide")
		local a, b = Rules.velocity(level, 100, 0, 0, 72, 100), Rules.velocity(level, 100, 0, 0, 72.5, 100)
		assert(a.Y < 0 and math.abs(a.Y - b.Y) < 0.5, "sink changes smoothly near stall")
	end)
	test("with Lift a dive builds bounded speed, level flight eases back and a climb spends it", function()
		local speed
		for _ = 1, 120 do speed = Rules.dive(speed, Vector3.new(0, -1, 1), 100, 1 / 60) end
		assert(speed > 110 and speed <= 125, "two seconds of diving: faster, but at most 1.25x cruise: " .. speed)
		local level = Rules.dive(speed, Vector3.zAxis, 100, 1)
		assert(level < speed and level >= 100, "level flight eases back toward cruise")
		assert(Rules.dive(speed, Vector3.new(0, 1, 1), 100, 2) == 100, "a zoom climb spends it, never below cruise")
		assert(Rules.dive(nil, Vector3.zAxis, 100, 1) == 100, "level from cruise stays at cruise")
	end)
	test("a player can loop: pulling up goes over the top, inverted, and back to level",function()
		local dt,heading,bank,aim=1/60,Vector3.new(0,0,-1),0,CFrame.identity
		local top,backward=-1,-1
		for frame=1,math.floor(4.2*60) do
			if frame<=3.6*60 then aim=aim*CFrame.Angles(math.rad(100)*dt,0,0) end
			heading,bank=Rules.autopilot(heading,bank,aim.LookVector,116.9,116.9,dt,aim.UpVector)
			top=math.max(top,heading.Y);backward=math.max(backward,heading.Z)
		end
		assert(top>.99,"never pointed straight up "..top)
		assert(backward>.95,"never flew back over the top "..backward)
		assert(heading:Dot(Vector3.new(0,0,-1))>.99,"did not finish the loop")
	end)
	test("the aim rolls back toward the sky after the pilot lets go",function()
		local tilted=CFrame.lookAt(Vector3.zero,Vector3.new(0,0,-1))*CFrame.Angles(0,0,math.rad(60))
		for _=1,60 do tilted=Rules.levelAim(tilted,1/60) end
		assert(tilted.UpVector.Y>.999)
		local vertical=CFrame.lookAt(Vector3.zero,Vector3.yAxis,Vector3.zAxis)
		assert(Rules.levelAim(vertical,1/60)==vertical,"straight up has no sky to level toward")
	end)
	-- Flies the aim by `hand(t)` (pitch and yaw in degrees a second in the pilot's own frame) for `secs` from `aim`; returns
	-- how many frames it was being righted, the last aim and the seconds spent upside down.
	local function flies(aim,secs,rate,hand)
		local dt,memory,heading,bank,frames,under=1/60,{},aim.LookVector,0,0,0
		for i=1,secs*60 do
			local pitch,yaw=hand(i*dt); aim=aim*CFrame.Angles(math.rad(pitch)*dt,math.rad(yaw)*dt,0)
			local rolled; local look=aim.LookVector; aim,rolled=Rules.upright(memory,aim,heading,dt)
			assert(aim.LookVector:Dot(look)>.99999,"only the roll changes")
			heading,bank=Rules.autopilot(heading,bank,aim.LookVector,rate,rate,dt,aim.UpVector)
			frames+=rolled and 1 or 0; under+=aim.UpVector.Y<0 and dt or 0
		end
		return frames,aim,under
	end
	test("a full loop is never rolled: fast, slow, with the mouse lifted on the way, or pushed under",function()
		local level=CFrame.identity
		assert(flies(level,3.6,116,function() return 100,0 end)==0)
		assert(flies(level,8,70,function() return 60,0 end)==0,"the slowest plane")
		assert(flies(level,4,116,function(t) return t%.8<.5 and 160 or 0,0 end)==0,"in pulls")
		assert(flies(level,3.6,116,function() return -100,0 end)==0,"an outside loop")
		assert(flies(level,3.6,116,function() return 100,25 end)==0,"a crooked one")
	end)
	test("left upside down it rolls upright after half a second, still being steered; sideways it stays",function()
		local over=CFrame.Angles(0,0,math.pi*.95)
		local frames,aim,under=flies(over,2.5,116,function(t) return 5*math.sin(t*3),60 end)
		assert(frames>10 and aim.UpVector.Y>.6 and under>Flight.upright_after_s-.05 and under<1.2,"turning: "..under)
		frames,aim=flies(CFrame.identity,4.5,116,function(t) return t<1.8 and 100 or 0,t>1.8 and 30 or 0 end)
		assert(frames>10 and aim.UpVector.Y>.9,"half a loop, then along")
		frames=flies(CFrame.Angles(0,0,math.rad(80)),3,116,function() return 0,0 end)
		assert(frames==0,"tipped sideways, between buildings")
	end)
	test("scripted pilots without a sky direction keep the eighty-degree pitch limit",function()
		local heading,bank=Vector3.new(0,0,-1),0
		for _=1,180 do heading,bank=Rules.autopilot(heading,bank,Vector3.yAxis,116.9,116.9,1/60) end
		assert(heading.Y<=math.sin(math.rad(80))+1e-6)
	end)
	test("tail sets up/down turning, wings left/right; hard turns cost speed",function()
		local function seconds(aim)
			local heading,bank=Vector3.new(0,0,-1),0
			for frame=1,600 do
				heading,bank=Rules.autopilot(heading,bank,aim,80,200,1/60,Vector3.yAxis)
				if heading:Dot(aim)>math.cos(math.rad(3)) then return frame/60 end
			end
			return math.huge
		end
		local up,side=seconds(Vector3.new(0,1,-.2).Unit),seconds(Vector3.new(1,0,-.2).Unit)
		assert(up*1.8<side,"fast tail should pitch much quicker than slow wings yaw: "..up.." vs "..side)
		local forward=Vector3.new(0,0,-1)
		assert(Rules.turnSpeedFactor(forward,forward,1/60,120)==1)
		local full=Rules.turnDirection(forward,Vector3.xAxis,math.rad(120)/60)
		assert(math.abs(Rules.turnSpeedFactor(forward,full,1/60,120)-.75)<1e-3)
	end)
	test("the pitch limit keeps a forward direction",function()
		for _,vertical in ipairs({Vector3.yAxis,-Vector3.yAxis}) do
			local direction=Rules.limitPitch(vertical)
			assert(math.abs(direction.Magnitude-1)<1e-6 and math.abs(direction.Y)<=math.sin(math.rad(70))+1e-6)
			assert(Vector3.new(direction.X,0,direction.Z).Magnitude>.17)
		end
		assert(Rules.limitPitch(Vector3.zAxis)==Vector3.zAxis)
	end)
	test("Lift drains in elapsed seconds and clamps at empty", function()
		assert(Rules.lift(90, 90, 1.5) == 88.5)
		assert(Rules.lift(0.1, 90, 1) == 0)
		assert(Rules.lift(90, 90, -1) == 90)
	end)
	test("empty Lift retains steering and descends even when aiming up", function()
		local velocity = Rules.velocity(Vector3.new(1, 1, 0).Unit, 100, 0, 0)
		assert(math.abs(velocity.X - 70) < 1e-5 and velocity.Y == -12 and velocity.Z == 0)
	end)
	test("fan can rescue an empty plane without exceeding full Lift", function()
		assert(Rules.fanLift(0, 90, 1) == 15 and Rules.fanLift(85, 90, 1) == 90)
		assert(Rules.velocity(Vector3.zAxis, 100, 0, 18).Y == 6)
	end)
	test("upward aim at empty Lift never produces invalid velocity", function()
		assert(Rules.vector(Rules.velocity(Vector3.yAxis, 100, 0, 0)))
	end)
	test("a fan keeps adding Lift the longer you stay in it, on every pass", function()
		local lift = 0
		for _ = 1, 20 do lift = Rules.fanLift(lift, 90, .1) end
		assert(math.abs(lift - 30) < 1e-9, "two seconds in the gust: 30 Lift")
		assert(Rules.fanLift(lift, 90, .1) > lift, "a second pass adds more")
	end)
	test("speed power-ups catch a plane passing between checks", function()
		local centre, size = Vector3.new(0, 0, 0), Vector3.new(10, 60, 60)
		assert(Rules.segmentHitsBox(centre, size, Vector3.new(-30, 25, 0), Vector3.new(30, 25, 0)), "off-centre pass inside the hole")
		assert(not Rules.segmentHitsBox(centre, size, Vector3.new(-30, 35, 0), Vector3.new(30, 35, 0)), "pass above the hole")
		assert(not Rules.segmentHitsBox(centre, size, Vector3.new(-30, 0, 0), Vector3.new(-10, 0, 0)), "stopped short")
		assert(Rules.segmentHitsBox(centre, size, Vector3.new(0, 0, 0), Vector3.new(0, 0, 0)), "sitting inside")
	end)
	test("speed power-ups add up and restart the timer, capped", function()
		local cfg = { speed_bonus = 0.25, max_bonus = 1, seconds = 5 }
		local bonus, untilTime = Rules.stackPickup(0, 0, 10, cfg)
		assert(bonus == 0.25 and untilTime == 15)
		bonus, untilTime = Rules.stackPickup(bonus, untilTime, 12, cfg)
		assert(bonus == 0.5 and untilTime == 17, "second bolt adds and restarts, time does not add")
		for _ = 1, 5 do bonus, untilTime = Rules.stackPickup(bonus, untilTime, 13, cfg) end
		assert(bonus == 1, "capped")
		bonus = Rules.stackPickup(bonus, untilTime, 30, cfg)
		assert(bonus == 0.25, "expired stack starts over")
	end)
	test("server accepts normal travel with replication slack", function()
		assert(Rules.movementAllowed(Vector3.new(0, 100, 0), Vector3.new(0, 100, -25), Vector3.new(0, 0, -100), 0.25, 100))
	end)
	test("server rejects teleports, impossible speed and invalid positions", function()
		local origin = Vector3.new(0, 100, 0)
		assert(not Rules.movementAllowed(origin, Vector3.new(400, 100, 0), Vector3.zero, 0.25, 100))
		assert(not Rules.movementAllowed(origin, origin, Vector3.new(900, 0, 0), 0.25, 100))
		assert(not Rules.movementAllowed(origin, Vector3.new(0, math.huge, 0), Vector3.zero, 0.25, 100))
		assert(not Rules.movementAllowed(origin, Vector3.new(0, 100, 700), Vector3.zero, 0.25, 100))
		assert(not Rules.vector(Vector3.new(0/0, 0, 0)))
	end)
	test("a head-on hit destroys; a shallow scrape costs health for as long as it lasts", function()
		local function into(degrees, speed) return speed * math.sin(math.rad(degrees)) end
		assert(Rules.collisionDamage(110, 110, false, 120, 1/60) == 120, "nose-dive into the floor")
		assert(Rules.collisionDamage(into(30, 90), 90, false, 300, 1/60) == 300, "30 degrees into a wall crashes")
		assert(Rules.collisionDamage(into(20, 90), 90, false, 300, 1/60) < 300, "a 20 degree wing graze is a scrape")
		assert(Rules.collisionDamage(into(20, 200), 200, false, 300, 1/60) < 300, "a graze at boost speed is still a scrape")
		assert(Rules.collisionDamage(math.huge, 90, false, 300, 1/60) == 300, "the train's front running into you")
		local function slide(seconds)
			local total = 0
			for t = 0, seconds - 1e-9, 1/60 do total += Rules.collisionDamage(8, 100, false, 120, 1/60, t) end
			return total
		end
		assert(slide(0.1) > 0 and slide(0.1) < 6, "a brief wing clip costs a little: "..slide(0.1))
		assert(slide(1) < 120, "a one-second belly slide is survivable: "..slide(1))
		assert(slide(2.5) >= 120, "a long slide destroys the plane: "..slide(2.5))
		assert(Rules.collisionDamage(0, 100, true, 120, 1/60) == 120, "empty Lift on the floor")
	end)
	test("the mouse is held from LAUNCH until a moment after a fold, and free at the desk and for the fold cam's cards", function()
		for _, state in { "FLYING", "TAKEOFF" } do assert(Rules.holdsMouse(state, false, nil), state) end
		assert(Rules.holdsMouse("DESK", true, nil), "the launch throw")
		assert(Rules.holdsMouse("DESTROYED", false, 0.3), "still firing as you fold")
		assert(not Rules.holdsMouse("DESTROYED", false, 1.2), "the fold cam's cards")
		for _, state in { "DESK", "LANDING", "none" } do assert(not Rules.holdsMouse(state, false, nil), state) end
		assert(not Rules.holdsMouse(nil, false, nil), "no plane")
	end)
	test("the mouse's hold is taken anew before a loose pointer could reach the edge, and when the hand rests", function()
		local size = Vector2.new(1920, 1080)
		assert(Rules.renewsHold(Vector2.new(280, 0), 0, size) and not Rules.renewsHold(Vector2.new(200, 0), 0, size))
		assert(Rules.renewsHold(Vector2.new(30, 0), 0.2, size), "a pause after a move")
		assert(not Rules.renewsHold(Vector2.new(2, 0), 5, size), "a resting hand: once is enough")
	end)
	test("a frozen screen's jump is stopped at the floor or the wall it went through, and free air is no wall", function()
		local floor = Instance.new("Part"); floor.Anchored, floor.Size, floor.Position = true, Vector3.new(200, 10, 200), Vector3.new(0, 4995, 0); floor.Parent = workspace
		local cast = RaycastParams.new(); cast.FilterType, cast.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { floor }
		local part, normal, front = Rules.wallBetween(Vector3.new(0, 5012, 0), Vector3.new(20, 4975, 0), cast)
		local none = Rules.wallBetween(Vector3.new(0, 5012, 0), Vector3.new(60, 5004, 0), cast)
		local still = Rules.wallBetween(Vector3.new(0, 5012, 0), Vector3.new(0, 5012, 0), cast)
		floor:Destroy()
		assert(part == floor and normal.Y > 0.99, "through the floor: the floor, seen from above")
		assert(math.abs(front.Y - 5001.5) < 0.01, "put just in front of it")
		assert(none == nil and still == nil, "over it, or not moving: nothing")
	end)
	test("the calm aim never tips sideways, stops short of straight up, and keeps its way", function()
		local top = math.sin(math.rad(require(game.ReplicatedStorage.FlyFightPaper.Generated.Gameplay).flight.pitch_limit_deg))
		for yaw = 0, 330, 30 do
			for pitch = -85, 85, 17 do
				local frame = CFrame.fromOrientation(math.rad(pitch), math.rad(yaw), math.rad(yaw - 160))
				local calm = Rules.calmAim(frame)
				assert(math.abs(calm.RightVector.Y) < 1e-4 and calm.UpVector.Y > 0, "level at " .. yaw .. " " .. pitch)
				assert(math.abs(calm.LookVector.Y) <= top + 1e-4, "never steeper than the limit")
				if math.abs(pitch) < 60 then assert(calm.LookVector:Dot(frame.LookVector) > 0.9999, "the way it points is kept") end
			end
		end
		local over = CFrame.lookAt(Vector3.zero, Vector3.new(0, 1, 0.1), Vector3.new(0, -0.1, 1)) -- facing -Z, pulled just past straight up
		assert(Rules.calmAim(over).LookVector.Z < 0, "pulled past the top it still faces the way it did")
		assert(Rules.calmAim(CFrame.lookAt(Vector3.zero, Vector3.yAxis, Vector3.zAxis)).LookVector.Z < 0, "straight up is no trouble")
	end)
	test("a beginner's wall costs a quarter of full health at the crash angle and half dead-on", function()
		local function into(degrees, speed) return speed * math.sin(math.rad(degrees)) end
		assert(math.abs(Rules.wallCost(into(25, 100), 100) - 0.25) < 1e-3)
		assert(math.abs(Rules.wallCost(100, 100) - 0.5) < 1e-6 and Rules.wallCost(500, 100) <= 0.5 + 1e-6)
		assert(Rules.wallCost(into(60, 100), 100) > Rules.wallCost(into(40, 100), 100), "the straighter in, the more")
	end)
	test("a beginner's plane is turned until it points 20 degrees off what it hit, from any side", function()
		for _, normal in { Vector3.xAxis, -Vector3.zAxis, Vector3.yAxis, -Vector3.yAxis, Vector3.new(1, 1, 0).Unit } do
			for _, heading in { -normal, (-normal + Vector3.new(0.3, 0.2, 0.5)).Unit, (-normal + Vector3.new(-0.2, 0.4, -0.3)).Unit } do
				local away = Rules.turnedAway(heading, normal, Vector3.yAxis, 20)
				assert(math.abs(math.deg(math.asin(away:Dot(normal))) - 20) < 0.1 and math.abs(away.Magnitude - 1) < 1e-3)
			end
		end
		local leaving = Vector3.new(0.9, 0, 0.1).Unit
		assert(Rules.turnedAway(leaving, Vector3.xAxis, Vector3.yAxis, 20) == leaving, "already on its way out: untouched")
	end)
	test("a slow hand aims as before, a fast one turns three times as far, and faster never turns less", function()
		local slow, fast = Rules.mouseTurn(100), Rules.mouseTurn(2000)
		assert(math.abs(slow - 0.12) < 1e-6 and math.abs(fast - 0.36) < 1e-6)
		for speed = 0, 900, 50 do assert(Rules.mouseTurn(speed + 50) >= Rules.mouseTurn(speed)) end
	end)
	test("the mouse's aim stays within a quarter turn of the nose, on the side it was pushed to", function()
		local nose = Vector3.new(0, 0, -1)
		local near = CFrame.Angles(0, math.rad(60), 0)
		assert(Rules.leadAim(near, nose) == near, "within a quarter turn: untouched")
		for _, far in { CFrame.Angles(0, math.rad(140), 0), CFrame.Angles(math.rad(-120), 0, 0) } do
			local held = Rules.leadAim(far, nose).LookVector
			assert(math.abs(held:Dot(nose)) < 1e-3 and held:Dot(far.LookVector) > 0.6)
		end
	end)
	test("the nudge for a lost pilot: turns the nose back, never beats their own hand", function()
		local way = Vector3.new(0, 0, -1)
		local inside = CFrame.Angles(0, math.rad(2), 0)
		assert(Rules.herd(inside, way, 1 / 60) == inside, "on the way: left alone")
		for _, off in { 40, 120, 180 } do
			local aim = CFrame.Angles(0, math.rad(off), 0)
			local turned = 0
			for _ = 1, 60 do -- (a full thumb the other way: 110 degrees a second)
				local pushed = CFrame.Angles(0, math.rad(110 / 60), 0) * aim
				aim = Rules.herd(pushed, way, 1 / 60, true)
				turned += 110 / 60 - math.deg(math.acos(math.clamp(aim.LookVector:Dot(pushed.LookVector), -1, 1)))
			end
			assert(turned > 90, "their hand wins from " .. off)
			aim = CFrame.Angles(0, math.rad(off), 0)
			for _ = 1, 300 do
				local was = aim
				aim = Rules.herd(aim, way, 1 / 60)
				assert(math.deg(math.acos(math.clamp(aim.LookVector:Dot(was.LookVector), -1, 1))) < 51 / 60, "an easy pace")
			end
			assert(math.deg(math.acos(aim.LookVector:Dot(way))) < 10, "brought round from " .. off)
		end
	end)
	test("the fence stops a pointer about to leave the window and lets it back in", function()
		local size = Vector2.new(1920, 1080)
		assert(not Rules.fenced(Vector2.new(960, 540), Vector2.new(200, 0), size), "middle of the screen")
		assert(Rules.fenced(Vector2.new(100, 540), Vector2.new(-60, 0), size), "a flick to the left edge")
		assert(not Rules.fenced(Vector2.new(100, 540), Vector2.new(-10, 0), size), "slowly toward a button there")
		assert(Rules.fenced(Vector2.new(900, 1079), Vector2.zero, size), "resting on the taskbar's edge")
		assert(not Rules.fenced(Vector2.new(900, 1079), Vector2.new(0, -4), size), "coming back in")
		assert(Rules.outside(Vector2.new(-5, 300), size) and Rules.outside(Vector2.new(900, 1090), size) and not Rules.outside(Vector2.new(0, 0), size))
	end)
	test("help near walls turns an aim that meets one along it, and does nothing for a skilled pilot", function()
		local wall, side = Vector3.new(0, 0, 1), Vector3.xAxis -- a wall ahead, facing us
		local frame = CFrame.lookAt(Vector3.zero, Vector3.new(0, 0, -1))
		assert(Rules.steerClear(frame, wall, side, 0.8, 0, 1 / 60) == frame, "no help left: untouched")
		local turned = frame
		for _ = 1, 100 do
			local before = turned
			turned = Rules.steerClear(turned, wall, side, 0.5, 1, 1 / 60)
			assert(math.deg(before.LookVector:Angle(turned.LookVector)) <= Flight.wall_help.turn_deg_s / 60 + 1e-3, "faster than it may")
		end
		assert(turned.LookVector:Dot(wall) >= -1e-3 and turned.LookVector.X > 0.5, "still flying into it")
		local slanted = CFrame.lookAt(Vector3.zero, Vector3.new(-1, 0, -0.5))
		assert(Rules.steerClear(slanted, wall, side, 0.5, 1, 1 / 10).LookVector.X < -0.5, "it goes on the way it was going, not to the given side")
	end)
	return result
end
return Spec
