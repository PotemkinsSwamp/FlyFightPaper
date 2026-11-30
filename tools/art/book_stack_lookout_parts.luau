--!nocheck
-- Town rebuild batch 2: the book-stack lookout from plain parts + the shared materials, instead of 8 sculpted pieces
-- with their own pictures. Run after tools/art/town_kit.luau (see its header). Builds
-- Workspace.PilotCompare.NewBookStackLookout at PLACE, door facing +Z. Sizes measured in Studio from today's building
-- (a ray every stud on each wall, 2026-11-30): six books lying flat (red with the door, blue, green, yellow, red, blue),
-- rounded spines to the front with two windows each, cream page edges with the coloured covers standing out on the
-- sides and back (two windows on the back of every book, none on the sides), the door and its three steps, a
-- wood-coloured ruler with tick marks laid on top, and the red brick lookout house on it (a window on each wall)
-- with a yellow 4 x 4 studded toy brick for its roof.
local PLACE = CFrame.new(4600, 0.6, 2900)
K.start("NewBookStackLookout", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel). Started from the book-stack
-- garden's book colours; this building's own pictures read brighter red, more orange yellow, lighter cream frames and
-- glass, so it has its own. The house's red and blue are the water tower's toy-brick colours (within 5%).
local RED, YELLOW = Color3.fromRGB(206, 24, 16), Color3.fromRGB(218, 165, 24)
local GREEN, BLUE = Color3.fromRGB(26, 88, 40), Color3.fromRGB(28, 66, 155)
local CREAM, GLASS = Color3.fromRGB(255, 248, 224), Color3.fromRGB(0, 73, 155) -- window frames (lighter than the pages), panes
local GLINT = Color3.fromRGB(110, 165, 235) -- one thin light streak across each pane (batch 2 review)
local PAGE = Color3.fromRGB(240, 234, 208) -- page edges
local LINE = PAGE:Lerp(Color3.new(), 0.065) -- thin page lines on the page edges, a shade darker
-- its own: the ruler and its tick marks (no K.C colour is wood). The ruler is plain plastic: in the shared wood
-- material it read 25% too dark in town even at full colour. The lookout house is bright toy brick.
local WOOD, TICK, NOTCH = Color3.fromRGB(240, 160, 80), Color3.fromRGB(92, 56, 28), Color3.fromRGB(170, 110, 55)
local BRICK, TOYBLUE, TOYGLASS = Color3.fromRGB(203, 28, 18), K.C.blue, Color3.fromRGB(3, 78, 153)
local CAP = Color3.fromRGB(232, 188, 24) -- the yellow toy-brick roof
local function deco(p) p.CanCollide = false; return p end

-- Plan: pages x -51.5..49, z -37.9..16; covers stand out 3.5 on the left, 1.5 on the right and 2 at the back
-- (x -55..50.5, z -39.9..21); the spine (front z 27) spans the covers' width, rounded top and bottom by a cylinder of
-- radius R along X, so the sides show the coloured spine wrapping round the front end.
local PX0, PX1, PZ0, PZ1 = -51.5, 49, -37.9, 16
local CX0, CX1, CZ0, CZ1 = -55, 50.5, -39.9, 21
local ZF, R, CT = 27, 6, 2.75

local function book(name, y0, y1, col)
	local m = K.module(name)
	K.box(m, "Pages", PX0, PX1, y0 + CT, y1 - CT, PZ0, PZ1, PAGE)
	K.box(m, "Cover", CX0, CX1, y0, y0 + CT, CZ0, CZ1, col)
	K.box(m, "Cover", CX0, CX1, y1 - CT, y1, CZ0, CZ1, col)
	for i = 1, 2 do -- page lines on the back and both sides
		local y = y0 + CT + i * (y1 - y0 - 2 * CT) / 3
		deco(K.box(m, "PageLine", PX0 - 0.08, PX1 + 0.08, y - 0.15, y + 0.15, PZ0 - 0.08, ZF - 2 * R - 0.5, LINE))
	end
	K.box(m, "Spine", CX0, CX1, y0 + R, y1 - R, ZF - 2 * R, ZF, col)
	for _, y in ipairs({ y0 + R, y1 - R }) do
		K.part(m, "SpineRound", Vector3.new(CX1 - CX0, 2 * R, 2 * R), CFrame.new((CX0 + CX1) / 2, y, ZF - R), col, nil, K.Cyl)
	end
end
local H = 134 / 6 -- six books of equal height (seams measured at 22.5, 44, 66.5, 88.5, 110.5, 134)
for i, b in ipairs({ { "Book1Red", RED }, { "Book2Blue", BLUE }, { "Book3Green", GREEN }, { "Book4Yellow", YELLOW },
	{ "Book5Red", RED }, { "Book6Blue", BLUE } }) do
	book(b[1], (i - 1) * H, i * H, b[2])
end

-- Windows: thick cream frames, blue glass with a light streak. Two on the spine and two on the back of every book.
local win = K.module("Windows")
local function window(m, cf, w, h, frame, glass, border, proud)
	K.window(m, cf, w, h, frame, glass, border, proud)
	local l = (math.min(w, h) - 2 * border) * 1.41 - 1.5 -- corner to corner, inside the pane
	deco(K.part(m, "Glint", Vector3.new(l, 1.2, 0.1), cf * CFrame.new(0, 0, proud + 0.35) * CFrame.Angles(0, 0, math.pi / 4), GLINT))
end
for _, y in ipairs({ 12.5, 33, 56, 77.5, 99.5, 122 }) do
	for _, x in ipairs({ -28, 24 }) do window(win, K.front(x, y, ZF - 0.1), 14, 13.5, CREAM, GLASS, 2.5, 1.6) end
end
for _, y in ipairs({ 11, 33, 54, 77, 99, 122 }) do
	for _, x in ipairs({ -28.1, 24.4 }) do window(win, K.back(x, y, PZ0), 14, 14, CREAM, GLASS, 2.5, 2) end
end

-- Door on the red book: red door in a red frame with a raised panel and a yellow knob; red, yellow and blue steps
local door = K.module("Door")
K.box(door, "DoorFrame", -11, -9, 15, 33, 20, 29, RED)
K.box(door, "DoorFrame", 6, 8, 15, 33, 20, 29, RED)
K.box(door, "DoorFrame", -9, 6, 31.5, 33, 20, 29, RED)
K.box(door, "Door", -9, 6, 15, 31.5, 20, 28.3, RED)
K.box(door, "DoorPanel", -7, 3.5, 21.5, 29.5, 28.3, 28.8, RED)
K.part(door, "Knob", Vector3.new(2.4, 2.4, 2.4), K.front(3.2, 19.8, 28.4), YELLOW, nil, K.Ball)
K.box(door, "Step", -11, 8, 10, 15, 20, 32.5, RED)
K.box(door, "Step", -14, 10, 5, 10, 20, 37.5, YELLOW)
K.box(door, "Step", -17, 12.5, 0, 5, 20, 41.5, K.C.blue)

-- Ruler laid on the books: one board; a light notch every 2.4 studs folded over its front edge, every 8th a longer
-- dark tick
local ruler = K.module("Ruler")
K.box(ruler, "Ruler", -61, 61, 134, 143, -41.4, 28.5, WOOD)
deco(K.box(ruler, "FrontSkin", -61, 61, 134, 143, 28.5, 28.6, WOOD:Lerp(Color3.new(), 0.12))) -- today's front reads darker
for i = 0, 48 do
	local x, long = -57 + i * 19 / 8, i % 8 == 0
	deco(K.box(ruler, "Tick", x - 0.22, x + 0.22, long and 137 or 140.5, 143.08, long and 22 or 25.5, 28.68, long and TICK or NOTCH))
end

-- The lookout house: red brick walls with darker course lines and staggered joints (bricks 6.5 x 3, as today's), a
-- blue-framed window on each wall, and a yellow 4 x 4 toy brick for a roof. Each joint is one thin slab through the
-- house, so it marks the front and back (or both sides) at once; joints under a window frame are left out.
local house = K.module("House")
local HX0, HX1, HZ0, HZ1, HY0, HY1 = -25, 20.9, -28.4, 14, 143, 170
K.box(house, "Walls", HX0, HX1, HY0, HY1, HZ0, HZ1, BRICK)
for y = HY0 + 3, HY1 - 1, 3 do
	deco(K.box(house, "Course", HX0 - 0.1, HX1 + 0.1, y - 0.2, y + 0.2, HZ0 - 0.1, HZ1 + 0.1, BRICK:Lerp(Color3.new(), 0.25)))
end
local wy = 157.75
local JOINT, L = BRICK:Lerp(Color3.new(), 0.25), 6.5
for k = 0, 8 do
	local y0 = HY0 + 3 * k
	local nearWin = y0 + 3 > wy - 7.75 and y0 < wy + 7.75
	for x = HX0 + L / 2 * (1 + k % 2), HX1 - 1, L do
		if not (nearWin and math.abs(x + 2.8) < 9.2) then deco(K.box(house, "Joint", x - 0.2, x + 0.2, y0, y0 + 3, HZ0 - 0.1, HZ1 + 0.1, JOINT)) end
	end
	for z = HZ0 + L / 2 * (2 - k % 2), HZ1 - 1, L do
		if not (nearWin and math.abs(z + 8) < 9.2) then deco(K.box(house, "Joint", HX0 - 0.1, HX1 + 0.1, y0, y0 + 3, z - 0.2, z + 0.2, JOINT)) end
	end
end
window(house, K.front(-3, wy, HZ1), 17.5, 15.5, TOYBLUE, TOYGLASS, 3, 1.5)
window(house, K.back(-2.6, wy, HZ0), 17.5, 15.5, TOYBLUE, TOYGLASS, 3, 1.5)
window(house, K.right(HX1, wy, -8), 17.5, 15.5, TOYBLUE, TOYGLASS, 3, 1.5)
window(house, K.left(HX0, wy, -8), 17.5, 15.5, TOYBLUE, TOYGLASS, 3, 1.5)
K.brick(house, -2.3, HY1, -7.2, 51.4, 5, 47.4, CAP, 4, 4)

return K.finish()
