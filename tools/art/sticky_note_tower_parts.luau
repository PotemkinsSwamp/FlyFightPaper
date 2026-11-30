--!nocheck
-- Town rebuild batch 6: the sticky-note tower from plain parts, instead of 6 sculpted pads with their own pictures.
-- Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewStickyNoteTower at PLACE, door
-- facing +Z. Sizes measured in Studio from today's tower (a ray every stud on each wall, 2026-11-30): six square pads of
-- sticky notes 72 x 72, each 31.5 tall, stacked and each turned a few degrees (0, +4, -3, +4, -4, +3, fitted from the
-- wall depth on all four sides); two 15 x 15 windows on every side of every pad (frames 1.5 proud, glass 10 x 10 sunk),
-- the door with two windows and toy-brick steps on the front of the ground pad. Today has no curled corners.
local PLACE = CFrame.new(4600, 0.6, 7800)
K.start("NewStickyNoteTower", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel; lessons: match colours in town).
-- The pads are bright sticky-note paper, so plain colours of their own (no K.C kind fits); Plastic, not SmoothPlastic:
-- a smooth top mirrors the cream classroom and reads pale from above (tissue-box lesson).
local PADS = { -- colour, turn (degrees), window centres along each side (left to right seen from outside)
	{ Color3.fromRGB(224, 193, 8), 0, { -15.5, 14.5 } }, -- yellow ground pad (front: door and its own windows)
	{ Color3.fromRGB(221, 95, 148), 4, { -15, 15 } }, -- pink (on the turned pads the windows sit at +-15 along the
	{ Color3.fromRGB(60, 148, 210), -3, { -15, 15 } }, -- blue  pad's own side; the scan sees them shifted by 36 sin(turn))
	{ Color3.fromRGB(115, 186, 69), 4, { -15, 15 } }, -- green
	{ Color3.fromRGB(229, 124, 13), -4, { -15, 15 } }, -- orange
	{ Color3.fromRGB(215, 189, 8), 3, { -15, 15 } }, -- yellow roof pad (today's a touch less warm)
}
local H, HALF = 31.5, 36 -- pad height, half width
local WINY = { 15.5, 16, 15.5, 16, 15.5, 16 } -- window centre above each pad's foot
-- today's frames read browner and its glass brighter than K.C's card and glass in town (frames 0.86x, glass 1.3x)
local FRAME, GLASS = Color3.fromRGB(180, 137, 88), Color3.fromRGB(4, 75, 185)
local RED, YELLOW, BLUE = Color3.fromRGB(200, 24, 14), Color3.fromRGB(222, 178, 10), Color3.fromRGB(8, 120, 188) -- toy
-- bricks as today's read: a deeper yellow and a lighter blue than K.C's
local function deco(p) p.CanCollide = false; return p end
local function plastic(p) p.Material = Enum.Material.Plastic; return p end

-- a window on a wall frame cf (its centre on the wall, +Z out): four tan bars 1.5 proud round a sunk blue pane
local win = K.module("Windows")
local function window(cf)
	for _, b in ipairs({ { 0, 6.25, 15, 2.5 }, { 0, -6.25, 15, 2.5 }, { -6.25, 0, 2.5, 10 }, { 6.25, 0, 2.5, 10 } }) do
		deco(K.part(win, "Frame", Vector3.new(b[3], b[4], 1.5), cf * CFrame.new(b[1], b[2], 0.75), FRAME))
	end
	deco(K.part(win, "Pane", Vector3.new(10.2, 10.2, 0.2), cf * CFrame.new(0, 0, 0.1), GLASS)).Reflectance = 0.12
end
-- wall frames of a pad (pad frame p): u along the side seen from outside, +Z out of the wall
local SIDES = {
	function(p, u, y) return p * K.front(u, y, HALF) end,
	function(p, u, y) return p * K.right(HALF, y, -u) end,
	function(p, u, y) return p * K.back(-u, y, -HALF) end,
	function(p, u, y) return p * K.left(-HALF, y, u) end,
}

-- The pads: one solid block each, with thin darker sheet lines round its sides (the stacked paper)
local pads = K.module("Pads")
for k, pad in ipairs(PADS) do
	local y0 = (k - 1) * H
	local p = CFrame.new(0, y0, 0) * CFrame.Angles(0, math.rad(pad[2]), 0)
	plastic(K.part(pads, "Pad", Vector3.new(2 * HALF, H, 2 * HALF), p * CFrame.new(0, H / 2, 0), pad[1]))
	local line = pad[1]:Lerp(Color3.new(), 0.08) -- faint: today's sheets are a fine, soft stripe
	for i = 1, 15 do -- a line every 2.0, none at the pad's foot or top
		deco(K.part(pads, "SheetLine", Vector3.new(2 * HALF + 0.16, 0.25, 2 * HALF + 0.16), p * CFrame.new(0, i * H / 16, 0), line))
	end
	for s, side in ipairs(SIDES) do
		if k == 1 and s == 1 then continue end -- the front of the ground pad has the door
		for _, u in ipairs(pad[3]) do window(side(p, u, WINY[k])) end
	end
end

-- Front of the ground pad: two windows, the red door in a tan frame (3 bars from the ground) and a yellow knob
window(K.front(-21.5, 15.5, HALF)); window(K.front(15.5, 15.5, HALF))
local door = K.module("Door")
for _, b in ipairs({ { -12, -8, 0, 26 }, { 2, 5, 0, 26 }, { -8, 2, 23, 26 } }) do
	deco(K.box(door, "DoorFrame", b[1], b[2], b[3], b[4], HALF, HALF + 1.5, FRAME))
end
deco(K.box(door, "Door", -8, 2, 0, 23, HALF, HALF + 0.1, RED))
deco(K.part(door, "Knob", Vector3.new(1.6, 1.6, 1.6), K.front(-0.3, 15, HALF + 0.6), YELLOW, nil, K.Ball))

-- Steps: four 10-wide toy bricks (blue, yellow, yellow, blue) and a red one on top in front of the door
local steps = K.module("Steps")
for i, c in ipairs({ BLUE, YELLOW, YELLOW, BLUE }) do K.brick(steps, -28 + i * 10, 0, HALF + 3.8, 10, 4, 7.6, c) end
K.brick(steps, -3, 4.05, HALF + 2.8, 14, 5, 5.6, RED, 3, 2)
for _, b in ipairs(steps:GetChildren()) do plastic(b) end

return K.finish()
