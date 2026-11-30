--!nocheck
-- Town rebuild batch 3: the tape-roll tower from plain parts + the shared materials, instead of 16 sculpted pieces
-- with their own pictures. Run after tools/art/town_kit.luau (see its header). Builds
-- Workspace.PilotCompare.NewTapeRollTower at PLACE, door facing +Z. Sizes measured in Studio from today's tower (a ray
-- every stud on each wall, 2026-11-30): the kraft box, cream corner blocks, 3 x 3 window grid front and back, one
-- window a floor on the sides, red door, toy-brick steps, and the tape roll on the roof. The roll is a thick ring you
-- fly through: a loop of short boxes (cream tape outside, brown card core inside), solid where today's invisible
-- `tape-roll-tower/wall-*` boxes stand, hole open (r < 23).
local PLACE = CFrame.new(5700, 0.6, 3600)
K.start("NewTapeRollTower", PLACE)

local CARD, CREAM = K.C.card, K.C.cream
-- The building's own colours (no K.C match), measured on screen in town against today's (same camera, scaled per channel)
local TAPE, CORE = Color3.fromRGB(241, 218, 166), Color3.fromRGB(203, 151, 101) -- the roll's paper tape and card core
local FRAME, GLASS = Color3.fromRGB(20, 103, 213), Color3.fromRGB(2, 22, 121) -- bright blue window frames, deep panes
local DOOR, DOOR_FRAME = Color3.fromRGB(255, 10, 8), Color3.fromRGB(218, 25, 18) -- today's red door in a darker frame
local STEP_BLUE = Color3.fromRGB(12, 105, 206) -- today's top step reads 25% brighter than K.C.blue

-- The body: one kraft box (x +-50.3, z -41.1..17.1, roof at 192) with thin darker seams where today's card bands meet
local X0, X1, Z0, Z1, TOP = -50.3, 50.3, -41.1, 17.1, 192
local body = K.module("Body")
K.box(body, "Walls", X0, X1, 0, TOP, Z0, Z1, CARD, "smooth")
for _, y in ipairs({ 17, 58, 72, 99, 112, 138, 152, 178 }) do
	K.box(body, "Course", X0 - 0.1, X1 + 0.1, y - 0.2, y + 0.2, Z0 - 0.1, Z1 + 0.1, CARD:Lerp(Color3.new(), 0.25)).CanCollide = false
end
-- cream corner blocks, 12 along each face, standing 0.5 proud; the top ones show as squares on the roof
for _, b in ipairs({ { 0, 17 }, { 58, 72 }, { 99, 112 }, { 138, 152 }, { 178, TOP + 0.1 } }) do
	for _, c in ipairs({ { X0, Z1 }, { X1, Z1 }, { X1, Z0 }, { X0, Z0 } }) do
		local sx, sz = c[1] > 0 and 1 or -1, c[2] > 0 and 1 or -1
		local xa, xb = c[1] - sx * 12, c[1] + sx * 0.5
		local za, zb = c[2] - sz * 12, c[2] + sz * 0.5
		K.box(body, "Quoin", math.min(xa, xb), math.max(xa, xb), b[1], b[2], math.min(za, zb), math.max(za, zb), CREAM) -- plain: today's read as bright tape
	end
end

-- Windows: bright blue frames with four dark panes (a cross of frame bars); 3 a floor front and back, 1 on each side
local win = K.module("Windows")
local function window(cf, w, h, proud)
	K.window(win, cf, w, h, FRAME, GLASS, 2.6, proud) -- chunky as today's: its panes sit deep, so its frames read thick
	K.part(win, "Bar", Vector3.new(2.4, h - 5.2, 0.4), cf * CFrame.new(0, 0, proud + 0.25), FRAME)
	K.part(win, "Bar", Vector3.new(w - 5.2, 2.4, 0.4), cf * CFrame.new(0, 0, proud + 0.25), FRAME)
end
for _, y in ipairs({ 85.5, 125.3, 165.3 }) do
	for _, x in ipairs({ -29.3, -0.3, 28.7 }) do window(K.front(x, y, Z1), 18, 20.5, 1.5) end
	for _, x in ipairs({ 29.3, 0.3, -28.7 }) do window(K.back(x, y, Z0), 18, 20.5, 1.5) end
	window(K.right(X1, y, -12), 22, 21, 2); window(K.left(X0, y, -12), 22, 21, 2)
end

-- Door: red, sunk in a darker red frame (posts and lintel), a raised panel, a yellow knob on each side
local door = K.module("Door")
K.box(door, "DoorFrame", -15.3, -12.3, 17, 58, Z1, Z1 + 1, DOOR_FRAME)
K.box(door, "DoorFrame", 10.7, 14.7, 17, 58, Z1, Z1 + 1, DOOR_FRAME)
K.box(door, "DoorFrame", -12.3, 10.7, 55, 58, Z1, Z1 + 1, DOOR_FRAME)
K.box(door, "Door", -12.3, 10.7, 17, 55, Z1, Z1 + 0.4, DOOR)
K.box(door, "Panel", -9.3, 7.7, 21, 51, Z1 + 0.4, Z1 + 0.7, DOOR:Lerp(Color3.new(), 0.12))
for _, x in ipairs({ -13.8, 12.7 }) do K.part(door, "Knob", Vector3.new(2.3, 2.3, 2.3), CFrame.new(x, 36, Z1 + 1.4), K.C.yellow, nil, K.Ball) end

-- Steps: three toy bricks (green plate, yellow, blue), each one's front row of studs showing below the next
local function studs(x0, x1, n, y, z, s, color)
	for i = 1, n do
		K.part(door, "Stud", Vector3.new(s * 0.5, s, s), CFrame.new(x0 + (i - 0.5) * (x1 - x0) / n, y + s * 0.25, z) * K.UP, color, nil, K.Cyl)
	end
end
local SX0, SX1 = -18.3, 16.7
K.box(door, "Brick", SX0, SX1, 0, 4, Z1, 42.6, K.C.green)
studs(SX0, SX1, 5, 4, 39.1, 4.3, K.C.green)
K.box(door, "Brick", SX0, SX1, 4, 10, Z1, 35.6, K.C.yellow)
studs(SX0, SX1, 5, 10, 31.6, 4.3, K.C.yellow)
K.brick(door, (SX0 + SX1) / 2, 10, (Z1 + 27.6) / 2, SX1 - SX0, 4.5, 27.6 - Z1, STEP_BLUE, 5, 2)

-- The tape roll standing on the roof (centre y 227, z -12; 24.8 thick): cream tape r 26.6..43 (40 boxes), brown card
-- core r 23..27.2 (24 boxes, 0.2 inset so its face shows as a ring and never fights the tape's), sunk 8 into the roof
local roll = K.module("TapeRoll")
local C, DEPTH = CFrame.new(0, 227, -12), 24.8
local function ring(name, r0, r1, n, depth, color, kind)
	local L = 2 * r1 * math.tan(math.pi / n) + 0.05
	for k = 0, n - 1 do
		K.part(roll, name, Vector3.new(r1 - r0, L, depth), C * CFrame.Angles(0, 0, k * 2 * math.pi / n) * CFrame.new((r0 + r1) / 2, 0, 0), color, kind)
	end
end
ring("Tape", 26.6, 43, 40, DEPTH, TAPE, nil) -- plain: smooth paper tape
ring("Core", 23, 27.2, 24, DEPTH - 0.4, CORE, "smooth")
-- the slot in the roof the roll stands in: a dark line along each face of the roll
for _, z in ipairs({ 0.4, -24.4 }) do
	local zs = z > -12 and 1 or -1
	K.box(roll, "Slot", -36, 36, TOP, TOP + 0.06, math.min(z, z + 2 * zs), math.max(z, z + 2 * zs), CARD:Lerp(Color3.new(), 0.5)).CanCollide = false
end

return K.finish()
