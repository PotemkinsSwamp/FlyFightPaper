--!nocheck
-- Parts-rebuild pilot 2 (2026-11-30): the abacus hall from plain Roblox parts + the shared materials in
-- assets/materials/, instead of 7 meshes with their own painted pictures (24 files -> 0 own; shared wood is 1 new file for the whole town).
-- Paste into Studio's command bar (Edit) or run through execute_luau. Builds Workspace.PilotCompare.NewAbacusHall at
-- PLACE. Sizes are today's (tools/art/blocks.py abacus_hall(), checked against the in-game pieces: same spacing and
-- heights). Blender (x, y, z) -> here (x, z, -y): the hall runs along X, doors face +Z, ground at Y = 0.
local PLACE = CFrame.new(3260, 0.6, 0)

local MS = game:GetService("MaterialService")
local function variant(name, base, studsPerTile, maps)
	local v = MS:FindFirstChild(name) or Instance.new("MaterialVariant")
	v.Name = name; v.BaseMaterial = base; v.StudsPerTile = studsPerTile
	for k, f in pairs(maps) do v[k] = f end
	v.Parent = MS
end
-- assets/materials/*.upload.json; the thin edge reuses the edge picture at a smaller tile (no new file)
variant("FFP Wood", Enum.Material.Wood, 96, { ColorMap = "rbxassetid://94160362562233" })
variant("FFP Edge Thin", Enum.Material.Cardboard, 4.4, { ColorMap = "rbxassetid://126508990249036" })
-- smooth kraft: the town's cardboard picture without its bumps (as tools/art/town_kit.luau, since 2026-11-30)
variant("FFP Cardboard Smooth", Enum.Material.Cardboard, 45, { ColorMap = "rbxassetid://82035279914505", NormalMap = "", MaterialPattern = Enum.MaterialPattern.Organic })

-- Colours matched to today's pieces on screen in town (Edit, classroom light; today's painted pictures read darker
-- and richer there than the plain paint colours in blocks.py, so each kind was matched in two measured steps).
local CARD, ROOF, PLINTH = Color3.fromRGB(178, 121, 64), Color3.fromRGB(220, 160, 90), Color3.fromRGB(171, 115, 59)
local WOOD, KNOB = Color3.fromRGB(188, 139, 82), Color3.fromRGB(152, 112, 67)
local CREAM, GLASS = Color3.fromRGB(182, 160, 122), Color3.fromRGB(25, 60, 111)
local DOOR = { [-56] = Color3.fromRGB(150, 23, 24), [56] = Color3.fromRGB(6, 77, 120) }
local STEP = { [-56] = Color3.fromRGB(167, 20, 4), [56] = Color3.fromRGB(1, 74, 124) }
local PAINT = { red = Color3.fromRGB(144, 10, 8), blue = Color3.fromRGB(8, 68, 105),
	yellow = Color3.fromRGB(167, 126, 24), green = Color3.fromRGB(21, 92, 37) }
local Cyl = Enum.PartType.Cylinder
local UP = CFrame.Angles(0, 0, math.pi / 2) -- cylinder axis X -> Y

local holder = workspace:FindFirstChild("PilotCompare") or Instance.new("Model")
holder.Name = "PilotCompare"; holder.Parent = workspace
local old = holder:FindFirstChild("NewAbacusHall"); if old then old:Destroy() end
local root = Instance.new("Model"); root.Name = "NewAbacusHall"

local function part(parent, name, size, cf, color, kind, shape, class)
	local p = Instance.new(class or "Part")
	p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = PLACE * cf; p.Color = color
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	if kind == "card" then p.Material = Enum.Material.Cardboard; p.MaterialVariant = "FFP Cardboard Smooth"
	elseif kind == "edge" then p.Material = Enum.Material.Cardboard; p.MaterialVariant = "FFP Edge Thin"
	elseif kind == "wood" then p.Material = Enum.Material.Wood; p.MaterialVariant = "FFP Wood"
	else p.Material = Enum.Material.SmoothPlastic end
	p.Parent = parent
	return p
end
local function module(name) local m = Instance.new("Model"); m.Name = name; m.Parent = root; return m end

-- cross window: recessed blue pane, cream frame and cross bars; f = frame on the wall, window looks out along +Z
local function window(m, f, w, h)
	local t = math.max(1, math.min(w, h) * 0.105)
	part(m, "Pane", Vector3.new(w - 2 * t, h - 2 * t, 0.35), f * CFrame.new(0, 0, 0.17), GLASS)
	for _, s in ipairs({ -1, 1 }) do
		part(m, "Frame", Vector3.new(t, h, 1.5), f * CFrame.new(s * (w - t) / 2, 0, 0.8), CREAM)
		part(m, "Frame", Vector3.new(w - 2 * t, t, 1.5), f * CFrame.new(0, s * (h - t) / 2, 0.8), CREAM)
	end
	part(m, "Bar", Vector3.new(0.65, h - 2 * t, 0.8), f * CFrame.new(0, 0, 0.65), CREAM)
	part(m, "Bar", Vector3.new(w - 2 * t, 0.65, 0.8), f * CFrame.new(0, 0, 0.65), CREAM)
end

-- Two cardboard houses: red door on the left, blue on the right
for _, h in ipairs({ { -56, "LeftHouse" }, { 56, "RightHouse" } }) do
	local x = h[1]
	local col, step = DOOR[x], STEP[x]
	local m = module(h[2])
	part(m, "Body", Vector3.new(28, 62, 54), CFrame.new(x, 31, 0), CARD, "card")
	part(m, "Plinth", Vector3.new(30, 3, 60), CFrame.new(x, 1.5, 0), PLINTH, "card")
	for _, s in ipairs({ -1, 1 }) do -- cut cardboard edge round the plinth
		part(m, "PlinthEdge", Vector3.new(30, 1.1, 0.24), CFrame.new(x, 1.5, s * 30.12), Color3.new(1, 1, 1), "edge")
		part(m, "PlinthEdge", Vector3.new(0.24, 1.1, 60), CFrame.new(x + s * 15.12, 1.5, 0), Color3.new(1, 1, 1), "edge")
	end
	-- gable: two wedges rising to the ridge (a wedge is high at its +Z)
	part(m, "Gable", Vector3.new(54, 9.8, 14), CFrame.new(x - 7, 66.9, 0) * CFrame.Angles(0, math.pi / 2, 0), CARD, "card", nil, "WedgePart")
	part(m, "Gable", Vector3.new(54, 9.8, 14), CFrame.new(x + 7, 66.9, 0) * CFrame.Angles(0, -math.pi / 2, 0), CARD, "card", nil, "WedgePart")
	-- folded roof: two slabs, 2 over the walls and 3 over each end; the front cut edge shows its flutes
	local th = math.atan(11 / 16)
	for _, s in ipairs({ -1, 1 }) do
		local slope = CFrame.new(x + s * 8, 66.9, 0) * CFrame.Angles(0, 0, -s * th)
		part(m, "Roof", Vector3.new(math.sqrt(16 ^ 2 + 11 ^ 2) + 0.6, 1.2 * math.cos(th), 60), slope * CFrame.new(-s * 0.3, 0, 0), ROOF, "card")
		part(m, "RoofEdge", Vector3.new(math.sqrt(16 ^ 2 + 11 ^ 2), 1.1, 0.24), slope * CFrame.new(0, 0, 30.12), Color3.new(1, 1, 1), "edge")
	end
	part(m, "Chimney", Vector3.new(6, 6, 7), CFrame.new(x - 5, 72, -13), CARD, "card")
	-- front: window, door, toy-brick step, tape squares at the corners
	window(m, CFrame.new(x, 42, 27), 15, 15)
	local d = CFrame.new(x, 15, 27) -- door middle on the wall
	part(m, "Door", Vector3.new(11, 24, 0.65), d * CFrame.new(0, 0, 0.25), col)
	for _, s in ipairs({ -1, 1 }) do part(m, "Jamb", Vector3.new(1.4, 25.4, 1.8), d * CFrame.new(s * 6.2, 0.7, 0.7), CREAM) end
	part(m, "Lintel", Vector3.new(11, 1.4, 1.8), d * CFrame.new(0, 12.7, 0.7), CREAM)
	part(m, "DoorPanel", Vector3.new(8.25, 7.44, 0.35), d * CFrame.new(0, -6, 0.72), col)
	part(m, "DoorPanel", Vector3.new(8.25, 8.16, 0.35), d * CFrame.new(0, 5.28, 0.72), col)
	part(m, "Knob", Vector3.new(1.43, 1.43, 1.43), d * CFrame.new(3.3, 0, 1.3), KNOB, nil, Enum.PartType.Ball)
	part(m, "Step", Vector3.new(16, 3.1, 7), CFrame.new(x, 1.55, 31), step) -- top just above the plinth: no flicker
	for i = -1, 1 do part(m, "Stud", Vector3.new(0.8, 2.77, 2.77), CFrame.new(x + i * 16 / 3, 3.5, 31) * UP, step, nil, Cyl) end
	for _, s in ipairs({ -1, 1 }) do for _, y in ipairs({ 4, 23, 46 }) do
		part(m, "Tape", Vector3.new(3.5, 4, 0.2), CFrame.new(x + s * 12.25, y, 27.2), CREAM)
	end end
	-- the outer side wall's window
	local side = x < 0 and -1 or 1
	window(m, CFrame.new(x + side * 14, 42, 0) * CFrame.Angles(0, side * math.pi / 2, 0), 13, 16)
end

-- Wooden abacus: two rails tenoned into the houses, six rods, thirty painted beads (squashed balls)
local ab = module("Abacus")
part(ab, "LowerRail", Vector3.new(100, 10, 10), CFrame.new(0, 5, 0), WOOD, "wood")
part(ab, "UpperRail", Vector3.new(100, 4, 12), CFrame.new(0, 62, 0), WOOD, "wood")
local rods = { -35, -28, -21, 21, 28, 35 }
local patterns = { { "red", "red", "red", "red", "red" }, { "blue", "blue", "blue", "blue" },
	{ "yellow", "yellow", "green", "green", "yellow", "yellow" }, { "green", "green", "green", "green" },
	{ "yellow", "yellow", "blue", "blue", "yellow", "yellow" }, { "red", "red", "red", "red", "red" } }
local heights = { { 17, 24, 34, 41, 48 }, { 17, 24, 44, 51 }, { 16, 23, 30, 37, 44, 51 },
	{ 16, 23, 44, 51 }, { 16, 23, 30, 37, 44, 51 }, { 17, 24, 36, 43, 50 } }
for i, x in ipairs(rods) do
	part(ab, "Rod", Vector3.new(50, 2.5, 2.5), CFrame.new(x, 35, 0) * UP, WOOD, "wood", Cyl)
	for j, c in ipairs(patterns[i]) do
		local b = part(ab, "Bead", Vector3.new(8.4, 6.38, 8.4), CFrame.new(x, heights[i][j], 0), PAINT[c])
		local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = b
	end
end

root.Parent = holder
local n = 0
for _, p in ipairs(root:GetDescendants()) do if p:IsA("BasePart") then n += 1 end end
return "NewAbacusHall parts: " .. n
