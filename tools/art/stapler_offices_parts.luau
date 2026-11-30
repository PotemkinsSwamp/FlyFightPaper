--!nocheck
-- Town rebuild batch 5: the stapler offices from plain parts + the shared kit, instead of 8 sculpted pieces with their
-- own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewStaplerOffices at
-- PLACE in the same frame as today's copy from tools/art/town_measure.luau (door facing +Z). Sizes from a ray every stud
-- on each wall of today's building (2026-11-30): a kraft card box (x +-42.6, z -37.5..26, up to 111) with three yellow
-- ledges, cream tape squares on every corner, 35 two-pane windows, a blue door on three toy-brick steps, a corrugated cut
-- edge round the top, and a black stapler on the roof. The stapler is plain parts too: a base with a round nose, the
-- silver magazine under a sloping arm (three slabs with rounded top edges), the round hinge drum and the white hinge discs.
local PLACE = CFrame.new(4600, 0.6, 7100)
K.start("NewStaplerOffices", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, K.C scaled per channel by today's/new): today's kraft
-- is a richer orange than K.C.card, its glass a brighter sky blue, its cream lighter, its yellow warmer, and its toy
-- bricks brighter (glossy) than K.C on plain plastic
local CARD, CREAM, GLASS = Color3.fromRGB(210, 138, 85), Color3.fromRGB(224, 200, 152), Color3.fromRGB(0, 85, 205)
local YELLOW, RED, BLUE = Color3.fromRGB(234, 195, 34), Color3.fromRGB(178, 18, 10), Color3.fromRGB(10, 93, 193)
local DOOR = BLUE
local GLINT = Color3.fromRGB(110, 170, 240) -- one light streak across each window's glass
-- the stapler: glossy black plastic, a light silver magazine and white hinge discs and end panel
local BLACK, SILVER, WHITE = Color3.fromRGB(24, 24, 26), Color3.fromRGB(205, 205, 210), Color3.fromRGB(235, 235, 230)
local function deco(p) p.CanCollide = false; return p end
local function plastic(p) p.Material = Enum.Material.Plastic; return p end -- matt tops: SmoothPlastic mirrors the classroom

-- THE BOX: kraft walls to the roof (its top is the roof) and three yellow ledges standing 2 out
local X, Z0, Z1, TOP = 42.6, -37.5, 26, 111
local body = K.module("Body")
K.box(body, "Walls", -X, X, 0, TOP, Z0, Z1, CARD, "smooth")
for _, y in ipairs({ 26, 54, 81 }) do plastic(K.box(body, "Ledge", -44.6, 44.6, y, y + 5, -39.5, 28, YELLOW)) end
-- the corrugated cut edge of the roof card showing round the top of the walls
for _, b in ipairs({ { -X, X, Z1, Z1 + 0.2 }, { -X, X, Z0 - 0.2, Z0 }, { X, X + 0.2, Z0, Z1 }, { -X - 0.2, -X, Z0, Z1 } }) do
	deco(K.box(body, "Corrugated", b[1], b[2], 109, TOP - 0.05, b[3], b[4], Color3.new(1, 1, 1), "thin"))
end
-- cream tape squares wrapping each corner: at the foot, the top, and just above and below every ledge
local tape = K.module("Tape")
local TAPE_Y = { { 0, 6 }, { 20, 25.95 }, { 31.05, 37 }, { 48, 53.95 }, { 59.05, 65 }, { 75, 80.95 }, { 86.05, 92 }, { 105, 110.95 } }
for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
	local xo, zo = sx * X, sz > 0 and Z1 or Z0
	for _, y in ipairs(TAPE_Y) do
		deco(K.box(tape, "Tape", math.min(xo - sx * 5.6, xo + sx * 0.25), math.max(xo - sx * 5.6, xo + sx * 0.25), y[1], y[2],
			math.min(zo - sz * 5.6, zo + sz * 0.25), math.max(zo - sz * 5.6, zo + sz * 0.25), CREAM))
	end
end end

-- WINDOWS: cream frames 2 wide standing 0.6 out, blue glass split by a cream bar; three a floor front and back (two
-- beside the door), two a floor on the sides above the ground floor
local win = K.module("Windows")
local function window(cf, h)
	K.window(win, cf, 17, h, CREAM, GLASS, 2, 0.6)
	K.part(win, "Mullion", Vector3.new(1, h - 4, 0.2), cf * CFrame.new(0, 0, 0.95), CREAM)
	K.part(win, "Glint", Vector3.new(9, 1, 0.1), cf * CFrame.new(-0.5, 0.5, 0.9) * CFrame.Angles(0, 0, math.pi / 4), GLINT) -- the light streak today's glass has (review 5)
end
local FLOORS = { { 14.5, 15 }, { 41, 16 }, { 69, 16 }, { 96, 16 } } -- centre y, height
for i, f in ipairs(FLOORS) do
	for _, x in ipairs({ -24.5, 0, 24.5 }) do
		if not (i == 1 and x == 0) then window(K.front(x, f[1], Z1), f[2]) end
		window(K.back(x, f[1], Z0), f[2])
	end
	if i > 1 then
		for _, z in ipairs({ 7.25, -18.75 }) do window(K.right(X, f[1], z), f[2]); window(K.left(-X, f[1], z), f[2]) end
	end
end
for _, p in ipairs(win:GetChildren()) do deco(p) end

-- DOOR: blue in a cream frame, a yellow knob; three toy-brick steps (blue, red, yellow), each step's front row of
-- studs showing below the next
local door = K.module("Door")
deco(K.box(door, "DoorFrame", -9, 9, 7, 24, Z1, Z1 + 0.4, CREAM))
deco(K.box(door, "Door", -7, 7, 7, 22, Z1 + 0.4, Z1 + 0.7, DOOR))
deco(K.part(door, "Knob", Vector3.new(1.8, 1.8, 1.8), CFrame.new(4.5, 15, Z1 + 0.9), YELLOW, nil, K.Ball))
K.brick(door, -0.5, 0, 38, 21, 4, 3, BLUE, 6, 1)
K.box(door, "Brick", -11, 10, 0, 4, Z1, 36.5, BLUE)
K.brick(door, -0.5, 4, 34.5, 21, 3, 4, RED, 5, 1)
K.box(door, "Brick", -11, 10, 4, 7, Z1, 32.5, RED)
K.brick(door, -0.5, 7, 29.25, 21, 3, 6.5, YELLOW, 4, 2)
for _, p in ipairs(door:GetChildren()) do if p.Name == "Stud" then deco(p) end end

-- THE STAPLER on the roof, along x (nose at -x, hinge at +x), z -15..3
local st = K.module("Stapler")
local ZS0, ZS1 = -15, 3
local ZM = (ZS0 + ZS1) / 2
-- base: a long black slab, round at the nose, square at the hinge
K.box(st, "Base", -29.6, 37.6, TOP, 116, ZS0, ZS1, BLACK)
K.part(st, "Base", Vector3.new(5, 18, 18), CFrame.new(-25.6, TOP + 2.5, ZM) * K.UP, BLACK, nil, K.Cyl)
-- the silver magazine under the arm (shows where the arm lifts off it toward the nose)
K.box(st, "Magazine", -30.6, 26, 116, 126.2, -11.5, -0.5, SILVER)
-- the arm: its top from slabs whose top edge runs from a to b (x, y), 8 thick, both top edges rounded (radius 3);
-- under them two flat skirts whose bottom edge runs from p to q give the arm's lower edge over the silver (the top
-- bends at x -3, the lower edge at x 8, so one slab can't make both)
local W, R = ZS1 - ZS0, 3
local function slab(a, b, t, top)
	local d = (b - a).Unit
	local n = Vector2.new(-d.Y, d.X)
	local c = (a + b) / 2 + (top and -1 or 1) * n * t / 2
	local cf = CFrame.fromMatrix(Vector3.new(c.X, c.Y, ZM), Vector3.new(d.X, d.Y, 0), Vector3.new(n.X, n.Y, 0))
	local len = (b - a).Magnitude
	if not top then K.part(st, "Arm", Vector3.new(len, t, W), cf, BLACK); return end
	K.part(st, "Arm", Vector3.new(len, t - R, W), cf * CFrame.new(0, -R / 2, 0), BLACK)
	K.part(st, "Arm", Vector3.new(len, R, W - 2 * R), cf * CFrame.new(0, t / 2 - R / 2, 0), BLACK)
	for _, s in ipairs({ -1, 1 }) do
		K.part(st, "Arm", Vector3.new(len, 2 * R, 2 * R), cf * CFrame.new(0, t / 2 - R, s * (W / 2 - R)), BLACK, nil, K.Cyl)
	end
end
slab(Vector2.new(-28.6, 140), Vector2.new(-15, 140), 8, true) -- over the nose
slab(Vector2.new(-15.5, 140.07), Vector2.new(-1, 138.13), 8, true) -- the high front of the arm
slab(Vector2.new(-4, 138.7), Vector2.new(34, 127.5), 8, true) -- sloping down to the hinge
slab(Vector2.new(-28.6, 126), Vector2.new(8.5, 121), 9) -- skirts
slab(Vector2.new(7.5, 121.1), Vector2.new(29, 114), 8)
-- the nose: square below, its top front corner round (radius 6 in the middle, 5 at the rounded sides)
K.box(st, "Nose", -34.6, -28.4, 126, 131, ZS0, ZS1, BLACK)
K.box(st, "Nose", -34.6, -28.4, 131, 134, ZS0 + R, ZS1 - R, BLACK)
K.part(st, "Nose", Vector3.new(W - 2 * R, 12, 12), CFrame.new(-28.6, 134, ZM) * K.OUT, BLACK, nil, K.Cyl)
for _, s in ipairs({ -1, 1 }) do
	K.part(st, "Nose", Vector3.new(R, 10, 10), CFrame.new(-29.6, 132, ZM + s * (W - R) / 2) * K.OUT, BLACK, nil, K.Cyl)
end
-- the hinge end: a round black drum lying across the stapler, as tall as the end; a light grey drum inside it, 1 in
-- from each side and pushed out toward the end, so only a pale crescent shows round its end (review 5)
K.part(st, "EndDrum", Vector3.new(W, 9, 9), CFrame.new(33.1, 120.5, ZM) * K.OUT, BLACK, nil, K.Cyl)
K.part(st, "EndCrescent", Vector3.new(W - 2, 7.2, 7.2), CFrame.new(34.9, 120.5, ZM) * K.OUT, SILVER, nil, K.Cyl)
-- the hinge pin: a black boss with a white disc on each side (the back one stands further out)
local HX, HY = 30, 120
K.part(st, "Hinge", Vector3.new(1, 9.5, 9.5), CFrame.new(HX, HY, ZS1 + 0.5) * K.OUT, BLACK, nil, K.Cyl)
deco(K.part(st, "HingeDisc", Vector3.new(0.3, 7.5, 7.5), CFrame.new(HX, HY, ZS1 + 1.15) * K.OUT, WHITE, nil, K.Cyl))
K.part(st, "Hinge", Vector3.new(3, 9.5, 9.5), CFrame.new(HX, HY, ZS0 - 1.5) * K.OUT, BLACK, nil, K.Cyl)
deco(K.part(st, "HingeDisc", Vector3.new(0.3, 4.5, 4.5), CFrame.new(HX, HY, ZS0 - 3.15) * K.OUT, WHITE, nil, K.Cyl))
-- matt plastic on the stapler's big curved faces and the bricks' tops: SmoothPlastic shines like a balloon (review 5)
for _, m in ipairs({ st, door }) do
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") and p.Material == Enum.Material.SmoothPlastic then p.Material = Enum.Material.Plastic end
	end
end

return K.finish()
