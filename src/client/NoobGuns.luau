-- The Noob Blade's guns (docs/plan/BETA-TESTER-REWARD-PLAN.md; Alan's OK of the ten looks 2026-12-11): one per weapon,
-- each built with or on top of a real old Roblox tool ("We don't have to use the exact models just build with them or on
-- top of them"; no two weapons share one tool unchanged). The tools' shapes and pictures ship inside Roblox
-- (rbxasset://) or are Roblox's own uploads (the Hyperlaser), so nothing here is uploaded; the rest is plain bricks.
-- Drawn on each player's screen only, in place of the plane's guns (SkinShapes); they are never a hit or crash shape.
-- A kit is written in the gun's own frame: the hang point under the wing is the origin, front is -z, down is -y, studs
-- at the craft's uploaded length. Where each kit's middle and muzzle are: config/skin-shapes.json noob_blade.gun.
local TweenService = game:GetService("TweenService")
local NoobGuns = {}
local V, C, A = Vector3.new, CFrame.new, CFrame.Angles
local ALONG = A(0, math.pi / 2, 0) -- lays a cylinder (long along its own x) front to back
local FLIP = A(0, 0, math.pi) -- hangs a tool upside down

-- The real tools' handles, as read from the Creator Store models (Classic Brickbattle Weapons 17145671024, Hyperlaser
-- Gun 130226880 and 162707145): mesh, picture, the mesh's scale, the turn that points the tool forward (its Grip), colour.
local TOOLS = {
	launcher = { "rbxasset://fonts/rocketlauncher.mesh", "rbxasset://textures/rocketlaunchertex.png", 0.75, A(0, math.pi / 2, 0), "Dark stone grey", 0.4 },
	slingshot = { "rbxasset://fonts/slingshot.mesh", "rbxasset://textures/SlingshotTexture.png", 0.5, CFrame.identity, "Medium stone grey", 0 },
	paintball = { "rbxasset://fonts/PaintballGun.mesh", "rbxasset://textures/PaintballGunTex128.png", 1, A(-math.pi / 2, 0, 0), "Medium stone grey", 0 },
	trowel = { "rbxasset://fonts/trowel.mesh", "rbxasset://textures/TrowelTexture.png", 1, CFrame.identity, "Brick yellow", 0 },
	timebomb = { "rbxasset://fonts/timebomb.mesh", "rbxasset://textures/bombtex.png", 1, A(math.pi / 2, 0, 0), "Medium stone grey", 0 },
	laser = { "rbxassetid://130099641", "rbxassetid://130093033", 0.65, CFrame.identity, "Medium stone grey", 0 },
	redlaser = { "rbxassetid://130099641", "rbxassetid://161254231", 0.65, CFrame.identity, "Medium stone grey", 0 },
}

local CRAYON = 1 / 1.3 -- the Crayon's ball is 1 stud, its real hit size (Alan 2026-12-11; the first build's was 1.3)
local BALLS = { "Bright yellow", "Bright red", "Bright blue", "Bright green" }
local PLATES = { "Bright red", "Bright blue", "Bright green", "White", "Bright red" }

-- Each kit lists its pieces through `b`: brick / cylinder / ball (size, place, colour, see-through, neon) and
-- real (tool, place, how much of its real size, an extra turn). leaves (after a piece): that piece is the shot. It
-- goes when the gun fires and the next one slides in from that far off as the gun comes ready (NoobGuns.fired).
local KITS = {
	pellet = function(b) -- plain bricks: a grey gun with a clear tube of coloured balls under it
		b.brick(V(0.5, 0.4, 0.8), C(0, -0.3, 0), "Medium stone grey")
		b.cylinder(V(0.6, 0.24, 0.24), C(0, -0.3, -0.7) * ALONG, "Black")
		b.cylinder(V(1, 0.36, 0.36), C(0, -0.72, 0) * ALONG, "Institutional white", 0.85)
		for i, colour in BALLS do
			b.ball(0.24, C(0, -0.72, -0.36 + (i - 1) * 0.24), colour)
			if i == 1 then b.leaves(V(0, 0, 0.24)) end -- the front ball; the next rolls up
		end
		for _, z in { -0.52, 0.52 } do b.cylinder(V(0.06, 0.42, 0.42), C(0, -0.72, z) * ALONG, "Bright red") end
	end,
	popper = function(b) -- the Trowel, carrying tiny bricks
		b.brick(V(0.18, 0.54, 0.18), C(0, -0.27, 0.5), "Dark stone grey")
		b.real("trowel", C(0, -0.6, 0.1), 0.45, A(-math.pi / 2, 0, 0))
		for _, at in { { -0.1, -0.4, "Bright red" }, { 0.12, -0.56, "Bright yellow" }, { -0.02, -0.76, "Bright blue" }, { 0.1, -0.3, "Bright green" } } do
			b.brick(V(0.16, 0.16, 0.16), C(at[1], -0.59, at[2]), at[3])
		end
		b.brick(V(0.16, 0.16, 0.16), C(0, -0.43, -0.5), "White")
		b.leaves(V(0, 0, 0.3))
	end,
	staple = function(b) -- the red Hyperlaser
		b.brick(V(0.25, 0.15, 0.5), C(0, -0.07, 0), "Dark stone grey")
		b.real("redlaser", C(0, -0.6, 0), 0.667)
	end,
	thumbtack = function(b) -- the Slingshot, hung fork down
		b.brick(V(0.16, 0.2, 0.16), C(0, -0.1, 0), "Dark stone grey")
		b.real("slingshot", C(0, -0.75, 0), 0.65, FLIP)
	end,
	spitball = function(b) -- the Paintball Gun, its hopper against the wing
		b.real("paintball", C(0, -0.82, 0), 0.45)
	end,
	rubber = function(b) -- plain bricks: a yellow box feeding flat plates off a spindle, one half out of its slot
		b.brick(V(0.85, 0.26, 1), C(0, -0.22, 0), "Bright yellow")
		b.brick(V(0.68, 0.1, 0.03), C(0, -0.22, -0.505), "Black")
		b.brick(V(0.1, 0.55, 0.1), C(0, -0.6, 0.1), "Dark stone grey")
		for i, colour in PLATES do b.brick(V(0.5, 0.07, 0.5), C(0, -0.39 - (i - 1) * 0.085, 0.1), colour) end
		b.brick(V(0.5, 0.07, 0.5), C(0, -0.22, -0.62) * A(0, 0.5, 0), "Bright blue")
		b.leaves(V(0, 0, 0.5)) -- from inside the box
	end,
	paperclip = function(b) -- the blue Hyperlaser with a long barrel
		b.brick(V(0.25, 0.15, 0.5), C(0, -0.07, 0.2), "Dark stone grey")
		b.real("laser", C(0, -0.6, 0.2), 0.667)
		b.cylinder(V(1.1, 0.12, 0.12), C(0, -0.43, -1.05) * ALONG, "Black")
		b.ball(0.18, C(0, -0.43, -1.62), Color3.fromRGB(60, 160, 255), 0, true)
	end,
	crayon = function(b) -- the Superball in a brick socket: the ball is the shot
		b.brick(V(0.9, 0.16, 0.9) * CRAYON, C(0, -0.08 * CRAYON, 0), "Bright blue")
		b.cylinder(V(0.25, 0.85, 0.85) * CRAYON, C(0, -0.27 * CRAYON, 0) * A(0, 0, math.pi / 2), "Bright yellow")
		b.ball(1.3 * CRAYON, C(0, -0.9 * CRAYON, 0), "Bright red").Reflectance = 0.2
		b.leaves(V(0, 0.55 * CRAYON, 0)) -- down out of the collar
	end,
	eraser = function(b) -- two small launcher tubes with the Timebomb between them as a seeker eye
		b.brick(V(0.8, 0.26, 0.6), C(0, -0.13, 0), "Bright red")
		for _, x in { -0.2, 0.2 } do b.real("launcher", C(x, -0.38, -0.1), 0.36, FLIP) end
		b.real("timebomb", C(0, -0.74, 0.1), 0.28)
		b.ball(0.18, C(0, -0.74, -0.2), "Really red", 0, true)
	end,
	pencil = function(b) -- the Rocket Launcher, made fatter
		b.brick(V(0.3, 0.2, 0.6), C(0, -0.1, -0.2), "Dark stone grey")
		b.real("launcher", C(0, -0.42, -0.3), V(0.68, 1.15, 1.15), FLIP)
	end,
}

-- The pieces of `kit` at `scale` (the craft's size on this plane): a list of { part, cf, from }, cf from the hang
-- point; from (the shot piece only): where the next one slides in from, off its resting place, in the gun's frame.
function NoobGuns.build(kit, scale)
	local pieces = {}
	local function add(shape, size, cf, colour, transparency, neon)
		local part = Instance.new("Part")
		part.Shape, part.Size, part.Transparency = shape, size * scale, transparency or 0
		part.Material = if neon then Enum.Material.Neon else Enum.Material.Plastic
		if typeof(colour) == "Color3" then part.Color = colour else part.BrickColor = BrickColor.new(colour) end
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		table.insert(pieces, { part = part, cf = cf.Rotation + cf.Position * scale })
		return part
	end
	local b = {}
	function b.brick(...) return add(Enum.PartType.Block, ...) end
	function b.cylinder(...) return add(Enum.PartType.Cylinder, ...) end
	function b.ball(across, ...) return add(Enum.PartType.Ball, Vector3.one * across, ...) end
	function b.real(tool, cf, factor, turn)
		local mesh, picture, own, grip, colour, shine = table.unpack(TOOLS[tool])
		local part = add(Enum.PartType.Block, Vector3.one * 0.2, cf * (turn or CFrame.identity) * grip:Inverse(), colour)
		part.Reflectance = shine
		local drawn = Instance.new("SpecialMesh")
		drawn.MeshType, drawn.MeshId, drawn.TextureId = Enum.MeshType.FileMesh, mesh, picture
		drawn.Scale = (if typeof(factor) == "Vector3" then factor else Vector3.one * factor) * own * scale
		drawn.Parent = part
		return part
	end
	function b.leaves(from) pieces[#pieces].from = from * scale end
	if KITS[kit] then KITS[kit](b) end
	return pieces
end

-- The shot piece of slot's gun on `model` (SkinShapes, on a flying plane): held by `weld`; `start` is the weld's C0
-- where the next one slides in from.
local loaded = setmetatable({}, { __mode = "k" })
function NoobGuns.loaded(model, slot, part, weld, start)
	loaded[model] = loaded[model] or {}
	loaded[model][slot] = { part = part, weld = weld, rest = weld.C0, start = start }
end

-- Slot's gun on `model` fired (interval: the weapon's seconds between shots): its shot piece has gone with the shot,
-- and the next slides in as the gun comes ready. A gun held firing shows it only between shots.
function NoobGuns.fired(model, slot, interval)
	local piece = model and loaded[model] and loaded[model][slot]
	if not (piece and piece.part.Parent) then return end
	interval = interval or 0.2
	local now, slide = os.clock(), math.min(interval * 0.4, 0.3)
	piece.at = now
	piece.part.Transparency = 1
	task.delay(interval - slide, function()
		if piece.at ~= now or not piece.part.Parent then return end
		piece.weld.C0 = piece.start
		piece.part.Transparency = 0
		TweenService:Create(piece.weld, TweenInfo.new(slide, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { C0 = piece.rest }):Play()
	end)
end

return NoobGuns
