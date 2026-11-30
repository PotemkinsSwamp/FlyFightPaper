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
local METAL, EDGE = Color3.fromRGB(158, 158, 164), Color3.fromRGB(190, 190, 196) -- on Roblox metal for its sheen (Alan 2026-11-30)
local SLOT = Color3.fromRGB(40, 40, 44)
local STEEL, EDGE_STEEL, SCREW = Color3.fromRGB(178, 182, 188), Color3.fromRGB(222, 226, 232), Color3.fromRGB(140, 144, 150) -- the blade on Roblox metal, lighter than the body
local TAPE, WOOD = Color3.fromRGB(226, 210, 172), Color3.fromRGB(228, 160, 90) -- the pencil cup's tip wood (batch 3 review)
local BAND, GLINT = Color3.fromRGB(245, 205, 140), Color3.fromRGB(100, 155, 230) -- the pale card under the corrugated edge
local SHAVE, SHAVE_EDGE = Color3.fromRGB(240, 165, 85), Color3.fromRGB(250, 60, 25)

-- The box: kraft walls, the corrugated cut edge round the top of the walls and on the rim, light tape at the top corners
local BX0, BX1, BZ0, BZ1, BTOP = -34.3, 33.4, -29.5, 32.4, 40
local box = K.module("Box")
K.box(box, "Walls", BX0, BX1, 0, BTOP, BZ0, BZ1, CARD, "smooth")
-- the kit's edge picture is dark-backed: half see-through over a pale card band and top, so the rim reads light tan
K.box(box, "Band", BX0 - 0.1, BX1 + 0.1, BTOP - 3.5, BTOP + 0.05, BZ0 - 0.1, BZ1 + 0.1, BAND, "smooth")
K.box(box, "Rim", BX0, BX1, BTOP + 0.05, BTOP + 0.25, BZ0, BZ1, Color3.new(1, 1, 1), "edge").Transparency = 0.45
local t, o = 0.2, 0.1
for _, s in ipairs({ { BX0, BX1, BZ1 + o, BZ1 + o + t }, { BX0, BX1, BZ0 - o - t, BZ0 - o }, { BX1 + o, BX1 + o + t, BZ0, BZ1 }, { BX0 - o - t, BX0 - o, BZ0, BZ1 } }) do
	K.box(box, "Corrugated", s[1], s[2], BTOP - 3.5, BTOP, s[3], s[4], Color3.new(1, 1, 1), "thin").Transparency = 0.45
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
K.box(sh, "Body", SX0, SX1, BTOP, FRONT_Y, SZ0 + C, SZ1 - C, METAL, "steel")
K.box(sh, "Body", SX0 + C, SX1 - C, BTOP, FRONT_Y, SZ0, SZ1, METAL, "steel")
K.box(sh, "Body", SX0, SX1, FRONT_Y, HIP_Y, SZ0 + C, HZ1, METAL, "steel")
K.box(sh, "Body", SX0 + C, SX1 - C, FRONT_Y, HIP_Y, SZ0, HZ1, METAL, "steel")
local d = C * math.sqrt(2)
for _, e in ipairs({ { SX1, SZ1, FRONT_Y }, { SX0, SZ1, FRONT_Y }, { SX1, SZ0, HIP_Y }, { SX0, SZ0, HIP_Y } }) do
	local sx, sz = e[1] > 0 and 1 or -1, e[2] > 0 and 1 or -1
	local mid = Vector3.new(e[1] - sx * C / 2, 0, e[2] - sz * C / 2) - Vector3.new(sx, 0, sz).Unit * 0.9
	K.part(sh, "Edge", Vector3.new(d, e[3] - BTOP, 1.8), CFrame.new(mid.X, (BTOP + e[3]) / 2, mid.Z) * CFrame.Angles(0, sx * sz > 0 and math.pi / 4 or -math.pi / 4, 0), EDGE, "steel")
end
-- the lower front slope (WedgePart: high at +Z, so turned to face the front)
K.part(sh, "Slope", Vector3.new(SX1 - SX0, HIP_Y - FRONT_Y, SZ1 - HZ1), CFrame.new((SX0 + SX1) / 2, (FRONT_Y + HIP_Y) / 2, (HZ1 + SZ1) / 2) * CFrame.Angles(0, math.pi, 0), METAL, "steel", nil, "WedgePart")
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
frustum(sh, SX0, SX1, SZ0, HZ1, TX0, TX1, TZ0, TZ1, HIP_Y, TOP_Y, METAL, "steel")

-- The blade on the front slope, as today's but the right way round (Alan 2026-11-30): a big steel plate filling most
-- of the slope in a light frame, held by one screw on its left; its cutting edge runs up the right side, a bright line,
-- with the dark slit the shavings fall through right beside it
local blade = K.module("Blade")
local A = math.atan(SLOPE)
local function onSlope(x, y, out) -- a frame on the front slope at (x, y), +Z out of the slope
	return CFrame.new(x, y, SZ1 - (y - FRONT_Y) * SLOPE) * CFrame.Angles(-A, 0, 0) * CFrame.new(0, 0, out)
end
local function slab(name, x0, x1, y0, y1, out, t, color, kind) -- a plate on the slope, x0..x1 across, y0..y1 high
	return K.part(blade, name, Vector3.new(x1 - x0, (y1 - y0) / math.cos(A), t), onSlope((x0 + x1) / 2, (y0 + y1) / 2, out), color, kind)
end
slab("BladeFrame", -16.4, 12.4, 104, 137, 0.3, 0.6, EDGE, "steel") -- 20% narrower than first built (Alan 2026-11-30)
slab("Blade", -14.8, 8, 106, 135, 0.6, 0.6, STEEL, "steel")
slab("Edge", 8, 9, 106, 135, 0.6, 0.6, EDGE_STEEL, "steel")
slab("Slot", 9, 11.2, 106, 135, 0.65, 0.6, SLOT)
K.part(blade, "Screw", Vector3.new(1.2, 6.5, 6.5), onSlope(-6.5, 121, 1.2) * K.OUT, SCREW, "steel", K.Cyl)
K.part(blade, "ScrewSlot", Vector3.new(5, 0.8, 0.3), onSlope(-6.5, 121, 1.85), SLOT)

-- Windows: 2 x 3 on every wall, cream frames as thick as today's (2.5), 1 proud, a light streak across each pane
local win = K.module("Windows")
local XS, ZS, ROWS = { -11.95, 11.05 }, { -7.6, 11.4 }, { 50.5, 71, 90.5 }
for _, f in ipairs({ { K.front, SZ1, XS, 18 }, { K.back, SZ0, XS, 18 }, { K.right, SX1, ZS, 15 }, { K.left, SX0, ZS, 15 } }) do
	for _, y in ipairs(ROWS) do
		for _, u in ipairs(f[3]) do
			local cf = (f[1] == K.front or f[1] == K.back) and f[1](u, y, f[2]) or f[1](f[2], y, u)
			K.window(win, cf, f[4], 13.5, CREAM, GLASS, 2.5, 1)
			K.part(win, "Glint", Vector3.new(10.5, 1.2, 0.1), cf * CFrame.new(0, 0, 1.35) * CFrame.Angles(0, 0, math.pi / 4), GLINT).CanCollide = false
		end
	end
end

-- The square collar on top and the yellow pencil standing in it: hexagon body (14 across the flats), the shared
-- six-sided point 21 tall (wood, the black lead on its top 20%), and the yellow paint running up each face in a point
local pencil = K.module("Pencil")
local PX, PZ = -0.55, -0.15
K.box(pencil, "Collar", -9.7, 8.6, TOP_Y - 0.5, 143, -9.7, 8.5, METAL, "steel")
local PA, PB, TIP, CONE = 7, 14 / math.sqrt(3), 159, 21
for k = 0, 2 do
	K.part(pencil, "Body", Vector3.new(2 * PA, TIP - 143 + 0.5, PB), CFrame.new(PX, (143 + TIP) / 2 - 0.25, PZ) * CFrame.Angles(0, k * math.pi / 3, 0), YELLOW)
end
local base = CFrame.new(PX, TIP, PZ)
K.pencilTip(pencil, base, PB, CONE, WOOD, K.C.ink, CONE * 0.2)
local function tri(a, b, c, col) -- a flat triangle a-b-c (in base) from two thin wedges, as the kit's point
	local ab, ac, bc = b - a, c - a, c - b
	if ab:Dot(ab) > ac:Dot(ac) and ab:Dot(ab) > bc:Dot(bc) then a, c = c, a elseif ac:Dot(ac) > bc:Dot(bc) then a, b = b, a end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up, back = bc:Cross(right).Unit, bc.Unit
	local h = math.abs(ab:Dot(up))
	K.part(pencil, "Paint", Vector3.new(0.2, h, math.abs(ab:Dot(back))), base * CFrame.fromMatrix((a + b) / 2, right, up, back), col, nil, nil, "WedgePart")
	K.part(pencil, "Paint", Vector3.new(0.2, h, math.abs(ac:Dot(back))), base * CFrame.fromMatrix((a + c) / 2, -right, up, -back), col, nil, nil, "WedgePart")
end
for i = 0, 5 do -- one paint point on each face, a third of the way up
	local a0, a1 = math.pi / 2 + i * math.pi / 3, math.pi / 2 + (i + 1) * math.pi / 3
	local c0, c1 = Vector3.new(PB * math.cos(a0), 0, PB * math.sin(a0)), Vector3.new(PB * math.cos(a1), 0, PB * math.sin(a1))
	local apex = Vector3.new(0, CONE, 0)
	local n = (c1 - c0):Cross(apex - c0).Unit
	if n:Dot(c0 + c1) < 0 then n = -n end
	tri(c0 + n * 0.2, c1 + n * 0.2, (c0 + c1) / 2 + (apex - (c0 + c1) / 2) / 3 + n * 0.2, YELLOW)
end

-- Pencil shavings piled round the foot (none in front of the steps): each an orange wood disc with a slightly bigger
-- orange-red disc through its middle (the painted edge shows as a thin rim), half sunk into the floor and leaning back
-- against the box, turned to and fro so the pile reads ruffled; bigger, steeper ones climb the corners. A disc every 8 studs
-- along a ring that follows the box with rounded corners (its top touches the wall). Low sunk balls fill the floor
-- under them so no ground shows.
local shav = K.module("Shavings")
local CX, CZ, HX, HZ = (BX0 + BX1) / 2, (BZ0 + BZ1) / 2, (BX1 - BX0) / 2, (BZ1 - BZ0) / 2
local D, TILT, SP, TURN = 24, 50, 8, 35
local OFF = D / 2 * math.sin(math.rad(TILT))
local arc = math.pi / 2 * OFF
local n = 0
for _, g in ipairs({ -- start, along, outward angle (0 = +Z) for the 4 sides; the arcs after them turn round a corner
	{ Vector3.new(CX - HX, 0, CZ + HZ + OFF), Vector3.xAxis, 2 * HX, 0, Vector3.new(CX + HX, 0, CZ + HZ) },
	{ Vector3.new(CX + HX + OFF, 0, CZ + HZ), -Vector3.zAxis, 2 * HZ, 90, Vector3.new(CX + HX, 0, CZ - HZ) },
	{ Vector3.new(CX + HX, 0, CZ - HZ - OFF), -Vector3.xAxis, 2 * HX, 180, Vector3.new(CX - HX, 0, CZ - HZ) },
	{ Vector3.new(CX - HX - OFF, 0, CZ - HZ), Vector3.zAxis, 2 * HZ, 270, Vector3.new(CX - HX, 0, CZ + HZ) },
}) do
	for t = SP / 2, g[3] + arc - 0.01, SP do
		local pos, ang, corner = g[1] + g[2] * t, g[4], t > g[3] - 4
		if t > g[3] then
			ang = g[4] + 90 * (t - g[3]) / arc
			pos = g[5] + Vector3.new(math.sin(math.rad(ang)), 0, math.cos(math.rad(ang))) * OFF
		end
		if not (g[4] == 0 and t <= g[3] and pos.X > -24 and pos.X < 18) then -- the steps
			n += 1
			local d = D * (corner and 1.35 or n % 3 == 0 and 1.08 or n % 3 == 1 and 0.92 or 1)
			local cf = CFrame.new(pos.X, d * 0.1, pos.Z) * CFrame.Angles(0, math.rad(ang + (n % 2 == 0 and 1 or -1) * (corner and 15 or TURN)), 0)
				* CFrame.Angles(math.rad(corner and -35 or -TILT), 0, 0) * K.OUT
			K.part(shav, "Shaving", Vector3.new(2.6, d, d), cf, SHAVE, "smooth", K.Cyl)
			K.part(shav, "ShavingEdge", Vector3.new(1.6, d + 1, d + 1), cf, SHAVE_EDGE, nil, K.Cyl)
		end
	end
end
for _, b in ipairs({ { BX1 + 5, BZ1 + 4 }, { BX0 - 5, BZ1 + 4 }, { BX1 + 5, BZ0 - 5 }, { BX0 - 5, BZ0 - 5 },
	{ BX1 + 6, CZ }, { BX0 - 6, CZ }, { CX + 17, BZ0 - 6 }, { CX - 17, BZ0 - 6 } }) do -- under the discs, 3 high
	K.part(shav, "Pile", Vector3.new(24, 24, 24), CFrame.new(b[1], -9, b[2]), SHAVE, "smooth", K.Ball)
end

return K.finish()
