--!nocheck
-- Town rebuild batch 5: the pencil-case hall from plain parts + the shared kit, instead of 8 sculpted pieces with their
-- own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewPencilCaseHall at
-- PLACE, its long front facing +Z and the door on the -X end. Sizes from a ray every stud on each wall and from above
-- of today's hall (2026-11-30): a blue zipped pencil case lying on its side (x -57.7..74.8, z +-37.5, 54.5 tall, the
-- top much rounder than the bottom), yellow piping round both end panels and along the bottom edges, a yellow zipper
-- along the top with its pull out over the door end, four windows on the front and four on the back, a red arched
-- door between two windows on the -X end with a blue/yellow/red toy-brick step, and the toy on top: the zipper open at
-- the +X end with an eraser, a green pencil and two yellow pencils poking out.
local PLACE = CFrame.new(5700, 0.6, 5700)
K.start("NewPencilCaseHall", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel): the case a deeper navy than
-- the pencil-case bridge's (green 8% lower; set again after the review's switch to Plastic), the door and step red a
-- little darker than the open book hall's, its glass darker and its frames a warmer cream; K.C's yellow, blue, green.
local CASE, YELLOW, CREAM = Color3.fromRGB(3, 60, 154), K.C.yellow, Color3.fromRGB(240, 226, 178)
local GLASS, GLINT = Color3.fromRGB(0, 57, 164), Color3.fromRGB(100, 155, 230)
local RED, STEPBLUE, INK = Color3.fromRGB(215, 8, 8), K.C.blue, K.C.ink
local STITCH = Color3.fromRGB(235, 215, 90) -- the pale yellow stitching beside the zipper
-- its own: the eraser's pink and white sleeve, pencil wood (paler than the pencil-cup tower's: these are coloured
-- pencils with light peach wood, matched in a same-camera close-up), the green pencil
local PINK, SLEEVE = Color3.fromRGB(240, 150, 160), Color3.fromRGB(235, 232, 225)
local WOOD, GREEN = Color3.fromRGB(232, 196, 158), K.C.green

-- The case's section (y, z) from the end scans: flat bottom, bottom edges rounded r 10, top edges r 24; the long walls
-- at z +-37.5 (today's median wall; its window frames reach +-38.6)
local CY0, CY1, CZ0, CZ1, RB, RT = 0, 54.5, -37.5, 37.5, 10, 24
local case = K.module("Case")
-- Today's case is a soft pillow: over the last LP studs at each end every face leans in (and the top down) by TAPER,
-- so the piped ends are DT smaller all round than the body (batch 5 review: a straight loaf read as a tram car)
local LP, TAPER = 18, math.rad(8)
local DT = LP * math.tan(TAPER) -- 2.5
-- one rounded slab across x0..x1, `i` in from the case's section (negative = out), `d` in from the sides and top (the
-- ends); `top` lowers its middle top box (the open zipper: the two top edges' curves then meet in a trough at y 50.3)
local function slab(name, x0, x1, i, c, top, d)
	d = d or 0
	local y0, y1, z0, z1 = CY0 + i, CY1 - i - d, CZ0 + i + d, CZ1 - i - d
	local rb, rt = math.max(RB - i, 2), math.max(RT - i, 2)
	K.box(case, name, x0, x1, y0 + rb, y1 - rt, z0, z1, c)
	K.box(case, name, x0, x1, y0, y1 - rt, z0 + rb, z1 - rb, c)
	K.box(case, name, x0, x1, y1 - rt, top or y1, z0 + rt, z1 - rt, c)
	for _, k in ipairs({ { y0 + rb, z0 + rb, rb }, { y0 + rb, z1 - rb, rb }, { y1 - rt, z0 + rt, rt }, { y1 - rt, z1 - rt, rt } }) do
		K.part(case, name, Vector3.new(x1 - x0, 2 * k[3], 2 * k[3]), CFrame.new((x0 + x1) / 2, k[1], k[2]), c, nil, K.Cyl)
	end
end
-- a part from centre point a to centre point b, its X axis along a->b
local function along(m, name, a, b, sy, sz, c, shape)
	return K.part(m, name, Vector3.new((b - a).Magnitude, sy, sz), CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0), c, nil, shape)
end
local XD, XE = -57.7, 74.8 -- the door end's face and the far end's face
local XO = 40 -- the zipper is open from here to the far end
local J0, J1 = XD + 3.5 + LP, XE - 3.5 - LP -- where the body starts to pinch in towards each end
-- how far in the case has pinched at x (0 in the middle, DT at the end panels)
local function pinch(x) return DT * math.clamp(math.max(J0 - x, x - J1) / LP, 0, 1) end
slab("Body", J0, XO, 0, CASE)
slab("Body", XO, J1, 0, CASE, 48.5)
-- an end piece from the joint x0 to the end panel x1: side walls, top box and the four edge cylinders lean in along
-- their length; it starts 1 stud inside the middle piece so no seam shows
local function taper(x0, x1, top)
	local dir = x1 > x0 and 1 or -1
	local xs = x0 - dir
	local P = function(x, y, z) return Vector3.new(x, y, z) end
	local f = function(x) return DT * (x - x0) * dir / LP end -- pinch at x along this piece
	local ty = top or CY1
	local th = ty - CY1 + RT -- the top box's height
	K.box(case, "Body", math.min(xs, x1), math.max(xs, x1), CY0, CY1 - RT, CZ0 + RB + DT, CZ1 - RB - DT, CASE)
	along(case, "Body", P(xs, ty - f(xs) - th / 2, 0), P(x1, ty - f(x1) - th / 2, 0), th, 2 * (CZ1 - RT - DT), CASE)
	for _, sd in ipairs({ -1, 1 }) do
		along(case, "Body", P(xs, (CY0 + RB + CY1 - RT) / 2, sd * (CZ1 - 6 - f(xs))), P(x1, (CY0 + RB + CY1 - RT) / 2, sd * (CZ1 - 6 - f(x1))), CY1 - RT - CY0 - RB, 12, CASE)
		-- the top edges stop 3.2 short: their tilted end discs lean out that far, and must stay inside the piping ring
		local xe = x1 - dir * 3.2
		along(case, "Body", P(xs, CY1 - RT - f(xs), sd * (CZ1 - RT - f(xs))), P(xe, CY1 - RT - f(xe), sd * (CZ1 - RT - f(xe))), 2 * RT, 2 * RT, CASE, K.Cyl)
		along(case, "Body", P(xs, CY0 + RB, sd * (CZ1 - RB - f(xs))), P(x1, CY0 + RB, sd * (CZ1 - RB - f(x1))), 2 * RB, 2 * RB, CASE, K.Cyl)
	end
end
taper(J0, XD + 3.5)
taper(J1, XE - 3.5, 48.5)
for _, e in ipairs({ { XD + 1.5, XD + 3.5, XD, XD + 1.5 }, { XE - 3.5, XE - 1.5, XE - 1.5, XE } }) do
	slab("Piping", e[1], e[2], -0.7, YELLOW, nil, DT) -- the piping round each end panel stands a little proud
	slab("EndPanel", e[3], e[4], 2, CASE, nil, DT)
end
-- piping along both bottom edges (on the bottom corners' curve, 40 degrees down), pinching in with the ends
for _, sd in ipairs({ -1, 1 }) do
	local a = math.rad(40)
	local pt = function(x) return Vector3.new(x, RB - RB * math.sin(a), sd * (CZ1 - RB + RB * math.cos(a) - pinch(x))) end
	along(case, "Piping", pt(XD + 3.5), pt(J0 + 0.5), 3, 3, YELLOW, K.Cyl)
	along(case, "Piping", pt(J0 - 0.5), pt(J1 + 0.5), 3, 3, YELLOW, K.Cyl)
	along(case, "Piping", pt(J1 - 0.5), pt(XE - 3.5), 3, 3, YELLOW, K.Cyl)
end

-- Windows: cream frames 3.3 thick standing 1.5 out (as today's), blue glass with one light glint across, as today's
-- painted ones
local win = K.module("Windows")
local function window(cf, w, h, border)
	local proud = 1.5
	K.window(win, cf, w, h, CREAM, GLASS, border, proud)
	local gw, gh = w - 2 * border, h - 2 * border
	local a = math.atan2(gh, gw)
	local half = 0.95 * math.min((gw / 2 - 1.5 * math.sin(a)) / math.cos(a), (gh / 2 - 1.5 * math.cos(a)) / math.sin(a))
	K.part(win, "Glint", Vector3.new(2 * half, 3, 0.2), cf * CFrame.new(0, 0, proud + 0.3) * CFrame.Angles(0, 0, a), GLINT)
end
for _, x in ipairs({ -31.2, -5.7, 21.3, 46.8 }) do window(K.front(x, 28.5, CZ1 - 0.4), 19.5, 17.5, 3.3) end
for _, x in ipairs({ -29.8, -4.3, 22.7, 48.2 }) do window(K.back(x, 28.5, CZ0 + 0.4), 19.5, 17.5, 3.3) end
for _, z in ipairs({ -20, 20 }) do window(K.left(XD, 27.5, z), 15, 15, 2.8) end

-- Door on the -X end: red, arched, in a cream frame, yellow ball knob
local door = K.module("Door")
K.part(door, "DoorFrame", Vector3.new(20, 15, 1), K.left(XD, 19.5, 0) * CFrame.new(0, 0, 0.5), CREAM)
K.part(door, "DoorArchFrame", Vector3.new(1, 20, 20), K.left(XD, 27, 0) * CFrame.new(0, 0, 0.5) * K.OUT, CREAM, nil, K.Cyl)
K.part(door, "Door", Vector3.new(14, 15, 1.3), K.left(XD, 19.5, 0) * CFrame.new(0, 0, 0.65), RED)
K.part(door, "DoorArch", Vector3.new(1.3, 14, 14), K.left(XD, 27, 0) * CFrame.new(0, 0, 0.65) * K.OUT, RED, nil, K.Cyl)
K.part(door, "Knob", Vector3.new(2.6, 2.6, 2.6), K.left(XD, 21, 4.5) * CFrame.new(0, 0, 1.6), YELLOW, nil, K.Ball)
-- the toy-brick step: a blue brick, a yellow plate on its back part, a red brick on top of that, each one's front row
-- of studs showing
K.brick(door, (-74.7 + XD + 1.5) / 2, 0, 0, XD + 1.5 + 74.7, 6, 27, STEPBLUE, 3, 4)
K.brick(door, (-69.5 + XD + 1.5) / 2, 6, 0, XD + 1.5 + 69.5, 4, 25, YELLOW, 2, 4)
K.brick(door, (-64 + XD + 1.5) / 2, 10, 0, XD + 1.5 + 64, 5, 21, RED, 1, 4)

-- Zipper along the top: a broad yellow tape, closed from the door end to XO, with two staggered rows of chunky teeth
-- 10% darker that zip together in the middle (review), and a thin line of stitching either side; all of it follows
-- the top down where the case pinches in at the door end
local zip = K.module("Zipper")
local ZW = 9 -- half the tape's width
local TEETH = Color3.fromRGB(204, 188, 22) -- K.C.yellow 10% darker
local P = function(x, dy, z) return Vector3.new(x, CY1 - pinch(x) + dy, z) end
along(zip, "ZipTape", P(XD + 1, 0.2, 0), P(J0, 0.2, 0), 1.4, 2 * ZW, YELLOW)
K.box(zip, "ZipTape", J0 - 0.5, XO - 1, CY1 - 0.5, CY1 + 0.9, -ZW, ZW, YELLOW)
for _, row in ipairs({ { -1, 0 }, { 1, 1.25 } }) do
	for x = XD + 2.5 + row[2], XO - 2, 2.5 do
		along(zip, "Tooth", P(x - 0.9, 1.55, row[1] * 2.8), P(x + 0.9, 1.55, row[1] * 2.8), 1.3, 6.5, TEETH)
	end
end
for _, sd in ipairs({ -1, 1 }) do
	along(zip, "Stitch", P(XD + 3.5, -0.15, sd * (ZW + 2.5 - DT)), P(J0, -0.15, sd * (ZW + 2.5)), 0.5, 0.3, STITCH)
	K.box(zip, "Stitch", J0, XO, CY1 - 0.4, CY1 + 0.1, sd * (ZW + 2.5) - 0.15, sd * (ZW + 2.5) + 0.15, STITCH)
end
-- the slider over the door end's top edge and its pull, a round ring sticking out over the door (the hole is a disc
-- of the case's blue, which is what shows through it from the street)
K.part(zip, "Slider", Vector3.new(9, 4, 9), CFrame.new(-59.5, 52 - DT, -1) * CFrame.Angles(0, 0, math.rad(30)), YELLOW)
local pull = CFrame.new(-66.5, 48.5 - DT, -1) * CFrame.Angles(0, 0, math.rad(20)) * K.UP
K.part(zip, "Pull", Vector3.new(1.8, 11, 11), pull, YELLOW, nil, K.Cyl)
K.part(zip, "PullHole", Vector3.new(1.9, 4.5, 4.5), pull, CASE, nil, K.Cyl)

-- The toy on top: the zipper open at the +X end (a trough with a dark inside, edged by the two tapes), with an eraser
-- and three coloured pencils poking out, leaning as today's
local toy = K.module("Topper")
K.box(toy, "Inside", XO, J1, 48, 52.5, -10, 10, INK)
along(toy, "Inside", P(J1 - 1, -4.25, 0), P(XE - 3.5, -4.25, 0), 4.5, 20, INK) -- leaning down with the far end's top
for _, sd in ipairs({ -1, 1 }) do
	local edge = { P(XO - 3, 0.5, sd * 7.5), P(XO + 4, 0.5, sd * 11), P(J1, 0.5, sd * 11), P(XE - 2, 0.5, sd * (11 - DT)) }
	for i = 1, #edge - 1 do
		local dirv = (edge[i + 1] - edge[i]).Unit
		along(toy, "ZipTape", edge[i] - dirv, edge[i + 1] + dirv, 1.6, 2.6, YELLOW)
	end
end
-- eraser: white sleeve, pink top, leaning a little towards the door end
local er = CFrame.new(48.5, 47, 4.5) * CFrame.Angles(0, 0, math.rad(10))
K.part(toy, "Sleeve", Vector3.new(10, 13, 7.5), er * CFrame.new(0, 6.5, 0), SLEEVE)
K.part(toy, "Eraser", Vector3.new(9.6, 6.5, 7.2), er * CFrame.new(0, 16.25, 0), PINK)
-- pencils: hexagon bodies (3 boxes 60 degrees apart, 7.4 across), the kit's point (a big coloured lead in the
-- pencil's own colour, a third of the point) with the paint running up each face in a point, as today's;
-- bottom (x, z), lean towards +X, lean towards -Z (degrees)
local A, R, CONE = 3.7, 7.4 / math.sqrt(3), 9
-- ponytail: the kit's flat-triangle maker is local to K.pencilTip, so the paint points use this copy (pencil cup tower)
local function tri(cf, a, b, c, col)
	local ab, ac, bc = b - a, c - a, c - b
	if ab:Dot(ab) > ac:Dot(ac) and ab:Dot(ab) > bc:Dot(bc) then a, c = c, a elseif ac:Dot(ac) > bc:Dot(bc) then a, b = b, a end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local h = math.abs(ab:Dot(up))
	K.part(toy, "Paint", Vector3.new(0.2, h, math.abs(ab:Dot(back))), cf * CFrame.fromMatrix((a + b) / 2, right, up, back), col, nil, nil, "WedgePart")
	K.part(toy, "Paint", Vector3.new(0.2, h, math.abs(ac:Dot(back))), cf * CFrame.fromMatrix((a + c) / 2, -right, up, -back), col, nil, nil, "WedgePart")
end
for _, p in ipairs({ { 54.3, -1.5, 8, GREEN }, { 62.6, -0.5, 15, YELLOW }, { 61.2, -7.5, 18, YELLOW, 18 } }) do
	local lean = math.rad(p[3])
	local cf = CFrame.new(p[1], 46, p[2]) * CFrame.Angles(math.rad(-(p[5] or 0)), 0, -lean)
	local L = (69 - 46) / math.cos(lean) - CONE - (p[4] == GREEN and 0 or 1)
	for k = 0, 2 do K.part(toy, "Pencil", Vector3.new(2 * A, L, R), cf * CFrame.new(0, L / 2, 0) * CFrame.Angles(0, k * math.pi / 3, 0), p[4]) end
	local base = cf * CFrame.new(0, L, 0)
	K.pencilTip(toy, base, R, CONE, WOOD, p[4], CONE * 0.33)
	local apex = Vector3.new(0, CONE, 0)
	for i = 0, 5 do -- same corners as the kit's point (corners at +-Z)
		local a0, a1 = math.pi / 2 + i * math.pi / 3, math.pi / 2 + (i + 1) * math.pi / 3
		local c0, c1 = Vector3.new(R * math.cos(a0), 0, R * math.sin(a0)), Vector3.new(R * math.cos(a1), 0, R * math.sin(a1))
		local mid = (c0 + c1) / 2
		local n = (c1 - c0):Cross(apex - c0).Unit
		if n:Dot(mid) < 0 then n = -n end
		local o = n * 0.12 -- just proud of the wood face
		tri(base, c0 + o, c1 + o, mid + (apex - mid) / 3 + o, p[4])
	end
end

-- Plastic, not SmoothPlastic, on the case, zipper and toys (review: big curved and up-facing faces shone like
-- balloons close up)
for _, m in ipairs({ case, zip, toy }) do
	for _, q in ipairs(m:GetDescendants()) do
		if q:IsA("BasePart") and q.Material == Enum.Material.SmoothPlastic then q.Material = Enum.Material.Plastic end
	end
end

return K.finish()
