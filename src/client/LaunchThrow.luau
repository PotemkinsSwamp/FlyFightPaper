-- The launch throw on your own screen (docs/workshop/launch-throw.md): press LAUNCH at your desk and your kid
-- reaches into the hangar's open back, grabs the plane, winds up and throws it down the runway; the camera rides the
-- plane out into the chase view. A show over the game's own takeoff, which starts on the click as before: your real
-- plane rolls out hidden while a copy is in the kid's hand, the copy flies onto the real plane's path, and the real
-- one is shown again once they meet. Bots and other players see the takeoff as it always was.
-- The kid on screen is a stand-in posed part by part (src/shared/LaunchThrowMoves.luau): your own body when its arm
-- can reach the plane, else Roblox's plain body wearing your head, hair, hats and clothes (Alan 2026-12-02). The real
-- kid, plane and hangar hide meanwhile and come back after. A click, tap, Space or Enter skips it; Settings turns it off.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local AssetService = game:GetService("AssetService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Gameplay = require(Root.Generated.Gameplay)
local Rules = require(Root.Shared.ServiceRules)
local AvatarLook = require(Root.Shared.AvatarLook)
local Rooms = require(Root.Shared.Rooms)

local Throw = {}
Throw.Moves = require(Root.Shared.LaunchThrowMoves) -- (a field so the Edit preview can hand in a freshly loaded copy)
Throw.play = nil -- plays one of the game's sounds by name (Audio.play, handed in by Throw.start; none in the Edit preview)
-- The throw's sounds (Audio's names), each at its moment (Moves.EVENTS): the doors flap open, the arm shoots in,
-- a thump as the hand closes on the plane, the slam at the pull-back's stop, and the throw goes.
local SOUNDS = { doors = "throwDoors", grab = "throwGrab", thump = "throwThump", slam = "throwSlam", throw = "throwGo" }
-- The hangar cut in three (the shell without its back; the back's left and right halves, which swing open). Each
-- piece keeps the whole hangar's box, so it takes the hangar's own size, place and picture (tools/art/hangar_doors.py;
-- uploaded 2026-12-02 as model 101974544364990; the doors re-cut at the middle 2026-12-18, model 89195129073694). If they won't load, the hangar hides while the lens is inside it.
Throw.HANGAR_PIECES = { shell = "rbxassetid://129759715823910", left = "rbxassetid://113730261528450", right = "rbxassetid://81624335783877" }
local OWN_REACH = 1.3 -- your own body plays the throw when it needs to lean in no further than this (1 = the plain body's lean)
local FLIGHT = 1 -- the thrown plane has at least this long to fly onto the real one's path: the launch waits for it
local CHAIR_BACK = 0.2768 -- the front face of the school chair's back, from its middle, as a share of its depth
local BEHIND = 62 -- studs of free room behind the kid's hips for the lens (the chalkboard hangs about 70 behind)
local DOOR_SWING = math.rad(112)
local MOVE = Enum.BulkMoveMode.FireCFrameChanged

local function flat(v) return (v * Vector3.new(1, 0, 1)).Unit end

-- The desk-hangar `position` is inside, seen from above; nil away from one. (Its footprint, not a distance from its
-- middle: the plane parks 25 studs behind it, `hangar_back_studs`.)
-- The hangars are listed once and kept as they come and go: searching the town's thousands of pieces, ten times a second, was a tenth of
-- all our script time (2026-12-26).
local listed = {} -- the classroom's toys, or a small town -> its hangars (hangar -> true)
function Throw.hangarAt(position)
	for _, place in Rooms.all() do
		local toys = place.toys
		if listed[toys] then continue end
		local standing = {}
		listed[toys] = standing
		local function add(toy) if toy.Name == "desk-hangar" and toy:IsA("BasePart") then standing[toy] = true end end
		toys.ChildAdded:Connect(add)
		toys.ChildRemoved:Connect(function(toy) standing[toy] = nil end)
		for _, toy in toys:GetChildren() do add(toy) end
	end
	for toys, standing in listed do
		if not toys:IsDescendantOf(workspace) then listed[toys] = nil; continue end
		for toy in standing do
			local at = toy.CFrame:PointToObjectSpace(position)
			if toy.Parent == toys and math.abs(at.X) < toy.Size.X / 2 and math.abs(at.Z) < toy.Size.Z / 2 then return toy end
		end
	end
	return nil
end

-- The desk under a plane waiting at `spot` (its CFrame in the hangar, nose down the runway): the desk, its chair's
-- seat, the hangar and chair models, and where the kid's hips sit (as AvatarService seats them). nil away from a desk.
function Throw.stage(spot)
	local desk, arena, toys
	for _, place in Rooms.all() do
		for _, part in place.room:GetChildren() do
			if part:IsA("BasePart") and part.Name:match("^Desk%a+%d+$") then
				local at = spot:PointToObjectSpace(part.Position)
				if math.abs(at.X) < 6 and math.abs(at.Z + Gameplay.service.hangar_back_studs) < 6 then desk, arena, toys = part, place.room, place.toys end
			end
		end
	end
	local chair = desk and arena:FindFirstChild("Chair" .. desk.Name:sub(5))
	if not chair then return nil end
	local hangar, chairMesh = Throw.hangarAt(spot.Position), nil
	for _, toy in toys:GetChildren() do
		if toy.Name == "school-chair" and ((toy.Position - chair.Position) * Vector3.new(1, 0, 1)).Magnitude < 30 then chairMesh = toy end
	end
	if not (hangar and chairMesh) then return nil end
	local back = flat(chair.Position - desk.Position)
	return { desk = desk, chair = chair, hangar = hangar, chairMesh = chairMesh, spot = spot,
		hips = chair.Position + back * 10 + Vector3.new(0, chair.Size.Y / 2 + 1, 0) }
end

-- Roblox's plain body wearing this look's head, hair, hats, face, colours and clothes.
function Throw.plainLook(look)
	look.Torso, look.LeftArm, look.RightArm, look.LeftLeg, look.RightLeg = 0, 0, 0, 0, 0
	look.HeightScale, look.WidthScale, look.DepthScale, look.HeadScale, look.BodyTypeScale, look.ProportionScale = 1, 1, 1, 1, 0, 0
	return look
end

-- Scales a freshly made avatar to the height every kid has at the desks (as AvatarService does).
function Throw.toDeskHeight(model)
	local top, bottom = -math.huge, math.huge
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			top, bottom = math.max(top, part.Position.Y + part.Size.Y / 2), math.min(bottom, part.Position.Y - part.Size.Y / 2)
		end
	end
	model:ScaleTo(model:GetScale() * Gameplay.avatar_display.standing_height_studs / math.max(1, top - bottom))
end

-- Turns an avatar model into a stand-in: its joints are read and taken out, every part anchored, so each part is
-- placed by the moves; hats and hair ride on their body part where their weld or matching attachments put them.
-- `seated`: each joint's turn in the chair. Returns the stand-in, or nil for a body the moves can't pose.
function Throw.double(model, seated, stage)
	local joints, sizes, riders = {}, {}, {}
	for _, j in model:GetDescendants() do
		if j:IsA("Motor6D") and j.Part0 and j.Part1 then
			joints[j.Part1.Name] = { parent = j.Part0.Name, c0 = j.C0, c1 = j.C1 }
		elseif j:IsA("AnimationConstraint") and j.Attachment0 and j.Attachment1 then
			joints[j.Attachment1.Parent.Name] = { parent = j.Attachment0.Parent.Name, c0 = j.Attachment0.CFrame, c1 = j.Attachment1.CFrame }
		end
	end
	for _, name in { "LowerTorso", "UpperTorso", "Head", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperArm", "LeftLowerArm", "LeftHand",
		"RightUpperLeg", "RightLowerLeg", "LeftUpperLeg", "LeftLowerLeg" } do
		local part = model:FindFirstChild(name)
		if not (joints[name] and part and part:IsA("BasePart")) then return nil end
	end
	for _, handle in model:GetDescendants() do
		if handle:IsA("BasePart") and handle.Parent:IsA("Accessory") then
			local on, at
			for _, d in handle:GetChildren() do
				if d:IsA("JointInstance") and d.Part0 and d.Part1 then
					if d.Part0 == handle then on, at = d.Part1, d.C1 * d.C0:Inverse() else on, at = d.Part0, d.C0 * d.C1:Inverse() end
				elseif d:IsA("RigidConstraint") and d.Attachment0 and d.Attachment1 then
					local mine, theirs = d.Attachment0, d.Attachment1
					if theirs.Parent == handle then mine, theirs = theirs, mine end
					on, at = theirs.Parent, theirs.CFrame * mine.CFrame:Inverse()
				end
			end
			if not on then -- no weld yet: where the hat's and the body's attachments of one name meet
				for _, mine in handle:GetChildren() do
					for _, part in mine:IsA("Attachment") and model:GetChildren() or {} do
						local theirs = part:IsA("BasePart") and part:FindFirstChild(mine.Name)
						if theirs and theirs:IsA("Attachment") then on, at = part, theirs.CFrame * mine.CFrame:Inverse() end
					end
				end
			end
			if on and on.Parent == model then riders[handle] = { part = on, at = at, was = handle.Transparency }
			else handle.Transparency = 1 end -- (nothing to ride on: better gone than left hanging in the air)
		end
	end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.RequiresNeck, humanoid.BreakJointsOnDeath, humanoid.EvaluateStateMachine = false, false, false
		humanoid.DisplayDistanceType, humanoid.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
	end
	local extra = model:FindFirstChild("Collision") -- (the real kid's invisible crash boxes)
	if extra then extra:Destroy() end
	for _, d in model:GetDescendants() do
		if d:IsA("JointInstance") or d:IsA("WeldConstraint") or d:IsA("Constraint") or d:IsA("LuaSourceContainer") or d:IsA("Animation") then d:Destroy()
		elseif d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch = true, false, false, false end
	end
	local parts = {}
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") then sizes[part.Name] = part.Size; if joints[part.Name] then table.insert(parts, part) end end
	end
	local rig = { joints = joints, sizes = sizes, seated = seated }
	-- The root frame: the kid faces down the runway, the bottom of the hips' box on the seat point.
	local face = CFrame.lookAt(Vector3.zero, flat(stage.spot.LookVector))
	local at = { HumanoidRootPart = CFrame.identity }
	local name, guard = "LowerTorso", 0
	local chain = {}
	while name ~= "HumanoidRootPart" and guard < 8 do table.insert(chain, 1, name); name = joints[name].parent; guard += 1 end
	for _, link in chain do
		local j = joints[link]
		at[link] = at[j.parent] * j.c0 * (seated[link] or CFrame.identity) * j.c1:Inverse()
	end
	local bottom = face * (at.LowerTorso.Position - Vector3.new(0, sizes.LowerTorso.Y / 2, 0))
	model.Name = "LaunchThrowKid"
	return { model = model, rig = rig, parts = parts, riders = riders, rootAt = CFrame.new(stage.hips - bottom) * face }
end

-- The moves for this stand-in at this desk with a plane this big (`view`: the chase camera's numbers).
function Throw.moves(double, stage, planeSize, view)
	local rootAt, desk, spot = double.rootAt, stage.desk, stage.spot
	local function at(world) return rootAt:PointToObjectSpace(world) end
	return Throw.Moves.new(double.rig, {
		rest = CFrame.new(at(spot.Position)), plane = planeSize, hips = at(stage.hips),
		backrest = at(stage.chairMesh.CFrame * Vector3.new(0, 0, stage.chairMesh.Size.Z * CHAIR_BACK)).Z,
		opening = at(stage.hangar.CFrame * Vector3.new(0, 0, stage.hangar.Size.Z / 2)).Z,
		leftRest = at(desk.Position + Vector3.new(0, desk.Size.Y / 2 + 5, 0) - flat(spot.LookVector) * (desk.Size.Z / 2 + 5)) + Vector3.new(-28, 0, 0),
		behind = BEHIND, view = view, shake = not Root:GetAttribute("ReducedShake"),
	})
end

-- A loose copy of a plane's look (its visible parts, as PlaneDeaths copies them) to hold and throw.
function Throw.planeCopy(plane)
	local body = plane:FindFirstChild("Root")
	local look = plane:FindFirstChild("Appearance")
	if not (body and look) then return nil end
	local copy = Instance.new("Model")
	copy.Name = "LaunchThrowPlane"
	local root = Instance.new("Part")
	root.Name, root.Anchored, root.Transparency, root.Size, root.CFrame = "Root", true, 1, Vector3.one, body.CFrame
	root.CanCollide, root.CanQuery, root.CanTouch, root.Parent = false, false, false, copy
	copy.PrimaryPart = root
	local low, high = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, part in look:GetDescendants() do
		if part:IsA("BasePart") and not part:GetAttribute("SkinHidden") and part.Transparency < 1 then
			local piece = part:Clone()
			for _, child in piece:GetChildren() do
				-- (DataModelMesh: a part drawn by a mesh inside it, the Noob Blade's round head and old tools; without it the
				-- head was a block for the whole throw, Alan 2026-12-11)
				if not (child:IsA("SurfaceAppearance") or child:IsA("Decal") or child:IsA("Texture") or child:IsA("DataModelMesh")) then child:Destroy() end
			end
			piece.Anchored, piece.CanCollide, piece.CanQuery, piece.CanTouch, piece.LocalTransparencyModifier = true, false, false, false, 0
			piece.Parent = copy
			local at, half = body.CFrame:ToObjectSpace(piece.CFrame), piece.Size / 2
			for _, corner in { Vector3.new(1, 1, 1), Vector3.new(1, 1, -1), Vector3.new(1, -1, 1), Vector3.new(1, -1, -1),
				Vector3.new(-1, 1, 1), Vector3.new(-1, 1, -1), Vector3.new(-1, -1, 1), Vector3.new(-1, -1, -1) } do
				local p = at * (half * corner)
				low, high = low:Min(p), high:Max(p)
			end
		end
	end
	if low.X > high.X then copy:Destroy(); return nil end
	return copy, high - low
end

-- The hangar's three pieces at this hangar, from the uploaded cut (nil when there is none or it won't load).
local templates
function Throw.hangarPieces(hangar)
	local ids = Throw.HANGAR_PIECES
	if not ids then return nil end
	if templates == nil then
		local ok, made = pcall(function()
			local out = {}
			for key, id in ids do out[key] = AssetService:CreateMeshPartAsync(Content.fromUri(id), { CollisionFidelity = Enum.CollisionFidelity.Box }) end
			return out
		end)
		if not ok then warn("LaunchThrow hangar pieces: " .. tostring(made)) end
		templates = ok and made or false
	end
	if not templates then return nil end
	local out = {}
	if not hangar then return out end -- (only fetching them ahead)
	for key, template in templates do
		local part = template:Clone()
		part.Name, part.Size, part.CFrame, part.Color, part.Material = "LaunchThrowHangar-" .. key, hangar.Size, hangar.CFrame, hangar.Color, hangar.Material
		part.TextureID = hangar.TextureID
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch = true, false, false, false
		for _, d in hangar:GetChildren() do if d:IsA("SurfaceAppearance") or d:IsA("Decal") or d:IsA("Texture") then d:Clone().Parent = part end end
		out[key] = part
	end
	return out
end

-- hides or shows a real model or part on this screen only. A part a shape skin covers (SkinShapes) stays hidden.
-- The guns' moving pieces and the trail are drawn apart from the plane: they hide on its InHand (WeaponMotion, PlaneTrails).
local function show(item, hidden)
	for _, d in item:GetDescendants() do
		if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then d.LocalTransparencyModifier = (hidden or d:GetAttribute("SkinHidden")) and 1 or 0
		elseif d:IsA("BillboardGui") then d.Enabled = not hidden end
	end
	if item:IsA("BasePart") then item.LocalTransparencyModifier = hidden and 1 or 0 end -- (Throw.show below: RefoldShow hides the plane the same way)
end
Throw.show = show
-- Does the line from `from` to `to` pass through this part's box (2 studs of room round it)?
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

-- One throw, ready to show: scene.frame(t, real) draws the throw's second `t`; after the release `real` says where
-- the real plane is: { cf, chase (the game's camera for it), fov, total (seconds from the release to free flight),
-- hurry (0 to 1: close the gap now, the real plane is already flying free) }.
-- scene.stop() takes every piece away and shows the real kid, hangar and chair again.
-- `pieces`: the hangar's shell and doors (Throw.hangarPieces), or nil. `kid`: the real kid to hide, or nil.
function Throw.scene(stage, double, moves, plane, pieces, kid)
	local Moves = Throw.Moves
	local camera = workspace.CurrentCamera
	local rootAt, hangar, chairMesh = double.rootAt, stage.hangar, stage.chairMesh
	local folder = Instance.new("Folder")
	folder.Name = "LaunchThrow"
	double.model.Parent, plane.Parent = folder, folder
	local doors = {}
	if pieces then
		for key, part in pieces do part.Parent = folder end
		for _, side in { "left", "right" } do
			local x = (side == "left" and -1 or 1) * hangar.Size.X / 2 -- the mesh's left is the hangar's own -X
			doors[side] = { part = pieces[side], hinge = hangar.CFrame * Vector3.new(x, 0, hangar.Size.Z / 2), sign = side == "left" and -1 or 1, flaps = {} }
		end
		-- The workshop's own pieces on the back's two halves (HangarWalls names them FlapLeft... and FlapRight...: the
		-- join, the paper hinges) swing with their door and go back when the throw ends.
		for _, room in workspace:GetChildren() do
			if room.Name == "HangarWalls" then
				for _, part in room:GetChildren() do
					local side = part:IsA("BasePart") and (part.Name:match("^FlapLeft") and "left" or part.Name:match("^FlapRight") and "right")
					local at = side and hangar.CFrame:PointToObjectSpace(part.Position)
					if at and math.abs(at.X) <= hangar.Size.X / 2 + 2 and math.abs(at.Z) <= hangar.Size.Z / 2 + 4 then
						doors[side].flaps[part] = part.CFrame
					end
				end
			end
		end
	end
	-- Speed streaks: thin white lines flowing past the lens at the picture's edges on the throw.
	local streaks = {}
	do
		local rng = Random.new(7)
		for i = 1, 30 do
			local s = Instance.new("Part")
			s.Name, s.Anchored, s.CanCollide, s.CanQuery, s.CanTouch, s.CastShadow = "Streak", true, false, false, false, false
			s.Material, s.Color, s.Transparency = Enum.Material.Neon, Color3.new(1, 1, 1), 1
			s.Size = Vector3.new(0.14, 0.14, rng:NextNumber(6, 14))
			s.Parent = folder
			streaks[i] = { part = s, angle = (i / 30) * math.pi * 2 + rng:NextNumber(-0.1, 0.1), out = rng:NextNumber(0.62, 0.95), depth = rng:NextNumber(0, 1) }
		end
	end
	local cframes = table.create(#double.parts)
	-- The release, for the ride after it: the plane as it leaves the hand, and where the lens is then.
	local released, startLens
	do
		local _, held, lens = moves.frame(Moves.RELEASE - 1e-3, math.huge)
		released, startLens = rootAt * held, rootAt * lens
	end
	local forward = flat(stage.spot.LookVector)
	-- The throw's wind: loose sheets of paper blown off the desk beside the runway, and a puff of dust at the hangar's
	-- mouth (Alan 2026-12-02). Each sheet has its own start, push and spin; they fall slowly and fade.
	local sheets = {}
	do
		local rng = Random.new(11)
		local top = stage.desk.Position.Y + stage.desk.Size.Y / 2 + 0.3
		for i = 1, 14 do
			local sheet = Instance.new("Part")
			sheet.Name, sheet.Anchored, sheet.CanCollide, sheet.CanQuery, sheet.CanTouch = "Sheet", true, false, false, false
			sheet.Material, sheet.Color, sheet.Size, sheet.Transparency = Enum.Material.SmoothPlastic, Color3.fromRGB(246, 243, 230), Vector3.new(7, 0.1, 9), 1
			sheet.Parent = folder
			local side = i % 2 == 0 and 1 or -1
			local from = stage.spot * Vector3.new(side * rng:NextNumber(22, 75), 0, -rng:NextNumber(15, 110))
			sheets[i] = { part = sheet, from = Vector3.new(from.X, top, from.Z), turn = CFrame.Angles(0, rng:NextNumber(0, 6), 0),
				push = forward * rng:NextNumber(50, 130) + stage.spot.RightVector * side * rng:NextNumber(8, 45) + Vector3.yAxis * rng:NextNumber(28, 70),
				spin = Vector3.new(rng:NextNumber(-7, 7), rng:NextNumber(-4, 4), rng:NextNumber(-7, 7)), wait = rng:NextNumber(0, 0.18) }
		end
	end
	local dust = Instance.new("Part")
	dust.Name, dust.Anchored, dust.CanCollide, dust.CanQuery, dust.CanTouch, dust.Transparency = "Dust", true, false, false, false, 1
	dust.Size, dust.CFrame = Vector3.new(60, 1, 20), CFrame.lookAt(hangar.Position - Vector3.yAxis * (hangar.Size.Y / 2 - 2) + forward * (hangar.Size.Z / 2 + 6), hangar.Position + forward * 400)
	local puff = Instance.new("ParticleEmitter")
	puff.Rate, puff.Lifetime, puff.Speed, puff.SpreadAngle = 0, NumberRange.new(0.5, 0.9), NumberRange.new(40, 90), Vector2.new(25, 12)
	puff.Size = NumberSequence.new(5, 14)
	puff.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) })
	puff.Color, puff.Drag, puff.EmissionDirection = ColorSequence.new(Color3.fromRGB(240, 232, 215)), 3, Enum.NormalId.Front
	puff.Parent, dust.Parent = dust, folder
	local lastNow = -1
	local roofTop = hangar.Position.Y + hangar.Size.Y / 2 + plane:GetExtentsSize().Y + 3
	local root = double.model:FindFirstChild("HumanoidRootPart")
	if root then root.CFrame = rootAt end
	if kid then show(kid, true) end
	if pieces then show(hangar, true) end
	folder.Parent = workspace

	local scene = { released = released }
	-- `now`: real seconds since LAUNCH (the moves' second `t` runs slower before the release).
	function scene.frame(t, real, now)
		now = now or Moves.seconds(t)
		local at, held, lens, fov = moves.frame(t, now)
		for name, when in Moves.EVENTS do
			if Throw.play and lastNow < when and now >= when then Throw.play(SOUNDS[name]) end
		end
		if lastNow < Moves.RELEASE_AT and now >= Moves.RELEASE_AT and now - lastNow < 0.5 then puff:Emit(26) end
		lastNow = now
		local sinceThrow = now - Moves.RELEASE_AT
		for _, sheet in sheets do
			local age = sinceThrow - sheet.wait
			if age <= 0 or age > 1.7 then
				sheet.part.Transparency = 1
			else
				local slowed = (1 - math.exp(-age * 1.6)) / 1.6 -- the push dies away in the air
				sheet.part.CFrame = CFrame.new(sheet.from + sheet.push * slowed - Vector3.yAxis * 14 * age * age) * sheet.turn
					* CFrame.Angles(sheet.spin.X * age, sheet.spin.Y * age, sheet.spin.Z * age)
				sheet.part.Transparency = math.clamp((age - 1.2) / 0.5, 0, 1)
			end
		end
		for i, part in double.parts do cframes[i] = rootAt * at[part.Name] end
		workspace:BulkMoveTo(double.parts, cframes, MOVE)
		for handle, r in double.riders do handle.CFrame = r.part.CFrame * r.at end
		local view, planeAt, settled = rootAt * lens, nil, false
		if held then
			planeAt = rootAt * held
		else
			local u = t - Moves.RELEASE
			local off
			planeAt, off = Moves.thrown(u, real.total, released, real.cf, forward, roofTop, real.hurry)
			local settle
			view, settle = Moves.ride(u, startLens, planeAt, real.chase, off)
			fov += (real.fov - fov) * settle
			settled = settle >= 1 and off.Magnitude < 0.5
		end
		plane:PivotTo(planeAt)
		local open = Moves.doors(t)
		for _, d in doors do
			local swing = CFrame.new(d.hinge) * CFrame.Angles(0, d.sign * DOOR_SWING * open, 0) * CFrame.new(-d.hinge)
			d.part.CFrame = swing * hangar.CFrame
			for part, shut in d.flaps do part.CFrame = swing * shut end
		end
		-- The lens passes through the hangar's roof on the yank: the paper hides for the frames the lens is in it.
		-- With no cut pieces the whole hangar is hidden instead, from the doors' opening until the lens is out.
		local p = hangar.CFrame:PointToObjectSpace(view.Position)
		local half = hangar.Size / 2
		local r = math.sqrt((p.X / half.X) ^ 2 + ((p.Y + half.Y) / hangar.Size.Y) ^ 2)
		if pieces then
			pieces.shell.LocalTransparencyModifier = (math.abs(p.Z) < half.Z + 2 and r > 0.85 and r < 1.15) and 1 or 0
		else
			hangar.LocalTransparencyModifier = (t > 0.06 and math.abs(p.Z) < half.Z + 2 and r < 1.15 or t > 0.06 and t < 1.0) and 1 or 0
		end
		-- The lens sits inside the chair's tall back behind the shoulder: the chair hides for those frames.
		chairMesh.LocalTransparencyModifier = moves.inChairBack(rootAt:ToObjectSpace(view)) and 1 or 0
		-- A hat or hair that blocks the lens's view of the plane fades, as Roblox's own camera fades what blocks it.
		for handle, rider in double.riders do
			local near = (handle.Position - view.Position).Magnitude < handle.Size.Magnitude / 2 + 12
			-- (only up to the wind-up: on the throw the lens is well behind the kid, who would just look bald)
			handle.Transparency = (near or t < 1.62 and blocks(handle, view.Position, planeAt.Position)) and math.max(rider.was, 0.8) or rider.was
		end
		local strength = Moves.streaks(t)
		local halfH = math.tan(math.rad(fov) / 2)
		for _, s in streaks do
			local depth = 8 + ((s.depth - (t - 1.6) * 6) % 1) * 22 -- flows towards the lens
			local at_ = Vector3.new(math.cos(s.angle) * halfH * 16 / 9 * s.out, math.sin(s.angle) * halfH * s.out, -1) * depth
			s.part.CFrame = view * CFrame.lookAt(at_, at_ * 1.5)
			s.part.Transparency = 1 - 0.9 * strength
		end
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView, camera.CFrame = fov, view
		return settled
	end
	function scene.stop()
		for _, d in doors do
			for part, shut in d.flaps do if part.Parent then part.CFrame = shut end end
		end
		double.model.Parent = nil
		for handle, rider in double.riders do handle.Transparency = rider.was end
		folder:Destroy()
		if kid and kid.Parent then show(kid, false) end
		if hangar.Parent then show(hangar, false) end
		if chairMesh.Parent then chairMesh.LocalTransparencyModifier = 0 end
	end
	return scene
end

-- In the game -------------------------------------------------------------------------------------------------------
local getPlane, chaseView
local ready -- { kid = the real kid, stage, double } for the desk the plane waits at
local playing = false

-- Each joint's turn in the chair, read off the real kid (Roblox's sit, held by AvatarService). nil until it sits.
local RoomLife = require(script.Parent.RoomLife)
local MenuDesk = require(script.Parent.MenuDesk)
local function seatedTurns(kid)
	local turns, any = {}, false
	for _, j in kid:GetDescendants() do
		local part = j:IsA("Motor6D") and j.Part1 or j:IsA("AnimationConstraint") and j.Attachment1 and j.Attachment1.Parent
		if part then
			local turn = RoomLife.resting(j) -- (the plain sitting pose, not this moment of the kid's fidgeting)
			turns[part.Name] = turn
			local _, angle = turn:ToAxisAngle()
			any = any or angle > 0.2 -- (still standing: the sit hasn't reached this screen yet)
		end
	end
	return any and turns or nil
end
local function myKid()
	local id = tostring(Players.LocalPlayer.UserId)
	for _, model in Rooms.kids() do
		if model:GetAttribute("PilotId") == id and model:GetAttribute("SeatedPoseLoaded") then return model end
	end
	return nil
end
-- Roblox's plain body in your look, fetched once (ahead of the first desk: Throw.start) and copied for each desk.
local plainBody, fetching
local function plain()
	while fetching do task.wait() end
	if not plainBody then
		fetching = true
		local ok, model = pcall(function()
			return Players:CreateHumanoidModelFromDescriptionAsync(
				Throw.plainLook(AvatarLook.trim(Players:GetHumanoidDescriptionFromUserIdAsync(Players.LocalPlayer.UserId))), Enum.HumanoidRigType.R15)
		end)
		fetching = false
		if not ok then error(model, 0) end
		Throw.toDeskHeight(model)
		plainBody = model
	end
	return plainBody:Clone()
end
-- Gets the stand-in ready while the plane waits at its desk, or while the main menu shows yours there (MenuDesk): Play throws it at once.
local function parked()
	local plane = MenuDesk.plane() or getPlane()
	return plane and (plane.Name == "MenuPlane" or plane:GetAttribute("State") == "DESK") and plane or nil
end
local function prepare()
	local plane = parked()
	local body = plane and plane.Parent and plane:FindFirstChild("Root")
	if not body or playing then return end
	local kid = myKid()
	if ready and ready.kid == kid and (ready.stage.spot.Position - body.Position).Magnitude < 1 then return end
	if ready then ready.double.model:Destroy(); ready = nil end
	local stage = kid and Throw.stage(body.CFrame)
	local seated = stage and seatedTurns(kid)
	if not seated then return end
	if (kid:GetPivot().Position - stage.hips).Magnitude > 80 then return end -- (a friend's desk or a spare pad: no kid of yours)
	local copy, size = Throw.planeCopy(plane)
	if copy then copy:Destroy() end
	if not size then return end
	local own = kid:Clone()
	local double = Throw.double(own, seated, stage)
	if not double or Throw.moves(double, stage, size, chaseView).reach > OWN_REACH then
		own:Destroy()
		local model = plain()
		double = Throw.double(model, seated, stage)
		if not double then model:Destroy(); return end
		double.plain = true
	end
	for _, piece in Throw.hangarPieces(stage.hangar) or {} do piece:Destroy() end -- (loads the cut once, ahead of the click)
	if not parked() or not kid.Parent then double.model:Destroy(); return end
	ready = { kid = kid, stage = stage, double = double }
end

-- The kid is ready to throw the plane on the desk (Play at the main menu waits a moment for that: MenuController).
function Throw.ready()
	local body = getPlane and getPlane() and getPlane():FindFirstChild("Root")
	return ready ~= nil and body ~= nil and ready.kid.Parent ~= nil and (ready.stage.spot.Position - body.Position).Magnitude <= 1
end
-- LAUNCH: `fire` sends the launch to the server. With no throw to play it goes at once, as before. With one, it goes
-- when the takeoff it starts will end about a second after the plane leaves the hand (at once for a slow plane, up to
-- a second and a half in for the fastest), so the thrown copy has time to fly onto the real plane's path.
-- Nothing ever holds the launch back (Alan 2026-12-23: "make sure the plane launches immediately"; it waited up to 5 s for
-- the kid to be in the chair): a kid not there yet (a fresh join) means this launch has no throw.
function Throw.launch(fire)
	if playing then return end -- (Enter during the throw: the skip below takes it)
	local plane = getPlane and getPlane()
	local body = plane and plane:FindFirstChild("Root")
	local function atDesk() return getPlane() == plane and plane.Parent ~= nil and plane:GetAttribute("State") == "DESK" and not plane:GetAttribute("ServiceBusy") end
	local function here() return ready ~= nil and ready.kid.Parent ~= nil and (ready.stage.spot.Position - body.Position).Magnitude <= 1 end
	local copy, size
	-- (not while the desk is busy with a repair or refold: the server finishes that job at the launch, and the plane in the
	-- kid's hand would still be the old one)
	if body and Root:GetAttribute("LaunchThrow") ~= false and atDesk() and here() then copy, size = Throw.planeCopy(MenuDesk.plane() or plane) end -- (from the menu: the match's own plane is a moment old, and not drawn yet)
	if not copy then fire(); return end
	local stage, double = ready.stage, ready.double
	local Moves = Throw.Moves
	local moves = Throw.moves(double, stage, size, chaseView)
	local scene = Throw.scene(stage, double, moves, copy, Throw.hangarPieces(stage.hangar), ready.kid)
	playing = true
	Root:SetAttribute("Cutscene", true) -- the flight HUD and the desk menu step aside (FlightHUD)
	plane:SetAttribute("InHand", true) -- no safety bubble round the hidden plane (CombatEffects)
	-- How long the game's takeoff takes for this plane, from its start to free flight.
	local takeoff = 0
	for _, leg in Rules.takeoff(body.CFrame * CFrame.new(0, 0, -Gameplay.service.hangar_back_studs), Gameplay.service, plane:GetAttribute("Speed") or 100) do takeoff += leg.seconds end
	local started, rolling, asked, flyingAt = os.clock(), nil, false, nil
	local fireAt, firedAt = math.max(0, Moves.RELEASE_AT + FLIGHT - takeoff), nil
	local skip
	local function finish()
		if not playing then return end
		playing = false
		if not firedAt then fire() end -- skipped before the launch went: it goes now
		RunService:UnbindFromRenderStep("LaunchThrow")
		skip:Disconnect()
		scene.stop()
		if plane.Parent then show(plane, false); plane:SetAttribute("InHand", nil) end
		Root:SetAttribute("Cutscene", false)
	end
	skip = Input.InputBegan:Connect(function(input)
		local kind, key = input.UserInputType, input.KeyCode
		if os.clock() - started > 0.25 and (kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch
			or key == Enum.KeyCode.Space or key == Enum.KeyCode.Return or key == Enum.KeyCode.ButtonA) then finish() end
	end)
	-- After the chase camera (Camera + 1) and the mouse lock (+ 2): this frame's chase view is already in the camera.
	RunService:BindToRenderStep("LaunchThrow", Enum.RenderPriority.Camera.Value + 3, function()
		local now = os.clock() - started -- real seconds since the click
		local t = Moves.clock(now) -- the moves' own second
		local state = plane.Parent and body.Parent and plane:GetAttribute("State")
		if not firedAt and now >= fireAt then firedAt = now; fire() end
		if state == "TAKEOFF" and not rolling then rolling = now end
		-- The server can drop a launch sent too soon after another action: ask once more, then give up.
		-- (both waits are longer on a slow connection: the answer itself takes a round trip)
		local ping = Players.LocalPlayer:GetNetworkPing()
		if state == "DESK" and firedAt and now - firedAt > 0.45 + 2 * ping and not asked then asked = true; fire() end
		if not state or state == "DESTROYED" or state == "LANDING" or (state == "DESK" and firedAt and now - firedAt > 1.2 + 4 * ping) then finish(); return end
		show(plane, true)
		local camera = workspace.CurrentCamera
		local flying = state == "FLYING"
		if flying and not flyingAt then flyingAt = now end
		local total = math.max((rolling or firedAt or fireAt) + takeoff - Moves.RELEASE_AT, 0.5)
		local hurry = flyingAt and now > Moves.RELEASE_AT and math.clamp((now - math.max(flyingAt, Moves.RELEASE_AT)) / 0.3, 0, 1) or 0
		local settled = scene.frame(t, { cf = body.CFrame, chase = camera.CFrame, fov = camera.FieldOfView, total = total, hurry = hurry }, now)
		if settled and (flying or now > Moves.RELEASE_AT + total + 1.5) then finish() end
	end)
end

-- getPlane() returns your plane model; view = the chase camera's numbers (ChaseCamera.VIEW); play = Audio.play.
function Throw.start(plane, view, play)
	getPlane, chaseView, Throw.play = plane, view, play
	task.spawn(function() pcall(plain); for _, piece in Throw.hangarPieces(nil) or {} do piece:Destroy() end end) -- (fetched before the first desk)
	task.spawn(function()
		while true do
			task.wait(ready and 0.5 or 0.1)
			local ok, problem = pcall(prepare)
			if not ok then warn("LaunchThrow: " .. tostring(problem)); task.wait(5) end
		end
	end)
end

return Throw
