--!nocheck
-- Parts-rebuild pilot (2026-11-29): the bell tower from plain Roblox parts + the shared materials in
-- assets/materials/ (MaterialVariants), instead of 44 meshes with their own painted pictures (166 files -> 4 own
-- + 5 shared). Paste into Studio's command bar (Edit). Builds Workspace.PilotCompare.NewBellTower at ORIGIN.
-- Sizes come from today's in-game tower (piece bounds + ray profile); colours from its colour maps.
-- Reuses three of today's shapes (arch quarter x4, bell, roof tip) from Workspace.Arena.CityToys.
local ORIGIN = Vector3.new(3260, 0, 0)

local MS = game:GetService("MaterialService")
local ID = { -- assets/materials/*.upload.json (all Approved 2026-11-29)
	color = "rbxassetid://134180236305773", normal = "rbxassetid://112473835063260",
	edge = "rbxassetid://126508990249036", metal = "rbxassetid://91284591249180", rough = "rbxassetid://87488713775060",
	clock = "rbxassetid://93448090798359",
}
local function variant(name, base, studsPerTile, maps)
	local v = MS:FindFirstChild(name) or Instance.new("MaterialVariant")
	v.Name = name; v.BaseMaterial = base; v.StudsPerTile = studsPerTile
	for k, f in pairs(maps) do v[k] = f end
	v.Parent = MS
end
-- the town's cardboard since 2026-11-30 (as tools/art/town_kit.luau)
variant("FFP Cardboard", Enum.Material.Cardboard, 45, { ColorMap = "rbxassetid://82035279914505", NormalMap = "rbxassetid://109458590367756", MaterialPattern = Enum.MaterialPattern.Organic })
variant("FFP Paper", Enum.Material.Fabric, 60, { ColorMap = ID.color, NormalMap = ID.normal }) -- same crinkle, bigger
variant("FFP Edge", Enum.Material.Cardboard, 10, { ColorMap = ID.edge })
variant("FFP Metal", Enum.Material.Metal, 4, { MetalnessMap = ID.metal, RoughnessMap = ID.rough })

-- Colours sampled from today's colour maps; the grain map averages 0.8, so tints are divided by 0.8.
local RED, BLUE, GREEN = Color3.fromRGB(220, 30, 28), Color3.fromRGB(12, 104, 202), Color3.fromRGB(18, 141, 64)
local YELLOW, GOLD = Color3.fromRGB(240, 172, 16), Color3.fromRGB(250, 201, 62)
local CARD, ROOF = Color3.fromRGB(239, 181, 115), Color3.fromRGB(22, 86, 177) -- roof: its map colour (judged in town)
local TAPE, JOINT = Color3.fromRGB(226, 200, 163), Color3.fromRGB(196, 130, 10) -- soft joint: a dark one reads dotted far off
local Cyl = Enum.PartType.Cylinder
local UP = CFrame.Angles(0, 0, math.pi / 2) -- cylinder axis X -> Y

local holder = workspace:FindFirstChild("PilotCompare") or Instance.new("Model")
holder.Name = "PilotCompare"; holder.Parent = workspace
local old = holder:FindFirstChild("NewBellTower"); if old then old:Destroy() end
local root = Instance.new("Model"); root.Name = "NewBellTower"

local function part(parent, name, size, cf, color, kind, shape, class)
	local p = Instance.new(class or "Part")
	p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = CFrame.new(ORIGIN) * cf; p.Color = color
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	if kind == "card" then p.Material = Enum.Material.Cardboard; p.MaterialVariant = "FFP Cardboard"
	elseif kind == "paper" then p.Material = Enum.Material.Fabric; p.MaterialVariant = "FFP Paper"
	elseif kind == "edge" then p.Material = Enum.Material.Cardboard; p.MaterialVariant = "FFP Edge"
	elseif kind == "metal" then p.Material = Enum.Material.Metal; p.MaterialVariant = "FFP Metal"
	else p.Material = Enum.Material.SmoothPlastic end
	p.Parent = parent
	return p
end
local function module(name) local m = Instance.new("Model"); m.Name = name; m.Parent = root; return m end
local function reuse(m, pieceName, name, kind, color) -- one of today's shapes, wearing a shared material
	local src = workspace.Arena.CityToys:FindFirstChild(pieceName)
	local p = src:Clone(); p:ClearAllChildren(); p.Name = name; p.Color = color
	if kind == "card" then p.Material = Enum.Material.Cardboard; p.MaterialVariant = "FFP Cardboard"
	elseif kind == "metal" then p.Material = Enum.Material.Metal; p.MaterialVariant = "FFP Metal"
	else p.Material = Enum.Material.SmoothPlastic end
	p.Parent = m
	return p, src.CFrame -- today's tower stands at the world origin
end
-- two overlapping tape squares on each face beside every vertical corner of a box of half-width hw
local function tape(m, hw, y)
	for _, sx in ipairs({ 1, -1 }) do for _, sz in ipairs({ 1, -1 }) do
		for i, s in ipairs({ 15, 10.8 }) do
			local inset, dy, t = (i == 1) and (s / 2 + 1.2) or (s / 2 + 0.4), (i == 1) and 0 or 4.5, 0.4 + (i - 1) * 0.1
			part(m, "Tape", Vector3.new(t, s, s), CFrame.new(sx * (hw + t / 2), y + dy, sz * (hw - inset)), TAPE)
			part(m, "Tape", Vector3.new(s, s, t), CFrame.new(sx * (hw - inset), y + dy, sz * (hw + t / 2)), TAPE)
		end
	end end
end
-- a brick band round a square: blue bricks (studsPerBrick studs each, small gaps), red corner bricks, studs on top
local function band(m, hw, depth, y0, runH, corner, cornerH, runStud, runGap, cornerStud, studsPerBrick)
	for k = 0, 3 do
		local rot = CFrame.Angles(0, k * math.pi / 2, 0)
		local len = 2 * hw - 2 * corner
		local n = math.floor(len / runGap)
		local bricks = math.max(1, math.floor(n / studsPerBrick))
		local bl = len / bricks
		for b = 1, bricks do
			part(m, "Run", Vector3.new(bl - 0.5, runH, depth), rot * CFrame.new(-len / 2 + (b - 0.5) * bl, y0 + runH / 2, hw - depth / 2), BLUE)
		end
		for i = 1, n do
			local x = -len / 2 + (i - 0.5) * len / n
			part(m, "Stud", Vector3.new(runStud * 0.4, runStud, runStud), rot * CFrame.new(x, y0 + runH + runStud * 0.15, hw - depth / 2) * UP, BLUE, nil, Cyl)
		end
		part(m, "Corner", Vector3.new(corner, cornerH, corner), rot * CFrame.new(hw - corner / 2, y0 + cornerH / 2, hw - corner / 2), RED)
		if cornerStud then
			for _, du in ipairs({ -corner / 4, corner / 4 }) do for _, dv in ipairs({ -corner / 4, corner / 4 }) do
				part(m, "Stud", Vector3.new(cornerStud * 0.4, cornerStud, cornerStud), rot * CFrame.new(hw - corner / 2 + du, y0 + cornerH + cornerStud * 0.15, hw - corner / 2 + dv) * UP, RED, nil, Cyl)
			end end
		end
	end
end

-- Legs: three 41.9 toy bricks (red, blue, red) on a green plate, 2x2 studs on each outside face
local legs = module("Legs")
for _, sx in ipairs({ 1, -1 }) do for _, sz in ipairs({ 1, -1 }) do
	local x, z, W = sx * 83.9, sz * 83.9, 41.9
	part(legs, "Plate", Vector3.new(W, 5, W), CFrame.new(x, 3.1, z), GREEN)
	for _, b in ipairs({ { 5.6, 40.6, RED }, { 40.6, 75.6, BLUE }, { 75.6, 110.6, RED } }) do
		local yc, h = (b[1] + b[2]) / 2, b[2] - b[1]
		part(legs, "Brick", Vector3.new(W, h, W), CFrame.new(x, yc, z), b[3])
		for _, du in ipairs({ -10.5, 10.5 }) do for _, dv in ipairs({ -h / 4, h / 4 }) do
			part(legs, "Stud", Vector3.new(3, 11, 11), CFrame.new(x + sx * (W / 2 + 1), yc + dv, z + du), b[3], nil, Cyl)
			part(legs, "Stud", Vector3.new(3, 11, 11), CFrame.new(x + du, yc + dv, z + sz * (W / 2 + 1)) * CFrame.Angles(0, math.pi / 2, 0), b[3], nil, Cyl)
		end end
	end
end end

-- Arches: today's arch quarter shape, turned four times; the board above shows a cardboard cut edge
local arches = module("Arches")
for k = 0, 3 do
	local a, cf = reuse(arches, "bell-tower/13-arches-front-left", "Arch", "card", CARD)
	a.CFrame = CFrame.new(ORIGIN) * CFrame.Angles(0, k * math.pi / 2, 0) * cf
end
part(arches, "Board", Vector3.new(206, 2, 206), CFrame.new(0, 189.6, 0), Color3.new(1, 1, 1), "edge")
tape(arches, 103, 178); tape(arches, 103, 121)

-- Middle: lower band, ledge, the two stacked cardboard boxes, the belfry ring
local mid = module("Middle")
band(mid, 103, 11, 190.6, 5, 28, 10, 4.5, 9, 6, 4)
part(mid, "ClockBase", Vector3.new(184, 4, 184), CFrame.new(0, 198.6, 0), Color3.new(1, 1, 1), "edge")
part(mid, "BodyLow", Vector3.new(180.5, 63.6, 180.5), CFrame.new(0, 226.8, 0), CARD, "card")
part(mid, "BodyHigh", Vector3.new(163.2, 58, 163.2), CFrame.new(0, 287.6, 0), CARD, "card")
tape(mid, 90.25, 251); tape(mid, 90.25, 208); tape(mid, 81.6, 309); tape(mid, 81.6, 266)
part(mid, "BelfryFloor", Vector3.new(148, 1, 148), CFrame.new(0, 317.1, 0), CARD, "card")
band(mid, 74.2, 12, 316.6, 10, 30.4, 20, 6.5, 11, nil, 2)

-- Clocks: brown rim, cream face with the shared tick sticker, hands named so src/client/TowerClock.luau turns them
local clocks = module("Clocks")
for k = 0, 3 do
	local rot = CFrame.Angles(0, k * math.pi / 2, 0)
	local frame = rot * CFrame.new(0, 287.6, 81.6) * CFrame.Angles(0, -math.pi / 2, 0) -- part X looks out of the face
	part(clocks, "ClockRim", Vector3.new(2.2, 50, 50), frame * CFrame.new(1.1, 0, 0), Color3.fromRGB(200, 130, 70), "card", Cyl)
	local face = part(clocks, "ClockFace", Vector3.new(2.8, 46, 46), frame * CFrame.new(1.4, 0, 0), Color3.fromRGB(240, 228, 196), nil, Cyl)
	local d = Instance.new("Decal"); d.Texture = ID.clock; d.Face = Enum.NormalId.Right; d.Parent = face
	-- hands exactly where today's sit (pointing at 12; TowerClock turns them in Play)
	local out = rot * CFrame.new(0, 0, 1)
	for _, h in ipairs({ { "clock-hour", Vector3.new(2.8, 17.4, 0.35), 294.9, 84.84 }, { "clock-minute", Vector3.new(1.9, 21.4, 0.32), 296.9, 85.35 } }) do
		local p = Vector3.new(0, h[3], 0) + out.Position * h[4]
		part(clocks, h[1], h[2], CFrame.lookAt(p, p + out.Position), Color3.fromRGB(28, 24, 20)) -- hand -Z looks out
	end
end

-- Belfry: four yellow bricks per post (today's joints every 19.6) with a recessed joint between; bell in shared gold
local belfry = module("Belfry")
for k = 0, 3 do
	local rot = CFrame.Angles(0, k * math.pi / 2, 0)
	part(belfry, "PostCore", Vector3.new(29.6, 78.4, 29.6), rot * CFrame.new(59.5, 336.6 + 39.2, 59.5), JOINT)
	for i = 0, 3 do part(belfry, "PostBrick", Vector3.new(30.4, 19.1, 30.4), rot * CFrame.new(59.5, 336.6 + i * 19.6 + 9.8, 59.5), YELLOW) end
end
local bell, bcf = reuse(belfry, "bell-tower/38-bell", "Bell", "metal", GOLD)
bell.CFrame = CFrame.new(ORIGIN) * bcf

-- Roof: cut-edge eave, crumpled-paper pyramid (flat-topped: centre block, 4 wedges, 4 corner wedges), today's tip
local roof = module("Roof")
local y0, h, top, bottom = 419, 69.4, 17.5, 80
local yc, d = y0 + h / 2, bottom - top
part(roof, "Eave", Vector3.new(162, 3, 162), CFrame.new(0, 417.5, 0), Color3.new(1, 1, 1), "edge")
part(roof, "RoofCore", Vector3.new(2 * top, h, 2 * top), CFrame.new(0, yc, 0), ROOF, "paper")
for k = 0, 3 do
	local rot = CFrame.Angles(0, k * math.pi / 2, 0)
	-- WedgePart is high at +Z; CornerWedgePart's peak is its (+X, -Z) top corner
	part(roof, "RoofSlope", Vector3.new(2 * top, h, d), rot * CFrame.new(top + d / 2, yc, 0) * CFrame.Angles(0, -math.pi / 2, 0), ROOF, "paper", nil, "WedgePart")
	part(roof, "RoofSlope", Vector3.new(d, h, d), rot * CFrame.new(top + d / 2, yc, top + d / 2) * CFrame.Angles(0, math.pi / 2, 0), ROOF, "paper", nil, "CornerWedgePart")
end
local tip, tcf = reuse(roof, "bell-tower/43-topper", "Tip", nil, RED)
tip.CFrame = CFrame.new(ORIGIN) * tcf

root.Parent = holder
print("NewBellTower parts:", #root:GetDescendants())
