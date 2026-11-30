--!nocheck
-- Town rebuild batch 4: the pencil-case bridge from plain parts + the shared kit, instead of 16 sculpted pieces with
-- their own pictures. Run after tools/art/town_kit.luau (see its header). Builds
-- Workspace.PilotCompare.NewPencilCaseBridge at PLACE, doors facing +Z. Sizes from a ray every stud on each wall of
-- today's bridge (2026-11-30): two legs of four stacked books (green with the door, yellow, blue, red) on a tan board,
-- and the blue pencil case across the top with red end caps, yellow piping, a zipper and its pull. Planes fly under it:
-- the opening between the legs (x -51.5..51.5, y 0..95.5) stays empty, as today's.
local PLACE = CFrame.new(5700, 0.6, 5000)
K.start("NewPencilCaseBridge", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, K.C scaled per channel, two steps): today's books and case read
-- a brighter red, a golden yellow, a deep forest green and a darker royal blue than K.C, and lighter cream frames
local RED, BLUE, YELLOW, GREEN = Color3.fromRGB(212, 4, 4), Color3.fromRGB(6, 61, 136), Color3.fromRGB(244, 180, 12), Color3.fromRGB(14, 65, 33)
local CASE, STEP, DOOR = Color3.fromRGB(6, 65, 153), Color3.fromRGB(197, 48, 32), Color3.fromRGB(6, 45, 113)
local CREAM, GLASS, INK = Color3.fromRGB(246, 224, 177), Color3.fromRGB(0, 22, 118), K.C.ink
local PAGE = Color3.fromRGB(236, 228, 205) -- the books' page edges: whiter than the cream frames
local BOARD = Color3.fromRGB(180, 138, 99) -- the tan board under each leg (matched in town: browner than the pavement)
local JOINT = Color3.fromRGB(90, 78, 66) -- the shadowed crease between two books
local ZIP = Color3.fromRGB(205, 205, 210) -- zipper slider and pull (the strip itself is darker, as today's)

-- an upright box from two x ends in any order (the -X leg is the +X one mirrored)
local function bx(m, name, xa, xb, y0, y1, z0, z1, c, kind)
	return K.box(m, name, math.min(xa, xb), math.max(xa, xb), y0, y1, z0, z1, c, kind)
end
-- a four-pane window: cream frame, navy glass, cream cross
local function window(m, cf, w, h, border, proud)
	K.window(m, cf, w, h, CREAM, GLASS, border, proud)
	K.part(m, "Bar", Vector3.new(1.2, h - 2 * border, 0.3), cf * CFrame.new(0, 0, proud + 0.35), CREAM)
	K.part(m, "Bar", Vector3.new(w - 2 * border, 1.2, 0.3), cf * CFrame.new(0, 0, proud + 0.35), CREAM)
end

-- The legs: books 39 wide (x 51.5..90.5) and 38 deep, a 1-stud crease between them, each with two cream bands on the
-- front and back, a window front and back (the green one has the door at the front and none at the back) and its
-- page edges showing on the outer side inside a raised cover lip
local Z0, Z1 = -24.9, 13.4 -- back and front faces of the books
local BOOKS = { { 5, 28.5, GREEN, 0 }, { 28.5, 50.5, YELLOW, 39 }, { 50.5, 73.5, BLUE, 61.5 }, { 73.5, 95.5, RED, 84.5 } }
-- inner-face panels by leg (-1 left, 1 right) and book (1 green .. 4 red): left = tan on blue, pages on yellow;
-- right = red on blue, navy on yellow (review 2026-11-30); matched in town in one step (they sit in the legs' shade)
local INNER = { [-1] = { nil, PAGE, Color3.fromRGB(138, 108, 117) }, [1] = { nil, Color3.fromRGB(4, 36, 81), Color3.fromRGB(188, 6, 6) } }
for _, sx in ipairs({ -1, 1 }) do
	local leg = K.module(sx > 0 and "LegRight" or "LegLeft")
	local X = function(x) return sx * x end
	bx(leg, "Board", X(51.5), X(90.5), 0, 5, Z0 - 0.5, Z1 + 0.5, BOARD)
	bx(leg, "Crease", X(52.5), X(89.5), 5, 95.5, Z0 + 1, Z1 - 1, JOINT)
	for i, b in ipairs(BOOKS) do
		local y0, y1, c, wy = b[1] + (i > 1 and 0.5 or 0), b[2] - (i < #BOOKS and 0.5 or 0), b[3], b[4]
		bx(leg, "Book", X(51.5), X(89.7), y0, y1, Z0, Z1, c)
		bx(leg, "Pages", X(89.7), X(90), y0 + 2, y1 - 2, Z0 + 2, Z1 - 2, PAGE)
		bx(leg, "Lip", X(89.7), X(90.5), y1 - 2, y1, Z0, Z1, c)
		bx(leg, "Lip", X(89.7), X(90.5), y0, y0 + 2, Z0, Z1, c)
		bx(leg, "Lip", X(89.7), X(90.5), y0 + 2, y1 - 2, Z0, Z0 + 2, c)
		bx(leg, "Lip", X(89.7), X(90.5), y0 + 2, y1 - 2, Z1 - 2, Z1, c)
		for _, s in ipairs({ { 54, 58 }, { 84, 88 } }) do
			bx(leg, "Band", X(s[1]), X(s[2]), y0, y1, Z1, Z1 + 0.2, CREAM)
			bx(leg, "Band", X(s[1]), X(s[2]), y0, y1, Z0 - 0.2, Z0, CREAM)
		end
		local inner = INNER[sx][i] -- today's inner faces (seen flying under) carry a panel inside the cover rim on two books
		if inner then bx(leg, "InnerPanel", X(51.3), X(51.5), y0 + 2, y1 - 2, Z0 + 2, Z1 - 2, inner) end
		if wy > 0 then
			window(leg, K.front(X(71.5), wy, Z1), 12, 15, 1.8, 1.5)
			window(leg, K.back(X(71.5), wy, Z0), 12, 15, 1.8, 1.5)
		end
	end
	-- door: cream frame, blue door with a split and a yellow knob (on its +X side on both legs, as today's)
	bx(leg, "DoorFrame", X(63.5), X(77.5), 5, 25, Z1, Z1 + 1, CREAM)
	bx(leg, "Door", X(65.5), X(75.5), 5, 23, Z1 + 1, Z1 + 1.3, DOOR)
	bx(leg, "DoorSplit", X(70.35), X(70.65), 5, 23, Z1 + 1.3, Z1 + 1.4, INK)
	K.part(leg, "Knob", Vector3.new(2, 2, 2), CFrame.new(X(70.5) + 3, 14, Z1 + 1.6), YELLOW, nil, K.Ball)
	-- the red toy-brick step in front of the door: a low front tier and a taller back tier, three studs on each
	K.brick(leg, X(70.5), 0.5, Z1 + 10.25, 14, 6, 5.5, STEP, 3, 1)
	K.brick(leg, X(70.5), 0.5, Z1 + 4, 14, 9, 7, STEP, 3, 1)
end

-- The pencil case: a blue rounded box across the top (x -83..83), top edges rounder than the bottom ones as today's;
-- its section from the side scan: y 95.5..138.5, z -25.9..15.4
local CY0, CY1, CZ0, CZ1 = 95.5, 138.5, -25.9, 15.4
local case = K.module("Case")
-- one rounded slab across x0..x1, `i` in from the case's section (corner radii 10 below, 14 above)
local function slab(name, x0, x1, i, c)
	local y0, y1, z0, z1 = CY0 + i, CY1 - i, CZ0 + i, CZ1 - i
	local rb, rt = math.max(10 - i, 2), math.max(14 - i, 2)
	K.box(case, name, x0, x1, y0 + rb, y1 - rt, z0, z1, c)
	K.box(case, name, x0, x1, y0, y1 - rt, z0 + rb, z1 - rb, c)
	K.box(case, name, x0, x1, y1 - rt, y1, z0 + rt, z1 - rt, c)
	for _, k in ipairs({ { y0 + rb, z0 + rb, rb }, { y0 + rb, z1 - rb, rb }, { y1 - rt, z0 + rt, rt }, { y1 - rt, z1 - rt, rt } }) do
		K.part(case, name, Vector3.new(x1 - x0, 2 * k[3], 2 * k[3]), CFrame.new((x0 + x1) / 2, k[1], k[2]), c, nil, K.Cyl)
	end
end
slab("Body", -82.2, 82.2, 0, CASE)
for _, sx in ipairs({ -1, 1 }) do -- yellow seam, then the red cap in four steps out to a rounded end
	local function sl(name, a, b, i, c) slab(name, math.min(sx * a, sx * b), math.max(sx * a, sx * b), i, c) end
	sl("Seam", 82.2, 84.2, -0.9, YELLOW)
	sl("Cap", 84.2, 87, 0, RED)
	sl("Cap", 87, 89, 1.2, RED)
	sl("Cap", 89, 90.5, 3, RED)
	sl("Cap", 90.5, 91.5, 6, RED)
end
-- yellow piping along the four long edges (on each corner's curve, a little up and down from the faces)
for _, k in ipairs({ { CY0 + 10, CZ0 + 10, 10, -1, -1, 55 }, { CY0 + 10, CZ1 - 10, 10, -1, 1, 55 },
	{ CY1 - 14, CZ0 + 14, 14, 1, -1, 50 }, { CY1 - 14, CZ1 - 14, 14, 1, 1, 50 } }) do
	local a = math.rad(k[6])
	K.part(case, "Piping", Vector3.new(164.4, 2.6, 2.6), CFrame.new(0, k[1] + k[4] * k[3] * math.sin(a), k[2] + k[5] * k[3] * math.cos(a)), YELLOW, nil, K.Cyl)
end
-- windows: three on the front and three on the back, 20 x 19
for _, x in ipairs({ -49.5, -2, 48.5 }) do window(case, K.front(x, 115.2, CZ1), 20, 19, 2.4, 0.8) end
for _, x in ipairs({ -51.5, -2, 48.5 }) do window(case, K.back(x, 115.2, CZ0), 20, 19, 2.4, 0.8) end
-- zipper along the top, its slider near the right end and the pull tab hanging down the front, leaning out
K.box(case, "Zipper", -80, 80, CY1 - 0.4, CY1 + 0.5, -4, 4, Color3.fromRGB(120, 120, 125))
K.box(case, "ZipLine", -80, 80, CY1 + 0.5, CY1 + 0.6, -0.3, 0.3, INK)
K.box(case, "Slider", 72.5, 79.5, CY1 - 3, CY1 + 1.8, -2, 9, ZIP)
local tab = CFrame.new(76, 131.5, 15.2) * CFrame.Angles(math.rad(-33), 0, 0)
K.part(case, "PullTab", Vector3.new(6, 14, 1.4), tab * CFrame.new(0, 1.5, 0), ZIP)
K.part(case, "PullTab", Vector3.new(1.4, 6, 6), tab * CFrame.new(0, -5.5, 0) * K.OUT, ZIP, nil, K.Cyl)

return K.finish()
