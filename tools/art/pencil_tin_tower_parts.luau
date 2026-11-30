--!nocheck
-- Town rebuild batch 6: the pencil tin tower from plain parts + the shared materials, instead of 8 sculpted pieces with
-- their own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewPencilTinTower
-- at PLACE in the same frame as today's copy from tools/art/town_measure.luau (door facing +Z). Sizes from a ray every
-- stud on each wall of today's tower (2026-11-30) and its Blender recipe (tools/art/blocks.py pencil_tin_tower): one
-- blue tin 100 x 160 x 42 rounded r 9 on every edge, a silver rolled rim round the front face, 14 cream windows with
-- cross bars (6 + 2 on the front, 2 a side), a red door with cream posts, toy-brick steps, and the half-open lid as a
-- canopy (tilted 35 degrees down from its hinge at y 73) with its silver inner face, rolled lip and hinge barrels.
local PLACE = CFrame.new(3500, 0.6, 7800)
K.start("NewPencilTinTower", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel): the toy yellow from K.C; the
-- door and step red and the step blue brighter than K.C's (they read 15-20% too dark, batch 6 review); the tin's own enamel blue, its glass a shade deeper with no shine (today's reads like the wall), its silver
-- rim and hinge, the lid's cool grey inner face, and a window cream a little less blue than K.C's.
local TIN, GLASS = Color3.fromRGB(22, 96, 160), Color3.fromRGB(18, 88, 150)
local SILVER, LID_IN = Color3.fromRGB(165, 176, 170), Color3.fromRGB(140, 146, 140)
local CREAM, RED, YELLOW, BLUE = Color3.fromRGB(209, 185, 126), Color3.fromRGB(198, 32, 24), K.C.yellow, Color3.fromRGB(8, 105, 170)
local KNOB = Color3.fromRGB(226, 180, 20)

-- a rounded rectangle of round tube (radius t) in the XY plane of base: half-sizes hw, hh, corner radius r,
-- n straight pieces per corner
local function loop(m, name, base, hw, hh, r, t, n, color)
	local sx, sy = hw - r, hh - r
	for _, s in ipairs({ -1, 1 }) do
		K.part(m, name, Vector3.new(2 * sx, 2 * t, 2 * t), base * CFrame.new(0, s * hh, 0), color, nil, K.Cyl)
		K.part(m, name, Vector3.new(2 * sy, 2 * t, 2 * t), base * CFrame.new(s * hw, 0, 0) * K.UP, color, nil, K.Cyl)
	end
	for q = 0, 3 do
		local cx, cy = (q == 0 or q == 3) and sx or -sx, q < 2 and sy or -sy
		for i = 0, n - 1 do
			local a0, a1 = (q + i / n) * math.pi / 2, (q + (i + 1) / n) * math.pi / 2
			local p0, p1 = Vector3.new(cx + r * math.cos(a0), cy + r * math.sin(a0), 0), Vector3.new(cx + r * math.cos(a1), cy + r * math.sin(a1), 0)
			local d = p1 - p0
			K.part(m, name, Vector3.new(d.Magnitude + t, 2 * t, 2 * t), base * CFrame.new((p0 + p1) / 2) * CFrame.Angles(0, 0, math.atan2(d.Y, d.X)), color, nil, K.Cyl)
		end
	end
end

-- The tin: a box rounded r 9 on every edge (3 boxes, 12 edge cylinders, 8 corner balls), x +-50, z +-21, y 0..160
local W, D, H, R = 50, 21, 160, 9
local HX, HZ = W - R, D - R
local tin = K.module("Tin")
K.box(tin, "Tin", -W, W, R, H - R, -HZ, HZ, TIN)
K.box(tin, "Tin", -HX, HX, 0, H, -HZ, HZ, TIN)
K.box(tin, "Tin", -HX, HX, R, H - R, -D, D, TIN)
for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
	K.part(tin, "Tin", Vector3.new(H - 2 * R, 2 * R, 2 * R), CFrame.new(sx * HX, H / 2, sz * HZ) * K.UP, TIN, nil, K.Cyl)
end end
for _, y in ipairs({ R, H - R }) do
	for _, s in ipairs({ -1, 1 }) do
		K.part(tin, "Tin", Vector3.new(2 * HX, 2 * R, 2 * R), CFrame.new(0, y, s * HZ), TIN, nil, K.Cyl)
		K.part(tin, "Tin", Vector3.new(2 * HZ, 2 * R, 2 * R), CFrame.new(s * HX, y, 0) * CFrame.Angles(0, math.pi / 2, 0), TIN, nil, K.Cyl)
		for _, sz in ipairs({ -1, 1 }) do
			K.part(tin, "Tin", Vector3.new(2 * R, 2 * R, 2 * R), CFrame.new(s * HX, y, sz * HZ), TIN, nil, K.Ball)
		end
	end
end
-- the silver rolled rim round the front face, lying on the rounded edge 6 in from the flat front (where that edge's
-- surface is at z = D - R + sqrt(R^2 - 6^2)), so it touches the tin all round and clears the windows (Alan
-- 2026-11-30: today's rim floats in front of the rounding, the old model's fault)
loop(tin, "Rim", CFrame.new(0, H / 2, D - R + math.sqrt(R * R - 36) + 0.3), HX + 6, H / 2 - R + 6, 6, 0.8, 3, SILVER)

-- Windows: cream frames standing 1.5 proud with tin-blue glass and a cream cross
local win = K.module("Windows")
local function window(cf, w, h)
	K.window(win, cf, w, h, CREAM, GLASS, 2.2, 1.5).Reflectance = 0
	K.part(win, "Bar", Vector3.new(1, h - 4, 0.4), cf * CFrame.new(0, 0, 1.95), CREAM)
	K.part(win, "Bar", Vector3.new(w - 4, 1, 0.4), cf * CFrame.new(0, 0, 1.95), CREAM)
end
for _, y in ipairs({ 102, 140 }) do
	for _, x in ipairs({ -30, 0, 30 }) do window(K.front(x, y, D), 24, 28) end
	window(K.right(W, y, 0), 18, 26); window(K.left(-W, y, 0), 18, 26)
end
for _, x in ipairs({ -31, 31 }) do window(K.front(x, 42, D), 20, 25) end

-- Door: red, two raised panels, a gold knob, cream posts 2 proud
local door = K.module("Door")
K.box(door, "Door", -10, 10, 14, 54, D - 0.5, D + 0.5, RED)
K.box(door, "DoorPanel", -7, 7, 35, 50, D, D + 1, RED)
K.box(door, "DoorPanel", -7, 7, 17, 29, D, D + 1, RED)
for _, s in ipairs({ -1, 1 }) do K.box(door, "DoorPost", s * 10.5 - 0.5, s * 10.5 + 0.5, 14, 55, D - 0.5, D + 2, CREAM) end
K.box(door, "DoorPost", -11, 11, 54, 55, D - 0.5, D + 2, CREAM)
K.part(door, "Knob", Vector3.new(1.6, 1.6, 1.6), CFrame.new(6.5, 33, D + 1.2), KNOB, nil, K.Ball)
-- two rows of toy-brick steps: blue in front, yellow-red-red-yellow behind, one stud each
for i, c in ipairs({ YELLOW, RED, RED, YELLOW }) do
	local x = -25 + i * 10
	K.brick(door, x, 0, 33, 10, 4, 10, BLUE, 1, 1)
	K.brick(door, x, 4.05, 27, 10, 8.95, 8.4, c, 1, 1)
end

-- The lid, half open as a canopy: hinged at the wall at y 73, tilted 35 degrees down. In the lid's own frame X runs
-- along the wall, Z out from the hinge (0..33.5) and Y up from its face.
local lid = K.module("Lid")
local LID = CFrame.new(0, 73, D) * CFrame.Angles(math.rad(35), 0, 0)
K.part(lid, "Lid", Vector3.new(92, 3, 28.5), LID * CFrame.new(0, 0, 14.25), TIN)
K.part(lid, "Lid", Vector3.new(82, 3, 5), LID * CFrame.new(0, 0, 31), TIN)
for _, s in ipairs({ -1, 1 }) do K.part(lid, "Lid", Vector3.new(3, 10, 10), LID * CFrame.new(s * 41, 0, 28.5) * K.UP, TIN, nil, K.Cyl) end
-- the recessed silver inner face on top (rounded r 3) and the silver underside
K.part(lid, "LidFace", Vector3.new(86, 0.3, 21.5), LID * CFrame.new(0, 1.6, 16.75), LID_IN)
K.part(lid, "LidFace", Vector3.new(80, 0.3, 27.5), LID * CFrame.new(0, 1.6, 16.75), LID_IN)
for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
	K.part(lid, "LidFace", Vector3.new(0.3, 6, 6), LID * CFrame.new(sx * 40, 1.6, 16.75 + sz * 10.75) * K.UP, LID_IN, nil, K.Cyl)
end end
K.part(lid, "LidUnder", Vector3.new(88, 0.2, 29.5), LID * CFrame.new(0, -1.6, 16.75), LID_IN)
-- the rolled silver lip round the top face
loop(lid, "Lip", LID * CFrame.new(0, 1.6, 16.75) * CFrame.Angles(math.pi / 2, 0, 0), 45.25, 16, 4.5, 0.6, 2, SILVER)
-- the hinge: a leaf on the wall and nine barrels along it
K.box(lid, "HingeLeaf", -45, 45, 72.5, 76.3, D + 0.25, D + 0.95, SILVER)
for i = -4, 4 do K.part(lid, "Hinge", Vector3.new(9.8, 2.2, 2.2), CFrame.new(i * 10, 75.8, D + 1.5), SILVER, nil, K.Cyl) end

return K.finish()
