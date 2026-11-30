--!nocheck
-- Town rebuild batch 5: the jenga tower from plain parts + the shared wood, instead of 13 sculpted pieces with their
-- own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewJengaTower at
-- PLACE, door facing +Z (Blender x -> X, Blender z -> Y, Blender -y -> Z).
-- Sizes from today's generator (tools/art/blocks.py `jenga_tower`), checked against a ray every stud on each wall of
-- today's tower in Studio (2026-11-30; bounds and every feature line up): fifteen 16-tall layers of three 55-long
-- blocks 17.3 wide with 1-stud gaps, crossing each layer; the middle block shortened 2 behind each window (front
-- layers 8 and 12, right side layers 3, 7 and 13); one block slid 15 out of the front (layer 6, left) and one out of
-- the right side (layer 11, back); a red door with wood trim on yellow and blue steps. Every block end has a darker
-- cut-end plate, as today's.
local PLACE = CFrame.new(4600, 0.6, 5700)
K.start("NewJengaTower", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, per channel, two steps; lessons: match colours in
-- town). The shared wood picture is already warm brown, so today's six block tones and end grain (blocks.py PAINT)
-- had to go pale for the screen to read today's tan (each tone keeps its place in the order). Glass and the door red
-- are the brighter blue and red of today's pictures, not K.C's darker ones.
local TONES = { Color3.fromRGB(231, 190, 149), Color3.fromRGB(242, 201, 158), Color3.fromRGB(237, 194, 149),
	Color3.fromRGB(248, 208, 165), Color3.fromRGB(224, 181, 139), Color3.fromRGB(239, 197, 156) }
local ENDS, TRIM = Color3.fromRGB(214, 170, 128), TONES[6]
local GLASS, DOOR, KNOB = Color3.fromRGB(5, 78, 156), Color3.fromRGB(185, 24, 14), K.C.yellow
local function deco(p) p.CanCollide = false; return p end

-- BLOCKS: layer L from y 16L to 16L + 16; even layers run front to back (their ends make the front), odd ones side to
-- side. Block centres 55/3 apart, each 55/3 - 1 wide.
local blocks = K.module("Blocks")
local W, P = 55 / 3 - 1, 55 / 3
for L = 0, 14 do
	local y0, alongZ = 16 * L, L % 2 == 0
	for j = 0, 2 do
		local off = (j - 1) * P
		local a0, a1 = -27.5, 27.5 -- along the block's length (Z for even layers, X for odd)
		if j == 1 and alongZ and (L == 8 or L == 12) then a1 = 25.5 end -- front window behind it
		if j == 1 and not alongZ and (L == 3 or L == 7 or L == 13) then a1 = 25.5 end -- right window
		if L == 6 and j == 0 then a0, a1 = a0 + 15, a1 + 15 end -- slid out of the front
		if L == 11 and j == 2 then a0, a1 = a0 + 15, a1 + 15 end -- slid out of the right side
		local slid = a0 > -27.5 -- its back end is inside the tower: no plate there
		local tone = TONES[(L * 3 + j) % 6 + 1]
		if alongZ then
			local x0, x1 = off - W / 2, off + W / 2
			K.box(blocks, "Block", x0, x1, y0, y0 + 16, a0, a1, tone, "wood")
			deco(K.box(blocks, "CutEnd", x0 + 0.7, x1 - 0.7, y0 + 0.7, y0 + 15.3, a1 - 0.05, a1 + 0.1, ENDS, "wood"))
			if not slid then deco(K.box(blocks, "CutEnd", x0 + 0.7, x1 - 0.7, y0 + 0.7, y0 + 15.3, a0 - 0.1, a0 + 0.05, ENDS, "wood")) end
		else
			local z0, z1 = -off - W / 2, -off + W / 2 -- Blender +y (back) is -Z
			K.box(blocks, "Block", a0, a1, y0, y0 + 16, z0, z1, tone, "wood")
			deco(K.box(blocks, "CutEnd", a1 - 0.05, a1 + 0.1, y0 + 0.7, y0 + 15.3, z0 + 0.7, z1 - 0.7, ENDS, "wood"))
			if not slid then deco(K.box(blocks, "CutEnd", a0 - 0.1, a0 + 0.05, y0 + 0.7, y0 + 15.3, z0 + 0.7, z1 - 0.7, ENDS, "wood")) end
		end
	end
end

-- WINDOWS: 15 x 14 wood frames 1.47 wide standing 1.5 out of the outer block ends, blue glass set back in them
local win = K.module("Windows")
local function window(cf) -- wall frame at the window centre on the outer face
	local t = 1.47
	deco(K.part(win, "Frame", Vector3.new(t, 14, 1.5), cf * CFrame.new(-7.5 + t / 2, 0, 0.85), TRIM, "wood"))
	deco(K.part(win, "Frame", Vector3.new(t, 14, 1.5), cf * CFrame.new(7.5 - t / 2, 0, 0.85), TRIM, "wood"))
	deco(K.part(win, "Frame", Vector3.new(15 - 2 * t, t, 1.5), cf * CFrame.new(0, 7 - t / 2, 0.85), TRIM, "wood"))
	deco(K.part(win, "Frame", Vector3.new(15 - 2 * t, t, 1.5), cf * CFrame.new(0, -7 + t / 2, 0.85), TRIM, "wood"))
	local g = deco(K.part(win, "Pane", Vector3.new(15 - 2 * t, 14 - 2 * t, 0.35), cf * CFrame.new(0, 0, 0.2), GLASS))
	g.Reflectance = 0.12
end
for _, L in ipairs({ 8, 12 }) do window(K.front(0, 16 * L + 8, 27.5)) end
for _, L in ipairs({ 3, 7, 13 }) do window(K.right(27.5, 16 * L + 8, 0)) end

-- DOOR: red, two raised panels, yellow knob, wood jambs and lintel; yellow then blue step in front
local door = K.module("Door")
deco(K.box(door, "Door", -7, 7, 4, 31, 27, 28.18, DOOR))
for _, s in ipairs({ { 6.6, 14.9 }, { 18.9, 28 } }) do
	deco(K.box(door, "DoorPanel", -5.25, 5.25, s[1], s[2], 28.18, 28.5, Color3.new(DOOR.R * 0.85, DOOR.G * 0.85, DOOR.B * 0.85)))
end
deco(K.part(door, "Knob", Vector3.new(1.8, 1.8, 1.8), CFrame.new(4.2, 17.5, 28.9), KNOB, nil, K.Ball))
for _, x in ipairs({ -7.7, 7.7 }) do deco(K.box(door, "Jamb", x - 0.7, x + 0.7, 4, 32.4, 27.4, 29.2, TRIM, "wood")) end
deco(K.box(door, "Lintel", -7, 7, 31, 32.4, 27.4, 29.2, TRIM, "wood"))
K.box(door, "Step", -11, 11, 0, 3, 26.5, 35.5, K.C.yellow)
K.box(door, "Step", -10, 10, 3, 6, 26.5, 33.5, K.C.blue)

return K.finish()
