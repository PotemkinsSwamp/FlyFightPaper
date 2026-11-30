--!nocheck
-- Town rebuild batch 5: the tape-dispenser depot from plain parts, instead of 8 sculpted pieces with their own pictures.
-- Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewTapeDispenserDepot at PLACE, door
-- facing +Z. Sizes measured in Studio from today's depot (2026-11-30: a ray every stud on each wall, a height map from
-- above, and the vertices of today's pieces where the rays only saw their collision hulls): a red toy tape dispenser
-- on a plinth, two blue garage doors and a small door on toy-brick steps in front, four windows a side and on the
-- back, a grey serrated cutter along the front edge of its flat top, a red tab, and the cream tape roll in a cradle
-- on top. Today's roll is closed (a blue window in its hub, no hole to fly through), so it is two plain
-- cylinders, not a ring of boxes: a fat roll (r 29) and a thinner end (r 24.5) on the left.
local PLACE = CFrame.new(4600, 0.6, 6400)
K.start("NewTapeDispenserDepot", PLACE)

-- The building's own colours (only the yellow step is K.C's: its red is a bright plastic red, its blues are today's),
-- matched on screen in town against today's (same camera, scaled per channel)
local RED = Color3.fromRGB(230, 36, 28)
local CREAM = Color3.fromRGB(240, 226, 190) -- window and door frames
local WHITE = Color3.fromRGB(245, 242, 232) -- the garage doors' little window frames
local DOOR_BLUE, GLASS = Color3.fromRGB(2, 50, 162), Color3.fromRGB(2, 61, 168)
local STEP_BLUE = Color3.fromRGB(6, 76, 162) -- today's bottom step reads 15% less green than K.C.blue
local TAPE = Color3.fromRGB(230, 155, 114) -- tan sticky-tape squares on the corners
local ROLL = Color3.fromRGB(241, 218, 166) -- the tape roll (the tape-roll tower's tape)
local CUTTER = Color3.fromRGB(200, 196, 191) -- light grey
local HUB = Color3.fromRGB(1, 40, 142)

local X0, X1, Z0, Z1, TOP = -41.4, 41.4, -56.8, 44.8, 48 -- the walls
local AY, AZ = 60.5, -27.6 -- the roll's axis (along X)
local CR = 23.5 -- the cradle's arc in the side walls, round the roll's axis
local CF, CB = AZ + math.sqrt(CR ^ 2 - (AY - TOP) ^ 2), AZ - math.sqrt(CR ^ 2 - (AY - TOP) ^ 2) -- where it meets the walls' top

-- a chord of an arc filled down to `floor`: from (u1, v1) to (u2, v2), v2 > v1, as a box + a wedge high at u2.
-- `along`: "z" (in a side wall, x from a to b) or "x" (in the back wall, z from a to b)
local function chord(m, along, a, b, u1, v1, u2, v2, floor)
	local lo, hi = math.min(u1, u2), math.max(u1, u2)
	if v1 - floor > 0.05 then
		if along == "z" then K.box(m, "Wall", a, b, floor, v1, lo, hi, RED) else K.box(m, "Wall", lo, hi, floor, v1, a, b, RED) end
	end
	local turn = (along == "z") and (u2 > u1 and 0 or math.pi) or (u2 > u1 and math.pi / 2 or -math.pi / 2)
	local cf = (along == "z") and CFrame.new((a + b) / 2, (v1 + v2) / 2, (u1 + u2) / 2) or CFrame.new((u1 + u2) / 2, (v1 + v2) / 2, (a + b) / 2)
	K.part(m, "Wall", Vector3.new(b - a, v2 - v1, hi - lo), cf * CFrame.Angles(0, turn, 0), RED, nil, nil, "WedgePart")
end

-- Body: plinth, front block, the walls under the roll (two side cheeks dipping round it), the back with its cradle
local body = K.module("Body")
K.box(body, "Plinth", -42.9, 42.9, 0, 9, -58.8, Z1, RED)
K.box(body, "Plinth", -42.9, 24.6, 0, 3.6, Z1, 46.3, RED)
K.box(body, "Plinth", -42.9, -31.9, 3.6, 7.5, Z1, 46.3, RED)
K.box(body, "Walls", X0, X1, 9, TOP, CF, Z1, RED) -- the front block, flat on top
for _, sx in ipairs({ 1, -1 }) do -- a rim 1 high along each side edge of the top, either side of the cutter
	K.box(body, "Rim", math.min(sx * 36, sx * 41.4), math.max(sx * 36, sx * 41.4), TOP, TOP + 1, CF, Z1, RED)
end
K.box(body, "Walls", -36.5, 36.5, 9, TOP, CB, CF, RED) -- under the roll (its ends stand in front of this)
K.box(body, "Walls", X0, X1, 9, 42, Z0, CB, RED) -- the back, down to the cradle's floor
-- side cheeks: flat to the roll's lowest point (y 37), then the arc in 3 chords a quarter
for _, s in ipairs({ { 37.2, X1 }, { X0, -38.9 } }) do
	K.box(body, "Wall", s[1], s[2], 9, AY - CR, CB, CF, RED)
	local function pt(deg) local a = math.rad(deg); return AZ + CR * math.cos(a), AY + CR * math.sin(a) end
	local ends = math.deg(math.asin((TOP - AY) / CR)) -- about -32
	for _, q in ipairs({ { -90, -70, -50, ends }, { -90, -110, -130, -180 - ends } }) do
		for i = 1, 3 do
			local u1, v1 = pt(q[i]); local u2, v2 = pt(q[i + 1])
			chord(body, "z", s[1], s[2], u1, v1, u2, v2, AY - CR)
		end
	end
end
-- back corner posts (up to 68) and the back wall's dip between them: steep sides curving to a flat floor at y 42
for _, sx in ipairs({ 1, -1 }) do
	K.box(body, "Post", math.min(sx * 33, sx * 41.4), math.max(sx * 33, sx * 41.4), 42, 68, Z0, CB, RED)
	chord(body, "x", Z0, -50.8, sx * 18, 42, sx * 25, 44, 42)
	chord(body, "x", Z0, -50.8, sx * 25, 44, sx * 30, 49, 42)
	chord(body, "x", Z0, -50.8, sx * 30, 49, sx * 33, 58, 42)
end

-- Sticky-tape squares: on each face beside the corners, and over the plinth
local tape = K.module("Tape")
local function sq(cf, w, h) K.part(tape, "Tape", Vector3.new(w, h, 0.3), cf * CFrame.new(0, 0, 0.15), TAPE) end
for _, y in ipairs({ 36.5, 12 }) do -- front corners (the lower one only on the left: steps hide the right)
	sq(K.front(-36.9, y, Z1), 9, 9); sq(K.left(X0, y, 40.3), 9, 9)
	if y > 20 then sq(K.front(36.9, y, Z1), 9, 8); sq(K.right(X1, y, 40.3), 9, 8) end
end
for _, sx in ipairs({ 1, -1 }) do -- back corners and the sides near the back, under the cradle
	sq(K.back(sx * 36.9, 37, Z0), 9, 8)
	sq(sx > 0 and K.right(X1, 36.5, -44.7) or K.left(X0, 36.5, -44.7), 8.5, 8)
	sq(sx > 0 and K.right(42.9, 4.6, -11) or K.left(-42.9, 4.6, -11), 9, 8.8) -- over the plinth
end
sq(K.back(1.6, 4.6, -58.8), 8.5, 8.8)

-- Windows: cream frames, blue glass; four on each side and on the back
local win = K.module("Windows")
local function window(cf, w, h) -- with today's light streak across the glass, lower left to upper right
	K.window(win, cf, w, h, CREAM, GLASS, 2, 1.2)
	K.part(win, "Glint", Vector3.new(11.5, 1.8, 0.1), cf * CFrame.new(0, 0, 1.5) * CFrame.Angles(0, 0, math.pi / 4), GLASS:Lerp(Color3.new(1, 1, 1), 0.35))
end
for _, z in ipairs({ 22.2, 1.3, -19.4, -41 }) do
	window(K.right(X1, 22.75, z), 15, 14.5)
	window(K.left(X0, 22.75, z), 15, 14.5)
end
for _, x in ipairs({ 27.5, 10, -10, -27.5 }) do window(K.back(x, 22.9, Z0), 14, 14.4) end

-- Front: two blue garage doors (little white-framed windows, panel lines) and a small door on toy-brick steps
local door = K.module("Doors")
local PANE = Z1 + 1.45 -- the face of a door's blue panel
for _, d in ipairs({ { -31.9, -1.5, 3 }, { 0.6, 24.6, 2 } }) do
	local x0, x1, n = d[1], d[2], d[3]
	K.window(door, K.front((x0 + x1) / 2, 18.3, Z1), x1 - x0, 29.4, CREAM, DOOR_BLUE, 2.2, 1.2)
	local wx0, wx1 = x0 + 4, x1 - 4 -- the row of little windows near the top
	for i = 1, n do
		local w = (wx1 - wx0) / n
		K.window(door, K.front(wx0 + (i - 0.5) * w, 24.2, PANE), w, 6.4, WHITE, GLASS, 0.8, 0.4)
	end
	for _, y in ipairs({ 9.8, 14.8 }) do K.box(door, "PanelLine", x0 + 2.2, x1 - 2.2, y - 0.35, y + 0.35, PANE, PANE + 0.15, DOOR_BLUE:Lerp(Color3.new(), 0.1)) end
end
K.window(door, K.front(32.3, 20.4, Z1), 15.4, 20.4, CREAM, DOOR_BLUE, 2.2, 1.2)
K.window(door, K.front(33.5, 21, PANE), 5, 8, CREAM, GLASS, 0.9, 0.4)
K.part(door, "Knob", Vector3.new(1.3, 1.3, 1.3), CFrame.new(37, 19, PANE + 0.4), WHITE, nil, K.Ball)
-- steps: blue, yellow and red toy bricks (15 wide), each one's front row of studs showing
local function studs(y, z, color)
	for i = 1, 4 do K.part(door, "Stud", Vector3.new(1.15, 2.3, 2.3), CFrame.new(25.6 + (i - 0.5) * 3.75, y + 0.58, z) * K.UP, color, nil, K.Cyl) end
end
K.box(door, "Brick", 25.6, 40.6, 0, 3.8, Z1, 58.8, STEP_BLUE); studs(3.8, 56.4, STEP_BLUE)
K.box(door, "Brick", 25.6, 40.6, 3.8, 7.1, Z1, 53.6, K.C.yellow); studs(7.1, 51.6, K.C.yellow)
K.box(door, "Brick", 25.6, 40.6, 7.1, 10.2, Z1, 49.3, RED); studs(10.2, 47.9, RED); studs(10.2, 45.9, RED)

-- The cutter: a grey band over the top's front edge between the rims, a row of teeth hanging down the front
local cut = K.module("Cutter")
K.box(cut, "Band", -36, 36, TOP, TOP + 0.4, 31, Z1 + 0.5, CUTTER)
K.box(cut, "Lip", -36, 36, 43.6, TOP, Z1, Z1 + 0.5, CUTTER)
for i = 0, 14 do
	K.part(cut, "Tooth", Vector3.new(3.4, 3.4, 0.3), CFrame.new(-33.6 + i * 4.8, 43.6, Z1 + 0.2) * CFrame.Angles(0, 0, math.pi / 4), CUTTER)
end

-- The tab in front of the roll: a red tent (front slope up to a ridge against the roll), a tape square on its slope
local tab = K.module("Tab")
local TAB_RED = RED:Lerp(Color3.new(), 0.12) -- its lit slope read salmon at the walls' red
K.part(tab, "Tab", Vector3.new(24, 17, 10), CFrame.new(-10.5, TOP + 8.5, 9) * CFrame.Angles(0, math.pi, 0), TAB_RED, nil, nil, "WedgePart")
K.part(tab, "Tab", Vector3.new(24, 17, 4), CFrame.new(-10.5, TOP + 8.5, 2), TAB_RED, nil, nil, "WedgePart") -- its back slope, into the roll
local up = Vector3.new(0, 17, -10).Unit
local tn = Vector3.xAxis:Cross(up)
K.part(tab, "Tape", Vector3.new(8.5, 8, 0.25), CFrame.fromMatrix(Vector3.new(-18.2, TOP, 14) + up * 6 + tn * 0.12, Vector3.xAxis, up, tn), TAPE)

-- The tape roll lying in the cradle: a fat roll and a thinner left end, a blue window (with a glint) in each end's hub
local roll = K.module("TapeRoll")
local function disc(name, x0, x1, r, color)
	return K.part(roll, name, Vector3.new(x1 - x0, 2 * r, 2 * r), CFrame.new((x0 + x1) / 2, AY, AZ), color, nil, K.Cyl)
end
disc("Roll", -15, 37, 29, ROLL)
disc("Roll", -37.1, -15, 24.5, Color3.fromRGB(236, 205, 140)) -- the thin end reads a touch yellower in town
disc("Groove", -15.3, -15, 26, Color3.fromRGB(200, 175, 125)) -- the dark ring at the step between them
disc("RollEnd", -38.3, -37.1, 20.5, ROLL:Lerp(Color3.new(1, 1, 1), 0.15))
for _, e in ipairs({ { 37, 1 }, { -38.3, -1 } }) do
	local x, s = e[1], e[2]
	disc("Core", math.min(x, x + s * 0.3), math.max(x, x + s * 0.3), 9.6, ROLL:Lerp(Color3.new(1, 1, 1), 0.35))
	disc("Hub", math.min(x, x + s * 0.5), math.max(x, x + s * 0.5), 8.4, HUB)
	K.part(roll, "Glint", Vector3.new(0.1, 12.6, 2.8), CFrame.new(x + s * 0.55, AY, AZ) * CFrame.Angles(s * math.pi / 4, 0, 0), HUB:Lerp(Color3.new(1, 1, 1), 0.35))
end

-- plain Plastic, not SmoothPlastic, on the top, the tab and the roll: SmoothPlastic's shine washed the lit slopes pale
for _, m in ipairs({ body, cut, tab, roll }) do
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") and p.Material == Enum.Material.SmoothPlastic then p.Material = Enum.Material.Plastic end
	end
end

return K.finish()
