--!nocheck
-- Town rebuild batch 3: the sharpener tower from plain parts + the shared materials, instead of 8 sculpted pieces with
-- their own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewSharpenerTower
-- at PLACE, door facing +Z. Sizes measured in Studio from today's tower (a ray every stud on each wall, one straight
-- down every stud and rays round the pencil, 2026-11-30): a kraft box 68 x 40 x 62 with corner tape and the corrugated
-- rim, the door and its three toy-brick steps, the metal sharpener standing on it (59 x 50, edges cut off, a 2 x 3
-- window grid on every wall, its top cut back on all four sides, the blade and screw on the long front slope), the
-- square collar and the yellow pencil (hexagon of 3 boxes, the sharpened tip as stacked shrinking discs: no cone shape
-- yet). The pencil shavings round the foot are one sculpted shape today that also holds the box and the sharpener's foot
-- (no shaving piece of their own to keep), so they are plain parts: tilted wood discs with a red rim, in two rings.
local PLACE = CFrame.new(3500, 0.6, 4300)
K.start("NewSharpenerTower", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel, two steps). Cream is K.C's. This
-- box's kraft reads yellower than the pencil cup's; its yellow (pencil and step) reads golden, not lemon; its red brick a little
-- darker, its glass and blue plastic lighter and greener than the pencil cup's.
local CARD, CREAM, GLASS = Color3.fromRGB(236, 166, 66), K.C.cream, Color3.fromRGB(0, 110, 225)
local RED, YELLOW, BLUE = Color3.fromRGB(225, 22, 12), Color3.fromRGB(232, 172, 20), Color3.fromRGB(8, 86, 186)
-- its own: the sharpener's metal (light edges, darker blade plate and slot), the light tape, pencil wood, and the
-- shavings' orange wood and orange-red painted edge
local METAL, EDGE = Color3.fromRGB(124, 122, 127), Color3.fromRGB(160, 160, 165)
local PLATE, SLOT = Color3.fromRGB(93, 92, 91), Color3.fromRGB(60, 60, 64)
local TAPE, WOOD = Color3.fromRGB(226, 210, 172), Color3.fromRGB(240, 196, 155)
local SHAVE, SHAVE_EDGE = Color3.fromRGB(240, 165, 85), Color3.fromRGB(250, 60, 25)

-- The box: kraft walls, the corrugated cut edge round the top of the walls and on the rim, light tape at the top corners
local BX0, BX1, BZ0, BZ1, BTOP = -34.3, 33.4, -29.5, 32.4, 40
local box = K.module("Box")
K.box(box, "Walls", BX0, BX1, 0, BTOP, BZ0, BZ1, CARD, "smooth")
K.box(box, "Rim", BX0, BX1, BTOP, BTOP + 0.2, BZ0, BZ1, Color3.new(1, 1, 1), "edge")
local t = 0.2
for _, s in ipairs({ { BX0, BX1, BZ1, BZ1 + t }, { BX0, BX1, BZ0 - t, BZ0 }, { BX1, BX1 + t, BZ0, BZ1 }, { BX0 - t, BX0, BZ0, BZ1 } }) do
	K.box(box, "Corrugated", s[1], s[2], BTOP - 3.5, BTOP, s[3], s[4], Color3.new(1, 1, 1), "thin")
end
K.tape(box, BX0, BX1, BZ0, BZ1, 30.5, TAPE)

-- Door: cream frame, blue door, cream handle; the three toy-brick steps up to it (red, yellow, blue), studs on top
local door = K.module("Door")
K.box(door, "DoorFrame", -12.5, 6.5, 0, 31.5, BZ1, BZ1 + 1, CREAM)
K.box(door, "Door", -10, 4, 0, 29, BZ1 + 1, BZ1 + 1.3, BLUE)
K.box(door, "Handle", 1.4, 2.8, 12, 19.5, BZ1 + 1.3, BZ1 + 1.9, CREAM)
local function studs(m, x0, x1, n, y, zs, col)
	for i = 1, n do for _, z in ipairs(zs) do
		K.part(m, "Stud", Vector3.new(1.8, 3.6, 3.6), CFrame.new(x0 + (i - 0.5) * (x1 - x0) / n, y + 0.9, z) * K.UP, col, nil, K.Cyl)
	end end
end
K.box(door, "Step", -19, 13, 0, 5.5, BZ1, 48.9, RED)
studs(door, -19, 13, 5, 5.5, { 46.4 }, RED)
K.box(door, "Step", -16, 10, 5.5, 10, BZ1, 43.9, YELLOW)
studs(door, -16, 10, 5, 10, { 41.4 }, YELLOW)
K.box(door, "Step", -13, 9, 10, 13.5, BZ1, 38.9, BLUE)
studs(door, -13, 9, 4, 13.5, { 34.6, 37.2 }, BLUE)

-- The sharpener: x -29.8..28.9, z -23.5..26.9, its four upright edges cut off (2.5, light metal strips). The front
-- slope (blade side) starts at 101, the other three at 125; all meet the flat top at 139.
local SX0, SX1, SZ0, SZ1, C = -29.8, 28.9, -23.5, 26.9, 2.5
local FRONT_Y, HIP_Y, TOP_Y = 101, 125, 139
local TX0, TX1, TZ0, TZ1 = -23.3, 22.2, -14.4, 10.8 -- the flat top
local SLOPE = (SZ1 - TZ1) / (TOP_Y - FRONT_Y) -- the front slope's run per stud of rise
local HZ1 = SZ1 - (HIP_Y - FRONT_Y) * SLOPE -- the front slope's z at 125
local sh = K.module("Sharpener")
K.box(sh, "Body", SX0, SX1, BTOP, FRONT_Y, SZ0 + C, SZ1 - C, METAL, "metal")
K.box(sh, "Body", SX0 + C, SX1 - C, BTOP, FRONT_Y, SZ0, SZ1, METAL, "metal")
K.box(sh, "Body", SX0, SX1, FRONT_Y, HIP_Y, SZ0 + C, HZ1, METAL, "metal")
K.box(sh, "Body", SX0 + C, SX1 - C, FRONT_Y, HIP_Y, SZ0, HZ1, METAL, "metal")
local d = C * math.sqrt(2)
for _, e in ipairs({ { SX1, SZ1, FRONT_Y }, { SX0, SZ1, FRONT_Y }, { SX1, SZ0, HIP_Y }, { SX0, SZ0, HIP_Y } }) do
	local sx, sz = e[1] > 0 and 1 or -1, e[2] > 0 and 1 or -1
	local mid = Vector3.new(e[1] - sx * C / 2, 0, e[2] - sz * C / 2) - Vector3.new(sx, 0, sz).Unit * 0.9
	K.part(sh, "Edge", Vector3.new(d, e[3] - BTOP, 1.8), CFrame.new(mid.X, (BTOP + e[3]) / 2, mid.Z) * CFrame.Angles(0, sx * sz > 0 and math.pi / 4 or -math.pi / 4, 0), EDGE, "metal")
end
-- the lower front slope (WedgePart: high at +Z, so turned to face the front)
K.part(sh, "Slope", Vector3.new(SX1 - SX0, HIP_Y - FRONT_Y, SZ1 - HZ1), CFrame.new((SX0 + SX1) / 2, (FRONT_Y + HIP_Y) / 2, (HZ1 + SZ1) / 2) * CFrame.Angles(0, math.pi, 0), METAL, "metal", nil, "WedgePart")
-- the top from 125 to 139: centre block, a wedge on each side, a corner wedge in each corner (runs differ per side)
local function frustum(m, X0, X1, Z0, Z1, x0, x1, z0, z1, y0, y1, color, kind)
	local h, yc = y1 - y0, (y0 + y1) / 2
	K.box(m, "Top", x0, x1, y0, y1, z0, z1, color, kind)
	for _, s in ipairs({
		{ (x1 + X1) / 2, (z0 + z1) / 2, z1 - z0, X1 - x1, -math.pi / 2 }, { (X0 + x0) / 2, (z0 + z1) / 2, z1 - z0, x0 - X0, math.pi / 2 },
		{ (x0 + x1) / 2, (z1 + Z1) / 2, x1 - x0, Z1 - z1, math.pi }, { (x0 + x1) / 2, (Z0 + z0) / 2, x1 - x0, z0 - Z0, 0 },
	}) do
		K.part(m, "TopSlope", Vector3.new(s[3], h, s[4]), CFrame.new(s[1], yc, s[2]) * CFrame.Angles(0, s[5], 0), color, kind, nil, "WedgePart")
	end
	for _, c in ipairs({ { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }) do
		local sx, sz = c[1], c[2]
		local ax0, ax1 = sx > 0 and x1 or X0, sx > 0 and X1 or x0
		local az0, az1 = sz > 0 and z1 or Z0, sz > 0 and Z1 or z0
		for k = 0, 3 do -- CornerWedgePart's peak is its (+X, -Z) top corner: turn it to point at the centre
			local r = CFrame.Angles(0, k * math.pi / 2, 0)
			local v = r:VectorToWorldSpace(Vector3.new(1, 0, -1))
			if math.sign(math.round(v.X)) == -sx and math.sign(math.round(v.Z)) == -sz then
				local alongX = math.abs(r:VectorToWorldSpace(Vector3.xAxis).X) > 0.5
				local size = alongX and Vector3.new(ax1 - ax0, h, az1 - az0) or Vector3.new(az1 - az0, h, ax1 - ax0)
				K.part(m, "TopCorner", size, CFrame.new((ax0 + ax1) / 2, yc, (az0 + az1) / 2) * r, color, kind, nil, "CornerWedgePart")
			end
		end
	end
end
frustum(sh, SX0, SX1, SZ0, HZ1, TX0, TX1, TZ0, TZ1, HIP_Y, TOP_Y, METAL, "metal")

-- The blade on the front slope: light frame, darker plate, the dark slot down its right side, the screw on the left
local blade = K.module("Blade")
local A = math.atan(SLOPE)
local function onSlope(x, y, out) -- a frame on the front slope at (x, y), +Z out of the slope
	return CFrame.new(x, y, SZ1 - (y - FRONT_Y) * SLOPE) * CFrame.Angles(-A, 0, 0) * CFrame.new(0, 0, out)
end
local len = (136 - 104) / math.cos(A)
K.part(blade, "BladeFrame", Vector3.new(34, len, 0.6), onSlope(-3, 120, 0.3), EDGE, "metal")
K.part(blade, "Blade", Vector3.new(30, len - 4, 0.6), onSlope(-3, 120, 0.6), PLATE, "metal")
K.part(blade, "Slot", Vector3.new(6, len - 4, 0.6), onSlope(7, 120, 0.8), SLOT, "metal")
K.part(blade, "Screw", Vector3.new(1, 6.5, 6.5), onSlope(-12, 122, 1.2) * K.OUT, EDGE, "metal", K.Cyl)
K.part(blade, "ScrewSlot", Vector3.new(5, 0.8, 0.4), onSlope(-12, 122, 1.8), SLOT)

-- Windows: 2 x 3 on every wall, cream frames as thick as today's (2.5), 1 proud
local win = K.module("Windows")
local XS, ZS, ROWS = { -11.95, 11.05 }, { -7.6, 11.4 }, { 50.5, 71, 90.5 }
for _, f in ipairs({ { K.front, SZ1, XS, 18 }, { K.back, SZ0, XS, 18 }, { K.right, SX1, ZS, 15 }, { K.left, SX0, ZS, 15 } }) do
	for _, y in ipairs(ROWS) do
		for _, u in ipairs(f[3]) do
			local cf = (f[1] == K.front or f[1] == K.back) and f[1](u, y, f[2]) or f[1](f[2], y, u)
			K.window(win, cf, f[4], 13.5, CREAM, GLASS, 2.5, 1)
		end
	end
end

-- The square collar on top and the yellow pencil standing in it: hexagon body (14 across the flats), the sharpened tip
-- 21 tall as shrinking discs: yellow paint up its first 9 (the sharpened scallops read yellow), wood, the black lead
local pencil = K.module("Pencil")
local PX, PZ = -0.55, -0.15
K.box(pencil, "Collar", -9.7, 8.6, TOP_Y - 0.5, 143, -9.7, 8.5, METAL, "metal")
local PA, PB, TIP, STEP = 7, 14 / math.sqrt(3), 159, 2.1
for k = 0, 2 do
	K.part(pencil, "Body", Vector3.new(2 * PA, TIP - 143 + 0.5, PB), CFrame.new(PX, (143 + TIP) / 2 - 0.25, PZ) * CFrame.Angles(0, k * math.pi / 3, 0), YELLOW)
end
for k = 1, 10 do
	local mid = STEP * (k - 0.5)
	local r = math.max(0.3, (PA + 0.3) * (1 - mid / 21))
	K.part(pencil, "Tip", Vector3.new(STEP, 2 * r, 2 * r), CFrame.new(PX, TIP + mid, PZ) * K.UP, mid < 9 and YELLOW or mid < 15 and WOOD or K.C.ink, nil, K.Cyl)
end

-- Pencil shavings in two rings round the foot (none in front of the steps): each an orange wood disc with a slightly
-- bigger orange-red disc through its middle (the painted edge shows as a rim on both sides), standing on the floor,
-- leaning out and turned to and fro so the rings read as one ruffle. The rings follow the box at `off` studs out with
-- rounded corners; a disc every `sp` studs along them. The outer ring stops short of the front (`front`: degrees each
-- side of +Z left out) so the shavings stay inside today's plot, as today's do.
local shav = K.module("Shavings")
local CX, CZ, HX, HZ = (BX0 + BX1) / 2, (BZ0 + BZ1) / 2, (BX1 - BX0) / 2, (BZ1 - BZ0) / 2
local function ring(off, sp, D, tilt, phase, turn, front)
	local arc = math.pi / 2 * off
	local segs = { -- start, along, outward angle (0 = +Z) for the 4 sides; the arcs between them turn round a corner
		{ Vector3.new(CX - HX, 0, CZ + HZ + off), Vector3.xAxis, 2 * HX, 0, Vector3.new(CX + HX, 0, CZ + HZ) },
		{ Vector3.new(CX + HX + off, 0, CZ + HZ), -Vector3.zAxis, 2 * HZ, 90, Vector3.new(CX + HX, 0, CZ - HZ) },
		{ Vector3.new(CX + HX, 0, CZ - HZ - off), -Vector3.xAxis, 2 * HX, 180, Vector3.new(CX - HX, 0, CZ - HZ) },
		{ Vector3.new(CX - HX - off, 0, CZ - HZ), Vector3.zAxis, 2 * HZ, 270, Vector3.new(CX - HX, 0, CZ + HZ) },
	}
	local n = 0
	for _, g in ipairs(segs) do
		local total = g[3] + arc
		for t = phase * sp, total - 0.01, sp do
			local pos, ang
			if t <= g[3] then pos, ang = g[1] + g[2] * t, g[4]
			else
				ang = g[4] + 90 * (t - g[3]) / arc
				pos = g[5] + Vector3.new(math.sin(math.rad(ang)), 0, math.cos(math.rad(ang))) * off
			end
			local steps = g[4] == 0 and t <= g[3] and pos.X > -24 and pos.X < 18
			if not steps and (ang % 360 >= front and ang % 360 <= 360 - front) then
				n += 1
				local d = D * (n % 3 == 0 and 1.1 or n % 3 == 1 and 0.92 or 1)
				local cf = CFrame.new(pos.X, d * 0.3, pos.Z) * CFrame.Angles(0, math.rad(ang + (n % 2 == 0 and turn or -turn)), 0)
					* CFrame.Angles(math.rad(tilt), 0, 0) * K.OUT
				K.part(shav, "Shaving", Vector3.new(2.6, d, d), cf, SHAVE, "smooth", K.Cyl)
				K.part(shav, "ShavingEdge", Vector3.new(1.6, d + 2, d + 2), cf, SHAVE_EDGE, nil, K.Cyl)
			end
		end
	end
end
ring(3, 11, 24, 6, 0.5, 28, 0)
ring(11, 14, 22, 18, 0, -28, 30)

return K.finish()
