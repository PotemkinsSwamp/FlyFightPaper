--!nocheck
-- Town rebuild: the tissue-box tower from plain parts + the shared kit, instead of 16 sculpted pieces with their own
-- pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewTissueBoxTower at
-- PLACE in the same frame as today's copy from tools/art/town_measure.luau (door facing +Z). Sizes from a ray every
-- stud on each wall of today's tower (2026-11-30): the box, its three colour blocks (joins read off a same-camera
-- shot), the rounded window frames, the door with its two steps. The tissue puff on top is today's shape kept (no
-- plain part can make it): see "Puff".
local PLACE = CFrame.new(4600, 0.6, 4300)
K.start("NewTissueBoxTower", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, K.C scaled per channel by today's/new): today's
-- painted box reads brighter red, darker green and creamier frames than K.C in this light (red 1.3x, green 0.6x,
-- cream 1.1-1.3x, blue 0.75-0.95x); its glass is a lighter blue than K.C's navy, and the tissue a warm white.
local GREEN, BLUE, RED = Color3.fromRGB(46, 97, 30), Color3.fromRGB(4, 72, 152), Color3.fromRGB(194, 28, 16)
local CREAM, GLASS, YELLOW = Color3.fromRGB(234, 222, 187), Color3.fromRGB(35, 104, 171), Color3.fromRGB(225, 155, 7)
local TISSUE = Color3.fromRGB(237, 235, 229)

local X0, X1, Z0, Z1, TOP = -46, 47.1, -37.8, 21.3, 218.95 -- walls; the top sits just over the kept puff's own lid (218.8)

-- The box: three colour blocks stacked (green ground floor with the door, blue, red)
local body = K.module("Body")
for _, b in ipairs({ { 0, 87, GREEN }, { 87, 151, BLUE }, { 151, TOP, RED } }) do
	K.box(body, "Wall", X0, X1, b[1], b[2], Z0, Z1, b[3])
end

-- a flat rounded rectangle d thick on a wall (wall frame cf = its centre), from z0 to z0 + d out of the wall
local function rrect(m, name, cf, w, h, r, z0, d, color)
	local c = cf * CFrame.new(0, 0, z0 + d / 2)
	K.part(m, name, Vector3.new(w - 2 * r, h, d), c, color)
	K.part(m, name, Vector3.new(w, h - 2 * r, d), c, color)
	for _, sx in ipairs({ -1, 1 }) do for _, sy in ipairs({ -1, 1 }) do
		K.part(m, name, Vector3.new(d, 2 * r, 2 * r), c * CFrame.new(sx * (w / 2 - r), sy * (h / 2 - r), 0) * K.OUT, color, nil, K.Cyl)
	end end
end
-- a window: cream rounded frame standing 1 out, the glass (also rounded) on its face
local function window(m, cf, w, h, bx, by)
	rrect(m, "Frame", cf, w, h, 7, 0, 1, CREAM)
	rrect(m, "Pane", cf, w - 2 * bx, h - 2 * by, 4, 1, 0.2, GLASS)
end

-- Windows: one long one a floor on the door face and the back (74 x 30), a shorter one on each side (41 x 30)
local win = K.module("Windows")
for _, f in ipairs({ { 185, 185, 30 }, { 120, 120, 30 }, { 56.5, 54.5, 31 } }) do -- centre on the door face, elsewhere; height
	window(win, K.front(1, f[1], Z1), 74, f[3], 5, 4)
	window(win, K.back(1, f[2], Z0), 74, f[3], 5, 4)
	window(win, K.right(X1, f[2], -8.5), 41, f[3], 4.5, 4)
	window(win, K.left(X0, f[2], -8.5), 41, f[3], 4.5, 4)
end

-- Door: cream frame with round top corners, red door with a yellow knob, a yellow step on a big blue step
local door = K.module("Door")
K.box(door, "DoorFrame", -13, -9, 6, 36, Z1, Z1 + 1, CREAM)
K.box(door, "DoorFrame", 11, 15, 6, 36, Z1, Z1 + 1, CREAM)
K.box(door, "DoorFrame", -10, 12, 35, 39, Z1, Z1 + 1, CREAM)
for _, x in ipairs({ -10, 12 }) do K.part(door, "DoorFrame", Vector3.new(1, 6, 6), K.front(x, 36, Z1 + 0.5) * K.OUT, CREAM, nil, K.Cyl) end
K.box(door, "Door", -9, 11, 12, 35, Z1, Z1 + 0.3, RED)
K.part(door, "Knob", Vector3.new(1, 4.5, 4.5), K.front(4, 20.5, Z1 + 0.6) * K.OUT, YELLOW, nil, K.Cyl)
-- the steps are Plastic, not SmoothPlastic: in town a smooth top mirrors the cream classroom and the blue one read pale
-- lavender (screen ~(126,131,153) against today's dark blue); Plastic halves that, fronts unchanged
K.box(door, "Step", -10, 11, 6, 12, Z1, 30.8, YELLOW).Material = Enum.Material.Plastic
K.box(door, "Step", -13, 15, 0, 6, Z1, 38.8, BLUE).Material = Enum.Material.Plastic

-- Puff: today's four tissue pieces (they also carry the top 38 studs of the box walls and its lid, which the new walls
-- and top cover), stripped of their pictures, plain white, pulled in 5% round the box centre so their walls sit
-- inside the new ones
local puff = K.module("Puff")
local TOWN = CFrame.new(-82.3, 0.6, -212.9) * CFrame.Angles(0, -math.rad(90) + math.pi, 0)
local AXIS, S = Vector3.new(0.55, 0, -8.25), 0.95
for _, p in (game.ServerStorage:FindFirstChild("TownOld") and game.ServerStorage.TownOld:FindFirstChild("tissue-box-tower") or workspace.Arena.CityToys):GetChildren() do
	if p:IsA("MeshPart") and p.Name:find("^tissue%-box%-tower/%d+%-topper") and not p:GetAttribute("Rebuilt") then
		local q = p:Clone()
		for _, c in q:GetDescendants() do
			if c:IsA("SurfaceAppearance") or c:IsA("Decal") or c:IsA("Texture") then c:Destroy() end
		end
		q.TextureID = ""
		local cf = TOWN:Inverse() * p.CFrame -- in the building's frame
		local pos = AXIS + (cf.Position - AXIS) * Vector3.new(S, 1, S)
		q.Size = p.Size * (cf:VectorToObjectSpace(Vector3.new(S, 1, S)):Abs())
		q.CFrame = PLACE * (CFrame.new(pos) * cf.Rotation)
		q.Name = "Puff"; q.Color = TISSUE; q.Material = Enum.Material.SmoothPlastic; q.MaterialVariant = "" -- the kit's plain
		-- finish: FFP Paper read 20% too grey even at full white
		q.Parent = puff
	end
end

return K.finish()
