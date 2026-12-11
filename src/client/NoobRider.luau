-- The Noob Blade's rider (docs/plan/BETA-TESTER-REWARD-PLAN.md; Alan 2026-12-10): the classic blocky noob, six plain
-- parts and the old face, drawn on each player's screen only. Flying, he hangs on for dear life: face down along the
-- handle, arms round it, legs flapping behind. When an enemy's shot passes close to his craft he pulls himself up, turns
-- to sit facing backwards and waves at the chaser; HOLD seconds after the last such shot he flips back. The hangar's
-- pictures go back and forth between the two. He is never a hit or crash shape and changes nothing about the plane.
-- Everything here is in the craft's own frame (config/skin-shapes.json: studs at its uploaded length, nose to -z, up +y),
-- scaled with the craft on the plane.
local Rider = {}
local worn = {} -- plane model -> its rider

local U = 0.45 -- one of his studs (he is 2 wide, about 5 tall), at the craft's uploaded length: between the Blender
-- stand-in (0.35) and the pose sheet's chaser view (0.49, his body against the wingspan)
local NEAR_SHOT = 12 -- studs: a shot passing this close counts as shot at (the camera's near-miss distance, CombatEffects)
local HOLD = 3 -- seconds he keeps waving after the last close shot (Claude's number)
local UP, DOWN = 0.6, 0.45 -- seconds to get up and turn; to drop back
local SHOW = 3.2 -- seconds in each pose in the hangar's pictures
local YELLOW, BLUE, GREEN = Color3.fromRGB(245, 205, 48), Color3.fromRGB(13, 105, 172), Color3.fromRGB(164, 189, 71)
local rad, A = math.rad, CFrame.Angles

-- Two poses. The body: where his middle is (y up, z back along the handle), nose-down tilt and turn. Limbs: turns at
-- the shoulder or hip in his own frame (arms and legs hang down at rest; his left is -x).
local HANG = {
	y = 0.62, z = 2.55, pitch = rad(-97), yaw = 0, -- chest down on the grip, head to the nose
	head = A(rad(58), 0, 0), -- chin up: he looks where he is going
	armL = A(rad(62), 0, rad(-34)), armR = A(rad(62), 0, rad(34)), -- wrapped down round the handle
	legL = A(rad(-24), 0, rad(-17)), legR = A(rad(-24), 0, rad(17)), -- legs flying up behind him in the wind
}
local SIT = {
	y = 0.83, z = 2.72, pitch = rad(9), yaw = rad(180), -- astride the grip, facing back, leaning back a little
	head = A(rad(-6), 0, rad(7)),
	armL = A(0, 0, rad(-160)), armR = A(rad(38), 0, rad(-14)), -- his left up to wave, his right on the handle
	legL = A(rad(42), 0, rad(-40)), legR = A(rad(42), 0, rad(40)), -- knees out round the handle
}

local function ease(x) x = math.clamp(x, 0, 1); return x * x * (3 - 2 * x) end

-- Every part's place for a blend (0 hanging on .. 1 sitting and waving) at time t.
local function places(b, t)
	local rise, turn = ease(b / 0.6), ease((b - 0.3) / 0.7) -- up first, then round
	local hang, sit = 1 - b, b
	local pitch = HANG.pitch + (SIT.pitch - HANG.pitch) * rise + hang * rad(2.5) * math.sin(t * 31)
	local yaw = HANG.yaw + (SIT.yaw - HANG.yaw) * turn
	local y = HANG.y + (SIT.y - HANG.y) * rise + 0.3 * math.sin(math.pi * b) -- a hop as he swings round
	local z = HANG.z + (SIT.z - HANG.z) * ease(b)
	local torso = CFrame.new(0, y, z) * A(0, yaw, 0) * A(pitch, 0, hang * rad(3) * math.sin(t * 23))
	local function joint(name) return HANG[name]:Lerp(SIT[name], ease(b)) end
	local flap = hang * rad(13) * math.sin(t * 42) -- legs in the wind
	local wave = sit * rad(19) * math.sin(t * 13) -- about two waves a second
	return {
		torso = torso,
		head = torso * CFrame.new(0, U, 0) * joint("head") * A(0, 0, sit * rad(5) * math.sin(t * 13)) * CFrame.new(0, 0.62 * U, 0),
		armL = torso * CFrame.new(-1.5 * U, 0.5 * U, 0) * joint("armL") * A(0, 0, wave) * CFrame.new(0, -0.5 * U, 0),
		armR = torso * CFrame.new(1.5 * U, 0.5 * U, 0) * joint("armR") * CFrame.new(0, -0.5 * U, 0),
		legL = torso * CFrame.new(-0.5 * U, -U, 0) * joint("legL") * A(flap, 0, 0) * CFrame.new(0, -U, 0),
		legR = torso * CFrame.new(0.5 * U, -U, 0) * joint("legR") * A(-flap, 0, 0) * CFrame.new(0, -U, 0),
	}
end

local SIZES = { torso = Vector3.new(2, 2, 1), head = Vector3.new(2, 1, 1), armL = Vector3.new(1, 2, 1), armR = Vector3.new(1, 2, 1),
	legL = Vector3.new(1, 2, 1), legR = Vector3.new(1, 2, 1) }
local COLOURS = { torso = BLUE, head = YELLOW, armL = YELLOW, armR = YELLOW, legL = GREEN, legR = GREEN }

local function show(w, b, t)
	for name, cf in places(b, t) do
		local at = w.origin * (cf.Rotation + cf.Position * w.scale)
		local part = w.parts[name]
		if w.welds[name] then w.welds[name].C0 = at else part.CFrame = w.piece.CFrame * at end
	end
end

-- Put him on `piece` (the craft's drawn part) of `model`; centre: the middle of that piece's box in the craft's frame.
function Rider.wear(model, piece, centre, preview)
	Rider.clear(model)
	local scale = piece.Size.Z / 8.4
	local w = { model = model, piece = piece, scale = scale, origin = CFrame.new(-centre * scale), preview = preview, parts = {}, welds = {},
		blend = 0, shotAt = -math.huge, born = os.clock() }
	for name, size in SIZES do
		local part = Instance.new("Part")
		part.Name, part.Size, part.Color, part.Material = "Skin-rider-" .. name, size * U * scale, COLOURS[name], Enum.Material.SmoothPlastic
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		part.Anchored, part.Massless, part.CanCollide, part.CanQuery, part.CanTouch = preview, true, false, false, false
		part:SetAttribute("SkinPiece", true) -- (SkinShapes.clear takes these away with the craft)
		if name == "head" then
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType, mesh.Scale, mesh.Parent = Enum.MeshType.Head, Vector3.one * 1.25, part
			local face = Instance.new("Decal")
			face.Name, face.Face, face.Texture, face.Parent = "face", Enum.NormalId.Front, "rbxasset://textures/face.png", part
		end
		part.Parent = piece.Parent
		if not preview then
			local weld = Instance.new("Weld")
			weld.Part0, weld.Part1, weld.Parent = piece, part, part
			w.welds[name] = weld
		end
		w.parts[name] = part
	end
	worn[model] = w
	show(w, 0, 0)
	return w
end

function Rider.clear(model)
	local w = worn[model]
	if not w then return end
	worn[model] = nil
	for _, part in w.parts do part:Destroy() end
end

-- A drawn shot moved from a to b this frame (CombatEffects): any rider it passes close to, not its shooter's own and not a
-- team-mate's, has been shot at.
function Rider.passing(shooter, a, b)
	if not next(worn) then return end
	local step = b - a
	local length = step.Magnitude
	for model, w in worn do
		if w.preview or model == shooter or not w.piece.Parent then continue end
		local team = model:GetAttribute("Team") or ""
		if team ~= "" and shooter and shooter:GetAttribute("Team") == team then continue end
		local rel = w.piece.Position - a
		local along = length > 0 and math.clamp(rel:Dot(step) / length, 0, length) or 0
		if (rel - (length > 0 and step / length * along or Vector3.zero)).Magnitude < NEAR_SHOT then w.shotAt = os.clock() end
	end
end

function Rider.step(now, eye, near)
	local clock = os.clock()
	for model, w in worn do
		if not (model.Parent and w.piece.Parent) then Rider.clear(model); continue end
		local dt = math.clamp(now - (w.last or now), 0, 0.1)
		w.last = now
		local want
		if w.preview then
			local view = model:FindFirstAncestorWhichIsA("ViewportFrame")
			if view and not view.Visible then continue end
			want = (clock - w.born) % (SHOW * 2) > SHOW and 1 or 0
		else
			if (w.piece.Position - eye).Magnitude > near then continue end
			want = clock - w.shotAt < HOLD and 1 or 0
		end
		w.blend = if want > w.blend then math.min(1, w.blend + dt / UP) else math.max(0, w.blend - dt / DOWN)
		show(w, w.blend, clock)
	end
end

Rider.show = show -- (for looking at a pose in Studio's Edit: show(rider, blend, time))
return Rider
