--!nocheck
-- Town rebuild batch 5: the scissors gate house from plain parts + the shared kit, instead of 8 sculpted pieces with their
-- own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewScissorsGateHouse at
-- PLACE in the same frame as today's copy from tools/art/town_measure.luau (door facing +Z). Sizes from a ray every stud
-- on each wall of today's house and a 1-stud scan of its scissors (2026-11-30): a kraft card box on a plinth with corner
-- posts and cream tape, a flat blue roof, four-pane windows, a blue door on three toy-brick steps, and big scissors whose
-- silver blades stand on the front wall in an A over the door, their red handles rising over the roof.
-- The handles are today's shape kept (no plain part makes their rounded loops): see "Handles".
local PLACE = CFrame.new(6800, 0.6, 5700)
K.start("NewScissorsGateHouse", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, K.C scaled per channel by today's/new): today's kraft
-- is a richer orange than K.C.card (blue 0.9x; plinth and posts 0.75x), its cream and glass lighter, the loops' glass a
-- light sky blue, the roof and door brighter blue, the blue step darker; the handles and red step are glossy red
-- plastic, brighter than K.C.red; the blades a warm matt grey (no metal shine: it reads brown in shade).
local CARD, EDGE = Color3.fromRGB(214, 150, 92), Color3.fromRGB(198, 138, 76)
local CREAM, GLASS, LOOPGLASS = Color3.fromRGB(223, 207, 163), Color3.fromRGB(4, 69, 173), Color3.fromRGB(5, 95, 176)
local ROOF, DOOR, BLUE = Color3.fromRGB(8, 103, 217), Color3.fromRGB(8, 89, 186), Color3.fromRGB(8, 74, 156)
local YELLOW, RED, SILVER = Color3.fromRGB(229, 194, 24), Color3.fromRGB(205, 16, 12), Color3.fromRGB(176, 175, 172)
local TAPE = Color3.fromRGB(201, 186, 147) -- corner tape 10% under CREAM: full cream read as stone quoins (review)
local GLINT = Color3.fromRGB(110, 170, 230) -- one light streak across each loop's glass, as today's
local function deco(p) p.CanCollide = false; return p end
local function plastic(p) p.Material = Enum.Material.Plastic; return p end -- the red toy: SmoothPlastic shone like a balloon
local function dark(c, k) return Color3.new(c.R * k, c.G * k, c.B * k) end
local function rotZ(x, y, z, deg) return CFrame.new(x, y, z) * CFrame.Angles(0, 0, math.rad(deg)) end

-- THE BOX: walls x +-46.2, z -44.1..28.6, y 12..76 on a plinth (y 0..12) that stands 1.5 out at the sides, 1 at the
-- back and 3.4 at the front; corner posts 4.5 square stand 1 out of the walls
local X, Z0, Z1, TOP = 46.2, -44.1, 28.6, 76
local body = K.module("Body")
K.box(body, "Walls", -X, X, 12, TOP, Z0, Z1, CARD, "smooth")
K.box(body, "Plinth", -47.7, 47.7, 0, 12, -45.1, 32, EDGE, "smooth")
local posts = { { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } } -- (x side, z side)
for _, s in ipairs(posts) do
	local px0, px1 = s[1] > 0 and 42.7 or -47.2, s[1] > 0 and 47.2 or -42.7
	local pz0, pz1 = s[2] > 0 and 24.6 or -45.1, s[2] > 0 and 29.6 or -40.1
	K.box(body, "Post", px0, px1, 12, TOP, pz0, pz1, EDGE, "smooth")
	-- the corrugated cut edge of the card showing on the post's two inner faces (the 1-stud steps out of the walls)
	local zi = s[2] > 0 and 24.6 or -40.1
	local xi = s[1] > 0 and 42.7 or -42.7
	for _, e in ipairs({
		K.box(body, "Corrugated", math.min(s[1] * X, s[1] * 47.2), math.max(s[1] * X, s[1] * 47.2), 12, TOP,
			math.min(zi, zi - s[2] * 0.2), math.max(zi, zi - s[2] * 0.2), Color3.new(1, 1, 1), "thin"),
		K.box(body, "Corrugated", math.min(xi, xi - s[1] * 0.2), math.max(xi, xi - s[1] * 0.2), 12, TOP,
			s[2] > 0 and Z1 or -45.1, s[2] > 0 and 29.6 or Z0, Color3.new(1, 1, 1), "thin"),
	}) do e.Transparency = 0.45; deco(e) end
end

-- cream tape squares wrapping each corner: on the posts just under the roof and just over the plinth, on the plinth
-- corners, and over the roof corners (top and both sides)
local tape = K.module("Tape")
local function wrap(xo, zo, sx, sz, y0, y1, w, t) -- corner at (xo, zo); the faces looking +-x and +-z
	local zA, zB = zo - sz * (w - 0.2), zo + sz * 0.2
	local xA, xB = xo - sx * (w - 0.2), xo + sx * 0.2
	deco(K.box(tape, "Tape", math.min(xo, xo + sx * t), math.max(xo, xo + sx * t), y0, y1, math.min(zA, zB), math.max(zA, zB), TAPE))
	deco(K.box(tape, "Tape", math.min(xA, xB), math.max(xA, xB), y0, y1, math.min(zo, zo + sz * t), math.max(zo, zo + sz * t), TAPE))
end
for _, s in ipairs(posts) do
	local xo, zo = s[1] * 47.2, s[2] > 0 and 29.6 or -45.1
	wrap(xo, zo, s[1], s[2], 65.3, 73.5, 5.8, 0.3)
	wrap(xo, zo, s[1], s[2], 14, 21, 5.8, 0.3)
	wrap(s[1] * 47.7, s[2] > 0 and 32 or -45.1, s[1], s[2], 1, 11, 8, 0.3)
end

-- ROOF: a flat blue lid, 1-1.5 over the walls (it also covers the kept handles' own roof, which tops out at 84.06)
local RX, RZ0, RZ1, RTOP = 47.85, -45.75, 29.75, 84.1
local roof = K.module("Roof")
K.box(roof, "Roof", -RX, RX, TOP, RTOP, RZ0, RZ1, ROOF, "smooth")
for _, s in ipairs(posts) do
	local xo, zo = s[1] * RX, s[2] > 0 and RZ1 or RZ0
	wrap(xo, zo, s[1], s[2], TOP - 0.1, RTOP + 0.3, 7, 0.3)
	local x0, z0 = xo - s[1] * 7.8, zo - s[2] * 7.8
	deco(K.box(tape, "Tape", math.min(x0, xo + s[1] * 0.3), math.max(x0, xo + s[1] * 0.3), RTOP, RTOP + 0.35,
		math.min(z0, zo + s[2] * 0.3), math.max(z0, zo + s[2] * 0.3), TAPE))
end

-- WINDOWS: thick cream frames, blue glass, a cream cross; two a floor on every side (front 17 wide, sides 19, back 20)
local win = K.module("Windows")
local function window(cf, w, h)
	K.window(win, cf, w, h, CREAM, GLASS, 2.6, 1.0)
	K.part(win, "Bar", Vector3.new(w - 4, 1.6, 0.3), cf * CFrame.new(0, 0, 1.4), CREAM)
	K.part(win, "Bar", Vector3.new(1.6, h - 4, 0.3), cf * CFrame.new(0, 0, 1.4), CREAM)
end
for _, y in ipairs({ { 29, 22 }, { 59.5, 21 } }) do
	for _, x in ipairs({ -30.5, 29.8 }) do window(K.front(x, y[1], Z1), 17, y[2]) end
end
for _, y in ipairs({ 27.5, 58.5 }) do
	for _, z in ipairs({ 6.1, -21.9 }) do
		window(K.right(X, y, z), 19, 21); window(K.left(-X, y, z), 19, 21)
	end
	for _, x in ipairs({ -20, 20 }) do window(K.back(x, y, Z0), 20, 21) end
end
for _, p in ipairs(win:GetChildren()) do deco(p) end

-- DOOR: blue, in a thick cream frame, a yellow knob; three toy-brick steps (blue, yellow, red) up to it. Seen from the
-- side the yellow brick runs to the ground behind the blue one, as today's.
local door = K.module("Door")
deco(K.box(door, "DoorFrame", -13, -9, 12, 42, Z1, Z1 + 1, CREAM))
deco(K.box(door, "DoorFrame", 6, 10, 12, 42, Z1, Z1 + 1, CREAM))
deco(K.box(door, "DoorFrame", -9, 6, 39, 42, Z1, Z1 + 1, CREAM))
deco(K.box(door, "Door", -9, 6, 12, 39, Z1, Z1 + 0.5, DOOR))
deco(K.box(door, "DoorPanel", -7, 4, 16, 36, Z1 + 0.5, Z1 + 0.7, dark(DOOR, 0.82)))
deco(K.part(door, "Knob", Vector3.new(2, 2, 2), CFrame.new(3.2, 25, Z1 + 1), YELLOW, nil, K.Ball))
K.brick(door, -2.5, 0, 43.35, 31, 5, 4.5, BLUE, 7, 1)
K.box(door, "Brick", -18, 13, 0, 5, 38, 41.1, BLUE)
K.brick(door, -2.5, 5, 39.1, 31, 4, 4, YELLOW, 7, 1)
K.box(door, "Brick", -18, 13, 0, 9, 32, 38, YELLOW)
K.brick(door, -2.5, 9, 34.55, 31, 5, 5.1, RED, 7, 2)
for _, p in ipairs(door:GetChildren()) do if p.Name == "Stud" then deco(p) end end

-- SCISSORS on the front wall: two silver blades from the pivot (-0.8, 66) down to the plinth (an A over the door), a
-- cream tape across each, the round pivot, a silver diamond behind it and the red shanks up to the kept handles
local sc = K.module("Scissors")
local BZ0, BZ1 = Z1, 32.4 -- blades stand 3.8 out of the wall
local BEVEL, BLADETAPE = Color3.fromRGB(120, 120, 118), Color3.fromRGB(200, 191, 168)
K.part(sc, "Blade", Vector3.new(9, 60.4, BZ1 - BZ0), rotZ(-18.69, 41.53, (BZ0 + BZ1) / 2, -25.9), SILVER)
K.part(sc, "Blade", Vector3.new(9, 60.7, BZ1 - BZ0), rotZ(17.0, 41.54, (BZ0 + BZ1) / 2, 26.6), SILVER)
-- the bevel: a darker strip down each blade's inner edge (toward the door)
deco(K.part(sc, "Bevel", Vector3.new(1.2, 60.4, BZ1 - BZ0 + 0.2), rotZ(-18.69, 41.53, (BZ0 + BZ1) / 2 + 0.1, -25.9) * CFrame.new(3.9, 0, 0), BEVEL))
deco(K.part(sc, "Bevel", Vector3.new(1.2, 60.7, BZ1 - BZ0 + 0.2), rotZ(17.0, 41.54, (BZ0 + BZ1) / 2 + 0.1, 26.6) * CFrame.new(-3.9, 0, 0), BEVEL))
-- today's blade tapes are faint, near the blade colour: halfway from cream to the grey
deco(K.part(sc, "BladeTape", Vector3.new(12, 5, 0.3), rotZ(-14.5, 49.8, BZ1 + 0.35, -25.9), BLADETAPE))
deco(K.part(sc, "BladeTape", Vector3.new(12, 5, 0.3), rotZ(14.2, 47.2, BZ1 + 0.35, 26.6), BLADETAPE))
deco(K.part(sc, "Tang", Vector3.new(11, 11, 3.4), rotZ(-0.5, 66.5, 31.3, 45), SILVER))
K.part(sc, "Pivot", Vector3.new(2, 13, 13), CFrame.new(-0.8, 66, 33.4) * K.OUT, SILVER, nil, K.Cyl)
deco(K.part(sc, "PivotCap", Vector3.new(1.3, 8.5, 8.5), CFrame.new(-0.6, 66.3, 35.05) * K.OUT, dark(SILVER, 1.06), nil, K.Cyl))
plastic(K.part(sc, "Shank", Vector3.new(11, 10.6, 4.4), rotZ(-12.75, 74.75, 31.8, 9), RED))
plastic(K.part(sc, "Shank", Vector3.new(11, 10.7, 4.4), rotZ(12, 74.75, 31.8, -11.9), RED))
-- under each shank a red wedge tapering down to a point tucked behind the pivot disc, as today's: right angle at the
-- shank's inner bottom corner, the point straight below it, the far corner at its outer bottom corner
plastic(K.part(sc, "ShankTip", Vector3.new(4.4, 6.9, 10.8), CFrame.fromMatrix(Vector3.new(-11.9, 66.95, 31.8),
	Vector3.new(0, 0, 1), Vector3.new(0, -1, 0), Vector3.new(1, 0, 0)), RED, nil, nil, "WedgePart"))
plastic(K.part(sc, "ShankTip", Vector3.new(4.4, 7.1, 11.3), CFrame.fromMatrix(Vector3.new(10.65, 67.05, 31.8),
	Vector3.new(0, 0, -1), Vector3.new(0, -1, 0), Vector3.new(-1, 0, 0)), RED, nil, nil, "WedgePart"))

-- Handles: today's topper piece (the two loops and their roof, which the new roof covers), stripped of its pictures,
-- plain red Plastic. Its glass and cream rims become plain parts: an oval (box + two round ends) through each loop, cream under
-- blue, standing just proud of the loop's recesses on both faces (front 32-33, back 26-27) and under its red faces
-- (front 33.5-34, back 25.5); a cream tape over the front half of each loop's outer edge
local handles = K.module("Handles")
local TOWN = CFrame.new(-870.9, 0.6, 98.6) * CFrame.Angles(0, -math.rad(-90) + math.pi, 0)
for _, p in ipairs((game.ServerStorage:FindFirstChild("TownOld") and game.ServerStorage.TownOld:FindFirstChild("scissors-gate-house") or workspace.Arena.CityToys):GetChildren()) do
	if p:IsA("MeshPart") and p.Name == "scissors-gate-house/8-topper" and not p:GetAttribute("Rebuilt") then
		local q = p:Clone()
		for _, c in ipairs(q:GetDescendants()) do
			if c:IsA("SurfaceAppearance") or c:IsA("Decal") or c:IsA("Texture") then c:Destroy() end
		end
		q.TextureID = ""
		q.CFrame = PLACE * TOWN:Inverse() * p.CFrame
		q.Name = "Handles"; q.Color = RED; q.Material = Enum.Material.Plastic; q.MaterialVariant = ""
		q.Parent = handles
	end
end
local function oval(name, cx, cy, w, h, z0, z1, tilt, color)
	local base = CFrame.new(cx, cy, (z0 + z1) / 2) * CFrame.Angles(0, 0, math.rad(tilt))
	K.part(handles, name, Vector3.new(w, h - w, z1 - z0), base, color)
	for _, s in ipairs({ -1, 1 }) do
		K.part(handles, name, Vector3.new(z1 - z0, w, w), base * CFrame.new(0, s * (h - w) / 2, 0) * K.OUT, color, nil, K.Cyl)
	end
end
-- loop centre x, y, its outward lean (degrees) and the front of rim and glass (the left loop's red face is 0.5 lower)
for _, l in ipairs({ { -20.3, 98, 4, 33.05 }, { 21.4, 98.3, -5, 33.45 } }) do
	oval("Rim", l[1], l[2], 16.5, 27, 25.95, l[4], l[3], CREAM)
	oval("Glass", l[1], l[2], 10.5, 21, 25.75, l[4] + 0.2, l[3], LOOPGLASS)
	-- the streak rising to the right across the glass, a little above its middle
	deco(K.part(handles, "Glint", Vector3.new(11, 1.2, 0.1), CFrame.new(l[1], l[2], l[4] + 0.25) * CFrame.Angles(0, 0, math.rad(l[3]))
		* CFrame.new(0.8, 2, 0) * CFrame.Angles(0, 0, math.pi / 4), GLINT))
end
deco(K.box(handles, "LoopTape", -36.2, -32.4, 98, 103.5, 29.5, 33.8, CREAM))
deco(K.box(handles, "LoopTape", 32.6, 37.0, 97, 102.5, 29.5, 34.3, CREAM))

return K.finish()
