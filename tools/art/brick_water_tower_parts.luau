--!nocheck
-- Town rebuild batch 1: the brick water tower from plain parts + the shared materials, instead of 16 sculpted pieces
-- with their own pictures (78 files -> 0 of its own). Run after tools/art/town_kit.luau (see its header). Builds
-- Workspace.PilotCompare.NewBrickWaterTower at PLACE, door facing +Z. Sizes measured in Studio from today's tower (a
-- ray every stud on each wall, 2026-11-30): four toy-brick floors (red, yellow, blue, green) each with a studded rim
-- and corner bricks, the windows, door and steps, the plinth and its corner bricks, and the wooden water tank on four
-- legs (tank and roof are Roblox cylinders: the roof is stacked shrinking discs, no cone shape exists yet).
local PLACE = CFrame.new(3300, 0.6, 1200)
K.start("NewBrickWaterTower", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel). This tower's toy bricks are
-- bright plastic: K.C's red, yellow, blue, green and glass (matched on darker painted buildings) read 30-70% too dark
-- here, so it has its own. Cream is K.C's (within 7%).
local RED, YELLOW = Color3.fromRGB(203, 28, 18), Color3.fromRGB(227, 209, 24)
local BLUE, GREEN = Color3.fromRGB(8, 84, 162), Color3.fromRGB(21, 136, 42)
local CREAM, GLASS = K.C.cream, Color3.fromRGB(3, 78, 153)
-- its own: the wooden tank and legs, the darker plank roof and the iron bands (no K.C colour is wood)
local WOOD, ROOF, BAND = Color3.fromRGB(221, 150, 78), Color3.fromRGB(155, 104, 70), Color3.fromRGB(38, 36, 34)
local DOOR, KNOB = Color3.fromRGB(96, 56, 30), Color3.fromRGB(200, 150, 40)

local function stud(m, x, y0, z, d, color)
	K.part(m, "Stud", Vector3.new(d * 0.55, d, d), CFrame.new(x, y0 + d * 0.275, z) * K.UP, color, nil, K.Cyl)
end

-- The four floors: wall box, a studded rim standing out round its top with a taller brick on each corner, and a
-- set-back joint under the next floor. Walls x -32.5..35.5, z -37.5..25 (the ground floor a little bigger).
local RX0, RX1, RZ0, RZ1 = -35, 37.25, -41.25, 28.5
local floors = {
	{ "Red", RED, -33, 36, -38, 25.5, 7, 45, 54 },
	{ "Yellow", YELLOW, -32.5, 35.5, -37.5, 25, 60, 94, 102 },
	{ "Blue", BLUE, -32.5, 35.5, -37.5, 25, 110, 146, 154 },
	{ "Green", GREEN, -32.5, 35.5, -37.5, 25, 162, 196, 205 },
}
for i, f in ipairs(floors) do
	local m = K.module(f[1] .. "Floor")
	local col, x0, x1, z0, z1, y0, y1, r1 = f[2], f[3], f[4], f[5], f[6], f[7], f[8], f[9]
	K.box(m, "Walls", x0, x1, y0, y1, z0, z1, col)
	-- brick courses: a thin darker ring every ~5.5 studs (flat walls read as plain plastic slabs; review 2026-11-30)
	for y = y0 + 5.5, y1 - 2, 5.5 do
		K.box(m, "Course", x0 - 0.1, x1 + 0.1, y - 0.2, y + 0.2, z0 - 0.1, z1 + 0.1, col:Lerp(Color3.new(), 0.25)).CanCollide = false
	end
	if i > 1 then K.box(m, "Joint", x0 + 2, x1 - 2, floors[i - 1][9], y0, z0 + 2, z1 - 2, col) end
	local a0, a1, b0, b1 = RX0, RX1, RZ0, RZ1
	if i == 4 then a0, a1, b0, b1 = -34.5, 36, -40, 27 end -- the top band stands out less
	K.box(m, "Rim", a0, a1, y1, r1, b0, b1, col)
	local cw = 10.5
	for _, c in ipairs({ { a0 + cw / 2, b1 - cw / 2 }, { a1 - cw / 2, b1 - cw / 2 }, { a1 - cw / 2, b0 + cw / 2 }, { a0 + cw / 2, b0 + cw / 2 } }) do
		K.brick(m, c[1], y1, c[2], cw, r1 - y1 + 5, cw, col, 1, 1)
	end
	-- a row of studs on the rim's top along each side, between the corner bricks
	local sy, mid = r1, (i == 4) and 1.5 or 1.75
	for k = 1, 5 do
		local t = k / 6
		stud(m, a0 + cw + t * (a1 - a0 - 2 * cw), sy, b1 - mid, 4, col)
		stud(m, a0 + cw + t * (a1 - a0 - 2 * cw), sy, b0 + mid, 4, col)
		stud(m, a0 + mid, sy, b0 + cw + t * (b1 - b0 - 2 * cw), 4, col)
		stud(m, a1 - mid, sy, b0 + cw + t * (b1 - b0 - 2 * cw), 4, col)
	end
	-- a cream tape square folded over each top corner of the wall, under the rim
	for _, x in ipairs({ x0, x1 }) do
		local sx = x == x1 and 1 or -1
		for _, z in ipairs({ z0, z1 }) do
			local sz = z == z1 and 1 or -1
			K.part(m, "Tape", Vector3.new(7, 7, 0.3), CFrame.new(x - sx * 3.5, y1 - 5, z + sz * 0.15), CREAM)
			K.part(m, "Tape", Vector3.new(0.3, 7, 7), CFrame.new(x + sx * 0.15, y1 - 5, z - sz * 3.5), CREAM)
		end
	end
end
-- the green top is studded all over, round the tank's legs (the studs right under the tank are left out)
for i = 0, 7 do
	for j = 0, 6 do
		local x, z = -26 + i * 8, -32 + j * 52 / 6
		local under = (x * x + (z + 8.5) ^ 2) < 21 ^ 2
		local foot = math.abs(math.abs(x) - 20) < 6 and (math.abs(z - 10.5) < 6 or math.abs(z + 27.5) < 6)
		if not under and not foot then stud(K.root.GreenFloor, x, 205, z, 5, GREEN) end
	end
end

-- Windows: cream frames, blue glass. Two on the front and back of every floor, one on each side.
local win = K.module("Windows")
local function wnd(cf, w, h) K.window(win, cf, w, h, CREAM, GLASS, w < 10 and 2 or 3, 2) end
for i, f in ipairs(floors) do
	local yc = i == 1 and 28.5 or f[7] + 14
	local z1, z0, x1, x0 = f[6], f[5], f[4], f[3]
	if i == 1 then
		wnd(K.front(-20.5, 28, z1), 8, 22); wnd(K.front(20.5, 28, z1), 8, 22)
	else
		wnd(K.front(-11.5, yc, z1), 18, 28); wnd(K.front(14, yc, z1), 18, 28)
	end
	wnd(K.back(-11.5, yc, z0), 18, 28); wnd(K.back(14, yc, z0), 18, 28)
	wnd(K.right(x1, yc, -8.5), 19, 28); wnd(K.left(x0, yc, -8.5), 19, 28)
end

-- Door: brown, in a cream frame, two brass knobs
local door = K.module("Door")
K.part(door, "DoorFrame", Vector3.new(22, 28, 1.2), K.front(0, 28, 25.5 + 0.6), CREAM)
K.part(door, "Door", Vector3.new(15, 24, 1.6), K.front(0, 26, 25.5 + 0.8), DOOR)
for _, x in ipairs({ -2.2, 2.2 }) do
	K.part(door, "Knob", Vector3.new(1.6, 1.6, 1.6), K.front(x, 25, 25.5 + 1.8), KNOB, nil, K.Ball)
end

-- Ground: cream plinth, a toy brick on each corner, blue and yellow brick steps up to the door
local base = K.module("Base")
K.box(base, "Plinth", -39.5, 40.75, 0, 7, -43, 34, CREAM)
K.brick(base, -37.5, 0, 30, 12, 11, 12, RED)
K.brick(base, 37.5, 0, 30, 12, 11, 12, BLUE)
K.brick(base, 35.5, 0, -41.5, 13, 11, 11, GREEN)
K.brick(base, -32.75, 0, -41.5, 13.5, 11, 11, YELLOW)
K.brick(base, 0, 0, 41.5, 30, 7.5, 11, BLUE, 3, 1)
K.brick(base, 0, 7, 30.5, 29, 4.5, 9, YELLOW, 3, 1)

-- The water tank: wooden barrel with two iron bands on four splayed wooden legs, a stepped plank roof and a knob
local tank = K.module("Tank")
local TX, TZ, TR = 0, -8.5, 25.5
K.part(tank, "Barrel", Vector3.new(43.5, 2 * TR, 2 * TR), CFrame.new(TX, 250.5, TZ) * K.UP, WOOD, "wood", K.Cyl)
for _, y in ipairs({ 238.5, 259.5 }) do
	K.part(tank, "Band", Vector3.new(4, 2 * TR + 3, 2 * TR + 3), CFrame.new(TX, y, TZ) * K.UP, BAND, nil, K.Cyl)
end
K.part(tank, "Eave", Vector3.new(2, 60, 60), CFrame.new(TX, 273, TZ) * K.UP, ROOF, "wood", K.Cyl)
local tiers = 12 -- r 29.5 at the eave down to ~2 at y 289: 1.35-stud steps read as a cone from a distance
for k = 1, tiers do
	local r = 29.5 * (1 - k / (tiers + 1))
	K.part(tank, "Roof", Vector3.new(1.45, 2 * r, 2 * r), CFrame.new(TX, 273.3 + 1.35 * k, TZ) * K.UP, ROOF, "wood", K.Cyl)
end
K.part(tank, "Knob", Vector3.new(5, 5, 5), CFrame.new(TX, 288.6, TZ), ROOF, "wood", K.Ball)
for _, s in ipairs({ { -1, 1 }, { 1, 1 }, { 1, -1 }, { -1, -1 } }) do
	local top = Vector3.new(TX + s[1] * 17.5, 229, TZ + s[2] * 16.5)
	local foot = Vector3.new(TX + s[1] * 20, 207, TZ + s[2] * 19)
	local mid = (top + foot) / 2
	K.part(tank, "Leg", Vector3.new(6, 6, (top - foot).Magnitude), CFrame.lookAt(mid, top), WOOD, "wood")
	K.part(tank, "Foot", Vector3.new(8, 5, 8), CFrame.new(foot.X, 207.5, foot.Z), CREAM)
	K.part(tank, "Collar", Vector3.new(7.5, 4, 7.5), CFrame.new(top.X, 226, top.Z), CREAM)
end

return K.finish()
