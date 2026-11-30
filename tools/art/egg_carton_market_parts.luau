--!nocheck
-- Town rebuild batch 5: the egg-carton market from plain parts + the shared kit, instead of 8 sculpted pieces with
-- their own pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewEggCartonMarket
-- at PLACE in the same frame as today's copy from tools/art/town_measure.luau (door facing +Z). Sizes from a ray every
-- stud on each wall, a top-down height map and straight-on shots of each side (2026-11-30): a cardboard box with four
-- cream shop fronts (blue windows, a red, blue, yellow and green door, striped awnings, a toy plate step askew at each
-- door), toy-brick stacks on the corners, double windows on the back, two windows a side, cream tape, and on the lid
-- today's egg carton (15 cups; kept: no plain part makes the cups, and today they are all one shape).
local PLACE = CFrame.new(5700, 0.6, 7100)
K.start("NewEggCartonMarket", PLACE)
local function plastic(p) p.Material = Enum.Material.Plastic; return p end -- up-facing tops: SmoothPlastic reads pale

-- Colours matched on screen in town (same camera, today's vs new, scaled per channel)
local CARD = Color3.fromRGB(222, 192, 160) -- today's walls read a pale grey-tan, not K.C's orange kraft
local GROOVE = CARD:Lerp(Color3.new(), 0.3)
local CREAM, GLASS, PULP = Color3.fromRGB(238, 218, 166), Color3.fromRGB(0, 66, 184), Color3.fromRGB(222, 192, 164)
local TEAL, JOINT = Color3.fromRGB(0, 109, 113), Color3.fromRGB(90, 70, 50) -- its own: the bottom corner brick; brick joints
local RED, BLUE, YELLOW, GREEN = Color3.fromRGB(200, 12, 10), Color3.fromRGB(8, 76, 186), Color3.fromRGB(240, 193, 22), Color3.fromRGB(15, 99, 30)

local X0, X1, Z0, Z1 = -72.1, 72.1, -43.9, 39.4 -- walls
local TOP = 33.4 -- the walls' top, under the lid plate

-- The box, a ledge under the lid and the lid plate (a rounded rectangle, its edge the lid's lip)
local body = K.module("Body")
K.box(body, "Wall", X0, X1, 0, TOP, Z0, Z1, CARD, "smooth")
K.box(body, "Ledge", X0 - 1, X1 + 1, 32, TOP, Z0 - 1, Z1 + 1, CARD, "smooth")
local LX, LZ0, LZ1, R = 75.05, -46.9, 42.3, 4
K.box(body, "Lid", -LX + R, LX - R, TOP, 35.2, LZ0, LZ1, PULP, "smooth")
K.box(body, "Lid", -LX, LX, TOP, 35.2, LZ0 + R, LZ1 - R, PULP, "smooth")
for _, x in ipairs({ -LX + R, LX - R }) do for _, z in ipairs({ LZ0 + R, LZ1 - R }) do
	K.part(body, "Lid", Vector3.new(35.2 - TOP, 2 * R, 2 * R), CFrame.new(x, (TOP + 35.2) / 2, z) * K.UP, PULP, "smooth", K.Cyl)
end end

-- the four faces: u along the wall seen from outside, a frame on the wall surface at (u, y) with +Z out
local faces = {
	front = function(u, y) return K.front(u, y, Z1) end,
	back = function(u, y) return K.back(-u, y, Z0) end,
	right = function(u, y) return K.right(X1, y, -u) end,
	left = function(u, y) return K.left(X0, y, u) end,
}
local function flat(m, name, face, u0, u1, y0, y1, out, t, color) -- a flat piece t thick, its face `out` proud
	return K.part(m, name, Vector3.new(u1 - u0, y1 - y0, t), faces[face]((u0 + u1) / 2, (y0 + y1) / 2) * CFrame.new(0, 0, out - t / 2), color)
end
-- a cream window frame proud `out` round recessed glass (side borders bx, bottom/top by0/by1, a mullion if mw)
local win = K.module("Windows")
local function window(face, uc, w, y0, y1, bx, by0, by1, mw, out)
	local u0, u1 = uc - w / 2, uc + w / 2
	flat(win, "Frame", face, u0, u0 + bx, y0, y1, out, out, CREAM)
	flat(win, "Frame", face, u1 - bx, u1, y0, y1, out, out, CREAM)
	flat(win, "Frame", face, u0 + bx, u1 - bx, y0, y0 + by0, out, out, CREAM)
	flat(win, "Frame", face, u0 + bx, u1 - bx, y1 - by1, y1, out, out, CREAM)
	if mw then flat(win, "Frame", face, uc - mw / 2, uc + mw / 2, y0 + by0, y1 - by1, out, out, CREAM) end
	flat(win, "Pane", face, u0 + bx, u1 - bx, y0 + by0, y1 - by1, 0.2, 0.2, GLASS).Reflectance = 0.12
end
for _, u in ipairs({ -49.9, -16.4, 16.4, 49.9 }) do window("back", u, 27.6, 9.8, 29.6, 1.7, 2.6, 1.9, 1.9, 0.6) end
for _, face in ipairs({ "left", "right" }) do
	for _, z in ipairs({ -20.4, 15 }) do window(face, face == "left" and z or -z, 23.5, 11, 30, 2.6, 2, 2, nil, 1) end
end

-- Grooves between the shops and beside the corner bricks (front and back) and down the middle of each side: thin darker lines
local grooves = K.module("Grooves")
for _, face in ipairs({ "front", "back" }) do
	for _, u in ipairs({ -66.9, -32.6, 0, 32.6, 66.9 }) do flat(grooves, "Groove", face, u - 0.6, u + 0.6, 4, 32, 0.05, 0.1, GROOVE) end
end
for _, face in ipairs({ "left", "right" }) do
	local u = face == "left" and -2.4 or 2.4
	flat(grooves, "Groove", face, u - 0.5, u + 0.5, 12, 30, 0.05, 0.1, GROOVE)
end
for _, p in ipairs(grooves:GetChildren()) do p.CanCollide = false end

-- Shops: a cream panel (proud 1) round two recessed blue windows and the door; striped awning; a toy plate step askew
local shops = K.module("Shops")
-- shop centre, colour, step yaw, awning centre and width (today's awnings sit a little right; the green one runs to
-- the corner bricks, stopping short of them), the colour of the awning's right end cap (today's green awning has a red one)
local SHOPS = { { -49.3, RED, -14, -47.6, 28 }, { -16, BLUE, 9, -14.6, 28 }, { 16, YELLOW, -8, 16.2, 29.3 }, { 49.3, GREEN, 4, 51.4, 29.8, RED } }
for _, s in ipairs(SHOPS) do
	local c, col = s[1], s[2]
	local function panel(u0, u1, y0, y1) flat(shops, "Panel", "front", c + u0, c + u1, y0, y1, 1, 1, CREAM) end
	panel(-14.25, 14.25, 20.3, 22.2) -- top rail
	panel(-14.25, -3.3, 5, 7.4); panel(3.3, 14.25, 5, 7.4) -- bottom rails either side of the door
	panel(-14.25, -12.9, 7.4, 20.3); panel(-4.6, -3.3, 7.4, 20.3); panel(3.3, 4.6, 7.4, 20.3); panel(12.9, 14.25, 7.4, 20.3)
	for _, u in ipairs({ -8.75, 8.75 }) do flat(shops, "Pane", "front", c + u - 4.15, c + u + 4.15, 7.4, 20.3, 0.5, 0.5, GLASS).Reflectance = 0.12 end
	flat(shops, "Door", "front", c - 3.3, c + 3.3, 0, 20.3, 1.2, 1.2, col)
	K.part(shops, "Knob", Vector3.new(0.6, 1.6, 1.6), K.front(c + 1.9, 10, Z1 + 1.5) * K.OUT, CREAM, nil, K.Cyl)
	-- awning (chunky, as today's): a cream slope with coloured stripes and a straight round tube along its front edge
	-- (window and door tops show under it), 7 stripes starting and ending in the shop's colour
	local aw = K.module("Awning")
	aw.Parent = shops
	local ac, W, n = s[4], s[5], 7
	local slope = CFrame.new(ac, 29.25, 42.65) * CFrame.Angles(0.6055, 0, 0) -- from (y 31.5, z 39.4) down to (y 27, z 45.9)
	K.part(aw, "Awning", Vector3.new(W, 0.5, 7.9), slope, CREAM)
	for i = 1, n do
		local x, sw = ac - W / 2 + (i - 0.5) * W / n, W / n
		local sc = (i % 2 == 1) and col or CREAM
		if i % 2 == 1 then K.part(aw, "Stripe", Vector3.new(sw, 0.6, 7.95), slope * CFrame.new(x - ac, 0, 0), col) end
		K.part(aw, "Tube", Vector3.new(sw, 3.4, 3.4), CFrame.new(x, 25.9, 45.2), sc, nil, K.Cyl)
	end
	for _, e in ipairs({ { -1, col }, { 1, s[6] or col } }) do -- closed triangular ends
		K.part(aw, "End", Vector3.new(0.5, 4.5, 6.5), CFrame.new(ac + e[1] * (W / 2 - 0.25), 29.25, 42.65) * CFrame.Angles(0, math.pi, 0), e[2], nil, nil, "WedgePart")
	end
	for _, p in ipairs(aw:GetChildren()) do plastic(p) end
	-- step: a 4 x 2 toy plate lying askew in front of the door
	local st = CFrame.new(c + 0.5, 0, 43.65) * CFrame.Angles(0, math.rad(s[3]), 0)
	plastic(K.part(shops, "Plate", Vector3.new(10, 2.8, 6.5), st * CFrame.new(0, 1.4, 0), col))
	for i = 1, 4 do for j = 1, 2 do
		plastic(K.part(shops, "Stud", Vector3.new(0.8, 1.6, 1.6), st * CFrame.new(-5 + (i - 0.5) * 2.5, 3.2, -3.25 + (j - 0.5) * 3.25) * K.UP, col, nil, K.Cyl))
	end end
end

-- Corner stacks: a cream foot and six toy bricks (teal, green, two yellow, blue, red), a dark core showing the joints
local corners = K.module("Corners")
local BRICKS = { TEAL, GREEN, YELLOW, YELLOW, BLUE, RED }
for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do
	local xa, xb = sx > 0 and 67.6 or -73.6, sx > 0 and 73.6 or -67.6 -- 6 x 6
	local za, zb = sz > 0 and 34.4 or -45.4, sz > 0 and 40.4 or -39.4
	K.box(corners, "Foot", xa - (sx < 0 and 0.5 or 1), xb + (sx > 0 and 0.5 or 1), 0, 5, za - (sz < 0 and 0.5 or 1), zb + (sz > 0 and 0.5 or 1), CREAM, "smooth")
	K.box(corners, "Core", xa + 0.4, xb - 0.4, 5, TOP, za + 0.4, zb - 0.4, JOINT)
	local h = (TOP - 5) / #BRICKS
	for i, col in ipairs(BRICKS) do
		-- no joint between two same-colour bricks (the dark gap there read as a dotted line)
		local g0, g1 = (BRICKS[i - 1] == col) and 0 or 0.12, (BRICKS[i + 1] == col) and 0 or 0.12
		plastic(K.box(corners, "Brick", xa, xb, 5 + (i - 1) * h + g0, 5 + i * h - g1, za, zb, col))
	end
end end

-- Tape: a strap over the lid's edge at three places a side, and on each side's middle a tape under the lid and one at
-- the foot. The kept lid's edge (rays, in a wall frame): the plate's lip 2.9 out at y 33.4-35.2, then a slope from
-- `s` out at y 36.5 going in `k` a stud up to the rim (top y 43.95, 1-1.5 in)
local tape = K.module("Tape")
local function strap(face, u, s, k)
	local function at(y) return Vector3.new(0, y, s - k * (y - 36.5) + 0.2) end
	local a, b = at(35.8), at(43.6)
	local mid, len = (a + b) / 2, (b - a).Magnitude
	local tilt = math.atan2(b.Z - a.Z, b.Y - a.Y) -- lean of the strap from upright, into the lid
	K.part(tape, "Tape", Vector3.new(6, len, 0.3), faces[face](u, mid.Y) * CFrame.new(0, 0, mid.Z) * CFrame.Angles(tilt, 0, 0), CREAM)
	flat(tape, "Tape", face, u - 3, u + 3, 33.2, 35.6, 3.2, 0.4, CREAM) -- on the lip
	plastic(flat(tape, "Tape", face, u - 3, u + 3, 43.95, 44.2, -0.4, 1.5, CREAM)) -- folded onto the rim (up-facing: Plastic)
end
for _, face in ipairs({ "front", "back" }) do for _, u in ipairs({ -58, 0, 58 }) do strap(face, u, face == "front" and 1.53 or 1.41, 0.255) end end
for _, face in ipairs({ "left", "right" }) do
	for _, z in ipairs({ -35, 30.5 }) do strap(face, face == "left" and z or -z, 1.2, 0.31) end
	local u = face == "left" and -2.9 or 2.9
	flat(tape, "Tape", face, u - 3, u + 3, 0, 12, 0.5, 0.5, CREAM)
	flat(tape, "Tape", face, u - 3, u + 3, 30, 32, 0.5, 0.5, CREAM)
	flat(tape, "Tape", face, u - 3, u + 3, 32, TOP, 1.2, 1.2, CREAM)
	flat(tape, "Tape", face, u - 3, u + 3, TOP, 35.6, 3.2, 0.4, CREAM)
end
for _, p in ipairs(tape:GetChildren()) do p.CanCollide = false end

-- The egg carton: today's shape kept (no plain part makes the cups; today the lid's top and all 15 cups are one
-- shape), stripped of its pictures, plain pulp cardboard.
local B = CFrame.new(-640.3, 0.6, 559.6) -- today's centre; yaw -180 leaves no turn
for _, p in (game.ServerStorage:FindFirstChild("TownOld") and game.ServerStorage.TownOld:FindFirstChild("egg-carton-market") or workspace.Arena.CityToys):GetChildren() do
	if p:IsA("MeshPart") and p.Name == "egg-carton-market/8-topper" and not p:GetAttribute("Rebuilt") then
		local q = p:Clone()
		for _, c in q:GetDescendants() do
			if c:IsA("SurfaceAppearance") or c:IsA("Decal") or c:IsA("Texture") then c:Destroy() end
		end
		q.TextureID = ""
		q.CFrame = PLACE * B:Inverse() * p.CFrame
		q.Name = "EggCups"; q.Color = PULP; q.Material = Enum.Material.Cardboard; q.MaterialVariant = "FFP Cardboard Smooth"
		q.Parent = body
	end
end

return K.finish()
