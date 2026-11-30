--!nocheck
-- Shared pieces for the town's rebuilt buildings (docs/plan/TOWN-REBUILD-PLAN.md). Not run alone: put it in front of
-- a building's script and run both in Studio (Edit), e.g. in Git Bash:
--   cat tools/art/town_kit.luau tools/art/clock_tower_parts.luau > %TEMP%/b.luau
--   python tools/studio_cli.py execute_luau '{"code":"%TEMP%/b.luau","datamodel_type":"Edit","studio_id":"..."}'
-- A building calls K.start(name, place), builds with the helpers (coordinates in its own frame: ground at y = 0,
-- door facing +Z), then returns K.finish(). Every piece is a plain part wearing one of the town's shared materials.
local K = {}

local MS = game:GetService("MaterialService")
K.ID = { -- assets/materials/*.upload.json (all Approved)
	card = "rbxassetid://134180236305773", normal = "rbxassetid://112473835063260", edge = "rbxassetid://126508990249036",
	metal = "rbxassetid://91284591249180", rough = "rbxassetid://87488713775060", clock = "rbxassetid://93448090798359",
	wood = "rbxassetid://94160362562233",
	-- the town's cardboard (2026-11-30, Alan's OK): tools/art/kraft_pictures.py, today's kraft speckle + its bumps,
	-- and the soft darker-edge shading K.shade puts on big side walls
	kraft = "rbxassetid://82035279914505", kraftNormal = "rbxassetid://109458590367756", shade = "rbxassetid://97979011377989",
	-- the town's other materials (2026-11-30, Alan's OK after a three-building trial): tools/art/material_pictures.py
	pages = "rbxassetid://114832764171818", pagesNormal = "rbxassetid://99282047508152",
	cloth = "rbxassetid://127577912108013", clothNormal = "rbxassetid://95623308418592",
	carton = "rbxassetid://82909803347787", cartonNormal = "rbxassetid://92398581844170",
	wax = "rbxassetid://92516842856415", waxNormal = "rbxassetid://107938402346234",
}
local function variant(name, base, tile, maps, pattern)
	local v = MS:FindFirstChild(name) or Instance.new("MaterialVariant")
	v.Name = name; v.BaseMaterial = base; v.StudsPerTile = tile
	v.MaterialPattern = pattern or Enum.MaterialPattern.Regular
	for k, f in pairs(maps) do v[k] = f end
	v.Parent = MS
end
-- Organic: Roblox varies the repeat so it can't be spotted on big walls
variant("FFP Cardboard", Enum.Material.Cardboard, 45, { ColorMap = K.ID.kraft, NormalMap = K.ID.kraftNormal }, Enum.MaterialPattern.Organic)
variant("FFP Cardboard Smooth", Enum.Material.Cardboard, 45, { ColorMap = K.ID.kraft, NormalMap = "" }, Enum.MaterialPattern.Organic)
variant("FFP Paper", Enum.Material.Fabric, 60, { ColorMap = K.ID.card, NormalMap = K.ID.normal })
variant("FFP Edge", Enum.Material.Cardboard, 10, { ColorMap = K.ID.edge })
variant("FFP Edge Thin", Enum.Material.Cardboard, 4.4, { ColorMap = K.ID.edge })
variant("FFP Metal", Enum.Material.Metal, 4, { MetalnessMap = K.ID.metal, RoughnessMap = K.ID.rough })
variant("FFP Wood", Enum.Material.Wood, 96, { ColorMap = K.ID.wood })
-- on SmoothPlastic, as the trial: book page edges, book cloth, printed carton, crayon wax (tools/art/town_materials.luau)
variant("FFP Pages", Enum.Material.SmoothPlastic, 32, { ColorMap = K.ID.pages, NormalMap = K.ID.pagesNormal })
variant("FFP Cloth", Enum.Material.SmoothPlastic, 64, { ColorMap = K.ID.cloth, NormalMap = K.ID.clothNormal })
variant("FFP Carton", Enum.Material.SmoothPlastic, 40, { ColorMap = K.ID.carton, NormalMap = K.ID.cartonNormal })
variant("FFP Wax", Enum.Material.SmoothPlastic, 30, { ColorMap = K.ID.wax, NormalMap = K.ID.waxNormal })
local KIND = {
	card = { Enum.Material.Cardboard, "FFP Cardboard" }, smooth = { Enum.Material.Cardboard, "FFP Cardboard Smooth" },
	paper = { Enum.Material.Fabric, "FFP Paper" }, edge = { Enum.Material.Cardboard, "FFP Edge" },
	thin = { Enum.Material.Cardboard, "FFP Edge Thin" }, metal = { Enum.Material.Metal, "FFP Metal" },
	wood = { Enum.Material.Wood, "FFP Wood" },
	steel = { Enum.Material.Metal, "" }, -- Roblox's own metal: reads as metal in the classroom light (binder rings)
}

-- Colours already matched on screen in town (clock tower, notebook, abacus, brick water tower, 2026-11-30). Start a
-- building with these; one same-camera shot old vs new then tells if its own pictures need a nudge (scale per channel,
-- lessons.md). Toy-brick blue, yellow and green are the brick water tower's (the first set read 30-45% too dark).
K.C = {
	card = Color3.fromRGB(211, 160, 104), cream = Color3.fromRGB(205, 185, 143), glass = Color3.fromRGB(5, 52, 133),
	red = Color3.fromRGB(144, 10, 8), blue = Color3.fromRGB(8, 84, 162), yellow = Color3.fromRGB(227, 209, 24),
	green = Color3.fromRGB(21, 136, 42), ink = Color3.fromRGB(28, 24, 20),
}

K.Cyl, K.Ball = Enum.PartType.Cylinder, Enum.PartType.Ball
K.UP = CFrame.Angles(0, 0, math.pi / 2) -- a cylinder's axis X -> Y
K.OUT = CFrame.Angles(0, -math.pi / 2, 0) -- a cylinder's axis X -> +Z (a disc on a wall facing out)
-- wall frames: +Z looks out of the wall
function K.front(x, y, z) return CFrame.new(x, y, z) end
function K.back(x, y, z) return CFrame.new(x, y, z) * CFrame.Angles(0, math.pi, 0) end
function K.right(x, y, z) return CFrame.new(x, y, z) * CFrame.Angles(0, math.pi / 2, 0) end
function K.left(x, y, z) return CFrame.new(x, y, z) * CFrame.Angles(0, -math.pi / 2, 0) end

function K.start(name, place)
	K.PLACE = place
	local holder = workspace:FindFirstChild("PilotCompare") or Instance.new("Model")
	holder.Name = "PilotCompare"; holder.Parent = workspace
	local old = holder:FindFirstChild(name); if old then old:Destroy() end
	K.root = Instance.new("Model"); K.root.Name = name
	K.holder = holder
	return K.root
end
-- soft shading: the shared darker-edge picture on the side walls of every upright box (cardboard, the town's other
-- materials, toy plastic) with a face of at
-- least 8 x 8 studs (darkest at the foot, then the top; never on roofs). Also run on rebuilt buildings already in town.
local SHADED = { ["FFP Cardboard"] = true, ["FFP Cardboard Smooth"] = true, ["FFP Pages"] = true, ["FFP Cloth"] = true,
	["FFP Carton"] = true, ["FFP Wax"] = true }
function K.shadePart(p)
	local n = 0
	if p.ClassName == "Part" and p.Shape == Enum.PartType.Block and p.CFrame.UpVector.Y > 0.99
		and (SHADED[p.MaterialVariant] or p.Material == Enum.Material.Plastic) and p.Size.Y >= 8
		and not p:FindFirstChild("Shade") then
		for _, f in ipairs({ { Enum.NormalId.Front, p.Size.X }, { Enum.NormalId.Back, p.Size.X }, { Enum.NormalId.Left, p.Size.Z }, { Enum.NormalId.Right, p.Size.Z } }) do
			if f[2] >= 8 then
				local d = Instance.new("Decal"); d.Name = "Shade"; d.Texture = K.ID.shade; d.Face = f[1]; d.Parent = p; n += 1
			end
		end
	end
	return n
end
function K.shade(root)
	local n = 0
	for _, p in ipairs(root:GetDescendants()) do n += K.shadePart(p) end
	return n
end
function K.finish()
	K.shade(K.root)
	K.root.Parent = K.holder
	local n = 0
	for _, p in ipairs(K.root:GetDescendants()) do if p:IsA("BasePart") then n += 1 end end
	return K.root.Name .. " parts: " .. n
end
function K.module(name) local m = Instance.new("Model"); m.Name = name; m.Parent = K.root; return m end

function K.part(parent, name, size, cf, color, kind, shape, class)
	local p = Instance.new(class or "Part")
	p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = K.PLACE * cf; p.Color = color
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	local k = KIND[kind]
	if k then p.Material = k[1]; p.MaterialVariant = k[2] else p.Material = Enum.Material.SmoothPlastic end
	p.Parent = parent
	return p
end
-- an upright box from its extents
function K.box(m, name, x0, x1, y0, y1, z0, z1, color, kind)
	return K.part(m, name, Vector3.new(x1 - x0, y1 - y0, z1 - z0), CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), color, kind)
end

-- a window on a wall: cream frame standing `proud` out, glass pane on its face (wall frame cf = window centre)
function K.window(m, cf, w, h, frameColor, glassColor, border, proud)
	border, proud = border or 2.2, proud or 1.6
	K.part(m, "Frame", Vector3.new(w, h, proud), cf * CFrame.new(0, 0, proud / 2), frameColor)
	local g = K.part(m, "Pane", Vector3.new(w - 2 * border, h - 2 * border, 0.3), cf * CFrame.new(0, 0, proud + 0.1), glassColor)
	g.Reflectance = 0.12
	return g
end

-- a toy brick standing on y0 with 2 x 2 studs (or `studs` columns x 1 row along X) on its top
function K.brick(m, x, y0, z, w, h, d, color, columns, rows)
	K.part(m, "Brick", Vector3.new(w, h, d), CFrame.new(x, y0 + h / 2, z), color)
	columns, rows = columns or 2, rows or 2
	local s = math.min(w / columns, d / rows) * 0.62
	for i = 1, columns do for j = 1, rows do
		local sx, sz = x - w / 2 + (i - 0.5) * w / columns, z - d / 2 + (j - 0.5) * d / rows
		K.part(m, "Stud", Vector3.new(s * 0.5, s, s), CFrame.new(sx, y0 + h + s * 0.25, sz) * K.UP, color, nil, K.Cyl) -- half as tall as wide, as today's
	end end
end

-- a cardboard ledge band round a box (x0..x1, z0..z1) with the corrugated cut edge showing in a strip on its sides
function K.ledge(m, x0, x1, y0, y1, z0, z1, cardColor, strip, stripY)
	K.box(m, "Ledge", x0, x1, y0, y1, z0, z1, cardColor, "smooth")
	strip, stripY = strip or 4, stripY or (y0 + y1) / 2 + 1
	local t = 0.2
	K.box(m, "Corrugated", x0, x1, stripY - strip / 2, stripY + strip / 2, z1, z1 + t, Color3.new(1, 1, 1), "thin")
	K.box(m, "Corrugated", x0, x1, stripY - strip / 2, stripY + strip / 2, z0 - t, z0, Color3.new(1, 1, 1), "thin")
	K.box(m, "Corrugated", x1, x1 + t, stripY - strip / 2, stripY + strip / 2, z0, z1, Color3.new(1, 1, 1), "thin")
	K.box(m, "Corrugated", x0 - t, x0, stripY - strip / 2, stripY + strip / 2, z0, z1, Color3.new(1, 1, 1), "thin")
end

-- two overlapping tape squares on each face beside every vertical corner of a box (x0..x1, z0..z1), at height y
function K.tape(m, x0, x1, z0, z1, y, color)
	for i, s in ipairs({ 9, 6.5 }) do
		local inset, dy, t = (i == 1) and (s / 2 + 0.8) or (s / 2 + 0.3), (i == 1) and 0 or 2.8, 0.3 + (i - 1) * 0.1
		for _, x in ipairs({ x0, x1 }) do
			local sx = x == x1 and 1 or -1
			for _, z in ipairs({ z0, z1 }) do
				local sz = z == z1 and 1 or -1
				K.part(m, "Tape", Vector3.new(t, s, s), CFrame.new(x + sx * t / 2, y + dy, z - sz * inset), color)
				K.part(m, "Tape", Vector3.new(s, s, t), CFrame.new(x - sx * inset, y + dy, z + sz * t / 2), color)
			end
		end
	end
end

-- a clock on a wall (wall frame cf = clock centre): rim, cream face with the shared tick sticker, two hands fixed at
-- `hour`:`minute` (named so the bell tower's turning code leaves them alone)
function K.clock(m, cf, d, rimColor, faceColor, handColor, hour, minute)
	K.part(m, "ClockRim", Vector3.new(1.4, d, d), cf * CFrame.new(0, 0, 0.7) * K.OUT, rimColor, "smooth", K.Cyl)
	local face = K.part(m, "ClockFace", Vector3.new(1.8, d * 0.9, d * 0.9), cf * CFrame.new(0, 0, 0.9) * K.OUT, faceColor, nil, K.Cyl)
	local sticker = Instance.new("Decal"); sticker.Texture = K.ID.clock; sticker.Face = Enum.NormalId.Right; sticker.Parent = face
	local r = d * 0.45
	for _, h in ipairs({ { "HourHand", r * 0.55, d * 0.06, ((hour % 12) + minute / 60) / 12, 2.0 }, { "MinuteHand", r * 0.82, d * 0.04, minute / 60, 2.2 } }) do
		local a = h[4] * math.pi * 2
		K.part(m, h[1], Vector3.new(h[3], h[2], 0.3), cf * CFrame.new(0, 0, h[5]) * CFrame.Angles(0, 0, -a) * CFrame.new(0, h[2] / 2 - 1.2, 0), handColor)
	end
end

-- a pyramid roof: tiny flat top, 4 wedges, 4 corner wedges (WedgePart is high at +Z; CornerWedgePart's peak is its
-- (+X, -Z) top corner). Square base of half-width hw centred at (x, z), from y0 up to y1.
function K.pyramid(m, x, z, hw, y0, y1, color, kind)
	local top, h = 0.6, y1 - y0
	local yc, d = y0 + h / 2, hw - top
	K.part(m, "RoofCore", Vector3.new(2 * top, h, 2 * top), CFrame.new(x, yc, z), color, kind)
	for k = 0, 3 do
		local rot = CFrame.new(x, 0, z) * CFrame.Angles(0, k * math.pi / 2, 0)
		K.part(m, "RoofSlope", Vector3.new(2 * top, h, d), rot * CFrame.new(top + d / 2, yc, 0) * CFrame.Angles(0, -math.pi / 2, 0), color, kind, nil, "WedgePart")
		K.part(m, "RoofSlope", Vector3.new(d, h, d), rot * CFrame.new(top + d / 2, yc, top + d / 2) * CFrame.Angles(0, math.pi / 2, 0), color, kind, nil, "CornerWedgePart")
	end
end

-- a sharpened six-sided pencil point standing on baseCF (its centre; the point goes up +Y, corners at the frame's +-Z,
-- as a 3-box hexagon body): each face a triangle of two thin wedges, the lead a hair proud over the top leadHeight
function K.pencilTip(m, baseCF, radius, height, woodColor, leadColor, leadHeight)
	local function tri(a, b, c, col) -- a flat triangle a-b-c (in baseCF) from two wedges
		local ab, ac, bc = b - a, c - a, c - b
		if ab:Dot(ab) > ac:Dot(ac) and ab:Dot(ab) > bc:Dot(bc) then a, c = c, a elseif ac:Dot(ac) > bc:Dot(bc) then a, b = b, a end
		ab, ac, bc = b - a, c - a, c - b
		local right = ac:Cross(ab).Unit
		local up = bc:Cross(right).Unit
		local back = bc.Unit
		local h = math.abs(ab:Dot(up))
		K.part(m, "Tip", Vector3.new(0.2, h, math.abs(ab:Dot(back))), baseCF * CFrame.fromMatrix((a + b) / 2, right, up, back), col, nil, nil, "WedgePart")
		K.part(m, "Tip", Vector3.new(0.2, h, math.abs(ac:Dot(back))), baseCF * CFrame.fromMatrix((a + c) / 2, -right, up, -back), col, nil, nil, "WedgePart")
	end
	-- the wood point stops a hair under the lead's, so the lead covers it right to the top
	for _, c in ipairs({ { 0, radius, woodColor, height - 0.15 }, { height - leadHeight, radius * leadHeight / height + 0.25, leadColor, height } }) do
		local y, r, apex = c[1], c[2], Vector3.new(0, c[4], 0)
		for i = 0, 5 do
			local a0, a1 = math.pi / 2 + i * math.pi / 3, math.pi / 2 + (i + 1) * math.pi / 3
			tri(Vector3.new(r * math.cos(a0), y, r * math.sin(a0)), Vector3.new(r * math.cos(a1), y, r * math.sin(a1)), apex, c[3])
		end
	end
end
