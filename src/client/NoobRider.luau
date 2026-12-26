-- The Noob Blade's rider (docs/plan/BETA-TESTER-REWARD-PLAN.md; Alan 2026-12-10): the classic blocky noob, six plain
-- parts and the old face, drawn on each player's screen only. Flying, he hangs on for dear life: face down along the
-- handle, arms round it, the whole of him streaming and flapping behind. When an enemy's shot passes close to his craft he pulls himself up, turns
-- to sit facing backwards and waves at the chaser; HOLD seconds after the last such shot he flips back. The hangar's
-- pictures go back and forth between the two. He is never a hit or crash shape and changes nothing about the plane.
-- Everything here is in the craft's own frame (config/skin-shapes.json: studs at its uploaded length, nose to -z, up +y),
-- scaled with the craft on the plane.
local Rider = {}
local InView = require(game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper").Shared.InView)
local worn = {} -- plane model -> its rider

local U = 0.45 -- one of his studs (he is 2 wide, about 5 tall), at the craft's uploaded length: between the Blender
-- stand-in (0.35) and the pose sheet's chaser view (0.49, his body against the wingspan)
local NEAR_SHOT = 12 -- studs: a shot passing this close counts as shot at (the camera's near-miss distance, CombatEffects)
local HOLD = 3 -- seconds he keeps waving after the last close shot (Claude's number)
local UP, DOWN = 0.9, 0.75 -- seconds to get up and turn; to drop back (each eased in and out)
local SHOW = 3.2 -- seconds in each pose in the hangar's pictures
local YELLOW, BLUE, GREEN = Color3.fromRGB(245, 205, 48), Color3.fromRGB(13, 105, 172), Color3.fromRGB(164, 189, 71)
local rad, A = math.rad, CFrame.Angles

-- Hanging on (Alan 2026-12-11: "his whole body move ... barely holding on", not kicking legs, which read as swimming):
-- his hands and shoulders stay put on the handle and the rest of him streams out behind like a flag: the body swings up
-- and down about the shoulders, the legs follow a beat late, the whole of him fishtails a little, his head stays level.
local HANG = {
	shoulders = Vector3.new(0, 0.62, 2.2), -- over the front of the grip (y up, z back along the handle)
	lift = rad(22), -- the wind holds his legs this far above level
	swing = { rad(12), 10.5, rad(4), 17.3 }, -- up and down: a big slow beat (about 1.7 a second) and a small quicker one
	legs = { rad(15), 1.3, rad(4), 8.2 }, -- the legs' own bend, this far behind the body's beat; and a small scissor
	sway = { rad(6), 6.6 }, -- side to side
	head = rad(72), -- chin up: he looks where he is going
	arm = { rad(10), rad(14) }, -- arms straight down from the shoulders, hands pressed in on the handle's sides
	spread = rad(12), -- legs apart
}
-- Sitting and waving. The body: where his middle is, lean and turn. Limbs: turns at the shoulder or hip in his own
-- frame (arms and legs hang down at rest; his left is -x).
local SIT = {
	y = 0.83, z = 2.72, pitch = rad(9), yaw = rad(180), -- astride the grip, facing back, leaning back a little
	head = A(rad(-6), 0, rad(7)),
	armL = A(0, 0, rad(-160)), armR = A(rad(38), 0, rad(-14)), -- his left up to wave, his right on the handle
	legL = A(rad(42), 0, rad(-40)), legR = A(rad(42), 0, rad(40)), -- knees out round the handle
}

local function ease(x) x = math.clamp(x, 0, 1); return x * x * x * (x * (6 * x - 15) + 10) end -- (no jolt at either end)

-- Every part's place for a blend (0 hanging on .. 1 sitting and waving) at time t.
local function places(b, t)
	local go, rise, turn = ease(b), ease(b / 0.6), ease((b - 0.22) / 0.78) -- up first, then round, the two overlapping
	local wind = (1 - go) ^ 2 -- the flapping dies away as he gets a seat
	local sw, lg, sy = HANG.swing, HANG.legs, HANG.sway
	local swing = (sw[1] * math.sin(t * sw[2]) + sw[3] * math.sin(t * sw[4] + 1)) * wind
	local trail = (lg[1] * math.sin(t * sw[2] - lg[2]) + sw[3] * math.sin(t * sw[4] + 1 - lg[2])) * wind
	local scissor = lg[3] * math.sin(t * lg[4]) * wind
	local sway = sy[1] * math.sin(t * sy[2]) * wind
	-- the body: from streaming off his shoulders to sitting, his middle carried over in an arc
	local hangPitch = rad(-90) - HANG.lift - swing
	local hangMiddle = HANG.shoulders + (A(0, sway, 0) * A(hangPitch, 0, 0)):VectorToWorldSpace(Vector3.new(0, -0.5 * U, 0))
	local middle = hangMiddle:Lerp(Vector3.new(0, SIT.y, SIT.z), go) + Vector3.new(0, 0.28 * math.sin(math.pi * go), 0)
	local pitch = hangPitch + (SIT.pitch - hangPitch) * rise + rad(7) * math.sin(math.pi * math.clamp((b - 0.6) / 0.4, 0, 1)) -- rocks back as he lands
	local torso = CFrame.new(middle) * A(0, sway + (SIT.yaw - sway) * turn, 0) * A(pitch, 0, 0)
	local wave = go * rad(19) * math.sin(t * 13) -- about two waves a second
	local function arm(side, sit, extra) -- hanging: fixed to the handle whatever his body does; sitting: on his shoulder
		local held = CFrame.new(HANG.shoulders + Vector3.new(side * 1.5 * U, 0, 0)) * A(HANG.arm[1], 0, -side * HANG.arm[2])
		return held:Lerp(torso * CFrame.new(side * 1.5 * U, 0.5 * U, 0) * sit * extra, go) * CFrame.new(0, -0.5 * U, 0)
	end
	local function leg(side, sit)
		local flying = A(-trail - side * scissor, 0, side * HANG.spread)
		return torso * CFrame.new(side * 0.5 * U, -U, 0) * flying:Lerp(sit, go) * CFrame.new(0, -U, 0)
	end
	return {
		torso = torso,
		head = torso * CFrame.new(0, U, 0) * A(HANG.head + 0.6 * swing, 0, 0):Lerp(SIT.head * A(0, 0, rad(5) * math.sin(t * 13)), go) * CFrame.new(0, 0.62 * U, 0),
		armL = arm(-1, SIT.armL, A(0, 0, wave)), armR = arm(1, SIT.armR, CFrame.identity),
		legL = leg(-1, SIT.legL), legR = leg(1, SIT.legR),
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
		if model:GetAttribute("Still") then continue end
		local dt = math.clamp(now - (w.last or now), 0, 0.1)
		w.last = now
		local want
		if w.preview then
			local view = model:FindFirstAncestorWhichIsA("ViewportFrame")
			if view and not view.Visible then continue end
			want = (clock - w.born) % (SHOW * 2) > SHOW and 1 or 0
		else
			if (w.piece.Position - eye).Magnitude > near or not InView.sees(w.piece.Position, 40) then continue end
			want = clock - w.shotAt < HOLD and 1 or 0
		end
		w.blend = if want > w.blend then math.min(1, w.blend + dt / UP) else math.max(0, w.blend - dt / DOWN)
		show(w, w.blend, clock)
	end
end

Rider.show = show -- (for looking at a pose in Studio's Edit: show(rider, blend, time))
return Rider
