--!nocheck
-- Town rebuild: the south monorail station from plain parts + the shared materials, instead of 36 sculpted pieces with
-- their own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.
-- NewMonorailStationSouth at PLACE, door facing +Z (Blender x -> X, Blender z -> Y, Blender -y -> Z).
-- Sizes from today's station measured in Studio (a ray every stud on each wall, 2026-11-30), its piece bounds
-- (assets/models/monorail-station-south/parts.json, sizes.md; everything above the legs lifted 20 on 2026-10-17) and
-- close-ups: two toy-brick legs (six courses of three full-depth blocks, yellow-yellow-blue twice from the ground, studs
-- under the tin), a red lunch tin with a silver bottom rim, lid, three rolled rims and clasps, three open windows a side
-- and the monorail tunnel open end to end (along X) through the tin, lined in silver.
-- Collision: the tin is solid where today's invisible walls are (tools/town_toys.py `_TIN`: floor y 103..120, roof
-- 162..167, long walls z +-31..40 with the window holes), corners rounded; nothing stands in the tunnel (z -31..31,
-- y 120..162), the windows or the road under it. Trims (frames, reveals, rims, tubes, clasps, studs, door, windows,
-- brick joints) are CanCollide false.
local PLACE = CFrame.new(3300, 0.6, 1600)
K.start("NewMonorailStationSouth", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, per channel, two steps; lessons: match colours in
-- town). Today's tin is glossy enamel, its metal a grey picture and the bricks toy plastic, so all are plain plastic (no
-- cardboard picture, no metal shine: in the shaded tunnel the metal read brown), brighter than K.C's painted colours.
local RED, CREAM = Color3.fromRGB(205, 28, 24), Color3.fromRGB(215, 196, 153)
local SILVER, PLATE = Color3.fromRGB(160, 182, 195), Color3.fromRGB(147, 151, 143)
local LINING = Color3.fromRGB(208, 226, 234) -- the same grey inside the tunnel and the window reveals: in the shade there
                                            -- today's picture reads lighter than the outside metal (measured 1.3-1.6x)
local YELLOW, BLUE, GREEN = Color3.fromRGB(196, 166, 26), Color3.fromRGB(8, 105, 158), Color3.fromRGB(5, 107, 61)
local PANE = Color3.fromRGB(3, 72, 122)
local function deco(p) p.CanCollide = false; return p end
local function dark(c, k) return Color3.new(c.R * k, c.G * k, c.B * k) end

-- a rounded slab: plan corners of radius r, half sizes hx, hz, from y0 to y1 (2 boxes + 4 upright cylinders)
local function slab(m, name, y0, y1, hx, hz, r, color, kind, solid)
	local ps = {
		K.box(m, name, -hx + r, hx - r, y0, y1, -hz, hz, color, kind),
		K.box(m, name, -hx, hx, y0, y1, -hz + r, hz - r, color, kind),
	}
	for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
		table.insert(ps, K.part(m, name .. "Corner", Vector3.new(y1 - y0, 2 * r, 2 * r), CFrame.new(sx * (hx - r), (y0 + y1) / 2, sz * (hz - r)) * K.UP, color, kind, K.Cyl))
	end end
	if not solid then for _, p in ipairs(ps) do deco(p) end end
end

-- LEGS: x 44.1..84.9 each side, z +-40; six courses of three full-depth blocks (0.2 joints showing a darker core),
-- 3 x 4 studs on top under the tin; cream base plates; front: windows (left top, right top and bottom), green door
local legs = K.module("Legs")
local COURSES = { { 1.3, 16, YELLOW }, { 16.2, 32.1, YELLOW }, { 32.3, 48.3, BLUE }, { 48.5, 64.5, YELLOW },
	{ 64.7, 80.6, YELLOW }, { 80.8, 96.8, BLUE } }
for _, sx in ipairs({ -1, 1 }) do
	local a = 44.1 -- inner face; blocks counted outward
	K.box(legs, "BasePlate", sx > 0 and 44 or -88, sx > 0 and 88 or -44, 0, 1.3, -46, 46, PLATE)
	for i, c in ipairs(COURSES) do
		deco(K.box(legs, "Joint", sx * (a + 0.2), sx * (a + 40.6), c[1] - (i > 1 and 0.2 or 0), c[2], -39.8, 39.8, dark(c[3], 0.8)))
		for b = 0, 2 do
			local x0, x1 = a + b * 13.6 + (b > 0 and 0.1 or 0), a + (b + 1) * 13.6 - (b < 2 and 0.1 or 0)
			K.box(legs, "Block", math.min(sx * x0, sx * x1), math.max(sx * x0, sx * x1), c[1], c[2], -40, 40, c[3])
		end
	end
	for b = 0, 2 do for _, z in ipairs({ -31, -10, 10, 31 }) do
		deco(K.part(legs, "Stud", Vector3.new(3.2, 6.5, 6.5), CFrame.new(sx * (a + (b + 0.5) * 13.6), 98.4, z) * K.UP, BLUE, nil, K.Cyl))
	end end
end
for _, w in ipairs({ { -64.5, 75 }, { 64.5, 75 }, { 64.5, 20 } }) do
	K.window(legs, K.front(w[1], w[2], 40), 17, 20, CREAM, PANE, 2, 1.5)
end
-- the door: cream frame, green door with a raised panel and a yellow knob, green studded step
deco(K.box(legs, "DoorFrame", -73, -56, 4.3, 31, 40, 41.5, CREAM))
deco(K.box(legs, "Door", -71, -58, 4.3, 29, 41.5, 41.8, GREEN))
deco(K.box(legs, "DoorPanel", -69.5, -59.5, 15, 27, 41.8, 42.1, dark(GREEN, 0.85)))
deco(K.part(legs, "Knob", Vector3.new(1.6, 1.6, 1.6), CFrame.new(-60, 11, 42.4), YELLOW, nil, K.Ball))
K.brick(legs, -64.5, 1.3, 43, 20, 3, 7, GREEN, 4, 1)
for _, p in ipairs(legs:GetChildren()) do
	if p.Name == "Frame" or p.Name == "Pane" or p.Name == "Stud" or (p.Name == "Brick" and p.Position.Y < 10) then deco(p) end
end

-- THE TIN: x +-85, z +-40, red body y 103..163, corners and bottom edges rounded r 4.5 (keeps the round corners inside
-- the 9-thick walls, out of the tunnel)
local X, Z, R = 85, 40, 4.5
local T0, T1 = 120, 162 -- tunnel floor and ceiling; tunnel walls at z +-31
local YB = 103 + R
local WIN = { { -75, -29 }, { -23, 23 }, { 29, 75 } } -- clear window spans (x), y 125..155
local GAP = 0.6 -- today's wall holes are 0.6 bigger all round than the clear window (the reveals fill it)
local tin = K.module("Tin")
K.box(tin, "Floor", -X + R, X - R, 103, T0 - 0.5, -Z + R, Z - R, RED)
K.box(tin, "Floor", -X, X, YB, T0 - 0.5, -Z + R, Z - R, RED)
K.box(tin, "Floor", -X + R, X - R, YB, T0 - 0.5, -Z, Z, RED)
for _, s in ipairs({ -1, 1 }) do
	K.part(tin, "BottomEdge", Vector3.new(2 * (X - R), 2 * R, 2 * R), CFrame.new(0, YB, s * (Z - R)), RED, nil, K.Cyl)
	K.part(tin, "BottomEdge", Vector3.new(2 * (Z - R), 2 * R, 2 * R), CFrame.new(s * (X - R), YB, 0) * CFrame.Angles(0, math.pi / 2, 0), RED, nil, K.Cyl)
end
for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
	K.part(tin, "BottomCorner", Vector3.new(2 * R, 2 * R, 2 * R), CFrame.new(sx * (X - R), YB, sz * (Z - R)), RED, nil, K.Ball)
	K.part(tin, "Corner", Vector3.new(163 - YB, 2 * R, 2 * R), CFrame.new(sx * (X - R), (YB + 163) / 2, sz * (Z - R)) * K.UP, RED, nil, K.Cyl)
	K.box(tin, "EndStrip", sx > 0 and X - R or -X, sx > 0 and X or -X + R, T0 - 0.5, 163, sz > 0 and 31.5 or -Z + R, sz > 0 and Z - R or -31.5, RED)
end end
-- long walls (z 31.5..40 each side; the inner 0.5 is the silver lining), holes round the windows
local lining = K.module("Lining")
for _, sz in ipairs({ -1, 1 }) do
	local z0, z1 = sz > 0 and 31.5 or -Z, sz > 0 and Z or -31.5
	local l0, l1 = sz > 0 and 31 or -31.5, sz > 0 and 31.5 or -31
	local ya, yb = 125 - GAP, 155 + GAP
	local function wall(x0, x1, y0, y1)
		K.box(tin, "Wall", x0, x1, y0, y1, z0, z1, RED)
		K.box(lining, "Lining", x0 <= -X + R and -84.9 or x0, x1 >= X - R and 84.9 or x1, y0, y1, l0, l1, LINING, nil)
	end
	wall(-X + R, X - R, T0 - 0.5, ya)
	wall(-X + R, X - R, yb, 163)
	wall(-X + R, WIN[1][1] - GAP, ya, yb)
	wall(WIN[1][2] + GAP, WIN[2][1] - GAP, ya, yb)
	wall(WIN[2][2] + GAP, WIN[3][1] - GAP, ya, yb)
	wall(WIN[3][2] + GAP, X - R, ya, yb)
end
K.box(lining, "LiningFloor", -84.9, 84.9, T0 - 0.5, T0, -31, 31, LINING, nil)
K.box(lining, "LiningCeiling", -84.9, 84.9, T1, T1 + 0.5, -31, 31, LINING, nil)
K.box(tin, "Roof", -X, X, T1 + 0.5, 163, -31.5, 31.5, RED) -- the thin red band over each tunnel end

-- windows: cream frames 1.2 wide standing 1.5 proud, silver reveals in the 0.6 round the clear hole
local win = K.module("Windows")
for _, sz in ipairs({ -1, 1 }) do
	local fz0, fz1 = sz > 0 and Z or -41.5, sz > 0 and 41.5 or -Z
	local rz0, rz1 = sz > 0 and 31.5 or -Z, sz > 0 and Z or -31.5
	for _, w in ipairs(WIN) do
		local x0, x1 = w[1], w[2]
		deco(K.box(win, "Frame", x0 - 1.2, x1 + 1.2, 155, 156.2, fz0, fz1, CREAM))
		deco(K.box(win, "Frame", x0 - 1.2, x1 + 1.2, 123.8, 125, fz0, fz1, CREAM))
		deco(K.box(win, "Frame", x0 - 1.2, x0, 125, 155, fz0, fz1, CREAM))
		deco(K.box(win, "Frame", x1, x1 + 1.2, 125, 155, fz0, fz1, CREAM))
		deco(K.box(win, "Reveal", x0 - GAP, x1 + GAP, 155, 155 + GAP, rz0, rz1, LINING, nil))
		deco(K.box(win, "Reveal", x0 - GAP, x1 + GAP, 125 - GAP, 125, rz0, rz1, LINING, nil))
		deco(K.box(win, "Reveal", x0 - GAP, x0, 125, 155, rz0, rz1, LINING, nil))
		deco(K.box(win, "Reveal", x1, x1 + GAP, 125, 155, rz0, rz1, LINING, nil))
	end
end

-- silver: bottom rim plate, the lid, three rolled rims, the rolled tube round each tunnel end, clasps and hinges
local metal = K.module("Metal")
slab(metal, "BottomRim", 100, 103, X, Z, R, SILVER, nil, true)
slab(metal, "Lid", 163, 169.3, X, Z, R, SILVER, nil, true)
for _, y in ipairs({ 102, 163.3, 169.2 }) do slab(metal, "RolledRim", y - 0.7, y + 0.7, X + 0.25, Z + 0.25, R + 0.25, SILVER, nil) end
for _, sx in ipairs({ -1, 1 }) do
	local x = sx * 85.5
	for _, z in ipairs({ -33, 33 }) do
		deco(K.part(metal, "EndTube", Vector3.new(46, 0.65, 0.65), CFrame.new(x, 141, z) * K.UP, SILVER, nil, K.Cyl))
	end
	deco(K.part(metal, "EndTube", Vector3.new(66, 0.65, 0.65), CFrame.new(x, 118, 0) * CFrame.Angles(0, math.pi / 2, 0), SILVER, nil, K.Cyl))
end
for _, x in ipairs({ -52, 52 }) do
	deco(K.box(metal, "Clasp", x - 5, x + 5, 157.5, 167, Z, Z + 1.5, SILVER, nil))
	deco(K.part(metal, "ClaspBarrel", Vector3.new(8, 1.6, 1.6), CFrame.new(x, 166, Z + 1.6), SILVER, nil, K.Cyl))
	deco(K.box(metal, "Hinge", x - 6, x + 6, 159, 167, -Z - 1, -Z, SILVER, nil))
	deco(K.part(metal, "HingePin", Vector3.new(12, 1.6, 1.6), CFrame.new(x, 165.5, -Z - 1.2), SILVER, nil, K.Cyl))
end

return K.finish()
