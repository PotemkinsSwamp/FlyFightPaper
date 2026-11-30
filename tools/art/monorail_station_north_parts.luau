--!nocheck
-- Town rebuild: the north monorail station from plain parts + the shared materials, instead of 21 sculpted pieces with
-- their own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.
-- NewMonorailStationNorth at PLACE, door facing +Z, in the same frame as today's copy from tools/art/town_measure.luau.
-- Sizes from today's station measured in Studio (a ray every stud on each wall, the road-side of a leg, the tunnel
-- wall and the roof, 2026-11-30): two cardboard stand boxes (legs) with lids, a three-part top box (lip, lower box,
-- wings, top band, overhanging lid) and the toy-brick trims. Today's station is the same turned half round (the back
-- has the door on the other leg), so each face's details are built once and again turned 180 degrees.
-- Openings: the road under the top box (x -44..44, y 0..100) and the monorail tunnel through it front to back
-- (x -31..31, y 120..162) stay empty. The boxes are solid like today's pieces; every trim is CanCollide false.
local PLACE = CFrame.new(3500, 0.6, 5000)
K.start("NewMonorailStationNorth", PLACE)

-- Colours: K.C scaled per channel by today's/new on screen in town (same camera, back to back; lessons: match colours
-- in town, two steps, the second solved for the screen curve): kraft, frames, glass and toy blue brighter, yellow
-- a little less green.
-- The tape strips read 15% darker than the window frames today, so they have their own colour. Red: the brick water
-- tower's toy red (matched).
local CARD, CREAM, TAPE = Color3.fromRGB(230, 168, 99), Color3.fromRGB(215, 198, 162), Color3.fromRGB(174, 157, 122)
local GLASS, RED = Color3.fromRGB(3, 71, 137), Color3.fromRGB(203, 28, 18)
local BLUE, YELLOW = Color3.fromRGB(8, 104, 175), Color3.fromRGB(227, 190, 24)
local GREY = Color3.fromRGB(196, 196, 190) -- the door step's base plate
local ROT = { CFrame.new(), CFrame.Angles(0, math.pi, 0) } -- this face, and the same turned half round
local function deco(p) p.CanCollide = false; return p end
-- a box from its extents in a turned frame R; trims are deco
local function bx(m, name, R, x0, x1, y0, y1, z0, z1, color, kind)
	return K.part(m, name, Vector3.new(x1 - x0, y1 - y0, z1 - z0), R * CFrame.new((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), color, kind)
end
local function trim(...) return deco(bx(...)) end
-- a toy stud standing 0.5 out of a front face (z) or a side face (x, sx = which way it faces)
local function studZ(m, R, x, y, z, d, color)
	deco(K.part(m, "Stud", Vector3.new(0.5, d, d), R * CFrame.new(x, y, z + 0.25) * K.OUT, color, nil, K.Cyl))
end
local function studX(m, R, x, y, z, sx, d, color)
	deco(K.part(m, "Stud", Vector3.new(0.5, d, d), R * CFrame.new(x + sx * 0.25, y, z), color, nil, K.Cyl))
end
-- a window on a front face (z) or side face (x): frame slab standing 1.5 out, `n` panes on it split by 2-stud
-- mullions (today's panes sit 1 deeper, so its 1-stud mullions read about 2 wide from an angle)
local function window(m, R, cf, w, h, bw, bh, n)
	deco(K.part(m, "Frame", Vector3.new(w, h, 1.5), R * cf * CFrame.new(0, 0, 0.75), CREAM))
	local pw = (w - 2 * bw - (n - 1) * 2) / n
	for i = 0, n - 1 do
		local g = deco(K.part(m, "Pane", Vector3.new(pw, h - 2 * bh, 0.3), R * cf * CFrame.new(-w / 2 + bw + pw / 2 + i * (pw + 2), 0, 1.6), GLASS))
		g.Reflectance = 0.12
	end
end

-- BODY (solid): two stand boxes x +-(44..85) with lids, the top box's lip, lower box, two wings beside the tunnel, the
-- band over it and the overhanging lid; the lip and lid show the corrugated cut edge all round
local body = K.module("Body")
for _, sx in ipairs({ -1, 1 }) do
	local function x(a, b) return math.min(sx * a, sx * b), math.max(sx * a, sx * b) end
	local a0, a1 = x(44, 85); K.box(body, "Leg", a0, a1, 0, 97, -35, 35, CARD, "smooth")
	a0, a1 = x(44, 86.9); K.box(body, "LegLid", a0, a1, 97, 100, -36, 36, CARD, "smooth")
	a0, a1 = x(31, 88.2); K.box(body, "Wing", a0, a1, 120, 162, -35, 35, CARD, "smooth")
end
K.ledge(body, -90, 90, 100, 104, -37, 37, CARD, 1.4, 102)
K.box(body, "LowerBox", -89.9, 89.9, 104, 120, -35, 35, CARD, "smooth")
K.box(body, "TopBand", -89.9, 89.9, 162, 166, -35, 35, CARD, "smooth")
K.ledge(body, -90, 90, 166, 169.3, -37, 37, CARD, 1.4, 168.5)
-- the cut edge: today the lip's and lid's faces read as light speckled tan, lighter than the wall. The edge picture is
-- dark-backed, so over plain card it read as a dark line (measured in town): a thin light-tan skin on each face, the
-- white edge picture mostly see-through over it (a faint wave)
local EDGE = Color3.fromRGB(242, 185, 121) -- today's band / wall on screen (1.05, 1.10, 1.22) on CARD
for _, b in ipairs({ { 100, 104 }, { 166, 169.3 } }) do
	for _, s in ipairs({ -1, 1 }) do
		deco(K.box(body, "EdgeFace", -90, 90, b[1], b[2], s > 0 and 37 or -37.05, s > 0 and 37.05 or -37, EDGE, "smooth"))
		deco(K.box(body, "EdgeFace", s > 0 and 90 or -90.05, s > 0 and 90.05 or -90, b[1], b[2], -37, 37, EDGE, "smooth"))
	end
end
for _, p in ipairs(body:GetChildren()) do
	if p.Name == "Corrugated" then deco(p).Transparency = 0.75 end -- 0.45 still read as a dark line in town
end

-- FACES: everything below is built for the front (z = 35) and turned half round for the back
local trims = K.module("Trims")
for _, R in ipairs(ROT) do
	-- legs: cream tape down both edges (a square at the top of the outer one), a red-blue-yellow brick band and a red
	-- brick foot, studs every 5
	for _, sx in ipairs({ -1, 1 }) do
		local function x(a, b) return math.min(sx * a, sx * b), math.max(sx * a, sx * b) end
		local a0, a1 = x(81, 84); trim(trims, "Tape", R, a0, a1, 4, 97, 35, 35.5, TAPE)
		a0, a1 = x(77.5, 84); trim(trims, "Tape", R, a0, a1, 92, 97, 35, 35.6, TAPE)
		a0, a1 = x(45, 48); trim(trims, "Tape", R, a0, a1, 4, 97, 35, 35.5, TAPE)
		local door = sx < 0 -- this face's door leg (the window leg is the other)
		for _, b in ipairs({ { 0, 4, RED }, { 50, 54, YELLOW }, { 54, 58, BLUE }, { 58, 62, RED } }) do
			a0, a1 = x(44.5, 85); trim(trims, "Band", R, a0, a1, b[1], b[2], 35, 36, b[3])
			for k = 0, 7 do
				local sxk = sx * (47 + 5 * k)
				if not (door and b[1] == 0 and math.abs(sxk + 64.5) < 12) then studZ(trims, R, sxk, (b[1] + b[2]) / 2, 36, 2, b[3]) end
			end
			-- the same band on the leg's outer side at -X, wrapping the corner (the turn adds the +X one)
			if sx < 0 then
				trim(trims, "Band", R, -86.5, -85, b[1], b[2], -36, 36, b[3])
				for k = 0, 9 do studX(trims, R, -86.5, (b[1] + b[2]) / 2, -31.5 + 7 * k, -1, 2, b[3]) end -- 7 apart on long rows (5 today): same from town
			end
		end
	end
	-- the door (left leg): cream frame, red door with two raised panels and a yellow knob, blue brick step on a grey plate
	trim(trims, "DoorFrame", R, -73.5, -72, 4, 33.5, 35, 36.5, CREAM)
	trim(trims, "DoorFrame", R, -57, -55.5, 4, 33.5, 35, 36.5, CREAM)
	trim(trims, "DoorFrame", R, -72, -57, 32, 33.5, 35, 36.5, CREAM)
	trim(trims, "Door", R, -72, -57, 5, 32, 35, 35.5, RED)
	trim(trims, "DoorPanel", R, -70.5, -59.5, 19, 29, 35.5, 36, RED)
	trim(trims, "DoorPanel", R, -70.5, -59.5, 7, 15, 35.5, 36, RED)
	deco(K.part(trims, "Knob", Vector3.new(2, 2, 2), R * CFrame.new(-60, 18, 36.2), YELLOW, nil, K.Ball))
	trim(trims, "StepPlate", R, -76.5, -52.5, 0, 2, 35, 42.5, GREY)
	trim(trims, "StepBrick", R, -75.5, -54.5, 2, 5, 36, 41.5, BLUE)
	for k = 0, 3 do deco(K.part(trims, "Stud", Vector3.new(1, 2.6, 2.6), R * CFrame.new(-72.9 + k * 5.25, 5.5, 38.75) * K.UP, BLUE, nil, K.Cyl)) end
	-- the right leg's window
	window(trims, R, CFrame.new(64.6, 23, 35), 17, 22, 2, 2, 1)

	-- top box front: two three-pane windows, the tunnel's toy-brick frame (yellow sides and foot, blue top), blue corner
	-- strips with red bricks top and bottom, cream tape over the joins
	for _, sx in ipairs({ -1, 1 }) do
		local function x(a, b) return math.min(sx * a, sx * b), math.max(sx * a, sx * b) end
		window(trims, R, CFrame.new(sx * 59.5, 140, 35), 36, 24, 2.5, 3, 3)
		local a0, a1 = x(31, 35); trim(trims, "TunnelSide", R, a0, a1, 120, 162, 35, 36.5, YELLOW)
		for k = 0, 7 do studZ(trims, R, sx * 33, 123 + 5 * k, 36.5, 2, YELLOW) end
		a0, a1 = x(83.4, 87.4); trim(trims, "CornerStrip", R, a0, a1, 106, 165.5, 35, 36.5, BLUE)
		for k = 0, 10 do studZ(trims, R, sx * 85.4, 109 + 5 * k, 36.5, 2, BLUE) end
		a0, a1 = x(84, 90.1); trim(trims, "CornerBrick", R, a0, a1, 165.5, 170, 31, 37.6, RED) -- wraps the lid corner, its top shows on the roof
		for _, xx in ipairs({ 88, 85 }) do studZ(trims, R, sx * xx, 167.8, 37.6, 2, RED) end
		a0, a1 = x(82.4, 89.9); trim(trims, "CornerBar", R, a0, a1, 104, 106, 35, 36.8, RED)
		for _, xx in ipairs({ 87.5, 84.5 }) do studZ(trims, R, sx * xx, 102, 37, 2, RED) end
		a0, a1 = x(78.5, 83.4); trim(trims, "Tape", R, a0, a1, 162, 169.8, 35, 37.5, TAPE)
		trim(trims, "Tape", R, a0, a1, 169.3, 169.6, 31, 37.5, TAPE)
		trim(trims, "Tape", R, a0, a1, 100, 104, 37, 37.4, TAPE)
		trim(trims, "Tape", R, a0, a1, 104, 110, 35, 35.5, TAPE)
	end
	trim(trims, "TunnelFoot", R, -35, 35, 116, 120, 35, 36, YELLOW)
	trim(trims, "TunnelTop", R, -35, 35, 162, 166, 35, 36, BLUE)
	for k = 0, 9 do -- 7 apart on the long rows (5 today): same from town
		studZ(trims, R, -31.5 + 7 * k, 118, 36, 2, YELLOW)
		studZ(trims, R, -31.5 + 7 * k, 164, 36, 2, BLUE)
	end
	-- the side (x = -88.2 for this turn): one three-pane window on the wing
	window(trims, R, CFrame.new(-88.2, 140, 0) * CFrame.Angles(0, -math.pi / 2, 0), 33, 24, 3, 3, 3)
end

return K.finish()
