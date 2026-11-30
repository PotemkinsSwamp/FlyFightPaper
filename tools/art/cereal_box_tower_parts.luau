--!nocheck
-- Town rebuild batch 4: the cereal-box tower from plain parts + the shared kit, instead of 16 sculpted pieces with
-- their own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewCerealBoxTower
-- at PLACE in the same frame as today's copy from tools/art/town_measure.luau (door facing +Z; the box sits off the
-- origin, x -46.5..50.5, z -36.7..20.3, as today's). Sizes from a ray every stud on each wall and a ray every 2 studs
-- down onto the top of today's tower (2026-11-30): the box, the open top and its four flaps, the window grids (three
-- single windows a row on the front, one on each side, a triple window at the back), the door and the toy-brick step.
-- Today's box is plain kraft cardboard (no printed front), so nothing is left out for print.
local PLACE = CFrame.new(5700, 0.6, 4300)
K.start("NewCerealBoxTower", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel). Walls, flaps, yellow are K.C's
-- (within 3%); the cream tape reads brighter than K.C's (x1.1-1.2), the glass darker (two steps), the plate bluer.
local CARD, CREAM, GLASS = K.C.card, Color3.fromRGB(225, 205, 173), Color3.fromRGB(6, 50, 122)
local RED, BLUE, YELLOW = Color3.fromRGB(203, 28, 18), Color3.fromRGB(8, 84, 183), K.C.yellow -- red: the brick water tower's toy red
local RIDGE = CARD:Lerp(Color3.new(), 0.15) -- the fold line round the top reads a little darker than the walls

local XL, XR, ZB, ZF = -46.5, 50.5, -36.7, 20.3 -- the walls
local FLOOR, TOP = 211, 222.5 -- the floor inside the open top, the top of the walls

-- The box: solid up to the floor inside the open top, then four thin walls; the fold ridge round it below the top;
-- cream tape posts on the four corners (a wider foot at the ground)
local body = K.module("Body")
K.box(body, "Box", XL, XR, 0, FLOOR, ZB, ZF, CARD, "smooth")
K.box(body, "RimFront", XL, XR, FLOOR, TOP, ZF - 2, ZF, CARD, "smooth")
K.box(body, "RimBack", XL, XR, FLOOR, TOP, ZB, ZB + 2, CARD, "smooth")
K.box(body, "RimLeft", XL, XL + 2, FLOOR, TOP, ZB + 2, ZF - 2, CARD, "smooth")
K.box(body, "RimRight", XR - 2, XR, FLOOR, TOP, ZB + 2, ZF - 2, CARD, "smooth")
K.box(body, "Ridge", XL - 0.6, XR + 0.6, 209, 211, ZB - 0.6, ZF + 0.6, RIDGE, "smooth")
for _, x in ipairs({ XL, XR }) do
	for _, z in ipairs({ ZB, ZF }) do
		local sx, sz = x > 0 and 1 or -1, z > 0 and 1 or -1
		local function post(name, y0, y1, w, out)
			K.box(body, name, math.min(x - sx * w, x + sx * out), math.max(x - sx * w, x + sx * out), y0, y1,
				math.min(z - sz * w, z + sz * out), math.max(z - sz * w, z + sz * out), CREAM)
		end
		post("Post", 0, TOP + 0.3, 5.5, 0.9) -- 0.9 out: clears the ridge; 0.3 over the rim: level tops flicker
		post("PostFoot", 0, 13, 7, 1.3)
	end
end

-- Windows: brown cardboard frames 1 out round dark blue glass set back level with the wall (today's glass sits in a
-- recess), a cream tape block on every frame corner. Frames are sticks so the recess shows; side borders bx, top and
-- bottom by, mullions 4 wide at the x's in `mull` (the back's triple windows: one glass behind three openings).
local win = K.module("Windows")
local function window(cf, w, h, bx, by, mull)
	K.part(win, "Glass", Vector3.new(w - 2 * bx + 0.4, h - 2 * by + 0.4, 0.4), cf * CFrame.new(0, 0, -0.15), GLASS).Reflectance = 0.05
	local function stick(x, y, sw, sh) K.part(win, "Frame", Vector3.new(sw, sh, 1), cf * CFrame.new(x, y, 0.5), CARD, "smooth") end
	stick(0, h / 2 - by / 2, w, by)
	stick(0, -h / 2 + by / 2, w, by)
	local xs = { -w / 2 + bx / 2, w / 2 - bx / 2 }
	stick(xs[1], 0, bx, h - 2 * by)
	stick(xs[2], 0, bx, h - 2 * by)
	local tx = { -w / 2 + 2, w / 2 - 2 }
	for _, x in ipairs(mull or {}) do stick(x, 0, 4, h - 2 * by); table.insert(tx, x) end
	for _, x in ipairs(tx) do
		for _, y in ipairs({ -h / 2 + 2, h / 2 - 2 }) do
			K.part(win, "Tab", Vector3.new(4, 4, 1.2), cf * CFrame.new(x, y, 1.1), CREAM)
		end
	end
end
-- front: three a row on five floors, the door under the middle column
for _, y in ipairs({ 52, 88.5, 124.5, 160, 195 }) do
	for _, x in ipairs({ -26, 2, 31 }) do window(K.front(x, y, ZF), 21, 24, 3.5, 3.5) end
end
-- sides: one a row on five floors
for _, y in ipairs({ 44, 83, 120.5, 157, 194.5 }) do
	window(K.right(XR, y, -8.5), 22, 25, 3, 3)
	window(K.left(XL, y, -8.5), 22, 25, 3, 3)
end
-- back: a triple window on five floors (one frame round three panes)
for _, y in ipairs({ 43.5, 81.5, 120, 156, 194.5 }) do window(K.back(2.5, y, ZB), 65, 26, 3.75, 3.5, { -10.25, 10.25 }) end

-- Door: red door with a yellow knob in a cream frame; the step is a yellow toy brick (red studs) on a blue plate
local door = K.module("Door")
K.box(door, "Door", -8, 10, 9.5, 33, ZF, ZF + 0.3, RED)
K.box(door, "Knob", 5.5, 7.5, 20, 23, ZF + 0.3, ZF + 0.8, YELLOW)
K.box(door, "DoorFrame", -10.5, -8, 9.5, 33, ZF, ZF + 1.2, CREAM)
K.box(door, "DoorFrame", 10, 12.5, 9.5, 33, ZF, ZF + 1.2, CREAM)
K.box(door, "DoorFrame", -10.5, 12.5, 33, 36, ZF, ZF + 1.2, CREAM)
K.box(door, "Plate", -14, 16, 0, 5.5, ZF, 39.7, BLUE)
K.brick(door, 2, 5.5, 28.75, 24, 4, 16.9, YELLOW, 5, 3)
for _, p in ipairs(door:GetChildren()) do if p.Name == "Stud" then p.Color = RED end end

-- The four flaps of the open top, each a thin card hinged on the top of its wall and opened out as today's
local flaps = K.module("Flaps")
local function flap(hinge, tip, axis, w)
	local vZ = (tip - hinge).Unit
	hinge -= vZ -- 1 stud into the rim: no gap shows at the hinge
	local vY = vZ:Cross(axis)
	if vY.Y < 0 then vY = -vY end
	local c = (hinge + tip) / 2
	K.part(flaps, "Flap", Vector3.new(w, 1, (tip - hinge).Magnitude), CFrame.fromMatrix(c, vY:Cross(vZ), vY), CARD, "card")
end
flap(Vector3.new(2, TOP, ZF), Vector3.new(2, 227.8, 48.7), Vector3.xAxis, 90) -- front: nearly flat
flap(Vector3.new(3, TOP, ZB), Vector3.new(3, 250, -48.7), Vector3.xAxis, 84) -- back: nearly upright
flap(Vector3.new(XL, TOP, -8), Vector3.new(-71.5, 238.5, -8), Vector3.zAxis, 55) -- left: 33 degrees
flap(Vector3.new(XR, TOP, -8), Vector3.new(72, 245.5, -8), Vector3.zAxis, 55) -- right: 47 degrees

return K.finish()
