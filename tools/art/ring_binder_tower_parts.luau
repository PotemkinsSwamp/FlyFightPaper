--!nocheck
-- Town rebuild batch 5: the ring binder tower from plain parts + the shared materials, instead of 16 sculpted pieces with
-- their own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.
-- NewRingBinderTower at PLACE, door facing +Z. A blue ring binder stands on end: front and back covers, the spine on -X
-- (cream label, three windows, a cream hinge strip by the front), the cream page block showing on +X between the
-- cover edges, a blue lid in two halves and two open silver rings on top. Front: four floors of four windows, two
-- ground windows, a red door and toy-brick steps. Sizes measured in Studio from today's tower (a ray every stud on
-- each wall, 2026-11-30): covers x -65.2..65, z +-45, lid 238.6..240.6, window grid, door, steps, ring loop and feet.
-- The rings are the toy on top: today's tube loop is built as short cylinders with balls at the joints; the loop stays
-- open (players fly through it).
local PLACE = CFrame.new(3500, 0.6, 5700)
K.start("NewRingBinderTower", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, per channel, two steps; every kind within ~6%).
-- Today's covers are glossy plastic and the pages pale, so both are plain plastic (as the open book hall); the
-- binder's teal-navy, its teal glass and the silver rings are its own (no K.C colour is near them).
local COVER, FRAME = Color3.fromRGB(4, 76, 133), Color3.fromRGB(6, 80, 138)
local PAGE, SILL = Color3.fromRGB(240, 222, 168), Color3.fromRGB(240, 212, 150)
local GLASS, RING = Color3.fromRGB(80, 165, 187), Color3.fromRGB(160, 164, 170) -- steel grey on Roblox metal (Alan 2026-11-30: the pale silver read as plastic)
local DOOR, PANEL = Color3.fromRGB(215, 32, 20), Color3.fromRGB(185, 12, 8)
-- step bricks: today's red is the door's (K.C.red read 25% dark), its blue and green lighter and bluer than K.C's
local RED, BLUE, YELLOW, GREEN = DOOR, Color3.fromRGB(8, 105, 171), K.C.yellow, Color3.fromRGB(21, 140, 85)
local function deco(p) p.CanCollide = false; return p end

-- Body: covers on the front and back, the page block between, the spine on -X (its last 16 studs by the front are the
-- cream hinge strip: the page block showing), the lid in two halves on top with a dark seam between
local TOP = 238.6
local body = K.module("Body")
K.box(body, "FrontCover", -65.2, 65, 0, TOP, 43, 45, COVER)
K.box(body, "BackCover", -65.2, 65, 0, TOP, -45, -43, COVER)
K.box(body, "Pages", -62.7, 63, 0, TOP, -43, 43, PAGE)
K.box(body, "Spine", -65.2, -62.7, 0, TOP, -43, 25, COVER)
K.box(body, "SpineEdge", -64.7, -62.7, 0, TOP, 41, 43, COVER)
K.box(body, "Lid", -65.2, 0, TOP, TOP + 2, -45, 45, COVER)
K.box(body, "Lid", 0, 65, TOP, TOP + 2, -45, 45, COVER)
deco(K.box(body, "LidSeam", -0.2, 0.2, TOP + 2, TOP + 2.08, -45, 45, Color3.fromRGB(2, 25, 80)))
deco(K.box(body, "Label", -65.7, -65.2, 175, 217, -34, 20, PAGE))

-- Windows: blue frames proud 1.5 with a cross of glazing bars and a cream sill under each
local win = K.module("Windows")
local function window(cf, w, h, sillW, sillOut)
	K.window(win, cf, w, h, FRAME, GLASS, 2, 1.5)
	deco(K.part(win, "Bar", Vector3.new(1, h - 4, 0.3), cf * CFrame.new(0, 0, 1.9), FRAME))
	deco(K.part(win, "Bar", Vector3.new(w - 4, 0.8, 0.3), cf * CFrame.new(0, 0, 1.9), FRAME))
	K.part(win, "Sill", Vector3.new(sillW, 2, sillOut), cf * CFrame.new(0, -h / 2 - 1, sillOut / 2), SILL)
end
for f = 0, 3 do
	for _, x in ipairs({ -43.2, -14.2, 14.8, 43.8 }) do window(K.front(x, 90.5 + 40 * f, 45), 20, 25, 21, 2.5) end
end
for _, x in ipairs({ -43.2, 43.8 }) do window(K.front(x, 30.5, 45), 20, 29, 21, 2.5) end
for f = 0, 2 do window(K.left(-65.2, 65.5 + 40 * f, 0), 18, 21, 20, 2) end

-- Door: red, two raised panels and a yellow knob, in a thin cream frame
local door = K.module("Door")
K.box(door, "Door", -12.2, 12.8, 10, 52, 45, 45.5, DOOR)
for _, y in ipairs({ { 14, 27 }, { 33, 47 } }) do deco(K.box(door, "Panel", -9.2, 9.8, y[1], y[2], 45.5, 46, PANEL)) end
deco(K.part(door, "Knob", Vector3.new(3, 3, 3), CFrame.new(-7.7, 31, 46.5), YELLOW, nil, K.Ball))
K.box(door, "DoorFrame", -14.2, -12.2, 10, 53.5, 45, 46.5, SILL)
K.box(door, "DoorFrame", 12.8, 14.8, 10, 53.5, 45, 46.5, SILL)
K.box(door, "DoorFrame", -14.2, 14.8, 52, 53.5, 45, 46.5, SILL)

-- Steps: a green plate, a yellow 5-stud brick, and a blue brick under a red one-stud brick at each end
local steps = K.module("Steps")
K.box(steps, "Plate", -21.2, 20.8, 0, 4, 45, 57, GREEN)
K.brick(steps, -0.2, 4, 50, 30, 4, 10, YELLOW, 5, 1)
for _, s in ipairs({ { -21.2, -15.2, -17.2 }, { 14.8, 20.8, 16.8 } }) do
	K.box(steps, "Brick", s[1], s[2], 4, 8, 45, 53, BLUE) -- beside the yellow, under the red brick's outer end
	K.brick(steps, s[3], 8, 49, 8, 4, 8, RED, 1, 1)
end

-- Rings: two silver loops standing along Z at x -29.7 and 30.3 (as today's), tube 4.5 thick on the centre line
-- z = 42.5 cos t, y = 270 + 27.5 sin t from t -58 to 238 degrees, each end bending down into a two-step foot plate
local rings = K.module("Rings")
local TUBE, N = 4.5, 24
local function tube(a, b) -- a cylinder from a to b (and a ball at b)
	local d = b - a
	K.part(rings, "Tube", Vector3.new(d.Magnitude, TUBE, TUBE), CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0), RING, "steel", K.Cyl)
	K.part(rings, "Joint", Vector3.new(TUBE, TUBE, TUBE), CFrame.new(b), RING, "steel", K.Ball)
end
for _, x in ipairs({ -29.7, 30.3 }) do
	local function at(t) return Vector3.new(x, 270 + 27.5 * math.sin(t), 42.5 * math.cos(t)) end
	local t0, t1 = math.rad(-58), math.rad(238)
	local prev = Vector3.new(x, 243, 17)
	K.part(rings, "Joint", Vector3.new(TUBE, TUBE, TUBE), CFrame.new(prev), RING, "steel", K.Ball)
	for i = 0, N do
		local p = at(t0 + (t1 - t0) * i / N)
		tube(prev, p); prev = p
	end
	tube(prev, Vector3.new(x, 243, -17))
	for _, z in ipairs({ -17, 17 }) do
		K.box(rings, "Foot", x - 6.5, x + 6.5, TOP + 2, 242, z - 6, z + 6, RING, "steel")
		K.box(rings, "Foot", x - 5, x + 5, 242, 243, z - 4.5, z + 4.5, RING, "steel")
	end
end

return K.finish()
