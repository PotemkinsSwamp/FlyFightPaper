--!nocheck
-- Town rebuild batch 5: the paint-palette school from plain parts + the shared kit, instead of 8 sculpted pieces with
-- their own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewPaintPaletteSchool
-- at PLACE in the same frame as today's copy from tools/art/town_measure.luau (door facing +Z). Sizes from a ray every
-- stud on each wall, a top-down height map of the roof, ray profiles of the two brushes and straight-on shots of each
-- side (2026-11-30): a two-floor box (yellow ground floor, red upper floor, the right side's ground floor teal) with
-- teal corner columns, cream corner tape, three corrugated bands, cream-framed windows, a blue door on toy-brick steps,
-- and on the wooden roof today's palette (kept: no plain part makes it) with paint blobs and two brushes in holders.
local PLACE = CFrame.new(5700, 0.6, 6400)
K.start("NewPaintPaletteSchool", PLACE)
local function plastic(p) p.Material = Enum.Material.Plastic; return p end -- up-facing tops: SmoothPlastic reads pale

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel): today's painted walls read a
-- golden yellow, a bright red, a deep teal; its glass a deep royal blue
local YELLOW, RED, TEAL = Color3.fromRGB(236, 169, 10), Color3.fromRGB(235, 38, 24), Color3.fromRGB(0, 136, 178)
local CREAM, GLASS, GLINT = Color3.fromRGB(238, 224, 175), Color3.fromRGB(0, 36, 190), Color3.fromRGB(40, 120, 215)
local DOOR, KNOB = Color3.fromRGB(10, 62, 160), Color3.fromRGB(240, 190, 30)
local SBLUE, SYELLOW, SRED = Color3.fromRGB(10, 60, 190), Color3.fromRGB(240, 176, 20), Color3.fromRGB(215, 20, 12)
local WOOD, DECK, HANDLE = Color3.fromRGB(250, 172, 88), Color3.fromRGB(180, 105, 62), Color3.fromRGB(150, 90, 50)
local FERRULE, HOLE, BAND = Color3.fromRGB(235, 235, 228), Color3.fromRGB(70, 45, 25), Color3.fromRGB(150, 100, 60)
local PAINT = { red = Color3.fromRGB(225, 15, 15), yellow = Color3.fromRGB(245, 205, 0), blue = Color3.fromRGB(0, 68, 200),
	green = Color3.fromRGB(0, 118, 38), purple = Color3.fromRGB(105, 25, 150) }

local X0, X1, Z0, Z1 = -44.4, 44.4, -46.8, 32.4 -- walls
local MID0, MID1, TOP0 = 35.5, 37.5, 68 -- the band between the floors; the roof band 68-70 (and the foot band 0-2.3)

-- The box: yellow ground floor, red upper floor; the right side's ground floor is teal; a teal column on every corner
local body = K.module("Body")
K.box(body, "Wall", X0, X1, 0, 36.5, Z0, Z1, YELLOW)
K.box(body, "Wall", X0, X1, 36.5, TOP0, Z0, Z1, RED)
K.box(body, "Wall", X1, X1 + 0.05, 2.3, MID0, Z0, Z1, TEAL)
for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do -- 6.1 wide on each face, a hair proud of the walls
	local xa, xb = sx > 0 and X1 - 6.1 or X0 - 0.05, sx > 0 and X1 + 0.05 or X0 + 6.1
	local za, zb = sz > 0 and Z1 - 6.1 or Z0 - 0.05, sz > 0 and Z1 + 0.05 or Z0 + 6.1
	K.box(body, "Column", xa, xb, 2.3, TOP0, za, zb, TEAL)
end end
-- corrugated cardboard bands at the foot and between the floors (the roof's is the deck's, below)
-- (a darker card than K.C's on their tops: today's bands read as thin dark lines from above)
K.ledge(body, X0 - 0.9, X1 + 0.9, 0, 2.3, Z0 - 0.9, Z1 + 0.9, BAND, 2.3, 1.15)
K.ledge(body, X0 - 0.9, X1 + 0.9, MID0, MID1, Z0 - 0.9, Z1 + 0.9, BAND, 2, (MID0 + MID1) / 2)

-- the four faces: u along the wall seen from outside, a frame on the wall surface at (u, y) with +Z out
local faces = {
	front = { function(u, y) return K.front(u, y, Z1) end, X0, X1 },
	back = { function(u, y) return K.back(-u, y, Z0) end, -X1, -X0 },
	right = { function(u, y) return K.right(X1, y, -u) end, -Z1, -Z0 },
	left = { function(u, y) return K.left(X0, y, u) end, Z0, Z1 },
}
local function flat(m, name, face, u0, u1, y0, y1, out, t, color) -- a flat piece t thick, its face `out` proud
	return K.part(m, name, Vector3.new(u1 - u0, y1 - y0, t), faces[face][1]((u0 + u1) / 2, (y0 + y1) / 2) * CFrame.new(0, 0, out - t / 2), color)
end

-- Cream tape: wrapped round every corner at the foot, both sides of the middle band and under the roof band; one patch
-- mid-face on each band (two on the front's middle band, beside the door; a longer one over the front's roof band)
local tape = K.module("Tape")
for name, f in pairs(faces) do
	for _, y in ipairs({ { 2.3, 8.5 }, { 30.9, 43 }, { 62.9, 68 } }) do
		flat(tape, "Tape", name, f[2] - 0.25, f[2] + 8.3, y[1], y[2], 0.25, 0.3, CREAM)
		flat(tape, "Tape", name, f[3] - 8.3, f[3] + 0.25, y[1], y[2], 0.25, 0.3, CREAM)
	end
	if name ~= "front" then
		local c = (f[2] + f[3]) / 2
		for _, y in ipairs({ { 2.3, 5.5 }, { 33, 40 }, { 63.5, 68 } }) do flat(tape, "Tape", name, c - 3.5, c + 3.5, y[1], y[2], 0.25, 0.3, CREAM) end
		flat(tape, "Tape", name, c - 3.5, c + 3.5, 0.3, 2.3, 1.25, 0.15, CREAM) -- the same tapes over the bands
		flat(tape, "Tape", name, c - 3.5, c + 3.5, MID0, MID1, 1.25, 0.15, CREAM)
		flat(tape, "Tape", name, c - 3.5, c + 3.5, TOP0, 70, 1.05, 0.15, CREAM)
	end
end
for _, x in ipairs({ -13.1, 13.3 }) do
	flat(tape, "Tape", "front", x - 3.5, x + 3.5, 32.6, 39.8, 0.25, 0.3, CREAM)
	flat(tape, "Tape", "front", x - 3.5, x + 3.5, MID0, MID1, 1.25, 0.15, CREAM)
end
flat(tape, "Tape", "front", 4.4, 14.8, 63.5, 68, 0.25, 0.3, CREAM)
flat(tape, "Tape", "front", -3.5, 10.7, 67.9, 70.1, 1.05, 0.3, CREAM) -- over the roof band
for _, p in ipairs(tape:GetChildren()) do p.Transparency = 0.3; p.CanCollide = false end -- see-through, as today's tape

-- Windows: cream frames (16.8 x 17.8 with a wider sill), blue glass with one light streak; two floors on every side
local win = K.module("Windows")
local function window(face, u, y)
	local cf = faces[face][1](u, y)
	K.part(win, "Frame", Vector3.new(16.8, 17.8, 0.6), cf * CFrame.new(0, 0, 0.3), CREAM)
	K.part(win, "Sill", Vector3.new(17.6, 3, 0.9), cf * CFrame.new(0, -7.4, 0.45), CREAM)
	K.part(win, "Pane", Vector3.new(12.2, 12.1, 0.2), cf * CFrame.new(-0.1, 0.25, 0.65), GLASS).Reflectance = 0.12
	K.part(win, "Glint", Vector3.new(2.2, 10.4, 0.1), cf * CFrame.new(-1.7, 1.85, 0.78) * CFrame.Angles(0, 0, math.rad(-45)), GLINT).CanCollide = false
end
for _, y in ipairs({ 20.8, 53.55 }) do
	for _, x in ipairs({ -25.1, 0, 25.1 }) do window("back", -x, y) end
	for _, z in ipairs({ 8.7, -24 }) do window("right", -z, y); window("left", z, y) end
end
for _, x in ipairs({ -25.2, 0.1, 25.35 }) do window("front", x, 53.55) end
for _, x in ipairs({ -26, 26 }) do window("front", x, 20.8) end

-- Door: a blue door and transom in a thick cream frame, a yellow knob; three toy-brick steps (blue, yellow, red), each
-- step's front row of studs showing
local door = K.module("Door")
K.box(door, "DoorFrame", -8.5, 8.5, 10.8, 33.4, Z1, Z1 + 1.8, CREAM)
K.box(door, "Door", -6.4, 6.4, 10.8, 24.7, Z1 + 1.8, Z1 + 1.9, DOOR)
K.box(door, "Transom", -6.4, 6.4, 27, 30.3, Z1 + 1.8, Z1 + 1.9, DOOR)
K.part(door, "Knob", Vector3.new(0.7, 3.2, 3.2), K.front(4.7, 17.7, Z1 + 2.2) * K.OUT, KNOB, nil, K.Cyl)
K.brick(door, 0, 0, 45.7, 29, 4, 4, SBLUE, 7, 1)
K.box(door, "Brick", -14.5, 14.5, 0, 4, Z1, 43.7, SBLUE)
K.brick(door, 0, 4, 41.45, 29, 4, 4.5, SYELLOW, 8, 1)
K.box(door, "Brick", -14.5, 14.5, 4, 8, Z1, 39.2, SYELLOW)
K.brick(door, 0, 8, 35.8, 25, 2.8, 6.8, SRED, 7, 2)
for _, p in ipairs(door:GetChildren()) do if p.Name == "Brick" or p.Name == "Stud" then plastic(p) end end

-- Roof: a wooden deck with a corrugated band round its edge
local roof = K.module("Roof")
K.ledge(roof, -45.1, 45.1, TOP0, 69, -47.5, 33.1, K.C.card, 2, 69)
local deck = roof:FindFirstChild("Ledge")
deck.Name = "Deck"; deck.Color = DECK; deck.Material = Enum.Material.Wood; deck.MaterialVariant = "FFP Wood"
K.box(roof, "Tape", -3, 3.5, 69, 69.12, 27.8, 33.1, CREAM) -- the front tape's end, folded onto the deck

-- Palette: today's shape kept (no plain part makes it), stripped of its pictures, plain wood. The piece also carries a
-- slab inside the top of today's walls (y 62-65), so it is pulled in 2.5% round its centre to sit inside the new walls.
local pal = K.module("Palette")
local TOWN = CFrame.new(868.8, 0.6, 448.1) * CFrame.Angles(0, -math.rad(90) + math.pi, 0)
local AZ, S = -6.89, 0.975
for _, p in (game.ServerStorage:FindFirstChild("TownOld") and game.ServerStorage.TownOld:FindFirstChild("paint-palette-school") or workspace.Arena.CityToys):GetChildren() do
	if p:IsA("MeshPart") and p.Name == "paint-palette-school/7-roof" and not p:GetAttribute("Rebuilt") then
		local q = p:Clone()
		for _, c in q:GetDescendants() do
			if c:IsA("SurfaceAppearance") or c:IsA("Decal") or c:IsA("Texture") then c:Destroy() end
		end
		q.TextureID = ""
		local cf = TOWN:Inverse() * p.CFrame
		local pos = Vector3.new(cf.X * S, cf.Y, AZ + (cf.Z - AZ) * S)
		q.Size = p.Size * (cf:VectorToObjectSpace(Vector3.new(S, 1, S)):Abs())
		q.CFrame = PLACE * (CFrame.new(pos) * cf.Rotation)
		q.Name = "Palette"; q.Color = WOOD; q.Material = Enum.Material.Wood; q.MaterialVariant = "FFP Wood"
		q.Parent = pal
	end
end
-- Paint blobs over the palette's own bumps (tilted with the palette, its top: y = 75.51 - 0.0569 z, today's frame), as
-- tall as those bumps so no wood shows through (halving them would leave 76-84% of each bump bare): round base lobes to
-- 3/4 of the top, a narrower top step fitted to where today's bump rises higher, and a near-white shine streak on each
-- blob, as today's glossy paint. Lobes fitted to today's height map: x, z, radius, top.
local TILT = math.atan(0.0569 / S)
local function onPalette(x, z, r, y0, y1, color, name, shape) -- a disc (or ball) from y0 to y1 over the palette at today's (x, z)
	local y = 75.51 + 0.0005 * x - 0.0569 * z
	local size = shape and Vector3.new(2 * r, 2 * r, 2 * r) or Vector3.new(y1 - y0, 2 * r * S, 2 * r * S)
	return plastic(K.part(pal, name, size,
		CFrame.new(x * S, y + (y0 + y1) / 2, AZ + (z - AZ) * S) * CFrame.Angles(TILT, 0, 0) * K.UP, color, nil, shape or K.Cyl))
end
local SHINE = Color3.fromRGB(248, 248, 244)
local TOPS = { yellow = 2.97, blue = 2.67, green = 3.19, red = 3.73, purple = 3.27 }
for _, b in ipairs({
	{ "yellow", -13.5, -21.5, 11.0 }, { "yellow", -14.5, -15.5, 7.5 },
	{ "blue", 13.5, -21.5, 10.0 }, { "blue", 9.5, -17.5, 7.5 }, { "blue", 15.5, -28.5, 5.5 },
	{ "green", 30.5, -5.5, 10.0 }, { "green", 22.5, -2.5, 5.5 },
	{ "red", -30.5, 2.5, 11.0 }, { "red", -29.5, 14.5, 8.0 }, { "red", -29.5, -4.5, 8.0 },
	{ "purple", 26.5, 15.5, 9.5 },
}) do onPalette(b[2], b[3], b[4], -0.5, 0.75 * TOPS[b[1]], PAINT[b[1]], "Paint") end
for _, b in ipairs({
	{ "yellow", -14.5, -18.5, 7.0 }, { "yellow", -8.5, -23.5, 2.5 },
	{ "blue", 13.5, -20.5, 7.5 }, { "blue", 7.5, -17.5, 3.5 }, { "blue", 14.5, -25.5, 4.5 },
	{ "green", 30.5, -5.5, 7.5 }, { "green", 22.5, -2.5, 3.5 }, { "green", 32.5, -4.5, 5.5 },
	{ "red", -30.5, 4.5, 8.5 }, { "red", -29.5, -1.5, 6.0 }, { "red", -30.5, 10.5, 5.5 },
	{ "purple", 26.5, 14.5, 6.0 }, { "purple", 21.5, 16.5, 3.5 }, { "purple", 30.5, 15.5, 3.5 },
}) do
	local t = TOPS[b[1]]
	onPalette(b[2], b[3], b[4], 0.75 * t - 0.05, t, PAINT[b[1]], "Paint")
end
-- one shine per blob: a thin near-white streak along the back of its biggest top lobe (balls read as dice pips)
for _, b in ipairs({ { "yellow", -14.5, -18.5, 7.0 }, { "blue", 13.5, -20.5, 7.5 }, { "green", 30.5, -5.5, 7.5 },
	{ "red", -30.5, 4.5, 8.5 }, { "purple", 26.5, 14.5, 6.0 } }) do
	local x, z, r = b[2], b[3] - 0.5 * b[4], b[4]
	local y = 75.51 + 0.0005 * x - 0.0569 * z + TOPS[b[1]] + 0.06
	plastic(K.part(pal, "Shine", Vector3.new(0.9 * r * S, 0.12, 1.3 * S), CFrame.new(x * S, y, AZ + (z - AZ) * S) * CFrame.Angles(TILT, 0, 0), SHINE)).Transparency = 0.15
end
onPalette(-6.5, 14, 7.75, -1.4, 0.12, CREAM, "ThumbHole") -- the cream circle in the thumb hole

-- Brushes: one in a cardboard holder on each back corner, leaning out; brown handle, white ferrule, a teardrop tip (a
-- ball and six shrinking discs) bending out a little more. Red on the left, blue on the right.
local brushes = K.module("Brushes")
for _, b in ipairs({ { -38.26, -37.75, -1, 0.115, 0.227, PAINT.red, -43.3, -33.3, -44, -32.2 },
	{ 38.56, -37.7, 1, 0.122, 0.175, PAINT.blue, 33.7, 43.5, -43.7, -32.3 } }) do
	local side = b[3]
	K.box(brushes, "Holder", b[7], b[8], 69, 76, b[9], b[10], K.C.card, "smooth")
	K.box(brushes, "Hole", b[7] + 1.5, b[8] - 1.5, 75.95, 76.06, b[9] + 1.5, b[10] - 1.5, HOLE)
	local ox = side < 0 and b[7] or b[8] -- tape over the outer top corner
	K.box(brushes, "Tape", ox - 0.15, ox + 0.15, 70, 76.1, b[10] - 6, b[10] + 0.15, CREAM)
	K.box(brushes, "Tape", side < 0 and ox or ox - 6, side < 0 and ox + 6 or ox, 70, 76.1, b[10], b[10] + 0.15, CREAM)
	local base = CFrame.new(b[1], 76, b[2]) * CFrame.Angles(0, 0, -side * b[4])
	K.part(brushes, "Handle", Vector3.new(12.5, 6.2, 6.2), base * CFrame.new(0, 0.25, 0) * K.UP, HANDLE, "wood", K.Cyl)
	K.part(brushes, "Ferrule", Vector3.new(7.8, 6.3, 6.3), base * CFrame.new(0, 10.4, 0) * K.UP, FERRULE, nil, K.Cyl)
	local tip = base * CFrame.new(0, 14, 0) * CFrame.Angles(-0.12, 0, -side * b[5])
	K.part(brushes, "Tip", Vector3.new(7.9, 7.9, 7.9), tip * CFrame.new(0, 3, 0), b[6], nil, K.Ball)
	for _, d in ipairs({ { 5.5, 6.3, 5.3 }, { 6.3, 7, 4.3 }, { 7, 7.7, 3.3 }, { 7.7, 8.4, 2.4 }, { 8.4, 9, 1.5 }, { 9, 9.5, 0.7 } }) do
		K.part(brushes, "Tip", Vector3.new(d[2] - d[1], d[3], d[3]), tip * CFrame.new(0, (d[1] + d[2]) / 2, 0) * K.UP, b[6], nil, K.Cyl)
	end
end

-- Plastic, not SmoothPlastic, on the small pieces with tops and curves (window sills, door frame, knob, steps, brush
-- tips): SmoothPlastic mirrors the classroom and reads pale on top (review 5)
for _, m in ipairs({ win, door, brushes }) do
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") and p.Material == Enum.Material.SmoothPlastic then p.Material = Enum.Material.Plastic end
	end
end

return K.finish()
