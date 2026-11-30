--!nocheck
-- Town rebuild batch 2: the book stack spire from plain parts + the shared materials, instead of 16 sculpted pieces
-- with their own pictures. Run after tools/art/town_kit.luau (see its header). Builds
-- Workspace.PilotCompare.NewBookStackSpire at PLACE, door facing +Z (the spines face the street). Sizes measured in
-- Studio from today's spire (a ray every stud on each wall and a top-down height map, 2026-11-30): eight books lying
-- flat (coloured covers, rounded spine at the front, cream page edges with thin stripes on the other three sides), two
-- windows on every side of every book, the door and its steps, the cardboard sheet on top, the turret with its four
-- portholes, the spire roof (triangles from pairs of wedges: no cone shape exists yet), the pole and the pennant.
local PLACE = CFrame.new(4600, 0.6, 2200)
K.start("NewBookStackSpire", PLACE)

-- Colours: K.C's, then matched on screen in town (same camera, today's vs new, scaled per channel where off by more
-- than ~10%). Card, yellow, glass and white were within 10%. Its own: the page cream (K.C's cream on paper read 20-55%
-- dark), the cover red, blue and green (red 38% dark, blue too purple, green 35% too bright) and the roof's blue and white.
local C = K.C
local CARD, GLASS, YELLOW = C.card, C.glass, C.yellow
local RED, BLUE, GREEN = Color3.fromRGB(200, 22, 14), Color3.fromRGB(3, 76, 162), Color3.fromRGB(25, 101, 42)
local PAGE = Color3.fromRGB(242, 231, 222)
local WHITE = Color3.fromRGB(235, 230, 215) -- window, door and porthole frames (no K.C white)
local ROOFBLUE, ROOFWHITE = Color3.fromRGB(12, 101, 193), Color3.fromRGB(249, 250, 255) -- paper reads darker
local DOOR, KNOB = RED, YELLOW

-- The books, bottom to top: y from, y to, cover colour
local BOOKS = {
	{ 0, 27.5, RED }, { 27.5, 52, BLUE }, { 52, 76, GREEN }, { 76, 100, YELLOW },
	{ 100, 124, RED }, { 124, 148, GREEN }, { 148, 171, YELLOW }, { 171, 194, RED },
}
local CX, PX, ZB, PB, ZS, ZF = 42.8, 40.8, -44.7, -41.7, 24, 29 -- covers / pages half-width, covers / pages back, spine back / front
local T = 2.25 -- cover board thickness
local books = K.module("Books")
for i, b in ipairs(BOOKS) do
	local y0, y1, col = b[1], b[2], b[3]
	K.box(books, "CoverBottom", -CX, CX, y0, y0 + T, ZB, ZS + 1, col, "smooth")
	K.box(books, "CoverTop", -CX, CX, y1 - T, y1, ZB, ZS + 1, col, "smooth")
	K.box(books, "Pages", -PX, PX, y0 + T, y1 - T, PB, ZS + 0.5, PAGE, "paper")
	-- page edges: thin darker lines round the three open sides
	local n = math.floor((y1 - y0 - 2 * T) / 3.4)
	local step = (y1 - y0 - 2 * T) / (n + 1)
	for k = 1, n do
		local y = y0 + T + k * step
		K.box(books, "PageLine", -PX - 0.06, PX + 0.06, y - 0.2, y + 0.2, PB - 0.06, ZS, PAGE:Lerp(Color3.new(), 0.12)).CanCollide = false
	end
	-- the spine, rounded in three steps (flat across the windows, 3.5 deeper at the joints)
	K.box(books, "Spine", -CX, CX, y0, y1, ZS, ZF - 3, col, "smooth")
	K.box(books, "Spine", -CX, CX, y0 + 1.5, y1 - 1.5, ZS, ZF - 1.5, col, "smooth")
	K.box(books, "Spine", -CX, CX, y0 + 4, y1 - 4, ZS, ZF, col, "smooth")
end
-- pages bulging out to the covers, as today's: the ground book's back-right quarter, the front of the left side of the
-- ground book's top and of the second book
K.box(books, "Pages", 0, CX - 0.4, T, 27.5 - T, ZB, 0, PAGE, "paper")
K.box(books, "Pages", -CX + 0.4, -PX, 19, 27.5 - T, 0, ZS, PAGE, "paper")
K.box(books, "Pages", -CX + 0.4, -PX, 27.5 + T, 52 - T, 0, ZS, PAGE, "paper")
for k = 1, 6 do
	local y = T + k * (27.5 - 2 * T) / 7
	K.box(books, "PageLine", 0, CX - 0.34, y - 0.2, y + 0.2, ZB - 0.06, 0, PAGE:Lerp(Color3.new(), 0.12)).CanCollide = false
end

-- Windows: cream-white frames with blue glass, two on every side of every book (the ground book: the door between)
local win = K.module("Windows")
local function wnd(cf, w, h) K.window(win, cf, w, h, WHITE, GLASS, 2, 1) end
for i, b in ipairs(BOOKS) do
	local yc = (b[1] + b[2]) / 2 + 0.5
	if i == 1 then
		wnd(K.front(-22, 17, ZF), 13, 12); wnd(K.front(22, 17, ZF), 13, 12)
		yc = 16
	else
		wnd(K.front(-18.5, yc, ZF), 13, 11); wnd(K.front(17.5, yc, ZF), 13, 11)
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
K.box(door, "DoorFrame", -11.9, -8.9, 11, 31, ZF - 0.5, ZF + 1.5, WHITE)
K.box(door, "DoorFrame", 6.6, 9.6, 11, 31, ZF - 0.5, ZF + 1.5, WHITE)
K.box(door, "DoorFrame", -8.9, 6.6, 28, 31, ZF - 0.5, ZF + 1.5, WHITE)
K.box(door, "Door", -8.9, 6.6, 11, 28, ZF - 0.5, ZF + 0.2, DOOR)
K.part(door, "Knob", Vector3.new(3, 3, 3), K.front(3, 18, ZF + 1), KNOB, nil, K.Ball)
K.box(door, "Step", -15.5, 14.5, 0, 4, ZF, 46, BLUE)
K.box(door, "Step", -13, 12, 4, 8, ZF, 40.5, YELLOW)
K.box(door, "Step", -11, 10, 8, 11, ZF, 38, RED)

-- Top: a cardboard sheet with its corrugated edge, the turret and its four portholes
local top = K.module("Top")
K.ledge(top, -43, 42.6, 194, 199.5, -45.7, 28.8, CARD, 3, 196.8)
local TX0, TX1, TZ0, TZ1, TY0, TY1 = -22.4, 22.4, -27.7, 12.6, 199.5, 224
local TCZ = (TZ0 + TZ1) / 2
K.box(top, "Turret", TX0, TX1, TY0, TY1, TZ0, TZ1, CARD, "smooth")
local function porthole(cf)
	K.part(top, "PortholeRim", Vector3.new(2.2, 19, 19), cf * CFrame.new(0, 0, 1.1) * K.OUT, WHITE, nil, K.Cyl)
	K.part(top, "PortholeGlass", Vector3.new(2.3, 14, 14), cf * CFrame.new(0, 0, 1.15) * K.OUT, GLASS, nil, K.Cyl).Reflectance = 0.12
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
	K.part(roof, "RoofPanel", Vector3.new(t, h, d), CFrame.fromMatrix(q + Y * (h / 2) - Z * (d / 2) - out * (t / 2), X, Y, Z), col, "paper", nil, "WedgePart")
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
K.part(roof, "Eave", Vector3.new(1, 59, 59), CFrame.new(RCX, RB + 0.5, RCZ) * K.UP, ROOFBLUE, "paper", K.Cyl) -- closes the underside
K.part(roof, "Pole", Vector3.new(16, 1.6, 1.6), CFrame.new(RCX + 0.8, 262, RCZ) * K.UP, RED, nil, K.Cyl) -- red, as today's
-- the pennant: two right-angled wedges, hoist at the pole, point to +X
K.part(roof, "Flag", Vector3.new(0.6, 3.5, 26), CFrame.fromMatrix(Vector3.new(RCX + 14.6, 266.25, RCZ), Vector3.new(0, 0, 1), Vector3.new(0, 1, 0)), RED, nil, nil, "WedgePart")
K.part(roof, "Flag", Vector3.new(0.6, 4.5, 26), CFrame.fromMatrix(Vector3.new(RCX + 14.6, 262.25, RCZ), Vector3.new(0, 0, -1), Vector3.new(0, -1, 0)), RED, nil, nil, "WedgePart")

return K.finish()
