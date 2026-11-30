--!nocheck
-- Town rebuild batch 2: the book-stack garden from plain parts + the shared materials, instead of 16 sculpted pieces
-- with their own pictures. Run after tools/art/town_kit.luau (see its header). Builds
-- Workspace.PilotCompare.NewBookStackGarden at PLACE, door facing +Z. Sizes measured in Studio from today's building
-- (a ray every stud on each wall, 2026-11-30): eight books lying flat (a red one with the door, a thin blue one, then
-- green, yellow, red, blue, green, yellow), spines to the front with two windows each, cream page edges with the coloured
-- covers standing out on the sides and back (two windows a side on every book, none on the back), the door and its
-- three steps, the corrugated cardboard roof board and the four green toy bricks on its corners (today's water tank was
-- removed in its touch-up, so there is none).
local PLACE = CFrame.new(5700, 0.6, 2200)
K.start("NewBookStackGarden", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel): the book cloth's red, green and
-- blue, the cream and the glass read 10-40% off with K.C's, so they have their own; yellow warmed after review.
local RED, YELLOW = Color3.fromRGB(166, 24, 16), Color3.fromRGB(235, 180, 15) -- review: K.C yellow read a touch lemon
local GREEN, BLUE = Color3.fromRGB(26, 90, 40), Color3.fromRGB(28, 59, 131) -- darker cloth than the toy bricks
local BRICK = Color3.fromRGB(35, 101, 24) -- the green toy bricks on the roof
local CREAM, GLASS = Color3.fromRGB(234, 224, 197), Color3.fromRGB(0, 46, 160) -- frames: a little lighter than the pages
local GLINT = Color3.fromRGB(90, 145, 225) -- one thin light-blue shine across each pane
local CARD = Color3.fromRGB(211, 160, 120)
local PAGE = Color3.fromRGB(228, 216, 189) -- page edges, plain plastic
local LINE = PAGE:Lerp(Color3.new(), 0.065) -- faint page lines: today's page sides read as plain paper
local function deco(p) p.CanCollide = false; return p end

-- Plan: pages x +-48, z -52.5..31; covers stand 2 out on the sides and 1 at the back (x +-50, z -53.5..33.8); the spine
-- fills the front to z 38.3 (39.3 on the door book), rounded top and bottom with a cylinder of radius r along X.
local PX, PZ0, PZ1 = 48, -52.5, 31
local CX, CZ0, CZ1 = 50, -53.5, 33.8
local SX = 47.8 -- spine cylinders stop just inside the page sides, so their back halves stay hidden in the pages

-- one book: y0..y1, colour, spine front zf, bottom/top rounding radii (0 = flat), cover thicknesses (bottom, top)
local function book(name, y0, y1, col, zf, rb, rt, cb, ct)
	local m = K.module(name)
	K.box(m, "Pages", -PX, PX, y0 + cb, y1 - ct, PZ0, PZ1, PAGE)
	if cb > 0 then K.box(m, "Cover", -CX, CX, y0, y0 + cb, CZ0, CZ1, col) end
	if ct > 0 then K.box(m, "Cover", -CX, CX, y1 - ct, y1, CZ0, CZ1, col) end
	-- page lines on the page edges (back and both sides), CanCollide false
	local p0, p1 = y0 + cb, y1 - ct
	local n = math.min(3, math.max(1, math.floor((p1 - p0) / 8))) -- 2-3 a book
	for i = 1, n do
		local y = p0 + i * (p1 - p0) / (n + 1)
		deco(K.box(m, "PageLine", -PX - 0.08, PX + 0.08, y - 0.15, y + 0.15, PZ0 - 0.08, PZ1 - 0.5, LINE))
	end
	-- the spine: a flat middle, a cylinder for each rounded edge, and the corners wrapping round the sides
	K.box(m, "Spine", -SX, SX, y0 + rb, y1 - rt, PZ1 - 0.5, zf, col)
	if rb > 0 then K.part(m, "SpineRound", Vector3.new(2 * SX, 2 * rb, 2 * rb), CFrame.new(0, y0 + rb, zf - rb), col, nil, K.Cyl) end
	if rt > 0 then K.part(m, "SpineRound", Vector3.new(2 * SX, 2 * rt, 2 * rt), CFrame.new(0, y1 - rt, zf - rt), col, nil, K.Cyl) end
	for _, s in ipairs({ -1, 1 }) do
		local a, b = s < 0 and -CX or SX, s < 0 and -SX or CX
		K.box(m, "SpineSide", a, b, y0 + cb, y1 - ct, PZ1 - 0.5, zf - 1.5, col) -- between the flat middle and the rounds
	end
	return m
end

-- The stack (seams measured on the front; the books lean a stud or two, so the sides differ a little)
local ZF = 38.3
book("Book1Red", 0, 32, RED, 39.3, 8, 0, 5.5, 0) -- the door book: its top sits flat under the thin blue book
local thin = K.module("Book2BlueThin") -- covers only: no pages show, it stands out a little more
K.box(thin, "Cover", -CX - 0.5, CX + 0.5, 32, 39.5, CZ0, CZ1, BLUE)
K.box(thin, "Spine", -SX, SX, 32, 35.5, PZ1 - 0.5, 38, BLUE)
K.part(thin, "SpineRound", Vector3.new(2 * SX, 8, 8), CFrame.new(0, 35.5, 34), BLUE, nil, K.Cyl)
local books = {
	{ "Book3Green", 39.5, 65, GREEN }, { "Book4Yellow", 65, 91, YELLOW }, { "Book5Red", 91, 116.5, RED },
	{ "Book6Blue", 116.5, 142.5, BLUE }, { "Book7Green", 142.5, 168, GREEN }, { "Book8Yellow", 168, 194, YELLOW },
}
for _, b in ipairs(books) do book(b[1], b[2], b[3], b[4], ZF, 9, 9, 2.75, 2.75) end

-- Windows: thick cream frames (as today's), blue glass with a white shine across. Two on every spine, two on each side
-- of every book; none on the back.
local win = K.module("Windows")
local function window(cf, w, h)
	K.window(win, cf, w, h, CREAM, GLASS, 3)
	local l = ((math.min(w, h) - 6) * 1.41 - 2.1) * 0.75 -- inside the pane
	deco(K.part(win, "Glint", Vector3.new(l, 0.8, 0.1), cf * CFrame.new(0, 0, 1.95) * CFrame.Angles(0, 0, math.pi / 4), GLINT))
end
for _, y in ipairs({ 52.4, 78.4, 104.4, 129.4, 155.4, 180.4 }) do
	for _, x in ipairs({ -21.5, 21.5 }) do window(K.front(x, y, ZF - 0.7), 15, 13) end
	for _, z in ipairs({ 9, -24.25 }) do
		window(K.right(PX, y, z), 14, 13)
		window(K.left(-PX, y, z), 14, 13)
	end
end
for _, x in ipairs({ -29, 29 }) do window(K.front(x, 21, 39), 14, 14) end
for _, z in ipairs({ 9, -24.25 }) do
	window(K.right(PX, 21, z), 14, 14)
	window(K.left(-PX, 21, z), 14, 14)
end

-- Door: red in a cream frame, a yellow knob; three steps (blue, yellow, red) as chunky as today's
local door = K.module("Door")
K.part(door, "DoorFrame", Vector3.new(20, 22, 1.2), K.front(0, 24, 39.2), CREAM)
K.part(door, "Door", Vector3.new(13, 19, 1.4), K.front(0, 22.5, 39.2), RED)
K.part(door, "Knob", Vector3.new(2.6, 2.6, 2.6), K.front(4, 21, 40.3), YELLOW, nil, K.Ball)
K.box(door, "Step", -15.5, 15.5, 0, 6, 33, 54.8, BLUE)
K.box(door, "Step", -13, 13, 6, 9, 33, 50.8, YELLOW)
K.box(door, "Step", -11, 11, 9, 13, 33, 46.8, RED)

-- Roof: one corrugated cardboard board, a green 2 x 2 toy brick on each corner
local roof = K.module("Roof")
K.ledge(roof, -54, 54, 194, 200, -55, 40.8, CARD, 3, 196)
for _, c in ipairs({ { -40, 28.2 }, { 40, 28.2 }, { 40, -42 }, { -40, -42 } }) do
	K.brick(roof, c[1], 200, c[2], 19, 9, 19, BRICK)
end

return K.finish()
