--!nocheck
-- Town rebuild batch 3: the crayon-box tower from plain parts + the shared materials, instead of 16 sculpted pieces
-- with their own pictures. Run after tools/art/town_kit.luau (see its header). Builds
-- Workspace.PilotCompare.NewCrayonBoxTower at PLACE, door facing +Z. Sizes measured in Studio from today's tower (a ray
-- every stud on each wall, plus straight-on shots of the front and right walls for the printed pattern, 2026-11-30):
-- a yellow printed box 94 x 89 x 148 with green bands round the foot and the top, green corner stripes with cream
-- tape, a green zigzag round the middle, a 3 x 2 window grid on every wall, the door, a toy brick on every corner top
-- and bottom, and four crayons standing in the lid (Roblox cylinders; the tips are stacked shrinking discs: no cone
-- shape exists yet).
local PLACE = CFrame.new(4600, 0.6, 3600)
K.start("NewCrayonBoxTower", PLACE)

-- Colours: K.C's and the brick water tower's toy-brick red, matched on screen in town (same camera, today's vs new).
-- Yellow, cream and red were within 10%. Its own: the printed green of the box and its corner bricks (darker than any
-- K.C green), and the glass, crayon blue and crayon green nudged (glass and blue read 20-25% dark, green a little dull).
local YELLOW, CREAM, INK = K.C.yellow, K.C.cream, K.C.ink
local RED = Color3.fromRGB(203, 28, 18)
local GLASS, BLUE, GREEN = Color3.fromRGB(0, 56, 168), Color3.fromRGB(25, 84, 191), Color3.fromRGB(30, 140, 52)
local PRINT = Color3.fromRGB(18, 95, 42)

local XW, ZF, ZB = 47.2, 44.9, -44.5 -- the box: x -XW..XW, z ZB..ZF, y 0..TOP
local ZC, TOP = (ZF + ZB) / 2, 148
local P, T = 0.4, 0.7 -- how far the printed green and the cream tape stand off the wall

-- The four walls: F(u, y, out) is a point on wall i (u along it, left to right seen from outside; +Z of the frame
-- looks out), HW its half-width
local WALLS = {
	{ "Front", 47.2, function(u, y, o) return K.front(u, y, ZF + o) end },
	{ "Right", 44.7, function(u, y, o) return K.right(XW + o, y, ZC - u) end },
	{ "Back", 47.2, function(u, y, o) return K.back(-u, y, ZB - o) end },
	{ "Left", 44.7, function(u, y, o) return K.left(-XW - o, y, ZC + u) end },
}
local function flat(m, name, F, u, y, w, h, o, t, color)
	return K.part(m, name, Vector3.new(w, h, t), F(u, y, o + t / 2), color)
end

-- The box, and the green bands round its foot and its top (one ring each, standing off all four walls)
local box = K.module("Box")
K.box(box, "Box", -XW, XW, 0, TOP, ZB, ZF, YELLOW)
for _, b in ipairs({ { 0, 12 }, { 137, 146.5 } }) do
	K.box(box, "Band", -XW - P, XW + P, b[1], b[2], ZB - P, ZF + P, PRINT)
end
-- a green stripe down every corner, 8 wide on both walls, with cream tape across it at the foot, middle and top
for _, sx in ipairs({ -1, 1 }) do
	for _, sz in ipairs({ -1, 1 }) do
		local zc = sz > 0 and ZF or ZB
		local function corner(name, y0, y1, w, o, color)
			local x0, x1 = sx * (XW - w), sx * (XW + o)
			local z0, z1 = zc - sz * w, zc + sz * o
			K.box(box, name, math.min(x0, x1), math.max(x0, x1), y0, y1, math.min(z0, z1), math.max(z0, z1), color)
		end
		corner("Stripe", 12, 137, 8, P, PRINT)
		for _, y in ipairs({ { 17, 29 }, { 73, 85.5 }, { 126, 136.5 } }) do corner("Tape", y[1], y[2], 8.2, T, CREAM) end
	end
end

-- On every wall: cream tape over both ends of each band, the zigzag (a little thinner than the stripes it runs
-- under), the windows
local ZIG_T = 8.5 -- the zigzag's width across the stripe
local function zigY(u) -- centre line: highs 103.3 at u = 0, +-21.5; lows 95.8 at +-10.75, +-32.25
	local ph = math.abs(u) / 10.75
	return 103.3 - 7.5 * math.abs(ph - 2 * math.floor(ph / 2 + 0.5))
end
for _, w in ipairs(WALLS) do
	local m = K.module(w[1] .. "Wall")
	local hw, F = w[2], w[3]
	for _, s in ipairs({ -1, 1 }) do
		flat(m, "Tape", F, s * 30.75, 140, 8.5, 8, 0, T, CREAM)
		flat(m, "Tape", F, s * 31, 9, 8, 15, 0, T, CREAM)
	end
	local pts = { -(hw - 7), -32.25, -21.5, -10.75, 0, 10.75, 21.5, 32.25, hw - 7 }
	for i = 1, #pts - 1 do
		local u1, u2 = pts[i], pts[i + 1]
		local y1, y2 = zigY(u1), zigY(u2)
		local a = math.atan2(y2 - y1, u2 - u1)
		local len = math.sqrt((u2 - u1) ^ 2 + (y2 - y1) ^ 2) + ZIG_T * math.abs(math.tan(a)) -- sharp points where they meet
		K.part(m, "Zigzag", Vector3.new(len, ZIG_T, 0.3), F((u1 + u2) / 2, (y1 + y2) / 2, 0.15) * CFrame.Angles(0, 0, a), PRINT)
	end
	local ww = hw > 46 and 19 or 18
	for _, y in ipairs({ 52.5, 76.5, 119.5 }) do
		for _, s in ipairs({ -1, 1 }) do K.window(m, F(s * 17, y, 0), ww, 19, CREAM, GLASS, 3, 1) end
	end
end

-- Door: red, in a cream frame with a deeper lintel, a cream sill dotted with red, a yellow knob
local door = K.module("Door")
K.part(door, "DoorFrame", Vector3.new(25, 28, 1), K.front(0, 27, ZF + 0.5), CREAM)
K.part(door, "Door", Vector3.new(17.2, 20.5, 0.4), K.front(0, 26.75, ZF + 1.2), RED)
K.part(door, "Lintel", Vector3.new(26, 4, 1.6), K.front(0, 39, ZF + 0.8), CREAM)
K.part(door, "Sill", Vector3.new(27, 3.5, 2), K.front(0, 14.75, ZF + 1), CREAM)
for _, x in ipairs({ -11.6, -5.8, 0, 5.8, 11.6 }) do
	K.part(door, "Dot", Vector3.new(1.5, 1.5, 1.5), K.front(x, 14, ZF + 2), RED, nil, K.Ball)
end
K.part(door, "Knob", Vector3.new(3, 3, 3), K.front(5.6, 24.2, ZF + 1.4), YELLOW, nil, K.Ball)

-- Toy bricks on the corners: at the foot (15 square, out past both walls) and round the top (14 square, out 2).
-- Front-right is two-coloured as today: at the foot blue on the front and green on the side, at the top green with a
-- blue top.
local bricks = K.module("Bricks")
local CORNERS = { { -1, 1, RED }, { 1, 1, PRINT }, { 1, -1, PRINT }, { -1, -1, YELLOW } }
for _, c in ipairs(CORNERS) do
	local sx, sz = c[1], c[2]
	K.brick(bricks, sx * 42.95, 0, ZC + sz * 41.5, 15, 13, 15, c[3])
	K.brick(bricks, sx * 41.8, 136.5, ZC + sz * 40, 14, 11.5, 14, c[3])
end
local function recolour(x, y0, y1, z0, z1, color) -- studs of the front-right bricks
	for _, p in ipairs(bricks:GetChildren()) do
		local q = K.PLACE:PointToObjectSpace(p.Position)
		if p.Name == "Stud" and q.X > x and q.Y > y0 and q.Y < y1 and q.Z > z0 and q.Z < z1 then p.Color = color end
	end
end
K.part(bricks, "Face", Vector3.new(15.2, 13, 0.3), K.front(42.95, 6.5, ZC + 49.15), BLUE)
recolour(30, 10, 20, ZC + 41.5, 60, BLUE)
K.part(bricks, "Top", Vector3.new(14.2, 0.3, 14.2), CFrame.new(41.8, 148.1, ZC + 40), BLUE)
recolour(30, 140, 160, 0, 60, BLUE)

-- Four crayons standing in the lid: body, two black bands under the tip, a tip of shrinking discs and a round nub.
-- x, z, top, colour (front-left red, front-right blue, back-left yellow, back-right green)
local crayons = K.module("Crayons")
local D, TIP = 23.3, 16.5
for _, c in ipairs({ { -18, 29, 205.3, RED }, { 22, 29, 200.3, BLUE }, { -20, -23, 215, YELLOW }, { 20, -23, 210.2, GREEN } }) do
	local x, z, top, col = c[1], c[2], c[3], c[4]
	local base = top - TIP
	K.part(crayons, "Body", Vector3.new(base - TOP + 0.5, D, D), CFrame.new(x, (TOP - 0.5 + base) / 2, z) * K.UP, col, nil, K.Cyl)
	for _, y in ipairs({ top - 21, top - 25 }) do -- measured on today's crayons, same camera
		K.part(crayons, "Band", Vector3.new(1.8, D + 0.3, D + 0.3), CFrame.new(x, y, z) * K.UP, INK, nil, K.Cyl)
	end
	local n = 9 -- 1.8-stud steps from the full width at the base to ~3 wide under the nub
	for k = 1, n do
		local d = D - (D - 3) * (k - 0.5) / n
		K.part(crayons, "Tip", Vector3.new(TIP / n + 0.05, d, d), CFrame.new(x, base + (k - 0.5) * TIP / n, z) * K.UP, col, nil, K.Cyl)
	end
	K.part(crayons, "Nub", Vector3.new(3.4, 3.4, 3.4), CFrame.new(x, top - 1.5, z), col, nil, K.Ball)
end

return K.finish()
