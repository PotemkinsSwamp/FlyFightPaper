--!nocheck
-- Town rebuild batch 4: the banner tower from plain parts + the shared kit, instead of 16 sculpted pieces with their
-- own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewBannerTower at
-- PLACE in the same frame as today's copy from tools/art/town_measure.luau (door facing +Z; the box sits off the
-- origin, as today's). Sizes from a ray every stud on each wall of today's tower (2026-11-30): three stepped kraft
-- boxes (ground block, upper floor, topper) on a wooden plate, toy-brick corner posts with cream bands, two yellow
-- ruler bands, the window grid, the green swallow-tail banner on its rod, the red door and the toy-brick steps.
local PLACE = CFrame.new(6800, 0.6, 4300)
K.start("NewBannerTower", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel, two steps). Started from the
-- clock tower's cream, glass and ruler and the brick water tower's toy red and blue; this building's own pictures read
-- a little more orange on the kraft walls, darker toy blue, a darker banner green than K.C's, and 5-10% brighter cream,
-- ruler yellow and toy red, and navy glass (the clock tower's read ~40% light, batch 4 review). Toy yellow and green are
-- as started (within 5%).
local CARD, CREAM, GLASS = Color3.fromRGB(218, 158, 96), Color3.fromRGB(219, 203, 164), Color3.fromRGB(0, 45, 147)
local RED, BLUE, YELLOW, GREEN = Color3.fromRGB(212, 24, 16), Color3.fromRGB(8, 74, 172), K.C.yellow, K.C.green
local RULER, TICK = Color3.fromRGB(226, 188, 4), Color3.fromRGB(70, 50, 20)
local BANNER, DOOR, PLATE = Color3.fromRGB(21, 117, 35), Color3.fromRGB(207, 44, 28), Color3.fromRGB(190, 125, 66)
local function deco(p) p.CanCollide = false; p.CastShadow = false; return p end

-- The three boxes: x half-widths, front and back walls, bottom and top
local GX, GZF, GZB, G0, G1 = 63.5, 37.2, -49.7, 3.2, 110 -- ground block
local UX, UZF, UZB, U1 = 49, 31.2, -42.2, 150 -- upper floor (on the ground block)
local TX, TZF, TZB, T1 = 33.4, 21.7, -33.2, 175.2 -- topper (on the upper floor)

local body = K.module("Body")
K.box(body, "Plate", -67.5, 67.5, 0, G0, -53.7, 41.7, PLATE, "wood")
K.box(body, "GroundWalls", -GX, GX, G0, G1, GZB, GZF, CARD, "smooth")
K.box(body, "UpperWalls", -UX, UX, G1, U1, UZB, UZF, CARD, "smooth")
K.box(body, "TopperWalls", -TX, TX, U1, T1, TZB, TZF, CARD, "smooth")
-- the walls are stacked cardboard blocks today: a thin darker course line every 8 studs
for _, b in ipairs({ { GX, GZF, GZB, 11.2, 92 }, { UX, UZF, UZB, 118, 135 }, { TX, TZF, TZB, 158, 167 } }) do
	for y = b[4], b[5], 8 do
		deco(K.box(body, "Course", -b[1] - 0.1, b[1] + 0.1, y - 0.2, y + 0.2, b[3] - 0.1, b[2] + 0.1, CARD:Lerp(Color3.new(), 0.25)))
	end
end
-- cream blocks at the foot of the walls (beside the corner posts, mid-side)
for _, sx in ipairs({ -1, 1 }) do
	K.box(body, "FootBlock", math.min(sx * 48, sx * 55.5), math.max(sx * 48, sx * 55.5), G0, 15, GZF, GZF + 0.3, CREAM)
	K.box(body, "FootBlock", math.min(sx * 48, sx * 55.5), math.max(sx * 48, sx * 55.5), G0, 15, GZB - 0.3, GZB, CREAM)
	K.box(body, "FootBlock", math.min(sx * GX, sx * (GX + 0.4)), math.max(sx * GX, sx * (GX + 0.4)), G0, 15, -12, -1, CREAM)
end

-- Toy-brick corner posts. Each section is a stack of bricks ~9 tall (fewer and taller than today's ~6, lessons: thin
-- joints read as dotted lines from afar), drawn as one box with soft darker joint rings; a colour skin on the x-facing
-- side where today's is two-coloured; the top section carries 2 x 2 studs. Ground posts have cream bands, upper posts
-- a cream block.
local posts = K.module("CornerPosts")
local function post(x0, x1, z0, z1, sections)
	local sx = x0 + x1 > 0 and 1 or -1
	local xo = sx > 0 and x1 or x0
	for i, s in ipairs(sections) do
		local y0, y1, c, side = s[1], s[2], s[3], s[4]
		if i == #sections then
			K.brick(posts, (x0 + x1) / 2, y0, (z0 + z1) / 2, x1 - x0, y1 - y0, z1 - z0, c)
		else
			K.box(posts, "Post", x0, x1, y0, y1, z0, z1, c, c == CARD and "smooth" or nil) -- kraft columns wear the walls' cardboard
		end
		if side then -- skin on the outer x face
			K.box(posts, "PostSide", math.min(xo, xo + sx * 0.3), math.max(xo, xo + sx * 0.3), y0, y1, z0, z1, side)
		end
		if c ~= CREAM then
			local n = math.max(1, math.round((y1 - y0) / 9))
			for k = 1, n - 1 do
				local y = y0 + k * (y1 - y0) / n
				deco(K.box(posts, "Joint", x0 - 0.1, x1 + 0.1, y - 0.2, y + 0.2, z0 - 0.1, z1 + 0.1, c:Lerp(Color3.new(), 0.25)))
				if side then
					local xs = xo + sx * 0.3
					deco(K.box(posts, "Joint", math.min(xs, xs + sx * 0.1), math.max(xs, xs + sx * 0.1), y - 0.2, y + 0.2, z0, z1, side:Lerp(Color3.new(), 0.25)))
				end
			end
		end
	end
end
-- corners: front-left, front-right, back-left, back-right
local function ground(c, lowSide)
	return { { G0, 47, c, lowSide }, { 47, 56, CREAM }, { 56, 86.5, c }, { 86.5, 96, CREAM }, { 96, G1 + 0.5, c } } -- top above the ruler band
end
post(-65, -55.5, 29.7, 38.7, ground(RED))
post(55.5, 65, 29.7, 38.7, ground(BLUE, YELLOW))
post(-65, -55.5, -51.2, -42.7, ground(YELLOW))
post(55.5, 65, -51.2, -42.7, ground(GREEN))
local function upper(c, brick, side, brickSide)
	return { { G1, 131, c, side }, { 131, 139, CREAM }, { 139, 152.2, brick, brickSide } }
end
post(-51, -42.5, 25.3, 33.2, upper(CARD, RED))
post(42.5, 51, 25.3, 33.2, upper(CARD, BLUE, RED, RED))
post(-51, -42.5, -44.7, -36.7, upper(YELLOW, YELLOW))
post(42.5, 51, -44.7, -36.7, upper(GREEN, GREEN))
post(-35.7, -27.5, 17.3, 24.7, { { U1, T1 + 0.4, YELLOW, BLUE } })
post(27.5, 35.7, 17.3, 24.7, { { U1, T1 + 0.4, BLUE } })
post(-35.7, -27.5, -36.7, -28.7, { { U1, T1 + 0.4, YELLOW } })
post(27.5, 35.7, -36.7, -28.7, { { U1, T1 + 0.4, GREEN } })

-- Yellow ruler bands round the top of the ground block and the upper floor, a dark tick every 3 studs (4 on the back and sides, the same in town) hanging from
-- the top edge (every third one long); no ticks behind the banner or the corner posts
local rulers = K.module("Rulers")
local function ruler(x, zf, zb, y0, y1, runs)
	K.box(rulers, "Ruler", -x, x, y0, y1, zb, zf, RULER)
	for _, r in ipairs(runs) do -- face, from, to (along the face)
		local n = 0
		for u = r[2] + 1.5, r[3] - 1, r[4] or 3 do
			local len = n % 3 == 0 and 5.5 or 2.8
			local p = Vector3.new(0.4, len, 0.1)
			local cf
			if r[1] == "front" then cf = CFrame.new(u, y1 - len / 2 - 0.4, zf + 0.05)
			elseif r[1] == "back" then cf = CFrame.new(u, y1 - len / 2 - 0.4, zb - 0.05)
			else cf = CFrame.new(r[1] == "right" and x + 0.05 or -x - 0.05, y1 - len / 2 - 0.4, u) * CFrame.Angles(0, math.pi / 2, 0) end
			deco(K.part(rulers, "Tick", p, cf, TICK))
			n += 1
		end
	end
end
ruler(GX + 0.6, GZF + 1, GZB - 0.6, 96.2, G1 - 0.2, { { "front", -55.5, -24.5 }, { "front", 24.5, 55.5 },
	{ "back", -55.5, 55.5, 4 }, { "left", -42.7, 29.7, 4 }, { "right", -42.7, 29.7, 4 } })
ruler(UX + 1, UZF + 1, UZB - 2, 139.2, U1 - 0.2, { { "front", -42.5, 42.5 }, { "back", -42.5, 42.5, 4 },
	{ "left", -36.7, 25.3, 4 }, { "right", -36.7, 25.3, 4 } })

-- Windows: cream frames 1.5 out with blue glass. Ground floor: two a row at the front (with a cream bar down the
-- middle, as today's), three a row on the sides, four at the back; upper floor: 2 / 2 / 3; topper: 2 / 1 / 2
local win = K.module("Windows")
local function w(cf, wd, h, border) return K.window(win, cf, wd, h, CREAM, GLASS, border, 1.5) end
-- upper floor and topper panes: today's painted shine, the upper-left half of the pane a lighter blue (a thin wedge,
-- its square corner top-left, laid on the pane)
local SHINE = Color3.fromRGB(20, 115, 190)
local function ws(cf, wd, h)
	w(cf, wd, h, 2.2)
	K.part(win, "Shine", Vector3.new(0.2, h - 4.4, wd - 4.4), cf * CFrame.fromMatrix(Vector3.new(0, 0, 1.88), Vector3.new(0, 0, -1), Vector3.new(0, -1, 0)), SHINE, nil, nil, "WedgePart")
end
for _, y in ipairs({ 38.2, 75.2 }) do
	local h = y < 50 and 22 or 24
	for _, x in ipairs({ -40.5, 40.5 }) do
		w(K.front(x, y, GZF), 20, h, 2.6)
		K.box(win, "Bar", x - 1, x + 1, y - h / 2 + 2, y + h / 2 - 2, GZF + 1.75, GZF + 2, CREAM)
	end
end
for _, r in ipairs({ { 35.7, 23 }, { 75.2, 24 } }) do
	for _, z in ipairs({ -29.7, -6.2, 16.8 }) do
		w(K.left(-GX, r[1], z), 17, r[2], 2.6); w(K.right(GX, r[1], z), 17, r[2], 2.6)
	end
	for _, x in ipairs({ -40, -13, 13, 40 }) do w(K.back(x, r[1], GZB), 19, r[2], 2.6) end
end
for _, x in ipairs({ -30, 30 }) do ws(K.front(x, 119.6, UZF), 15, 19) end
for _, z in ipairs({ -20.7, 11.3 }) do ws(K.left(-UX, 120.6, z), 16, 21); ws(K.right(UX, 120.6, z), 16, 21) end
for _, x in ipairs({ -27.5, 2, 28 }) do ws(K.back(x, 120.6, UZB), 17, 21) end
for _, x in ipairs({ -12.5, 11.5 }) do ws(K.front(x, 160.7, TZF), 14, 15) end
ws(K.left(-TX, 161.2, -5.5), 14, 17); ws(K.right(TX, 161.2, -5.5), 14, 17)
for _, x in ipairs({ -11.5, 12 }) do ws(K.back(x, 160.7, TZB), 14.5, 15) end

-- Door: red double door in a cream frame between two kraft pilasters (cream blocks at the post-band heights);
-- three toy-brick steps (blue, yellow, red) with their studs
local door = K.module("Door")
K.box(door, "DoorFrame", -14.5, -10.5, 17.2, 46.2, GZF, GZF + 1, CREAM)
K.box(door, "DoorFrame", 10.5, 14.5, 17.2, 46.2, GZF, GZF + 1, CREAM)
K.box(door, "DoorFrame", -10.5, 10.5, 42.2, 46.2, GZF, GZF + 1, CREAM)
K.box(door, "Door", -10.5, 10.5, 17.2, 42.2, GZF, GZF + 0.5, DOOR)
local LINE = DOOR:Lerp(Color3.new(), 0.35)
K.box(door, "DoorSplit", -0.3, 0.3, 17.2, 42.2, GZF + 0.5, GZF + 0.6, LINE)
K.box(door, "DoorRail", -10.5, 10.5, 29.4, 30, GZF + 0.5, GZF + 0.6, LINE)
K.part(door, "Knob", Vector3.new(1.6, 1.6, 1.6), CFrame.new(8.6, 27, GZF + 1), Color3.fromRGB(232, 168, 40), nil, K.Ball)
for _, sx in ipairs({ -1, 1 }) do
	local x0, x1 = math.min(sx * 20.5, sx * 27.5), math.max(sx * 20.5, sx * 27.5)
	K.box(door, "Pilaster", x0, x1, G0, 96.2, GZF, GZF + 1, CARD, "smooth")
	for _, b in ipairs({ { G0, 15 }, { 47, 56 }, { 86.5, 96.2 } }) do K.box(door, "PilasterBlock", x0, x1, b[1], b[2], GZF + 1, GZF + 1.3, CREAM) end
end
local function studs(x0, x1, z, y, n, c) -- a row of n studs along x
	for i = 1, n do
		K.part(door, "Stud", Vector3.new(1.5, 3, 3), CFrame.new(x0 + (i - 0.5) * (x1 - x0) / n, y + 0.75, z) * K.UP, c, nil, K.Cyl)
	end
end
K.box(door, "StepBlue", -23.5, 23.5, 2.2, 7.2, GZF, 53.7, BLUE)
K.box(door, "StepYellow", -17.5, 17.5, 7.2, 12.2, GZF, 49.2, YELLOW)
K.box(door, "StepRed", -16, 16, 12.2, 17.2, GZF, 45.7, RED)
studs(-23.5, 23.5, 51.45, 7.2, 8, BLUE)
for _, sx in ipairs({ -1, 1 }) do studs(sx * 20.5 - 1, sx * 20.5 + 1, 40.2, 7.2, 1, BLUE); studs(sx * 20.5 - 1, sx * 20.5 + 1, 46.2, 7.2, 1, BLUE) end
studs(-17.5, 17.5, 47.45, 12.2, 6, YELLOW)
studs(-16, 16, 39.6, 17.2, 6, RED); studs(-16, 16, 43.4, 17.2, 6, RED)

-- The banner: a green swallow-tail cloth with a cream hem and a cream triangle, hanging from a cream rod (two hangers
-- back to the upper floor) and leaning out 4 studs at the foot, as today's
local banner = K.module("Banner")
K.part(banner, "Rod", Vector3.new(50, 3, 3), CFrame.new(0, 134.7, 38.7), CREAM, "smooth", K.Cyl)
for _, sx in ipairs({ -1, 1 }) do
	K.part(banner, "RodEnd", Vector3.new(3.8, 3.8, 3.8), CFrame.new(sx * 25.5, 134.7, 38.7), CREAM, nil, K.Ball)
	local a, b = Vector3.new(sx * 23.5, 135.5, 38.9), Vector3.new(sx * 19.5, 139.4, UZF + 1.2) -- a rope up to the ruler's foot
	K.part(banner, "Rope", Vector3.new((b - a).Magnitude, 0.8, 0.8), CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0), CREAM, nil, K.Cyl)
end
local BF = CFrame.new(0, 134.7, 38.7) * CFrame.Angles(math.rad(-3), 0, 0) -- top of the cloth at the rod; y down the cloth
local function cloth(name, size, cf, c, class) return K.part(banner, name, size, BF * cf, c, nil, nil, class) end
local LEN, TAIL = 75, 11.7 -- cloth length to the top of the V cut, depth of the cut
cloth("Hem", Vector3.new(43, LEN, 0.6), CFrame.new(0, -LEN / 2, 0.6), CREAM)
cloth("Cloth", Vector3.new(40, LEN - 1.5, 0.3), CFrame.new(0, -LEN / 2 - 0.75, 1.05), BANNER)
-- tails: right-angled wedges (square corner up and out), the V between them; the green ones inset for the hem
for _, sx in ipairs({ -1, 1 }) do
	local right, down = Vector3.new(0, 0, sx), Vector3.new(0, -1, 0)
	cloth("HemTail", Vector3.new(0.6, TAIL, 21.5), CFrame.fromMatrix(Vector3.new(sx * 10.75, -LEN - TAIL / 2, 0.6), right, down), CREAM, "WedgePart")
	cloth("ClothTail", Vector3.new(0.3, 9.2, 16.9), CFrame.fromMatrix(Vector3.new(sx * 11.55, -LEN - 4.6, 1.05), right, down), BANNER, "WedgePart")
	-- the triangle: two right-angled halves, the square corner at the foot of the middle line
	cloth("Triangle", Vector3.new(0.2, 26, 15.5), CFrame.fromMatrix(Vector3.new(sx * 7.75, -(134.7 - 95), 1.3), Vector3.new(0, 0, sx), Vector3.new(0, 1, 0)), CREAM, "WedgePart")
end

-- On the topper: a cream tape strip over the lid, folded down the front and sticking out as a flat tab, and a low
-- kraft flap standing up at the back
local top = K.module("Top")
K.box(top, "Tape", -7.5, 6.5, T1, T1 + 0.3, TZB - 0.1, TZF + 1, CREAM)
K.box(top, "TapeFold", -7.5, 6.5, 172.2, T1 + 0.3, TZF, TZF + 1, CREAM)
K.box(top, "Tab", -7.5, 6.5, 169.2, 172.2, TZF, 41.2, CREAM)
K.box(top, "BackFlap", -14.5, 14.5, 171.2, 177.2, TZB - 1.5, TZB - 0.5, CARD, "smooth")

return K.finish()
