-- The launch throw as a preview video without Play (docs/workshop/launch-throw.md, method 3): the kid sits in
-- DeskNorth3's chair as the game seats them, the hangar's back opens, the right hand reaches in, pinches the plane,
-- winds up like a pitcher and throws it; the camera follows Alan's shot card. Every pose is keyed by hand: the hips
-- and chest by angles, the arms by two-joint reach to a target (so the hand lands on the plane on any body), the
-- head by a look-at. Run in Studio's Edit through tools/emote_preview.py --lua=launch_throw_preview.lua
-- (it calls _G.EMOTE.frame(t) and captures each frame). The body: _G.LAUNCH_BODY = { outfit = id } or
-- { user = id }, plus plain = true for a plain standard body wearing their head, hair, hats and clothes; none: a
-- plain blocky test kid. A preview: nothing is saved; clean() removes every piece and puts the hangar back.
local LEAD, LENGTH = 0.3, 2.75 -- seconds of the desk view before the throw starts; the throw's own seconds shown
local HEIGHT = 140 -- every avatar stands this tall at the desks (config avatar_display.standing_height_studs)
local HANGAR_BACK = 69 -- the plane's spot behind the desk's middle (config service.hangar_back_studs)
local CHASE = { back = 24, up = 6, ahead = 60, fov = 72 } -- the chase camera at the desk (src/client/ChaseCamera.luau)
local SIT = "rbxassetid://2506281703" -- Roblox's R15 sit, frozen at 0.2 s (src/server/AvatarService.luau)

local Players = game:GetService("Players")
local AssetService = game:GetService("AssetService")
local Root = game.ReplicatedStorage.FlyFightPaper
if _G.EMOTE and _G.EMOTE.clean then _G.EMOTE.clean() end
local E = {}
_G.EMOTE = E
local camera = workspace.CurrentCamera
local home = { cf = camera.CFrame, fov = camera.FieldOfView }
local made = Instance.new("Folder")
made.Name = "LaunchThrowPreview"
local rad = math.rad
local function eased(v) v = math.clamp(v, 0, 1); return v * v * (3 - 2 * v) end
local function between(t, a, b) return math.clamp((t - a) / (b - a), 0, 1) end

-- The stage: desk, chair, the desk's hangar, where the plane waits and where the kid's hips sit (as the game does).
local desk = workspace.Arena.DeskNorth3
local chair = workspace.Arena:FindFirstChild("Chair" .. desk.Name:sub(5), true)
local hangar
for _, c in workspace.Arena.CityToys:GetChildren() do
	if c.Name == "desk-hangar" and math.abs(c.Position.X - desk.Position.X) < 1 and math.abs(c.Position.Z - desk.Position.Z) < 120 then hangar = c end
end
assert(chair and hangar, "chair or hangar not found")
local deskHome = CFrame.new(desk.Position + Vector3.new(0, desk.Size.Y / 2 + 2.8, 0)) * CFrame.Angles(0, math.pi, 0) -- FlightService: a North desk's pad faces the room
local spot = deskHome * CFrame.new(0, 0, HANGAR_BACK) -- the plane at the desk, nose down the runway
local backDir = ((chair.Position - desk.Position) * Vector3.new(1, 0, 1)).Unit
local hips = chair.Position + backDir * 10 + Vector3.new(0, chair.Size.Y / 2 + 1, 0)

-- The kid, built and scaled as AvatarService does.
local body = _G.LAUNCH_BODY or {}
local look
if body.outfit then look = Players:GetHumanoidDescriptionFromOutfitIdAsync(body.outfit)
elseif body.user then look = Players:GetHumanoidDescriptionFromUserIdAsync(body.user)
else
	look = Instance.new("HumanoidDescription")
	local skin, shirt, legs = Color3.fromRGB(234, 184, 146), Color3.fromRGB(196, 40, 28), Color3.fromRGB(13, 105, 172)
	look.HeadColor, look.LeftArmColor, look.RightArmColor, look.TorsoColor, look.LeftLegColor, look.RightLegColor = skin, skin, skin, shirt, legs, legs
end
if body.plain then -- Roblox's plain body, their own head, hair, hats, face, colours and clothes
	look.Torso, look.LeftArm, look.RightArm, look.LeftLeg, look.RightLeg = 0, 0, 0, 0, 0
	look.HeightScale, look.WidthScale, look.DepthScale, look.HeadScale, look.BodyTypeScale, look.ProportionScale = 1, 1, 1, 1, 0, 0
end
local kid = Players:CreateHumanoidModelFromDescription(look, Enum.HumanoidRigType.R15)
kid.Name = "LaunchPreviewKid"
do
	local top, bottom = -math.huge, math.huge
	for _, part in kid:GetChildren() do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			top, bottom = math.max(top, part.Position.Y + part.Size.Y / 2), math.min(bottom, part.Position.Y - part.Size.Y / 2)
		end
	end
	kid:ScaleTo(kid:GetScale() * HEIGHT / (top - bottom))
end
local scale = kid:GetScale()
local joints = {} -- part name -> where it hangs on its parent
for _, j in kid:GetDescendants() do
	if j:IsA("Motor6D") and j.Part1 then
		joints[j.Part1.Name] = { parent = j.Part0.Name, c0 = j.C0, c1 = j.C1 }
	elseif j:IsA("AnimationConstraint") and j.Attachment0 and j.Attachment1 then
		joints[j.Attachment1.Parent.Name] = { parent = j.Attachment0.Parent.Name, c0 = j.Attachment0.CFrame, c1 = j.Attachment1.CFrame }
	end
end
-- Hats and hair ride on their body part, moved with it every frame. Where they sit comes from their matching
-- attachments (the hat's and the head's "HatAttachment"), as Roblox fits them: outside the running world their welds
-- are never solved, so the handles still lie where they were made.
local riders = {}
for _, handle in kid:GetDescendants() do
	if handle:IsA("BasePart") and handle.Parent:IsA("Accessory") then
		for _, mine in handle:GetChildren() do
			if mine:IsA("Attachment") then
				for _, part in kid:GetChildren() do
					local theirs = part:IsA("BasePart") and part:FindFirstChild(mine.Name)
					if theirs and theirs:IsA("Attachment") then riders[handle] = { part = part, at = theirs.CFrame * mine.CFrame:Inverse(), was = handle.Transparency } end
				end
			end
		end
	end
end
for _, d in kid:GetDescendants() do
	if d:IsA("Motor6D") or d:IsA("Weld") or d:IsA("WeldConstraint") or (d:IsA("Constraint") and not d:IsA("WrapLayer")) or d:IsA("LuaSourceContainer") then d:Destroy()
	elseif d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false end
end
local order = {} -- the parts, parents first
do
	local seen, added = { HumanoidRootPart = true }, true
	while added do
		added = false
		for name, joint in joints do
			if not seen[name] and seen[joint.parent] then seen[name], added = true, true; table.insert(order, name) end
		end
	end
end
local function build(turn)
	local at = { HumanoidRootPart = CFrame.identity }
	for _, name in order do
		local joint = joints[name]
		at[name] = at[joint.parent] * joint.c0 * (turn[name] or CFrame.identity) * joint.c1:Inverse()
	end
	return at
end
-- Roblox's sit at 0.2 s as each joint's turn (extra bones in the clip passed down to the next real part).
local seated = {}
do
	local keys = game:GetService("KeyframeSequenceProvider"):GetKeyframeSequenceAsync(SIT):GetKeyframes()
	table.sort(keys, function(a, b) return a.Time < b.Time end)
	local function turnsOf(key)
		local out = {}
		local function walk(pose, carried)
			for _, child in pose:GetChildren() do
				if not child:IsA("Pose") then continue end
				if joints[child.Name] then
					out[child.Name] = carried * CFrame.new(child.CFrame.Position * scale) * child.CFrame.Rotation
					walk(child, CFrame.identity)
				else
					walk(child, carried * child.CFrame.Rotation)
				end
			end
		end
		for _, top in key:GetChildren() do if top:IsA("Pose") then walk(top, CFrame.identity) end end
		return out
	end
	local a, b = keys[1], keys[1]
	for _, key in keys do if key.Time <= 0.2 then a = key end; if key.Time >= 0.2 and b.Time < 0.2 then b = key end end
	local ta, tb = turnsOf(a), turnsOf(b)
	local s = b.Time > a.Time and (0.2 - a.Time) / (b.Time - a.Time) or 0
	for _, name in order do seated[name] = (ta[name] or CFrame.identity):Lerp(tb[name] or ta[name] or CFrame.identity, s) end
end
-- The root frame: the kid faces the runway, hips on the seat (the bottom of the hips' box on `hips`, as AvatarService).
local rootAt
do
	local lower = build(seated).LowerTorso
	local size = kid.LowerTorso.Size
	local face = CFrame.lookAt(Vector3.zero, spot.LookVector * Vector3.new(1, 0, 1))
	local bottom = face * (lower.Position - Vector3.new(0, size.Y / 2, 0))
	rootAt = CFrame.new(hips - bottom) * face
end
local function local_(world) return rootAt:PointToObjectSpace(world) end
-- The chair's tall back (the game's school chair): the root-frame depth of its front face (behind is +Z). The wind-up
-- keeps the hand in front of it; the lens sits inside it over the shoulder, so it is hidden then (below).
local chairMesh
for _, c in workspace.Arena.CityToys:GetChildren() do
	if c.Name == "school-chair" and ((c.Position - chair.Position) * Vector3.new(1, 0, 1)).Magnitude < 30 then chairMesh = c end
end
assert(chairMesh, "the desk's school chair not found")
local HIPS_L = local_(hips)
local function inChairBack(p) return p.Y > HIPS_L.Y + 6 and p.Z > HIPS_L.Z + 8 end -- a point of the chair (root frame)
local BACKREST = math.huge
do
	local mesh = AssetService:CreateEditableMeshAsync(Content.fromUri(chairMesh.MeshId))
	local s = chairMesh.Size / chairMesh.MeshSize
	for _, v in mesh:GetVertices() do
		local p = local_(chairMesh.CFrame:PointToWorldSpace(mesh:GetPosition(v) * s))
		if inChairBack(p) and p.Y > HIPS_L.Y + 15 then BACKREST = math.min(BACKREST, p.Z) end
	end
	mesh:Destroy()
end

-- Posing helpers, all in the root frame (forward -Z, right +X, up +Y).
local function pivot(p, rot) return CFrame.new(p) * rot * CFrame.new(-p) end
local function apply(turn, name, cf) -- moves `name` (and all below it) by `cf`, in the root frame
	local at = build(turn)
	local j = joints[name]
	turn[name] = (at[j.parent] * j.c0):Inverse() * cf * at[name] * j.c1
end
local function arc(from, to)
	local axis = from:Cross(to)
	if axis.Magnitude < 1e-6 then return CFrame.identity end
	return CFrame.fromAxisAngle(axis.Unit, math.atan2(axis.Magnitude, from:Dot(to)))
end
local function lengths(side)
	local at = build(seated)
	local s = (at[side .. "UpperArm"] * joints[side .. "UpperArm"].c1).Position
	local e = (at[side .. "UpperArm"] * joints[side .. "LowerArm"].c0).Position
	local w = (at[side .. "LowerArm"] * joints[side .. "Hand"].c0).Position
	return (e - s).Magnitude, (w - e).Magnitude
end
local ARM = select(1, lengths("Right")) + select(2, lengths("Right")) -- shoulder to wrist
-- Bends one arm so its wrist joint is at `target`, the elbow towards `pole`; never quite straight (MOST of its length).
-- Returns how far short of the target the wrist stays.
local MOST = 0.985
local function reach(turn, side, target, pole)
	local upper, lower, hand = side .. "UpperArm", side .. "LowerArm", side .. "Hand"
	local at = build(turn)
	local shoulder = at[joints[upper].parent] * joints[upper].c0
	local s = shoulder.Position
	local elbow0 = (at[upper] * joints[lower].c0).Position
	local l1, l2 = lengths(side)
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

-- The body's keys: hips slid forward and lifted (studs) and tipped forward, the chest leaning forward, twisted (right
-- shoulder back) and tipped to the right (degrees). `lean` scales the reach in: found per body so the hand gets to
-- the plane (below).
local KEYS = {
	{ t = 0, fwd = 0, up = 0, tip = 0, lean = 0, twist = 0, side = 0 },
	{ t = 0.38, fwd = 6, up = 1, tip = 8, lean = 28, twist = -6, side = 0, reach = 0.6 },
	{ t = 0.6, fwd = 12, up = 2, tip = 14, lean = 46, twist = -18, side = -4, reach = 1 },
	{ t = 0.8, fwd = 12, up = 2, tip = 14, lean = 46, twist = -18, side = -4, reach = 1 },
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
	out.lean, out.tip, out.twist = math.min(out.lean, 70), math.min(out.tip, 30), math.max(out.twist, -35) -- a short arm slides the hips further instead
	return out
end
local THIGH = (build(seated).RightLowerLeg.Position - build(seated).RightUpperLeg.Position).Magnitude * 2
local function bodyPose(k)
	local turn = table.clone(seated)
	local at = build(turn)
	local hipsAt = at.LowerTorso.Position
	apply(turn, "LowerTorso", CFrame.new(0, k.up, -k.fwd) * pivot(hipsAt, CFrame.Angles(-rad(k.tip), 0, 0)))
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

-- The plane: the starter plane at its in-game size, waiting on the hangar's floor.
local function fresh(module)
	local copy = module:Clone()
	copy.Parent = module.Parent
	local ok, result = pcall(require, copy)
	copy:Destroy()
	return assert(ok and result, result)
end
local catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog))
local plane = Instance.new("Model")
plane.Name = "LaunchPreviewPlane"
local planeRoot = Instance.new("Part")
planeRoot.Name, planeRoot.Anchored, planeRoot.Transparency, planeRoot.Parent = "Root", true, 1, plane
assert(fresh(Root.Shared.Aircraft).build(plane, catalog:starterLoadout(), catalog, true))
plane.PrimaryPart = planeRoot
for _, d in plane:GetDescendants() do
	if d:IsA("JointInstance") or d:IsA("Constraint") or d:IsA("LuaSourceContainer") then d:Destroy()
	elseif d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanQuery = true, false, false end
end
local planeSize = plane:GetExtentsSize()
local planeLength = planeSize.Z
plane.Parent = made
local REST = CFrame.new(local_(spot.Position)) -- the plane at the desk, in the root frame (it faces the runway too)
-- The grip, one for every body: the hand holds the plane's right side by the tail, fingers pointing in at it, the
-- hand's bottom level with the plane's; the plane stays fixed to the hand from the grab to the release. A blocky hand
-- is a plate bigger than the plane, so from behind it is seen edge on and the plane shows beside it.
local GRIP
do
	local hand = kid.RightHand.Size
	local x, y = Vector3.yAxis, Vector3.xAxis -- the hand's +Y (to the wrist) out to the plane's right, its +X up
	local at = Vector3.new(planeSize.X / 2 - 3 + hand.Y * 0.5, hand.X / 2 - planeSize.Y / 2 - 1, planeLength / 2 - 2) -- the fingers well over the wing's edge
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

-- Where the hand goes, from the body's own key poses: by the ear at the wind-up, over the top, the release in front
-- and high, the follow-through pointing after the plane.
local POSES = {}
for _, t in { 1.3, 1.68, 1.75, 1.88, 2.3 } do POSES[t] = bodyPose(keyAt(t)) end
local function headAt(t) return build(POSES[t]).Head end
local headSize = kid.Head.Size
local HAND_R = math.max(kid.RightHand.Size.X, kid.RightHand.Size.Y, kid.RightHand.Size.Z) * 0.55 -- the hand's reach round its middle
local EAR = headAt(1.3).Position -- the plane level with the ear and clear of the head, the hand outside it
	+ Vector3.new(headSize.X * 0.5 + 4 + planeSize.X / 2 + GRIP_AT.X, headSize.Y * 0.1 + GRIP_AT.Y, 0)
EAR = Vector3.new(EAR.X, EAR.Y, math.min(EAR.Z, BACKREST - HAND_R))
do -- a short arm: the spot pulled in towards the shoulder until the hand gets there
	local s = shoulderOf(POSES[1.3], "Right")
	EAR = s + (EAR - s).Unit * math.min((EAR - s).Magnitude, ARM * 0.95)
end
local function fromShoulder(t, right, up, fwd) return shoulderOf(POSES[t], "Right") + Vector3.new(right, up, -fwd) * ARM end
local HAND_KEYS = { -- time, hand's middle (root frame); before 0.6 the hand goes to the plane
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
local RELEASE = 1.75
-- The plane's turn in the hand (root frame): level at the grab, nose up a little at the wind-up, at the release.
local PLANE_TURNS = {
	{ 0.6, CFrame.identity }, { 0.8, CFrame.identity }, { 1.13, CFrame.Angles(rad(10), 0, rad(-6)) },
	{ 1.3, CFrame.Angles(rad(14), rad(4), rad(-10)) }, { 1.6, CFrame.Angles(rad(16), rad(4), rad(-12)) },
	{ 1.75, CFrame.Angles(rad(8), 0, 0) }, { 9, CFrame.Angles(rad(8), 0, 0) },
}
local function spline(keys, t) -- through the keys at their times (Catmull-Rom on the times: holds stay held)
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
local function turnAt(keys, t)
	local i = 1
	while keys[i + 1] and keys[i + 1][1] <= t do i += 1 end
	local a, b = keys[i], keys[math.min(i + 1, #keys)]
	return a[2]:Lerp(b[2], eased(between(t, a[1], b[1] + 1e-6)))
end
-- The elbow: out and down at rest, out and high reaching in, out at shoulder height and back in the wind-up, up and
-- forward over the top, down after (arm lengths from the shoulder, root frame).
local POLES = { { 0, Vector3.new(1, -0.6, 0.3) }, { 0.38, Vector3.new(1, 0.5, 0.1) }, { 0.8, Vector3.new(1, 0.6, 0.2) },
	{ 1.13, Vector3.new(1, -0.1, -0.2) }, { 1.6, Vector3.new(1, -0.15, -0.2) }, -- elbow out and a little down: the forearm under the plane's line from behind { 1.68, Vector3.new(0.8, 0.9, 0) },
	{ 1.75, Vector3.new(0.7, 0.2, -0.4) }, { 1.88, Vector3.new(0.6, -0.5, -0.2) }, { 9, Vector3.new(0.6, -0.5, -0.2) } }
local function poleAt(t)
	local i = 1
	while POLES[i + 1] and POLES[i + 1][1] <= t do i += 1 end
	local a, b = POLES[i], POLES[math.min(i + 1, #POLES)]
	return a[2]:Lerp(b[2], eased(between(t, a[1], b[1] + 1e-6)))
end

-- The left hand: on the desk's back edge while leaning in, pointing down the runway in the wind-up, pulled in to
-- the chest on the throw, by the hip after.
local LEFT_DESK = local_(desk.Position + Vector3.new(0, desk.Size.Y / 2 + 5, 0) - spot.LookVector * (desk.Size.Z / 2 + 5)) + Vector3.new(-28, 0, 0)
local function leftShoulder(t) return shoulderOf(POSES[t], "Left") end
local LEFT_KEYS = {
	{ 0.42, LEFT_DESK }, { 0.8, LEFT_DESK }, { 1.15, leftShoulder(1.3) + Vector3.new(-0.15, 0.1, -0.9) * ARM },
	{ 1.3, leftShoulder(1.3) + Vector3.new(-0.12, 0.14, -0.93) * ARM }, { 1.6, leftShoulder(1.3) + Vector3.new(-0.12, 0.16, -0.93) * ARM },
	{ 1.75, (build(POSES[1.75]).UpperTorso * CFrame.new(-headSize.X * 0.35, -headSize.Y * 0.25, -headSize.Z * 0.75)).Position },
	{ 1.88, (build(POSES[1.88]).LowerTorso * CFrame.new(-headSize.X * 0.65, headSize.Y * 0.2, -headSize.Z * 0.2)).Position },
	{ 9, (build(POSES[1.88]).LowerTorso * CFrame.new(-headSize.X * 0.65, headSize.Y * 0.2, -headSize.Z * 0.2)).Position },
}

local restAt = build(seated)
local REST_HAND = restAt.RightHand
local REST_LEFT = (restAt.LeftLowerArm * joints.LeftHand.c0).Position
local GRAB = 0.6
-- The kid at the throw's own second `t`: the turn of every joint and where the plane is (root frame), nil once thrown.
local function pose(t)
	local turn = bodyPose(keyAt(t))
	local shoulder = shoulderOf(turn, "Right")
	local pole = shoulder + poleAt(t) * ARM
	local hand, planeAt
	if t < GRAB then -- rising from the lap to the hangar's opening (by 0.38), then shooting in to the tail
		local opening = HAND_AT_GRAB.Position + Vector3.new(14, 10, 34) -- waiting at the opening's lower corner
		local p = t < 0.38 and REST_HAND.Position:Lerp(opening, eased(t / 0.38))
			or opening:Lerp(HAND_AT_GRAB.Position, 1 - (1 - between(t, 0.38, GRAB)) ^ 2.2)
		hand = CFrame.new(p) * REST_HAND.Rotation:Lerp(HAND_AT_GRAB.Rotation, eased(t / 0.5))
		planeAt = REST
	else
		local turnNow = turnAt(PLANE_TURNS, t)
		local p = spline(HAND_KEYS, t)
		hand = CFrame.new(p.X, p.Y, math.min(p.Z, BACKREST - HAND_R)) * (turnNow * GRIP.Rotation:Inverse()) -- never into the chair's back
	end
	local short = hold(turn, "Right", hand, pole)
	if t >= GRAB and t < RELEASE then planeAt = build(turn).RightHand * GRIP end -- in the real hand, also where the arm falls short
	local leftTarget = t < 0.42 and REST_LEFT:Lerp(LEFT_DESK, eased(between(t, 0.12, 0.42))) or spline(LEFT_KEYS, t)
	local ls = shoulderOf(turn, "Left")
	reach(turn, "Left", leftTarget, ls + Vector3.new(-1, -0.5, 0.2) * ARM)
	-- eyes on the plane until the wind-up, then down the runway, then after the plane
	local target = t < 1.0 and (planeAt or REST).Position or Vector3.new(0, 60, -400) + local_(spot.Position) * Vector3.new(1, 0, 0)
	lookAt(turn, target, 55)
	return turn, planeAt, short
end

-- After the release: the plane flies off forward and a little up, fast off the hand, then at flying speed.
local thrownFrom
local function flight(t)
	if not thrownFrom then
		local _, at = pose(RELEASE - 1e-3)
		thrownFrom = rootAt * at
	end
	local u = t - RELEASE
	local dir = (spot.LookVector + Vector3.new(0, 0.08, 0)).Unit
	local p = thrownFrom.Position + dir * (130 * u + 230 / 6 * (1 - math.exp(-6 * u))) - Vector3.new(0, 14 * u * u, 0)
	local roofTop = hangar.Position.Y + hangar.Size.Y / 2 + planeSize.Y + 3 -- a low release still clears the hangar's roof
	p += Vector3.new(0, math.max(0, roofTop - thrownFrom.Position.Y) * eased(u / 0.15), 0)
	local heading = CFrame.lookAt(Vector3.zero, dir)
	return CFrame.new(p) * thrownFrom.Rotation:Lerp(heading, eased(u / 0.15))
end

-- The hangar's back, opened for the preview: its shape loaded as editable copies, the back plate cut off and split
-- in two doors that swing out towards the kid (one flap would swing through them). The real hangar is hidden
-- meanwhile and put back by clean().
local function cutCopy(part, name, keep) -- an editable copy of `part` with only the faces `keep(a, b, c)` passes (mesh space)
	local mesh = AssetService:CreateEditableMeshAsync(Content.fromUri(part.MeshId))
	for _, f in mesh:GetFaces() do
		local ids = mesh:GetFaceVertices(f)
		if not keep(mesh:GetPosition(ids[1]), mesh:GetPosition(ids[2]), mesh:GetPosition(ids[3])) then mesh:RemoveFace(f) end
	end
	local copy = AssetService:CreateMeshPartAsync(Content.fromObject(mesh))
	copy.Anchored, copy.CanCollide, copy.CanQuery, copy.CanTouch = true, false, false, false
	copy.Size, copy.CFrame, copy.Name = part.Size, part.CFrame, name -- orphan corners keep the full box
	for _, d in part:GetChildren() do d:Clone().Parent = copy end
	copy.Parent = made
	return copy
end
local shell, doors = nil, {}
do
	local function piece(keep)
		return cutCopy(hangar, "LaunchPreviewHangar-" .. keep, function(a, b, c)
			local nz, zc, xc = (b - a):Cross(c - a).Unit.Z, (a.Z + b.Z + c.Z) / 3, (a.X + b.X + c.X) / 3
			local back = hangar.MeshSize.Z / 2
			local plate = (math.abs(zc - back) < 0.5 and nz > 0.9) or (math.abs(zc - (back - 22.35)) < 0.5 and nz < -0.9)
			return (not plate and "shell" or xc < 0 and "left" or "right") == keep
		end)
	end
	shell = piece("shell")
	for _, side in { "left", "right" } do
		local door = piece(side)
		local x = (side == "left" and -1 or 1) * hangar.Size.X / 2 -- the mesh's left is the hangar's own -X
		local hinge = hangar.CFrame * Vector3.new(x, 0, hangar.Size.Z / 2)
		doors[side] = { part = door, hinge = hinge, sign = side == "left" and -1 or 1 } -- each swings its free edge back
	end
end
-- The chair without its back, shown while the lens sits inside the back (over the shoulder); the real one meanwhile hidden.
local backless
do
	local s = chairMesh.Size / chairMesh.MeshSize
	backless = cutCopy(chairMesh, "LaunchPreviewChair", function(a, b, c)
		return not inChairBack(local_(chairMesh.CFrame:PointToWorldSpace((a + b + c) / 3 * s)))
	end)
	backless.Transparency = 1
end
local function doorsAt(t)
	local u = between(t, 0.06, 0.34)
	local c1, c3 = 1.5, 2.5 -- ease out with a small overshoot
	local open = u <= 0 and 0 or 1 + c3 * (u - 1) ^ 3 + c1 * (u - 1) ^ 2
	for _, d in doors do
		d.part.CFrame = pivot(d.hinge, CFrame.Angles(0, d.sign * rad(112) * open, 0)) * hangar.CFrame
	end
end

-- Speed streaks: thin white lines flowing past the lens at the picture's edges on the throw.
local streaks = {}
do
	local rng = Random.new(7)
	for i = 1, 30 do
		local s = Instance.new("Part")
		s.Name, s.Anchored, s.CanCollide, s.CanQuery, s.CanTouch, s.CastShadow = "LaunchPreviewStreak", true, false, false, false, false
		s.Material, s.Color = Enum.Material.Neon, Color3.new(1, 1, 1)
		s.Size = Vector3.new(0.14, 0.14, rng:NextNumber(6, 14))
		s.Transparency = 1
		s.Parent = made
		local angle = (i / 30) * math.pi * 2 + rng:NextNumber(-0.1, 0.1)
		streaks[i] = { part = s, angle = angle, out = rng:NextNumber(0.62, 0.95), depth = rng:NextNumber(0, 1) }
	end
end
local function streaksAt(t, view, fov)
	local strength = between(t, 1.6, 1.66) * (1 - between(t, 1.9, 2.1))
	local halfH = math.tan(rad(fov) / 2)
	for _, s in streaks do
		local depth = 8 + ((s.depth - (t - 1.6) * 6) % 1) * 22 -- flows towards the lens
		local p = Vector3.new(math.cos(s.angle) * halfH * 16 / 9 * s.out, math.sin(s.angle) * halfH * s.out, -1) * depth
		s.part.CFrame = view * CFrame.lookAt(p, p * 1.5)
		s.part.Transparency = 1 - 0.9 * strength
	end
end

-- The camera (world): the desk's chase view; swung round inside the hangar to face its back; the face in the
-- opening and the hand coming at the lens; yanked out with the plane, up through the hangar's roof and over the kid's
-- right shoulder to just behind it (the chalkboard is only about 70 studs behind the kid); a held beat pushing in;
-- rushing forward over the head with the throw; into the chase view behind the plane.
local P0 = spot.Position
local FWD, UP = spot.LookVector, Vector3.yAxis
local BACK, RIGHT = -FWD, rootAt.RightVector
local FACE = (rootAt * (REST.Position + Vector3.new(0, 24, 40))) -- the middle of the opening, a little up
local function orbit(center, psi, elev, r) -- psi: 0 behind the plane (towards the kid), 90 its left, 180 in front
	local flat = BACK * math.cos(rad(psi)) - RIGHT * math.sin(rad(psi))
	return center + (flat * math.cos(rad(elev)) + UP * math.sin(rad(elev))) * r
end
local DESK_VIEW = CFrame.lookAt(P0 - FWD * CHASE.back + UP * CHASE.up, P0 + FWD * CHASE.ahead)
local FRONT = orbit(P0, 160, 6, 22) -- in front of the plane, a little to the kid's left (the reaching arm comes in on the far side), low
local function planeWorld(t)
	if t >= RELEASE then return flight(t) end
	local _, at = pose(t)
	return rootAt * at
end
local EAR_PLANE, RELEASED = planeWorld(1.3).Position, planeWorld(RELEASE - 1e-3).Position
local HIPS_BACK = 55 -- the lens stays this far behind the hips at most (the chalkboard)
local OVER = EAR_PLANE + RIGHT * 0.1 * ARM + UP * 0.8 * ARM + BACK * 0.6 * ARM -- above and behind the plane by the ear, looking down past the head
OVER -= BACK * math.max((OVER - hips):Dot(BACK) - HIPS_BACK, 0)
local OVER_LOOK = EAR_PLANE + FWD * 80 - UP * 40
local PATH = { -- time, lens, what it looks at
	{ 1.3, OVER, OVER_LOOK }, -- before it the yank, carried round the plane (yankAt)
	{ 1.6, OVER + (OVER_LOOK - OVER).Unit * 8, OVER_LOOK },
	{ 1.68, OVER:Lerp(RELEASED + UP * 0.4 * ARM + BACK * 0.35 * ARM, 0.5) + UP * 0.2 * ARM, planeWorld(1.68).Position + FWD * 80 },
	{ RELEASE, RELEASED - RIGHT * 0.45 * ARM + UP * 0.35 * ARM + BACK * 0.35 * ARM, RELEASED + FWD * 60 }, -- over the head, the arm on the right
}
local LENS = {}
local AIMS = {}
for i, k in PATH do LENS[i], AIMS[i] = { k[1], k[2] }, { k[1], k[3] } end
local FOVS = { { 0.8, 80 }, { 0.97, 88 }, { 1.3, 72 }, { 1.6, 66 }, { RELEASE, 88 } }
local function fovAt(t)
	local i = 1
	while FOVS[i + 1] and FOVS[i + 1][1] <= t do i += 1 end
	local a, b = FOVS[i], FOVS[math.min(i + 1, #FOVS)]
	return a[2] + (b[2] - a[2]) * eased(between(t, a[1], b[1] + 1e-6))
end
local function levelOf(cf) return CFrame.lookAt(cf.Position, cf.Position + cf.LookVector * Vector3.new(1, 0.3, 1)) end
local START = levelOf(flight(RELEASE)):PointToObjectSpace(PATH[#PATH][2])
-- The yank (0.8 to 1.3): carried with the plane, the lens swings round its left side and up over it, from facing the
-- kid in the opening to behind the shoulder; one smooth move at about the same distance from the plane.
local function aroundPlane(d) -- turn round the plane (orbit's psi), height angle, distance
	return math.atan2(-d:Dot(RIGHT), d:Dot(BACK)), math.asin(math.clamp(d.Unit:Dot(UP), -1, 1)), d.Magnitude
end
local YANK_A = { aroundPlane(FRONT:Lerp(FACE, 0.08) - planeWorld(0.8).Position) }
local YANK_B = { aroundPlane(OVER - EAR_PLANE) }
local function yankAt(t)
	local s = eased(between(t, 0.8, 1.3))
	local at = planeWorld(t).Position
	local psi = YANK_A[1] + (YANK_B[1] - YANK_A[1]) * s
	local el = YANK_A[2] + (YANK_B[2] - YANK_A[2]) * s + rad(45) * math.sin(math.pi * s)
	local r = YANK_A[3] + (YANK_B[3] - YANK_A[3]) * s + 8 * math.sin(math.pi * s)
	local lens = at + ((BACK * math.cos(psi) - RIGHT * math.sin(psi)) * math.cos(el) + UP * math.sin(el)) * r
	local aim = s < 0.5 and FACE:Lerp(at, eased(s / 0.5)) or at:Lerp(OVER_LOOK, eased((s - 0.5) / 0.5))
	return CFrame.lookAt(lens, aim)
end
local function cameraAt(t)
	if t <= 0 then return DESK_VIEW, CHASE.fov end
	if t < 0.4 then -- swing round inside the hangar, round the plane's left side
		local s = eased(t / 0.4)
		local p = orbit(P0, 160 * s, 14 - 8 * s, 24 - 2 * s)
		local aim = (P0 + FWD * CHASE.ahead):Lerp(FACE, eased((t - 0.05) / 0.3))
		return CFrame.lookAt(p, aim), CHASE.fov + 8 * s
	end
	if t < 0.8 then -- the face in the opening, the hand shooting in; a small shake at the grab
		local p = FRONT:Lerp(FACE, 0.08 * eased(between(t, 0.4, 0.8)))
		local u = t - 0.6
		local shake = u > 0 and Vector3.new(math.sin(u * 190), math.cos(u * 150), 0) * 0.9 * math.exp(-u * 18) or Vector3.zero
		return CFrame.lookAt(p, FACE) * CFrame.new(shake), 80
	end
	if t < 1.3 then return yankAt(t), fovAt(t) end
	if t < RELEASE then
		return CFrame.lookAt(spline(LENS, t), spline(AIMS, t)), fovAt(t)
	end
	local cf = flight(t)
	local u = t - RELEASE
	local level = levelOf(cf)
	local start = START -- the lens at the release, carried along with the plane
	local settle = eased(u / 0.55)
	local behind = start.Z + 18 * math.sin(math.min(u / 0.55, 1) * math.pi) * math.exp(-u * 2)
	local p = (level * CFrame.new(start.X * (1 - settle), start.Y + (CHASE.up - start.Y) * settle, behind + (CHASE.back - behind) * settle)).Position
	return CFrame.lookAt(p, cf.Position + level.LookVector * CHASE.ahead), 88 - (88 - CHASE.fov) * settle
end
-- The lens passes through the hangar's roof on the yank: the paper is hidden for the frames the lens is inside it.
local function roofAt(view)
	local p = hangar.CFrame:PointToObjectSpace(view.Position)
	local half = hangar.Size / 2
	local r = math.sqrt((p.X / half.X) ^ 2 + ((p.Y + half.Y) / hangar.Size.Y) ^ 2)
	local inside = math.abs(p.Z) < half.Z + 2 and r > 0.85 and r < 1.15
	shell.Transparency = inside and 1 or 0
end

local hidden = { [chairMesh] = chairMesh.Transparency } -- part -> its own transparency, for anything hidden from the lens

-- A hat or hair that blocks the lens's view of the plane fades, as Roblox's own camera fades what blocks its view
-- (Invisicam): one that the line from the lens to the plane passes through, or one right in front of the lens.
local function blocks(part, from, to)
	local a, b = part.CFrame:PointToObjectSpace(from), part.CFrame:PointToObjectSpace(to)
	local half, t0, t1 = part.Size / 2 + Vector3.one * 2, 0, 1
	for _, axis in { "X", "Y", "Z" } do
		local d = b[axis] - a[axis]
		if math.abs(d) < 1e-6 then
			if math.abs(a[axis]) > half[axis] then return false end
		else
			local u, v = (-half[axis] - a[axis]) / d, (half[axis] - a[axis]) / d
			t0, t1 = math.max(t0, math.min(u, v)), math.min(t1, math.max(u, v))
			if t0 > t1 then return false end
		end
	end
	return true
end
local function fadeAt(view, target)
	for handle, r in riders do
		local near = (handle.Position - view.Position).Magnitude < handle.Size.Magnitude / 2 + 12
		handle.Transparency = (near or blocks(handle, view.Position, target)) and math.max(r.was, 0.8) or r.was
	end
end

kid.Parent = made
made.Parent = workspace
hangar.Transparency = 1
E.reach = reachScale

function E.frame(clock)
	local t = clock - LEAD
	local turn, planeAt = pose(math.max(t, 0))
	local at = build(turn)
	for name, cf in at do
		local part = kid:FindFirstChild(name)
		if part then part.CFrame = rootAt * cf end
	end
	for handle, r in riders do handle.CFrame = r.part.CFrame * r.at end
	plane:PivotTo(planeAt and rootAt * planeAt or flight(t))
	doorsAt(t)
	for _, d in doors do d.part.Transparency = 0 end
	local view, fov = cameraAt(t)
	roofAt(view)
	fadeAt(view, plane:GetPivot().Position)
	local inBack = local_(view.Position).Z > BACKREST - 4
	chairMesh.Transparency, backless.Transparency = inBack and 1 or hidden[chairMesh], inBack and 0 or 1
	streaksAt(t, view, fov)
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = fov
	camera.CFrame = view
	task.wait(0.05)
	return "ok"
end
-- A still at the throw's own second `t`, seen from `from` looking at `to` (world), the doors hidden, for checking a pose.
function E.peek(t, from, to, fov)
	E.frame(t + LEAD)
	for _, d in doors do d.part.Transparency = 1 end
	for handle, r in riders do handle.Transparency = r.was end
	chairMesh.Transparency, backless.Transparency = hidden[chairMesh], 1
	camera.FieldOfView = fov or 50
	camera.CFrame = CFrame.lookAt(from, to)
	task.wait(0.05)
	return "ok"
end
-- Numbers: how far each hand stays from its target, the grab, the ear, the release.
function E.check()
	local worst, at = 0, 0
	for n = 0, math.floor(LENGTH * 40) do
		local t = n / 40
		local _, _, short = pose(t)
		if short > worst then worst, at = short, t end
	end
	local function gap(t) -- the real hand against where it must be to take the plane off the hangar's floor
		return (build((pose(t))).RightHand.Position - HAND_AT_GRAB.Position).Magnitude
	end
	local earGap = (build(pose(1.3)).RightHand.Position - EAR).Magnitude
	local earFar = (EAR - shoulderOf(POSES[1.3], "Right")).Magnitude
	local deepest, when, what = -math.huge, 0, "" -- the kid against the chair's back, from the yank to the release
	local limb = kid.RightUpperArm.Size.X / 2
	for n = 36, 70 do
		local at = build((pose(n / 40)))
		local points = { -- the arm's joints padded by its thickness; the chest and head by their boxes' depth
			shoulder = (at.UpperTorso * joints.RightUpperArm.c0).Position.Z + limb,
			elbow = (at.RightUpperArm * joints.RightLowerArm.c0).Position.Z + limb,
			wrist = (at.RightLowerArm * joints.RightHand.c0).Position.Z + limb,
			hand = at.RightHand.Position.Z + HAND_R,
			chest = at.UpperTorso.Position.Z + kid.UpperTorso.Size.Z / 2,
			head = at.Head.Position.Z + kid.Head.Size.Z / 2,
		}
		for name, far in points do
			if far - BACKREST > deepest then deepest, when, what = far - BACKREST, n / 40, name end
		end
	end
	return string.format("reach x%.2f; arm %.1f studs; right hand short of its target at most %.2f studs (t=%.2f); hand to plane grip at the grab %.2f; hand off its ear spot at the wind-up %.2f (spot %.1f from the shoulder); plane %.1f long; deepest box into the chair's back %.1f studs (%s, t=%.2f)",
		reachScale, ARM, worst, at, gap(GRAB), earGap, earFar, planeLength, deepest, what, when)
end
function E.clean()
	made:Destroy()
	hangar.Transparency = 0
	for part, was in hidden do part.Transparency = was end
	camera.CFrame, camera.FieldOfView = home.cf, home.fov
	_G.EMOTE = nil
	task.wait(0.2) -- set last and after a wait: set first, Studio's camera stayed Scriptable
	camera.CameraType = Enum.CameraType.Fixed
end
return string.format("ready: reach x%.2f, kid scale %.1f, arm %.1f studs, plane %.1f long", reachScale, scale, ARM, planeLength)
