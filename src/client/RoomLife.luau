-- Room life (Alan 2026-12-08, docs/decisions/2026-12-08-room-liveliness.md): the kids at the desks are never still.
-- On this screen only, every frame, a few joints of each seated kid are turned a little on top of the sitting pose
-- AvatarService froze them in. Two layers: always-on life (breathing, the head drifting, a new posture every so
-- often) and moves on top that ease in and back out into it (watching their own plane, looking around, fidgets).
-- No clips: made in code, so it works on any R15 body and nothing is uploaded. Each kid has its own pace and timing
-- from its pilot id. Studio: Dev > Room > Room life turns it off and on (player attribute DevRoomLifeOff), and
-- Show a move makes every kid do one move now (DevRoomMove, DevRoomMoveAt).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Arm = require(script.Parent.ArmBend)

local Life = {}
local TAU, rad = math.pi * 2, math.rad
local USED = { "UpperTorso", "Head", "RightUpperArm", "LeftUpperArm", "RightLowerArm", "LeftLowerArm", "RightHand",
	"LeftHand", "RightLowerLeg", "LeftLowerLeg" }
-- How often each fidget is picked, and how long it lasts (seconds).
local FIDGETS = {
	{ kind = "tap", weight = 3, len = { 1.4, 2.6 } }, -- a hand drums on the leg
	{ kind = "foot", weight = 3, len = { 3, 6 } }, -- a foot swings under the chair
	{ kind = "shrug", weight = 2, len = { 1.8, 2.4 } }, -- both shoulders roll up and drop
	{ kind = "scratch", weight = 1.5, len = { 3, 3.6 } }, -- a hand goes up and scratches the head
	{ kind = "chin", weight = 1.5, len = { 7, 13 } }, -- leans in, chin on a hand
}
local kids = {} -- [seated model] = its state, or false for a body this can't pose
local restOf = setmetatable({}, { __mode = "k" }) -- [joint] = its turn in the plain sitting pose

-- A joint's turn in the plain sitting pose, whatever the kid is doing right now (LaunchThrow starts from it).
function Life.resting(joint) return restOf[joint] or joint.Transform end

local function smooth(x) x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end
local function envelope(t, len, edge) return smooth(math.min(t / edge, (len - t) / edge)) end
-- A critically damped spring: eases in and out, never overshoots much, takes about 4 / omega seconds.
local function spring(s, target, omega, dt)
	local f, hoo = 1 + 2 * dt * omega, dt * omega * omega
	local det = 1 / (f + dt * hoo)
	s.x, s.v = (f * s.x + dt * s.v + dt * hoo * target) * det, (s.v + hoo * (target - s.x)) * det
	return s.x
end

local function setup(model)
	local joints, at = Arm.rig(model)
	local parts = {}
	for part in joints do parts[part.Name] = part end
	for _, name in USED do if not parts[name] then return false end end
	local id, seed = tostring(model:GetAttribute("PilotId") or model.Name), 7
	for i = 1, #id do seed = (seed * 31 + string.byte(id, i)) % 2147483647 end
	local r, now = Random.new(seed), os.clock()
	return { model = model, id = id, joints = joints, at = at, parts = parts, r = r, wrote = {}, weight = 0,
		pace = r:NextNumber(0.8, 1.25), restless = r:NextNumber(0, 1), seed = r:NextNumber(0, 1000),
		posture = { pitch = 0, roll = 0, yaw = 0 }, from = { pitch = 0, roll = 0, yaw = 0 }, to = { pitch = 0, roll = 0, yaw = 0 },
		shiftT0 = now - 10, shiftAt = now + r:NextNumber(0.5, 5),
		yaw = { x = 0, v = 0 }, pitch = { x = 0, v = 0 }, mode = "idle", modeUntil = now + r:NextNumber(0.5, 3),
		fidgetAt = now + r:NextNumber(1, 6) }
end

local function step(k, planes, now, dt, on, show, showAt)
	local P, r = k.parts, k.r
	if P.Head.LocalTransparencyModifier >= 1 or not k.model:GetAttribute("SeatedPoseLoaded") then return end -- hidden for a throw or an emote
	-- The sitting pose under our own turns: whatever the animation wrote since our last write.
	for _, name in USED do
		local j = k.joints[P[name]].joint
		local t = j.Transform
		if not (k.wrote[j] and t:FuzzyEq(k.wrote[j], 1e-5)) then restOf[j] = t end
	end
	k.weight = math.clamp(k.weight + (on and dt or -dt) * 1.5, 0, 1)
	local w = k.weight
	local size = P.UpperTorso.Size.Y
	if showAt and showAt ~= k.shown then -- the Dev menu's "Show a move"
		k.shown, k.fidget = showAt, nil
		if show == "look" then k.modeUntil, k.force = now, "look" else k.fidgetAt, k.force = now, show end
	end

	-- Layer 1. A new posture every 6-12 s, eased over 1.5 s and held; breathing; the head never locked.
	if now >= k.shiftAt then
		k.from = table.clone(k.posture)
		k.to = { pitch = rad(r:NextNumber(-8, 3)), roll = rad(r:NextNumber(-4, 4)), yaw = rad(r:NextNumber(-6, 6)) }
		k.shiftT0, k.shiftAt = now, now + r:NextNumber(6, 12) / k.pace
	end
	local a = smooth((now - k.shiftT0) / 1.5)
	for axis, from in k.from do k.posture[axis] = from + (k.to[axis] - from) * a end
	local breath = math.sin((now * k.pace / 4.2 + k.seed) * TAU)
	local driftYaw = rad(14) * math.noise(now * 0.11 * k.pace, k.seed)
	local driftPitch = rad(8) * math.noise(now * 0.13 * k.pace, k.seed + 31)
	local driftRoll = rad(6) * math.noise(now * 0.09 * k.pace, k.seed + 67)

	-- Where the head wants to be: on their own plane while it flies, a look around, or nowhere much.
	local plane = planes:FindFirstChild(k.id)
	local body = plane and plane:GetAttribute("State") == "FLYING" and plane:FindFirstChild("Root")
	if now >= k.modeUntil or (k.mode == "watch" and not body) then
		local pick, look = r:NextNumber(), k.force == "look"
		if look then k.force = nil end
		if body and pick < 0.65 and not look then
			k.mode, k.modeUntil = "watch", now + r:NextNumber(5, 10)
		elseif look or pick < (body and 0.85 or 0.45) then
			-- To one side, a hold, sometimes a glance the other way (the neighbour), then back.
			local side = r:NextNumber() < 0.5 and -1 or 1
			local first = now + r:NextNumber(1.8, 2.6) / k.pace
			k.segs = { { yaw = side * rad(r:NextNumber(35, 55)), pitch = rad(r:NextNumber(-6, 4)), t = first } }
			if r:NextNumber() < 0.5 then
				first += r:NextNumber(1.3, 1.9) / k.pace
				table.insert(k.segs, { yaw = -side * rad(r:NextNumber(20, 40)), pitch = rad(r:NextNumber(-4, 4)), t = first })
			end
			k.mode, k.modeUntil = "look", first
		else
			k.mode, k.modeUntil = "idle", now + r:NextNumber(2, 5)
		end
	end
	local yawTo, pitchTo, omega = 0, 0, 3
	if k.mode == "watch" and body then
		local neck = k.at(P.UpperTorso) * k.joints[P.Head].c0
		local dir = neck:VectorToObjectSpace(body.Position - neck.Position)
		yawTo = math.clamp(math.atan2(-dir.X, -dir.Z), rad(-75), rad(75))
		pitchTo = math.clamp(math.atan2(dir.Y, math.sqrt(dir.X * dir.X + dir.Z * dir.Z)), rad(-30), rad(50))
		omega = 5
	elseif k.mode == "look" then
		local seg = k.segs[1]
		while k.segs[2] and now >= seg.t do table.remove(k.segs, 1); seg = k.segs[1] end
		yawTo, pitchTo, omega = seg.yaw, seg.pitch, 5.5
	end
	local yaw, pitch = spring(k.yaw, yawTo, omega * k.pace, dt), spring(k.pitch, pitchTo, omega * k.pace, dt)

	-- One fidget at a time; restless kids fidget more often.
	local f = k.fidget
	if f and now >= f.t0 + f.len then k.fidget, f = nil, nil; k.fidgetAt = now + r:NextNumber(2, 7) / (0.6 + k.restless) end
	if not f and now >= k.fidgetAt then
		local total = 0
		for _, each in FIDGETS do total += each.weight end
		local pick = r:NextNumber() * total
		for _, each in FIDGETS do
			pick -= each.weight
			if k.force == each.kind or not k.force and pick <= 0 then
				f = { kind = each.kind, t0 = now, len = r:NextNumber(each.len[1], each.len[2]), side = r:NextNumber() < 0.5 and "Left" or "Right" }
				break
			end
		end
		k.fidget, k.force = f, nil
	end
	local t = f and now - f.t0 or 0
	local tap = f and f.kind == "tap" and envelope(t, f.len, 0.25) * math.max(0, math.sin(t * TAU * 4)) or 0
	local foot = f and f.kind == "foot" and envelope(t, f.len, 0.6) * math.sin(t * TAU * 1.15) or 0
	local shrug = f and f.kind == "shrug" and envelope(t, f.len, 0.7) or 0
	local scratch = f and f.kind == "scratch" and envelope(t, f.len, 0.7) or 0
	local chin = f and f.kind == "chin" and envelope(t, f.len, 1.1) or 0
	local sign = f and f.side == "Left" and -1 or 1

	-- The turns, each on top of the sitting pose; `up` lifts a part along its parent.
	local function turn(name, up, rx, ry, rz)
		local j = k.joints[P[name]].joint
		local made = CFrame.new(0, up * w, 0) * restOf[j] * CFrame.fromOrientation(rx * w, ry * w, rz * w)
		j.Transform, k.wrote[j] = made, made
	end
	turn("UpperTorso", size * 0.03 * breath, k.posture.pitch + rad(2) * breath + rad(3) * shrug - rad(13) * chin,
		k.posture.yaw + yaw * 0.25, k.posture.roll)
	turn("Head", 0, pitch + driftPitch - rad(1.5) * breath + rad(7) * chin, yaw * 0.75 + driftYaw,
		driftRoll - sign * rad(7) * scratch)
	for _, side in { "Left", "Right" } do
		local mine = f and f.side == side
		turn(side .. "UpperArm", size * (0.025 * breath + 0.09 * shrug), 0, 0, 0)
		turn(side .. "LowerArm", 0, 0, 0, 0)
		turn(side .. "Hand", 0, mine and rad(-16) * tap or 0, 0, 0)
		turn(side .. "LowerLeg", 0, mine and rad(15) * foot or 0, 0, 0)
	end
	-- A hand to the head (scratching, its tip working up and down) or under the chin, on any body (ArmBend).
	local reach = math.max(scratch, chin) * w
	if reach > 0 then
		local upper, lower, hand = P[f.side .. "UpperArm"], P[f.side .. "LowerArm"], P[f.side .. "Hand"]
		local head, torso, hs = k.at(P.Head), k.at(P.UpperTorso), P.Head.Size
		local shoulder = k.at(upper).Position
		local target, pole
		if scratch > 0 then
			target = head * Vector3.new(sign * (hs.X * 0.5 + hand.Size.X * 0.4), hs.Y * (0.3 + 0.07 * math.sin(t * TAU * 3.5)), hs.Z * 0.05)
			pole = shoulder + torso.RightVector * sign * size + torso.LookVector * size * 0.8
		else
			target = head * Vector3.new(sign * hs.X * 0.1, -(hs.Y * 0.5 + hand.Size.Y * 0.45), -hs.Z * 0.25)
			pole = shoulder - torso.UpVector * size * 2 + torso.LookVector * size
		end
		Arm.bendArm(k.joints, k.at, upper, lower, hand, target, pole, reach)
		for _, part in { upper, lower } do local j = k.joints[part].joint; k.wrote[j] = j.Transform end
	end
end

function Life.start()
	local planes = workspace:WaitForChild("Planes")
	local player = Players.LocalPlayer
	task.spawn(function() -- kids come and go with their pilots
		while true do
			local arena = workspace:FindFirstChild("Arena")
			for _, model in arena and arena:GetChildren() or {} do
				if kids[model] == nil and model:GetAttribute("SeatedAvatar") and model:GetAttribute("SeatedPoseLoaded") then kids[model] = setup(model) end
			end
			for model in kids do if not model.Parent then kids[model] = nil end end
			task.wait(1)
		end
	end)
	RunService.PreSimulation:Connect(function(dt)
		local now, on = os.clock(), not player:GetAttribute("DevRoomLifeOff")
		local show, showAt = player:GetAttribute("DevRoomMove"), player:GetAttribute("DevRoomMoveAt")
		for model, k in kids do
			if k and model.Parent then
				local ok, problem = pcall(step, k, planes, now, dt, on, show, showAt)
				if not ok then warn("RoomLife: " .. tostring(problem)); kids[model] = false end
			end
		end
	end)
end

return Life
