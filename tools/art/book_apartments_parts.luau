--!nocheck
-- Town rebuild batch 2: the book apartments from plain parts (plain plastic: today's is glossy paint), instead of 16
-- sculpted pieces with their own pictures. Run after tools/art/town_kit.luau (see its header). Builds
-- Workspace.PilotCompare.NewBookApartments at PLACE, door facing +Z. Sizes measured in Studio from today's building
-- (a ray every stud on each wall and a height map from above, 2026-11-30): a grey plinth; four books lying flat
-- (red, blue, green, yellow from the ground), each a cream page block with thin page stripes between two coloured
-- covers, with coloured spine ends standing out at its spine corners; windows on the page faces, the door and toy-brick
-- steps, two green planters, a stacked toy-brick column at each front corner of the red book, the red ribbon bookmark
-- down the front, and on the roof a toy brick on each corner and a green baseplate with three bushes.
local PLACE = CFrame.new(3500, 0.6, 2200)
K.start("NewBookApartments", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel; lessons: match colours in town).
-- Today's covers, pages and toy bricks are glossy paint, so all are plain plastic (a cardboard picture made the pages tan
-- and the covers 25-45% too dark); K.C's red, blue, green, yellow, cream and glass read 10-45% off here.
local RED, BLUE, GREEN, YELLOW = Color3.fromRGB(203, 14, 12), Color3.fromRGB(7, 56, 138), Color3.fromRGB(8, 100, 14), Color3.fromRGB(235, 178, 10)
local CREAM, GLASS = Color3.fromRGB(240, 220, 179), Color3.fromRGB(3, 66, 145)
local PAGES = Color3.fromRGB(223, 206, 171) -- the page block, a little darker than the window frames
local GREY, DOOR, KNOB = Color3.fromRGB(117, 104, 90), Color3.fromRGB(103, 63, 34), Color3.fromRGB(227, 190, 24)
local LEAF, LEAF2 = Color3.fromRGB(4, 90, 6), Color3.fromRGB(6, 112, 8)
local function deco(p) p.CanCollide = false; return p end
local function dark(c, k) return Color3.new(c.R * k, c.G * k, c.B * k) end
-- a stud standing up from y0 (d across, half as tall)
local function stud(m, x, y0, z, d, color)
	return deco(K.part(m, "Stud", Vector3.new(d * 0.5, d, d), CFrame.new(x, y0 + d * 0.25, z) * K.UP, color, nil, K.Cyl))
end
-- a stud on a wall facing +Z (cf = wall frame at the stud's foot)
local function wallStud(m, cf, d, color)
	return deco(K.part(m, "Stud", Vector3.new(d * 0.5, d, d), cf * CFrame.new(0, 0, d * 0.25) * K.OUT, color, nil, K.Cyl))
end

-- the ground slab
local base = K.module("Base")
K.box(base, "Plinth", -91.4, 90, 0, 10, -85.7, 71.7, GREY)

-- BOOKS: y0 bottom cover, y1 pages start, y2 pages end, y3 top cover; page block x0..x1 (z -77.7..55 on all); covers
-- stand 3 out round the pages; spine ends (x0, x1, z0, z1, round) at the spine corners, the book's full height,
-- rounded top and bottom on their outer side: "-x"/"+x" where the spine runs along Z (seen curling on the front and
-- back), "-z" where it runs along X (the red book's back, seen curling on the sides)
local PZ0, PZ1 = -77.7, 55
local BOOKS = {
	{ "Red", RED, 10, 17.5, 57.5, 64.5, -83, 85, { { 79, 90, -84.2, -72, "-z" }, { -87.4, -75, -84.2, -72, "-z" } } },
	{ "Blue", BLUE, 64.5, 72, 110, 117.5, -85, 78.5, { { -90.4, -77, 48.5, 59.7, "-x" }, { -90.4, -78, -83.2, -71, "-x" } } },
	{ "Green", GREEN, 117.5, 125, 164, 171.5, -82, 86, { { -85, -72, 54, 62, "-x" }, { -85.2, -74, -83.2, -72, "-x" }, { 81, 91.5, -83.2, -73, "-z" } } },
	{ "Yellow", YELLOW, 171.5, 179, 217, 224, -84.5, 79, { { -90, -77, 50, 59.7, "-x" }, { -90, -78, -83.2, -71, "-x" } } },
}
for _, b in ipairs(BOOKS) do
	local m = K.module(b[1] .. "Book")
	local col, y0, y1, y2, y3, x0, x1 = b[2], b[3], b[4], b[5], b[6], b[7], b[8]
	K.box(m, "Pages", x0, x1, y1, y2, PZ0, PZ1, PAGES)
	-- page edges: three faint lines round the block (more read as house siding; review 2026-12-01)
	for k = 1, 3 do
		local y = y1 + k * (y2 - y1) / 4
		deco(K.box(m, "PageLine", x0 - 0.1, x1 + 0.1, y - 0.15, y + 0.15, PZ0 - 0.1, PZ1 + 0.1, dark(PAGES, 0.94)))
	end
	K.box(m, "Cover", x0 - 3, x1 + 3, y0, y1, PZ0 - 3, PZ1 + 3, col)
	K.box(m, "Cover", x0 - 3, x1 + 3, y2, y3, PZ0 - 3, PZ1 + 3, col)
	for _, s in ipairs(b[9]) do -- a flat box plus one cylinder per rounded edge, as the garden's spines
		local r = 4.5
		if s[5] == "-z" then
			K.box(m, "SpineEnd", s[1], s[2], y0, y3, s[3] + r, s[4], col)
			K.box(m, "SpineEnd", s[1], s[2], y0 + r, y3 - r, s[3], s[3] + r, col)
			for _, y in ipairs({ y0 + r, y3 - r }) do
				K.part(m, "SpineRound", Vector3.new(s[2] - s[1], 2 * r, 2 * r), CFrame.new((s[1] + s[2]) / 2, y, s[3] + r), col, nil, K.Cyl)
			end
		else
			local xo = s[5] == "-x" and s[1] or s[2]
			local xm = s[5] == "-x" and xo + r or xo - r
			K.box(m, "SpineEnd", math.min(xm, s[5] == "-x" and s[2] or s[1]), math.max(xm, s[5] == "-x" and s[2] or s[1]), y0, y3, s[3], s[4], col)
			K.box(m, "SpineEnd", math.min(xo, xm), math.max(xo, xm), y0 + r, y3 - r, s[3], s[4], col)
			for _, y in ipairs({ y0 + r, y3 - r }) do
				K.part(m, "SpineRound", Vector3.new(s[4] - s[3], 2 * r, 2 * r), CFrame.new(xm, y, (s[3] + s[4]) / 2) * CFrame.Angles(0, math.pi / 2, 0), col, nil, K.Cyl)
			end
		end
	end
	-- cream tape folded over each cover corner (the blue book's is pale blue, as today's); where a spine end stands on
	-- the corner the tape sits just inside it, on the front or back
	local tape = b[1] == "Blue" and Color3.fromRGB(170, 190, 205) or CREAM
	for _, cx in ipairs({ x0 - 3, x1 + 3 }) do
		for _, cz in ipairs({ PZ0 - 3, PZ1 + 3 }) do
			local sx, sz = cx > 0 and -1 or 1, cz > 0 and -1 or 1 -- inward
			local xa = cx - 0.2 * sx
			for _, sp in ipairs(b[9]) do
				if cx >= sp[1] - 4 and cx <= sp[2] + 4 and cz >= sp[3] - 4 and cz <= sp[4] + 4 then xa = sx > 0 and sp[2] or sp[1] end
			end
			for _, yy in ipairs({ { y0, y1 }, { y2, y3 } }) do
				deco(K.box(m, "Tape", math.min(xa, xa + 7 * sx), math.max(xa, xa + 7 * sx), yy[1] - 0.2, yy[2] + 0.2,
					math.min(cz - 0.2 * sz, cz + 7 * sz), math.max(cz - 0.2 * sz, cz + 7 * sz), tape))
			end
		end
	end
end

-- Windows: 25-27 wide cream frames (3.5 thick) with blue glass, the same heights on every face of a book
local win = K.module("Windows")
local GLINT = Color3.fromRGB(100, 155, 230)
local function wnd(cf, w, h) -- frames as thick as today's; one light streak across the glass, inside the pane, as today's
	K.window(win, cf, w, h, CREAM, GLASS, 3.5, 1.5)
	deco(K.part(win, "Glint", Vector3.new(1, 10, 0.1), cf * CFrame.new(-1.5, 1, 1.75) * CFrame.Angles(0, 0, math.rad(-40)), GLINT))
end
local B = { Red = BOOKS[1], Blue = BOOKS[2], Green = BOOKS[3], Yellow = BOOKS[4] }
for _, x in ipairs({ -41.5, 41.5 }) do wnd(K.front(x, 37.5, PZ1), 25, 25) end
for _, x in ipairs({ -46.4, -9.4, 28.6 }) do wnd(K.front(x, 90.5, PZ1), 26, 25) end
for _, x in ipairs({ -39.9, -0.4, 38.6 }) do wnd(K.front(x, 144.5, PZ1), 26, 25) end
for _, x in ipairs({ -44.9, -6.4, 29.1 }) do wnd(K.front(x, 198, PZ1), 26, 26) end
-- sides: two a book on the blue, green and yellow books (the red book's sides are plain)
for _, r in ipairs({ { "Blue", 90.5, { 13.2, -31.3 } }, { "Green", 144.5, { 7.2, -34.8 } }, { "Yellow", 198, { 14.7, -27.3 } } }) do
	local b = B[r[1]]
	for _, z in ipairs(r[3]) do wnd(K.right(b[8], r[2], z), 26, 25) end
	for _, z in ipairs({ 10.8, -33.2 }) do wnd(K.left(b[7], r[2], z), 27, 25) end
end
-- back: two a book, painted flat today (frames barely stand out)
for _, y in ipairs({ 37.5, 90.5, 144.5, 198 }) do
	for _, x in ipairs({ -36, 36 }) do K.window(win, K.back(x, y, PZ0), 24, 25, CREAM, GLASS, 2.5, 0.4) end
end
K.box(win, "BackRibbon", -9, -6, 187, 211, PZ0 - 1.5, PZ0, YELLOW) -- a thin bookmark between the yellow book's back windows

-- Door: brown in a cream frame standing out, a yellow knob
local door = K.module("Door")
K.box(door, "DoorFrame", -16, 15.5, 17.5, 57.5, PZ1 - 0.5, PZ1 + 3.5, CREAM)
K.box(door, "Door", -10.5, 10, 17.5, 53, PZ1 + 3.5, PZ1 + 4.1, DOOR)
for _, px in ipairs({ { -8, -1.5 }, { 1, 7.5 } }) do
	for _, py in ipairs({ { 21, 33 }, { 36, 50 } }) do deco(K.box(door, "DoorPanel", px[1], px[2], py[1], py[2], PZ1 + 4.1, PZ1 + 4.3, dark(DOOR, 0.75))) end
end
K.part(door, "Knob", Vector3.new(2.6, 2.6, 2.6), K.front(6.5, 34, PZ1 + 4.6), KNOB, nil, K.Ball)

-- Steps: a big red toy brick on the ground, a yellow plate on it, a blue plate on top (studs on each)
local steps = K.module("Steps")
K.box(steps, "Brick", -29, 30, 0, 10, 71.7, 85.7, RED)
K.box(steps, "Plate", -29, 30, 10, 13, 62, 78.2, YELLOW)
K.box(steps, "Plate", -23, 24, 13, 17.5, 57.5, 72, BLUE)
for i = 0, 5 do
	local x = -24 + i * 9.6
	stud(steps, x, 10, 82, 4.5, RED)
	stud(steps, x, 13, 75.5, 4.5, YELLOW)
end
for i = 0, 4 do
	stud(steps, -19 + i * 9.6, 17.5, 68.5, 4.5, BLUE); stud(steps, -19 + i * 9.6, 17.5, 61.5, 4.5, BLUE)
end

-- Planters: green toy boxes on the plinth either side of the steps, each with a round bush
local plant = K.module("Planters")
for _, sx in ipairs({ -1, 1 }) do
	local cx = sx * 50.5
	K.box(plant, "Planter", cx - 10, cx + 10, 10, 19, 56, 70.2, GREEN)
	K.part(plant, "Bush", Vector3.new(13, 13, 13), CFrame.new(cx, 24, 63), LEAF, nil, K.Ball)
	for k = 0, 3 do
		local a = k * math.pi / 2 + 0.6
		K.part(plant, "Bush", Vector3.new(8, 8, 8), CFrame.new(cx + 5 * math.cos(a), 21.5, 63 + 5 * math.sin(a)), LEAF2, nil, K.Ball)
	end
end

-- Brick columns at the red book's front corners: four toy bricks stacked, their studs facing out
local cols = K.module("BrickColumns")
for _, c in ipairs({ { -83, -70, 47, -77, RED }, { 72, 87, 46, 79.5, BLUE } }) do
	K.box(cols, "Column", c[1], c[2], 10, 59, c[3], 61.2, c[5])
	for j, y in ipairs({ 16, 28.5, 41, 54 }) do
		wallStud(cols, K.front(c[4], y, 61.2), 6.5, c[5])
		if j < 4 then deco(K.box(cols, "Joint", c[1] - 0.1, c[2] + 0.1, y + 6, y + 6.4, c[3] - 0.1, 61.3, dark(c[5], 0.75))) end
	end
end

-- Ribbon bookmark: red, from the roof down the front to a swallow tail over the blue book
local rib = K.module("Ribbon")
K.box(rib, "Ribbon", 48, 65, 93, 224.6, 58, 59.7, RED)
K.box(rib, "RibbonTop", 48, 65, 224, 224.6, 44.5, 59.7, RED) -- folded over the roof, back under the blue corner brick
deco(K.box(rib, "Tape", 41, 50, 224, 224.8, 47, 55, CREAM))
K.part(rib, "RibbonTail", Vector3.new(1.7, 9, 8.5), CFrame.fromMatrix(Vector3.new(52.25, 88.5, 58.85), Vector3.new(0, 0, -1), Vector3.new(0, -1, 0)), RED, nil, nil, "WedgePart")
K.part(rib, "RibbonTail", Vector3.new(1.7, 9, 8.5), CFrame.fromMatrix(Vector3.new(60.75, 88.5, 58.85), Vector3.new(0, 0, 1), Vector3.new(0, -1, 0)), RED, nil, nil, "WedgePart")

-- Roof: a toy brick on each corner and a green baseplate with three bushes
local roof = K.module("Roof")
for _, c in ipairs({ { -70, 44, RED }, { 70, 41, BLUE }, { 70, -66, GREEN }, { -70, -66, YELLOW } }) do
	K.brick(roof, c[1], 224, c[2], 18, 10, 18, c[3])
end
K.box(roof, "Baseplate", -47, 47, 224, 232.5, -51, -19, GREEN)
local BUSH = { { -31, -36, 259, 31 }, { 0, -34, 258, 31 }, { 31, -34, 256, 31 } } -- x, z, top, across
for _, z in ipairs({ -47.5, -22.5 }) do
	for i = 0, 8 do
		local x, hidden = -44 + i * 11, false
		for _, b in ipairs(BUSH) do if (x - b[1]) ^ 2 + (z - b[2]) ^ 2 < (b[4] / 2) ^ 2 then hidden = true end end
		if not hidden then stud(roof, x, 232.5, z, 5, GREEN) end
	end
end
for _, b in ipairs(BUSH) do -- a big ball, a ring of six, one on top and four lumps: a clump as wide as today's
	local d = b[4] * 0.7
	local yc = b[3] - d / 2 - 3
	K.part(roof, "Bush", Vector3.new(d, d, d), CFrame.new(b[1], yc, b[2]), LEAF, nil, K.Ball)
	K.part(roof, "Bush", Vector3.new(d * 0.5, d * 0.5, d * 0.5), CFrame.new(b[1] + 1, b[3] - d * 0.25, b[2]), LEAF2, nil, K.Ball)
	for k = 0, 5 do
		local a = k * math.pi / 3 + 0.4
		K.part(roof, "Bush", Vector3.new(d * 0.6, d * 0.6, d * 0.6), CFrame.new(b[1] + d * 0.42 * math.cos(a), yc - d * 0.1, b[2] + d * 0.42 * math.sin(a)), LEAF2, nil, K.Ball)
	end
	for k = 0, 3 do -- small lumps on top, so the clump reads bumpy like today's
		local a = k * math.pi / 2 + 1.2
		K.part(roof, "Bush", Vector3.new(d * 0.3, d * 0.3, d * 0.3), CFrame.new(b[1] + d * 0.3 * math.cos(a), yc + d * 0.32, b[2] + d * 0.3 * math.sin(a)), LEAF2, nil, K.Ball)
	end
end

return K.finish()
