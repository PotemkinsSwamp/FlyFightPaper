--!nocheck
-- Town rebuild: the gateway towers from plain parts + the shared kit, instead of 16 sculpted pieces with their own
-- pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewGatewayTowers at PLACE
-- in the same frame as today's copy from tools/art/town_measure.luau (door faces +Z; planes fly through the arch along Z).
-- Sizes from a ray every stud on each wall of today's gateway, rays down onto its roofs and straight-on close-ups
-- (2026-11-30): two cardboard towers (58 x 60, walls to 232.5, roof deck 228.6 inside a rim) on card plinths, four
-- corrugated floor bands, two windows a floor with a white cross, a red door with toy-brick steps front and back, toy
-- brick columns up the outer corners (two colours where today has them), bricks on the roof corners, flag poles; the
-- bridge between them (deck 191.5, yellow ruler parapets, five windows a side) over a round arch (springs at 104,
-- crown 146, sides x +-42) made of 8 turned blocks round the opening, its corrugated edge on both faces.
-- Collision: walls, bridge, arch, plinths, steps, bricks, poles and flags solid; trims (bands, tabs, joints, window
-- crosses, ruler ticks, arch edge) CanCollide false. Nothing stands in the arch (x -42.2..42.2 under 104, the circle
-- above): a ray grid through it (2 studs, along Z, respecting CanCollide) is as open as today's or more, 2026-11-30.
local PLACE = CFrame.new(4600, 0.6, 5000)
K.start("NewGatewayTowers", PLACE)

-- Colours: K.C, except where today's gateway read different on screen in town (same camera, today's vs new, scaled per
-- channel): its card is a little more orange, its glass brighter blue, its red brighter (as the milk carton's) and its
-- green darker. Corrugated strips (bands, plinth and ledge edges, the arch edge): the coarse edge picture in white at
-- Transparency 0.45 over the card (batch 4 review rule 1): today's read as a broken wave a little darker than the wall.
local C = K.C
local CREAM, BLUE, YELLOW, INK = C.cream, C.blue, C.yellow, C.ink
local CARD, GLASS = Color3.fromRGB(219, 155, 95), Color3.fromRGB(0, 56, 213)
local RED, GREEN = Color3.fromRGB(220, 22, 10), Color3.fromRGB(18, 118, 45)
local DOOR = RED
local EDGE = Color3.fromRGB(200, 165, 125) -- corrugated strips, lightly tinted (white read only ~11% darker than
                                           -- the wall in town; today's ~20-25%), made see-through at the end
local function deco(p) p.CanCollide = false; return p end
local function dark(c, k) return Color3.new(c.R * k, c.G * k, c.B * k) end
-- a box mirrored to the tower on side sx (x0, x1 given for the +X tower)
-- (z0 may be a {z0, z1} range from zr, then the colour and kind move up one)
local function sbox(m, name, sx, x0, x1, y0, y1, z0, z1, color, kind)
	if type(z0) == "table" then z0, z1, color, kind = z0[1], z0[2], z1, color end
	return K.box(m, name, math.min(sx * x0, sx * x1), math.max(sx * x0, sx * x1), y0, y1, z0, z1, color, kind)
end
local function box(m, name, x0, x1, y0, y1, z, color, kind) return K.box(m, name, x0, x1, y0, y1, z[1], z[2], color, kind) end
local function zr(sz, a, b) return { math.min(sz * a, sz * b), math.max(sz * a, sz * b) } end

local X0, X1, TZ = 46.5, 104.6, 29.8 -- tower inner and outer x, half depth
local ROOF, TOP = 228.6, 232.5
local BANDS = { 74, 124.5, 174.5, 224 }

-- Towers: card block, roof rim, corrugated bands all round, cream tape tabs up the inner corners and on the crown
local tw = K.module("Towers")
for _, sx in ipairs({ -1, 1 }) do
	sbox(tw, "Wall", sx, X0, X1, 9.5, ROOF, -TZ, TZ, CARD, "card")
	sbox(tw, "Rim", sx, X0, X1, ROOF, TOP, TZ - 5, TZ, CARD, "card")
	sbox(tw, "Rim", sx, X0, X1, ROOF, TOP, -TZ, -TZ + 5, CARD, "card")
	sbox(tw, "Rim", sx, X1 - 5, X1, ROOF, TOP, -TZ + 5, TZ - 5, CARD, "card")
	sbox(tw, "Rim", sx, X0, X0 + 5, ROOF, TOP, -TZ + 5, TZ - 5, CARD, "card")
	for _, y in ipairs(BANDS) do
		deco(sbox(tw, "Band", sx, X0, X1, y - 2.25, y + 2.25, TZ, TZ + 0.15, EDGE, "edge"))
		deco(sbox(tw, "Band", sx, X0, X1, y - 2.25, y + 2.25, -TZ - 0.15, -TZ, EDGE, "edge"))
		deco(sbox(tw, "Band", sx, X1, X1 + 0.15, y - 2.25, y + 2.25, -TZ, TZ, EDGE, "edge"))
		deco(sbox(tw, "Band", sx, X0 - 0.15, X0, y - 2.25, y + 2.25, -TZ, TZ, EDGE, "edge"))
	end
	for _, sz in ipairs({ -1, 1 }) do
		local z0, z1 = table.unpack(zr(sz, TZ, TZ + 1))
		for _, y in ipairs({ 21, 70, 85, 115, 132, 166, 185, 217 }) do deco(sbox(tw, "Tab", sx, X0, X0 + 10, y - 4, y + 4, z0, z1, CREAM)) end
		deco(sbox(tw, "Tab", sx, 56.5, 64.5, 224.5, 232.5, z0, z1, CREAM))
	end
	for _, y in ipairs(BANDS) do -- tape over each band beside the corner bricks, on the faces and the outer side
		for _, sz in ipairs({ -1, 1 }) do
			deco(sbox(tw, "Tab", sx, 86, 95.5, y - 5.5, y + 5.5, zr(sz, TZ, TZ + 1), CREAM))
			deco(sbox(tw, "Tab", sx, X1, X1 + 1, y - 5.5, y + 5.5, zr(sz, 15.8, 25.3), CREAM))
		end
	end
end

-- Windows: 15 x 25 cream frames, blue glass, a cream cross. Front and back: two a floor on floors 2-4 (the door is on the
-- ground floor); outer sides: two a floor on all four floors
local win = K.module("Windows")
local function window(cf)
	K.window(win, cf, 15, 25, CREAM, GLASS, 2.7, 0.8)
	deco(K.part(win, "Cross", Vector3.new(0.9, 19.6, 0.2), cf * CFrame.new(0, 0, 1.25), CREAM))
	deco(K.part(win, "Cross", Vector3.new(9.6, 0.9, 0.2), cf * CFrame.new(0, 0, 1.25), CREAM))
end
for _, sx in ipairs({ -1, 1 }) do
	for _, y in ipairs({ 98.5, 149, 199.5 }) do
		for _, x in ipairs({ 65, 83.7 }) do
			window(K.front(sx * x, y, TZ))
			window(K.back(sx * x, y, -TZ))
		end
	end
	for _, y in ipairs({ 47, 98.5, 149, 199.5 }) do
		for _, z in ipairs({ -9.5, 9.5 }) do
			window(sx > 0 and K.right(X1, y, z) or K.left(-X1, y, z))
		end
	end
end

-- Doors front and back: red door between cream posts under a deep cream lintel, yellow knob, four toy-brick steps
-- (blue, yellow, yellow, red) down onto the plinth
local door = K.module("Doors")
for _, sx in ipairs({ -1, 1 }) do
	local c = sx * 75
	for _, sz in ipairs({ -1, 1 }) do
		local function zb(a, b) return zr(sz, TZ + a, TZ + b) end
		box(door, "Door", c - 7, c + 7, 26, 57.5, zb(0, 0.3), DOOR)
		for _, s in ipairs({ -1, 1 }) do box(door, "Post", c + s * 7, c + s * 10, 26, 57.5, zb(0, 1.5), CREAM) end
		box(door, "Lintel", c - 13, c + 13, 57.5, 61.5, zb(0, 3.8), CREAM)
		K.part(door, "Knob", Vector3.new(1.8, 1.8, 1.8), CFrame.new(c + sz * 4.3, 41.5, sz * (TZ + 0.9)), YELLOW, nil, K.Ball)
		for _, st in ipairs({ { 15, 9.5, 13.5, 10.5, BLUE }, { 14, 13.5, 17.5, 9, YELLOW }, { 12.5, 17.5, 22, 7.5, YELLOW }, { 10.5, 22, 26, 5.5, RED } }) do
			box(door, "Step", c - st[1], c + st[1], st[2], st[3], zb(0, st[4]), st[5])
		end
	end
end

-- Plinths: a card slab under each tower with its corrugated edge low on the sides, cream tape tabs on its front and back,
-- a toy brick on each outer corner (two colours where today has them)
local pl = K.module("Plinths")
local function twoBrick(m, cx, y0, cz, sx, sz, w, h, cFace, cSide) -- a w x w corner brick: face half cFace, side half cSide
	if not cSide then return K.brick(m, cx, y0, cz, w, h, w, cFace) end
	K.brick(m, cx, y0, cz + sz * w / 4, w, h, w / 2, cFace, 2, 1)
	K.brick(m, cx + sx * w / 4, y0, cz - sz * w / 4, w / 2, h, w / 2, cSide, 1, 1)
end
for _, sx in ipairs({ -1, 1 }) do
	local x0, x1 = math.min(sx * 42, sx * 107.6), math.max(sx * 42, sx * 107.6)
	K.box(pl, "Plinth", x0, x1, 0, 9.5, -43.3, 43.3, CARD, "smooth")
	deco(K.box(pl, "Corrugated", x0, x1, 1, 3.4, 43.3, 43.5, EDGE, "edge"))
	deco(K.box(pl, "Corrugated", x0, x1, 1, 3.4, -43.5, -43.3, EDGE, "edge"))
	deco(sbox(pl, "Corrugated", sx, 107.6, 107.8, 1, 3.4, -43.3, 43.3, EDGE, "edge"))
	deco(sbox(pl, "Corrugated", sx, 41.8, 42, 1, 3.4, -43.3, 43.3, EDGE, "edge"))
	for _, sz in ipairs({ -1, 1 }) do
		local z0, z1 = table.unpack(zr(sz, 43.3, 43.8))
		deco(sbox(pl, "Tab", sx, 42, 50, 0, 9.5, z0, z1, CREAM))
		deco(sbox(pl, "Tab", sx, 89, 97, 0, 9.5, z0, z1, CREAM))
	end
end
twoBrick(pl, 104, 0, 36.8, 1, 1, 13, 12, BLUE, YELLOW)
twoBrick(pl, -104, 0, 36.8, -1, 1, 13, 12, RED)
twoBrick(pl, 104, 0, -36.8, 1, -1, 13, 12, GREEN, BLUE)
twoBrick(pl, -104, 0, -36.8, -1, -1, 13, 12, RED)

-- Toy-brick columns up the outer corners: a skin on the front/back face (9 wide) and one on the side (5 wide), soft
-- darker joints every brick; the +X front corner's side alternates red and yellow, the +X back side turns green on top
local col = K.module("Columns")
local BR = (225 - 9.5) / 9 -- nine bricks from the plinth to the roof bricks
local function column(sx, sz, cFace, cSide, sideList)
	local fz0, fz1 = table.unpack(zr(sz, TZ, TZ + 0.8))
	local sz0, sz1 = table.unpack(zr(sz, TZ - 4.5, TZ + 0.8))
	sbox(col, "Column", sx, 95.5, X1 + 0.8, 9.5, 225, fz0, fz1, cFace)
	local wrap = cSide == cFace and not sideList -- one colour round the corner: one joint box wraps both skins
	for k = 1, 8 do
		local y = 9.5 + k * BR
		if wrap then deco(sbox(col, "Joint", sx, 95.5, X1 + 0.9, y - 0.3, y + 0.3, zr(sz, TZ - 4.5, TZ + 0.9), dark(cFace, 0.6)))
		else deco(sbox(col, "Joint", sx, 95.5, X1 + 0.8, y - 0.3, y + 0.3, zr(sz, TZ + 0.8, TZ + 0.9), dark(cFace, 0.6))) end
	end
	if sideList then -- one colour a brick
		for k = 1, 9 do
			local y0 = 9.5 + (k - 1) * BR
			sbox(col, "Column", sx, X1, X1 + 0.8, y0, y0 + BR - 0.5, sz0, sz1, sideList[(k - 1) % #sideList + 1])
		end
	else
		sbox(col, "Column", sx, X1, X1 + 0.8, 9.5, 225, sz0, sz1, cSide)
		for k = 1, wrap and 0 or 8 do
			local y = 9.5 + k * BR
			deco(sbox(col, "Joint", sx, X1 + 0.8, X1 + 0.9, y - 0.3, y + 0.3, sz0, sz1, dark(cSide, 0.6)))
		end
	end
end
column(-1, 1, RED, RED)
column(1, 1, BLUE, nil, { RED, YELLOW })
column(1, -1, GREEN, nil, { YELLOW, YELLOW, YELLOW, YELLOW, YELLOW, YELLOW, YELLOW, GREEN, GREEN })
column(-1, -1, YELLOW, RED)

-- Roof: a toy brick on each tower corner (sitting on the rim, 10 tall), flag poles on cream discs, swallowtail flags
local roof = K.module("Roof")
local function topBrick(sx, sz, inner, cFace, cSide)
	local cx = inner and sx * (X0 - 0.8 + 5.3) or sx * (X1 + 0.8 - 5.3)
	twoBrick(roof, cx, 225, sz * (TZ + 0.8 - 5.3), inner and -sx or sx, sz, 10.6, 10, cFace, cSide)
end
topBrick(-1, 1, false, RED, RED); topBrick(-1, 1, true, BLUE)
topBrick(-1, -1, false, YELLOW, RED); topBrick(-1, -1, true, GREEN)
topBrick(1, 1, false, BLUE, RED); topBrick(1, 1, true, RED)
topBrick(1, -1, false, GREEN, YELLOW); topBrick(1, -1, true, RED, YELLOW)
-- a flag (13 tall, 248..261): body from the pole out along dir, then two triangular tails (the notch between them)
local function flag(px, dir, color, len)
	local tail, y0, y1 = 4, 248, 261
	local x0, x1 = px + dir * 2, px + dir * (2 + len - tail)
	K.box(roof, "Flag", math.min(x0, x1), math.max(x0, x1), y0, y1, -0.25, 0.25, color)
	local zDir = Vector3.new(-dir, 0, 0) -- a wedge's right angle at its +Z end: put it at the pole side of the tail
	for _, up in ipairs({ 1, -1 }) do
		local yv = Vector3.new(0, -up, 0)
		local pos = Vector3.new(x1 + dir * tail / 2, (y0 + y1) / 2 + up * (y1 - y0) / 4, 0)
		K.part(roof, "FlagTail", Vector3.new(0.5, (y1 - y0) / 2, tail), CFrame.fromMatrix(pos, yv:Cross(zDir), yv, zDir), color, nil, nil, "WedgePart")
	end
end
for _, sx in ipairs({ -1, 1 }) do -- a tan dowel with a cream knob, on a cream disc
	local px = sx * 76.5
	K.part(roof, "Pole", Vector3.new(264 - ROOF, 4, 4), CFrame.new(px, (ROOF + 264) / 2, 0) * K.UP, CARD, "smooth", K.Cyl)
	K.part(roof, "PoleKnob", Vector3.new(4.6, 4.6, 4.6), CFrame.new(px, 264, 0), CREAM, "smooth", K.Ball)
	K.part(roof, "PoleBase", Vector3.new(1.2, 9, 9), CFrame.new(px, ROOF + 0.6, 0) * K.UP, CREAM, "smooth", K.Cyl)
end
flag(-76.5, 1, RED, 16.5) -- one red flag on the -X tower, a red and a blue on the +X one (today's)
flag(76.5, -1, RED, 14.5)
flag(76.5, 1, BLUE, 14)

-- Bridge: card body over the arch (front and back faces at z +-18.8), a corrugated band at its foot, five windows a
-- side, a deep ledge, yellow ruler parapets with ticks and cream end tabs, cream tabs at its lower corners
local br = K.module("Bridge")
K.box(br, "Bridge", -X0, X0, 146, 191.5, -18.8, 18.8, CARD, "card")
K.box(br, "Ledge", -X0, X0, 182.5, 185, -26.8, 26.8, CARD, "smooth")
for _, sz in ipairs({ -1, 1 }) do
	deco(box(br, "Band", -X0, X0, 146, 150.5, zr(sz, 18.8, 19), EDGE, "edge"))
	deco(box(br, "Corrugated", -X0, X0, 183, 184.5, zr(sz, 26.8, 27), EDGE, "edge"))
	for i = -2, 2 do
		local cf = sz > 0 and K.front(i * 15.7, 167.5, 18.8) or K.back(i * 15.7, 167.5, -18.8)
		K.window(br, cf, 12.5, 17, CREAM, GLASS, 2.5, 0.8)
	end
	box(br, "Ruler", -X0, X0, 185, 195, zr(sz, 17, 20.3), YELLOW)
	for i = -4, 4 do
		deco(box(br, "Tick", i * 10 - 0.2, i * 10 + 0.2, 191.5, 195, zr(sz, 20.3, 20.4), INK))
	end
	for _, sx in ipairs({ -1, 1 }) do
		deco(sbox(br, "Tab", sx, 36, 44, 184.5, 195.5, zr(sz, 20.3, 23.8), CREAM))
		deco(sbox(br, "Tab", sx, 40, X0, 146.5, 155, zr(sz, 18.8, 20.8), CREAM))
		deco(K.part(br, "Diamond", Vector3.new(7.5, 7.5, 1), CFrame.new(sx * 33.5, 137, sz * 17.3) * CFrame.Angles(0, 0, math.pi / 4), CREAM))
	end
end

-- The arch: piers on the plinths, then 8 card blocks turned round the opening (each 22.5 degrees, inner face on the
-- circle, wide enough to close the gaps outside it; their outer ends hide in the towers and the bridge body), the
-- corrugated edge round the opening and down the piers on both faces (today's thin floor sheet under the arch lies
-- on the rug and barely shows: left out)
local arch = K.module("Arch")
local R, YC, D = 42, 104, 16.8
for _, sx in ipairs({ -1, 1 }) do
	sbox(arch, "Pier", sx, 42.2, X0 + 0.5, 9.5, YC, -D, D, CARD, "card")
	sbox(arch, "PierFoot", sx, 42.2, X0, 9.5, 26.5, -20.3, 20.3, CARD, "smooth")
	for _, sz in ipairs({ -1, 1 }) do deco(sbox(arch, "Edge", sx, 42.2, 43.7, 26.5, YC, zr(sz, D, D + 0.2), EDGE, "edge")) end
end
local N, L = 8, 24
local half = math.pi / N / 2 -- half a segment's angle
for i = 0, N - 1 do
	local th = (i + 0.5) * math.pi / N
	local u = Vector3.new(math.cos(th), math.sin(th), 0)
	local rot = CFrame.Angles(0, 0, th)
	local p = Vector3.new(0, YC, 0) + u * (R + L / 2)
	K.part(arch, "Arch", Vector3.new(L, 2 * (R + L) * math.tan(half), 2 * D), CFrame.new(p) * rot, CARD, "card")
	for _, sz in ipairs({ -1, 1 }) do
		local q = Vector3.new(0, YC, 0) + u * (R + 0.75)
		deco(K.part(arch, "Edge", Vector3.new(1.5, 2 * (R + 1.5) * math.tan(half), 0.2), CFrame.new(q.X, q.Y, sz * (D + 0.1)) * rot, EDGE, "edge"))
	end
end

for _, p in ipairs(K.root:GetDescendants()) do
	if p:IsA("BasePart") and (p.Name == "Band" or p.Name == "Corrugated" or p.Name == "Edge") then p.Transparency = 0.45 end
end
return K.finish()
