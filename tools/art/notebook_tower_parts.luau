--!nocheck
-- Town rebuild batch 1: the notebook tower from plain parts + the shared materials, instead of 16 sculpted pieces with
-- their own pictures (79 files -> 0 of its own). Run after tools/art/town_kit.luau (see its header). Builds
-- Workspace.PilotCompare.NewNotebookTower at PLACE, door facing +Z. Sizes measured in Studio from today's tower (a
-- ray every stud on each wall, 2026-11-30). The spiral is metal rods with ball joints (no ring shape to upload).
local PLACE = CFrame.new(3300, 0.6, 400)
K.start("NewNotebookTower", PLACE)

local CARD, CREAM = Color3.fromRGB(211, 160, 104), Color3.fromRGB(214, 194, 150) -- kraft as the clock tower (matched in town)
local PAPER, LINE, MARGIN = Color3.fromRGB(210, 198, 205), Color3.fromRGB(140, 165, 215), Color3.fromRGB(205, 45, 45)
local GLASS, DOOR, WIRE = Color3.fromRGB(10, 40, 110), Color3.fromRGB(190, 20, 20), Color3.fromRGB(172, 170, 168)
local RED, BLUE, YELLOW, GREEN = Color3.fromRGB(203, 28, 18), K.C.blue, K.C.yellow, K.C.green -- the brick water tower's red (review: 20-30% dark)

local X0, X1, Z0, Z1, TOP = -66.5, 74.9, -70.5, 54.5, 249 -- the paper block

-- The paper block, its ruled lines (all four sides) and the red margin on the front
local body = K.module("Body")
K.box(body, "Paper", X0, X1, 0, TOP, Z0, Z1, PAPER)
for y = 12, TOP - 4, 6.5 do
	K.box(body, "Line", X0, X1, y - 0.25, y + 0.25, Z1, Z1 + 0.08, LINE)
	K.box(body, "Line", X0, X1, y - 0.25, y + 0.25, Z0 - 0.08, Z0, LINE)
	K.box(body, "Line", X1, X1 + 0.08, y - 0.25, y + 0.25, Z0, Z1, LINE)
	K.box(body, "Line", X0 - 0.08, X0, y - 0.25, y + 0.25, Z0, Z1, LINE)
end
K.box(body, "Margin", -45.4, -44.6, 0, TOP, Z1, Z1 + 0.12, MARGIN)

-- Top: a thin corrugated cardboard band (no lid), tape folded over its corners, a toy brick right on each top corner
local top = K.module("Top")
K.ledge(top, X0 - 1.5, X1 + 1.5, TOP, 257, Z0 - 1.5, Z1 + 1.5, CARD, 6, 253)
K.tape(top, X0 - 1.5, X1 + 1.5, Z0 - 1.5, Z1 + 1.5, 251, CREAM)
K.brick(top, X0 + 3, 257, Z1 - 3, 22, 10, 22, RED) -- the big one at the front catches the eye
K.brick(top, X1 - 3, 257, Z1 - 3, 16, 8, 16, BLUE)
K.brick(top, X1 - 3, 257, Z0 + 3, 16, 8, 16, GREEN)
K.brick(top, X0 + 3, 257, Z0 + 3, 16, 8, 16, YELLOW)
-- big toy bricks at the foot of each corner, standing out past the corner; tape over the corners above them
K.brick(body, X0 + 4, 0, Z1 - 4, 24, 21, 24, RED)
K.brick(body, X1 - 4, 0, Z1 - 4, 24, 21, 24, BLUE)
K.brick(body, X1 - 4, 0, Z0 + 4, 24, 21, 24, BLUE)
K.brick(body, X0 + 4, 0, Z0 + 4, 24, 21, 24, GREEN)
K.tape(body, X0, X1, Z0, Z1, 25, CREAM)

-- Windows: cream frames, dark glass. Front: three a floor over a door floor; sides: two a floor, top two floors.
local win = K.module("Windows")
for _, y in ipairs({ 87.5, 148, 209.5 }) do
	for _, x in ipairs({ -19, 13, 48.5 }) do K.window(win, K.front(x, y, Z1), 30, 38, CREAM, GLASS, 5) end
end
K.window(win, K.front(-24.5, 40, Z1), 24, 32, CREAM, GLASS, 4.5)
K.window(win, K.front(49.5, 40, Z1), 26, 32, CREAM, GLASS, 4.5)
for _, y in ipairs({ 145.5, 208 }) do
	for _, z in ipairs({ 11, -39 }) do
		K.window(win, K.right(X1, y, z), 33, 39, CREAM, GLASS, 5)
		K.window(win, K.left(X0, y, z), 33, 39, CREAM, GLASS, 5)
	end
end

-- Door: red in a cream frame, a yellow knob; toy-brick steps (blue, yellow, red)
local door = K.module("Door")
K.part(door, "DoorFrame", Vector3.new(25, 37, 1.2), K.front(10, 40.5, Z1 + 0.6), CREAM)
K.part(door, "Door", Vector3.new(19, 33, 1.6), K.front(10, 39.5, Z1 + 0.8), DOOR)
K.part(door, "Knob", Vector3.new(2.2, 2.2, 2.2), K.front(16, 39, Z1 + 2), YELLOW, nil, K.Ball)
K.brick(door, 10, 0, Z1 + 9, 36, 7, 18, BLUE, 4, 2)
K.brick(door, 10, 7, Z1 + 7.5, 30, 7, 15, YELLOW, 4, 2)
K.brick(door, 10, 14, Z1 + 6, 26, 8, 12, RED, 4, 2) -- a big red 2 x 4 brick, as wide as the door frame

-- The spiral: ten wire loops round the front-left corner (only the bits outside the paper are built)
local spiral = K.module("Spiral")
local CX, CZ, R, N = X0, Z1 + 2.5, 12.5, 14
for i = 0, 9 do
	local y = 55 + i * 20
	local pts = {}
	for k = 0, N do
		local a = k / N * math.pi * 2
		pts[k] = Vector3.new(CX + R * math.cos(a), y + 1.2 * math.sin(a), CZ + R * math.sin(a)) -- a slight tilt
	end
	local outside = function(p) return p.X < X0 + 0.5 or p.Z > Z1 - 0.5 end
	for k = 0, N - 1 do
		local a, b = pts[k], pts[k + 1]
		local mid = (a + b) / 2
		if outside(mid) then
			K.part(spiral, "Wire", Vector3.new((b - a).Magnitude, 4.6, 4.6), CFrame.lookAt(mid, b) * CFrame.Angles(0, math.pi / 2, 0), WIRE, "metal", K.Cyl)
			if outside(a) then K.part(spiral, "Bend", Vector3.new(4.6, 4.6, 4.6), CFrame.new(a), WIRE, "metal", K.Ball) end
		end
	end
end

return K.finish()
