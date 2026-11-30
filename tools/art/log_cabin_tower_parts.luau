--!nocheck
-- Town rebuild batch 6: the log cabin tower from plain parts + the shared materials, instead of 7 sculpted pieces with
-- their own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewLogCabinTower
-- at PLACE, door facing +Z. Sizes from a ray every stud on each wall of today's tower in Studio (2026-11-30): round
-- logs 11 thick stacked 11 apart; front and back logs (x -35..35, centres z +-23.5) at y 11, 22 .. 154, side logs
-- (z -30..30, centres x +-28.5) half a log lower at y 5.5 .. 148.5, so the ends cross at the corners; cut ends lighter.
-- Three 22 x 24 windows up the front, two 18 x 22 on each side, none at the back; red door on yellow and blue steps;
-- a 49-degree cardboard roof (ridge front to back, 81 x 70.7) over log gables.
local PLACE = CFrame.new(5700, 0.6, 7800)
K.start("NewLogCabinTower", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, per channel, two steps: logs, roof, frames, glass and
-- door within ~6%); the lighter cut ends matched in the close-up. Steps and knob are K.C's.
local LOG, ENDS, ROOF = Color3.fromRGB(241, 170, 99), Color3.fromRGB(255, 194, 113), Color3.fromRGB(226, 164, 97)
local CREAM, GLASS = Color3.fromRGB(211, 196, 156), Color3.fromRGB(16, 98, 164)
local DOOR, GROOVE, KNOB = Color3.fromRGB(195, 30, 20), Color3.fromRGB(115, 14, 9), K.C.yellow
local function deco(p) p.CanCollide = false; return p end
-- corrugated cut edges: today's read as a light edge. The kit's white "thin" strip (also at Transparency 0.45, batch 6
-- review) still read as a dark brown line in town: its fluted picture averages dark. A plain light kraft strip instead.
local EDGE = Color3.fromRGB(240, 200, 135) -- warm kraft, as today's cut edge
local function cut(p) p.Color = EDGE; p.Material = Enum.Material.Cardboard; p.MaterialVariant = "FFP Cardboard Smooth"; return deco(p) end
local R, FZ, SX = 5.65, 23.5, 28.5 -- log radius (a hair over 5.5: touching logs showed sky through the seam), front/back log centre plane, side log centre plane
local ALONG_Z = CFrame.Angles(0, math.pi / 2, 0) -- a cylinder's axis X -> Z

-- LOGS: 14 a wall; every log end gets a lighter cut-end disc (a hair smaller, so a thin ring of log shows round it)
local logs = K.module("Logs")
for k = 1, 14 do
	local y = 11 * k
	for _, z in ipairs({ FZ, -FZ }) do
		K.part(logs, "Log", Vector3.new(70, 2 * R, 2 * R), CFrame.new(0, y, z), LOG, "wood", K.Cyl)
		for _, x in ipairs({ -35.05, 35.05 }) do
			deco(K.part(logs, "LogEnd", Vector3.new(0.2, 2 * R - 0.6, 2 * R - 0.6), CFrame.new(x, y, z), ENDS, "smooth", K.Cyl))
		end
	end
	y = 11 * k - 5.5
	for _, x in ipairs({ SX, -SX }) do
		K.part(logs, "Log", Vector3.new(60, 2 * R, 2 * R), CFrame.new(x, y, 0) * ALONG_Z, LOG, "wood", K.Cyl)
		for _, z in ipairs({ -30.05, 30.05 }) do
			deco(K.part(logs, "LogEnd", Vector3.new(0.2, 2 * R - 0.6, 2 * R - 0.6), CFrame.new(x, y, z) * ALONG_Z, ENDS, "smooth", K.Cyl))
		end
	end
end
-- a ceiling over the top logs, so the attic under the eaves is closed from below
K.box(logs, "Ceiling", -SX, SX, 153, 155, -FZ, FZ, LOG, "wood")

-- ROOF: two cardboard slabs 1.5 thick, outer faces from the eaves (x +-40.5, y 153.4) to the ridge (0, 200.3), with
-- the corrugated cut edge showing on their ends and eaves
local roof = K.module("Roof")
local RIDGE, EAVE, HW, D, T = 200.3, 153.4, 40.5, 70.7, 1.5
local th = math.atan2(RIDGE - EAVE, HW)
local L = math.sqrt(HW * HW + (RIDGE - EAVE) ^ 2)
local TUCK = 0.25
for _, s in ipairs({ -1, 1 }) do
	-- each slab stops 0.25 short of the ridge: at full length its inner top corner poked through the other slab as a
	-- pale line along the ridge (review); shorter, both corners tuck under and the crease reads plain
	local tilt = CFrame.new(s * HW / 2, (RIDGE + EAVE) / 2, 0) * CFrame.Angles(0, 0, -s * th) * CFrame.new(s * TUCK / 2, -T / 2, 0)
	K.part(roof, "RoofSlope", Vector3.new(L - TUCK, T, D), tilt, ROOF, "card")
	for _, z in ipairs({ -D / 2 - 0.1, D / 2 + 0.1 }) do
		cut(K.part(roof, "Corrugated", Vector3.new(L - TUCK, T, 0.2), tilt * CFrame.new(0, 0, z), EDGE, "thin"))
	end
	cut(K.part(roof, "Corrugated", Vector3.new(0.2, T, D), tilt * CFrame.new(s * ((L - TUCK) / 2 + 0.1), 0, 0), EDGE, "thin"))
end

-- GABLES: a log-coloured triangle filling each end under the roof, three logs in front of it, each as long as fits
-- under the slope (today's are cut along the roof line)
local gable = K.module("Gables")
local under = RIDGE - T / math.cos(th) -- the roof's underside at the ridge
local slope = math.tan(th)
local gh = under - 154
local ghw = gh / slope
for _, z in ipairs({ FZ, -FZ }) do
	K.part(gable, "Gable", Vector3.new(2, gh, ghw), CFrame.fromMatrix(Vector3.new(ghw / 2, 154 + gh / 2, z), Vector3.zAxis, Vector3.yAxis), LOG, "wood", nil, "WedgePart")
	K.part(gable, "Gable", Vector3.new(2, gh, ghw), CFrame.fromMatrix(Vector3.new(-ghw / 2, 154 + gh / 2, z), -Vector3.zAxis, Vector3.yAxis), LOG, "wood", nil, "WedgePart")
	for _, y in ipairs({ 165, 176, 187 }) do
		local half = (RIDGE - 0.2 - y - R) / slope -- the log's top stays inside the roof slab at its ends
		K.part(gable, "Log", Vector3.new(2 * half, 2 * R, 2 * R), CFrame.new(0, y, z), LOG, "wood", K.Cyl)
	end
end

-- WINDOWS: thin cream frames laid on the log fronts, blue glass set back inside them (deeper boxes read as chunky
-- cream blocks with bulges in every groove between logs; today's look like flat plates)
local win = K.module("Windows")
local BACK = 5.5 -- from the log centre plane to the back of the frames: the log fronts
local function window(cf, w, h, b, out, glassOut) -- cf: wall frame at the window centre on the log centre plane
	local d = out - BACK
	for _, sx in ipairs({ -1, 1 }) do
		deco(K.part(win, "Frame", Vector3.new(b, h, d), cf * CFrame.new(sx * (w - b) / 2, 0, BACK + d / 2), CREAM))
		deco(K.part(win, "Frame", Vector3.new(w - 2 * b, b, d), cf * CFrame.new(0, sx * (h - b) / 2, BACK + d / 2), CREAM))
	end
	deco(K.part(win, "Pane", Vector3.new(w - 2 * b, h - 2 * b, glassOut - BACK + 1), cf * CFrame.new(0, 0, (BACK - 1 + glassOut) / 2), GLASS))
end
for _, y in ipairs({ 52, 92, 132 }) do window(K.front(0, y, FZ), 22, 24, 2.2, 7, 6.1) end
for _, y in ipairs({ 64, 112 }) do
	window(K.right(SX, y, 0), 18, 22, 2, 7, 6)
	window(K.left(-SX, y, 0), 18, 22, 2, 7, 6)
end

-- DOOR: red, four planks, gold knob, in a cream frame; a yellow step on a wider blue one (plain, no studs, as today's)
local door = K.module("Door")
K.box(door, "Door", -9, 9, 8, 33.5, FZ + BACK - 0.5, 31, DOOR) -- a plate on the log fronts: deeper, its sides showed red in the grooves
for _, x in ipairs({ -4.5, 0, 4.5 }) do deco(K.box(door, "Plank", x - 0.2, x + 0.2, 9, 33, 31, 31.1, GROOVE)) end
deco(K.part(door, "Knob", Vector3.new(2, 2, 2), CFrame.new(6.3, 18, 31.6), KNOB, nil, K.Ball))
for _, x in ipairs({ -9.75, 9.75 }) do deco(K.box(door, "DoorFrame", x - 0.75, x + 0.75, 8, 35, FZ + BACK, 32, CREAM)) end
deco(K.box(door, "DoorFrame", -9, 9, 33.5, 35, FZ + BACK, 32, CREAM))
K.box(door, "Step", -12, 12, 0, 4, FZ, 38, K.C.blue)
K.box(door, "Step", -11, 11, 4, 8.05, FZ, 36, K.C.yellow)

K.root.WorldPivot = PLACE -- else the model takes a roof slab's tilt as its pivot
return K.finish()
