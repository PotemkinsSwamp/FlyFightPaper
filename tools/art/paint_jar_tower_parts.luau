--!nocheck
-- Town rebuild batch 3: the paint-jar tower from plain parts, instead of 16 sculpted pieces with their own pictures.
-- Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewPaintJarTower at PLACE, door
-- facing +Z. Sizes measured in Studio from today's tower (2026-11-30): rays toward the jars' axis every 3 degrees and
-- every stud of height (an unwrapped radius map), plus straight-on shots of each side. Three paint jars stacked
-- (yellow, blue, red), each a Roblox cylinder with a ribbed screw lid; four windows a jar (the yellow one has the door
-- instead of a front window), each a cream frame on a cream backing panel; paint drips under the lids; cream tape at
-- the jars' top and bottom edges; a red toy-brick step on a green toy plate at the door.
local PLACE = CFrame.new(3500, 0.6, 3600)
K.start("NewPaintJarTower", PLACE)

-- Colours: K.C where it fits (checked on screen in town); the jars are bright glossy paint-pot plastic, so red and
-- blue are their own (K.C's red and blue are the darker painted ones); yellow is K.C's made a little more golden
-- (green 0.9: today's jar reads warmer in town).
local YELLOW, BLUE, RED = Color3.fromRGB(234, 190, 24), Color3.fromRGB(10, 52, 190), Color3.fromRGB(203, 28, 18)
local CREAM = K.C.cream
local GLASS = Color3.fromRGB(4, 40, 88) -- today's navy panes: K.C.glass read ~30% lighter and bluer here (review; checked in town)
local GREEN = Color3.fromRGB(12, 80, 30) -- the step plate is a deep toy green (K.C.green read ~2x too bright in town)
local DOOR, KNOB = Color3.fromRGB(200, 24, 20), Color3.fromRGB(240, 200, 30)

-- The jars' axis stands 3.1 behind the origin (the door step reaches further out in front)
local AX = Vector3.new(0, 0, -3.1)
local R = 44 -- jar wall radius (windows, tape and drips sit on it)
-- a frame on the jar wall at angle deg (0 = front, 90 = +X), radius rc, height y: X along the wall, Z out of it
local function wallCF(deg, y, rc)
	local a = math.rad(deg)
	local n = Vector3.new(math.sin(a), 0, math.cos(a))
	return CFrame.fromMatrix(AX + n * rc + Vector3.new(0, y, 0), Vector3.new(math.cos(a), 0, -math.sin(a)), Vector3.yAxis, n)
end
-- a flat piece on the wall, centred s studs along the wall from angle deg, its face `out` studs proud
local function onWall(m, name, deg, s, y, w, h, out, color, r)
	r = r or R
	local t = out + 0.4 -- its back sinks into the curve so the edges touch the wall
	return K.part(m, name, Vector3.new(w, h, t), wallCF(deg + math.deg(s / r), y, r + out - t / 2), color)
end
local function ring(m, name, r, y0, y1, color)
	return K.part(m, name, Vector3.new(y1 - y0, 2 * r, 2 * r), CFrame.new(AX.X, (y0 + y1) / 2, AX.Z) * K.UP, color, nil, K.Cyl)
end

-- The jars (heights from the radius scan): a groove under the lid above, a rounded base, the wall, a shoulder and
-- neck, the lid's lower lip, then the ribbed lid (60 ribs: 30 bars through the lid, each showing at both ends)
local JARS = {
	{ "Yellow", YELLOW, 0, 4, 36, 39, 41, 42.5, 56.5, 57.5, 22 },
	{ "Blue", BLUE, 57.5, 63, 87, 92, 93.5, 95.5, 110.5, 111.5, 76 },
	{ "Red", RED, 111.5, 117.5, 142, 147, 149.5, 151.5, 169.3, 170, 130 },
}
for i, j in ipairs(JARS) do
	local m = K.module(j[1] .. "Jar")
	local col, y0, yb, ys, yn, yl, ylid, ytop, yend = j[2], j[3], j[4], j[5], j[6], j[7], j[8], j[9], j[10]
	if i == 1 then
		ring(m, "Foot", 41, 0, 1.5, col); ring(m, "Base", 42.5, 1.5, yb, col)
	else
		ring(m, "Groove", 41, y0, y0 + 1, col); ring(m, "Base", 43, y0 + 1, yb, col)
	end
	ring(m, "Wall", R, yb, ys, col)
	ring(m, "Shoulder", 43, ys, yn, col)
	ring(m, "Neck", 41.5, yn, yl, col)
	ring(m, "Lip", 44.5, yl, ylid, col)
	ring(m, "Lid", 46, ylid, ytop, col)
	if i == 3 then ring(m, "LidTop", 45.3, ytop, yend, col) else ring(m, "LidUnder", 45.5, ytop, yend, col) end
	for k = 0, 29 do
		K.part(m, "Rib", Vector3.new(93.8, ytop - ylid - 3, 1.7), CFrame.new(AX.X, (ylid + ytop) / 2, AX.Z) * CFrame.Angles(0, math.rad(k * 6 + 3), 0), col)
	end
end

-- Windows: cream frame 26 x 22 (3 strips following the curve) with four dark panes, on a cream backing panel that
-- shows beside the frame (wide on the left of the front and right windows, both sides at the back), as today's
local win = K.module("Windows")
local SIDES = { { 0, -22, 13 }, { 87, -21, 15 }, { 180, -21, 21 }, { 273, -15, 15 } } -- angle, backing left / right edge
local function window(deg, y, left, right)
	for _, wing in ipairs({ { left, -13 }, { 13, right } }) do
		local a, b = wing[1], wing[2]
		local n = math.ceil((b - a) / 10)
		for k = 1, n do
			local w = (b - a) / n
			onWall(win, "Backing", deg, a + (k - 0.5) * w, y, w + 0.3, 20, 0.7, CREAM)
		end
	end
	for k = -1, 1 do onWall(win, "Frame", deg, k * 26 / 3, y, 26 / 3 + 0.3, 22, 2, CREAM) end
	for _, s in ipairs({ -4.73, 4.73 }) do
		local g = onWall(win, "Pane", deg, s, y, 8.15, 13.6, 2.3, GLASS, R)
		g.Reflectance = 0.12
		onWall(win, "Bar", deg, s, y, 8.15, 1.3, 2.5, CREAM)
	end
	onWall(win, "Bar", deg, 0, y, 1.3, 13.6, 2.5, CREAM) -- the upright of the cream cross, as thick as the crossbar
end
for i, j in ipairs(JARS) do
	for _, w in ipairs(SIDES) do
		if not (i == 1 and w[1] == 0) then window(w[1], j[11], w[2], w[3]) end
	end
end

-- Door on the yellow jar: red, four raised panels, yellow knob, in a cream frame; red toy-brick step on a green plate
local door = K.module("Door")
local DA = 3 -- the door sits 3 degrees right of the front
onWall(door, "Door", DA, 0, 20, 17, 24.5, 0.6, DOOR)
for _, p in ipairs({ { -4, 26 }, { 4, 26 }, { -4, 14 }, { 4, 14 } }) do onWall(door, "Panel", DA, p[1], p[2], 6, 9, 0.9, DOOR) end
for _, s in ipairs({ -10.5, 10.5 }) do onWall(door, "Jamb", DA, s, 21.5, 4, 27.5, 1.6, CREAM) end
for _, s in ipairs({ -6.25, 6.25 }) do onWall(door, "Lintel", DA, s, 33.75, 12.8, 3.5, 1.6, CREAM) end
K.part(door, "Knob", Vector3.new(2.2, 2.2, 2.2), wallCF(DA + math.deg(5.2 / R), 22, R + 1.2), KNOB, nil, K.Ball)
local function stud(m, x, y0, z, d, color)
	K.part(m, "Stud", Vector3.new(d * 0.5, d, d), CFrame.new(x, y0 + d * 0.25, z) * K.UP, color, nil, K.Cyl)
end
K.box(door, "Plate", -18, 18, 0, 3, 37.5, 49.4, GREEN)
for x = -16, 16, 4 do stud(door, x, 3, 47.3, 2.4, GREEN) end
for _, x in ipairs({ -16, 16 }) do for _, z in ipairs({ 43.3, 39.4 }) do stud(door, x, 3, z, 2.4, GREEN) end end
K.brick(door, 0.5, 3.05, 41.2, 27, 3, 6.4, RED, 7, 1)

-- Paint drips hanging from the lids: a flattened blob on the lid edge, a run that thins (two cylinders, sunk so they
-- show about 8 then 6.5 wide) and a fat round drop: fat at the lid, tapering to a teardrop, as today's
local drips = K.module("Drips")
local DRIPS = { { RED, 25, 151.5, 129 }, { RED, 47, 151.5, 133 }, { BLUE, 35, 95.5, 79 }, { YELLOW, 38, 42.5, 29.5 } }
for _, d in ipairs(DRIPS) do
	local col, deg, top, low = d[1], d[2], d[3], d[4]
	local pool = K.part(drips, "Pool", Vector3.new(12, 5, 3), wallCF(deg, top - 1.5, R + 1.2), col)
	local sm = Instance.new("SpecialMesh"); sm.MeshType = Enum.MeshType.Sphere; sm.Parent = pool -- built-in shape, no file
	local mid = (top - 2 + low) / 2
	K.part(drips, "Run", Vector3.new(top - 2 - mid, 9, 9), wallCF(deg, (top - 2 + mid) / 2, R - 2.2) * K.UP, col, nil, K.Cyl)
	K.part(drips, "Run", Vector3.new(mid - low, 7, 7), wallCF(deg, (mid + low) / 2, R - 1.2) * K.UP, col, nil, K.Cyl)
	K.part(drips, "Drop", Vector3.new(8, 8, 8), wallCF(deg, low, R - 0.5), col, nil, K.Ball)
end

-- Cream tape at each jar's top and bottom edge, four spots round (two overlapping pieces, a little crooked)
local tape = K.module("Tape")
-- centre height of the first piece, the radius it lies on (wall or shoulder), +1 = bottom edge (second piece above)
local EDGES = { { 5, R, 1 }, { 38.5, 43.2, -1 }, { 60.5, 43.2, 1 }, { 90.5, 43.2, -1 }, { 114.5, 43.2, 1 }, { 146, 43.2, -1 } }
for _, e in ipairs(EDGES) do
	local y, r, up = e[1], e[2], e[3]
	for _, deg in ipairs({ -40, 55, -130, 130 }) do
		local long = deg == -40 -- the front-left pieces are long strips, as today's
		local a = onWall(tape, "Tape", deg, 0, y, long and 14 or 10, 5, 0.35, CREAM, r)
		a.CFrame *= CFrame.Angles(0, 0, math.rad(4 * up))
		local b = onWall(tape, "Tape", deg, long and 6.5 or 3.5, y + up * 1.2, long and 8 or 6.5, 4.5, 0.45, CREAM, r)
		b.CFrame *= CFrame.Angles(0, 0, math.rad(-7 * up))
	end
end

return K.finish()
