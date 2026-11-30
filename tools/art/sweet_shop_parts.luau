--!nocheck
-- Town rebuild batch 5: the sweet shop from plain parts + the shared kit, instead of 8 sculpted pieces with their own
-- pictures. Run after tools/art/town_kit.luau (see its header). Builds Workspace.PilotCompare.NewSweetShop at PLACE in
-- the same frame as today's copy from tools/art/town_measure.luau (door facing +Z). Sizes from a ray every stud on each
-- wall of today's shop, a 1-stud height map from above and a half-stud scan of its lollipop (2026-11-30): a two-floor
-- kraft card shop on a card base, quoins and pale bricks on the walls, a red-and-cream striped awning with scalloped
-- edges over an open shop window full of sweets and a red door, a hanging cupcake sign, a blue band, arched upper
-- windows with red flower boxes, a corrugated cornice, toy bricks on every corner, two blue chimneys, bunting on the
-- back parapet and a big swirl lollipop on a stand. The lollipop is today's shape kept (no plain part makes the
-- rounded disc): see "Lollipop".
local PLACE = CFrame.new(6800, 0.6, 6400)
K.start("NewSweetShop", PLACE)

-- Colours: started from the scissors gate house next door, then matched on screen in town (same camera, today's vs
-- new, scaled per channel; review 5): today's kraft a warm orange like its neighbours', its roof deck paler (it faces up
-- into the classroom light), its base a warm wood brown, its band and chimneys a deeper blue, its reds brighter; the
-- lollipop a warm cream. Up-facing and big round faces are Plastic (SmoothPlastic shines like a balloon).
local CARD, CREAM = Color3.fromRGB(242, 166, 84), Color3.fromRGB(223, 207, 163)
local DECK, BASE = Color3.fromRGB(255, 189, 105), Color3.fromRGB(228, 168, 110)
local RED, BLUE, YELLOW, GREEN = Color3.fromRGB(240, 16, 14), K.C.blue, Color3.fromRGB(229, 194, 24), K.C.green
local DEEPBLUE, LOLLY = Color3.fromRGB(6, 74, 124), Color3.fromRGB(232, 215, 176)
local PALE = Color3.fromRGB(245, 192, 135) -- the quoins and pale bricks: only a little lighter than the walls
local INSIDE = Color3.fromRGB(165, 140, 100) -- the room seen through today's open windows (a muted beige)
local WOOD, DARKWOOD = Color3.fromRGB(205, 150, 95), Color3.fromRGB(140, 90, 50)
local WHITE, INK, GREY = Color3.fromRGB(240, 236, 225), K.C.ink, Color3.fromRGB(150, 150, 150)
local function deco(p) p.CanCollide = false; return p end
local function decoAll(m) for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end end

-- THE SHOP: walls x -41.9..35.5, back z -24.3; ground floor front z 18.9 (y 3..42), upper floor front z 17.9 (y 44.5..64)
local X0, X1, ZB, ZF1, ZF2 = -41.9, 35.5, -24.3, 18.9, 17.9
local body = K.module("Body")
K.box(body, "Base", -47.4, 39.5, 0, 3, -31.3, 28.4, BASE).Material = Enum.Material.Plastic
-- ground floor round the open shop window (x -35..11, y 8.5..29, 19 deep)
K.box(body, "Walls", X0, -35, 3, 42, ZB, ZF1, CARD, "smooth")
K.box(body, "Walls", 11, X1, 3, 42, ZB, ZF1, CARD, "smooth")
K.box(body, "Walls", -35, 11, 3, 8.5, ZB, ZF1, CARD, "smooth")
K.box(body, "Walls", -35, 11, 29, 42, ZB, ZF1, CARD, "smooth")
K.box(body, "Walls", -35, 11, 8.5, 29, ZB, 0, CARD, "smooth")
K.box(body, "Band", X0 - 0.6, X1 + 0.6, 42, 44.5, ZB - 0.6, ZF1 + 0.6, DEEPBLUE)
K.box(body, "Walls", X0, X1, 44.5, 64, ZB, ZF2, CARD, "smooth")
-- red foot band (back and sides; under the shop window at the front) with pale bricks in it
local foot = K.module("Foot")
K.box(foot, "FootBand", -37, 30, 3, 8.5, ZB - 0.25, ZB, RED)
K.box(foot, "FootBand", X1, X1 + 0.25, 3, 8.5, -19.5, 13, RED)
K.box(foot, "FootBand", X0 - 0.25, X0, 3, 8.5, -19.5, 13, RED)
K.box(foot, "Stall", -35, 11, 3, 6.3, ZF1, ZF1 + 0.25, RED)
for _, b in ipairs({ { 24, 30 }, { -19.4, -12.6 } }) do K.box(foot, "PaleBrick", b[1], b[2], 3, 8.5, ZB - 0.35, ZB, PALE) end
K.box(foot, "PaleBrick", X1, X1 + 0.35, 3, 8.5, -3, 3, PALE)
K.box(foot, "PaleBrick", X0 - 0.35, X0, 3, 8.5, 4, 10, PALE)
decoAll(foot)

-- quoins: pale blocks wrapping every corner, long and short in turn, and a few pale bricks on the walls
local pale = K.module("PaleBricks")
local corners = { { X0, ZF1, -1, 1 }, { X1, ZF1, 1, 1 }, { X1, ZB, 1, -1 }, { X0, ZB, -1, -1 } } -- x, z, out x, out z
for _, c in ipairs(corners) do
	for i, y in ipairs({ 10, 27, 35.5, 52, 61 }) do
		local zf = (y > 44 and c[4] > 0) and ZF2 or c[2]
		local a, b = (i % 2 == 1) and 7 or 4, (i % 2 == 1) and 4 or 7 -- along x, along z
		local xa, xb = c[1] - c[3] * a, c[1] + c[3] * 0.25
		local za, zb = zf - c[4] * b, zf + c[4] * 0.25
		K.box(pale, "Quoin", math.min(xa, xb), math.max(xa, xb), y, y + 4.5, math.min(za, zb), math.max(za, zb), PALE)
	end
end
for _, b in ipairs({ { -3, 61 }, { 4.5, 36.5 }, { -12, 36.5 }, { 1.5, 18 }, { -16, 12 } }) do -- back
	K.box(pale, "PaleBrick", b[1] - 2.5, b[1] + 2.5, b[2], b[2] + 3, ZB - 0.25, ZB, PALE)
end
for _, b in ipairs({ { 5, 59 }, { -12, 35.5 }, { 2, 14 } }) do K.box(pale, "PaleBrick", X1, X1 + 0.25, b[2], b[2] + 3, b[1] - 2.5, b[1] + 2.5, PALE) end
for _, b in ipairs({ { -14, 60 }, { 8, 35.5 }, { -16, 20 } }) do K.box(pale, "PaleBrick", X0 - 0.25, X0, b[2], b[2] + 3, b[1] - 2.5, b[1] + 2.5, PALE) end
for _, x in ipairs({ -13.5, 7.5 }) do K.box(pale, "PaleBrick", x - 2.5, x + 2.5, 60.5, 63.5, ZF2, ZF2 + 0.25, PALE) end
decoAll(pale)

-- SHOP FRONT: cream sill and frame round the open window, a red door with a window and a cream frame
local shop = K.module("ShopFront")
K.box(shop, "Sill", -37, 14.5, 6.3, 8.6, 17.5, ZF1 + 1.2, CREAM)
K.box(shop, "Frame", -37, -34.6, 6.3, 30.5, ZF1, ZF1 + 1, CREAM)
K.box(shop, "Frame", 11, 14.5, 3, 30.5, ZF1, ZF1 + 1, CREAM)
K.box(shop, "Frame", -37, 30.5, 29, 30.5, ZF1, ZF1 + 1, CREAM)
K.box(shop, "Frame", 28.5, 30.5, 3, 30.5, ZF1, ZF1 + 1, CREAM)
K.box(shop, "Door", 14.5, 28.5, 3, 29, ZF1, ZF1 + 0.4, RED)
K.box(shop, "DoorWindow", 17, 26, 14, 26.5, ZF1 + 0.4, ZF1 + 0.55, INSIDE)
local mat = K.box(shop, "Mat", -36, 12, 3, 3.15, ZF1 + 1.2, 28.2, Color3.fromRGB(205, 30, 24)) -- the red mat: a wide faded smear
mat.Transparency, mat.Material = 0.25, Enum.Material.Plastic
decoAll(shop)

-- the window display: a table with a three-tier cake and little cakes, a shelf of boxes at the back, tins and boxes on
-- the floor, and a red-and-cream checked box with a cream tray of two lollipops (red, blue)
local show = K.module("Display")
local function disc(name, d, h, x, y0, z, color) return K.part(show, name, Vector3.new(h, d, d), CFrame.new(x, y0 + h / 2, z) * K.UP, color, nil, K.Cyl) end
K.box(show, "Table", -32, -3, 13.5, 14.5, 7, 15, DARKWOOD)
for _, x in ipairs({ -31, -4 }) do K.box(show, "TableLeg", x - 0.5, x + 0.5, 8.5, 13.5, 7.5, 8.5, DARKWOOD) end
disc("Cake", 9.5, 3.2, -9.6, 14.5, 11, WHITE); disc("Ribbon", 9.7, 0.9, -9.6, 15.7, 11, RED)
disc("Cake", 7.4, 2.6, -9.6, 17.7, 11, WHITE); disc("Cake", 5.4, 2.4, -9.6, 20.3, 11, WHITE)
K.part(show, "Cherry", Vector3.new(1.6, 1.6, 1.6), CFrame.new(-9.6, 23.3, 11), RED, nil, K.Ball)
K.box(show, "LittleCake", -28.8, -26.2, 14.5, 16.5, 10.7, 13.3, WHITE)
K.box(show, "LittleCake", -23.8, -21.2, 14.5, 16.5, 10.7, 13.3, WHITE)
K.box(show, "LittleCake", -18.8, -16.2, 14.5, 16, 10.7, 13.3, RED)
K.box(show, "ShopBack", -35, 11, 8.5, 29, 0, 0.15, WOOD, "wood") -- the light wooden back of the display
K.box(show, "ShopFloor", -35, 11, 8.5, 8.6, 0, ZF1, WOOD, "wood")
K.box(show, "Shelf", -33, -14, 20.3, 21, 0.15, 4.5, DARKWOOD)
K.box(show, "Box", -31, -27, 21, 24, 0.5, 3.5, YELLOW); K.box(show, "Box", -26, -21.5, 21, 23.5, 0.5, 3.5, RED)
disc("Tin", 5, 4, -30, 8.5, 15.8, YELLOW); disc("Lid", 5.2, 0.7, -30, 12.5, 15.8, RED); disc("Tin", 5, 4.5, -24.3, 8.5, 15.8, BLUE)
K.box(show, "Boxes", -19, -7, 8.5, 11, 13.5, 17, CREAM)
K.box(show, "CheckBox", -2, 7.5, 8.5, 12.5, 10, 14.5, RED)
for _, s in ipairs({ { -0.8, 11.5 }, { 4, 11.5 }, { 1.6, 9.5 }, { 6.4, 9.5 } }) do
	K.box(show, "Check", s[1] - 1.2, s[1] + 1.2, s[2] - 1, s[2] + 1, 14.5, 14.6, CREAM)
end
K.box(show, "Tray", -2, 7.5, 12.5, 13.3, 10, 14, CREAM)
K.part(show, "Sweet", Vector3.new(0.8, 4.4, 4.4), CFrame.new(-0.4, 15.8, 12.5) * K.OUT, RED, nil, K.Cyl)
K.part(show, "Sweet", Vector3.new(0.8, 5.2, 5.2), CFrame.new(4.6, 16.2, 12.5) * K.OUT, BLUE, nil, K.Cyl)
decoAll(show)

-- AWNINGS: stripes (red at both ends) sloping from the wall out to a flap; each flap has a scallop below it (a disc
-- whose top half hides in the flap, so only a round edge shows; the notches between scallops as today's)
local awn = K.module("Awnings")
local function awning(F, x0, x1, n, yTop, z0, D, yV, r, hv)
	local w = (x1 - x0) / n
	for i = 1, n do
		local xc, col = x0 + (i - 0.5) * w, (i % 2 == 1) and RED or CREAM
		local a, b = Vector3.new(xc, yTop, z0), Vector3.new(xc, yV, D - 0.4)
		K.part(awn, "Awning", Vector3.new(w, 0.6, (b - a).Magnitude), F * CFrame.lookAt((a + b) / 2, b), col)
		K.part(awn, "Flap", Vector3.new(w, hv, 0.8), F * CFrame.new(xc, yV - hv / 2, D - 0.4), col)
		K.part(awn, "Scallop", Vector3.new(0.7, 2 * r, 2 * r), F * CFrame.new(xc, yV - r, D - 0.4) * K.OUT, col, nil, K.Cyl)
	end
end
-- front: 9 stripes x -40..31.5, from under the cream top bar (y 40) out to the flap 12.5 out (z 31.4)
awning(K.front(0, 0, ZF1), -40, 31.5, 9, 40, 2.4, 12.5, 35.5, 3.2, 4.2)
K.box(awn, "AwningBar", -40.5, 32, 39.5, 42, ZF1, ZF1 + 2.6, CREAM)
for _, x in ipairs({ -39.2, 30.7 }) do -- wooden braces under its ends
	local a, b = Vector3.new(x, 24, ZF1 + 0.5), Vector3.new(x, 35.3, ZF1 + 10.5)
	K.part(awn, "Brace", Vector3.new(0.8, 0.8, (b - a).Magnitude), CFrame.lookAt((a + b) / 2, b), WOOD, "wood")
end
-- right side, over the ground-floor window: 5 stripes z -6..-24.6
awning(K.right(X1, 0, 0), 6, 24.6, 5, 35.5, 0.3, 6, 31.5, 1.6, 2.1)
decoAll(awn)
for _, p in ipairs(awn:GetChildren()) do
	if p.Name == "Awning" or p.Name == "AwningBar" then p.CanCollide = true; p.Material = Enum.Material.Plastic end
end

-- WINDOWS: arched upper windows (cream frame, the room inside, a cream cross) on red flower boxes; plants at the front
-- and back. Rectangular ground-floor windows on the sides.
local win = K.module("Windows")
local function arch(cf, w, plants)
	local ys, wi = 56, w - 4
	K.part(win, "Frame", Vector3.new(w, ys - 47.5, 0.6), cf * CFrame.new(0, (47.5 + ys) / 2, 0.3), CREAM)
	K.part(win, "Frame", Vector3.new(0.6, w, w), cf * CFrame.new(0, ys, 0.3) * K.OUT, CREAM, nil, K.Cyl)
	K.part(win, "Pane", Vector3.new(wi, ys - 49, 0.2), cf * CFrame.new(0, (49 + ys) / 2, 0.7), INSIDE)
	K.part(win, "Pane", Vector3.new(0.2, wi, wi), cf * CFrame.new(0, ys, 0.7) * K.OUT, INSIDE, nil, K.Cyl)
	K.part(win, "Bar", Vector3.new(1.1, ys + wi / 2 - 49, 0.2), cf * CFrame.new(0, (49 + ys + wi / 2) / 2, 0.9), CREAM)
	K.part(win, "Bar", Vector3.new(wi, 1.1, 0.2), cf * CFrame.new(0, ys - 0.5, 0.9), CREAM)
	K.part(win, "FlowerBox", Vector3.new(w, 3, 2.1), cf * CFrame.new(0, 46.5, 1.05), RED)
	if plants then
		for _, x in ipairs({ -2.6, 2.6 }) do K.part(win, "Plant", Vector3.new(2.8, 2.8, 2.8), cf * CFrame.new(x, 49.3, 1.2), GREEN, nil, K.Ball) end
	end
end
for _, x in ipairs({ -24, -3, 18.5 }) do arch(K.front(x, 0, ZF2), 14, true) end
for _, x in ipairs({ 11.5, -20 }) do arch(K.back(x, 0, ZB), 14, true) end
arch(K.right(X1, 0, -3.2), 13, false)
arch(K.left(X0, 0, -2.5), 13, false)
local function rect(cf, w, h, yc)
	K.window(win, cf * CFrame.new(0, yc, 0), w, h, CREAM, INSIDE, 2, 0.8)
	K.part(win, "Bar", Vector3.new(1.1, h - 4, 0.2), cf * CFrame.new(0, yc, 1.05), CREAM)
	K.part(win, "Bar", Vector3.new(w - 4, 1.1, 0.2), cf * CFrame.new(0, yc, 1.05), CREAM)
end
rect(K.right(X1, 0, -13.5), 12, 20.5, 19.25)
rect(K.left(X0, 0, -6), 13, 19, 22.5)
decoAll(win)

-- BACK DOOR: a card door in a cream frame with a yellow knob
local bd = K.module("BackDoor")
K.box(bd, "DoorFrame", 2, 17.5, 3, 29.5, ZB - 0.8, ZB, CREAM)
K.box(bd, "Door", 4, 15.5, 3, 28, ZB - 1.1, ZB - 0.8, Color3.fromRGB(190, 125, 70), "smooth")
K.part(bd, "Knob", Vector3.new(1.8, 1.8, 1.8), CFrame.new(13.5, 15.5, ZB - 1.6), YELLOW, nil, K.Ball)
decoAll(bd)

-- TOY BRICKS on every corner: at the foot, at the band (green with yellow knobs, a small brick on top) and on the roof
-- (green; the back two with a red round brick on top)
local br = K.module("Bricks")
K.brick(br, -40.75, 3, 18.45, 7.5, 5, 8.9, BLUE, 2, 2); K.brick(br, -40.75, 8, 18.5, 4.5, 2.5, 5, YELLOW, 1, 2)
K.brick(br, 34.25, 3, 18.2, 6.5, 5, 10.4, YELLOW, 2, 2); K.brick(br, 34.25, 8, 16, 4.5, 2.5, 5, BLUE, 1, 2)
K.brick(br, -41.2, 3, -23.4, 6.4, 5, 6.8, GREEN, 2, 2); K.brick(br, -41.2, 8, -23.4, 4.5, 2.5, 4.5, BLUE, 1, 1)
K.brick(br, 33.75, 3, -24, 7.5, 5, 6, GREEN, 2, 1); K.brick(br, 33.75, 8, -23.2, 4.5, 2.5, 4.5, BLUE, 1, 1)
-- the front two: a small blue block with a thin green plate and a brick on top, one yellow knob on its front (today's);
-- the back two: a green brick with yellow knobs
for _, b in ipairs({ { -40.5, YELLOW }, { 34.2, RED } }) do
	K.brick(br, b[1], 39.5, 17.5, 4.8, 4.5, 5, BLUE, 1, 1)
	K.box(br, "Plate", b[1] - 2.5, b[1] + 2.5, 44, 44.8, 14.9, 20.1, GREEN)
	K.brick(br, b[1], 44.8, 17.5, 4, 2.5, 4, b[2], 2, 1)
	K.part(br, "Knob", Vector3.new(0.6, 2.2, 2.2), CFrame.new(b[1], 41.75, 20.3) * K.OUT, YELLOW, nil, K.Cyl)
end
for _, b in ipairs({ { 33.65, -22.75, 1, nil }, { -40.5, -22.75, -1, YELLOW } }) do
	K.brick(br, b[1], 38.5, b[2], 6.3, 6, 6.6, GREEN, 2, 2)
	if b[4] then K.brick(br, b[1], 44.5, b[2], 4.6, 3, 4.6, b[4], 2, 1) end
	K.part(br, "Knob", Vector3.new(0.6, 2.6, 2.6), CFrame.new(b[1] + b[3] * 3.45, 41.5, b[2]), YELLOW, nil, K.Cyl)
	K.part(br, "Knob", Vector3.new(0.6, 2.6, 2.6), CFrame.new(b[1], 41.5, b[2] - 3.6) * K.OUT, YELLOW, nil, K.Cyl)
end
K.brick(br, -39.75, 67, 16.75, 7, 4, 7.5, GREEN, 2, 2)
K.brick(br, 32.75, 67, 16.75, 7.5, 4, 7.5, GREEN, 2, 2)
for _, x in ipairs({ -39.5, 32.5 }) do
	K.brick(br, x, 67, -21.5, 7, 4, 7, GREEN, 2, 2)
	K.part(br, "RoundBrick", Vector3.new(3.5, 5.5, 5.5), CFrame.new(x, 72.85, -21.5) * K.UP, RED, nil, K.Cyl)
end
for _, p in ipairs(br:GetChildren()) do if p.Name ~= "Brick" then deco(p) end end

-- HANGING SIGN at the front-right corner: a black rod with a yellow knob, a red ring round a cream face, a cupcake on
-- both faces
local sign = K.module("Sign")
K.part(sign, "Rod", Vector3.new(11.5, 0.9, 0.9), CFrame.new(41.25, 39.5, 20.9), INK, nil, K.Cyl)
K.part(sign, "RodKnob", Vector3.new(2.4, 2.4, 2.4), CFrame.new(47.2, 39.5, 20.9), YELLOW, nil, K.Ball)
for _, x in ipairs({ 37, 43.4 }) do K.part(sign, "Link", Vector3.new(0.4, 2.2, 0.4), CFrame.new(x, 38.2, 20.5), INK) end
K.part(sign, "SignRing", Vector3.new(2.6, 13.5, 13.5), CFrame.new(40.2, 31, 20.5) * K.OUT, RED, nil, K.Cyl)
K.part(sign, "SignFace", Vector3.new(2.8, 10, 10), CFrame.new(40.2, 31, 20.5) * K.OUT, CREAM, nil, K.Cyl)
-- the cupcake goes right through the sign, so it shows on both faces: a red cup, white icing, a red cherry
K.part(sign, "Cup", Vector3.new(4.4, 3.2, 3.2), CFrame.new(40.2, 28.6, 20.5), RED)
K.part(sign, "Icing", Vector3.new(3.2, 4.8, 4.8), CFrame.new(40.2, 31.4, 20.5) * K.OUT, WHITE, nil, K.Cyl)
K.part(sign, "Cherry", Vector3.new(3.2, 1.7, 1.7), CFrame.new(40.2, 34.2, 20.5) * K.OUT, RED, nil, K.Cyl)
decoAll(sign)

-- DRAINPIPE down the back-right corner with a blue head
local pipe = K.module("Pipe")
K.part(pipe, "Pipe", Vector3.new(58, 2.8, 2.8), CFrame.new(35.4, 32, -26) * K.UP, INK, nil, K.Cyl)
for _, y in ipairs({ 20, 48 }) do K.part(pipe, "Collar", Vector3.new(1, 3.6, 3.6), CFrame.new(35.4, y, -26) * K.UP, INK, nil, K.Cyl) end
K.box(pipe, "PipeHead", 33.4, 37.4, 59, 66, -28.2, ZB, DEEPBLUE)

-- ROOF: the corrugated cornice is the deck; low card parapets on the sides and back, a plank at the front-left, two
-- blue chimneys (the front one with a grey cap on dark legs, the back one open), bunting on two posts
local roof = K.module("Roof")
K.ledge(roof, -43.6, 36.8, 64, 67, -25.6, 20.4, DECK, 2.2, 65.5)
K.box(roof, "Parapet", -42.6, -40.2, 67, 71, -18, 13, CARD, "smooth")
K.box(roof, "Parapet", 33.4, 35.8, 67, 71, -18, 13, CARD, "smooth")
K.box(roof, "Parapet", -36, 29, 67, 71, ZB, -20, CARD, "smooth")
K.box(roof, "Plank", -36, -14, 67, 71, 13.5, 16, CARD, "smooth")
K.box(roof, "Chimney", -35, -24, 67, 79, 2, 10.5, DEEPBLUE)
for _, x in ipairs({ -32.5, -27 }) do deco(K.box(roof, "CapLeg", x - 0.5, x + 0.5, 79, 82.5, 4, 8.5, INK)) end
K.box(roof, "ChimneyCap", -33.5, -25.5, 82.5, 84, 2.5, 10, GREY)
K.box(roof, "Chimney", -35, -22, 67, 78, -22, -13.5, DEEPBLUE)
deco(K.box(roof, "ChimneyHole", -33.5, -23.5, 78, 78.15, -20.5, -15, Color3.fromRGB(45, 32, 24)))
for _, x in ipairs({ -6.5, 22.5 }) do
	K.part(roof, "Post", Vector3.new(10.5, 1.5, 1.5), CFrame.new(x, 72.25, -22) * K.UP, Color3.fromRGB(150, 100, 55), "wood", K.Cyl)
	deco(K.part(roof, "PostKnob", Vector3.new(2.2, 2.2, 2.2), CFrame.new(x, 77.9, -22), Color3.fromRGB(150, 100, 55), nil, K.Ball))
end
deco(K.part(roof, "String", Vector3.new(44, 0.3, 0.3), CFrame.new(0.5, 76.6, -22), INK, nil, K.Cyl))
-- ten flags, red and cream in turn, each a downward triangle of two wedges
for i = 0, 9 do
	local xc, w, h, top = -19.8 + i * 4.4, 3.4, 4, 76.5
	local col = (i % 2 == 0) and RED or CREAM
	deco(K.part(roof, "Flag", Vector3.new(0.2, h, w / 2), CFrame.fromMatrix(Vector3.new(xc - w / 4, top - h / 2, -22), Vector3.zAxis, -Vector3.yAxis), col, nil, nil, "WedgePart"))
	deco(K.part(roof, "Flag", Vector3.new(0.2, h, w / 2), CFrame.fromMatrix(Vector3.new(xc + w / 4, top - h / 2, -22), -Vector3.zAxis, -Vector3.yAxis), col, nil, nil, "WedgePart"))
end

-- LOLLIPOP: today's topper piece (the round disc on two little legs and a stand), stripped of its pictures, plain cream.
-- The red swirl is plain parts on both faces: six arms curving clockwise from the centre out (thin boxes a
-- stud long along each arm, leaning back with the face; they stop a stud short of the rim, where it rounds off), and the stand gets a wooden board over it.
local lolly = K.module("Lollipop")
local TOWN = CFrame.new(-869.0, 0.6, -74.9) * CFrame.Angles(0, -math.rad(-180) + math.pi, 0)
for _, p in ipairs(workspace.Arena.CityToys:GetChildren()) do
	if p:IsA("MeshPart") and p.Name == "sweet-shop/8-topper" and not p:GetAttribute("Rebuilt") then
		local q = p:Clone()
		for _, c in ipairs(q:GetDescendants()) do
			if c:IsA("SurfaceAppearance") or c:IsA("Decal") or c:IsA("Texture") then c:Destroy() end
		end
		q.TextureID = ""
		q.CFrame = PLACE * TOWN:Inverse() * p.CFrame
		q.Name = "Lollipop"; q.Color = LOLLY; q.Material = Enum.Material.Plastic; q.MaterialVariant = ""
		q.Parent = lolly
	end
end
K.box(lolly, "Stand", -2.8, 12.3, 67, 69.8, -0.8, 14, WOOD, "wood")
local CX, CY, RF = 8.6, 88.75, 15.6
local RMAX, WF = 16.4, 0.95 -- no corner near the rim (17: corners past ~16.5 showed outside it as red slivers); arm width (red as wide as cream, measured on a straight shot)
-- the band's angle (degrees) at f = r / RF, measured on a straight shot of today's: it curves hard near the middle and
-- straightens towards the rim, about 110 degrees clockwise in all
local function theta(f) return 91.5 - 173.3 * f + 66.7 * f * f end
local function dtheta(r) return math.rad(math.abs(-173.3 + 133.4 * r / RF)) / RF end -- turn per stud outwards
-- each face is flat to r 11, leans back 0.27 a stud to r 16, then rounds off over the rim (scan of today's disc)
local function slope(r, side) return side * (r <= 11 and 0 or r <= 16 and -0.27 or -1.9) end
local function zFace(r, side)
	local d = 0.27 * math.clamp(r - 11, 0, 5) + 1.9 * math.max(0, r - 16)
	return side > 0 and 7 - d or 0.6 + d * 0.93
end
local function normal(r, radial, side) return (Vector3.new(0, 0, side) - radial * slope(r, side) * side).Unit end
local RS = { 0.5, 2 }
for r = 3, 16 do table.insert(RS, r) end
table.insert(RS, 16.3) -- past this the rim rounds off too fast: a flat piece there stood out like a flag
for k = 0, 5 do
	for _, side in ipairs({ 1, -1 }) do
		-- both faces swirl clockwise outwards as seen from their own side (the back one is the front's mirror image)
		local function at(r)
			local t = math.rad(side > 0 and theta(r / RF) or 180 - theta(r / RF)) + k * math.rad(60)
			local radial = Vector3.new(math.cos(t), math.sin(t), 0)
			return Vector3.new(CX + r * math.cos(t), CY + r * math.sin(t) * 0.96, zFace(r, side)) + normal(r, radial, side) * (side > 0 and 0.6 or 0.7) -- clear of the disc's relief
		end
		for i = 1, #RS - 1 do
			local a, b, rm = at(RS[i]), at(RS[i + 1]), (RS[i] + RS[i + 1]) / 2
			-- an arm is 1/12 of the turn wide measured across it (narrower where it runs round, not out)
			local w = WF * 2 * math.pi * rm / 12 * math.cos(math.atan(rm * dtheta(rm)))
			local along = (b - a).Unit
			local radial = Vector3.new((a.X + b.X) / 2 - CX, (a.Y + b.Y) / 2 - CY, 0).Unit
			-- the width stays across the face (a gentle lean even near the rim, or a piece running down the rim turns edge-on)
			local across = normal(math.min(rm, 15), radial, side):Cross(along).Unit
			local s0, s1 = -0.3, (b - a).Magnitude + (i < #RS - 1 and 0.3 or 0) -- along the arm from a, 0.6 overlap
			local function worst(e)
				local m = 0
				for _, sa in ipairs({ -1, 1 }) do
					local c = a + along * e + across * sa * w / 2
					m = math.max(m, Vector3.new(c.X - CX, (c.Y - CY) / 0.96, 0).Magnitude)
				end
				return m
			end
			while s1 > s0 + 0.5 and worst(s1) > RMAX do s1 -= 0.2 end
			local p = K.part(lolly, "Swirl", Vector3.new(w, 0.2, s1 - s0), CFrame.fromMatrix(a + along * (s0 + s1) / 2, across, along:Cross(across)), RED)
			p.Material = Enum.Material.Plastic
		end
	end
end
for _, p in ipairs(lolly:GetChildren()) do if p.Name == "Swirl" then deco(p) end end

return K.finish()
