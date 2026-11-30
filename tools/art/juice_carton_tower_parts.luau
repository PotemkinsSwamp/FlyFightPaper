--!nocheck
-- Town rebuild batch 4: the juice-carton tower from plain parts + the shared kit, instead of 16 sculpted pieces with
-- their own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewJuiceCartonTower
-- at PLACE in the same frame as today's copy from tools/art/town_measure.luau (door facing +Z). Sizes from a ray every
-- stud on each wall of today's tower (2026-11-30): two painted cartons side by side with a 2-stud slit between them
-- (blue on the left, green on the right, both sides blue, a V fold at the top of each side), two cream-framed windows
-- a carton on two floors front and back (the back ones are painted flat today), the red door and the yellow step on a
-- blue plate; on top a red juice box lying on its side with cream folded ends and the striped bendy straw.
local PLACE = CFrame.new(6800, 0.6, 5000)
K.start("NewJuiceCartonTower", PLACE)

-- Painted cartons: plain smooth parts (as the milk carton). Colours matched on screen in town (same camera, today's vs
-- new, back to back): the blue is K.C's (within 2%); the rest are the first try scaled per channel by today's/new.
-- Today's green is darker and duller than K.C's, its red a little softer than the toy red, its cream lighter than
-- the cereal box's, its glass a dark slate rather than black.
local BLUE, GREEN = K.C.blue, Color3.fromRGB(55, 112, 52)
local RED = Color3.fromRGB(198, 40, 30)
local CREAM, GLASS = Color3.fromRGB(236, 221, 178), Color3.fromRGB(17, 37, 57)
local YELLOW = Color3.fromRGB(240, 209, 30)
local STRAW = Color3.fromRGB(236, 232, 226)
local function darker(c, f) return c:Lerp(Color3.new(), f) end

local ZB, ZF, TOP = -29.8, 15.1, 182 -- back and front walls, top of the cartons
local LX0, LX1, RX0, RX1 = -59.5, -4.5, -2.5, 52.7 -- left (blue) and right (green) cartons; the slit between stays open

-- a thin line on a wall facing +-X (plane x), from (z1, y1) to (z2, y2): fold creases
local function line(m, name, x, z1, y1, z2, y2, w, color)
	local a = math.atan2(y2 - y1, z2 - z1)
	K.part(m, name, Vector3.new(0.3, w, math.sqrt((z2 - z1) ^ 2 + (y2 - y1) ^ 2) + w),
		CFrame.new(x, (y1 + y2) / 2, (z1 + z2) / 2) * CFrame.Angles(-a, 0, 0), color)
end

-- The two cartons; the right one's outer side is blue. A V fold at the top of each outer side, apex 18 below the top.
local body = K.module("Cartons")
K.box(body, "CartonLeft", LX0, LX1, 0, TOP, ZB, ZF, BLUE)
K.box(body, "CartonRight", RX0, RX1 - 0.2, 0, TOP, ZB, ZF, GREEN)
K.box(body, "CartonRightSide", RX1 - 0.2, RX1, 0, TOP, ZB, ZF, BLUE)
local zc = (ZB + ZF) / 2
for _, x in ipairs({ LX0 - 0.15, RX1 + 0.15 }) do
	line(body, "Fold", x, ZB, TOP, zc, TOP - 18, 0.6, darker(BLUE, 0.15)) -- a soft crease, as faint as today's
	line(body, "Fold", x, ZF, TOP, zc, TOP - 18, 0.6, darker(BLUE, 0.15))
end

-- Windows: 31.5 x 37-39 cream frames (4 sticks) round near-black glass set back level with the wall, as today's.
-- Front frames stand 1.5 out; the back's are painted flat today, so theirs stand only 0.4 out.
local win = K.module("Windows")
local function window(x, y0, y1, z, dir, proud)
	local w, b = 31.5, 4.25
	local function stick(xa, xb, ya, yb) K.box(win, "Frame", xa, xb, ya, yb, math.min(z, z + dir * proud), math.max(z, z + dir * proud), CREAM) end
	stick(x - w / 2, x - w / 2 + b, y0, y1)
	stick(x + w / 2 - b, x + w / 2, y0, y1)
	stick(x - w / 2 + b, x + w / 2 - b, y1 - b, y1)
	stick(x - w / 2 + b, x + w / 2 - b, y0, y0 + b)
	K.box(win, "Pane", x - w / 2 + b, x + w / 2 - b, y0 + b, y1 - b, math.min(z - dir * 0.1, z + dir * 0.15), math.max(z - dir * 0.1, z + dir * 0.15), GLASS)
end
for _, x in ipairs({ -32.1, 25.4 }) do
	for _, r in ipairs({ { 73, 112 }, { 128, 165 } }) do
		window(x, r[1], r[2], ZF, 1, 1.5)
		window(x, r[1], r[2], ZB, -1, 0.4)
	end
end

-- Door on the blue carton: cream frame (3 sticks), red door 0.5 out with a cream knob; a yellow step on a blue plate
local door = K.module("Door")
K.box(door, "DoorFrame", -47.6, -43.1, 16, 63.5, ZF, ZF + 1.5, CREAM)
K.box(door, "DoorFrame", -21.1, -16.6, 16, 63.5, ZF, ZF + 1.5, CREAM)
K.box(door, "DoorFrame", -43.1, -21.1, 59.5, 63.5, ZF, ZF + 1.5, CREAM)
K.box(door, "Door", -43.1, -21.1, 16, 59.5, ZF, ZF + 0.5, RED)
K.part(door, "Knob", Vector3.new(2.6, 2.6, 2.6), CFrame.new(-25.5, 34, ZF + 1), CREAM, nil, K.Ball)
K.box(door, "Step", -46.6, -16.6, 8, 16, ZF, 26.9, YELLOW)
K.box(door, "Plate", -48.6, -15.6, 0, 8, ZF, 33.6, BLUE)

-- The juice box on top: red, lying along X; cream ends set in 1.5 from its edges (a red rim round them), the right
-- one standing 3.9 out as today's bulged end, each with the folded-end creases (an envelope: four corners to a middle line)
local box = K.module("JuiceBox")
local BX0, BX1, BY0, BY1, BZ0, BZ1 = -65.2, 58.7, 182, 234, -33.2, 17.8
K.box(box, "Box", BX0, BX1, BY0, BY1, BZ0, BZ1, RED)
local ey0, ey1, ez0, ez1 = BY0 + 2, BY1 - 2, BZ0 + 1.5, BZ1 - 1.5
local ym, za, zb = (ey0 + ey1) / 2, ez0 + 0.3 * (ez1 - ez0), ez1 - 0.3 * (ez1 - ez0)
for _, e in ipairs({ { -65.6, BX0, -65.75 }, { BX1, 62.6, 62.75 } }) do
	K.box(box, "End", e[1], e[2], ey0, ey1, ez0, ez1, CREAM)
	local x, c = e[3], darker(CREAM, 0.25)
	line(box, "EndFold", x, ez0, ey1, za, ym, 0.7, c)
	line(box, "EndFold", x, ez0, ey0, za, ym, 0.7, c)
	line(box, "EndFold", x, ez1, ey1, zb, ym, 0.7, c)
	line(box, "EndFold", x, ez1, ey0, zb, ym, 0.7, c)
	line(box, "EndFold", x, za, ym, zb, ym, 0.7, c)
end

-- The bendy straw: a cream collar on the top near the right end, a white straw leaning up, bent over toward +X,
-- two thin red stripes running along each length (one on each side seen from the front) and an open end showing red inside
local straw = K.module("Straw")
K.part(straw, "Collar", Vector3.new(4, 16, 16), CFrame.new(30.6, 236, 4.1) * K.UP, CREAM, nil, K.Cyl)
local D = 6.5
local function seg(p, q)
	local len = (q - p).Magnitude
	local cf = CFrame.lookAt((p + q) / 2, q) * CFrame.Angles(0, math.pi / 2, 0) -- the cylinder's X axis along p -> q
	K.part(straw, "Straw", Vector3.new(len, D, D), cf, STRAW, nil, K.Cyl)
	for _, sy in ipairs({ -1, 1 }) do -- local Y lies across the straw in the front view, local Z faces the front: the two
		-- stripes sit left and right of the front-facing middle (+-37 degrees), so both show from the front and at 45, as today's
		K.part(straw, "Stripe", Vector3.new(len, 0.6, 0.6), cf * CFrame.new(0, sy * (D / 2 - 0.1) * 0.6, (D / 2 - 0.1) * 0.8), RED, nil, K.Cyl)
	end
	return cf, len
end
local A, B, C = Vector3.new(31.8, 236, 3.3), Vector3.new(36.4, 253.5, 3.6), Vector3.new(63.8, 257.5, 8.6)
seg(A, B)
local cfB, lenB = seg(B, C)
K.part(straw, "Bend", Vector3.new(D, D, D), CFrame.new(B), STRAW, nil, K.Ball)
K.part(straw, "Tip", Vector3.new(0.8, D - 2, D - 2), cfB * CFrame.new(lenB / 2 - 0.35, 0, 0), RED, nil, K.Cyl) -- just shows past the
-- white end (a solid straw hides a disc sunk inside it), so a white rim rings the red: the end reads open

return K.finish()
