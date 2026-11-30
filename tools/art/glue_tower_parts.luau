--!nocheck
-- Town rebuild batch 5: the glue tower from plain parts + the shared materials, instead of 8 sculpted pieces with
-- their own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewGlueTower at
-- PLACE in the same frame as today's copy from tools/art/town_measure.luau (door facing +Z). Sizes from a ray every
-- stud on each wall of today's tower (2026-11-30): the white bottle (x +-37.4, z -28.6..19.6, top at 86; corners round
-- r 5 in plan, shoulders r 12 at the sides and r 7 front and back), the blue label band with its yellow stripes and
-- sign, 19 windows with brown frames sunk 2 deep, the door under a striped awning, toy-brick steps and corner bricks,
-- two glue drips, and the orange cap. The cap is plain parts for now (a shared cone may replace it later): a 24-sided
-- ridged base and 16-sided neck (boxes turned round, their facets read as the ridges) under a nozzle of nine stacked
-- shrinking discs.
local PLACE = CFrame.new(3500, 0.6, 6400)
K.start("NewGlueTower", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel): today's toy blue reads deeper
-- and its yellow warmer than K.C on plain plastic; its card frames and door a lighter tan; its glass a deeper blue
local GREEN = K.C.green
local BLUE, YELLOW = Color3.fromRGB(4, 68, 164), Color3.fromRGB(238, 205, 24) -- label band, sign, awning, toy bricks
local GLASS = Color3.fromRGB(10, 54, 113)
local WHITE = Color3.fromRGB(240, 228, 204) -- the glue bottle
local ORANGE = Color3.fromRGB(255, 95, 24) -- the cap
local FRAME = Color3.fromRGB(214, 147, 98) -- brown card window frames (the card texture darkens it)
local DOOR, DOOR_FRAME = Color3.fromRGB(228, 153, 77), Color3.fromRGB(170, 112, 62)
local CREAM, TAPE = Color3.fromRGB(224, 200, 177), Color3.fromRGB(168, 168, 172) -- awning stripes and tabs; grey tape
local BRICK_RED = Color3.fromRGB(208, 40, 22) -- the top step and the back corner bricks read bright red today

local X, ZF, ZB, TOP = 37.4, 19.6, -28.6, 86 -- the bottle's walls and top
local RC, RS, RF = 5, 12, 7 -- corner radius in plan; shoulder radius at the sides and at front/back
local ZC = (ZF + ZB) / 2
local CX, CZ = 0, -4.1 -- the cap's axis

-- a rounded rectangle in plan (half-width hx, z from z0 to z1, corner radius r) from y0 to y1: two boxes + 4 posts
local function rrect(m, name, hx, z0, z1, r, y0, y1, color, kind)
	K.box(m, name, -hx, hx, y0, y1, z0 + r, z1 - r, color, kind)
	K.box(m, name, -hx + r, hx - r, y0, y1, z0, z1, color, kind)
	for _, x in ipairs({ -hx + r, hx - r }) do for _, z in ipairs({ z0 + r, z1 - r }) do
		K.part(m, name, Vector3.new(y1 - y0, 2 * r, 2 * r), CFrame.new(x, (y0 + y1) / 2, z) * K.UP, color, kind, K.Cyl)
	end end
end

-- The bottle: a rounded box. Walls with round corners (posts), then the shoulders: a long cylinder along each top
-- edge (r 12 at the sides, r 7 front and back) and a slab on top. Each top corner is a ball on its post and a chain of
-- four smaller balls joined by rods along the line where the two shoulders meet (placed to touch both, so none pokes
-- out; checked against the measured shape a quarter stud apart)
local body = K.module("Bottle")
local PX = X - RC -- the corner posts' axes are at x +-PX
K.box(body, "Wall", -X, X, 0, TOP - RS, ZB + RC, ZF - RC, WHITE)
K.box(body, "Wall", -PX, PX, 0, TOP - RF, ZB, ZF, WHITE)
K.box(body, "Top", -(X - RS), X - RS, TOP - RS, TOP, ZB + RF, ZF - RF, WHITE)
local YP, RB = TOP - 11, 3.5 -- post height; the small corner balls
for _, s in ipairs({ -1, 1 }) do
	K.part(body, "SideShoulder", Vector3.new(ZF - ZB - 2 * RC, 2 * RS, 2 * RS), CFrame.new(s * (X - RS), TOP - RS, ZC) * CFrame.Angles(0, math.pi / 2, 0), WHITE, nil, K.Cyl)
	K.part(body, "FrontShoulder", Vector3.new(2 * (X - RS + 3), 2 * RF, 2 * RF), CFrame.new(0, TOP - RF, s > 0 and ZF - RF or ZB + RF), WHITE, nil, K.Cyl)
	for _, t in ipairs({ 1, -1 }) do -- front, back
		local function at(x, y, dz) return CFrame.new(s * x, y, t > 0 and ZF - dz or ZB + dz) end -- dz in from the wall
		K.part(body, "Post", Vector3.new(YP, 2 * RC, 2 * RC), at(PX, YP / 2, RC) * K.UP, WHITE, nil, K.Cyl)
		K.part(body, "Corner", Vector3.new(2 * RC, 2 * RC, 2 * RC), at(PX, YP, RC), WHITE, nil, K.Ball)
		local prev
		for _, deg in ipairs({ 0, 25, 50, 75 }) do
			local a = math.rad(deg)
			local y, dz = TOP - RF + (RF - RB) * math.sin(a), RF - (RF - RB) * math.cos(a)
			local x = X - RS + math.sqrt((RS - RB) ^ 2 - (y - (TOP - RS)) ^ 2)
			local c = at(x, y, dz).Position
			K.part(body, "Corner", Vector3.new(2 * RB, 2 * RB, 2 * RB), CFrame.new(c), WHITE, nil, K.Ball)
			if prev then -- a rod between neighbours smooths the balls into one rounded edge
				K.part(body, "Corner", Vector3.new((c - prev).Magnitude, 2 * RB, 2 * RB), CFrame.lookAt((c + prev) / 2, c) * CFrame.Angles(0, math.pi / 2, 0), WHITE, nil, K.Cyl)
			end
			prev = c
		end
	end
end

-- The label: a blue band 1 proud right round the bottle, two yellow stripes on it, and the big yellow sign on the front
local label = K.module("Label")
rrect(label, "Band", X + 1, ZB - 1, ZF + 1, RC + 1, 32.5, 52.3, BLUE)
for _, y in ipairs({ 39, 43.3 }) do rrect(label, "Stripe", X + 1.15, ZB - 1.15, ZF + 1.15, RC + 1.15, y, y + 2.3, YELLOW) end
K.box(label, "Sign", -21, 21, 37.6, 50.1, ZF + 1, ZF + 1.45, YELLOW)
-- grey tape across each corner just over and under the band
for _, x in ipairs({ -1, 1 }) do for _, z in ipairs({ -1, 1 }) do for _, y in ipairs({ 31, 53.8 }) do
	local c = Vector3.new(x * (X - RC), y, z > 0 and ZF - RC or ZB + RC)
	local n = Vector3.new(x, 0, z).Unit
	K.part(label, "Tape", Vector3.new(5, 2.8, 0.3), CFrame.lookAt(c + n * (RC * 1.02 + 0.15), c + n * 10), TAPE)
end end end

-- Windows: brown card frames standing 2 proud round glass on the wall (so the glass sits 2 deep), each with a lamp,
-- a pot plant or a box inside; cream tape tabs on the top corners of the upper ones
local win = K.module("Windows")
local n = 0
local function window(cf, w, h, bx, by, upper)
	local d = 2
	K.part(win, "Frame", Vector3.new(bx, h, d), cf * CFrame.new(-(w - bx) / 2, 0, d / 2), FRAME, "card")
	K.part(win, "Frame", Vector3.new(bx, h, d), cf * CFrame.new((w - bx) / 2, 0, d / 2), FRAME, "card")
	K.part(win, "Frame", Vector3.new(w - 2 * bx, by, d), cf * CFrame.new(0, (h - by) / 2, d / 2), FRAME, "card")
	K.part(win, "Frame", Vector3.new(w - 2 * bx, by, d), cf * CFrame.new(0, -(h - by) / 2, d / 2), FRAME, "card")
	local gw, gh = w - 2 * bx, h - 2 * by
	K.part(win, "Pane", Vector3.new(gw + 0.2, gh + 0.2, 0.2), cf * CFrame.new(0, 0, 0.1), GLASS)
	n += 1
	local lamp = n % 3 ~= 1
	if lamp then K.part(win, "Lamp", Vector3.new(3, 1.6, 0.3), cf * CFrame.new(0, gh / 2 - 2.2, 0.35), YELLOW) end
	local px = (n % 2 == 0) and -gw / 4 or gw / 4
	K.part(win, "Pot", Vector3.new(2.8, 2.4, 0.3), cf * CFrame.new(px, -gh / 2 + 1.2, 0.35), (n % 4 == 3) and BRICK_RED or YELLOW)
	K.part(win, "Plant", Vector3.new(2.6, 2.6, 0.3), cf * CFrame.new(px, -gh / 2 + 3.6, 0.35) * CFrame.Angles(0, 0, math.pi / 4), GREEN)
	K.part(win, "Box", Vector3.new(2.6, 2.6, 0.3), cf * CFrame.new(-px * 1.1, -gh / 2 + 1.3, 0.35), (n % 2 == 0) and GREEN or Color3.fromRGB(205, 90, 30))
	if upper then
		for _, s in ipairs({ -1, 1 }) do K.part(win, "Tab", Vector3.new(2.8, 3.4, 0.3), cf * CFrame.new(s * (w / 2 - 1), h / 2, d + 0.15), CREAM) end
	end
end
for _, x in ipairs({ -22.2, 0, 22.2 }) do
	window(K.front(x, 63.5, ZF), 17, 17, 3, 2.5, true)
	window(K.back(x, 63.5, ZB), 17, 17, 3, 2.5, true)
	if x ~= 0 then window(K.front(x, 20, ZF), 16, 16, 2, 2) end
	window(K.back(x, 20, ZB), 16, 16, 2, 2)
end
for _, z in ipairs({ ZC + 10.7, ZC - 10.7 }) do
	window(K.right(X, 63.5, z), 16, 17, 2.5, 2.5, true); window(K.left(X, 63.5, z), 16, 17, 2.5, 2.5, true)
	window(K.right(X, 20, z), 16, 16, 2, 2); window(K.left(X, 20, z), 16, 16, 2, 2)
end

-- Door: wooden door with a small blue window and a yellow knob in a darker frame, under a blue and cream awning
local door = K.module("Door")
K.box(door, "DoorFrame", -10.4, 10.4, 9, 26, ZF, ZF + 1, DOOR_FRAME, "card")
K.box(door, "Door", -8, 8, 10.4, 24, ZF + 1, ZF + 1.3, DOOR, "card")
K.box(door, "DoorWindow", -3.6, 2.6, 18, 22.6, ZF + 1.3, ZF + 1.5, GLASS)
K.part(door, "Knob", Vector3.new(2.2, 2.2, 2.2), CFrame.new(4.6, 14.5, ZF + 1.9), YELLOW, nil, K.Ball)
for _, x in ipairs({ -10.9, 10.9 }) do -- brackets under the awning's ends
	K.part(door, "Bracket", Vector3.new(1, 5, 7), CFrame.new(x, 24.5, ZF + 1 + 3.5) * CFrame.Angles(math.pi, 0, 0), DOOR_FRAME, nil, nil, "WedgePart")
end
-- five stripes, each a sloping roof strip from the wall (y 35) out to the front (y 30) and a hanging flap
local slope = Vector3.new(0, -5, 8)
for i = 1, 5 do
	local x, col = -13 + (i - 0.5) * 5.2, (i % 2 == 1) and BLUE or CREAM
	local a = Vector3.new(x, 35, ZF + 1)
	K.part(door, "Awning", Vector3.new(5.2, 0.6, slope.Magnitude), CFrame.lookAt(a + slope / 2, a + slope), col)
	K.box(door, "Awning", x - 2.6, x + 2.6, 27, 30.3, ZF + 8.7, ZF + 9.3, col)
end

-- Toy bricks: three steps at the door (blue, yellow, red; each one's studs showing in front of the next) and a stack
-- on each corner of the bottle
local bricks = K.module("Bricks")
local function studs(x0, x1, cols, y, z, color)
	for i = 1, cols do
		K.part(bricks, "Stud", Vector3.new(1.2, 2.4, 2.4), CFrame.new(x0 + (i - 0.5) * (x1 - x0) / cols, y + 0.6, z) * K.UP, color, nil, K.Cyl)
	end
end
K.box(bricks, "Step", -11.5, 11.5, 0, 3.6, ZF, ZF + 12, BLUE); studs(-11.5, 11.5, 6, 3.6, ZF + 10, BLUE)
K.box(bricks, "Step", -10.5, 10.5, 3.6, 7.4, ZF, ZF + 8, YELLOW); studs(-10.5, 10.5, 6, 7.4, ZF + 7, YELLOW)
K.box(bricks, "Step", -9.5, 9.5, 7.4, 10.4, ZF, ZF + 6, BRICK_RED)
studs(-9.5, 9.5, 5, 10.4, ZF + 4.5, BRICK_RED); studs(-9.5, 9.5, 5, 10.4, ZF + 1.5, BRICK_RED)
-- corner stacks: a 9 x 10 blue brick, a small 5 x 5 brick on its outer corner (yellow at the front, red at the back);
-- the front-right one is half red on its back half, as today's
for _, c in ipairs({ { -1, 1, YELLOW }, { 1, 1, YELLOW }, { -1, -1, BRICK_RED }, { 1, -1, BRICK_RED } }) do
	local sx, sz = c[1], c[2]
	local x = sx * 34.9
	local z = sz > 0 and 18.6 or -26.9
	local d = sz > 0 and 10 or 9
	if sx > 0 and sz > 0 then
		K.brick(bricks, x, 0, z + 2.5, 9, 8, 5, BLUE, 2, 1)
		K.brick(bricks, x, 0, z - 2.5, 9, 8, 5, BRICK_RED, 2, 1)
	else
		K.brick(bricks, x, 0, z, 9, 8, d, BLUE)
	end
	K.brick(bricks, sx * 36.9, 8, sz > 0 and 19.1 or -28.4, 5, 4.5, 5, c[3])
end

-- Glue drips: two white runs from the top over the front-left shoulder and down the wall, a blob at each end
local drips = K.module("Drips")
local function rod(a, b, r) -- a round strand from a to b
	K.part(drips, "Drip", Vector3.new((b - a).Magnitude, 2 * r, 2 * r), CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0), WHITE, nil, K.Cyl)
end
for _, dr in ipairs({ { -25.4, 2.2, 75.5 }, { -29.6, 1.7, 76.5 } }) do
	local x, r, yEnd = dr[1], dr[2], dr[3]
	local R = RF + 0.4 * r -- the strand's centre line, a little sunk into the shoulder
	local function arc(deg) return Vector3.new(x, TOP - RF + R * math.sin(math.rad(deg)), ZF - RF + R * math.cos(math.rad(deg))) end
	local pts = { Vector3.new(x, TOP - 0.2 * r, ZF - RF - 4), arc(60), arc(20), Vector3.new(x, yEnd, ZF + 0.4 * r) }
	for i = 1, 3 do rod(pts[i], pts[i + 1], r) end
	for i = 2, 3 do K.part(drips, "Drip", Vector3.new(2 * r, 2 * r, 2 * r), CFrame.new(pts[i]), WHITE, nil, K.Ball) end
	K.part(drips, "Drip", Vector3.new(2.5 * r, 2.5 * r, 2.5 * r), CFrame.new(pts[4]), WHITE, nil, K.Ball)
end

-- The cap: a white collar on the bottle, the orange cap's flange and ridged base, three steps in, the ridged neck, and
-- the nozzle of stacked shrinking discs
local cap = K.module("Cap")
local function disc(name, r, y0, y1, color)
	K.part(cap, name, Vector3.new(y1 - y0, 2 * r, 2 * r), CFrame.new(CX, (y0 + y1) / 2, CZ) * K.UP, color, nil, K.Cyl)
end
local function ridged(name, r, sides, y0, y1) -- a prism of `sides` faces (r = to the faces): sides/2 boxes turned round
	for k = 0, sides / 2 - 1 do
		K.part(cap, name, Vector3.new(2 * r * math.tan(math.pi / sides), y1 - y0, 2 * r), CFrame.new(CX, (y0 + y1) / 2, CZ) * CFrame.Angles(0, k * 2 * math.pi / sides, 0), ORANGE)
	end
end
disc("Collar", 17.5, TOP - 1, 89, WHITE)
disc("Flange", 15.5, 89, 91, ORANGE)
ridged("Base", 14.3, 24, 91, 102)
disc("Step", 12.5, 102, 103, ORANGE); disc("Step", 11.5, 103, 104, ORANGE); disc("Step", 9.6, 104, 105, ORANGE)
ridged("Neck", 8.3, 16, 105, 113)
disc("Step", 7.5, 113, 115, ORANGE)
for k = 1, 9 do disc("Nozzle", 6.3 - (k - 1) * 0.5, 115 + (k - 1) * 1.05, 115 + k * 1.05 + 0.05, ORANGE) end
K.part(cap, "Tip", Vector3.new(3.2, 3.2, 3.2), CFrame.new(CX, 123.6, CZ), ORANGE, nil, K.Ball)

return K.finish()
