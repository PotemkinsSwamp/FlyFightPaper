--!nocheck
-- Town rebuild batch 2: the open book hall from plain parts + the shared materials, instead of 8 sculpted pieces with
-- their own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewOpenBookHall
-- at PLACE, door facing +Z. A blue hardback lies open face down as a tent along Z: two cover boards sloping 33 degrees,
-- a round spine on top, a red ribbon over the -X cover; both ends are cream page fans (pages near the covers stand out
-- further than the middle), the front with a red door, three toy-brick steps and three windows, the back with three
-- windows. Sizes measured in Studio from today's hall (a ray every stud on each wall, 2026-11-30): cover lines
-- x = 1 +- (91.9 - 0.65 y), cover ends z -96.9 / 89.3, page walls z -88.4 / 81.3, page depths per degree from the apex.
local PLACE = CFrame.new(3500, 0.6, 2900)
K.start("NewOpenBookHall", PLACE)

-- Colours matched on screen in town (same camera, today's vs new, per channel; lessons: match colours in town). Today's
-- cover is glossy and its pages pale, so both are plain plastic (the cardboard and paper pictures greyed and darkened
-- them); the door, ribbon and top step are a brighter red than K.C's, the glass a brighter blue, the bottom step the
-- cover's deep blue and the middle step a more orange yellow, as today's.
local COVER, PAGE, GLASS = Color3.fromRGB(2, 42, 155), Color3.fromRGB(215, 198, 175), Color3.fromRGB(0, 81, 178)
local DOOR, RIBBON = Color3.fromRGB(240, 10, 10), Color3.fromRGB(190, 8, 8)
local RED, BLUE, YELLOW = DOOR, Color3.fromRGB(3, 36, 152), Color3.fromRGB(232, 182, 30)
local function deco(p) p.CanCollide = false; return p end
local function dark(c, k) return Color3.new(c.R * k, c.G * k, c.B * k) end
local LINE = dark(PAGE, 0.935) -- one page gap a side: today's page fans read as plain paper (batch 2 review)
local FRAME = Color3.fromRGB(240, 225, 195) -- window and door frames, lighter than the pages (review)
local GLINT = Color3.fromRGB(100, 155, 230) -- today's panes show one light streak

local CX = 1 -- the book's middle line (today's hall is 1 stud off its origin)
local SLOPE = math.rad(33)
local ZF, ZB = 89.3, -96.9 -- front and back ends of the covers and spine
local T = 4.5 -- cover board thickness

-- Covers: two boards, outer faces on x = CX +- (91.9 - 0.65 y), from below the ground up into the spine
local book = K.module("Book")
local Y0, Y1 = -2, 124
local len = (Y1 - Y0) / math.cos(SLOPE)
for _, s in ipairs({ -1, 1 }) do
	local ym = (Y0 + Y1) / 2
	local xo = CX + s * (91.9 - 0.65 * ym)
	local c = CFrame.new(xo - s * math.cos(SLOPE) * T / 2, ym - math.sin(SLOPE) * T / 2, (ZF + ZB) / 2) * CFrame.Angles(0, 0, s * SLOPE)
	K.part(book, "Cover", Vector3.new(T, len, ZF - ZB), c, COVER)
end
-- Spine: a round tube along the top (top at y 136)
local SY, SR = 124, 12
K.part(book, "Spine", Vector3.new(ZF - ZB, 2 * SR, 2 * SR), CFrame.new(CX, SY, (ZF + ZB) / 2) * K.OUT, COVER, nil, K.Cyl)

-- Pages: a cream block between the covers (two wedges, apex at y 133) with a fan on each end. Bands of pages near the
-- covers stand out from the end wall (measured per degree from the apex); one thin darker line a side.
local PY = 133
local HB = 0.65 * PY -- half base on the ground
local pages = K.module("Pages")
local zw = { front = 81.3, back = -88.4 }
for _, s in ipairs({ -1, 1 }) do
	K.part(pages, "PageBlock", Vector3.new(zw.front - zw.back, PY, HB), CFrame.fromMatrix(Vector3.new(CX + s * HB / 2, PY / 2, (zw.front + zw.back) / 2), Vector3.new(0, 0, s), Vector3.yAxis), PAGE, nil, nil, "WedgePart")
end
-- bands: outer angle, inner angle, how far the band stands out from the end wall (front, back)
local BANDS = { { 33, 29.5, 5.3, 3.4 }, { 29.5, 26, 4, 2.4 }, { 26, 22.5, 2.7, 1.6 }, { 22.5, 19, 1.5, 0.9 } }
local function ray(s, deg, width, z0, z1, color, name, kind)
	local a = math.rad(deg)
	local L = (PY + 3) / math.cos(a) -- down to below the ground
	local c = CFrame.new(CX + s * math.sin(a) * L / 2, PY - math.cos(a) * L / 2, (z0 + z1) / 2) * CFrame.Angles(0, 0, s * a)
	return K.part(pages, name, Vector3.new(width, L, math.abs(z1 - z0)), c, color, kind)
end
local function standout(deg, back)
	for _, b in ipairs(BANDS) do if deg <= b[1] and deg > b[2] then return back and b[4] or b[3] end end
	return 0
end
for _, e in ipairs({ { "front", 1 }, { "back", -1 } }) do
	local w, dir = zw[e[1]], e[2]
	for _, s in ipairs({ -1, 1 }) do
		for _, b in ipairs(BANDS) do
			local a0, a1 = math.rad(b[1]), math.rad(b[2])
			local width = PY * (math.tan(a0) - math.tan(a1)) * math.cos((a0 + a1) / 2)
			ray(s, (b[1] + b[2]) / 2, width, w - dir * 0.5, w + dir * (dir > 0 and b[3] or b[4]), PAGE, "PageBand")
		end
		local z = w + dir * standout(12, dir < 0) -- 12 degrees: clear of the upper window, behind the door frame
		deco(ray(s, 12, 0.3, z - dir * 0.2, z + dir * 0.15, LINE, "PageLine"))
	end
end

-- Ribbon: a red bookmark down the -X cover (z -26..9), over the spine, a short tab on the +X side, its end curled at
-- the foot
local ribbon = K.module("Ribbon")
local RZ0, RZ1 = -26, 9
do
	local ym = (Y0 + Y1) / 2 + 2
	local xo = CX - (91.9 - 0.65 * ym)
	deco(K.part(ribbon, "Ribbon", Vector3.new(0.8, len - 4, RZ1 - RZ0), CFrame.new(xo - math.cos(SLOPE) * 0.3, ym + math.sin(SLOPE) * 0.3, (RZ0 + RZ1) / 2) * CFrame.Angles(0, 0, -SLOPE), RIBBON))
	for _, deg in ipairs({ -45, -15, 15 }) do -- round the spine top
		local a = math.rad(deg)
		-- Plastic, not SmoothPlastic: these face up and SmoothPlastic mirrors the cream classroom, so they read salmon pink
		-- (review; a darker red, the kit's cardboard and Roblox fabric did not fix it)
		deco(K.part(ribbon, "Ribbon", Vector3.new(SR * 0.55, 0.8, RZ1 - RZ0), CFrame.new(CX + math.sin(a) * (SR + 0.3), SY + math.cos(a) * (SR + 0.3), (RZ0 + RZ1) / 2) * CFrame.Angles(0, 0, -a), RIBBON)).Material = Enum.Material.Plastic
	end
	K.box(ribbon, "RibbonEnd", CX - 91.9 + 0.65 * 6 - 1, CX - 91.9 + 0.65 * 6 + 5, 0, 12, RZ0 - 1, RZ1 + 4, RIBBON)
end

-- Front: door (red, cream frame, yellow knob) on three toy-brick steps; windows in thick cream frames
local front = K.module("Front")
local FW = zw.front
local function studs(m, x0, x1, n, y, z, color)
	local d = (x1 - x0) / n
	for i = 1, n do
		deco(K.part(m, "Stud", Vector3.new(1.8, 3.5, 3.5), CFrame.new(x0 + (i - 0.5) * d, y + 0.9, z) * K.UP, color, nil, K.Cyl))
	end
end
deco(K.box(front, "DoorFrame", -13, 16.5, 18, 64.5, FW - 0.3, FW + 1.5, FRAME)) -- 3 wide each side and on top
deco(K.box(front, "Door", -10, 13.5, 18, 61.5, FW + 1.5, FW + 1.8, DOOR))
deco(K.part(front, "Knob", Vector3.new(2.4, 2.4, 2.4), CFrame.new(10.5, 39, FW + 2.4), YELLOW, nil, K.Ball))
K.box(front, "Step", -21.5, 24.5, 0, 6, FW - 0.3, 96.8, BLUE); studs(front, -21.5, 24.5, 8, 6, 94.3, BLUE)
K.box(front, "Step", -21.5, 24.5, 6, 12, FW - 0.3, 91.8, YELLOW); studs(front, -21.5, 24.5, 8, 12, 89.3, YELLOW)
K.box(front, "Step", -15.5, 20.5, 12, 18, FW - 0.3, 87.8, RED); studs(front, -15.5, 20.5, 6, 18, 85.3, RED)
-- a window with a frame 3 wide and one light streak across the pane ("/", kept inside it)
local function window(m, cf)
	K.window(m, cf, 16, 18.5, FRAME, GLASS, 3, 2)
	deco(K.part(m, "Glint", Vector3.new(1, 8, 0.2), cf * CFrame.new(0, 0, 2.35) * CFrame.Angles(0, 0, math.rad(-40)), GLINT))
end
for _, w in ipairs({ { -25.5, 43.25 }, { 26, 43.25 }, { 1, 81 } }) do window(front, K.front(w[1], w[2], FW)) end
-- Back: three windows, the same frames
local back = K.module("Back")
for _, w in ipairs({ { 23.5, 43.25 }, { -23, 43.25 }, { 1.5, 81.25 } }) do window(back, K.back(w[1], w[2], zw.back)) end
for _, m in ipairs({ front, back }) do
	for _, p in ipairs(m:GetChildren()) do if p.Name == "Frame" or p.Name == "Pane" then deco(p) end end
end

return K.finish()
