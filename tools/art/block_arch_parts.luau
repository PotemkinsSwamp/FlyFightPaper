--!nocheck
-- Town rebuild batch 6: the block arch from plain parts + the shared materials, instead of 6 sculpted pieces with their
-- own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewBlockArch at PLACE,
-- door facing +Z; planes fly through the arch along Z.
-- Sizes from a ray every stud on each wall of today's arch in Studio (2026-11-30): two toy-block piers 50 x 96 x 30
-- (blue with a window and two grip slots on each side, red with a plank door and two wooden steps) under a wooden arch
-- 30 deep whose edges are half-ellipses round (0, 96): outside half-width 130, rise 64 (top 160); opening half-width
-- 80, rise 30.5 (crown 126.5). The arch is 16 segments between the two curves, each a four-sided slab made of four
-- wedges (two triangles), so both curves follow today's; the inner corners sit a hair outside the opening's curve, so
-- the opening is never smaller than today's. Collision: piers, arch and steps solid; window, door trims and slots
-- CanCollide false. Nothing stands in the opening (x -80..80 under 96, the half-ellipse above): a ray on every half
-- stud through it along Z, both ways, respecting CanCollide: 0 blocked only in the new, 99 only in today's (2026-11-30).
local PLACE = CFrame.new(3500, 0.6, 8500)
K.start("NewBlockArch", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel; lessons: match colours in town).
-- Today's toy blocks read brighter and a touch softer than K.C's red and blue.
local BLUE, RED = Color3.fromRGB(35, 118, 180), Color3.fromRGB(196, 50, 36)
local WOOD = Color3.fromRGB(252, 206, 134) -- frames and steps: the shared wood picture is warm brown, a pale tone reads tan
local ARCH = Color3.fromRGB(193, 155, 100) -- plain smooth tan: the wood picture turned with each wedge read patchy
local GLASS, KNOB = Color3.fromRGB(5, 78, 156), K.C.yellow -- today's glass reads lighter than K.C's
local function deco(p) p.CanCollide = false; return p end
local function dark(c, k) return Color3.new(c.R * k, c.G * k, c.B * k) end
local Z0, Z1 = -15, 15

-- Piers: plain toy blocks on the ground, x 80..130 each side
local piers = K.module("Piers")
K.box(piers, "BluePier", -130, -80, 0, 96, Z0, Z1, BLUE)
K.box(piers, "RedPier", 80, 130, 0, 96, Z0, Z1, RED)
-- two soft grip slots (22 x 5) on both sides of the blue block, painted darker as today's
for _, y in ipairs({ 30, 66 }) do
	deco(K.box(piers, "Slot", -130.2, -130, y - 2.5, y + 2.5, -11, 11, dark(BLUE, 0.75)))
	deco(K.box(piers, "Slot", -80, -79.8, y - 2.5, y + 2.5, -11, 11, dark(BLUE, 0.75)))
end

-- Window on the blue block's front: wood frame 29 x 48 standing 3 out (3 border), glass 0.5 out, a blue cross 2 out
local win = K.module("Window")
local WX0, WX1, WY0, WY1 = -119, -90, 24, 72
deco(K.box(win, "Frame", WX0, WX1, WY1 - 3, WY1, Z1, Z1 + 3, WOOD, "wood"))
deco(K.box(win, "Frame", WX0, WX1, WY0, WY0 + 3, Z1, Z1 + 3, WOOD, "wood"))
deco(K.box(win, "Frame", WX0, WX0 + 3, WY0 + 3, WY1 - 3, Z1, Z1 + 3, WOOD, "wood"))
deco(K.box(win, "Frame", WX1 - 3, WX1, WY0 + 3, WY1 - 3, Z1, Z1 + 3, WOOD, "wood"))
deco(K.box(win, "Pane", WX0 + 3, WX1 - 3, WY0 + 3, WY1 - 3, Z1, Z1 + 0.5, GLASS)).Reflectance = 0.12
deco(K.box(win, "Cross", -105.5, -103.5, WY0 + 3, WY1 - 3, Z1, Z1 + 2, BLUE))
deco(K.box(win, "Cross", WX0 + 3, WX1 - 3, 47, 49, Z1, Z1 + 2, BLUE))

-- Door on the red block's front at the town's usual door size (Alan 2026-11-30: today's is twice the others; the town's
-- doors average ~16 x 25): wood frame 22 x 28 standing 1.5 out, red plank door 16 x 25 0.5 out with three dark joints,
-- a yellow knob, two wooden steps (lower 26 wide and 9 deep, upper 22 wide and 6 deep, 3 tall each)
local door = K.module("Door")
deco(K.box(door, "Frame", 94, 97, 6, 34, Z1, Z1 + 1.5, WOOD, "wood"))
deco(K.box(door, "Frame", 113, 116, 6, 34, Z1, Z1 + 1.5, WOOD, "wood"))
deco(K.box(door, "Frame", 97, 113, 31, 34, Z1, Z1 + 1.5, WOOD, "wood"))
deco(K.box(door, "Door", 97, 113, 6, 31, Z1, Z1 + 0.5, RED))
for k = 1, 3 do
	local x = 97 + k * 16 / 4
	deco(K.box(door, "Joint", x - 0.2, x + 0.2, 7.5, 29.5, Z1 + 0.5, Z1 + 0.6, dark(RED, 0.6)))
end
deco(K.part(door, "Knob", Vector3.new(2.5, 2.5, 2.5), CFrame.new(110.5, 18, Z1 + 1), KNOB, nil, K.Ball))
K.box(door, "Step", 92, 118, 0, 3, Z1, Z1 + 9, WOOD, "wood")
K.box(door, "Step", 94, 116, 3, 6, Z1, Z1 + 6, WOOD, "wood")

-- The arch: between the outside half-ellipse (130 x 64) and the opening's (80 x 30.5), both round (0, 96); segment i
-- runs from angle t0 to t1 on both curves. Each four-sided slab is two triangles, each triangle two wedges (as
-- K.pencilTip's point), 30 deep. The opening's inner corners are pushed out by 1/cos(half a step) so the flat
-- undersides touch its curve from outside (the ends stay on the piers' inner faces).
local arch = K.module("Arch")
local function tri(a, b, c) -- an upright triangle a-b-c (x, y; z = 0) as two wedges, Z0..Z1 deep
	local ab, ac, bc = b - a, c - a, c - b
	if ab:Dot(ab) > ac:Dot(ac) and ab:Dot(ab) > bc:Dot(bc) then a, c = c, a elseif ac:Dot(ac) > bc:Dot(bc) then a, b = b, a end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local h = math.abs(ab:Dot(up))
	K.part(arch, "Arch", Vector3.new(Z1 - Z0, h, math.abs(ab:Dot(back))), CFrame.fromMatrix((a + b) / 2, right, up, back), ARCH, nil, nil, "WedgePart")
	K.part(arch, "Arch", Vector3.new(Z1 - Z0, h, math.abs(ac:Dot(back))), CFrame.fromMatrix((a + c) / 2, -right, up, -back), ARCH, nil, nil, "WedgePart")
end
local N, YC = 16, 96
local push = 1 / math.cos(math.pi / N / 2)
local function inner(i)
	local t, s = i * math.pi / N, (i == 0 or i == N) and 1 or push
	return Vector3.new(80 * s * math.cos(t), YC + 30.5 * s * math.sin(t), 0)
end
local function outer(i)
	local t = i * math.pi / N
	return Vector3.new(130 * math.cos(t), YC + 64 * math.sin(t), 0)
end
for i = 0, N - 1 do
	tri(inner(i), inner(i + 1), outer(i + 1))
	tri(inner(i), outer(i + 1), outer(i))
end

return K.finish()
