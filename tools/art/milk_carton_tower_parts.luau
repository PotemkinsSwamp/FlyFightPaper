--!nocheck
-- Town rebuild: the milk-carton tower from plain parts + the shared kit, instead of 16 sculpted pieces with their own
-- pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewMilkCartonTower at
-- PLACE in the same frame as today's copy from tools/art/town_measure.luau, so the DOOR FACES -Z here (the +Z side is
-- the four-row window face). Sizes from a ray every stud on each wall of today's tower (2026-11-30): walls, colour
-- bands, the window grid, door, awning, gable roof, ridge fin, spout and the corner toy bricks.
local PLACE = CFrame.new(3300, 0.6, 800)
K.start("NewMilkCartonTower", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel). The carton's white and blue are
-- its own (no shared colour is close); its toy bricks and cream sticks are brighter than K.C's and its glass a little
-- darker, so those are K.C scaled by today's/new on screen (bricks 1.2-1.6x, cream 1.07-1.12x, glass 0.9x in blue).
local WHITE, BLUE = Color3.fromRGB(232, 226, 208), Color3.fromRGB(20, 128, 191)
local CREAM, GLASS, DOOR = Color3.fromRGB(219, 198, 160), Color3.fromRGB(5, 50, 120), Color3.fromRGB(6, 60, 130)
local RED, BRICKBLUE = Color3.fromRGB(209, 12, 10), Color3.fromRGB(8, 74, 143)
local YELLOW, GREEN = Color3.fromRGB(204, 194, 20), Color3.fromRGB(15, 99, 22)

local XW, ZF, ZB, EAVE = 43.3, 64.6, -57.6, 168 -- side walls +-XW, front and door walls, top of the walls

-- The carton: four colour bands all round (blue foot, white, blue, white), cream corner posts with tabs at the joins
local body = K.module("Body")
for _, b in ipairs({ { 0, 40, BLUE }, { 40, 86.5, WHITE }, { 86.5, 125.5, BLUE }, { 125.5, EAVE, WHITE } }) do
	K.box(body, "Wall", -XW, XW, b[1], b[2], ZB, ZF, b[3])
end
for _, sx in ipairs({ -1, 1 }) do
	for _, z in ipairs({ ZF, ZB }) do
		local sz = z > 0 and 1 or -1
		local x0, x1 = math.min(sx * (XW - 3.6), sx * (XW + 0.6)), math.max(sx * (XW - 3.6), sx * (XW + 0.6))
		local z0, z1 = math.min(z - sz * 3.6, z + sz * 0.6), math.max(z - sz * 3.6, z + sz * 0.6)
		K.box(body, "Post", x0, x1, 16, 157, z0, z1, CREAM)
		for _, y in ipairs({ 40, 86.5, 125.5 }) do K.box(body, "PostTab", x0 - 1, x1 + 1, y - 3, y + 3, z0 - 1, z1 + 1, CREAM) end
	end
end

-- Windows: 24 x 25 cream frames with blue glass. Window face (+Z): two a row on four floors, the ground floor's two are
-- empty frames; door face: two a row on three floors; sides: three a row on three floors
local win = K.module("Windows")
local ROWS = { 68.5, 104.5, 141 }
for _, y in ipairs(ROWS) do
	for _, x in ipairs({ -17.25, 17.25 }) do
		K.window(win, K.front(x, y, ZF), 24, 25, CREAM, GLASS, 3, 1)
		K.window(win, K.back(x, y, ZB), 24, 25, CREAM, GLASS, 3, 1)
	end
	for _, z in ipairs({ 39, 3.75, -31.25 }) do
		K.window(win, K.right(XW, y, z), 23, 25, CREAM, GLASS, 3, 1)
		K.window(win, K.left(-XW, y, z), 23, 25, CREAM, GLASS, 3, 1)
	end
end
for _, x in ipairs({ -17.25, 17.25 }) do -- empty ground-floor frames: four sticks
	K.box(win, "Stick", x - 12, x + 12, 42, 45, ZF, ZF + 1, CREAM)
	K.box(win, "Stick", x - 12, x + 12, 20, 23, ZF, ZF + 1, CREAM)
	K.box(win, "Stick", x - 12, x - 9, 23, 42, ZF, ZF + 1, CREAM)
	K.box(win, "Stick", x + 9, x + 12, 23, 42, ZF, ZF + 1, CREAM)
end

-- Door on the -Z face: cream frame, blue door with a little window, a yellow sill with red bricks, striped awning
local door = K.module("Door")
K.box(door, "DoorFrame", -15, 15, 16, 44, ZB - 0.6, ZB, CREAM)
K.box(door, "Door", -12, 12, 16, 41, ZB - 1, ZB - 0.6, DOOR)
K.box(door, "DoorSplit", -0.3, 0.3, 16, 41, ZB - 1.1, ZB - 1, Color3.fromRGB(28, 24, 20))
K.box(door, "DoorWindow", 3, 7, 28, 32, ZB - 1.1, ZB - 1, Color3.fromRGB(236, 230, 214))
K.box(door, "Sill", -17, 19, 12, 15, ZB - 3, ZB, YELLOW)
for _, x in ipairs({ -9, 1, 11 }) do K.brick(door, x, 15, ZB - 1.8, 6, 2.5, 2.4, RED, 2, 1) end
for i = 0, 5 do -- six stripes, blue at the left seen from outside (the door face looks -Z: left is +X)
	local x1 = 21 - i * 7
	local c = i % 2 == 0 and BLUE or WHITE
	K.part(door, "Awning", Vector3.new(7, 7, 9), CFrame.new(x1 - 3.5, 50.5, ZB - 4.5), c, nil, nil, "WedgePart")
	K.box(door, "AwningEdge", x1 - 7, x1, 44, 47, ZB - 9, ZB - 8.4, c)
end

-- Roof: a white attic (gable ends inset a little), blue slopes with cream rake edges, the white ridge fin with cream
-- tape on its ends, a yellow toy brick on the front apex and the tilted white spout on the door-side gable
local roof = K.module("Roof")
local GF, GB, RIDGE = 63.1, -55.1, 207
local glen = GF - GB
for _, sx in ipairs({ -1, 1 }) do
	K.part(roof, "Attic", Vector3.new(glen, RIDGE - EAVE, XW), CFrame.new(sx * XW / 2, (EAVE + RIDGE) / 2, (GF + GB) / 2)
		* CFrame.Angles(0, -sx * math.pi / 2, 0), WHITE, nil, nil, "WedgePart")
	local th = math.atan2(RIDGE - EAVE, XW)
	local L, t = math.sqrt(XW ^ 2 + (RIDGE - EAVE) ^ 2) + 1.5, 1.6
	local mid = Vector3.new(sx * (XW + 1.5 * math.cos(th)) / 2, (EAVE - 1.5 * math.sin(th) + RIDGE) / 2, 0)
	local rot = CFrame.Angles(0, 0, -sx * th)
	local n = Vector3.new(sx * math.sin(th), math.cos(th), 0)
	local c = mid + n * t / 2
	K.part(roof, "Slope", Vector3.new(L, t, 124.6), CFrame.new(c.X, c.Y, 2.3) * rot, BLUE)
	for _, z in ipairs({ ZF + 0.5, -60.5 }) do
		K.part(roof, "Rake", Vector3.new(L, t + 2.4, 1.2), CFrame.new(c.X - n.X * 0.3, c.Y - n.Y * 0.3, z) * rot, CREAM)
	end
end
K.box(roof, "Fin", -5.5, 5.5, 203.5, 216, -52.5, 53.6, WHITE)
K.box(roof, "FinTape", -6, 6, 203.5, 216.4, 50.6, 54, CREAM)
K.box(roof, "FinTape", -6, 6, 203.5, 216.4, -53, -49.6, CREAM)
K.box(roof, "FinEnd", -9.3, 1, 196, 207, 57, 64.6, WHITE) -- the fin's front end, a yellow brick beside it
K.brick(roof, 6.35, 196, 60.8, 10.7, 11, 7.6, YELLOW, 1, 1)
K.box(roof, "GableTab", -13, -7, 183.5, 188.5, GF, GF + 0.3, CREAM)
K.part(roof, "Spout", Vector3.new(21, 19, 12), CFrame.new(0.8, 195.5, -56.6) * CFrame.Angles(math.rad(-24), 0, math.rad(14)), WHITE)

-- Toy bricks on the corners, at the foot and under the eaves: one colour, or two (one on each face)
local bricks = K.module("Bricks")
local function corner(sx, cz, y0, h, cx, cFace, cSide)
	local sz = cz > 0 and 1 or -1
	cx = sx * cx
	if not cSide then return K.brick(bricks, cx, y0, cz, 12, h, 12, cFace) end
	K.brick(bricks, cx, y0, cz + sz * 3, 12, h, 6, cFace, 2, 1)
	K.brick(bricks, cx + sx * 3, y0, cz - sz * 3, 6, h, 6, cSide, 1, 1)
end
for _, lv in ipairs({ { 0, 16, 41.3, 60.6 }, { 157, 12, 40.3, 59.6 } }) do -- foot, eaves: y0, height, x and z centres
	local y0, h, cx, czf = lv[1], lv[2], lv[3], lv[4]
	corner(1, czf, y0, h, cx, y0 == 0 and GREEN or BRICKBLUE, YELLOW)
	corner(-1, czf, y0, h, cx, RED)
	corner(1, -55.4, y0, h, cx, GREEN, RED)
	corner(-1, -55.4, y0, h, cx, YELLOW)
end

return K.finish()
