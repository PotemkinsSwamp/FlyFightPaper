--!nocheck
-- Town rebuild batch 3: the tube tower from plain parts + the shared materials, instead of 16 sculpted pieces with
-- their own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewTubeTower at
-- PLACE, door facing +Z. Sizes measured in Studio from today's tower (a ray every stud on each wall, square-on rays on a
-- corner face and level slices, 2026-11-30): an eight-sided kraft tower (sides x +-72, front z 64, back z -78, corners
-- cut 36), four floors with a window on every face (no corner windows downstairs, the door on the front), a
-- corrugated ledge with cream brackets between floors, a round toy-brick column on every corner with a foot brick,
-- a studded toy-brick rim, a flat deck and a two-colour toy brick standing on the deck at the back.
local PLACE = CFrame.new(5700, 0.6, 2900)
K.start("NewTubeTower", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel). Cream, glass and green are
-- K.C's (within 10%). Its own: the kraft reads more orange than the clock tower's (G, B 20-30% lower), and its toy
-- bricks are brighter plastic than K.C's red (30% dark), yellow (more orange here) and blue (10% too light). The
-- orange-red rim brick on the left side is today's too.
local CARD, CREAM, GLASS = Color3.fromRGB(211, 137, 80), K.C.cream, K.C.glass
local RED, BLUE, YELLOW, GREEN = Color3.fromRGB(195, 8, 6), Color3.fromRGB(6, 75, 154), Color3.fromRGB(250, 195, 16), K.C.green
local ORANGE = Color3.fromRGB(205, 40, 6)
local WHITE, GLINT = Color3.new(1, 1, 1), Color3.fromRGB(110, 165, 235)

-- The eight-sided plan: sides x = +-W, front/back z = Z0 +- H, corners cut C (both ways). Faces: outward angle,
-- centre and half-length (g = 0 is the wall); g pushes a face out (ledges, rim).
local W, H, C, Z0 = 72, 71, 36, -7
local T = math.tan(math.rad(22.5))
local R2 = math.sqrt(2)
local FACES = {}
for k = 0, 7 do
	local a = math.rad(45 * k) -- 0 front, 45 front-right corner face, 90 right ... 315 front-left corner face
	local n = Vector3.new(math.sin(a), 0, math.cos(a))
	local d = (k % 4 == 0) and H or (k % 2 == 0) and W or (W + H - C) / R2 -- distance from the axis to the face
	local half = (k % 4 == 0) and (W - C) or (k % 2 == 0) and (H - C) or C * R2 / 2
	FACES[k + 1] = { a = a, n = n, d = d, c = Vector3.new(0, 0, Z0) + n * d, half = half }
end
-- a frame on face f, s along it (left to right seen from outside), y up, g out from the wall; +Z looks out
local function onFace(f, s, y, g)
	local F = FACES[f]
	local c = F.c + F.n * (g or 0)
	return CFrame.new(c.X, y, c.Z) * CFrame.Angles(0, F.a, 0) * CFrame.new(s, 0, 0)
end
local function faceLen(f, g) return 2 * FACES[f].half + 2 * g * T end
-- corners: between face k and k+1, with the bisector b (pointing out)
local CORNERS = {}
-- today's columns stand a little off each corner: on the front or back face (3 in) or on the front corner faces
-- (4.5 in); the two at the back of the sides stand on the corner, seen from the front as today's
local ON = { { 1, 3 }, { 2, 4.5 }, { 4, 0 }, { 5, 3 }, { 5, 3 }, { 6, 0 }, { 8, 4.5 }, { 1, 3 } }
for k = 1, 8 do
	local F, G = FACES[k], FACES[k % 8 + 1]
	-- the corner point lies on both face planes
	local det = F.n.X * G.n.Z - F.n.Z * G.n.X
	local p = Vector3.new((F.d * G.n.Z - F.n.Z * G.d) / det, 0, Z0 + (F.n.X * G.d - F.d * G.n.X) / det)
	CORNERS[k] = { p = p, b = (F.n + G.n).Unit, a = F.a + math.rad(22.5), shift = (FACES[ON[k][1]].c - p).Unit * ON[k][2] }
end

-- an eight-sided slab grown g out from the walls: a cross of two boxes + a wedge in each cut corner
local function slab(m, name, y0, y1, g, color, kind)
	local Wg, Hg, e = W + g, H + g, g * (R2 - 1)
	local xv, zv, L = (W - C) + e, (H - C) + e, C + g * (2 - R2)
	K.box(m, name, -Wg, Wg, y0, y1, Z0 - zv, Z0 + zv, color, kind)
	K.box(m, name, -xv, xv, y0, y1, Z0 - Hg, Z0 + Hg, color, kind)
	for _, s in ipairs({ { 1, 1 }, { 1, -1 }, { -1, 1 }, { -1, -1 } }) do
		local sx, sz = s[1], s[2]
		local Y, Zv = Vector3.new(0, 0, sz), Vector3.new(-sx, 0, 0)
		local pos = Vector3.new(sx * (xv + L / 2), (y0 + y1) / 2, Z0 + sz * (zv + L / 2))
		K.part(m, name, Vector3.new(y1 - y0, L, L), CFrame.fromMatrix(pos, Y:Cross(Zv), Y, Zv), color, kind, nil, "WedgePart")
	end
end
-- the corrugated cut edge showing in a strip along every face of a band, half see-through over pale card (the edge
-- picture is dark-backed: solid it reads as a dark line; today's bands read lighter than the wall, review 3)
local function strips(m, g, yc, h)
	for f = 1, 8 do K.part(m, "Corrugated", Vector3.new(faceLen(f, g), h, 0.2), onFace(f, 0, yc, g + 0.1), WHITE, "edge").Transparency = 0.45 end
end
local function atCorner(k, inward, y, still)
	local c = CORNERS[k]; local p = c.p - c.b * inward + (still and Vector3.zero or c.shift)
	return CFrame.new(p.X, y, p.Z) * CFrame.Angles(0, c.a, 0)
end

-- Body: kraft walls on a low plinth, three ledges (corrugated band over cream brackets), the deck on top
local body = K.module("Body")
slab(body, "Walls", 10, 297, 0, CARD, "smooth")
slab(body, "Plinth", 0, 10, 1.5, CARD, "smooth")
local PALE = CARD:Lerp(CREAM, 0.5)
local LEDGES = { { 68, 75 }, { 141, 148 }, { 217, 224 } }
for _, l in ipairs(LEDGES) do
	slab(body, "Ledge", l[1], l[2], 2.5, PALE, "smooth") -- a pale band, the corrugation showing in its middle
	strips(body, 2.5, (l[1] + l[2]) / 2, 4)
end
slab(body, "RimBand", 291.5, 296.5, 0.1, PALE, "smooth") -- under the rim the corrugated edge sits (nearly) flush
strips(body, 0.1, 294, 5)
for k = 1, 8 do -- cream brackets under every ledge and the rim, a little proud of the band
	for _, l in ipairs(LEDGES) do K.part(body, "Bracket", Vector3.new(16, l[2] - l[1] + 11, 16), atCorner(k, 5, (l[1] - 11 + l[2]) / 2), CREAM) end
	K.part(body, "Bracket", Vector3.new(16, 16, 16), atCorner(k, 5, 289), CREAM)
	-- a cream corner tab on the deck inside the rim
	K.part(body, "DeckTab", Vector3.new(13, 0.4, 13), atCorner(k, 19, 297.3, true), CREAM)
end
-- the deck: a paler kraft border inside the rim (the rim's inner side), as today's
for f = 1, 8 do K.part(body, "DeckEdge", Vector3.new(faceLen(f, -14), 0.3, 8), onFace(f, 0, 297.15, -14), PALE, "smooth") end

-- Corner columns: round toy-brick columns on a foot brick, a faint joint every 12 studs (15% darker: today's are faint)
local COL = { YELLOW, BLUE, GREEN, GREEN, YELLOW, YELLOW, YELLOW, RED } -- front-right corner first, going round to the right
local cols = K.module("Columns")
for k = 1, 8 do
	-- the front-right side column is green on the ground floor and blue above the first ledge, as today's
	local col, low = COL[k], k == 2 and GREEN or COL[k]
	K.part(cols, "FootBrick", Vector3.new(17, 17, 17), atCorner(k, 5, 8.5), low)
	if low == col then
		K.part(cols, "Column", Vector3.new(280, 14, 14), atCorner(k, 5, 157) * K.UP, col, nil, K.Cyl)
	else
		K.part(cols, "Column", Vector3.new(53, 14, 14), atCorner(k, 5, 43.5) * K.UP, low, nil, K.Cyl)
		K.part(cols, "Column", Vector3.new(227, 14, 14), atCorner(k, 5, 183.5) * K.UP, col, nil, K.Cyl)
	end
	for y = 29, 280, 12 do
		local hidden = false
		for _, l in ipairs(LEDGES) do if y > l[1] - 12 and y < l[2] + 2 then hidden = true end end
		if not hidden then
			local c = y < 70 and low or col
			K.part(cols, "Joint", Vector3.new(0.4, 14.3, 14.3), atCorner(k, 5, y) * K.UP, c:Lerp(Color3.new(), 0.15), nil, K.Cyl).CanCollide = false
		end
	end
end

-- the front-right yellow column has a cream foot on every upper floor, just above the ledge
for _, l in ipairs(LEDGES) do K.part(cols, "ColumnFoot", Vector3.new(7, 14.4, 14.4), atCorner(1, 5, l[2] + 3.5) * K.UP, CREAM, nil, K.Cyl) end

-- Windows: cream frames with blue glass on every face of every floor; the corner faces' are narrower; downstairs
-- only the back and the two sides have one (the door is on the front)
local win = K.module("Windows")
for f = 1, 8 do
	local narrow = f % 2 == 0
	for i, y in ipairs({ 38.5, 110, 182.5, 257 }) do
		if i > 1 or f == 3 or f == 5 or f == 7 then
			local cf, w = onFace(f, 0, y, 0), narrow and 19 or 24
			K.window(win, cf, w, 40, CREAM, GLASS, 4.5, 1.5)
			-- one light streak across the pane, as today's glass shows (review 3)
			K.part(win, "Glint", Vector3.new((w - 9) * 1.41 - 1.5, 1.2, 0.1), cf * CFrame.new(0, 0, 1.85) * CFrame.Angles(0, 0, math.pi / 4), GLINT).CanCollide = false
		end
	end
end
-- cream tape squares beside the front's yellow column at the foot of each upper floor and the top of the ground floor
for _, y in ipairs({ 52.5, 81.5, 154.5, 230.5 }) do K.part(win, "Tape", Vector3.new(9, 11, 0.3), onFace(1, 21, y, 0.15), CREAM) end

-- Door: red, two raised panels, a yellow knob, in a cream frame; three toy-brick steps (blue, yellow, red)
local door = K.module("Door")
K.part(door, "DoorFrame", Vector3.new(6.5, 44, 1.8), onFace(1, -15.25, 39, 0.9), CREAM)
K.part(door, "DoorFrame", Vector3.new(6.5, 44, 1.8), onFace(1, 13.25, 39, 0.9), CREAM)
K.part(door, "DoorFrame", Vector3.new(35, 5, 1.8), onFace(1, -1, 58.5, 0.9), CREAM)
K.part(door, "Door", Vector3.new(22, 33, 0.8), onFace(1, -1, 39.5, 0.4), RED)
for _, y in ipairs({ 47.5, 31.5 }) do K.part(door, "DoorPanel", Vector3.new(15, 10, 0.4), onFace(1, -1, y, 1), RED:Lerp(Color3.new(), 0.15)) end
K.part(door, "Knob", Vector3.new(5, 5, 5), onFace(1, 6.5, 38, 2), YELLOW, nil, K.Ball)
-- the steps: a brick each with four big studs along its front, as today's
local function step(y0, y1, z0, z1, zs, d, color)
	K.box(door, "Step", -19.5, 17.5, y0, y1, z0, z1, color)
	for i = 1, 4 do K.part(door, "Stud", Vector3.new(d * 0.5, d, d), CFrame.new(-19.5 + (i - 0.5) * 37 / 4, y1 + d * 0.25, zs) * K.UP, color, nil, K.Cyl) end
end
step(0, 9, 64, 82, 78, 7, BLUE)
step(9, 17, 62, 74, 71, 6, YELLOW)
step(17, 26, 60, 67, 63.5, 5.5, RED) -- tall enough to read above the yellow studs (review 3)

-- Rim: a ring of studded toy bricks, one colour a face (the left side half orange-red, half yellow; the back's yellow
-- end is the corner brick wrapping round), on the brackets. Split faces: { colour, from, to } along the face (-0.5..0.5).
local RIM = { RED, BLUE, GREEN, GREEN, { { GREEN, -0.5, 0.28 }, { YELLOW, 0.28, 0.5 } }, YELLOW,
	{ { YELLOW, -0.5, 0 }, { ORANGE, 0, 0.5 } }, RED } -- front first, going round to the right
local rim = K.module("Rim")
local GO, GI = 3, -10
for f = 1, 8 do
	local len, gm = faceLen(f, GO), (GO + GI) / 2
	local parts = typeof(RIM[f]) == "Color3" and { { RIM[f], -0.5, 0.5 } } or RIM[f]
	for _, p in ipairs(parts) do
		K.part(rim, "RimBrick", Vector3.new((p[3] - p[2]) * len, 11, GO - GI), onFace(f, (p[2] + p[3]) / 2 * len, 302.5, gm), p[1])
	end
	local n = math.floor(faceLen(f, gm) / 10)
	for i = 1, n do
		local s = -faceLen(f, gm) / 2 + (i - 0.5) * faceLen(f, gm) / n
		if not (f == 5 and math.abs(s) < 19) then -- under the brick on the deck
			local colr = parts[1][1]
			for _, p in ipairs(parts) do if s / faceLen(f, gm) >= p[2] then colr = p[1] end end
			K.part(rim, "Stud", Vector3.new(3.2, 6.5, 6.5), onFace(f, s, 309.6, gm) * K.UP, colr, nil, K.Cyl)
		end
	end
end
-- the two-colour toy brick on the deck at the back: tall blue brick, thin yellow plate, six studs
K.box(rim, "TopBrick", -15, 16, 297, 331, -70, -42, BLUE)
K.box(rim, "TopPlate", -15, 16, 331, 336.5, -70, -42, YELLOW)
for _, x in ipairs({ -9.5, 0.5, 10.5 }) do
	for _, z in ipairs({ -63, -49 }) do K.part(rim, "Stud", Vector3.new(3, 6, 6), CFrame.new(x, 338, z) * K.UP, YELLOW, nil, K.Cyl) end
end

return K.finish()
