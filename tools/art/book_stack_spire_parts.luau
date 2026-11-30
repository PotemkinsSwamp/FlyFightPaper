--!nocheck
-- Town rebuild batch 2: the book stack spire from plain parts + the shared materials, instead of 16 sculpted pieces
-- with their own pictures. Run after tools/art/town_kit.luau (see its header). Builds
-- Workspace.PilotCompare.NewBookStackSpire at PLACE, door facing +Z (the spines face the street). Sizes measured in
-- Studio from today's spire (a ray every stud on each wall and a top-down height map, 2026-11-30): eight books lying
-- flat (coloured covers, rounded spine at the front, cream page edges with faint lines on the other three sides), two
-- windows on every side of every book, the door and its steps, the cardboard sheet on top, the turret with its four
-- portholes, the spire roof (triangles from pairs of wedges: no cone shape exists yet), the pole and the pennant.
local PLACE = CFrame.new(4600, 0.6, 2200)
K.start("NewBookStackSpire", PLACE)

-- Colours: K.C's, then matched on screen in town (same camera, today's vs new, scaled per channel where off by more
-- than ~10%), then the batch review's (the book family seen side by side). Card and glass are K.C's. Its own: the plain
-- page cream, the cover red, blue, green and yellow (K.C's red read 38% dark, blue too purple, green 35% too bright,
-- yellow olive), the roof's blue and white, the gold of the sheet's corrugated edge and the light-blue window glint.
local C = K.C
local CARD, GLASS = C.card, C.glass
local RED, BLUE, GREEN = Color3.fromRGB(200, 22, 14), Color3.fromRGB(3, 76, 162), Color3.fromRGB(25, 101, 42)
local YELLOW = Color3.fromRGB(238, 190, 10)
local PAGE = Color3.fromRGB(228, 205, 160) -- plain plastic: today's page sides read as plain paper
local LINE = PAGE:Lerp(Color3.new(), 0.06)
local WHITE = Color3.fromRGB(235, 230, 215) -- window, door and porthole frames, lighter than the pages (no K.C white)
local ROOFBLUE, ROOFWHITE = Color3.fromRGB(3, 54, 150), Color3.fromRGB(221, 209, 182)
local GOLD, GLINT = Color3.fromRGB(230, 185, 100), Color3.fromRGB(100, 155, 230)
local DOOR, KNOB = RED, YELLOW

-- The books, bottom to top: y from, y to, cover colour
local BOOKS = {
	{ 0, 27.5, RED }, { 27.5, 52, BLUE }, { 52, 76, GREEN }, { 76, 100, YELLOW },
	{ 100, 124, RED }, { 124, 148, GREEN }, { 148, 171, YELLOW }, { 171, 194, RED },
}
local CX, PX, ZB, PB, ZS, ZF = 42.8, 40.8, -44.7, -41.7, 24, 29 -- covers / pages half-width, covers / pages back, spine back / front
local T = 2.25 -- cover board thickness
local R, SX = 8, 40.6 -- spine rounding radius (measured: 3.5 deep at the joints, flat 6 studs in); its cylinders stop
-- just inside the page sides, so their back halves stay hidden in the pages
local books = K.module("Books")
for i, b in ipairs(BOOKS) do
	local y0, y1, col = b[1], b[2], b[3]
	K.box(books, "CoverBottom", -CX, CX, y0, y0 + T, ZB, ZS + 1, col, "smooth")
	K.box(books, "CoverTop", -CX, CX, y1 - T, y1, ZB, ZS + 1, col, "smooth")
	K.box(books, "Pages", -PX, PX, y0 + T, y1 - T, PB, ZS + 0.5, PAGE)
	-- page edges: two faint lines round the three open sides
	for k = 1, 2 do
		local y = y0 + T + k * (y1 - y0 - 2 * T) / 3
		K.box(books, "PageLine", -PX - 0.06, PX + 0.06, y - 0.15, y + 0.15, PB - 0.06, ZS, LINE).CanCollide = false
	end
	-- the spine: a flat front, a cylinder rounding each edge, the corners wrapping round the sides (as the garden's)
	K.box(books, "Spine", -SX, SX, y0 + R, y1 - R, ZS, ZF, col, "smooth")
	for _, yc in ipairs({ y0 + R, y1 - R }) do
		K.part(books, "SpineRound", Vector3.new(2 * SX, 2 * R, 2 * R), CFrame.new(0, yc, ZF - R), col, "smooth", K.Cyl)
	end
	for _, sx in ipairs({ -1, 1 }) do
		K.box(books, "SpineSide", sx < 0 and -CX or SX, sx < 0 and -SX or CX, y0 + T, y1 - T, ZS, ZF - 1.5, col, "smooth")
	end
end
-- pages bulging out to the covers, as today's: the ground book's back-right quarter, the front of the left side of the
-- ground book's top and of the second book
K.box(books, "Pages", 0, CX - 0.4, T, 27.5 - T, ZB, 0, PAGE)
K.box(books, "Pages", -CX + 0.4, -PX, 19, 27.5 - T, 0, ZS, PAGE)
K.box(books, "Pages", -CX + 0.4, -PX, 27.5 + T, 52 - T, 0, ZS, PAGE)
for k = 1, 2 do
	local y = T + k * (27.5 - 2 * T) / 3
	K.box(books, "PageLine", 0, CX - 0.34, y - 0.15, y + 0.15, ZB - 0.06, 0, LINE).CanCollide = false
end

-- Windows: white frames 2.5 thick with blue glass and one light streak across it (as today's), two on every side of
-- every book (the ground book: the door between)
local win = K.module("Windows")
local function wnd(cf, w, h, proud) -- proud: 1 as today's (1.5 on the spines, set 0.5 into their rounding)
	proud = proud or 1
	K.window(win, cf, w, h, WHITE, GLASS, 2.5, proud)
	local l = (math.min(w, h) - 5) * 1.41 - 2.1 -- corner to corner, inside the pane
	K.part(win, "Glint", Vector3.new(l, 1, 0.1), cf * CFrame.new(0, 0, proud + 0.35) * CFrame.Angles(0, 0, math.pi / 4), GLINT).CanCollide = false
end
for i, b in ipairs(BOOKS) do
	local yc = (b[1] + b[2]) / 2 + 0.5
	if i == 1 then
		wnd(K.front(-22, 17, ZF - 0.5), 13, 12, 1.5); wnd(K.front(22, 17, ZF - 0.5), 13, 12, 1.5)
		yc = 16
	else
		wnd(K.front(-18.5, yc, ZF - 0.5), 13, 11, 1.5); wnd(K.front(17.5, yc, ZF - 0.5), 13, 11, 1.5)
	end
	for _, z in ipairs({ 1.5, -18.75 }) do
		wnd(K.right((i == 1 and z < 0) and CX - 0.4 or PX, yc, z), 12, 11) -- the ground book's back ones sit on its bulge
		wnd(K.left((i == 2 and z > 0) and -CX + 0.4 or -PX, yc, z), 12, 11)
	end
	wnd(K.back(18, yc, i == 1 and ZB or PB), 13, 11); wnd(K.back(-18, yc, PB), 13, 11)
end

-- Door on the ground book: white frame, red door, yellow knob; three steps (blue, yellow, red) up to it
local door = K.module("Door")
-- a 3-thick frame standing 1.5 out round a door flush with the spine, as today's
K.box(door, "DoorFrame", -11.9, -8.9, 11, 31, ZF - 5.5, ZF + 1.5, WHITE) -- deep enough to meet the rounded joint
K.box(door, "DoorFrame", 6.6, 9.6, 11, 31, ZF - 5.5, ZF + 1.5, WHITE)
K.box(door, "DoorFrame", -8.9, 6.6, 28, 31, ZF - 5.5, ZF + 1.5, WHITE)
K.box(door, "Door", -8.9, 6.6, 11, 28, ZF - 5.5, ZF + 0.2, DOOR)
K.part(door, "Knob", Vector3.new(3, 3, 3), K.front(3, 18, ZF + 1), KNOB, nil, K.Ball)
K.box(door, "Step", -15.5, 14.5, 0, 4, ZF, 46, BLUE)
K.box(door, "Step", -13, 12, 4, 8, ZF, 40.5, YELLOW)
K.box(door, "Step", -11, 10, 8, 11, ZF, 38, RED)

-- Top: a cardboard sheet with its corrugated edge, the turret and its four portholes
local top = K.module("Top")
K.ledge(top, -43, 42.6, 194, 199.5, -45.7, 28.8, CARD, 4, 196.75)
-- today's gold zigzag band: plain gold (the kit's corrugated picture read brown in any gold)
for _, c in ipairs(top:GetChildren()) do
	if c.Name == "Corrugated" then c.Color = GOLD; c.Material = Enum.Material.SmoothPlastic; c.MaterialVariant = "" end
end
local TX0, TX1, TZ0, TZ1, TY0, TY1 = -22.4, 22.4, -27.7, 12.6, 199.5, 224
local TCZ = (TZ0 + TZ1) / 2
K.box(top, "Turret", TX0, TX1, TY0, TY1, TZ0, TZ1, CARD, "smooth")
local function porthole(cf)
	K.part(top, "PortholeRim", Vector3.new(2.2, 19, 19), cf * CFrame.new(0, 0, 1.1) * K.OUT, WHITE, nil, K.Cyl)
	K.part(top, "PortholeGlass", Vector3.new(2.3, 14, 14), cf * CFrame.new(0, 0, 1.15) * K.OUT, GLASS, nil, K.Cyl).Reflectance = 0.12
	K.part(top, "Glint", Vector3.new(10, 1, 0.1), cf * CFrame.new(0, 0, 2.35) * CFrame.Angles(0, 0, math.pi / 4), GLINT).CanCollide = false
end
porthole(K.front(0, 211, TZ1)); porthole(K.back(-2.5, 211, TZ0)); porthole(K.right(TX1, 211, TCZ)); porthole(K.left(TX0, 211, TCZ))

-- Roof: a four-sided point whose front and back faces fold at the middle (measured: sides flat at x +-30.5, front and
-- back peak at the centre line): blue, with the left halves of the front and back white, as today's (seen from four
-- sides in town); a pole and a red pennant
local roof = K.module("Roof")
local RCX, RCZ, RB, RA = 0, -7.5, 223.5, 256
local apex = Vector3.new(RCX, RA, RCZ)
local function tri(p, q, col) -- right triangle (right angle at q) as a thin wedge, its outer face on the roof
	local Y, Z = (apex - q).Unit, (q - p).Unit
	local h, d, t = (apex - q).Magnitude, (q - p).Magnitude, 0.8
	local X = Y:Cross(Z)
	local out = X:Dot(Vector3.new(q.X - RCX, 0, q.Z - RCZ)) > 0 and X or -X
	K.part(roof, "RoofPanel", Vector3.new(t, h, d), CFrame.fromMatrix(q + Y * (h / 2) - Z * (d / 2) - out * (t / 2), X, Y, Z), col, nil, nil, "WedgePart")
end
local W = ROOFWHITE
local PANELS = { -- eave corners (x, z from the roof's centre) going round from the front middle, and each panel's colour
	{ 0, 30.5, 30.5, 23, ROOFBLUE }, { 30.5, 23, 30.5, 0, ROOFBLUE }, { 30.5, 0, 30.5, -23.5, ROOFBLUE }, { 30.5, -23.5, 0, -30, ROOFBLUE },
	{ 0, -30, -30.5, -23.5, W }, { -30.5, -23.5, -30.5, 0, ROOFBLUE }, { -30.5, 0, -30.5, 23, ROOFBLUE }, { -30.5, 23, 0, 30.5, W },
}
for _, pn in ipairs(PANELS) do
	local p, q = Vector3.new(RCX + pn[1], RB, RCZ + pn[2]), Vector3.new(RCX + pn[3], RB, RCZ + pn[4])
	-- split where a line from the roof's centre meets the eave square-on: two right triangles
	local e = (q - p).Unit
	local f = p + e * (Vector3.new(RCX, RB, RCZ) - p):Dot(e)
	if (f - p).Magnitude > 0.05 then tri(p, f, pn[5]) end
	if (f - q).Magnitude > 0.05 then tri(q, f, pn[5]) end
end
K.part(roof, "Eave", Vector3.new(1, 59, 59), CFrame.new(RCX, RB + 0.5, RCZ) * K.UP, ROOFBLUE, nil, K.Cyl) -- closes the underside
K.part(roof, "Pole", Vector3.new(16, 1.6, 1.6), CFrame.new(RCX + 0.8, 262, RCZ) * K.UP, RED, nil, K.Cyl) -- red, as today's
-- the pennant: two right-angled wedges, hoist at the pole, point to +X
K.part(roof, "Flag", Vector3.new(0.6, 3.5, 26), CFrame.fromMatrix(Vector3.new(RCX + 14.6, 266.25, RCZ), Vector3.new(0, 0, 1), Vector3.new(0, 1, 0)), RED, nil, nil, "WedgePart")
K.part(roof, "Flag", Vector3.new(0.6, 4.5, 26), CFrame.fromMatrix(Vector3.new(RCX + 14.6, 262.25, RCZ), Vector3.new(0, 0, -1), Vector3.new(0, -1, 0)), RED, nil, nil, "WedgePart")

return K.finish()
