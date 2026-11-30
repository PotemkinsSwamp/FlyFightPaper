--!nocheck
-- Town rebuild batch 3: the pencil-cup tower from plain parts + the shared materials, instead of 16 sculpted pieces
-- with their own pictures. Run after tools/art/town_kit.luau (see its header). Builds
-- Workspace.PilotCompare.NewPencilCupTower at PLACE, door facing +Z. Sizes measured in Studio from today's tower (a ray
-- every stud on each wall and one straight down every stud, 2026-11-30): an open kraft box 100 x 91 x 111 with its
-- floor inside at 93, corner tape, a 3 x 3 window grid on every wall, the door, the blue toy-brick step, the toy-brick
-- band round the middle (studs facing out) and five pencils standing in the box (hexagons of 3 boxes, the kit's
-- hexagon point with the paint running up each face in a point). Batch 3 review applied (rim band, pencil tips).
local PLACE = CFrame.new(6800, 0.6, 2900)
K.start("NewPencilCupTower", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel). Cream and yellow are K.C's
-- (within 6%). This box's kraft reads more orange than K.C.card (blue 20% high), its glass and blue plastic brighter
-- and bluer, its red brighter (the brick water tower's red read 12% dark), its green a little darker.
local CARD, CREAM, GLASS = Color3.fromRGB(230, 150, 82), K.C.cream, Color3.fromRGB(0, 45, 190)
local RED, YELLOW = Color3.fromRGB(255, 20, 12), K.C.yellow
local GREEN, BLUE = Color3.fromRGB(15, 122, 55), Color3.fromRGB(6, 64, 204)
-- its own: orange (bricks and a pencil; no K.C orange), the light corner tape and door (halfway between kraft and
-- cream, as today's reads), the pale card under the see-through rim, pencil wood (the review's warm tan, shared with
-- the sharpener), the box's dark inside
local ORANGE = Color3.fromRGB(250, 108, 14)
local TAPE, RIM = Color3.fromRGB(209, 165, 137), Color3.fromRGB(240, 215, 170)
local WOOD, INSIDE = Color3.fromRGB(228, 160, 90), Color3.fromRGB(82, 54, 34)

local X0, X1, Z0, Z1, TOP, FLOOR, W = -50, 50, -50.6, 40.6, 111, 93, 5 -- the box; W = wall thickness

-- The box: four full-height walls (no seams across the faces), the floor inside, a dark lining and the corrugated cut
-- edge on top of the walls
local box = K.module("Box")
K.box(box, "Wall", X0, X1, 0, TOP, Z1 - W, Z1, CARD, "smooth")
K.box(box, "Wall", X0, X1, 0, TOP, Z0, Z0 + W, CARD, "smooth")
K.box(box, "Wall", X0, X0 + W, 0, TOP, Z0 + W, Z1 - W, CARD, "smooth")
K.box(box, "Wall", X1 - W, X1, 0, TOP, Z0 + W, Z1 - W, CARD, "smooth")
local a0, a1, b0, b1 = X0 + W, X1 - W, Z0 + W, Z1 - W -- the inside
K.box(box, "Floor", a0, a1, FLOOR - 4, FLOOR, b0, b1, INSIDE)
for _, s in ipairs({ { a0, a1, b1 - 0.3, b1 }, { a0, a1, b0, b0 + 0.3 }, { a0, a0 + 0.3, b0, b1 }, { a1 - 0.3, a1, b0, b1 } }) do
	K.box(box, "Lining", s[1], s[2], FLOOR, TOP - 0.1, s[3], s[4], INSIDE)
end
for _, s in ipairs({ { X0, X1, Z1 - W - 0.3, Z1 }, { X0, X1, Z0, Z0 + W + 0.3 }, { X0, X0 + W + 0.3, Z0 + W + 0.3, Z1 - W - 0.3 },
	{ X1 - W - 0.3, X1, Z0 + W + 0.3, Z1 - W - 0.3 } }) do
	local long = s[2] - s[1] > s[4] - s[3] -- the side strips turn 90 degrees so the flutes run along every rim
	local len, wid = math.max(s[2] - s[1], s[4] - s[3]), math.min(s[2] - s[1], s[4] - s[3])
	local cf = CFrame.new((s[1] + s[2]) / 2, TOP, (s[3] + s[4]) / 2) * CFrame.Angles(0, long and 0 or math.pi / 2, 0)
	-- pale card under the kit's edge picture, half see-through (solid, its dark-backed picture read as a dark line)
	K.part(box, "RimCard", Vector3.new(len, 0.1, wid), cf * CFrame.new(0, 0.05, 0), RIM, "smooth")
	K.part(box, "Corrugated", Vector3.new(len, 0.2, wid), cf * CFrame.new(0, 0.2, 0), Color3.new(1, 1, 1), "edge").Transparency = 0.45
end

-- Light tape over each vertical corner, at the top and the foot, on both faces (10 wide)
local tape = K.module("Tape")
for _, y in ipairs({ { TOP - 13.5, TOP }, { 0, 14.5 } }) do
	for _, x in ipairs({ X0, X1 }) do
		local sx = x == X1 and 1 or -1
		for _, z in ipairs({ Z0, Z1 }) do
			local sz = z == Z1 and 1 or -1
			K.box(tape, "Tape", math.min(x, x - sx * 10), math.max(x, x - sx * 10) + 0, y[1], y[2], math.min(z, z + sz * 0.3), math.max(z, z + sz * 0.3), TAPE)
			K.box(tape, "Tape", math.min(x, x + sx * 0.3), math.max(x, x + sx * 0.3), y[1], y[2], math.min(z, z - sz * 10), math.max(z, z - sz * 10), TAPE)
		end
	end
end

-- Windows: 3 x 3 on every wall (cream frames as thick as today's, 2.9). The front's upper rows sit 2 higher.
local win = K.module("Windows")
local WW, WH, BORDER, PROUD = 18, 16.75, 2.9, 0.6
local XS, ZS = { -28, 0, 28 }, { -33.2, -6, 21.5 }
for _, f in ipairs({
	{ K.front, Z1, XS, { 27.3, 67.2, 89.6 } }, { K.back, Z0, XS, { 27.3, 65, 87.3 } },
	{ K.right, X1, ZS, { 27.3, 65, 87.3 } }, { K.left, X0, ZS, { 27.3, 65, 87.3 } },
}) do
	for _, y in ipairs(f[4]) do
		for _, u in ipairs(f[3]) do
			local cf = (f[1] == K.front or f[1] == K.back) and f[1](u, y, f[2]) or f[1](f[2], y, u)
			K.window(win, cf, WW, WH, CREAM, GLASS, BORDER, PROUD)
		end
	end
end

-- Door under the front's middle window: cream frame, light door, yellow ball knob; the blue toy-brick step in front
local door = K.module("Door")
K.box(door, "DoorFrame", -9, 9.5, 0, 18.3, Z1, Z1 + PROUD, CREAM)
K.box(door, "Door", -6.3, 6.8, 0, 15.5, Z1 + PROUD, Z1 + PROUD + 0.3, TAPE)
K.part(door, "Knob", Vector3.new(4.4, 4.4, 4.4), CFrame.new(3.25, 12.2, Z1 + 1.4), YELLOW, nil, K.Ball)
K.box(door, "Step", -11.5, 8.5, 0, 6, 43, 53.5, BLUE)
for _, x in ipairs({ -6.5, 3.5 }) do for _, z in ipairs({ 46.3, 50.5 }) do
	K.part(door, "Stud", Vector3.new(2, 4.2, 4.2), CFrame.new(x, 7, z) * K.UP, BLUE, nil, K.Cyl)
end end

-- The toy-brick band round the middle (y 42..54, 1.5 out): five 2-stud bricks a wall, studs facing out. The front and
-- back bands run past the corners and cover the ends of the side bands. Colours left to right seen from outside.
local band = K.module("Band")
local BY0, BY1, T = 42, 54, 1.5
for _, f in ipairs({
	{ "x", -51.5, 51.5, Z1, 1, { RED, YELLOW, GREEN, ORANGE, BLUE } },
	{ "z", Z1, Z0, X1, 1, { BLUE, YELLOW, GREEN, ORANGE, BLUE } },
	{ "x", 51.5, -51.5, Z0, -1, { RED, YELLOW, GREEN, ORANGE, BLUE } },
	{ "z", Z0, Z1, X0, -1, { RED, YELLOW, GREEN, ORANGE, BLUE } },
}) do
	local axis, from, to, plane, out, cols = f[1], f[2], f[3], f[4], f[5], f[6]
	local p0, p1 = math.min(plane, plane + out * T), math.max(plane, plane + out * T)
	for i, col in ipairs(cols) do
		local a, b = from + (to - from) * (i - 1) / 5, from + (to - from) * i / 5
		local u0, u1 = math.min(a, b), math.max(a, b)
		if axis == "x" then K.box(band, "Brick", u0, u1, BY0, BY1, p0, p1, col) else K.box(band, "Brick", p0, p1, BY0, BY1, u0, u1, col) end
		for _, t in ipairs({ 0.25, 0.75 }) do
			local u, w = a + (b - a) * t, plane + out * (T + 0.8)
			local cf = axis == "x" and CFrame.new(u, 48, w) * K.OUT or CFrame.new(w, 48, u)
			K.part(band, "Stud", Vector3.new(1.6, 5.4, 5.4), cf, col, nil, K.Cyl)
		end
	end
end

-- Five pencils standing on the floor inside: hexagon bodies (flats facing the sides, 18 across), then the sharpened
-- tip, 26 tall (the kit's hexagon point, black lead on the top 20%), with the body's paint running up each face of the
-- tip in a thin triangle a third of the way. x, z, tip height.
local pencils = K.module("Pencils")
local A, R, CONE = 9, 18 / math.sqrt(3), 26
-- ponytail: the kit's flat-triangle maker is local to K.pencilTip, so the paint points use this copy of it
local function tri(m, cf, a, b, c, col)
	local ab, ac, bc = b - a, c - a, c - b
	if ab:Dot(ab) > ac:Dot(ac) and ab:Dot(ab) > bc:Dot(bc) then a, c = c, a elseif ac:Dot(ac) > bc:Dot(bc) then a, b = b, a end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local h = math.abs(ab:Dot(up))
	K.part(m, "Paint", Vector3.new(0.2, h, math.abs(ab:Dot(back))), cf * CFrame.fromMatrix((a + b) / 2, right, up, back), col, nil, nil, "WedgePart")
	K.part(m, "Paint", Vector3.new(0.2, h, math.abs(ac:Dot(back))), cf * CFrame.fromMatrix((a + c) / 2, -right, up, -back), col, nil, nil, "WedgePart")
end
for _, p in ipairs({
	{ -4.5, -25, 185, RED }, { 19, -23, 178, ORANGE }, { -25, -3, 156, BLUE }, { -1, -3, 156, YELLOW }, { 23, -2, 152, GREEN },
}) do
	local x, z, tip, col = p[1], p[2], p[3], p[4]
	local yb = tip - CONE
	for k = 0, 2 do
		K.part(pencils, "Body", Vector3.new(2 * A, yb - FLOOR, R), CFrame.new(x, (FLOOR + yb) / 2, z) * CFrame.Angles(0, k * math.pi / 3, 0), col)
	end
	local base = CFrame.new(x, yb, z)
	K.pencilTip(pencils, base, R, CONE, WOOD, K.C.ink, CONE * 0.2)
	local apex = Vector3.new(0, CONE, 0)
	for i = 0, 5 do -- same corners as the kit's point (corners at +-Z)
		local a0, a1 = math.pi / 2 + i * math.pi / 3, math.pi / 2 + (i + 1) * math.pi / 3
		local c0, c1 = Vector3.new(R * math.cos(a0), 0, R * math.sin(a0)), Vector3.new(R * math.cos(a1), 0, R * math.sin(a1))
		local mid = (c0 + c1) / 2
		local n = (c1 - c0):Cross(apex - c0).Unit
		if n:Dot(mid) < 0 then n = -n end
		local o = n * 0.12 -- just proud of the wood face
		tri(pencils, base, c0 + o, c1 + o, mid + (apex - mid) / 3 + o, col)
	end
end

return K.finish()
