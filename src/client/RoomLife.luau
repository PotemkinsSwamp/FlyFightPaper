-- Room life (Alan 2026-12-08, docs/decisions/2026-12-08-room-liveliness.md): the kids at the desks are never still.
-- On this screen only, every frame, a few joints of each seated kid are turned a little on top of the sitting pose
-- AvatarService froze them in. Two layers: always-on life (breathing, the head drifting, a new posture every so
-- often) and moves on top that ease in and back out into it (watching their own plane, looking around, fidgets,
-- doodling on the desk, drawing on a sheet with a pencil, a fist pump or a slump when their plane folds or is folded).
-- No clips: made in code, so it works on any R15 body and nothing is uploaded. Each kid has its own pace and timing
-- from its pilot id. Studio: Dev > Room > Room life turns it off and on (player attribute DevRoomLifeOff), and
-- Show a move makes every kid do one move now (DevRoomMove, DevRoomMoveAt).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local AssetService = game:GetService("AssetService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Trails = require(Root:WaitForChild("Generated"):WaitForChild("Trails")) -- the pencil is the drawing trail's
local Arm = require(script.Parent.ArmBend)

local Life = {}
local TAU, rad = math.pi * 2, math.rad
local USED = { "LowerTorso", "UpperTorso", "Head", "RightUpperArm", "LeftUpperArm", "RightLowerArm", "LeftLowerArm",
	"RightHand", "LeftHand", "RightUpperLeg", "LeftUpperLeg", "RightLowerLeg", "LeftLowerLeg" }
-- How often each fidget is picked, and how long it lasts (seconds). `desk` ones need a hand to reach the desk.
local FIDGETS = {
	{ kind = "tap", weight = 3, len = { 1.4, 2.6 } }, -- a hand drums on the leg
	{ kind = "foot", weight = 3, len = { 3, 6 } }, -- a foot swings under the chair
	{ kind = "shrug", weight = 2, len = { 1.8, 2.4 } }, -- both shoulders roll up and drop
	{ kind = "scratch", weight = 1.5, len = { 3, 3.6 } }, -- a hand goes up and scratches the head
	{ kind = "chin", weight = 1.5, len = { 7, 13 } }, -- leans in, chin on a hand
}
local REACTIONS = { pump = 1.5, slump = 4.1 } -- their plane folded someone / was folded: how long each lasts
local REACT_AFTER = 0.3 -- what they were doing lets go over this long, then the reaction starts
local HIPS = 0.45 -- how much of a lean over the desk is at the hips; the rest is at the waist
-- Studs; every kid is scaled to the same height (avatars.standing_height_studs, 140).
local EDGE, GRIP, PENCIL, SHEET = 10, 8, 26, Vector3.new(28, 0.4, 38)
local PAPER = Color3.fromRGB(246, 243, 232)
local kids = {} -- [seated model] = its state, or false for a body this can't pose
local restOf = setmetatable({}, { __mode = "k" }) -- [joint] = its turn in the plain sitting pose
local pencil, folder -- the pencil every drawing kid gets a copy of; where the copies and the sheets live

-- A joint's turn in the plain sitting pose, whatever the kid is doing right now (LaunchThrow starts from it).
function Life.resting(joint) return restOf[joint] or joint.Transform end

local function smooth(x) x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end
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
	local r, now, desk = Random.new(seed), os.clock(), nil
	for _, part in model.Parent:GetChildren() do -- their own desk top: the nearest one
		if part:IsA("BasePart") and part.Name:match("^Desk%a+%d+$")
			and (not desk or (part.Position - model:GetPivot().Position).Magnitude < (desk.Position - model:GetPivot().Position).Magnitude) then desk = part end
	end
	return { model = model, id = id, joints = joints, at = at, parts = parts, r = r, wrote = {}, weight = 0, desk = desk,
		pace = r:NextNumber(0.8, 1.25), restless = r:NextNumber(0, 1), seed = r:NextNumber(0, 1000),
		posture = { pitch = 0, roll = 0, yaw = 0 }, from = { pitch = 0, roll = 0, yaw = 0 }, to = { pitch = 0, roll = 0, yaw = 0 },
		shiftT0 = now - 10, shiftAt = now + r:NextNumber(0.5, 5),
		yaw = { x = 0, v = 0 }, pitch = { x = 0, v = 0 }, mode = "idle", modeUntil = now + r:NextNumber(0.5, 3),
		fidgetAt = now + r:NextNumber(1, 6) }
end

-- Where a hand reaching from `from` rests on the kid's desk top: the nearest point, a little in from the edge.
local function deskSpot(k, from)
	local cf, half = k.desk.CFrame, k.desk.Size / 2
	local p = cf:PointToObjectSpace(from)
	return cf * Vector3.new(math.clamp(p.X, EDGE - half.X, half.X - EDGE), half.Y, math.clamp(p.Z, EDGE - half.Z, half.Z - EDGE))
end

-- How far this body must lean for a hand to rest on its desk; false when its arms can't get there (long body,
-- short arms: that kid never doodles). Read once, from the plain sitting pose.
local function leanFor(k)
	if not k.desk then return false end
	local P, J = k.parts, k.joints
	local upper, lower = P.RightUpperArm, P.RightLowerArm
	local across = k.at(P.UpperTorso).RightVector
	local shoulder = (k.at(J[upper].parent) * J[upper].c0).Position
	local elbow = (k.at(upper) * J[lower].c0).Position
	local arm = ((elbow - shoulder).Magnitude + (k.at(P.RightHand).Position - elbow).Magnitude) * 0.96
	local hip = (k.at(J[P.LowerTorso].parent) * J[P.LowerTorso].c0).Position
	local waist = (k.at(J[P.UpperTorso].parent) * J[P.UpperTorso].c0).Position
	for degrees = 12, 45, 3 do
		local a = rad(degrees)
		local bent = hip + CFrame.fromAxisAngle(across, -a * HIPS) * (waist + CFrame.fromAxisAngle(across, -a * (1 - HIPS)) * (shoulder - waist) - hip)
		if (deskSpot(k, bent) + Vector3.yAxis * GRIP - bent).Magnitude + 6 <= arm then return a end
	end
	return false
end

local function drop(k) -- the sheet and the pencil go away
	if k.props then k.props.sheet:Destroy(); k.props.pen:Destroy(); k.props = nil end
end

local function step(k, planes, now, dt, on, show, showAt)
	local P, r = k.parts, k.r
	if P.Head.LocalTransparencyModifier >= 1 or not k.model:GetAttribute("SeatedPoseLoaded") then drop(k); return end -- hidden for a throw or an emote
	-- The sitting pose under our own turns: whatever the animation wrote since our last write.
	for _, name in USED do
		local j = k.joints[P[name]].joint
		local t = j.Transform
		if not (k.wrote[j] and t:FuzzyEq(k.wrote[j], 1e-5)) then restOf[j] = t end
	end
	if k.lean == nil then k.lean = leanFor(k) end
	k.weight = math.clamp(k.weight + (on and dt or -dt) * 1.5, 0, 1)
	local w = k.weight
	local size = P.UpperTorso.Size.Y
	if showAt and showAt ~= k.shown then -- the Dev menu's "Show a move"
		k.shown = showAt
		if show == "look" then k.modeUntil, k.force = now, "look"
		elseif REACTIONS[show] then k.react = { kind = show, at = now + REACT_AFTER }
		else k.fidget, k.fidgetAt, k.force = nil, now, show end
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

	-- One fidget at a time; restless kids fidget more often. A fold cuts in: the fidget lets go, then the reaction.
	local f = k.fidget
	if k.react then
		if f and not f.out then f.out = now end
		if now >= k.react.at then
			f = { kind = k.react.kind, t0 = now, len = REACTIONS[k.react.kind], side = r:NextNumber() < 0.5 and "Left" or "Right" }
			k.fidget, k.react = f, nil
		end
	end
	if f and now >= f.t0 + f.len then k.fidget, f = nil, nil; k.fidgetAt = now + r:NextNumber(2, 7) / (0.6 + k.restless) end
	if not f and now >= k.fidgetAt and not k.react then
		local function can(each) return not each.desk or k.lean and (not each.pencil or pencil) end
		local total = 0
		for _, each in FIDGETS do if can(each) then total += each.weight end end
		local pick = r:NextNumber() * total
		for _, each in FIDGETS do
			if can(each) then
				pick -= each.weight
				if k.force == each.kind or not k.force and pick <= 0 then
					f = { kind = each.kind, t0 = now, len = r:NextNumber(each.len[1], each.len[2]), side = r:NextNumber() < 0.5 and "Left" or "Right" }
					break
				end
			end
		end
		k.fidget, k.force = f, nil
	end
	local t = f and now - f.t0 or 0
	local fade = f and f.out and smooth(1 - (now - f.out) / REACT_AFTER) or 1
	-- How much of a move is on: eased in over `into` seconds and out over `out`.
	local function amount(kind, into, out) return f and f.kind == kind and smooth(t / into) * smooth((f.len - t) / (out or into)) * fade or 0 end
	local tap = amount("tap", 0.25) * math.max(0, math.sin(t * TAU * 4))
	local foot = amount("foot", 0.6) * math.sin(t * TAU * 1.15)
	local shrug, scratch, chin = amount("shrug", 0.7), amount("scratch", 0.7), amount("chin", 1.1)
	local doodle, draw = amount("doodle", 0.9), amount("draw", 1.2)
	local pump, slump = amount("pump", 0.3, 0.45), amount("slump", 0.6, 1.5)
	local sign = f and f.side == "Left" and -1 or 1
	-- At the desk: `write` is the hand working. Drawing comes in bursts with a still moment between, and in every
	-- other still moment the head comes up for a look at their plane (`glance`).
	local desk, write, glance = math.max(doodle, draw), doodle * doodle, 0
	if draw > 0 then
		local beat = (t * k.pace) % 3.2
		write = draw * smooth(beat / 0.25) * smooth((2.3 - beat) / 0.25)
		glance = math.floor(t * k.pace / 3.2) % 2 == 1 and smooth((beat - 2.3) / 0.3) * smooth((3.2 - beat) / 0.3) or 0
	end
	local lean = ((k.lean or 0) + rad(4) * draw) * desk
	local down = desk * (1 - glance) -- the head on the hand
	local away = math.max(desk * (1 - 0.85 * glance), slump) -- the head not on the plane or the room

	-- The turns, each on top of the sitting pose; `up` lifts a part along its parent.
	local function turn(name, up, rx, ry, rz)
		local j = k.joints[P[name]].joint
		local made = CFrame.new(0, up * w, 0) * restOf[j] * CFrame.fromOrientation(rx * w, ry * w, rz * w)
		j.Transform, k.wrote[j] = made, made
	end
	turn("LowerTorso", 0, -lean * HIPS, 0, 0)
	turn("UpperTorso", size * (0.03 * breath + 0.03 * pump - 0.03 * slump),
		k.posture.pitch + rad(2) * breath + rad(3) * shrug - rad(13) * chin - lean * (1 - HIPS) + rad(5) * pump - rad(15) * slump,
		k.posture.yaw + yaw * 0.25 * (1 - away), k.posture.roll)
	turn("Head", 0, pitch * (1 - away) + driftPitch - rad(1.5) * breath + rad(7) * chin - rad(10) * down + lean * glance + rad(8) * pump - rad(24) * slump,
		yaw * 0.75 * (1 - away) + driftYaw - sign * rad(8) * down, driftRoll - sign * rad(7) * scratch)
	for _, side in { "Left", "Right" } do
		local mine = f and f.side == side
		turn(side .. "UpperArm", size * (0.025 * breath + 0.09 * shrug - 0.04 * slump), 0, 0, 0)
		turn(side .. "LowerArm", 0, 0, 0, 0)
		turn(side .. "Hand", 0, mine and rad(-16) * tap or 0, 0, 0)
		turn(side .. "UpperLeg", 0, lean * HIPS, 0, 0) -- the legs stay on the chair while the hips lean
		turn(side .. "LowerLeg", 0, mine and rad(15) * foot or 0, 0, 0)
	end

	-- A hand put on a point, on any body (ArmBend): on the head, under the chin, up for a pump, or on the desk.
	local reach = math.max(scratch, chin, pump, desk) * w
	if reach <= 0 then drop(k); return end
	local head, torso, hs = k.at(P.Head), k.at(P.UpperTorso), P.Head.Size
	local function place(side, target, pole)
		local upper, lower = P[side .. "UpperArm"], P[side .. "LowerArm"]
		Arm.bendArm(k.joints, k.at, upper, lower, P[side .. "Hand"], target, pole, reach)
		for _, part in { upper, lower } do local j = k.joints[part].joint; k.wrote[j] = j.Transform end
	end
	local shoulder = k.at(P[f.side .. "UpperArm"]).Position
	if scratch > 0 then -- the hand's tip works up and down
		place(f.side, head * Vector3.new(sign * (hs.X * 0.5 + P[f.side .. "Hand"].Size.X * 0.4), hs.Y * (0.3 + 0.07 * math.sin(t * TAU * 3.5)), hs.Z * 0.05),
			shoulder + torso.RightVector * sign * size + torso.LookVector * size * 0.8)
	elseif chin > 0 then
		place(f.side, head * Vector3.new(sign * hs.X * 0.1, -(hs.Y * 0.5 + P[f.side .. "Hand"].Size.Y * 0.45), -hs.Z * 0.25),
			shoulder - torso.UpVector * size * 2 + torso.LookVector * size)
	elseif pump > 0 then -- a fist up beside the shoulder, then one short pull down
		local pull = smooth((t - 0.5) / 0.16)
		place(f.side, shoulder + torso.UpVector * size * (0.45 - 0.4 * pull) + torso.RightVector * sign * size * 0.15 + torso.LookVector * size * (0.5 - 0.15 * pull),
			shoulder - torso.UpVector * size * 2 - torso.LookVector * size)
	end
	if desk <= 0 then drop(k); return end
	-- On the desk: the working hand scribbles, the other rests beside it.
	local look = (torso.LookVector * Vector3.new(1, 0, 1)).Unit
	local right = look:Cross(Vector3.yAxis)
	local hand, other = P[f.side .. "Hand"], f.side == "Left" and "Right" or "Left"
	local flat = math.min(hand.Size.X, hand.Size.Y, hand.Size.Z) * 0.35
	local spot = deskSpot(k, shoulder - right * sign * 6)
	local tt = t * k.pace
	local stroke = draw > 0 and right * (6 * math.sin(tt * TAU * 1.9) + 4 * math.sin(tt * TAU / 7)) + look * 4 * math.sin(tt * TAU * 2.7 + 1)
		or right * 3 * math.sin(t * TAU * 3.3) + look * 2 * math.sin(t * TAU * 4.7 + 1)
	place(f.side, spot + Vector3.yAxis * (draw > 0 and math.max(flat, GRIP) or flat) + stroke * write, shoulder + right * sign * size * 2 - Vector3.yAxis * size)
	local far = k.at(P[other .. "UpperArm"]).Position
	place(other, deskSpot(k, far + right * sign * 2) + Vector3.yAxis * flat, far - right * sign * size * 2 - Vector3.yAxis * size)
	if draw <= 0 then drop(k); return end
	-- The sheet lies where the hand first lands; the pencil goes through the hand, its tip down on the paper.
	if not k.props then
		local sheet, pen = Instance.new("Part"), pencil:Clone()
		sheet.Name, sheet.Size, sheet.Color, sheet.Material = "RoomLifeSheet", SHEET, PAPER, Enum.Material.SmoothPlastic
		sheet.CFrame = CFrame.lookAt(spot, spot + look) * CFrame.new(-sign * 6, SHEET.Y / 2, 5 - SHEET.Z / 2) * CFrame.Angles(0, rad(-10) * sign, 0)
		pen.Name, pen.Size = "RoomLifePencil", pencil.Size * (PENCIL / pencil.Size.Y)
		for _, part in { sheet, pen } do
			part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.Transparency = true, false, false, false, 1
			part.Parent = folder
		end
		k.props = { sheet = sheet, pen = pen }
	end
	local along = (look * 5 - right * sign * 3 - Vector3.yAxis * GRIP).Unit -- from the hand down to the tip
	local seen = 1 - smooth((draw - 0.3) / 0.4) * w
	k.props.sheet.Transparency, k.props.pen.Transparency = seen, seen
	k.props.pen.CFrame = CFrame.fromMatrix(k.at(hand).Position + along * (GRIP * 1.24 - PENCIL / 2), along:Cross(Vector3.yAxis).Unit, along) -- the mesh's tip is its +Y end
end

function Life.start()
	local planes = workspace:WaitForChild("Planes")
	local player = Players.LocalPlayer
	folder = Instance.new("Folder")
	folder.Name, folder.Parent = "RoomLifeProps", workspace
	task.spawn(function()
		local ok, made = pcall(AssetService.CreateMeshPartAsync, AssetService, Content.fromUri("rbxassetid://" .. Trails.meshes.drawing_pencil), { CollisionFidelity = Enum.CollisionFidelity.Box })
		if ok then made.TextureID = "rbxassetid://" .. Trails.meshTextures.drawing_pencil; pencil = made else warn("RoomLife pencil: " .. tostring(made)) end
	end)
	task.spawn(function() -- kids come and go with their pilots
		while true do
			local arena = workspace:FindFirstChild("Arena")
			for _, model in arena and arena:GetChildren() or {} do
				if kids[model] == nil and model:GetAttribute("SeatedAvatar") and model:GetAttribute("SeatedPoseLoaded") then kids[model] = setup(model) end
			end
			for model, k in kids do if not model.Parent then if k then drop(k) end; kids[model] = nil end end
			task.wait(1)
		end
	end)
	task.spawn(function() -- a fold: the folder's kid pumps a fist, the folded one's slumps
		Root:WaitForChild("CombatEvents").OnClientEvent:Connect(function(events)
			for _, event in events do
				if event.kind == "death" and not event.practice and event.cause ~= "fresh" then
					local at = os.clock() + REACT_AFTER
					for _, k in kids do
						if k and k.id == tostring(event.victimId) then k.react = { kind = "slump", at = at }
						elseif k and event.killerId and k.id == tostring(event.killerId) then k.react = { kind = "pump", at = at } end
					end
				end
			end
		end)
	end)
	RunService.PreSimulation:Connect(function(dt)
		local now, on = os.clock(), not player:GetAttribute("DevRoomLifeOff")
		local show, showAt = player:GetAttribute("DevRoomMove"), player:GetAttribute("DevRoomMoveAt")
		for model, k in kids do
			if k and model.Parent then
				local ok, problem = pcall(step, k, planes, now, dt, on, show, showAt)
				if not ok then warn("RoomLife: " .. tostring(problem)); drop(k); kids[model] = false end
			end
		end
	end)
end

return Life
