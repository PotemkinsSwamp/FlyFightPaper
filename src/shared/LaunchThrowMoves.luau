-- The launch throw's moves (docs/workshop/launch-throw.md; the shot card there is the spec): the kid in the chair
-- reaches into the desk hangar's open back, grabs the plane, winds up like a pitcher and throws it down the runway,
-- and the camera rides along. Hand-keyed: the hips and chest by angles, each arm by a two-joint reach to a target (so
-- the hand lands on the plane on any body), the head by a look-at. Numbers only: no Instances are touched, so the same
-- moves run in the game (src/client/LaunchThrow.luau), in Studio's Edit (tools/launch_throw_preview.lua) and in tests.
-- Everything is in the kid's root frame: forward (down the runway) -Z, the kid's right +X, up +Y.
local Moves = {}
Moves.GRAB, Moves.RELEASE = 0.6, 1.75 -- on the moves' own clock: the hand closes on the plane; the plane leaves the hand
-- The moves' clock against real seconds since LAUNCH: every beat but the throw itself plays slower than it was keyed
-- (Alan 2026-12-02, first Play: "way too fast ... dramatic and fast paced, but not that quick"). { real, moves' }.
-- With dramatic stops (Alan, same day: "dramatic pauses ... slams"): a beat held on the grab, and the pull-back
-- slams to a stop by the ear and hangs there before the throw.
local PACE = { { 0, 0 }, { 0.6, 0.4 }, { 0.95, 0.6 }, { 1.1, 0.62 }, { 1.35, 0.8 }, { 2.05, 1.3 }, { 2.45, 1.34 }, { 2.75, 1.6 }, { 2.93, 1.75 } }
Moves.RELEASE_AT = PACE[#PACE][1] -- real seconds from LAUNCH to the release; after it the clocks run together
Moves.HOLD = 0.25 -- seconds the lens stays behind the kid after the release, watching the follow-through, before it gives chase

local rad = math.rad
local FWD, BACK, RIGHT, UP = -Vector3.zAxis, Vector3.zAxis, Vector3.xAxis, Vector3.yAxis
local function eased(v) v = math.clamp(v, 0, 1); return v * v * (3 - 2 * v) end
local function between(t, a, b) return math.clamp((t - a) / (b - a), 0, 1) end
local function pivot(p, rot) return CFrame.new(p) * rot * CFrame.new(-p) end
local function arc(from, to)
	local axis = from:Cross(to)
	if axis.Magnitude < 1e-6 then return CFrame.identity end
	return CFrame.fromAxisAngle(axis.Unit, math.atan2(axis.Magnitude, from:Dot(to)))
end
-- Through the keys { time, Vector3 } at their times (Catmull-Rom on the times: holds stay held).
local function spline(keys, t)
	local i = 1
	while keys[i + 1] and keys[i + 1][1] <= t do i += 1 end
	if not keys[i + 1] then return keys[i][2] end
	local p1, p2 = keys[i], keys[i + 1]
	local p0, p3 = keys[i - 1] or p1, keys[i + 2] or p2
	local function knot(a, b, ta, tb) return (b - a) / math.max(tb - ta, 1e-3) end
	local h = p2[1] - p1[1]
	local s = (t - p1[1]) / h
	local m1 = (p0 == p1) and Vector3.zero or (knot(p0[2], p1[2], p0[1], p1[1]) + knot(p1[2], p2[2], p1[1], p2[1])) * 0.5 * h
	local m2 = (p3 == p2) and Vector3.zero or (knot(p1[2], p2[2], p1[1], p2[1]) + knot(p2[2], p3[2], p2[1], p3[1])) * 0.5 * h
	if (p1[2] - p2[2]).Magnitude < 1e-3 then m1, m2 = Vector3.zero, Vector3.zero end
	local s2, s3 = s * s, s * s * s
	return p1[2] * (2 * s3 - 3 * s2 + 1) + m1 * (s3 - 2 * s2 + s) + p2[2] * (-2 * s3 + 3 * s2) + m2 * (s3 - s2)
end
-- Eased from key to key: keys { time, value } where value has :Lerp (CFrame, Vector3) or is a number.
local function keyed(keys, t)
	local i = 1
	while keys[i + 1] and keys[i + 1][1] <= t do i += 1 end
	local a, b = keys[i], keys[math.min(i + 1, #keys)]
	local s = eased(between(t, a[1], b[1] + 1e-6))
	if type(a[2]) == "number" then return a[2] + (b[2] - a[2]) * s end
	return a[2]:Lerp(b[2], s)
end

-- The moves' second at `seconds` real seconds after LAUNCH, and back.
function Moves.clock(seconds)
	for i = 2, #PACE do
		local a, b = PACE[i - 1], PACE[i]
		if seconds <= b[1] then return a[2] + (b[2] - a[2]) * math.max(seconds - a[1], 0) / (b[1] - a[1]) end
	end
	return Moves.RELEASE + seconds - Moves.RELEASE_AT
end
function Moves.seconds(t)
	for i = 2, #PACE do
		local a, b = PACE[i - 1], PACE[i]
		if t <= b[2] then return a[1] + (b[1] - a[1]) * math.max(t - a[2], 0) / (b[2] - a[2]) end
	end
	return Moves.RELEASE_AT + t - Moves.RELEASE
end
-- The hangar's two back doors: how far open (0 shut, 1 open, a small overshoot on the way).
function Moves.doors(t)
	local u = between(t, 0.06, 0.34)
	return u <= 0 and 0 or 1 + 2.5 * (u - 1) ^ 3 + 1.5 * (u - 1) ^ 2
end
-- How strong the speed streaks at the picture's edges are (0 to 1): as the lens gives chase after the throw.
function Moves.streaks(t)
	local u = t - Moves.RELEASE - Moves.HOLD
	return between(u, 0, 0.06) * (1 - between(u, 0.4, 0.65))
end
-- The moments that get a sound, in real seconds after LAUNCH (set below from the pace).
Moves.EVENTS = {}
-- The thrown plane, `u` seconds after it left the hand (world frames): it leaves `released` fast and closes on the
-- real plane (`real`, rolling out under the game's own takeoff, which ends `total` seconds after the release), then
-- flies with it. Along the runway it catches up within half a second; its height and sideways gap melt away over the
-- whole flight, so it glides down onto the real plane's path and never drops onto the runway. `roofTop` (world Y):
-- it stays above this while it is still over the hangar. `hurry` (0 to 1) closes what is left of the gap early, for a
-- real plane that is flying free before the copy has reached it. Returns its CFrame and how far it still is from
-- the real one.
function Moves.thrown(u, total, released, real, forward, roofTop, hurry)
	local gap = released.Position - real.Position
	local along = forward * gap:Dot(forward)
	local burst = 1 - (1 - between(u, 0, 0.5)) ^ 2 -- fast off the hand, easing onto the real plane's speed
	local settle = eased(u / math.max(total - 0.15, 0.3))
	settle += (1 - settle) * (hurry or 0)
	local off = along * (1 - burst) + (gap - along) * (1 - settle)
	local p = real.Position + off
	if roofTop then
		local lift = UP * math.max(0, roofTop - p.Y) * eased(u / 0.1) * (1 - eased(between(u, 0.3, 0.7))) * (1 - (hurry or 0))
		p += lift
		off += lift
	end
	return CFrame.new(p) * released.Rotation:Lerp(real.Rotation, eased(u / 0.15)), off
end
-- The lens after the release: it stays where it was behind the kid (`start`, a world CFrame) for a beat, turning to
-- watch the plane shoot away over the follow-through, then gives chase and settles into the chase view (`chase`, the
-- game's own camera for the real plane, moved over to the thrown one by `off`). Returns the lens and how far the
-- settling has come (0 to 1).
function Moves.ride(u, start, thrown, chase, off)
	local settle = eased((u - Moves.HOLD) / 0.55)
	local watching = start.Rotation:Lerp(CFrame.lookAt(start.Position, thrown.Position).Rotation, eased(u / 0.2) * 0.6)
	return (CFrame.new(start.Position) * watching):Lerp(chase + off, settle), settle
end

-- rig: joints = { [part name] = { parent = name, c0 = CFrame, c1 = CFrame } } (an R15 body's joints), sizes =
--   { [part name] = Vector3 }, seated = { [part name] = CFrame } (each joint's turn in the chair).
-- stage, in the root frame: rest (CFrame, the plane on the hangar's floor), plane (Vector3, its size), hips (Vector3,
--   the seat point under the kid), backrest (Z of the chair back's front face), leftRest (Vector3, the left hand's
--   spot on the desk's back edge), opening (Z of the hangar's open back: the head stays this side of it), behind
--   (studs of free room behind the hips for the lens), headReach (studs from
--   the head's middle to the far end of its hats and hair), view = { back, up, ahead, fov } (the chase camera).
function Moves.new(rig, stage)
	local joints, sizes, seated = rig.joints, rig.sizes, {}
	local order = {} -- the parts, parents first
	do
		local seen, added = { HumanoidRootPart = true }, true
		while added do
			added = false
			for name, joint in joints do
				if not seen[name] and seen[joint.parent] then seen[name], added = true, true; table.insert(order, name) end
			end
		end
		for _, name in order do seated[name] = rig.seated[name] or CFrame.identity end
	end
	local function build(turn)
		local at = { HumanoidRootPart = CFrame.identity }
		for _, name in order do
			local joint = joints[name]
			at[name] = at[joint.parent] * joint.c0 * (turn[name] or CFrame.identity) * joint.c1:Inverse()
		end
		return at
	end
	local function apply(turn, name, cf) -- moves `name` (and all below it) by `cf`
		local at = build(turn)
		local j = joints[name]
		turn[name] = (at[j.parent] * j.c0):Inverse() * cf * at[name] * j.c1
	end
	local restAt = build(seated)
	local LENGTHS = {}
	for _, side in { "Left", "Right" } do
		local s = (restAt[side .. "UpperArm"] * joints[side .. "UpperArm"].c1).Position
		local e = (restAt[side .. "UpperArm"] * joints[side .. "LowerArm"].c0).Position
		local w = (restAt[side .. "LowerArm"] * joints[side .. "Hand"].c0).Position
		LENGTHS[side] = { (e - s).Magnitude, (w - e).Magnitude }
	end
	local ARM = LENGTHS.Right[1] + LENGTHS.Right[2] -- shoulder to wrist
	-- Bends one arm so its wrist joint is at `target`, the elbow towards `pole`; never quite straight (MOST of its
	-- length). Returns how far short of the target the wrist stays.
	local MOST = 0.985
	local function reach(turn, side, target, pole)
		local upper, lower, hand = side .. "UpperArm", side .. "LowerArm", side .. "Hand"
		local at = build(turn)
		local shoulder = at[joints[upper].parent] * joints[upper].c0
		local s = shoulder.Position
		local elbow0 = (at[upper] * joints[lower].c0).Position
		local l1, l2 = LENGTHS[side][1], LENGTHS[side][2]
		local want = (target - s).Magnitude
		local d = math.clamp(want, math.abs(l1 - l2) * 1.01, (l1 + l2) * MOST)
		local along = (target - s).Unit
		local a = (l1 * l1 - l2 * l2 + d * d) / (2 * d)
		local out = pole - s
		out -= along * out:Dot(along)
		local elbow = s + along * a + out.Unit * math.sqrt(math.max(l1 * l1 - a * a, 0))
		turn[upper] = shoulder.Rotation:Inverse() * (arc(elbow0 - s, elbow - s) * (shoulder * turn[upper]).Rotation)
		at = build(turn)
		local bend = at[upper] * joints[lower].c0
		local wrist = (at[lower] * joints[hand].c0).Position
		turn[lower] = bend.Rotation:Inverse() * (arc(wrist - bend.Position, s + along * d - bend.Position) * (bend * turn[lower]).Rotation)
		return want - d
	end
	-- The hand at `hand` (a CFrame): the arm reaches its wrist there, then the wrist turns the hand to it.
	local function hold(turn, side, hand, pole)
		local j = joints[side .. "Hand"]
		local short = reach(turn, side, hand * j.c1.Position, pole)
		local wrist = build(turn)[side .. "LowerArm"] * j.c0
		turn[side .. "Hand"] = wrist.Rotation:Inverse() * hand.Rotation * j.c1.Rotation
		return short
	end
	-- The head turned to look at `target`, at most `most` degrees away from where the chest points it.
	local function lookAt(turn, target, most)
		local at = build(turn)
		local neck = at.UpperTorso * joints.Head.c0
		local head = at.Head
		local want = CFrame.lookAt(head.Position, target, at.UpperTorso.UpVector).Rotation
		local axis, angle = (want * head.Rotation:Inverse()):ToAxisAngle()
		apply(turn, "Head", pivot(neck.Position, CFrame.fromAxisAngle(axis, math.clamp(angle, -rad(most), rad(most)))))
	end

	-- The body's keys: hips slid forward and lifted (studs) and tipped forward, the chest leaning forward, twisted
	-- (right shoulder back) and tipped to the right (degrees). `reach` marks the keys the reach scale stretches: found
	-- per body so the hand gets to the plane (below).
	-- The reach in (to 0.8): only the arm goes into the hangar (Alan 2026-12-02: "you only see the arm reach in ...
	-- slightly peeking inside"). The kid slides forward a little and turns the right shoulder in and down, the chest
	-- hardly leaning, so the head stays outside the opening.
	local KEYS = {
		{ t = 0, fwd = 0, up = 0, tip = 0, lean = 0, twist = 0, side = 0 },
		{ t = 0.38, fwd = 6, up = 1, tip = 5, lean = 12, twist = -22, side = 6, reach = 0.6 },
		{ t = 0.6, fwd = 12, up = 2, tip = 8, lean = 20, twist = -50, side = 16, reach = 1 },
		{ t = 0.8, fwd = 12, up = 2, tip = 8, lean = 20, twist = -50, side = 16, reach = 1 },
		{ t = 1.3, fwd = 0, up = 0, tip = -4, lean = -6, twist = 26, side = -6 }, -- the chair's back stops a bigger twist
		{ t = 1.6, fwd = -1, up = 0, tip = -4, lean = -6, twist = 27, side = -7 },
		{ t = 1.75, fwd = 20, up = 14, tip = 22, lean = 30, twist = -26, side = 4 },
		{ t = 1.88, fwd = 24, up = 17, tip = 28, lean = 40, twist = -36, side = 6 },
		{ t = 2.3, fwd = 21, up = 12, tip = 24, lean = 35, twist = -32, side = 4 },
		{ t = 9, fwd = 21, up = 12, tip = 24, lean = 35, twist = -32, side = 4 },
	}
	local reachScale = 1
	local function keyAt(t)
		local i = 1
		while KEYS[i + 1] and KEYS[i + 1].t <= t do i += 1 end
		local a, b = KEYS[i], KEYS[math.min(i + 1, #KEYS)]
		local s = eased(between(t, a.t, b.t))
		local out = {}
		for k, v in a do
			if k ~= "t" and k ~= "reach" then
				local ka = v * (1 + (reachScale - 1) * (a.reach or 0))
				local kb = b[k] * (1 + (reachScale - 1) * (b.reach or 0))
				out[k] = ka + (kb - ka) * s
			end
		end
		out.lean, out.tip, out.twist, out.side = math.min(out.lean, 40), math.min(out.tip, 30), math.max(out.twist, -65), math.min(out.side, 24) -- a short arm slides the hips further instead
		return out
	end
	local THIGH = (restAt.RightLowerLeg.Position - restAt.RightUpperLeg.Position).Magnitude * 2
	local function bodyPose(k)
		local turn = table.clone(seated)
		local at = build(turn)
		apply(turn, "LowerTorso", CFrame.new(0, k.up, -k.fwd) * pivot(at.LowerTorso.Position, CFrame.Angles(-rad(k.tip), 0, 0)))
		at = build(turn)
		local waist = (at.LowerTorso * joints.UpperTorso.c0).Position
		apply(turn, "UpperTorso", pivot(waist, CFrame.Angles(-rad(k.lean - k.tip), 0, 0) * CFrame.Angles(0, -rad(k.twist), 0) * CFrame.Angles(0, 0, -rad(k.side))))
		-- lifted off the seat: the thighs tip down so the knees stay under the desk's top
		local down = math.asin(math.clamp(k.up / THIGH, 0, 0.8)) - rad(k.tip) * 0.5
		for _, side in { "Left", "Right" } do
			at = build(turn)
			local hip = (at.LowerTorso * joints[side .. "UpperLeg"].c0).Position
			apply(turn, side .. "UpperLeg", pivot(hip, CFrame.Angles(-down, 0, 0)))
		end
		return turn
	end
	local function shoulderOf(turn, side) return (build(turn).UpperTorso * joints[side .. "UpperArm"].c0).Position end

	-- The grip, one for every body: the hand holds the plane's right side by the tail, fingers pointing in at it, the
	-- hand's bottom level with the plane's; the plane stays fixed to the hand from the grab to the release. A blocky
	-- hand is a plate bigger than the plane, so from behind it is seen edge on and the plane shows beside it.
	local REST, planeSize = stage.rest, stage.plane
	local BACKREST = stage.backrest or math.huge
	local GRIP
	do
		local hand = sizes.RightHand
		local x, y = Vector3.yAxis, Vector3.xAxis -- the hand's +Y (to the wrist) out to the plane's right, its +X up
		local at = Vector3.new(planeSize.X / 2 - 3 + hand.Y * 0.5, hand.X / 2 - planeSize.Y / 2 - 1, planeSize.Z / 2 - 2) -- the fingers well over the wing's edge
		GRIP = CFrame.fromMatrix(at, x, y, x:Cross(y)):Inverse() -- plane = hand * GRIP
	end
	local GRIP_AT = GRIP:Inverse().Position -- the hand's middle from the plane's (out to its right, up)
	local HAND_AT_GRAB = REST * GRIP:Inverse()

	-- The reach in: lean the grab pose further until the wrist gets to the plane (MOST of the arm at most).
	do
		local wrist = (HAND_AT_GRAB * joints.RightHand.c1).Position
		local best, bestScale = math.huge, 1
		for s = 0.7, 3.2, 0.05 do
			reachScale = s
			local over = (wrist - shoulderOf(bodyPose(keyAt(0.6)), "Right")).Magnitude - ARM * 0.95
			if over < best then best, bestScale = over, s end
			if over <= 0 then break end
		end
		reachScale = bestScale
	end

	-- Where the hand goes, from the body's own key poses: by the ear at the wind-up, over the top, the release in
	-- front and high, the follow-through pointing after the plane.
	local POSES = {}
	for _, t in { 1.3, 1.68, 1.75, 1.88, 2.3 } do POSES[t] = bodyPose(keyAt(t)) end
	local headSize = sizes.Head
	local HAND_R = math.max(sizes.RightHand.X, sizes.RightHand.Y, sizes.RightHand.Z) * 0.55 -- the hand's reach round its middle
	local EAR = build(POSES[1.3]).Head.Position -- the plane level with the ear and clear of the head, the hand outside it
		+ Vector3.new(headSize.X * 0.5 + 4 + planeSize.X / 2 + GRIP_AT.X, headSize.Y * 0.1 + GRIP_AT.Y, 0)
	EAR = Vector3.new(EAR.X, EAR.Y, math.min(EAR.Z, BACKREST - HAND_R))
	do -- a short arm: the spot pulled in towards the shoulder until the hand gets there
		local s = shoulderOf(POSES[1.3], "Right")
		EAR = s + (EAR - s).Unit * math.min((EAR - s).Magnitude, ARM * 0.95)
	end
	local function fromShoulder(t, right, up, fwd) return shoulderOf(POSES[t], "Right") + Vector3.new(right, up, -fwd) * ARM end
	local HAND_KEYS = { -- time, the hand's middle; before the grab the hand goes to the plane
		{ 0.6, HAND_AT_GRAB.Position },
		{ 0.8, HAND_AT_GRAB.Position + Vector3.new(0, 1.2, 1) },
		{ 0.97, HAND_AT_GRAB.Position + Vector3.new(4, 14, 34) },
		{ 1.13, fromShoulder(1.3, 0.35, 0.55, -0.1) },
		{ 1.3, EAR },
		{ 1.58, EAR + Vector3.new(0.5, 0.5, 2.5) },
		{ 1.68, fromShoulder(1.68, 0.12, 0.8, 0.05) },
		{ 1.75, fromShoulder(1.75, 0.05, 0.45, 0.78) },
		{ 1.88, fromShoulder(1.88, 0.05, -0.05, 0.92) },
		{ 2.3, fromShoulder(2.3, 0.08, -0.12, 0.9) },
		{ 9, fromShoulder(2.3, 0.08, -0.12, 0.9) },
	}
	-- The plane's turn in the hand: level at the grab, nose up a little at the wind-up, at the release.
	local PLANE_TURNS = {
		{ 0.6, CFrame.identity }, { 0.8, CFrame.identity }, { 1.13, CFrame.Angles(rad(10), 0, rad(-6)) },
		{ 1.3, CFrame.Angles(rad(14), rad(4), rad(-10)) }, { 1.6, CFrame.Angles(rad(16), rad(4), rad(-12)) },
		{ 1.75, CFrame.Angles(rad(8), 0, 0) }, { 9, CFrame.Angles(rad(8), 0, 0) },
	}
	-- The elbow: out and down at rest, out and high reaching in, out at shoulder height and back in the wind-up (the
	-- forearm under the plane's line from behind), up and forward over the top, down after (arm lengths from the shoulder).
	local POLES = { { 0, Vector3.new(1, -0.6, 0.3) }, { 0.38, Vector3.new(1, 0.5, 0.1) }, { 0.8, Vector3.new(1, 0.6, 0.2) },
		{ 1.13, Vector3.new(1, -0.1, -0.2) }, { 1.6, Vector3.new(1, -0.15, -0.2) },
		{ 1.75, Vector3.new(0.7, 0.2, -0.4) }, { 1.88, Vector3.new(0.6, -0.5, -0.2) }, { 9, Vector3.new(0.6, -0.5, -0.2) } }
	-- The left hand: on the desk's back edge while leaning in, pointing down the runway in the wind-up, pulled in to
	-- the chest on the throw, by the hip after.
	local LEFT_DESK = stage.leftRest
	local function leftShoulder(t) return shoulderOf(POSES[t], "Left") end
	local byHip = (build(POSES[1.88]).LowerTorso * CFrame.new(-headSize.X * 0.65, headSize.Y * 0.2, -headSize.Z * 0.2)).Position
	local LEFT_KEYS = {
		{ 0.42, LEFT_DESK }, { 0.8, LEFT_DESK }, { 1.15, leftShoulder(1.3) + Vector3.new(-0.15, 0.1, -0.9) * ARM },
		{ 1.3, leftShoulder(1.3) + Vector3.new(-0.12, 0.14, -0.93) * ARM }, { 1.6, leftShoulder(1.3) + Vector3.new(-0.12, 0.16, -0.93) * ARM },
		{ 1.75, (build(POSES[1.75]).UpperTorso * CFrame.new(-headSize.X * 0.35, -headSize.Y * 0.25, -headSize.Z * 0.75)).Position },
		{ 1.88, byHip }, { 9, byHip },
	}
	local REST_HAND = restAt.RightHand
	local REST_LEFT = (restAt.LeftLowerArm * joints.LeftHand.c0).Position
	local GRAB, RELEASE = Moves.GRAB, Moves.RELEASE
	local DOWN_RUNWAY = Vector3.new(REST.Position.X, 60, -400)

	-- The kid at the throw's own second `t`: the turn of every joint, where the plane is (nil once thrown) and how
	-- far short of its target the right hand stays.
	local function pose(t)
		local turn = bodyPose(keyAt(t))
		local pole = shoulderOf(turn, "Right") + keyed(POLES, t) * ARM
		local hand, planeAt
		if t < GRAB then -- rising from the lap to the hangar's opening (by 0.38), then shooting in to the tail
			local opening = HAND_AT_GRAB.Position + Vector3.new(14, 10, 34) -- waiting at the opening's lower corner
			local p = t < 0.38 and REST_HAND.Position:Lerp(opening, eased(t / 0.38))
				or opening:Lerp(HAND_AT_GRAB.Position, 1 - (1 - between(t, 0.38, GRAB)) ^ 2.2)
			hand = CFrame.new(p) * REST_HAND.Rotation:Lerp(HAND_AT_GRAB.Rotation, eased(t / 0.5))
			planeAt = REST
		else
			local p = spline(HAND_KEYS, t)
			hand = CFrame.new(p.X, p.Y, math.min(p.Z, BACKREST - HAND_R)) * (keyed(PLANE_TURNS, t) * GRIP.Rotation:Inverse()) -- never into the chair's back
		end
		local short = hold(turn, "Right", hand, pole)
		if t >= GRAB and t < RELEASE then planeAt = build(turn).RightHand * GRIP end -- in the real hand, also where the arm falls short
		local leftTarget = t < 0.42 and REST_LEFT:Lerp(LEFT_DESK, eased(between(t, 0.12, 0.42))) or spline(LEFT_KEYS, t)
		reach(turn, "Left", leftTarget, shoulderOf(turn, "Left") + Vector3.new(-1, -0.5, 0.2) * ARM)
		-- eyes on the plane until the wind-up, then down the runway
		lookAt(turn, t < 1.0 and (planeAt or REST).Position or DOWN_RUNWAY, 55)
		return turn, planeAt, short
	end
	local function planeAt(t) return select(2, pose(math.min(t, RELEASE - 1e-3))) end

	-- The camera: the desk's chase view; swung round inside the hangar to face its back; the face in the opening and
	-- the hand coming at the lens; yanked out with the plane, up through the hangar's roof and over the kid's right
	-- shoulder to just behind it; a held beat pushing in; rushing forward over the head with the throw.
	local VIEW = stage.view
	local P0 = REST.Position
	local FACE = P0 + Vector3.new(0, 24, 40) -- the middle of the opening, a little up
	local function orbit(center, psi, elev, r) -- psi: 0 behind the plane (towards the kid), 90 its left, 180 in front
		local flat = BACK * math.cos(rad(psi)) - RIGHT * math.sin(rad(psi))
		return center + (flat * math.cos(rad(elev)) + UP * math.sin(rad(elev))) * r
	end
	-- The lens keeps clear of the head (Alan 2026-12-02: a big head filled the picture): at least CLEAR studs from
	-- its middle, more for a bigger head and its hats; inside twice that it is eased out, so the move stays smooth.
	local HEAD_REACH = stage.headReach or math.max(headSize.X, headSize.Y, headSize.Z) * 0.6
	local CLEAR = HEAD_REACH * 2.4 + 8
	local FLOOR = P0.Y - planeSize.Y / 2 + 3 -- the lens stays above the hangar's floor
	local BEHIND = stage.hips.Z + (stage.behind or 55) -- and in front of the wall behind the chair
	local function clear(lens, head, share)
		local room = CLEAR * (share or 1)
		for _ = 1, 2 do
			local away = lens - head
			local d = away.Magnitude
			if d >= 2 * room then break end
			lens = head + (d > 1e-3 and away.Unit or UP) * (room + d * d / (4 * room))
			lens = Vector3.new(lens.X, math.max(lens.Y, FLOOR), math.min(lens.Z, BEHIND))
		end
		return lens
	end
	local FRONT = orbit(P0, 160, 6, 22) -- in front of the plane, a little to the kid's left (the reaching arm comes in on the far side), low
	local EAR_PLANE, RELEASED = planeAt(1.3).Position, planeAt(RELEASE).Position
	-- above and behind the plane by the ear, looking down past the head; further up and back for a bigger head
	local OVER = EAR_PLANE + RIGHT * 0.1 * ARM + UP * (0.8 * ARM + 0.6 * HEAD_REACH) + BACK * (0.6 * ARM + 0.9 * HEAD_REACH)
	OVER = Vector3.new(OVER.X, OVER.Y, math.min(OVER.Z, BEHIND))
	local OVER_LOOK = EAR_PLANE + FWD * 80 - UP * 40
	-- (the lens stays behind the kid through the throw, so the arm coming over and the follow-through are in the
	-- picture: Alan 2026-12-02; it gives chase after, Moves.ride)
	local LENS = { -- time, lens; before 1.3 the yank, carried round the plane
		{ 1.3, OVER },
		{ 1.6, OVER + (OVER_LOOK - OVER).Unit * 8 },
		{ RELEASE, OVER + (OVER_LOOK - OVER).Unit * 4 + UP * 0.1 * ARM },
	}
	local AIMS = { { 1.3, OVER_LOOK }, { 1.6, OVER_LOOK }, { RELEASE, RELEASED + FWD * 70 - UP * 10 } }
	local FOVS = { { 0.8, 80 }, { 0.97, 88 }, { 1.3, 72 }, { 1.6, 66 }, { RELEASE, 80 } }
	-- A knock on the lens, `since` real seconds ago: at the grab, and harder as the pull-back slams to its stop.
	local SHAKE = stage.shake ~= false
	local function knock(since, size)
		if not SHAKE or since < 0 or since > 0.6 then return CFrame.identity end
		return CFrame.new(Vector3.new(math.sin(since * 190), math.cos(since * 150), 0) * size * math.exp(-since * 14))
	end
	local GRAB_AT, SLAM_AT = Moves.seconds(Moves.GRAB), Moves.seconds(1.3)
	-- The yank (0.8 to 1.3): carried with the plane, the lens swings round its left side and up over it, from facing
	-- the kid in the opening to behind the shoulder; one smooth move at about the same distance from the plane.
	local function aroundPlane(d) -- turn round the plane (orbit's psi), height angle, distance
		return math.atan2(-d:Dot(RIGHT), d:Dot(BACK)), math.asin(math.clamp(d.Unit:Dot(UP), -1, 1)), d.Magnitude
	end
	local YANK_A = { aroundPlane(FRONT:Lerp(FACE, 0.08) - planeAt(0.8).Position) }
	local YANK_B = { aroundPlane(OVER - EAR_PLANE) }
	local function cameraAt(t, at, plane, now)
		if t <= 0 then return CFrame.lookAt(P0 + BACK * VIEW.back + UP * VIEW.up, P0 + FWD * VIEW.ahead), VIEW.fov end
		local head = at.Head.Position
		if t < 0.4 then -- swing round inside the hangar, round the plane's left side
			local s = eased(t / 0.4)
			local p = orbit(P0, 160 * s, 14 - 8 * s, 24 - 2 * s)
			local aim = (P0 + FWD * VIEW.ahead):Lerp(FACE, eased((t - 0.05) / 0.3))
			return CFrame.lookAt(clear(p, head), aim), VIEW.fov + (80 - VIEW.fov) * s
		end
		if t < 0.8 then -- the face in the opening, the hand shooting in; a knock on the lens at the grab
			local p = FRONT:Lerp(FACE, 0.08 * eased(between(t, 0.4, 0.8)))
			return CFrame.lookAt(clear(p, head), FACE) * knock(now - GRAB_AT, 1.2), 80
		end
		if t < 1.3 then
			local s = eased(between(t, 0.8, 1.3))
			local centre = plane.Position
			local psi = YANK_A[1] + (YANK_B[1] - YANK_A[1]) * s
			local el = YANK_A[2] + (YANK_B[2] - YANK_A[2]) * s + rad(45) * math.sin(math.pi * s)
			local r = YANK_A[3] + (YANK_B[3] - YANK_A[3]) * s + 8 * math.sin(math.pi * s)
			local lens = centre + ((BACK * math.cos(psi) - RIGHT * math.sin(psi)) * math.cos(el) + UP * math.sin(el)) * r
			local aim = s < 0.5 and FACE:Lerp(centre, eased(s / 0.5)) or centre:Lerp(OVER_LOOK, eased((s - 0.5) / 0.5))
			return CFrame.lookAt(clear(lens, head), aim), keyed(FOVS, t)
		end
		-- the pull-back slams to its stop: a hard knock and the picture punches in for a moment
		local tt = math.min(t, RELEASE)
		local since = now - SLAM_AT
		local punch = (SHAKE and since >= 0) and 7 * math.exp(-since * 9) or 0
		return CFrame.lookAt(clear(keyed(LENS, tt), head), keyed(AIMS, tt)) * knock(since, 2.2), keyed(FOVS, tt) - punch
	end

	local OPENING = stage.opening or P0.Z + 35
	local self = { reach = reachScale, arm = ARM, grip = GRIP, clear = CLEAR, build = build, pose = pose }
	-- One picture of the throw at its second `t` (up to the release; after it the kid's follow-through): where every
	-- part is, where the plane is (nil once thrown), the lens and its field of view.
	-- `now`: the real seconds since LAUNCH, for the knocks on the lens (worked out from `t` when not given).
	function self.frame(t, now)
		local turn, plane, short = pose(t)
		local at = build(turn)
		local lens, fov = cameraAt(t, at, plane or REST, now or Moves.seconds(t))
		return at, plane, lens, fov, short
	end
	-- Is the lens inside or behind the chair's back (it is hidden then)?
	function self.inChairBack(lens) return lens.Position.Z > BACKREST - 4 end
	-- Numbers for checking a body: how far the right hand stays from its targets, how near the lens comes to the head
	-- (in CLEARs: 1 or more is clear) and how deep the kid goes into the chair's back.
	function self.check()
		local out = { reach = reachScale, arm = ARM, short = 0, shortAt = 0, nearest = math.huge, nearestAt = 0, deepest = -math.huge, deepestAt = 0, deepestPart = "",
			headIn = -math.huge } -- how far the head's front goes into the hangar past its opening (under 0: it stays outside)
		for n = 0, 92 do
			local t = n / 40
			local at, _, lens, _, short = self.frame(t)
			if short > out.short then out.short, out.shortAt = short, t end
			if t <= 1 then out.headIn = math.max(out.headIn, OPENING - (at.Head.Position.Z - headSize.Z / 2)) end
			if t >= 0.2 and t <= RELEASE then
				local near = (lens.Position - at.Head.Position).Magnitude / CLEAR
				if near < out.nearest then out.nearest, out.nearestAt = near, t end
			end
			if t >= 0.9 and t <= RELEASE then
				local limb = sizes.RightUpperArm.X / 2
				for name, far in {
					shoulder = (at.UpperTorso * joints.RightUpperArm.c0).Position.Z + limb,
					elbow = (at.RightUpperArm * joints.RightLowerArm.c0).Position.Z + limb,
					wrist = (at.RightLowerArm * joints.RightHand.c0).Position.Z + limb,
					hand = at.RightHand.Position.Z + HAND_R,
					chest = at.UpperTorso.Position.Z + sizes.UpperTorso.Z / 2,
					head = at.Head.Position.Z + headSize.Z / 2,
				} do
					if far - BACKREST > out.deepest then out.deepest, out.deepestAt, out.deepestPart = far - BACKREST, t, name end
				end
			end
		end
		out.grabGap = (build((pose(GRAB))).RightHand.Position - HAND_AT_GRAB.Position).Magnitude
		out.earGap = (build((pose(1.3))).RightHand.Position - EAR).Magnitude
		return out
	end
	return self
end

-- Alan's own timing, read off his edit of the throw's clip (2026-12-03): the flap on the click, the grab as the arm
-- shoots in, a bass thump as the hand closes, silence through the pull-back, the slam, then the long throw.
Moves.EVENTS = { doors = 0.02, grab = 0.45, thump = 0.85, slam = 2.0, throw = 2.44 }
return Moves
