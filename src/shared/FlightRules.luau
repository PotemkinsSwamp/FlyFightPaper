-- Resource and validation rules. Roblox owns movement and collision geometry.
local Rules = {}
local Config = require(script.Parent.Parent.Generated.Gameplay).flight
local Rooms = require(script.Parent.Rooms)

function Rules.finite(value)
	return type(value) == "number" and value == value and math.abs(value) < math.huge
end
function Rules.vector(value)
	return typeof(value) == "Vector3" and Rules.finite(value.X) and Rules.finite(value.Y) and Rules.finite(value.Z)
end
function Rules.lift(current, maximum, dt)
	return math.clamp(current - math.max(0, dt), 0, maximum)
end
-- An upward fan adds Lift for as long as the plane stays in its gust, every pass (Alan, 2026-10-13).
function Rules.fanLift(current, maximum, dt)
	return math.min(maximum, current + Config.fan_lift_per_second * dt)
end
function Rules.limitPitch(direction)
 local limit=math.sin(math.rad(Config.pitch_limit_deg))
 if math.abs(direction.Y)<=limit then return direction end
 local flat=Vector3.new(direction.X,0,direction.Z)
 if flat.Magnitude<.001 then flat=Vector3.new(0,0,-1) end
 return flat.Unit*math.cos(math.rad(Config.pitch_limit_deg))+Vector3.yAxis*math.sign(direction.Y)*limit
end
function Rules.turnDirection(current, desired, radians)
 local angle=math.acos(math.clamp(current:Dot(desired),-1,1))
 if angle<=radians or angle<.0001 then return desired end
 -- Rotate along the shortest arc; a straight reversal turns flat rather than looping.
 local axis=current:Cross(desired)
 if axis.Magnitude<1e-4 then axis=Vector3.yAxis end
 return CFrame.fromAxisAngle(axis.Unit,radians):VectorToWorldSpace(current).Unit
end
-- Mouse-aim autopilot shared by players and scripted pilots: steer the nose toward an aim
-- direction at the loadout's turn rate, easing in near the target so it never overshoots.
-- Banks hard into big turns and levels the wings when the aim sits near the nose.
-- `up` is the pilot's sky direction. Players pass their aim's up, so loops and inverted flight work;
-- without it (bots) the world is up and pitch stays within the limit, the same as a player's (calmAim).
-- `yaw` (wings) limits left/right turning and `pitch` (tail) up/down; diagonal turns blend the two.
function Rules.autopilot(heading, bank, aim, yaw, pitch, dt, up)
 if not up then aim=Rules.limitPitch(aim) end
 local sky=up or Vector3.yAxis
 local function frameFor(look)
  local flatUp=sky-look*look:Dot(sky)
  if flatUp.Magnitude<1e-3 then flatUp=look:Cross(math.abs(look.X)<.9 and Vector3.xAxis or Vector3.zAxis):Cross(look) end
  return CFrame.lookAt(Vector3.zero,look,flatUp.Unit)
 end
 local before=frameFor(heading):VectorToObjectSpace(aim)
 local side=math.abs(before.X)/math.max(1e-6,math.sqrt(before.X^2+before.Y^2))
 local turn=math.sqrt((yaw*side)^2+(pitch*math.sqrt(1-side^2))^2)
 local angle=math.acos(math.clamp(heading:Dot(aim),-1,1))
 local step=math.min(math.rad(turn)*dt,angle*(1-math.exp(-Config.autopilot_settle_per_s*dt)))
 heading=Rules.turnDirection(heading,aim,step)
 if not up then heading=Rules.limitPitch(heading) end
 local frame=frameFor(heading)
 local around=frame:VectorToObjectSpace(aim)
 local lateral=around.X/math.max(1e-3,math.sqrt(around.X^2+around.Y^2))
 local target=-lateral*math.clamp(angle/math.rad(Config.autopilot_full_bank_deg),0,1)*math.rad(Config.bank_visual_limit_deg)
 bank+=(target-bank)*(1-math.exp(-Config.bank_response*dt))
 return heading,bank,frame*CFrame.Angles(0,0,bank)
end
-- How far the aim turns for each pixel of mouse travel (degrees), by how fast the hand moves (pixels a second): slow,
-- careful aiming as it always was, a fast sweep up to aim_fast_factor times as much, so the hand travels less and a mouse
-- that Windows let go of is slower to leave the window (Alan 2026-12-21, "make ours more like" Wings Fight).
function Rules.mouseTurn(speed)
 local share=math.clamp((speed-Config.aim_slow_px_s)/(Config.aim_fast_px_s-Config.aim_slow_px_s),0,1)
 return Config.aim_degrees_per_pixel*(1+(Config.aim_fast_factor-1)*share*share*(3-2*share))
end
-- The mouse's aim never gets more than aim_lead_max_deg ahead of the nose: past that a flick would end up behind the
-- plane and turn it the other way.
function Rules.leadAim(frame, heading)
 local look=frame.LookVector
 local over=math.acos(math.clamp(look:Dot(heading),-1,1))-math.rad(Config.aim_lead_max_deg)
 local axis=look:Cross(heading)
 if over<=0 or axis.Magnitude<1e-4 then return frame end
 return CFrame.fromAxisAngle(axis.Unit,over)*frame
end
-- When the pilot stops steering, roll the aim back toward the sky so diagonal mouse moves don't leave the
-- view tilted. Skipped near straight up or down, where "sky" has no direction.
function Rules.levelAim(frame, dt)
 local look=frame.LookVector
 if math.abs(look.Y)>.95 then return frame end
 local target=(Vector3.yAxis-look*look.Y).Unit
 local up=frame.UpVector
 local angle=math.atan2(up:Cross(target):Dot(look),up:Dot(target))
 local limit=Config.aim_auto_level_per_s*dt
 return CFrame.fromAxisAngle(look,math.clamp(angle,-limit,limit))*frame
end
-- The nudge for a pilot who is lost in a lesson (Tutorial; Alan 2026-12-24: "it's only supposed to guide you, point your nose where you have to
-- be ... it was too strong and it was actually flying"): past HERD_FREE degrees off `way` the aim is turned back at an easy pace, and hardly at all
-- while their own hand is `steering`, so a hand always wins (a thumb turns the aim at touch_stick_deg_per_s, 110).
local HERD_FREE,HERD_PULL,HERD_MOST,HERD_STEERING=3,2,50,.3 -- degrees; share of what is over, a second; degrees a second at most; share of it while they steer
function Rules.herd(frame, way, dt, steering)
 local look=frame.LookVector
 local over=math.deg(math.acos(math.clamp(look:Dot(way),-1,1)))-HERD_FREE
 if over<=0 then return frame end
 local axis=look:Cross(way)
 if axis.Magnitude<1e-3 then axis=Vector3.yAxis end -- (straight behind: round to a side)
 return CFrame.fromAxisAngle(axis.Unit,math.rad(math.min(over,math.min(over*HERD_PULL,HERD_MOST)*(steering and HERD_STEERING or 1)*dt)))*frame
end
-- Help near walls for new players (Alan 2026-12-26: "it would definitely need to fade"): the aim, on its way into something solid, is turned
-- along it and a little off it. `normal`: that surface's; `side`: the way round when it is met head on; `near`: 0 at the end of the look
-- ahead, 1 touching; `help`: 1 for a new player, down to 0. The plane turns no faster than it can; only its aim is moved.
function Rules.steerClear(frame, normal, side, near, help, dt)
 local look=frame.LookVector
 local along=look-normal*look:Dot(normal)
 if along.Magnitude<Config.wall_help.head_on then along+=side-normal*side:Dot(normal) end
 if along.Magnitude<1e-3 then return frame end
 local way=(along.Unit+normal*Config.wall_help.off).Unit
 local angle=math.acos(math.clamp(look:Dot(way),-1,1))
 local axis=look:Cross(way)
 if angle<1e-4 or axis.Magnitude<1e-6 then return frame end
 return CFrame.fromAxisAngle(axis.Unit,math.min(angle,math.rad(Config.wall_help.turn_deg_s)*help*math.sqrt(math.clamp(near,0,1))*dt))*frame
end
-- Everybody's camera (Alan 2026-12-24, docs/decisions/2026-12-24-calm-camera-for-everybody.md): the aim, and the view behind it, never tips
-- sideways. Level has no meaning straight up or down, so the aim stops pitch_limit_deg above or below the horizon, as a bot's does: no
-- loops, but for who turns on Settings > Screen > Crazy Camera Flight (`legacyCamera`).
function Rules.calmAim(frame)
 local look=frame.LookVector
 local flat=Vector3.new(look.X,0,look.Z)
 if math.abs(look.Y)>.9 and frame.UpVector.Y<0 then flat=-flat end -- (a fast hand went over the top within one frame)
 if flat.Magnitude<1e-3 then flat=Vector3.new(frame.UpVector.X,0,frame.UpVector.Z)*-math.sign(look.Y) end
 local pitch=math.clamp(math.asin(math.clamp(look.Y,-1,1)),-math.rad(Config.pitch_limit_deg),math.rad(Config.pitch_limit_deg))
 return CFrame.lookAt(Vector3.zero,flat.Unit*math.cos(pitch)+Vector3.yAxis*math.sin(pitch))
end
-- A plane left upside down rights itself, even while steered (Alan 2026-12-22, docs/plan/HITS-AND-UPRIGHT-PLAN.md 2): after
-- upright_after_s upside down the aim rolls level. Only the roll changes, never where the nose points. A loop is left alone:
-- one pull (or push) that began right side up and goes on, a pause shorter than that time forgiven (a mouse is lifted),
-- for at most upright_most_s upside down. Tipped sideways is not upside down. `memory`: a table kept between frames;
-- `heading`: the nose. Returns the aim, and whether it is being rolled now.
function Rules.upright(memory, frame, heading, dt)
 local look,up=frame.LookVector,frame.UpVector
 local moved=(heading-(memory.heading or heading))/math.max(dt,1e-4)
 memory.heading,memory.t=heading,(memory.t or 0)+dt
 local pull,side=math.deg(moved:Dot(up)),math.deg(moved:Dot(frame.RightVector))
 local way=math.abs(pull)>=Config.upright_pull_deg_s and math.abs(pull)>=math.abs(side) and math.sign(pull) or 0
 if way~=0 and (up.Y>=0 or way==memory.loop) then memory.loop,memory.loopAt=way,memory.t end
 if memory.loop and memory.t-memory.loopAt>Config.upright_after_s then memory.loop=nil end
 if math.abs(look.Y)>.95 then return frame,false end -- (straight up or down: no sky to roll to)
 memory.under=up.Y<0 and (memory.under or 0)+dt or 0
 local target=(Vector3.yAxis-look*look.Y).Unit
 local angle=math.atan2(up:Cross(target):Dot(look),up:Dot(target))
 if memory.under>=Config.upright_after_s and not memory.loop or memory.under>=Config.upright_most_s then memory.side=memory.side or math.sign(angle) end
 if not memory.side then return frame,false end
 if math.abs(angle)<math.rad(5) then memory.side=nil; return frame,false end
 if math.abs(angle)>math.rad(150) then angle=math.abs(angle)*(memory.side==0 and 1 or memory.side) end -- (one way round, not back and forth)
 local limit=Config.upright_roll_per_s*dt
 return CFrame.fromAxisAngle(look,math.clamp(angle,-limit,limit))*frame,true
end
-- Hard turns cost speed: turning at the full rate keeps (1 - turn_speed_bleed) of cruise.
function Rules.turnSpeedFactor(before, after, dt, turn)
 local used=math.acos(math.clamp(before:Dot(after),-1,1))/math.max(1e-6,math.rad(turn)*dt)
 return 1-Config.turn_speed_bleed*math.clamp(used,0,1)
end
-- The drift (Alan 2026-12-24: "hold brake and turn while having momentum, it kind of flips you faster"): with the brake held, how many
-- times faster the plane turns, and how fast its path follows its nose. `speed` is what it still carries against its `cruise`: at full
-- speed the nose whips round and the plane slides on the old way; as that speed is spent it turns as a braked plane always did.
-- `off`: degrees from the nose to where it is asked to point; flying straight, the brake is only a brake.
function Rules.drift(speed, cruise, off)
 local left=math.clamp((speed/math.max(cruise,1)-Config.brake_speed_factor)/(1-Config.brake_speed_factor),0,1)
 local hard=math.clamp(off/Config.brake_drift_full_deg,0,1)
 return Config.brake_turn_factor+(Config.brake_drift_turn_factor-Config.brake_turn_factor)*left*hard,
  Config.velocity_response+(Config.brake_drift_response-Config.velocity_response)*left*hard
end
-- Out of Lift the plane glides on its momentum (Alan, 2026-10-13): diving speeds it up (past cruise, up to
-- `glide_max_speed_factor` times it), flying level or climbing slows it, so a dive can be traded for a climb. `glide` is the speed so far (nil = just ran out, at cruise).
-- The steady glide angle (the old fixed glide) neither gains nor loses; at stall speed the plane can only sink.
function Rules.glide(glide, direction, cruise, dt)
	local stall = cruise * Config.empty_lift_speed_factor
	local slope = Config.empty_lift_descent_studs_s / stall
	return math.clamp((glide or cruise) + Config.glide_gravity_studs_s2 * (-direction.Unit.Y - slope) * dt, stall, cruise * Config.glide_max_speed_factor)
end
-- Out of Lift the plane flies along its nose at the glide speed. Nearing stall, the climb part fades out and a
-- sink fades in, reaching a flat sink-only glide at stall. It changes smoothly with speed: an on/off switch here
-- flipped every frame during turns (no sink, then sink), the server read the no-sink frames as an illegal climb
-- and snapped the plane back 4 times a second (Alan's camera jitter, worst on slow heavy planes).
-- With Lift left, diving still builds speed and pulling up spends it (Alan's note 5: it's physics), but bounded:
-- never more than `lift_dive_max_speed_factor` times cruise, never below cruise, and level flight eases back to
-- cruise. `momentum` is the speed so far (nil = at cruise).
function Rules.dive(momentum, direction, cruise, dt)
	momentum = momentum or cruise
	local change = Config.glide_gravity_studs_s2 * -direction.Unit.Y - Config.lift_dive_return_per_s * (momentum - cruise)
	return math.clamp(momentum + change * dt, cruise, cruise * Config.lift_dive_max_speed_factor)
end
function Rules.velocity(direction, speed, lift, updraft, glide, cruise)
	if lift > 0 then return direction * speed + Vector3.new(0, updraft, 0) end
	cruise = cruise or speed
	local stall = cruise * Config.empty_lift_speed_factor
	glide = math.clamp(glide or stall, stall, cruise * Config.glide_max_speed_factor)
	local above = math.clamp((glide - stall) / (cruise - stall), 0, 1)
	local velocity = direction * glide
	if velocity.Y > 0 then
		local flat = Vector3.new(direction.X, 0, direction.Z)
		velocity = (flat.Magnitude < 0.01 and Vector3.new(0, 0, -1) or flat.Unit):Lerp(direction, above).Unit * glide
	end
	return velocity + Vector3.new(0, updraft - Config.empty_lift_descent_studs_s * (1 - above), 0)
end
-- How close two planes' centres came in the last `window` seconds, flying straight at their relative velocity (`offset`
-- = other minus mine now). Catches a fast pass that the step-by-step overlap misses: a head-on pair closes 200+
-- studs/s and a player's plane reaches the server in jumps of several studs (Alan 2026-11-07: a bot flew through him).
function Rules.closestPass(offset, relativeVelocity, window)
	local travel = relativeVelocity * window
	local start = offset - travel
	local length = travel:Dot(travel)
	local t = length < 1e-9 and 1 or math.clamp(-start:Dot(travel) / length, 0, 1)
	return (start + travel * t).Magnitude
end
-- Does the straight path a->b cross the world-axis box (centre, size)? Speed power-up holes are boxes measured
-- around each opening, so a plane passing between server checks still counts (slab test).
function Rules.segmentHitsBox(centre, size, a, b)
	local lo, hi, d = 0, 1, b - a
	for _, axis in ipairs({ "X", "Y", "Z" }) do
		local min, max = centre[axis] - size[axis] / 2, centre[axis] + size[axis] / 2
		if math.abs(d[axis]) < 1e-6 then
			if a[axis] < min or a[axis] > max then return false end
		else
			local t1, t2 = (min - a[axis]) / d[axis], (max - a[axis]) / d[axis]
			lo, hi = math.max(lo, math.min(t1, t2)), math.min(hi, math.max(t1, t2))
			if lo > hi then return false end
		end
	end
	return true
end
-- Alan's rule: each power-up adds its bonus and restarts the timer; the time itself never adds up.
function Rules.stackPickup(bonus, untilTime, now, pickups)
	local live = now < untilTime and bonus or 0
	return math.min(live + pickups.speed_bonus, pickups.max_bonus), now + pickups.seconds
end
function Rules.movementAllowed(previous, position, velocity, elapsed, speed)
	if not Rules.vector(position) or not Rules.vector(velocity) then return false end
	local limit = speed * Config.horizontal_fan_speed_factor + 28
	return velocity.Magnitude <= limit * 1.6 and (position - previous).Magnitude <= limit * elapsed + 16
end
function Rules.turnAllowed(previousLook, look, elapsed, turn)
	local angle = math.acos(math.clamp(previousLook:Dot(look), -1, 1))
	return angle <= math.rad(turn) * Config.orientation_angular_headroom * elapsed + math.rad(25)
end
-- Empty Lift: never higher than the fastest speed Lift allows (a dive with Lift: lift_dive_max_speed_factor x cruise)
-- could carry the plane when Lift ran out (v^2 / 2g above stall),
-- less half the glide's sink for every second since, plus fan updrafts. Counted from that moment, not per check,
-- so a jittery speed reading can't trip it.
function Rules.climbAllowed(y, emptyY, cruise, seconds, updraftGain)
	local stall = cruise * Config.empty_lift_speed_factor
	local held = cruise * Config.lift_dive_max_speed_factor
	return y <= emptyY + (held ^ 2 - stall ^ 2) / (2 * Config.glide_gravity_studs_s2)
		- Config.empty_lift_descent_studs_s * 0.5 * seconds + updraftGain + 10
end
-- Hitting a surface more head-on than the crash angle (Alan 2026-10-18: about 25 degrees between the flight
-- path and the wall) destroys the plane. A shallower graze or belly slide is a scrape: it costs health that grows
-- the longer contact lasts (doubling every few tenths of a second), so a quick touch is cheap, a long grind is
-- deadly, and pulling away in time saves the plane. `into` is how fast the plane moves into the surface, `speed`
-- how fast it flies, `touching` how long contact has lasted.
function Rules.crashes(into, speed)
	local combat = require(script.Parent.Parent.Generated.Gameplay).combat
	return into >= math.max(speed, 1) * math.sin(math.rad(combat.collision_crash_angle_deg))
end
function Rules.collisionDamage(into, speed, emptyOnFloor, maximum, dt, touching)
	local combat = require(script.Parent.Parent.Generated.Gameplay).combat
	if emptyOnFloor or Rules.crashes(into, speed) then return maximum end
	return maximum * combat.collision_scrape_health_per_second * 2 ^ ((touching or 0) / combat.collision_scrape_doubling_seconds) * dt
end
-- A beginner's room (Alan 2026-12-22, docs/decisions/2026-12-22-beginner-rooms-forgive-walls.md): there a head-on hit
-- costs a player part of their health and turns the plane away instead of ending it. Bots crash as ever.
function Rules.forgivingRoom()
	return script.Parent.Parent:GetAttribute("RoomClass") == "rookie"
end
-- What such a hit costs, as a share of full health: the straighter in, the more.
function Rules.wallCost(into, speed)
	local combat = require(script.Parent.Parent.Generated.Gameplay).combat
	local wall, from = combat.beginner_wall, combat.collision_crash_angle_deg
	local angle = math.deg(math.asin(math.clamp(into / math.max(speed, 1), 0, 1)))
	return wall.least_health + (wall.most_health - wall.least_health) * math.clamp((angle - from) / (90 - from), 0, 1)
end
-- Where the nose goes after it: turned the shortest way until it points `out` degrees off the surface; dead-on has no
-- shortest way, so it turns round `up` (the pilot's own up: to the side).
function Rules.turnedAway(heading, normal, up, out)
	local left = math.deg(math.acos(math.clamp(heading:Dot(normal), -1, 1))) - (90 - out)
	if left <= 0 then return heading end
	local axis = heading:Cross(normal)
	if axis.Magnitude < 0.05 then axis = up - normal * up:Dot(normal) end
	if axis.Magnitude < 0.05 then axis = normal:Cross(math.abs(normal.Y) < 0.9 and Vector3.yAxis or Vector3.xAxis) end
	return CFrame.fromAxisAngle(axis.Unit, math.rad(left)):VectorToWorldSpace(heading)
end
-- The wall between where a plane's middle was a moment ago and where it is now: the part, its face, and the spot just in front of it (nil: none).
-- The touch below only sees what the plane lies against right now, and a screen that stood still for a moment moves it 20 to 50 studs at once:
-- through the 10-stud floor or into a building, whose faces then push it further in (players 2026-12-24: under the map, stuck in a building).
function Rules.wallBetween(from, to, cast)
	if (to - from).Magnitude < 1e-3 then return nil end
	local hit = Rooms.raycast(from, to - from, cast)
	if hit then return hit.Instance, hit.Normal, hit.Position + hit.Normal * 1.5 end
	return nil
end
-- Which solid part a plane's exact-shape Colliders touch, and that surface's outward normal. Shared by the
-- server (damage) and the pilot's client (stops the plane at the surface at once instead of a moment later).
function Rules.contact(model, travel, overlap, single)
	local colliders = model:FindFirstChild("Colliders")
	local body = model:FindFirstChild("Root")
	if not colliders or not body then return nil end
	-- Cheap gate first: anything solid near the flight body at all?
	local near = {}
	for _, world in Rooms.worlds() do
		if #world:GetPartBoundsInBox(body.CFrame, (model:GetAttribute("ContactSize") or body.Size) * 1.5, overlap) > 0 then table.insert(near, world) end
	end
	if #near == 0 then return nil end
	for _, piece in ipairs(colliders:GetChildren()) do
		local touching, world
		for _, one in near do
			touching, world = one:GetPartsInPart(piece, overlap)[1], one
			if touching then break end
		end
		if touching then
			-- The face it entered: look back along the flight path; a side scrape falls back to the nearest surface.
			single.FilterDescendantsInstances = { touching }
			local reach = piece.Size.Magnitude + 10
			-- A face counts only if it faces the plane's middle (Alan's phone 2026-10-28: sliding along a thin wall, the
			-- look-back ray started beyond it and found its OUTER face, so "out" pointed into the playground and the
			-- slide push carried the plane through). Then: look from the plane's middle toward the touching piece.
			local face = world:Raycast(piece.Position - travel * reach, travel * reach * 2, single)
			if face and (body.Position - face.Position):Dot(face.Normal) > 0 then return touching, face.Normal end
			local toward = piece.Position - body.Position
			face = toward.Magnitude > .01 and world:Raycast(body.Position, toward.Unit * reach, single)
			if face then return touching, face.Normal end
			local offset = body.Position - touching:GetClosestPointOnSurface(body.Position)
			return touching, offset.Magnitude > .01 and offset.Unit or -travel
		end
	end
	return nil
end
-- Did two planes' paper meet between the last frame and this one, as this screen draws them? `mineWas`, `otherWas`: their
-- Roots' CFrames last frame. The exact crash shapes, laid over each other now and swept along the whole way they moved
-- against each other, so a slow phone can't skip a fast pass. Hidden sticker shapes are not paper you can see.
local meetOverlap, meetCast = OverlapParams.new(), RaycastParams.new()
meetOverlap.FilterType, meetCast.FilterType = Enum.RaycastFilterType.Include, Enum.RaycastFilterType.Include
local function paper(model)
	local pieces = {}
	local colliders = model:FindFirstChild("Colliders")
	for _, piece in colliders and colliders:GetChildren() or {} do
		if not piece.Name:find("sticker") then table.insert(pieces, piece) end
	end
	return pieces
end
-- Copies of the last asked plane's pieces, parked far above the room, for the sweep: a plane part is several shapes, and
-- swept from its own place one hits its own neighbours, whatever the filter says (measured 2026-12-22).
local PARKED = CFrame.new(0, 20000, 0)
local parked = { copies = {} }
local function copiesOf(model, pieces)
	if parked.colliders == model:FindFirstChild("Colliders") and #parked.copies == #pieces then return parked.copies end
	if parked.folder then parked.folder:Destroy() end
	parked = { colliders = model:FindFirstChild("Colliders"), folder = Instance.new("Folder"), copies = {} }
	parked.folder.Name = "PlaneSweep"
	for i, piece in pieces do
		local copy = piece:Clone()
		copy:ClearAllChildren()
		copy.Anchored, copy.CanCollide, copy.CanTouch, copy.CanQuery, copy.CFrame = true, false, false, false, PARKED
		copy.Parent = parked.folder
		parked.copies[i] = copy
	end
	parked.folder.Parent = workspace
	return parked.copies
end
function Rules.planesMet(mine, other, mineWas, otherWas)
	local theirs = paper(other)
	if #theirs == 0 then return false end
	meetOverlap.FilterDescendantsInstances, meetCast.FilterDescendantsInstances = theirs, theirs
	local root = mine.Root.CFrame
	local pieces = paper(mine)
	local copies = copiesOf(mine, pieces)
	local from = other.Root.CFrame * otherWas:ToObjectSpace(mineWas) -- where mine was, seen from the other plane as it is now
	for i, piece in pieces do
		if #workspace:GetPartsInPart(piece, meetOverlap) > 0 then return true end
		local back = (from * root:ToObjectSpace(piece.CFrame)).Position - piece.Position
		if back.Magnitude > 0.01 and workspace:Shapecast(copies[i], back, meetCast, piece.CFrame) then return true end
	end
	return false
end
-- How far a plane reaches from its middle, at most (its corners).
function Rules.planeReach(model)
	return (model:GetAttribute("ContactSize") or Vector3.new(16, 6, 16)).Magnitude / 2
end
-- Does the game hold the mouse in this state? `launching`: the launch throw plays. `folded`: seconds since the fold (a
-- pilot is still aiming and firing then; after it the fold cam's cards need the mouse).
function Rules.holdsMouse(state, launching, folded)
	return state == "FLYING" or state == "TAKEOFF" or (state == "DESK" and launching == true) or (state == "DESTROYED" and (folded or 0) < 1)
end
-- Time to take the mouse's hold anew? Windows can drop it in the middle of a flight and the game is never told (measured
-- 2026-12-21), but the pointer then starts from the middle: taken anew before the hand has travelled far (`travel`,
-- pixels since the last time) it can't have reached the window's edge. A hand at rest (`still`, seconds) costs nothing.
function Rules.renewsHold(travel, still, size)
	return travel.Magnitude > math.min(size.X, size.Y) / 4 or (still > 0.1 and travel.Magnitude > 20)
end
-- Roblox reports no mouse movement for two frames after each change of the hold, and a renewal is two changes, one frame
-- apart: these frames after it are blind (the same on every one of five measured).
function Rules.blindFrame(frame)
	return frame == 1 or frame == 2 or frame == 5 or frame == 6
end
-- The fence round a free pointer (MouseFence): would it leave the window within the next frames? `move`: its movement this
-- frame. And is it out already?
function Rules.fenced(at, move, size)
	local to = at + move * 2.5
	return math.min(to.X, to.Y, size.X - to.X, size.Y - to.Y) < 3
end
function Rules.outside(at, size)
	return math.min(at.X, at.Y, size.X - at.X, size.Y - at.Y) < 0
end

return table.freeze(Rules)
