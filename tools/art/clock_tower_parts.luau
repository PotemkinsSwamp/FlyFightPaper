--!nocheck
-- Town rebuild batch 1: the clock tower from plain parts + the shared materials, instead of 16 sculpted pieces with
-- their own pictures (79 files -> 0 of its own). Run after tools/art/town_kit.luau (see its header). Builds
-- Workspace.PilotCompare.NewClockTower at PLACE, door facing +Z. Sizes measured in Studio from today's tower (a ray
-- every stud on each wall, 2026-11-30): floors, ledges, the window grid, door, ruler balcony, clocks, roof and flag.
local PLACE = CFrame.new(3300, 0.6, 0)
K.start("NewClockTower", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel; lessons: match colours in town).
local CARD, CREAM, GLASS = Color3.fromRGB(211, 160, 104), Color3.fromRGB(212, 196, 155), Color3.fromRGB(0, 64, 156)
local RED, BLUE, YELLOW, GREEN = K.C.red, K.C.blue, K.C.yellow, K.C.green -- red matched; the rest read 35-45% dark (review)
local ROOF, RULER, DOOR = Color3.fromRGB(25, 155, 60), Color3.fromRGB(218, 181, 4), Color3.fromRGB(6, 60, 130)
local RIM, FACE, INK = Color3.fromRGB(150, 96, 50), Color3.fromRGB(236, 224, 192), Color3.fromRGB(28, 24, 20)

-- The body: four floors of kraft walls (x +-46.5); the ground floor and the clock floor stand a little further out
local Z0, Z1 = -50.2, 37.7 -- back and front walls of the middle floors
local body = K.module("Body")
K.box(body, "Plinth", -51, 51, 0, 13, -56.8, 43.2, CARD, "smooth") -- flush with the ledges: no pedestal
K.box(body, "GroundWalls", -46.5, 46.5, 13, 58, Z0, 42.2, CARD, "smooth")
K.box(body, "Walls2", -46.5, 46.5, 71, 115, Z0, Z1, CARD, "smooth")
K.box(body, "Walls3", -46.5, 46.5, 128, 176, Z0, Z1, CARD, "smooth")
K.box(body, "ClockWalls", -48.5, 48.5, 190, 257, -52.5, 39.7, CARD, "smooth")
local ledges = { { 58, 71 }, { 115, 128 }, { 176, 190 }, { 257, 267 } }
local corner = { RED, BLUE, YELLOW, GREEN } -- front-left, front-right, back-right, back-left (the same on every ledge)
-- squat 13-wide bricks as tall as the ledge; the two front ones have a green half on the side, as today's
local function corners(y0, h)
	local spots = { { -46.5, 38.7 }, { 46.5, 38.7 }, { 46.5, -52.3 }, { -46.5, -52.3 } }
	for j, s in ipairs(spots) do
		if j <= 2 then
			local sx = s[1] > 0 and 1 or -1
			K.brick(body, s[1], y0, s[2] + 3.25, 13, h, 6.5, corner[j], 2, 1)
			K.brick(body, s[1] + sx * 3.25, y0, s[2] - 3.25, 6.5, h, 6.5, GREEN, 1, 1)
		else
			K.brick(body, s[1], y0, s[2], 13, h, 13, corner[j])
		end
	end
end
for _, l in ipairs(ledges) do
	K.ledge(body, -51, 51, l[1], l[2], -56.8, 43.2, CARD)
	corners(l[1], l[2] - l[1] + 0.1) -- 0.1 above the ledge: level tops flicker
end
corners(0, 13.1) -- and at the foot
K.ledge(body, -51, 51, 0, 13, -56.8, 43.2, CARD, 3, 9)
-- cream corner tape at the top and foot of each floor
for _, f in ipairs({ { 13, 58, 42.2, 46.5 }, { 71, 115, Z1, 46.5 }, { 128, 176, Z1, 46.5 }, { 190, 257, 39.7, 48.5 } }) do
	local z0 = f[4] == 48.5 and -52.5 or Z0
	K.tape(body, -f[4], f[4], z0, f[3], f[1] + 6, CREAM)
	K.tape(body, -f[4], f[4], z0, f[3], f[2] - 8, CREAM)
end

-- Windows: 19 x 22 cream frames with blue glass; three a floor (two on the clock floor), all four sides
local win = K.module("Windows")
local function row(faceAt, centres, y)
	for _, c in ipairs(centres) do K.window(win, faceAt(c, y), 19, 22, CREAM, GLASS, 3.5) end -- thick frames, as today's
end
local front = function(z) return function(x, y) return K.front(x, y, z) end end
local back = function(z) return function(x, y) return K.back(x, y, z) end end
local right = function(x) return function(z, y) return K.right(x, y, z) end end
local left = function(x) return function(z, y) return K.left(x, y, z) end end
row(front(42.2), { -29, 29 }, 35)
row(back(Z0), { -23.5, 0, 23.5 }, 35)
for _, y in ipairs({ 91, 152.5 }) do
	row(front(Z1), { -23.5, 0, 23.5 }, y); row(back(Z0), { -23.5, 0, 23.5 }, y)
	row(right(46.5), { 16, -7.5, -31.5 }, y); row(left(-46.5), { 16, -7.5, -31.5 }, y)
end
row(right(46.5), { 20, -4, -28 }, 35); row(left(-46.5), { 20, -4, -28 }, 35)
row(front(39.7), { -15.5, 15.5 }, 201); row(back(-52.5), { -15.5, 15.5 }, 201)
row(right(48.5), { 9.5, -21.5 }, 201); row(left(-48.5), { 9.5, -21.5 }, 201)

-- Door: blue, arched, in a cream frame; three toy-brick steps (blue, yellow, red)
local door = K.module("Door")
K.part(door, "DoorFrame", Vector3.new(25, 22, 1.2), K.front(0, 31, 42.2 + 0.6), CREAM)
K.part(door, "DoorArchFrame", Vector3.new(1.2, 25, 25), K.front(0, 42, 42.2 + 0.6) * K.OUT, CREAM, nil, K.Cyl)
K.part(door, "Door", Vector3.new(19, 22, 1.6), K.front(0, 31, 42.2 + 0.8), DOOR)
K.part(door, "DoorArch", Vector3.new(1.6, 19, 19), K.front(0, 42, 42.2 + 0.8) * K.OUT, DOOR, nil, K.Cyl)
-- a chunky stack at the door; each step's front row of studs shows below the next
K.brick(door, 0, 0, 49.2, 40, 6.5, 12, BLUE, 4, 2)
K.brick(door, 0, 6.5, 47.4, 30, 5, 8.4, YELLOW, 3, 2)
K.brick(door, 0, 11.5, 44.9, 22, 5, 5.4, RED, 2, 1)

-- Ruler balcony on the second ledge: a yellow ruler with ticks between two cream posts
local ruler = K.module("Ruler")
K.box(ruler, "Ruler", -27, 27, 129, 139, 47.3, 48.8, RULER)
for i = 0, 26 do
	local x, long = -26 + i * 2, i % 5 == 0
	K.box(ruler, "Tick", x - 0.15, x + 0.15, long and 133 or 135, 139, 48.8, 48.95, INK)
end
for _, x in ipairs({ -31, 31 }) do K.box(ruler, "Post", x - 2.5, x + 2.5, 123, 142, 44, 49, CREAM) end

-- Clocks on all four faces of the clock floor (hands fixed at ten past ten, as painted today)
local clocks = K.module("Clocks")
K.clock(clocks, K.front(0, 234, 39.7), 44, RIM, FACE, INK, 10, 8)
K.clock(clocks, K.back(0, 234, -52.5), 44, RIM, FACE, INK, 10, 8)
K.clock(clocks, K.right(48.5, 234, -6.4), 44, RIM, FACE, INK, 10, 8)
K.clock(clocks, K.left(-48.5, 234, -6.4), 44, RIM, FACE, INK, 10, 8)

-- Roof: green paper pyramid, a flagpole and a red swallow-tail flag
local roof = K.module("Roof")
K.pyramid(roof, 0, -6.4, 47.5, 267, 318, ROOF, "paper")
K.part(roof, "Pole", Vector3.new(22, 1.6, 1.6), CFrame.new(0, 327, -6.4) * K.UP, Color3.fromRGB(150, 110, 60), "wood", K.Cyl)
K.box(roof, "Flag", 0.8, 24, 325, 338, -6.7, -6.1, RED)
-- the tails: right-angled wedges, their points to the right, a V cut between them
K.part(roof, "FlagTail", Vector3.new(0.6, 6.5, 11), CFrame.fromMatrix(Vector3.new(29.5, 334.75, -6.4), Vector3.new(0, 0, -1), Vector3.new(0, -1, 0)), RED, nil, nil, "WedgePart")
K.part(roof, "FlagTail", Vector3.new(0.6, 6.5, 11), CFrame.fromMatrix(Vector3.new(29.5, 328.25, -6.4), Vector3.new(0, 0, 1), Vector3.new(0, 1, 0)), RED, nil, nil, "WedgePart")

return K.finish()
