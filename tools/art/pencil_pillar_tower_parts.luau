--!nocheck
-- Town rebuild batch 3: the pencil-pillar tower from plain parts + the shared materials, instead of 15 sculpted pieces
-- with their own pictures. Run after tools/art/town_kit.luau (see its header). Builds
-- Workspace.PilotCompare.NewPencilPillarTower at PLACE, door facing +Z. Sizes measured in Studio from today's tower (a
-- ray every stud on each wall, 2026-11-30): seven kraft boxes 56 x 56, stacked 46.5 apart to 325.8, each with a thin
-- board on top (64.6 across, the corrugated cut edge round it) and a window in the middle of every wall; a hexagon
-- pencil up every corner, one per storey with a bare-wood foot, held at each board by a cream block; the red door on
-- a three-brick step; four sharpened hexagon tips on the roof (faces of thin wedges: no cone shape exists yet).
local PLACE = CFrame.new(6800, 0.6, 3600)
K.start("NewPencilPillarTower", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel). Card and cream are K.C's (within
-- 6%). Today's pencil paint reads brighter than K.C's: red 11% and blue 10-20% lighter, green bluer, yellow more golden.
-- Its own: the dark window glass (today's reads near black, not K.C's blue) and the pencil wood (a little darker than the
-- pencil cup's, matched on the pencil feet in town).
local CARD, CREAM, INK = K.C.card, K.C.cream, K.C.ink
local RED, BLUE = Color3.fromRGB(165, 22, 12), Color3.fromRGB(8, 101, 178)
local YELLOW, GREEN = Color3.fromRGB(227, 195, 30), Color3.fromRGB(25, 138, 80)
local GLASS, WOOD = Color3.fromRGB(4, 24, 46), Color3.fromRGB(211, 177, 143)

local W, PITCH, FLOORS = 28, 46.5, 7 -- box half-width, storey height
local TOP = PITCH * FLOORS + 0.3 -- the roof board's top

-- The boxes: one tall block (the boards hide the joins), a board on top of every storey
local body = K.module("Body")
K.box(body, "Walls", -W, W, 0, TOP - 5.1, -W, W, CARD, "smooth")
for k = 1, FLOORS do
	local t = PITCH * k
	K.box(body, "Board", -32.3, 32.3, t - 4.8, t + 0.3, -32.3, 32.3, CARD, "smooth")
	for r = 0, 3 do -- the corrugated cut edge round it: the kit's edge picture, half see-through so the board's card
		-- shows in its dark gaps (today's is a see-through zigzag in front of the card; a solid one read as a dark band)
		K.part(body, "Corrugated", Vector3.new(64.6, 3.2, 0.2), CFrame.Angles(0, r * math.pi / 2, 0) * CFrame.new(0, t - 2.25, 32.4), Color3.new(1, 1, 1), "edge").Transparency = 0.45
	end
end

-- Corner pencils (hexagons of 3 boxes, 6 across): one colour up each corner, but the back-right one is green on the
-- 2nd and 4th storeys. A bare-wood band at the foot of every storey's pencil (a sleeve a hair wider) and a cream block
-- 8 x 7.5 x 8 holding it just under each board. Corners: x, z, colour per storey.
local pencils = K.module("Pencils")
local A, PC = 3, 29.5
local S = 2 * A / math.sqrt(3)
local function hex(m, name, x, z, y0, y1, a, col)
	for r = 0, 2 do
		K.part(m, name, Vector3.new(2 * a, y1 - y0, 2 * a / math.sqrt(3)), CFrame.new(x, (y0 + y1) / 2, z) * CFrame.Angles(0, r * math.pi / 3, 0), col)
	end
end
local Y, G = YELLOW, GREEN
for _, c in ipairs({
	{ -PC, PC, { RED } }, { PC, PC, { BLUE } }, { -PC, -PC, { GREEN } }, { PC, -PC, { Y, G, Y, G, Y, Y, Y } },
}) do
	local x, z, cols = c[1], c[2], c[3]
	if #cols == 1 then hex(pencils, "Pencil", x, z, 0, TOP - 0.1, A, cols[1]) else
		local k0 = 1 -- runs of one colour share a body
		for k = 1, FLOORS do
			if k == FLOORS or cols[k + 1] ~= cols[k] then
				hex(pencils, "Pencil", x, z, PITCH * (k0 - 1), k == FLOORS and TOP - 0.1 or PITCH * k, A, cols[k]); k0 = k + 1
			end
		end
	end
	for k = 1, FLOORS do
		local b, t = PITCH * (k - 1), PITCH * k
		hex(pencils, "Wood", x, z, b == 0 and 0 or b + 0.3, b + 5, A + 0.08, WOOD)
		K.box(pencils, "Clamp", x - 4, x + 4, t - 10.3, t - 2.8, z - 4, z + 4, CREAM)
	end
end

-- The sharpened tips on the roof: hexagon points (each face a triangle of two thin wedges, like today's faceted
-- tips), wood, with a black point a hair proud over the top 4.2
local function tri(m, a, b, c, col) -- a flat triangle a-b-c from two wedges
	local ab, ac, bc = b - a, c - a, c - b
	if ab:Dot(ab) > ac:Dot(ac) and ab:Dot(ab) > bc:Dot(bc) then a, c = c, a elseif ac:Dot(ac) > bc:Dot(bc) then a, b = b, a end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local h = math.abs(ab:Dot(up))
	K.part(m, "Tip", Vector3.new(0.2, h, math.abs(ab:Dot(back))), CFrame.fromMatrix((a + b) / 2, right, up, back), col, nil, nil, "WedgePart")
	K.part(m, "Tip", Vector3.new(0.2, h, math.abs(ac:Dot(back))), CFrame.fromMatrix((a + c) / 2, -right, up, -back), col, nil, nil, "WedgePart")
end
local R0, LEAD = 2 * A / math.sqrt(3), 4.2
for _, x in ipairs({ -PC, PC }) do for _, z in ipairs({ -PC, PC }) do
	-- the wood point stops a hair under the black one, so the black covers it right to the top
	for _, c in ipairs({ { TOP, R0, WOOD, 344.85 }, { 345 - LEAD, R0 * LEAD / (345 - TOP) + 0.25, INK, 345 } }) do
		local y, apex = c[1], Vector3.new(x, c[4], z)
		for i = 0, 5 do
			local a0, a1 = math.pi / 2 + i * math.pi / 3, math.pi / 2 + (i + 1) * math.pi / 3
			tri(pencils, Vector3.new(x + c[2] * math.cos(a0), y, z + c[2] * math.sin(a0)), Vector3.new(x + c[2] * math.cos(a1), y, z + c[2] * math.sin(a1)), apex, c[3])
		end
	end
end end

-- Windows: one a wall a storey (none over the door), blue frames 2 thick standing 1.5 out, dark glass, a blue cross
local win = K.module("Windows")
local WW, WH, BORDER, PROUD = 19, 22.5, 2, 1.5
for k = 1, FLOORS do
	local y = PITCH * (k - 1) + 21.5
	for i, cf in ipairs({ K.front(0, y, W), K.right(W, y, 0), K.back(0, y, -W), K.left(-W, y, 0) }) do
		if k == 1 and i == 1 then continue end
		K.window(win, cf, WW, WH, BLUE, GLASS, BORDER, PROUD)
		K.part(win, "Bar", Vector3.new(1, WH - 2 * BORDER, 0.4), cf * CFrame.new(0, 0, PROUD + 0.3), BLUE)
		K.part(win, "Bar", Vector3.new(WW - 2 * BORDER, 1, 0.4), cf * CFrame.new(0, 0, PROUD + 0.3), BLUE)
	end
end

-- The door: a thin wood frame, the red door with two raised panels and a yellow knob, on a step of three toy bricks
-- (blue, yellow, then green with three studs), each set back from the one below
local door = K.module("Door")
for _, f in ipairs({ { -8.4, -6.9, 11, 41.5 }, { 6.9, 8.4, 11, 41.5 }, { -6.9, 6.9, 40, 41.5 } }) do
	K.box(door, "DoorFrame", f[1], f[2], f[3], f[4], W, W + 1.5, WOOD)
end
K.box(door, "Door", -6.9, 6.9, 11, 40, W, W + 0.5, RED)
for _, p in ipairs({ { 14, 24 }, { 28, 38 } }) do K.box(door, "Panel", -5.1, 5.1, p[1], p[2], W + 0.5, W + 1, RED) end
K.part(door, "Knob", Vector3.new(1.5, 1.5, 1.5), CFrame.new(4.25, 26, W + 1.25), YELLOW, nil, K.Ball)
K.box(door, "Step", -10.1, 10.1, 0, 3.6, W, 38.5, BLUE)
K.box(door, "Step", -9.1, 9.1, 3.6, 7.4, W, 36, YELLOW)
K.box(door, "Step", -8.1, 8.1, 7.4, 11, W, 34, GREEN)
for _, x in ipairs({ -5.4, 0, 5.4 }) do K.part(door, "Stud", Vector3.new(1.2, 2.8, 2.8), CFrame.new(x, 11.6, 31.5) * K.UP, GREEN, nil, K.Cyl) end

return K.finish()
