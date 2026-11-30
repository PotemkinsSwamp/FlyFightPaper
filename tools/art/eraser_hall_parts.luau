--!nocheck
-- Town rebuild batch 5: the eraser hall from plain parts + the shared kit, instead of 8 sculpted pieces with their own
-- pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewEraserHall at PLACE,
-- door facing +Z. Sizes from a ray every stud on each wall and from above of today's hall (2026-11-30): a two-colour
-- eraser (blue below, pink above) with soft rounded edges and cream torn-tape patches on all eight corners, four-pane
-- windows (two on the front, three on each other side), a porch of two yellow pencil columns on cream plinths under a
-- cream beam, a blue double door and blue/yellow/red steps, and the toy on top: a pencil-shaving dome on a cream disc
-- with two red wavy lines round it and a ring of red dots round its wooden knob. The dome is a plain ball sunk into
-- the roof: a sphere cap fits today's outline within about a stud (today's topper is one shape with the pink top, the
-- corner tapes and the dome, so it could not be kept for the dome alone).
local PLACE = CFrame.new(3500, 0.6, 7100)
K.start("NewEraserHall", PLACE)

-- Colours sampled on screen at the compare spot, then matched in town (same camera, today's vs new, scaled per
-- channel, two steps): today's pink is a soft rose, its blue a mid blue, its cream whiter than the frames of other
-- halls; the dome's wood is pale (the wood picture darkens it, so its colour is lighter than it reads)
local PINK, BLUE = Color3.fromRGB(226, 91, 119), Color3.fromRGB(4, 86, 174)
local CREAM, TAPE = Color3.fromRGB(228, 199, 172), Color3.fromRGB(230, 200, 172)
local GLASS, GLINT = Color3.fromRGB(0, 85, 182), Color3.fromRGB(80, 168, 220)
local DOOR, PANEL = Color3.fromRGB(2, 60, 144), Color3.fromRGB(2, 48, 120)
local RED, YELLOW, RING = Color3.fromRGB(206, 16, 24), Color3.fromRGB(229, 163, 6), Color3.fromRGB(7, 95, 164)
local WOOD, DOME, LINE = Color3.fromRGB(235, 185, 100), Color3.fromRGB(245, 175, 113), Color3.fromRGB(225, 30, 25)
local GROOVE = Color3.fromRGB(225, 161, 104) -- the faint lines between the dome's shavings (8% darker than the dome)

-- THE ERASER: x +-47.2, z -54..29.9, 57 tall, edges rounded r 2.5 (the top edges and the four upright ones); blue up to
-- y 24, pink above
local X, Z0, Z1, TOP, SPLIT, R = 47.2, -54, 29.9, 57, 24, 2.5
local body = K.module("Body")
local function slab(y0, y1, roundTop, c)
	local yb = roundTop and y1 - R or y1
	K.box(body, "Eraser", -X, X, y0, yb, Z0 + R, Z1 - R, c)
	K.box(body, "Eraser", -X + R, X - R, y0, yb, Z0, Z1, c)
	K.box(body, "Eraser", -X + R, X - R, y0, y1, Z0 + R, Z1 - R, c)
	for _, sx in ipairs({ -1, 1 }) do for _, z in ipairs({ Z0 + R, Z1 - R }) do
		K.part(body, "Eraser", Vector3.new(yb - y0, 2 * R, 2 * R), CFrame.new(sx * (X - R), (y0 + yb) / 2, z) * K.UP, c, nil, K.Cyl)
		if roundTop then K.part(body, "Eraser", Vector3.new(2 * R, 2 * R, 2 * R), CFrame.new(sx * (X - R), yb, z), c, nil, K.Ball) end
	end end
	if roundTop then
		for _, z in ipairs({ Z0 + R, Z1 - R }) do
			K.part(body, "Eraser", Vector3.new(2 * (X - R), 2 * R, 2 * R), CFrame.new(0, yb, z), c, nil, K.Cyl)
		end
		for _, sx in ipairs({ -1, 1 }) do
			K.part(body, "Eraser", Vector3.new(Z1 - Z0 - 2 * R, 2 * R, 2 * R), CFrame.new(sx * (X - R), yb, (Z0 + Z1) / 2) * K.OUT, c, nil, K.Cyl)
		end
	end
end
slab(0, SPLIT, false, BLUE)
slab(SPLIT, TOP, true, PINK)

-- cream torn-tape patches wrapping all eight corners, 10.5 on each face and 0.3 proud, round over the eraser's rounded
-- edges (today's torn edges are painted: here they are straight)
local tape = K.module("Tape")
local S, T = 10.5, 0.3
for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do for _, top in ipairs({ true, false }) do
	local xo, zo = sx * X, sz > 0 and Z1 or Z0
	-- corner frame: u along -sx (into the eraser), w along -sz, v down from the corner's top or up from the ground
	local function box(u0, u1, v0, v1, w0, w1)
		local xa, xb = xo + sx * u0, xo + sx * u1
		local za, zb = zo + sz * w0, zo + sz * w1
		local ya, yb = top and TOP + v0 or -v0, top and TOP + v1 or -v1
		K.box(tape, "Tape", math.min(xa, xb), math.max(xa, xb), math.min(ya, yb), math.max(ya, yb), math.min(za, zb), math.max(za, zb), TAPE)
	end
	local vEnd = top and -R or 0 -- the bottom corners are square at the ground
	box(0, T, -S, vEnd, -S, -R)
	box(-S, -R, -S, vEnd, 0, T)
	local ex, ez = xo - sx * R, zo - sz * R
	local yA, yB = top and TOP - S or 0, top and TOP - R or S
	K.part(tape, "Tape", Vector3.new(yB - yA, 2 * (R + T), 2 * (R + T)), CFrame.new(ex, (yA + yB) / 2, ez) * K.UP, TAPE, nil, K.Cyl)
	if top then
		box(-S, -R, 0, T, -S, -R)
		local ey = TOP - R
		K.part(tape, "Tape", Vector3.new(S - R, 2 * (R + T), 2 * (R + T)), CFrame.new(xo - sx * (S + R) / 2, ey, ez), TAPE, nil, K.Cyl)
		K.part(tape, "Tape", Vector3.new(S - R, 2 * (R + T), 2 * (R + T)), CFrame.new(ex, ey, zo - sz * (S + R) / 2) * K.OUT, TAPE, nil, K.Cyl)
		K.part(tape, "Tape", Vector3.new(2 * (R + T), 2 * (R + T), 2 * (R + T)), CFrame.new(ex, ey, ez), TAPE, nil, K.Ball)
	end
end end end

-- WINDOWS: cream frames 2.3 thick standing 1 out, a cream cross, blue glass with one light glint across, as today's
-- painted ones; 17 wide, 22 tall, y 17..39
local win = K.module("Windows")
local function window(cf)
	local w, h, border, proud = 17, 22, 2.3, 1
	K.window(win, cf, w, h, CREAM, GLASS, border, proud)
	K.part(win, "Bar", Vector3.new(w - 2 * border, 1.2, 0.3), cf * CFrame.new(0, 0, proud + 0.3), CREAM)
	K.part(win, "Bar", Vector3.new(1.2, h - 2 * border, 0.3), cf * CFrame.new(0, 0, proud + 0.3), CREAM)
	local gw, gh = w - 2 * border, h - 2 * border
	local a = math.atan2(gh, gw)
	-- two thin glints along the diagonal, one through the upper-left pane, one through the lower-right, as today's
	for _, q in ipairs({ { -gw / 4, gh / 4 }, { gw / 4, -gh / 4 } }) do
		K.part(win, "Glint", Vector3.new(0.7 * math.min(gw, gh) / math.sin(a) / 2, 1.3, 0.2), cf * CFrame.new(q[1], q[2], proud + 0.22) * CFrame.Angles(0, 0, a), GLINT)
	end
end
for _, x in ipairs({ -30.5, 30.5 }) do window(K.front(x, 28, Z1)) end
for _, z in ipairs({ -37, -13.5, 11.5 }) do window(K.left(-X, 28, z)); window(K.right(X, 28, z)) end
for _, x in ipairs({ -25.75, 0, 25.75 }) do window(K.back(x, 28, Z0)) end

-- DOOR: a blue double door with four sunk panels and two yellow knobs in a thick cream frame
local door = K.module("Door")
K.box(door, "DoorFrame", -10.5, 10.5, 13.5, 37.5, Z1, Z1 + 1, CREAM)
K.box(door, "Door", -7.5, 7.5, 13.5, 34.5, Z1 + 1, Z1 + 1.2, DOOR)
K.box(door, "DoorSplit", -0.2, 0.2, 13.5, 34.5, Z1 + 1.2, Z1 + 1.3, PANEL)
for _, sx in ipairs({ -1, 1 }) do
	for _, y in ipairs({ { 16, 21 }, { 24.5, 32.5 } }) do
		K.box(door, "DoorPanel", sx > 0 and 1.3 or -6.2, sx > 0 and 6.2 or -1.3, y[1], y[2], Z1 + 1.2, Z1 + 1.35, PANEL)
	end
	K.box(door, "Knob", sx * 1.4 - 0.6, sx * 1.4 + 0.6, 21.8, 23.6, Z1 + 1.2, Z1 + 1.9, YELLOW)
end

-- PORCH: cream plinths either side of the steps, blue/yellow/red steps (plain slabs, no studs: as today's), a cream
-- beam with a slab on top, and two yellow pencil columns: a blue six-sided foot, the yellow shaft, the sharpened wood
-- point running up into a round cream capital (its tip hidden in the beam), the paint ending in points on the wood
local porch = K.module("Porch")
for _, sx in ipairs({ -1, 1 }) do
	K.box(porch, "Plinth", sx > 0 and 11.7 or -20.2, sx > 0 and 20.2 or -11.7, 0, 14.5, Z1, 43.9, CREAM)
end
K.box(porch, "Step", -18.7, 18.7, 0, 5, Z1, 54.9, BLUE)
K.box(porch, "Step", -15.2, 15.2, 5, 9.2, Z1, 49.9, YELLOW)
K.box(porch, "Step", -11.7, 11.7, 9.2, 13.5, Z1, 44.9, RED)
K.box(porch, "Beam", -19.5, 19.5, 42, 45.3, Z1, 42.9, CREAM)
K.box(porch, "BeamTop", -20.2, 20.2, 45.3, 46.4, Z1, 43.5, CREAM)

-- ponytail: the kit's flat-triangle maker is local to K.pencilTip (whose lead would be hidden here), so the wood
-- point and the paint points use this copy (pencil-case hall)
local function tri(cf, a, b, c, col, name)
	local ab, ac, bc = b - a, c - a, c - b
	if ab:Dot(ab) > ac:Dot(ac) and ab:Dot(ab) > bc:Dot(bc) then a, c = c, a elseif ac:Dot(ac) > bc:Dot(bc) then a, b = b, a end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local h = math.abs(ab:Dot(up))
	K.part(porch, name, Vector3.new(0.2, h, math.abs(ab:Dot(back))), cf * CFrame.fromMatrix((a + b) / 2, right, up, back), col, nil, nil, "WedgePart")
	K.part(porch, name, Vector3.new(0.2, h, math.abs(ac:Dot(back))), cf * CFrame.fromMatrix((a + c) / 2, -right, up, -back), col, nil, nil, "WedgePart")
end
local function hex(cf, A, len, col, name) -- a six-sided prism standing on cf (3 boxes 60 degrees apart, corners at +-Z)
	for k = 0, 2 do K.part(porch, name, Vector3.new(2 * A, len, 2 * A / math.sqrt(3)), cf * CFrame.new(0, len / 2, 0) * CFrame.Angles(0, k * math.pi / 3, 0), col) end
end
local PA = 3.1 -- the shaft's half width across the flats
local PR, CONE, PY = 2 * PA / math.sqrt(3), 12.7, 33.5 -- corner radius, the point's full height, where it starts
for _, x in ipairs({ -15.5, 15.5 }) do
	local foot = CFrame.new(x, 14.5, 37)
	hex(foot, 3.4, 2.5, RING, "PencilFoot")
	hex(foot, PA, PY - 14.5, YELLOW, "Pencil")
	local base, apex = CFrame.new(x, PY, 37), Vector3.new(0, CONE, 0)
	for i = 0, 5 do
		local a0, a1 = math.pi / 2 + i * math.pi / 3, math.pi / 2 + (i + 1) * math.pi / 3
		local c0, c1 = Vector3.new(PR * math.cos(a0), 0, PR * math.sin(a0)), Vector3.new(PR * math.cos(a1), 0, PR * math.sin(a1))
		tri(base, c0, c1, apex, WOOD, "Point")
		local mid = (c0 + c1) / 2
		local n = (c1 - c0):Cross(apex - c0).Unit
		if n:Dot(mid) < 0 then n = -n end
		local o = n * 0.12 -- just proud of the wood face
		tri(base, c0 + o, c1 + o, mid + (apex - mid) * 0.22 + o, YELLOW, "Paint")
	end
	K.part(porch, "Capital", Vector3.new(2, 7.6, 7.6), CFrame.new(x, 41, 37) * K.UP, CREAM, nil, K.Cyl)
end

-- THE TOY ON TOP: a cream disc, the dome (a ball centred inside the hall so only its cap shows: base radius 24.5 at
-- y 61.5, top 77.9, as today's), a wooden knob, two red wavy lines (12 waves a fifth of the way up, 11 half way up), darker
-- grooves between the shavings and a ring of nine red dots round the knob, all laid on the ball's surface
local top = K.module("Topper")
local DC = Vector3.new(-0.8, 51.4, -8.5) -- the ball's centre
local DR = 26.5
K.part(top, "Disc", Vector3.new(2, 53.6, 53.6), CFrame.new(DC.X, TOP + 1, DC.Z) * K.UP, CREAM, nil, K.Cyl)
K.part(top, "Dome", Vector3.new(2 * DR, 2 * DR, 2 * DR), CFrame.new(DC), DOME, "wood", K.Ball)
K.part(top, "Knob", Vector3.new(3.4, 8, 8), CFrame.new(DC.X, 78.3, DC.Z) * K.UP, DOME, "wood", K.Cyl)
local function onDome(y, a) -- the point on the ball's surface at height y, angle a round the vertical axis, 0.15 out
	local r = math.sqrt(DR * DR - (y - DC.Y) ^ 2)
	local p = Vector3.new(DC.X + r * math.cos(a), y, DC.Z + r * math.sin(a))
	return p + (p - DC).Unit * 0.15
end
local function wave(y0, amp, waves, steps)
	local n = waves * steps
	for i = 0, n - 1 do
		local a0, a1 = i / n * 2 * math.pi, (i + 1) / n * 2 * math.pi
		local p0, p1 = onDome(y0 + amp * math.sin(a0 * waves), a0), onDome(y0 + amp * math.sin(a1 * waves), a1)
		local mid = (p0 + p1) / 2
		local t, nrm = (p1 - p0).Unit, (mid - DC).Unit
		local up = nrm - t * nrm:Dot(t)
		K.part(top, "RedLine", Vector3.new((p1 - p0).Magnitude + 0.5, 0.5, 1.2), CFrame.fromMatrix(mid, t, up.Unit), LINE)
	end
end
-- the shavings: a darker groove up from every wave's crest (lower tier to the upper wave, upper tier to the knob)
local function grooves(waves, y0, y1)
	for k = 0, waves - 1 do
		local a = (math.pi / 2 + 2 * math.pi * k) / waves
		local p0, p1 = onDome(y0, a), onDome(y1, a)
		local t = (p1 - p0).Unit
		local nrm = ((p0 + p1) / 2 - DC).Unit
		K.part(top, "Groove", Vector3.new((p1 - p0).Magnitude, 0.8, 0.6), CFrame.fromMatrix((p0 + p1) / 2, t, (nrm - t * nrm:Dot(t)).Unit), GROOVE)
	end
end
wave(62.6, 1.1, 12, 6) -- a fifth of the way up, as today's
wave(69.8, 1.3, 11, 6)
grooves(12, 63.7, 68.4)
grooves(11, 71.1, 76.2)
for i = 0, 8 do
	K.part(top, "RedDot", Vector3.new(1.1, 1.1, 1.1), CFrame.new(onDome(77.0, i / 9 * 2 * math.pi)), LINE, nil, K.Ball)
end

-- Plastic, not SmoothPlastic: SmoothPlastic mirrors the cream classroom on up-facing faces (the pink top, the disc, the
-- beam, the steps read washed out) and the eraser is matt rubber anyway
for _, p in ipairs(K.root:GetDescendants()) do
	if p:IsA("BasePart") and p.Material == Enum.Material.SmoothPlastic and p.Name ~= "Pane" then p.Material = Enum.Material.Plastic end
end

return K.finish()
