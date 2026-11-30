--!nocheck
-- Town rebuild batch 6: the ruler-stilt tower from plain parts + the shared kit, instead of 8 sculpted pieces with
-- their own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewRulerStiltTower
-- at PLACE, door facing +Z, in the same frame as today's copy from tools/art/town_measure.luau. Sizes from a ray every
-- stud on each wall of today's tower (2026-11-30); they match its Blender build (tools/art/blocks.py ruler_stilt_tower,
-- 1 unit = 1 stud): a cardboard room on four two-brick toy feet with a red door and toy-brick steps, four wooden rulers
-- standing on its lid as stilts (collars top and foot, ticks on their front faces), and two cardboard boxes stacked on
-- them. Every box has a wider lid with its corrugated edge showing and cream tape over the lid's corners.
-- The open middle between the rulers (x -28..28, z -29..29, y 51..117) is a fly-through spot (config/gameplay.json
-- speed_pickups): nothing stands in it.
local PLACE = CFrame.new(6800, 0.6, 7100)
K.start("NewRulerStiltTower", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel). Started from K.C; this
-- building's own pictures read a little more orange on the kraft, a lighter blue glass, a brighter toy red (the same as
-- the door), a lighter cyan-ish toy blue, a more golden yellow and a bluer green. Its own: the light wood of the window
-- and door trim (reads lighter than the kraft though near it in paint) and the rulers, the ruler ticks and the door.
local CARD, CREAM, GLASS = Color3.fromRGB(218, 160, 94), K.C.cream, Color3.fromRGB(5, 70, 150)
local DOOR = Color3.fromRGB(198, 35, 28)
local RED, BLUE, YELLOW, GREEN = DOOR, Color3.fromRGB(8, 102, 168), Color3.fromRGB(225, 194, 24), Color3.fromRGB(32, 131, 78)
local TRIM, RULER, TICK = Color3.fromRGB(211, 166, 104), Color3.fromRGB(237, 198, 134), Color3.fromRGB(70, 56, 36)
local function deco(p) p.CanCollide = false; p.CastShadow = false; return p end

-- A box room: kraft walls 68 x 68 from y0 to y1, a 76 x 76 lid lidH tall on top with the corrugated edge as a thin
-- dark strip round its middle (today's reads as a kraft band with a dotted line; the kit's white ledge strip either
-- vanished or darkened the whole band), and cream tape over the lid's four corners on the front and back edges,
-- folded 6 onto the top
local function room(name, y0, y1, lidH)
	local m = K.module(name)
	K.box(m, "Walls", -34, 34, y0, y1, -34, 34, CARD, "smooth")
	local top = y1 + lidH
	K.box(m, "Lid", -38, 38, y1, top, -38, 38, CARD, "smooth")
	local a, b, t, line = y1 + lidH / 2 - 0.3, y1 + lidH / 2 + 0.3, 0.2, CARD:Lerp(Color3.new(), 0.35)
	deco(K.box(m, "Corrugated", -38, 38, a, b, 38, 38 + t, line, "thin"))
	deco(K.box(m, "Corrugated", -38, 38, a, b, -38 - t, -38, line, "thin"))
	deco(K.box(m, "Corrugated", 38, 38 + t, a, b, -38, 38, line, "thin"))
	deco(K.box(m, "Corrugated", -38 - t, -38, a, b, -38, 38, line, "thin"))
	for _, x in ipairs({ -32, 32 }) do
		for _, s in ipairs({ -1, 1 }) do
			deco(K.box(m, "Tape", x - 2, x + 2, y1, top, s > 0 and 38.2 or -38.45, s > 0 and 38.45 or -38.2, CREAM))
			deco(K.box(m, "Tape", x - 2, x + 2, top, top + 0.12, s > 0 and 32 or -38.45, s > 0 and 38.45 or -32, CREAM))
		end
	end
	return m
end
room("LowerRoom", 8, 43, 5)
room("UpperBox1", 120, 146, 4)
room("UpperBox2", 150, 176, 4)

-- Windows: light wood trim as thick as today's (a tenth of the short side), blue glass, a cross of bars. Lower room:
-- two on the front beside the door and one on each side (none at the back); each upper box: two front, two back, one
-- on each side.
local win = K.module("Windows")
local function window(cf, w, h)
	local t = math.max(1, math.min(w, h) * 0.105)
	K.window(win, cf, w, h, TRIM, GLASS, t, 1.5)
	deco(K.part(win, "Bar", Vector3.new(0.65, h - 2 * t, 0.3), cf * CFrame.new(0, 0, 1.75), TRIM))
	deco(K.part(win, "Bar", Vector3.new(w - 2 * t, 0.65, 0.3), cf * CFrame.new(0, 0, 1.75), TRIM))
end
for _, x in ipairs({ -24, 24 }) do window(K.front(x, 27, 34), 14, 16) end
window(K.right(34, 27, 0), 16, 16); window(K.left(-34, 27, 0), 16, 16)
for _, y in ipairs({ 133, 163 }) do
	for _, x in ipairs({ -17, 17 }) do window(K.front(x, y, 34), 16, 18); window(K.back(x, y, -34), 16, 18) end
	window(K.right(34, y, 0), 16, 18); window(K.left(-34, y, 0), 16, 18)
end

-- Door: red, two raised panels and a yellow knob in a light wood frame, on two toy-brick steps (blue with four studs on
-- a wider red one; the red one's studs are under the blue)
local door = K.module("Door")
K.box(door, "Door", -9, 9, 8, 36, 33.9, 34.6, DOOR)
K.box(door, "DoorFrame", -10.4, -9, 8, 37.4, 33.8, 35.6, TRIM)
K.box(door, "DoorFrame", 9, 10.4, 8, 37.4, 33.8, 35.6, TRIM)
K.box(door, "DoorFrame", -9, 9, 36, 37.4, 33.8, 35.6, TRIM)
deco(K.box(door, "DoorPanel", -6.75, 6.75, 10.7, 19.3, 34.6, 34.95, DOOR))
deco(K.box(door, "DoorPanel", -6.75, 6.75, 23.4, 32.9, 34.6, 34.95, DOOR))
deco(K.part(door, "Knob", Vector3.new(2.3, 2.3, 2.3), CFrame.new(5.4, 22, 35.3), YELLOW, nil, K.Ball))
K.box(door, "Step", -12, 12, 0, 4, 31, 41, RED)
K.brick(door, 0, 4, 36, 24, 4, 8, BLUE, 4, 1)

-- Feet: a two-brick stack under each corner of the room (red under yellow on the left, blue under green on the right);
-- their studs are inside the room's floor, so plain boxes
local feet = K.module("Feet")
for _, x in ipairs({ -29, 29 }) do
	for _, z in ipairs({ -28, 28 }) do
		K.box(feet, "Foot", x - 4, x + 4, 0, 4, z - 4, z + 4, x < 0 and RED or BLUE)
		K.box(feet, "Foot", x - 4, x + 4, 4, 8, z - 4, z + 4, x < 0 and YELLOW or GREEN)
	end
end

-- The four ruler stilts (7 x 4, y 48..120) with a kraft collar at the foot and top; dark ticks every 1.6 studs down the
-- left edge of each ruler's front face, every 4th stud a long one (today's 0.8-stud ticks minus the shortest; 0.3 tall:
-- thinner ones drop out on screen from across the street)
local rulers = K.module("Rulers")
for _, x in ipairs({ -32, 32 }) do
	for _, z in ipairs({ -31, 31 }) do
		K.box(rulers, "Ruler", x - 3.5, x + 3.5, 48, 120, z - 2, z + 2, RULER, "wood")
		for _, y in ipairs({ 48, 117 }) do K.box(rulers, "Collar", x - 4, x + 4, y, y + 3, z - 3.5, z + 3.5, CARD, "smooth") end
		for i = 4, 86 do -- ticks under the collars are left out
			if i % 2 == 0 or i % 5 == 0 then
				local y, len = 48 + i * 0.8, i % 5 == 0 and 3 or 2
				deco(K.box(rulers, "Tick", x - 3, x - 3 + len, y - 0.15, y + 0.15, z + 2, z + 2.15, TICK))
			end
		end
	end
end

return K.finish()
