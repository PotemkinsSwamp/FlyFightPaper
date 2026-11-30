--!nocheck
-- Town rebuild batch 6: the chalk-box depot from plain parts + the shared materials, instead of 6 sculpted pieces with
-- their own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewChalkBoxDepot
-- at PLACE, door facing +Z. Sizes measured in Studio from today's depot (a ray every stud on each wall, from the top,
-- and the front again without the columns, 2026-11-30): a kraft box on a corrugated plate, six chalk-stick columns
-- across the front, an open tray roof on them with six chalk sticks lying in it, windows, a double door and a brick step.
local PLACE = CFrame.new(6800, 0.6, 7800)
K.start("NewChalkBoxDepot", PLACE)

local CARD, CREAM = K.C.card, K.C.cream -- card within 6% of today's in town
local GLASS = Color3.fromRGB(4, 82, 172) -- today's panes read a brighter blue in town than K.C.glass (green 60%, blue 30% up)
local RED = Color3.fromRGB(198, 44, 30) -- door and step: K.C.red read 15-20% dark in town, the toy red a touch too deep
local DARK = Color3.fromRGB(28, 40, 30) -- the small dark panes in the door leaves
local SLAB = Color3.fromRGB(200, 205, 195) -- the pale stone under the step (its own colour: no K.C grey)
-- chalk: the depot's own five colours (columns and the sticks in the tray share them), matched in town (same camera,
-- scaled per channel: the first set read too saturated, blue 10-65% low)
local CHALK = {
	white = Color3.fromRGB(235, 222, 205), red = Color3.fromRGB(219, 101, 103), teal = Color3.fromRGB(85, 162, 186),
	yellow = Color3.fromRGB(227, 190, 85), green = Color3.fromRGB(92, 165, 126),
}
local function chalk(m, name, size, cf, color)
	local p = K.part(m, name, size, cf, color, nil, K.Cyl)
	p.Material = Enum.Material.Plastic -- matte like chalk; SmoothPlastic mirrors the cream room on top (tissue-box lesson)
	return p
end
-- the corrugated cut edge: four thin strips round a box (x0..x1, z0..z1) from y0 to y1. The kit's "edge" tile (one
-- wave row 2.5 tall, waves 1.25 apart) as today's; the ledge's finer "thin" tile blurred to plain brown here
local function corrugated(m, x0, x1, z0, z1, y0, y1)
	local t, W = 0.2, Color3.new(1, 1, 1)
	for _, b in ipairs({ { x0, x1, z1, z1 + t }, { x0, x1, z0 - t, z0 }, { x1, x1 + t, z0, z1 }, { x0 - t, x0, z0, z1 } }) do
		K.box(m, "Corrugated", b[1], b[2], y0, y1, b[3], b[4], W, "edge").Transparency = 0.45 -- the card shows through: a light wavy line (batch 6 review)
	end
end

-- The body: a thin corrugated card plate, the kraft box on it (x +-47, z -30..24), its top 3 below the tray (open
-- gap all round, as today: only the columns hold the tray)
local body = K.module("Body")
K.box(body, "Plate", -50.4, 50.4, 0, 3, -35, 35, CARD, "smooth")
corrugated(body, -50.4, 50.4, -35, 35, 0.3, 2.8)
local ZF = 24 -- the box's front wall
K.box(body, "Box", -47, 47, 3, 47, -30, ZF, CARD, "smooth")

-- Windows: two on each side (22 x 26, cross bars), four narrow ones on the front behind the columns (13 x 24)
local win = K.module("Windows")
local function window(cf, w, h, border)
	K.window(win, cf, w, h, CREAM, GLASS, border, 1.5)
	K.part(win, "Bar", Vector3.new(1.2, h - 2 * border, 0.3), cf * CFrame.new(0, 0, 1.75), CREAM)
	K.part(win, "Bar", Vector3.new(w - 2 * border, 1.2, 0.3), cf * CFrame.new(0, 0, 1.75), CREAM)
end
for _, z in ipairs({ 13, -13 }) do
	window(K.right(47, 24, z), 22, 26, 3)
	window(K.left(-47, 24, z), 22, 26, 3)
end
for _, x in ipairs({ -35.5, -21, 21, 35.5 }) do window(K.front(x, 21, ZF), 13, 24, 2.25) end -- frames as thick as today's (review)

-- Door: cream frame, red double door with small dark panes, a blue two-pane transom over it; a red toy-brick step
-- on a pale slab
local door = K.module("Door")
K.box(door, "DoorFrame", -10, 10, 8, 41, ZF, ZF + 1.4, CREAM)
for _, s in ipairs({ -1, 1 }) do
	K.box(door, "Door", math.min(s * 0.1, s * 9), math.max(s * 0.1, s * 9), 8, 29, ZF + 1.4, ZF + 1.6, RED)
	K.box(door, "DoorPane", math.min(s * 2.5, s * 6.5), math.max(s * 2.5, s * 6.5), 22, 26.5, ZF + 1.6, ZF + 1.7, DARK)
	K.box(door, "Transom", math.min(s * 0.8, s * 8.5), math.max(s * 0.8, s * 8.5), 33, 39.5, ZF + 1.4, ZF + 1.6, GLASS)
end
K.box(door, "Slab", -12, 12, 3, 5, ZF, 34.5, SLAB)
K.brick(door, 0, 5, 28.5, 18, 3, 9, RED, 4, 2)

-- Columns: six chalk sticks standing on the plate, holding the tray (front row, z 26..34)
local cols = K.module("Columns")
for _, c in ipairs({ { -43, "white" }, { -29, "red" }, { -14.5, "teal" }, { 14.5, "yellow" }, { 29, "white" }, { 43, "green" } }) do
	chalk(cols, "Column", Vector3.new(47, 8, 8), CFrame.new(c[1], 26.5, 30) * K.UP, CHALK[c[2]])
end

-- Roof: an open card tray (floor 50..52, rim to 60; the front rim is wider) with six chalk sticks lying in it, the
-- corrugated cut showing along its top edge, cream corner caps
local roof = K.module("Roof")
K.box(roof, "TrayFloor", -50.4, 50.4, 50, 52, -35, 35, CARD, "smooth")
K.box(roof, "TrayRim", -50.4, 50.4, 52, 60, 23, 35, CARD, "smooth")
K.box(roof, "TrayRim", -50.4, 50.4, 52, 60, -35, -29, CARD, "smooth")
K.box(roof, "TrayRim", -50.4, -44, 52, 60, -29, 23, CARD, "smooth")
K.box(roof, "TrayRim", 44, 50.4, 52, 60, -29, 23, CARD, "smooth")
corrugated(roof, -50.4, 50.4, -35, 35, 58.75, 59.95) -- a thin wavy line at the top of the rim, as today's
for _, c in ipairs({ { -38, "white" }, { -23, "red" }, { -8, "teal" }, { 8, "yellow" }, { 23, "green" }, { 38, "white" } }) do
	chalk(roof, "Chalk", Vector3.new(36, 9.5, 9.5), CFrame.new(c[1], 54.8, -3) * K.OUT, CHALK[c[2]])
end
for _, sx in ipairs({ -1, 1 }) do
	for _, sz in ipairs({ -1, 1 }) do
		local x0, x1 = math.min(sx * 45, sx * 50.6), math.max(sx * 45, sx * 50.6)
		local z0, z1 = math.min(sz * 29.6, sz * 35.2), math.max(sz * 29.6, sz * 35.2)
		K.box(roof, "Cap", x0, x1, 60, 60.15, z0, z1, CREAM)
		K.box(roof, "Cap", x0, x1, 50, 60, math.min(sz * 35, sz * 35.25), math.max(sz * 35, sz * 35.25), CREAM)
		K.box(roof, "Cap", math.min(sx * 50.4, sx * 50.65), math.max(sx * 50.4, sx * 50.65), 50, 60, z0, z1, CREAM)
	end
end

return K.finish()
