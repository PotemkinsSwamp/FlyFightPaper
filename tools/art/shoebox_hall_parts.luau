--!nocheck
-- Town rebuild batch 6: the shoebox hall from plain parts, instead of 5 sculpted pieces with their own pictures.
-- Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewShoeboxHall at PLACE, door
-- facing +Z. Sizes measured in Studio from today's hall (a ray every stud on each wall, every half stud over a window,
-- the door, the steps and a corner brick, and rays down onto and up under the lid, 2026-11-30): a kraft box 116 x 62,
-- 36 tall; its lid lies on top folded along a ridge, the long back part nearly flat, the front part tipped down as an
-- awning held up by two rolled-paper posts on toy bricks; four windows, a red door and toy-brick steps on the front.
local PLACE = CFrame.new(4600, 0.6, 8500)
K.start("NewShoeboxHall", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel, two steps; lessons: match
-- colours in town). Cream tape as the cereal-box tower's. Today's kraft reads more orange than K.C.card, its glass
-- brighter; its toy bricks a lighter blue, a paler yellow, a bluer green and a deeper red, its door deeper still.
local CARD, CREAM, GLASS = Color3.fromRGB(232, 174, 108), Color3.fromRGB(225, 205, 173), Color3.fromRGB(2, 80, 166)
local RED, BLUE = Color3.fromRGB(181, 34, 28), Color3.fromRGB(8, 102, 170)
local YELLOW, GREEN = Color3.fromRGB(220, 171, 24), Color3.fromRGB(21, 150, 80)
local DOOR, POST = Color3.fromRGB(177, 30, 22), Color3.fromRGB(238, 206, 150)
local WHITE = Color3.new(1, 1, 1) -- corrugated cut edges ("thin" kind, as K.ledge)
local function deco(p) p.CanCollide = false; return p end
-- a corrugated cut edge: white "thin" strip, half see-through so the card shows (solid it read as a dark line)
local function edge(p) p.Transparency = 0.45; return deco(p) end

-- The box: walls x -58.35..57.95 (as today's, a hair off centre), z -31.1..31, 36 tall; a corrugated cut edge round
-- its top; a cream tape strip down each front corner
local XL, XR, ZB, ZF, TOP = -58.35, 57.95, -31.1, 31.0, 36
local body = K.module("Body")
K.box(body, "Box", XL, XR, 0, TOP, ZB, ZF, CARD, "smooth")
edge(K.box(body, "Corrugated", XL, XR, TOP - 1.1, TOP, ZF, ZF + 0.2, WHITE, "thin"))
edge(K.box(body, "Corrugated", XL, XR, TOP - 1.1, TOP, ZB - 0.2, ZB, WHITE, "thin"))
edge(K.box(body, "Corrugated", XR, XR + 0.2, TOP - 1.1, TOP, ZB, ZF, WHITE, "thin"))
edge(K.box(body, "Corrugated", XL - 0.2, XL, TOP - 1.1, TOP, ZB, ZF, WHITE, "thin"))
deco(K.box(body, "Tape", XL, XL + 3, 0.5, TOP - 1.1, ZF, ZF + 0.15, CREAM))
deco(K.box(body, "Tape", XR - 3, XR, 0.5, TOP - 1.1, ZF, ZF + 0.15, CREAM))

-- The lid: two 1.2-thick card slabs meeting at the ridge (z 16.3, y 55), a back skirt, and a side skirt at each end
-- whose outline follows the lid down to the box top at the ridge and up to the awning's tip
local lid = K.module("Lid")
-- a slab whose top face runs from (z0, y0) to (z1, y1) across x -w..w; returns its frame and length
local function slab(name, z0, y0, z1, y1, w)
	local t = Vector3.new(0, y1 - y0, z1 - z0)
	local L, n = t.Magnitude, Vector3.new(0, t.Unit.Z, -t.Unit.Y)
	local cf = CFrame.fromMatrix(Vector3.new(0, (y0 + y1) / 2, (z0 + z1) / 2) - n * 0.6, Vector3.xAxis, n)
	K.part(lid, name, Vector3.new(2 * w, 1.2, L), cf, CARD, "smooth")
	return cf, L
end
local RZ, RY = 16.3, 55 -- the ridge
slab("LidBack", -35.1, 49, RZ, RY, 60)
local front, frontL = slab("LidAwning", RZ, RY, 35.1, 46.7, 60)
K.box(lid, "LidBackSkirt", -59.6, 59.6, 39.8, 48.8, -35.1, -33.9, CARD, "smooth")
edge(K.part(lid, "Corrugated", Vector3.new(120, 1.2, 0.2), front * CFrame.new(0, 0, frontL / 2 + 0.1), WHITE, "thin"))
-- a right-angled card triangle 1.3 thick in the side plane at x: legs along z (z0..z1) and y (y0..y1), its right
-- angle at (zr, yr), one of the corners (a WedgePart has it at +Z, -Y)
local ROT = { [true] = { [true] = CFrame.new(), [false] = CFrame.Angles(0, 0, math.pi) },
	[false] = { [true] = CFrame.Angles(0, math.pi, 0), [false] = CFrame.Angles(math.pi, 0, 0) } }
local function corner(x, z0, z1, y0, y1, zr, yr)
	K.part(lid, "Skirt", Vector3.new(1.3, y1 - y0, z1 - z0), CFrame.new(x, (y0 + y1) / 2, (z0 + z1) / 2) * ROT[zr == z1][yr == y0], CARD, "smooth", nil, "WedgePart")
end
for _, s in ipairs({ -1, 1 }) do
	local x = s * 58.95 -- the skirts sit 0.4 inside the lid's ends, as today's
	-- outline (z, y): back foot (-35.1, 39.8), back top (-35.1, 48.9), ridge (16.3, 54.9), awning tip (35.1, 45.9),
	-- low point on the box top just in front of the ridge (17.1, 36.5); the top edge a hair under the slabs' top faces
	local FZ = 17.1
	K.box(lid, "Skirt", x - 0.65, x + 0.65, 39.8, 48.9, -35.1, FZ, CARD, "smooth")
	corner(x, -35.1, FZ, 36.5, 39.8, FZ, 39.8) -- under the back part, down to the box top at the ridge
	corner(x, -35.1, RZ, 48.9, RY - 0.1, RZ, 48.9) -- over it, up to the ridge
	corner(x, RZ, 35.1, 45.9, RY - 0.1, RZ, 45.9) -- the awning's end, above and below its tip
	corner(x, FZ, 35.1, 36.5, 45.9, FZ, 45.9)
	-- cream tape: a strip on the skirt below the ridge, and one along the awning's top at this end
	deco(K.box(lid, "Tape", s > 0 and 59.6 or -59.75, s > 0 and 59.75 or -59.6, 43, 51, 19.3, 23.1, CREAM))
	deco(K.part(lid, "Tape", Vector3.new(6, 0.15, 14), front * CFrame.new(s * 55.9, 0.65, -frontL / 2 + 9), CREAM))
end

-- Windows: 16.5 x 18.5 cream frames (sides 1.5, top and bottom 2) standing 1.9 out, the blue glass sunk to 0.5 out,
-- a cream cross dividing it into four panes
local win = K.module("Windows")
for _, x in ipairs({ -43, -23, 20, 42 }) do
	local cf = K.front(x, 18, ZF)
	for _, b in ipairs({ { 0, 8.25, 16.5, 2 }, { 0, -8.25, 16.5, 2 }, { -7.5, 0, 1.5, 14.5 }, { 7.5, 0, 1.5, 14.5 } }) do
		deco(K.part(win, "Frame", Vector3.new(b[3], b[4], 1.9), cf * CFrame.new(b[1], b[2], 0.95), CREAM))
	end
	deco(K.part(win, "Pane", Vector3.new(13.6, 14.6, 0.5), cf * CFrame.new(0, 0, 0.25), GLASS)).Reflectance = 0.12
	deco(K.part(win, "Bar", Vector3.new(0.8, 14.5, 1.25), cf * CFrame.new(0, 0, 0.62), CREAM))
	deco(K.part(win, "Bar", Vector3.new(13.5, 0.8, 1.25), cf * CFrame.new(0, 0, 0.62), CREAM))
end

-- Door: red, two raised panels and a yellow knob, in a cream frame (x -9.25..5.25, up to 29.25) standing 1.9 out
local door = K.module("Door")
for _, b in ipairs({ { -9.25, -7.75, 3, 29.25 }, { 3.75, 5.25, 3, 29.25 }, { -7.75, 3.75, 28, 29.25 } }) do
	deco(K.box(door, "DoorFrame", b[1], b[2], b[3], b[4], ZF, ZF + 1.9, CREAM))
end
deco(K.box(door, "Door", -7.75, 3.75, 3, 28, ZF, ZF + 0.75, DOOR))
deco(K.box(door, "Panel", -6.25, 2.25, 16.75, 25.25, ZF, ZF + 1, DOOR))
deco(K.box(door, "Panel", -6.25, 2.25, 7.75, 13.25, ZF, ZF + 1, DOOR))
deco(K.part(door, "Knob", Vector3.new(1.5, 1.5, 1.5), K.front(1.5, 15.5, ZF + 1.5), YELLOW, nil, K.Ball))

-- Steps: a green 4 x 2 plate with a red 3-stud brick on its studs
local steps = K.module("Steps")
K.brick(steps, -2, 0, 35.5, 22.5, 3, 8.5, GREEN, 4, 2)
K.brick(steps, -2.25, 3.9, 34.75, 15, 3, 4, RED, 3, 1)

-- The awning's posts: a rolled-paper post on a yellow and a blue toy brick at each front corner (today's paper twist
-- is painted on: a plain light post here), on the back half of the brick so its top ends under the awning (y 45.6)
local posts = K.module("Posts")
for _, x in ipairs({ -56, 56 }) do
	K.box(posts, "Brick", x - 3.25, x + 3.25, 0, 4, 33.75, 40.25, YELLOW)
	K.brick(posts, x, 4, 37, 6.5, 3.8, 6.5, BLUE)
	K.part(posts, "Post", Vector3.new(37.8, 2.4, 2.4), CFrame.new(x, 7.8 + 37.8 / 2, 34.5) * K.UP, POST, "smooth", K.Cyl)
end

-- On each side wall by the front: a red and a blue block one above the other, a yellow one at the foot
local props = K.module("Props")
for _, s in ipairs({ -1, 1 }) do
	local x0 = s > 0 and XR or XL
	for _, b in ipairs({ { 29, 36, RED }, { 22, 29, BLUE }, { 2, 9, YELLOW } }) do
		deco(K.box(props, "Block", math.min(x0, x0 + s), math.max(x0, x0 + s), b[1], b[2], 27, 31, b[3]))
	end
end

return K.finish()
