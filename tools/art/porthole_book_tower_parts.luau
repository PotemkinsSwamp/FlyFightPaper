--!nocheck
-- Town rebuild batch 2: the porthole book tower from plain plastic parts (no pictures at all), instead of 16 sculpted
-- pieces with their own pictures. Run after tools/art/town_kit.luau (see its header). Builds
-- Workspace.PilotCompare.NewPortholeBookTower at PLACE, door facing +Z. Sizes measured in Studio from today's tower (a
-- ray every stud on each wall, 2026-11-30): ten hardback books lying flat, spines to the front (rounded: a box and two
-- cylinders), covers standing out of the cream page block on the back and both sides, round windows on the spines, an
-- arched door with three toy-brick steps, and the porthole: a round hole (54 across, centre y 182.5) right through two
-- books, front to back, that planes fly through (config/gameplay.json speed_pickups, the spot at 636, 184, -216).
-- Collision: books, door and steps are solid; the hole is open (lined with a ring of 20 boxes, the books round it built
-- from strips that stop at the lining). Trims (windows, ridges, page lines, lip, studs, knob) are CanCollide false.
local PLACE = CFrame.new(6800, 0.6, 2200)
K.start("NewPortholeBookTower", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, per channel; lessons: match colours in town). Today's
-- books are bright glossy cloth and warm cream pages, so everything is plain plastic: the cardboard and paper pictures
-- made them 30-50% too dark (the pages could not reach today's cream even at full red).
local RED, BLUE, YELLOW, GREEN = Color3.fromRGB(182, 22, 18), Color3.fromRGB(8, 88, 143), Color3.fromRGB(230, 165, 10), Color3.fromRGB(45, 108, 55)
local PAGE, GLASS = Color3.fromRGB(255, 200, 150), Color3.fromRGB(6, 62, 135) -- pages: today's peach cream (review)
local LINING = Color3.fromRGB(230, 190, 135) -- the tunnel inside, darker than the pages (it read as a cream plug)
local RIM, DOOR = Color3.fromRGB(215, 150, 100), BLUE
local function deco(p) p.CanCollide = false; return p end
local function dark(c, k) return Color3.new(c.R * k, c.G * k, c.B * k) end
local LINE = dark(PAGE, 0.93) -- faint: today's page sides read as plain paper

-- the book block (measured): covers x +-60.5 and back z -62.8; pages x +-57.5, back z -58.3; spines wrap round the
-- front corners from z 13; the spine's joints at z 23.8, its rounded front out to z 27.7 (8-stud slopes top and bottom)
local XC, XP, ZB, ZP, ZW, ZJ, ZS, W, CT = 60.5, 57.5, -62.8, -58.3, 13, 23.8, 27.7, 8, 4.25
local BOOKS = { -- bottom to top: y0, y1, colour (cover bands measured on the back and sides)
	{ 0, 54, RED }, { 54, 85.5, YELLOW }, { 85.5, 116.5, BLUE }, { 116.5, 149, GREEN }, { 149, 180.5, BLUE },
	{ 180.5, 211.5, RED }, { 211.5, 242, YELLOW }, { 242, 272.5, GREEN }, { 272.5, 302.5, BLUE }, { 302.5, 330, RED },
}
local HY, HR, RT, XM = 182.5, 27, 6, 34 -- the porthole: centre y, clear radius, lining thickness, half width of its band
local HC = HR + 1.5 -- the strips stop 1.5 inside the lining (flush ends showed through it)

-- spine front at height y of a book y0..y1 (as the round edges below draw it; the porthole strips follow it)
local function spineZ(y, y0, y1)
	local e = math.min(y - y0, y1 - y)
	if e >= W then return ZS end
	local d = W - math.max(e, 0) -- the rounded edge: a circle of radius W, its front at ZS
	return math.max(ZJ, ZS - W + math.sqrt(W * W - d * d))
end

-- one book between x0 and x1 (the whole width, or one side of the porthole band)
local books = K.module("Books")
local function book(y0, y1, c, x0, x1)
	local p0, p1 = math.max(x0, -XP), math.min(x1, XP)
	K.box(books, "Cover", x0, x1, y0, y0 + CT, ZB, ZW, c)
	K.box(books, "Cover", x0, x1, y1 - CT, y1, ZB, ZW, c)
	K.box(books, "Pages", p0, p1, y0 + CT, y1 - CT, ZP, ZW, PAGE)
	-- page lines: thin darker slabs 0.1 proud of the pages on every side
	for _, f in ipairs({ 0.33, 0.67 }) do
		local y = y0 + CT + (y1 - y0 - 2 * CT) * f
		deco(K.box(books, "PageLine", x0 == -XC and -XP - 0.1 or p0, x1 == XC and XP + 0.1 or p1, y - 0.15, y + 0.15, ZP - 0.1, ZW, LINE))
	end
	K.box(books, "Spine", x0, x1, y0, y1, ZW, ZJ, c)
	local xc, w = (x0 + x1) / 2, x1 - x0
	-- rounded top and bottom edges: a cylinder of radius W along X (as the garden's); its back half hides in the spine
	K.part(books, "SpineRound", Vector3.new(w, 2 * W, 2 * W), CFrame.new(xc, y0 + W, ZS - W), c, nil, K.Cyl)
	K.box(books, "SpineFront", x0, x1, y0 + W, y1 - W, ZJ, ZS, c)
	K.part(books, "SpineRound", Vector3.new(w, 2 * W, 2 * W), CFrame.new(xc, y1 - W, ZS - W), c, nil, K.Cyl)
	-- the raised hinge ridges near both ends of the spine
	local h = y1 - y0 - 14
	for _, x in ipairs({ -50.5, 50.5 }) do
		if x - 2.5 >= x0 and x + 2.5 <= x1 then
			deco(K.box(books, "Ridge", x - 2.5, x + 2.5, (y0 + y1) / 2 - h / 2, (y0 + y1) / 2 + h / 2, ZS - 0.5, ZS + 1, c))
		end
	end
end
for i, b in ipairs(BOOKS) do
	if i == 5 or i == 6 then
		book(b[1], b[2], b[3], -XC, -XM); book(b[1], b[2], b[3], XM, XC)
		-- today's back of both porthole books is painted blue over the pages (the sides stay cream)
		for _, s in ipairs({ -1, 1 }) do
			deco(K.box(books, "BackPaint", s > 0 and XM or -XP, s > 0 and XP or -XM, b[1] + CT, b[2] - CT, ZP - 0.15, ZP + 0.5, BLUE))
		end
	else book(b[1], b[2], b[3], -XC, XC) end
end

-- THE PORTHOLE: the band x +-XM through books 5 and 6 in horizontal strips that stop inside the lining (each strip at
-- most 4 tall, so the lining's 6-thick wall always covers the strip's cut end), a back layer (covers / pages) and a front
-- layer (spine, its front stepping with the rounded spine)
local hole = K.module("Porthole")
local function strips(cuts, piece)
	for k = 1, #cuts - 1 do
		local a, b = cuts[k], cuts[k + 1]
		local d1 = (a <= HY and b >= HY) and 0 or math.min(math.abs(a - HY), math.abs(b - HY))
		if d1 >= HC then piece(a, b, -XM, XM)
		else
			local xe = math.sqrt(HC * HC - d1 * d1)
			piece(a, b, -XM, -xe); piece(a, b, xe, XM)
		end
	end
end
local function fill(list, a, b) -- cut points from a to b, at most 4 apart
	local n = math.ceil((b - a) / 4 - 1e-6)
	for k = 0, n - 1 do table.insert(list, a + (b - a) * k / n) end
end
local function colourAt(y) return y < 180.5 and BLUE or RED end
-- back layer: covers (book colour, out to ZB) and pages (cream, out to ZP)
local back = {}
for _, seg in ipairs({ { 149, 153.25 }, { 153.25, 176.25 }, { 176.25, 180.5 }, { 180.5, 184.75 }, { 184.75, 207.25 }, { 207.25, 211.5 } }) do
	fill(back, seg[1], seg[2])
end
table.insert(back, 211.5)
strips(back, function(a, b, x0, x1)
	local cover = (a < 153.2) or (a >= 176.2 and b <= 184.8) or (a >= 207.2)
	K.box(hole, cover and "Cover" or "Pages", x0, x1, a, b, cover and ZB or ZP, ZW, cover and colourAt(a + 0.1) or BLUE) -- pages painted blue
end)
-- front layer: the spine, its front at the rounded spine's height at the strip's middle
local front = {}
for _, seg in ipairs({ { 149, 157 }, { 157, 172.5 }, { 172.5, 180.5 }, { 180.5, 188.5 }, { 188.5, 203.5 }, { 203.5, 211.5 } }) do
	local a, b = seg[1], seg[2]
	fill(front, a, b)
end
table.insert(front, 211.5)
strips(front, function(a, b, x0, x1)
	local m = (a + b) / 2
	local y0, y1 = m < 180.5 and 149 or 180.5, m < 180.5 and 180.5 or 211.5
	K.box(hole, "Spine", x0, x1, a, b, ZW, spineZ(m, y0, y1), colourAt(m))
end)
-- the lining: 20 cream boxes round the hole, from the pages at the back to the spine front (each ends at the highest
-- spine front over its own height, so it does not stand out of the joint grooves); a thin red lip (2 deep)
-- round the front edge and a collar of the books' colours round it
local N = 20
local seg = 2 * (HR + RT) * math.tan(math.pi / N) + 0.2
for k = 0, N - 1 do
	local t = (k + 0.5) * 2 * math.pi / N
	local r = HR + RT / 2
	local ya, yb = HY + math.min(HR * math.sin(t - math.pi / N), (HR + RT) * math.sin(t - math.pi / N), HR * math.sin(t + math.pi / N), (HR + RT) * math.sin(t + math.pi / N)) - 2,
		HY + math.max(HR * math.sin(t - math.pi / N), (HR + RT) * math.sin(t - math.pi / N), HR * math.sin(t + math.pi / N), (HR + RT) * math.sin(t + math.pi / N)) + 2
	local zf = ZJ
	for y = math.max(ya, 149), math.min(yb, 211.5), 0.25 do
		zf = math.max(zf, y < 180.5 and spineZ(y, 149, 180.5) or spineZ(y, 180.5, 211.5))
	end
	local at = function(z, rr) rr = rr or r; return CFrame.new(rr * math.cos(t), HY + rr * math.sin(t), z) * CFrame.Angles(0, 0, t - math.pi / 2) end
	K.part(hole, "Lining", Vector3.new(seg, RT, zf - ZP + 0.2), at((zf + ZP - 0.2) / 2), LINING)
	-- one thin red bevel all round, as today's (2.5 wide), then a collar of the book's own colour over the rest
	deco(K.part(hole, "Lip", Vector3.new(2 * (HR + 2.5) * math.tan(math.pi / N) + 0.8, 2.5, 2), at(zf - 0.4, HR + 1.25), RED))
	deco(K.part(hole, "Collar", Vector3.new(seg + 0.6, RT - 2.5, 2), at(zf - 0.4, HR + 2.5 + (RT - 2.5) / 2), colourAt(HY + r * math.sin(t))))
end

-- Windows: round, a tan rim with blue glass and a cream cross (23 across, measured), two a book on the spines
local win = K.module("Windows")
local function window(x, y)
	local cf = CFrame.new(x, y, ZS)
	deco(K.part(win, "Rim", Vector3.new(4.2, 23, 23), cf * CFrame.new(0, 0, 1.6) * K.OUT, RIM, nil, K.Cyl))
	local g = deco(K.part(win, "Glass", Vector3.new(0.4, 16.5, 16.5), cf * CFrame.new(0, 0, 3.8) * K.OUT, GLASS, nil, K.Cyl))
	g.Reflectance = 0.12
	deco(K.part(win, "Bar", Vector3.new(1.6, 16.5, 0.5), cf * CFrame.new(0, 0, 4.1), RIM))
	deco(K.part(win, "Bar", Vector3.new(16.5, 1.6, 0.5), cf * CFrame.new(0, 0, 4.1), RIM))
end
for _, y in ipairs({ 75, 107, 139, 232, 258.5, 288 }) do window(-28.5, y); window(28.5, y) end
window(-33, 39); window(33, 39)

-- Door: a blue arched door in a tan frame (32 wide, arch centre y 45) on three toy-brick steps (blue, yellow, red)
local door = K.module("Door")
local DZ = ZS + 5.5 -- the frame stands 5.5 out of the spine, the door sits back in it (today's)
K.box(door, "DoorFrame", -16, -12, 22, 45, ZJ, DZ, RIM)
K.box(door, "DoorFrame", 12, 16, 22, 45, ZJ, DZ, RIM)
for k = 0, 8 do -- the arch: 9 boxes round a half circle, radius 12..16
	local t = (k + 0.5) * math.pi / 9
	K.part(door, "DoorArchFrame", Vector3.new(2 * 16 * math.tan(math.pi / 18) + 0.2, 4, DZ - ZJ), CFrame.new(14 * math.cos(t), 45 + 14 * math.sin(t), (ZJ + DZ) / 2) * CFrame.Angles(0, 0, t - math.pi / 2), RIM)
end
K.box(door, "Door", -12, 12, 22, 45, ZJ, ZS + 0.6, DOOR)
K.part(door, "DoorArch", Vector3.new(ZS + 0.6 - ZJ, 24, 24), CFrame.new(0, 45, (ZJ + ZS + 0.6) / 2) * K.OUT, DOOR, nil, K.Cyl)
deco(K.part(door, "Knob", Vector3.new(2.2, 2.2, 2.2), CFrame.new(6, 36.5, ZS + 1.4), YELLOW, nil, K.Ball))
K.brick(door, -1, 0, 56.7, 38, 8, 14, BLUE, 5, 2)
K.brick(door, 1, 8, 48.7, 34, 7, 14, YELLOW, 5, 2)
K.brick(door, 1, 15, 36.7, 34, 7, 18, RED, 5, 2)
for _, p in ipairs(door:GetChildren()) do if p.Name == "Stud" then deco(p) end end

return K.finish()
