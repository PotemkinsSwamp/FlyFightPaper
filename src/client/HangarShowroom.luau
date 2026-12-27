-- A closed desk hangar for the menu. The caller owns all planes and camera motion.
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local dress = require(script.Parent.TornPaper).dress
local Shelf = Assets.hangarShelf
local Showroom = {}

type Spot = { cframe: CFrame, size: Vector2 }
type Row = { name: string, filled: number, cells: number, text: string, warn: boolean? }
export type Set = {
	folder: Folder,
	front: (boolean) -> (),
	clipboard: (Instance, Instance, CFrame) -> (Model, Frame, CFrame),
	cameraFor: (number) -> (CFrame, number),
	layout: (number) -> { CFrame },
	slotSize: number,
	names: ({ string }, { [number]: string }?) -> (),
	pick: (number?) -> (),
	tab: ("loadouts" | "presets", { range: boolean? }?) -> (),
	stand: Model, hover: CFrame, heroSize: number,
	stats: (string, { Row }, string?, boolean?) -> (),
	spots: { [string]: Spot },
	step: (number) -> (), sign: (string?) -> (),
}

local V, C, turn, rad, rgb = Vector3.new, CFrame.new, CFrame.Angles, math.rad, Color3.fromRGB
local FRONT = turn(0, math.pi, 0)
local UP = turn(0, 0, math.pi / 2)
local CARD, TIMBER = Enum.Material.Plaster, Enum.Material.Wood
local BALL, ROUND = Enum.PartType.Ball, Enum.PartType.Cylinder
local RED, BLUE, YELLOW = rgb(215, 45, 40), rgb(40, 95, 205), rgb(240, 185, 30)
local HONEY, BIRCH, BRASS = rgb(210, 137, 70), rgb(247, 180, 108), rgb(247, 184, 67)
local PIN = { RED, BLUE, rgb(47, 167, 78), rgb(30, 182, 186), rgb(165, 65, 194), YELLOW }
local GUY_TALL = 13
local STAT_COLOURS = {
	Health = rgb(230, 90, 90), Speed = rgb(80, 140, 230), Climb = rgb(90, 180, 90),
	Swerve = rgb(90, 190, 200), Lift = rgb(245, 150, 60), Weight = rgb(175, 130, 220),
}

-- Workshop parts and stationery, as in HangarWalls.
local function frame(parent, name, x, y, w, h, rotation)
	local f = Instance.new("Frame")
	f.Name, f.BackgroundTransparency, f.BorderSizePixel = name, 1, 0
	f.Position, f.Size, f.Rotation, f.Parent = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), rotation or 0, parent
	return f
end
local function image(parent, name, id, x, y, w, h, rotation)
	local label = Instance.new("ImageLabel")
	label.Name, label.BackgroundTransparency, label.Image = name, 1, id
	label.Position, label.Size, label.Rotation, label.Parent = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), rotation or 0, parent
	return label
end
-- A crayon line under a title (a plain rounded stroke: the crayon cells' pictures carry a dark outline).
local function crayonLine(parent, colour, x, y, w, h)
	local line = frame(parent, "Underline", x, y, w, h)
	line.BackgroundTransparency, line.BackgroundColor3 = 0.1, colour
	local round = Instance.new("UICorner")
	round.CornerRadius, round.Parent = UDim.new(1, 0), line
	return line
end
local function part(parent, name, size, cf, colour, shape, material)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, cf, colour, material or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, true
	p.Parent = parent
	return p
end
local OUT = CFrame.Angles(0, math.rad(90), 0) -- (a cylinder part's axis is its X: this points it out of the board)
-- A chunky round pushpin through `at` (its look out of the board), its head `size` across.
local function pin(parent, at, colour, size)
	part(parent, "PinHead", Vector3.one * size, at * CFrame.new(0, 0, -(0.2 + size * 0.4)), colour, Enum.PartType.Ball).Reflectance = 0.15
	part(parent, "PinNeck", Vector3.new(0.5, size * 0.45, size * 0.45), at * CFrame.new(0, 0, -0.2) * OUT, colour:Lerp(Color3.new(1, 1, 1), 0.25), Enum.PartType.Cylinder)
end
-- A crayon lying along `at`'s X (its tip to your right, facing the board) on two yellow hooks: wax ends, a paper
-- wrapper with two dark bands, a stepped tip. The town's own crayons (crayon-box-tower) are these plain shapes.
local function crayon(parent, at, colour)
	local round = Enum.PartType.Cylinder
	local function ring(name, long, across, x, tint) return part(parent, name, Vector3.new(long, across, across), at * CFrame.new(x, 0, 0), tint or colour, round) end
	ring("CrayonWax", 5.2, 1.4, 0.5)
	ring("CrayonWrap", 3.6, 1.5, 0.7, colour:Lerp(Color3.new(1, 1, 1), 0.3))
	for _, x in { -0.8, 2.2 } do ring("CrayonBand", 0.3, 1.54, x, colour:Lerp(Color3.new(0, 0, 0), 0.45)) end
	for k, across in { 1.1, 0.8, 0.5 } do ring("CrayonTip", 0.4, across, -2.3 - (k - 1) * 0.4) end
	for _, x in { -1.6, 2.4 } do
		part(parent, "Hook", Vector3.new(1.8, 0.4, 0.4), at * CFrame.new(x, -0.95, 0.1) * OUT, YELLOW, round)
		part(parent, "HookLip", Vector3.new(0.4, 0.9, 0.4), at * CFrame.new(x, -0.7, -0.8), YELLOW)
	end
end


local function write(parent, name, text, x, y, w, h, size)
	local label = PaperUI.ink(parent, name, text, x, y, w, h, size)
	label.UIStroke.Thickness = size * 0.009
	label.TextWrapped, label.TextScaled = false, true -- reversing these turns scaling off
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize, cap.Parent = size, label
	return label
end

local function surface(host, p, w, h)
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Adornee, gui.Face = p.Name, p, Enum.NormalId.Front
	gui.SizingMode, gui.CanvasSize = Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(w, h)
	gui.LightInfluence, gui.ResetOnSpawn, gui.ZIndexBehavior = 0.24, false, Enum.ZIndexBehavior.Sibling
	gui.Parent = host
	return gui
end

local function sheet(parent, host, name, at, w, h, px, py)
	local p = part(parent, name, V(w, h, 0.05), at, Color3.new(1, 1, 1))
	p.Transparency = 1
	local gui = surface(host, p, px, py)
	return frame(gui, name, 0, 0, px, py), gui
end

-- A spot's -Z points out of the paper. Its positive X goes left as we read it.
local function spot(at, w, h)
	return { cframe = at, size = Vector2.new(w, h) }
end

local function model(parent, name, pivot)
	local m = Instance.new("Model")
	m.Name, m.WorldPivot, m.Parent = name, pivot, parent
	return m
end

local function lamp(parent, at, reach, power, soft)
	local mount = part(parent, "Fill", V(0.1, 0.1, 0.1), at, BIRCH)
	mount.Transparency = 1
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = rgb(255, 241, 222), reach, power
	light.Shadows = not soft
	light.Parent = mount
end

-- The left shelf holds folding supplies. On the right, short lengths of
-- ribbon unwind from the dowel and the paintbrushes stand bristle-up.
local MINT, APRICOT, LILAC = rgb(106, 167, 148), rgb(215, 145, 100), rgb(162, 143, 177)
local LINEN, SLATE = rgb(225, 206, 165), rgb(101, 110, 119)

local function shelf(parent, at, width, depth)
	part(parent, "Shelf", V(width, 0.35, depth), at * C(0, -0.175, -depth/2), BIRCH, nil, TIMBER)
	for _, x in { -width*0.38, width*0.38 } do
		part(parent, "Cleat", V(0.57, 1.65, 0.42), at * C(x, -1.07, -0.24), HONEY, nil, TIMBER)
		part(parent, "Brace", V(0.42, 0.49, depth*0.86), at * C(x, -1.02, -depth*0.43)
			* turn(rad(28), 0, 0), HONEY, nil, TIMBER)
	end
end

local function cylinder(parent, name, at, height, diameter, tint, material)
	return part(parent, name, V(height, diameter, diameter), at * UP, tint, ROUND, material)
end

local function ovalPart(parent, name, at, size, tint, material)
	local p = part(parent, name, size, at, tint, nil, material)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType, mesh.Parent = Enum.MeshType.Sphere, p
end

local function foldingShelf(parent, wall)
	local ledge = wall * C(0, 0, -0.15)
	shelf(parent, ledge, 13.6, 4.35)
	for i, tint in { MINT, LINEN, APRICOT, LILAC, LINEN, rgb(152, 180, 190) } do
		local tilt = ({ 2, -5, 3, 0, -3, 6 })[i]
		part(parent, "DrawingPaper", V(6.4, 0.16, 3.55), ledge * C(-2.25, i*0.16-0.08, -2.09)
			* turn(0, rad(tilt), 0), tint, nil, CARD)
	end
	local fold = ledge * C(-2.22,1.26,-2.16) * turn(0,rad(68),0)
	part(parent, "PaperKeel", V(0.11,0.61,2.91), fold, LINEN, nil, CARD)
	for side = -1, 1, 2 do
		local wing = fold * turn(0,0,rad(side*18)) * turn(0,0,rad(-side*90)) * C(0,0.77,0)
		part(parent, "TestFold", V(0.085,1.54,3.25), wing, rgb(243,222,177), Enum.PartType.Wedge, CARD)
	end
	local stick = ledge * C(2.53, 0, -2.25)
	cylinder(parent, "GlueStick", stick * C(0, 1.36, 0), 2.72, 1.28, LINEN)
	cylinder(parent, "GlueWrapper", stick * C(0, 1.27, 0), 1.13, 1.32, MINT, CARD)
	cylinder(parent, "GlueCap", stick * C(0, 2.91, 0), 0.64, 1.38, APRICOT)
	local ruler = ledge * C(-1, 3.22, -0.24) * turn(0, 0, rad(-8))
	part(parent, "Ruler", V(10.3, 1.18, 0.18), ruler, BIRCH, nil, TIMBER)
	for i = -9, 9 do
		local h = if i%2 == 0 then 0.51 else 0.28
		part(parent, "Graduation", V(0.075, h, 0.06), ruler * C(i*0.5, (1.18-h)/2, -0.10), rgb(111, 77, 56))
	end
	pin(parent, ruler * C(4.68, -0.06, -0.1), HONEY, 0.38)
end

local function scissors(parent, at)
	-- Twelve short sections leave a real opening in each moulded finger loop.
	local function loop(handle)
		for i = 0, 11 do
			local a, b = i*math.pi/6, (i+1)*math.pi/6
			local u = handle:PointToWorldSpace(V(0.83*math.cos(a), math.sin(a), 0))
			local v = handle:PointToWorldSpace(V(0.83*math.cos(b), math.sin(b), 0))
			part(parent, "ScissorGrip", V(0.30, 0.28, (u-v).Magnitude+0.13),
				CFrame.lookAt((u+v)/2, v, handle.LookVector), MINT)
		end
	end
	for s = -1, 1, 2 do
		local blade = at * turn(0, 0, rad(s*17))
		part(parent, "Shank", V(0.32, 1.45, 0.22), blade * C(0, 0.68, 0), MINT)
		loop(blade * C(-s*0.28, 2.2, 0))
		part(parent, "Blade", V(0.46, 2.53, 0.2), blade * C(0, -1.20, s*0.07), SLATE)
		part(parent, "SafetyTip", V(0.2, 0.46, 0.46), blade * C(0, -2.46, s*0.07) * OUT, SLATE, ROUND)
	end
	pin(parent, at, BRASS, 0.42)
	part(parent, "HangingPeg", V(1.02, 0.4, 0.4), at * C(0.96, 2.79, 0.20) * OUT, BIRCH, ROUND, TIMBER)
end

local function ribbonRack(parent, at)
	local width = 10.4
	part(parent, "BackRail", V(width, 0.89, 0.42), at * C(0,0,0.19), HONEY, nil, TIMBER)
	for s = -1, 1, 2 do
		part(parent, "DowelBracket", V(0.49, 1.25, 2.48), at * C(s*4.68,0,-1.02), BIRCH, nil, TIMBER)
	end
	local rod = at * C(0, 0.24, -1.95)
	part(parent, "Dowel", V(width, 0.41, 0.41), rod, HONEY, ROUND, TIMBER)
	for i, tint in { LILAC, MINT, APRICOT } do
		local reel = rod * C((i-2)*2.82,0,0)
		local length = ({ 2.05, 3.02, 1.54 })[i]
		part(parent, "Ribbon", V(1.56, 1.92, 1.92), reel, tint, ROUND, CARD)
		for _, x in { -0.87, 0.87 } do
			part(parent, "SpoolEnd", V(0.20, 2.41, 2.41), reel * C(x, 0, 0), LINEN, ROUND, TIMBER)
		end
		local drop = reel * C(0, 0, -0.93) * turn(rad(5*i),0,0)
		part(parent, "LooseRibbon", V(1.42, length, 0.09), drop * C(0,-length/2,0), tint, nil, CARD)
		part(parent, "RibbonCurl", V(1.42, 0.78, 0.09), drop * C(0,-length,0)
			* turn(rad(-39),0,0) * C(0,-0.37,0), tint, nil, CARD)
	end
end

local function paintShelf(parent, wall)
	shelf(parent, wall, 11.4, 3.52)
	for i, tint in { APRICOT, MINT, LILAC } do
		local pot = wall * C((i-2)*2.82, 0, -1.66)
		cylinder(parent, "PaintPot", pot * C(0,0.85,0), 1.7, 1.89, tint)
		cylinder(parent, "PotBand", pot * C(0,0.63,0), 0.39, 1.92, LINEN, CARD)
		cylinder(parent, "Lid", pot * C(0,1.74,0), 0.39, 2.02, i==3 and SLATE or LINEN)
		if i == 3 then
			for j, slant in { -12, 15 } do
				local brush = pot * C((j-1.5)*0.53,1.84,0) * turn(rad(j*5),0,rad(slant))
				cylinder(parent, "BrushHandle", brush * C(0,1.64,0), 3.28, 0.27, BIRCH, TIMBER)
				cylinder(parent, "Ferrule", brush * C(0,3.39,0), 0.62, 0.40, SLATE)
				ovalPart(parent, "Bristles", brush * C(0,3.98,0), V(0.52,1.15,0.46), rgb(117,82,56))
			end
		end
	end
end

-- Washi rolls laid on their rims in a shallow wooden trough. The hollow
-- core is built from short arcs, so the shelf wall is visible through it.
local function tapeTray(parent, wall)
	shelf(parent, wall, 10.1, 3.74)
	local tray = wall * C(0,0.24,-1.81)
	part(parent, "TapeTray", V(8.8,0.46,2.92), tray, HONEY, nil, TIMBER)
	for s = -1, 1, 2 do
		part(parent, "TrayLip", V(8.8,0.41,0.18), tray * C(0,0.35,s*1.37), BIRCH, nil, TIMBER)
	end
	for i, tint in { MINT, LILAC, LINEN } do
		local roll = tray * C((i-2)*2.73,1.40,0) * turn(0,rad(30+8*i),0)
		for j = 0, 11 do
			local rim = roll * turn(0,0,rad(30*j)) * C(0,0.92,0)
			part(parent, "Washi", V(0.64,0.56,0.90), rim, tint, nil, CARD)
		end
	end
end

local function craftCorner(parent, bay)
	local left = bay * C(-48, 9.3, 11) * turn(0,-math.pi/2,0)
	foldingShelf(parent, left)
	local right = bay * C(48, 11.2, 11) * turn(0,math.pi/2,0)
	paintShelf(parent, right)
	tapeTray(parent, right * C(-17.25,-3.75,0))
	local reelAt = bay * C(43.32,12.32,0.44) * FRONT
	local reels = model(parent, "RibbonRack", reelAt)
	ribbonRack(reels, reelAt)
	reels:ScaleTo(0.68)
	-- The slivers of door outside the board face the desk camera.
	scissors(parent, bay * C(-43.45, 11.1, 0.56) * FRONT * turn(0,0,rad(-15)))
	local sticker = bay * C(43.32, 27.7, 0.30) * FRONT * turn(0,0,rad(7))
	part(parent, "StickerSheet", V(4.38,5.7,0.14), sticker, LINEN, nil, CARD)
	for i, tint in { MINT, LILAC, APRICOT, MINT, LILAC } do
		local x, y = (i%2-0.5)*1.67, 1.44-math.floor((i-1)/2)*1.51
		part(parent, "DotSticker", V(0.11,1.12,1.12), sticker * C(x,y,-0.10) * OUT, tint, ROUND, CARD)
	end
	pin(parent, sticker * C(0,2.5,-0.12), HONEY, 0.43)

	-- The thumb grip has an open centre. It catches on a peg in the door.
	local palette = bay * C(43.34,17.45,0.35) * FRONT * turn(0,0,rad(23))
	ovalPart(parent, "MixingPalette", palette * C(0.15,-0.18,0), V(4.32,5.45,0.48), BIRCH, TIMBER)
	local thumb = palette * C(-1.49,1.84,0)
	for i = 0, 11 do
		local edge = thumb * turn(0,0,rad(i*30)) * C(0,0.78,0)
		part(parent, "PaletteGrip", V(0.59,0.54,0.29), edge, BIRCH, nil, TIMBER)
	end
	for i, swatch in { MINT, APRICOT, LILAC, rgb(106,144,177), LINEN } do
		local angle = rad(-93 + i*48)
		local x, y = 1.41*math.cos(angle), 1.99*math.sin(angle)
		ovalPart(parent, "PaintDab", palette * C(x,y,-0.17) * turn(0,0,angle), V(0.88,0.98,0.24), swatch)
	end
	pin(parent, thumb * C(0,0.32,0.08), BRASS, 0.48)

	-- Fold samples tucked behind a length of string on the side wall.
	local line = left * C(20.6,7.6,-0.42)
	part(parent, "Twine", V(12.8,0.13,0.15), line, rgb(144,108,76), nil, TIMBER)
	for s = -1, 1, 2 do
		pin(parent, line * C(s*6.31,0,0), HONEY, 0.47)
	end
	for i, colour in { rgb(150,178,182), LINEN, rgb(200,157,140) } do
		local fold = line * C((i-2)*4.12,-1.70,0) * turn(0,0,rad(i*4-8))
		for side = -1, 1, 2 do
			local leaf = fold * turn(0,rad(side*13),0) * C(side*0.82,0,0)
			part(parent, "FoldSample", V(1.66,3.73,0.10), leaf, colour, nil, CARD)
		end
		part(parent, "ClothesPeg", V(0.43,1.12,0.38), fold * C(0,1.55,-0.13), BIRCH, nil, TIMBER)
	end
end

local function room(parent, origin)
	local bay = origin * C(2, 0, -36)
	local cream, manila = rgb(250, 228, 186), rgb(225, 190, 148)
	local teal, tape = rgb(35, 111, 131), rgb(65, 153, 170)
	local seam = rgb(91, 50, 32)
	part(parent, "Floor", V(98, 1, 104), bay * C(0, -0.5, 51), rgb(175, 122, 74), nil, CARD)
	part(parent, "Roof", V(98, 1, 104), bay * C(0, 41.5, 51), cream, nil, CARD)
	part(parent, "Rear", V(98, 41, 1), bay * C(0, 20.5, 102.5), manila, nil, CARD)
	part(parent, "DoorSplit", V(1.1, 41, 0.8), bay * C(0, 20.5, -0.55), seam, nil, CARD)
	for s = -1, 1, 2 do
		local wall = bay * C(48 * s, 0, 51) * turn(0, s * math.pi / 2, 0)
		part(parent, "Side", V(104, 41, 1), wall * C(0, 20.5, 0.5), manila, nil, CARD)
		part(parent, "Skirting", V(102, 2.45, 0.32), wall * C(0, 1.225, -0.16), teal, nil, CARD)
		part(parent, "Stripe", V(102, 0.18, 0.1), wall * C(0, 2.1, -0.36), cream)
		part(parent, "Rail", V(102, 0.86, 0.54), wall * C(0, 19.7, -0.27), HONEY, nil, TIMBER)
		part(parent, "Batten", V(1.3, 19.3, 0.5), wall * C(48.8*s, 9.65, -0.27), HONEY, nil, TIMBER)
		for _, y in { 3, 18 } do
			part(parent, "Stud", V(0.23, 0.6, 0.6), wall * C(48.8*s, y, -0.58) * OUT, BRASS, ROUND)
		end
		-- The inside folds take the square corners off the closed sleeve.
		for i = 1, 3 do
			local a = rad(15 + (i-1)*30)
			local x, y = 40 + 8*math.sin(a), 33 + 8*math.cos(a)
			part(parent, "Fold", V(4.6, 1, 102), bay * C(s*x, y, 51) * turn(0, 0, -s*a), cream, nil, CARD)
		end
		if s > 0 then
			crayon(parent, wall * C(28, 17.5, -1.1) * turn(0, 0, rad(2)), RED)
			crayon(parent, wall * C(28, 13.9, -1.1) * turn(0, 0, rad(-1)), BLUE)
		end
		part(parent, "Door", V(47.8, 41, 1), bay * C(s*24.1, 20.5, -0.5), cream, nil, CARD)
		part(parent, "Crease", V(0.88, 41, 0.2), bay * C(s*0.68, 20.5, 0.08), HONEY, nil, CARD)
		for _, y in { 6.4, 24 } do
			part(parent, "Tape", V(14, 4.35, 0.16), bay * C(41*s, y, 0.07)
				* turn(0, 0, rad(y < 10 and -2*s or 0)), tape, nil, CARD)
		end
		local pull = bay * C(2.25*s, 2.45, 0.28) * turn(0, 0, rad(-3))
		part(parent, "Pull", V(3, 2.1, 0.23), pull, RED, nil, CARD)
		part(parent, "PullEnd", V(0.23, 2.1, 2.1), pull * C(s*1.49, 0, 0) * OUT, RED, ROUND, CARD)
		part(parent, "Brad", V(0.73, 0.73, 0.45), pull * C(s*1.49, 0, 0.1), BRASS, BALL)
		lamp(parent, bay * C(23*s, 25, 19), 35, 0.45)
	end
	lamp(parent, bay * C(0, 25, 20), 34, 0.35)
	lamp(parent, origin * C(-3, 23, 9), 36, 0.61)
	lamp(parent, origin * C(16, 19, 17), 27, 0.36)
	lamp(parent, origin * C(-19, 13, 17), 27, 0.24, true)
	craftCorner(parent, bay)
end

local function board(parent, host, origin, spots)
	local at = origin * C(2, 19.6, -34) * FRONT
	local panel = part(parent, "Pegboard", V(78, 29.6, 1.8), at * C(0, 0, 0.9), rgb(181, 129, 88), nil, CARD)
	local canvas = surface(host, panel, 1560, 592)
	canvas.LightInfluence = 0.48
	for j = -6, 6 do
		if j == 5 then continue end -- leave the tag strip clear
		for i = -17, 17 do
			local dot = crayonLine(canvas, rgb(66, 33, 16), 776 + i*43, 289 + j*41, 8, 8)
			dot.Name = "Hole"
		end
	end
	-- Four highlighter strokes with mismatched ends, as if traced around a box.
	local ring = frame(canvas, "Picked", 0, 0, 280, 300, -0.6)
	ring.ZIndex = 2
	local function stroke(x, y, w, angle)
		local line = image(ring, "Wax", Assets.results.rowHighlight, x, y, w, 35, angle)
		line.ImageColor3 = rgb(255, 250, 100)
		return line
	end
	local top, bottom = stroke(0, -10, 280, -0.85), stroke(0, 269, 280, 0.85)
	stroke(-137, 130, 299, 89.5)
	local right = stroke(0, 131, 299, 90.5)
	for s = -1, 1, 2 do
		part(parent, "Rail", V(78.6, 1, 1.56), at * C(0, s*14.55, 0.28), BIRCH, nil, TIMBER)
		part(parent, "Stile", V(1, 28.1, 1.56), at * C(s*38.8, 0, 0.28), BIRCH, nil, TIMBER)
		part(parent, "InnerRail", V(76.68, 0.16, 0.19), at * C(0, s*13.98, -0.08), HONEY, nil, TIMBER)
		part(parent, "InnerStile", V(0.16, 27.8, 0.19), at * C(s*38.22, 0, -0.08), HONEY, nil, TIMBER)
		for t = -1, 1, 2 do
			part(parent, "Fastener", V(0.96, 0.96, 0.96), at * C(s*37.45, t*13.22, -0.12), BRASS, BALL).Reflectance = 0.12
		end
	end

	local tabs = {}
	local WIDE = { 16.2, 25 } -- (the second one's words are longer: "Ready-made planes")
	local function tabAt(i, along)
		return at * C(20.6 - (i == 2 and 21.1 or 0) - along, 12.45, -0.68) * turn(0, 0, rad(i == 1 and -1.8 or 1))
	end
	for i, name in { "Loadouts", "Presets" } do
		local mount = tabAt(i, 0)
		local tab = model(parent, name, mount)
		local px = math.round(WIDE[i] / 16.2 * 344)
		local paper, gui = sheet(tab, host, name, mount, WIDE[i], 4.75, px, 102)
		local words = write(paper, "Title", name, 24, 1, px - 48, 94, 93)
		local line = crayonLine(paper, rgb(167, 76, 20), px / 2 - 93, 81, 186, 5)
		line.Rotation = -1
		pin(tab, mount * C(WIDE[i] / 2 - 1.23, 1.46, 0), BRASS, 0.68)
		spots["Tab"..name] = spot(mount, WIDE[i] + 0.2, 5.1)
		tabs[i] = { paper = paper, gui = gui, title = words, line = line, tab = tab }
	end
	-- Both papers this many studs to the right along the board's top edge (25: the board's end).
	local function slideTabs(along)
		for i, name in { "Loadouts", "Presets" } do
			local mount = tabAt(i, math.clamp(along, 0, 25))
			tabs[i].tab:PivotTo(mount)
			spots["Tab"..name] = spot(mount, WIDE[i] + 0.2, 5.1)
		end
	end
	local function tab(which, options)
		local range = options and options.range
		for i, data in tabs do
			local active = if range then i == 1 else (which == "loadouts") == (i == 1)
			data.gui.Enabled = not range or i == 1
			for _, child in data.tab:GetChildren() do
				if child.Name == "PinHead" or child.Name == "PinNeck" then
					child.Transparency = data.gui.Enabled and 0 or 1
				end
			end
			data.title.Text = if i == 2 then "Ready-made planes" elseif range then "Range" else "Loadouts"
			dress(data.paper, active and not range and "yellow" or "cream", i)
			if i == 1 and (range or not active) then
				for _, p in data.paper.Paper:GetChildren() do
					if p.Name == "Part" then p.ImageColor3 = range and rgb(255, 157, 197) or rgb(250, 236, 218) end
				end
			end
			data.line.Visible = active
			data.title.TextColor3 = active and PaperUI.INK or rgb(92, 63, 46)
		end
	end

	local slots, activeCount, chosen, poses = {}, nil, nil, {}
	for i = 1, 6 do
		local rack = model(parent, "Hook"..i, at)
		for s = -1, 1, 2 do
			local peg = at * C(s*1.92, 2.35, -1.25) * turn(rad(12), 0, 0) * OUT
			part(rack, "Peg", V(2.9, 0.68, 0.68), peg, BIRCH, ROUND, TIMBER)
			part(rack, "Knob", V(0.36, 0.9, 0.9), peg * C(1.35, 0, 0), HONEY, ROUND, TIMBER)
		end
		local labelAt = at * C(0, -9.74, -0.3) * turn(0, 0, rad(({ -1, 0.8, -0.4, 0.6, -0.8, 1 })[i]))
		local paper, gui = sheet(rack, host, "Tag", labelAt, 12.1, 3.35, 366, 99)
		dress(paper, "cream", i % 4)
		local words = write(paper, "Name", "", 23, 12, 320, 81, 80)
		pin(rack, labelAt * C(0, 1.28, 0), PIN[i], 0.86)
		slots[i] = { rack = rack, gui = gui, words = words }
	end
	local function pick(i)
		chosen = i
		ring.Visible = i ~= nil and i >= 1 and i <= activeCount
		if ring.Visible then
			local pitch = 74 / activeCount
			local width = (pitch - 0.04)*20
			ring.Size = UDim2.fromOffset(width, 300)
			top.Size, bottom.Size = UDim2.fromOffset(width, 35), UDim2.fromOffset(width, 35)
			right.Position = UDim2.fromOffset(width - 157, 131)
			ring.Position = UDim2.fromOffset(780 + (i - (activeCount+1)/2)*pitch*20 - width/2, 138)
		end
	end
	local function layout(count)
		if activeCount == count then return poses end
		activeCount = count
		poses = {}
		local pitch = 74 / count
		-- Perspective pulls the raised planes outwards. Inset each by its
		-- standoff divided by the camera-to-board distance.
		for i, slot in slots do
			local x = (i - (count+1)/2)*pitch
			local mount = at * C(-x, 0, 0)
			slot.gui.Enabled = i <= count
			slot.rack:PivotTo(mount)
			for _, p in slot.rack:GetChildren() do
				if p.Name ~= "Tag" then p.Transparency = i <= count and 0 or 1 end
			end
			spots["Pick"..i] = spot(mount * C(0, -1.85, -1.25), pitch - 0.1, 21.5)
			if i <= count then
				poses[i] = mount * C(x * 2.05 / 90, 0.55, -2.05) * turn(0, math.pi, 0) * turn(math.pi/2, 0, 0)
			end
		end
		pick(chosen)
		return poses
	end
	local function names(list, locked)
		for i, data in slots do
			data.words.Text = (locked and locked[i]) or list[i] or ""
			data.words.TextColor3 = if locked and locked[i] then rgb(102, 66, 47) else PaperUI.INK
		end
	end
	return layout, names, pick, tab, slideTabs
end

local function turntable(parent, origin)
	local stand = model(parent, "Turntable", origin * C(0, 1.645, 0))
	local function disk(name, y, h, diameter, tint, material)
		return part(stand, name, V(h, diameter, diameter), origin * C(0, y, 0) * UP, tint, ROUND, material)
	end
	disk("Foot", 0.16, 0.32, 19.92, HONEY, TIMBER)
	disk("Plinth", 0.91, 1.38, 20.14, BIRCH, TIMBER)
	disk("MaskingTape", 0.76, 0.8, 20.22, BLUE, CARD)
	disk("Overlap", 0.77, 0.62, 20.25, rgb(64, 124, 212), CARD)
	-- The lap in the tape makes the stand's slow rotation visible.
	part(stand, "TapeEnd", V(1.12, 0.79, 0.055), origin * turn(0, rad(18), 0) * C(0, 0.76, 10.13)
		* turn(0, 0, rad(-4)), rgb(92, 152, 224), nil, CARD)
	-- Narrow, concentric paint lines around the bare wood landing spot.
	disk("Paint", 1.6, 0.04, 18.75, rgb(221, 145, 75), TIMBER)
	disk("Centre", 1.62, 0.05, 18.46, BIRCH, TIMBER)
	local registration = origin * turn(0, rad(-29), 0)
	for i = 0, 2 do
		local wick = registration * turn(0, rad(i*4.8), 0) * C(0,1.628,8.64)
		part(stand, "CrayonTick", V(0.23,0.05,1.11-i*0.25), wick, rgb(76,124,161), nil, CARD)
	end
	return stand
end

local function clipboard(parent, host, foot, origin)
	origin = origin or foot
	local boardAt = foot * turn(rad(20), 0, rad(1.2)) * C(0, 7.83, 0)
	local easel = model(parent, "Easel", foot)
	local function wood(name, size, cf, tint)
		return part(easel, name, size, cf, tint or HONEY, nil, TIMBER)
	end
	for s = -1, 1, 2 do
		-- The clipboard is slightly crooked. Cut the legs to the floor and
		-- run each back prop up to its own hinge rather than mirroring it.
		local top = boardAt * C(s*6.02, 6.82, 0.57)
		local length = origin:PointToObjectSpace(top.Position).Y / top.UpVector:Dot(origin.UpVector)
		wood("Leg", V(0.92, length, 0.84), top * C(0, -length/2, 0))
		local hinge = boardAt * C(s*6.05, 5.9, 0.84)
		local a, b = (foot * C(s*7.0 + 3.35, 0, 8.46)).Position, hinge.Position
		local prop = CFrame.lookAt((a+b)/2, b, foot.LookVector) * turn(-math.pi/2, 0, 0)
		wood("Prop", V(0.86, (a-b).Magnitude, 0.83), prop)
		part(easel, "Hinge", V(1.18, 0.62, 0.62), hinge, BRASS, ROUND)
	end
	wood("Clipboard", V(13.52, 14.02, 0.55), boardAt)
	wood("Ledge", V(13.85, 0.39, 1.14), boardAt * C(0, -6.91, -0.27), BIRCH)
	local at = boardAt * C(0, 0, -0.32)
	local page = sheet(easel, host, "Stats", at, 13.13, 13.6, 640, 682)
	dress(page, "board", 1)
	local metal, dark = rgb(237, 237, 234), rgb(147, 147, 144)
	local clip = at * C(0, 6.52, -0.13)
	part(easel, "Clip", V(3.84, 0.63, 0.16), clip, metal, nil, Enum.Material.Metal)
	part(easel, "Loop", V(0.2, 1.38, 1.38), clip * C(0, 0.49, 0) * OUT, metal, ROUND, Enum.Material.Metal)
	part(easel, "Eyelet", V(0.23, 0.61, 0.61), clip * C(0, 0.59, 0) * OUT, rgb(89, 78, 67), ROUND)
	part(easel, "Spring", V(4.08, 0.27, 0.27), clip * C(0, -0.24, -0.08), dark, ROUND, Enum.Material.Metal)
	part(easel, "Lip", V(4.02, 0.11, 0.15), clip * C(0, -0.2, -0.16), metal, ROUND)
	return easel, page, at
end

local function easel(parent, host, origin, spots)
	local foot = origin * C(-18.75, 0, 9.12) * turn(0, rad(-167), 0)
	local _, page, at = clipboard(parent, host, foot, origin)
	local function area(key, x, y, w, h)
		spots[key] = spot(at * C((320-x-w/2)*13.13/640, (341-y-h/2)*13.6/682, -0.04),
			w*13.13/640, h*13.6/682)
	end
	local name = write(page, "Title", "", 53, 40, 425, 99, 100)
	local underline = crayonLine(page, RED, 68, 135, 401, 10)
	underline.Rotation = -1.2
	local pencil = image(page, "Pencil", Assets.settings.pencil, 478, 70, 105, 39, 137)
	area("Name", 43, 39, 437, 110)
	area("Pencil", 480, 39, 110, 110)
	-- Keep the printed rows between profile refreshes. Replacing the pictures
	-- on each refresh makes them briefly blink out on slower clients.
	local lines = {}
	for i, key in { "Health", "Speed", "Climb", "Swerve", "Lift", "Weight" } do
		local line = frame(page, key, 0, 0, 640, 80)
		lines[i] = {
			holder = line, cells = {},
			strip = image(line, "Strip", Shelf.statLabel, 39, 0, 210, 76),
			label = write(line, "Label", "", 56, 0, 176, 70, 69),
			value = write(line, "Number", "", 252, 0, 119, 76, 75),
		}
		line.Visible = false
		area(key, 33, 157 + 80*(i-1), 574, 80)
	end
	local notePaper = frame(page, "Note", 36, 400, 568, 258, -0.6) -- (four lines: how to fly a preset)
	dress(notePaper, "cream", 2)
	local noteWords = write(notePaper, "Hint", "", 30, 26, 508, 206, 54) -- (as big as the paper lets each one be)
	noteWords.TextWrapped = true
	return function(title, rows, note, canRename)
		name.Text = title
		pencil.Visible = canRename ~= false
		name.Size = UDim2.fromOffset(pencil.Visible and 425 or 534, 99)
		underline.Position = UDim2.fromOffset(pencil.Visible and 68 or 119.5, 135)
		notePaper.Visible = note ~= nil and note ~= ""
		noteWords.Text = note or ""
		local step = notePaper.Visible and 48 or 80
		for i, line in lines do
			local row = rows[i]
			line.holder.Visible = row ~= nil
			if not row then continue end
			local y = 157 + step*(i-1)
			line.holder.Position = UDim2.fromOffset(0, y)
			local tint = STAT_COLOURS[row.name]
			local ink = row.warn and rgb(167, 22, 22) or PaperUI.INK
			-- The cream light darkens the red and blue papers most. Leave
			-- more white under the ink, keeping the cells at full colour.
			local white = if row.name == "Health" or row.name == "Speed" then 0.35 elseif row.name == "Weight" then 0.26 else 0.14
			line.strip.ImageColor3 = row.warn and rgb(255, 209, 208) or tint:Lerp(Color3.new(1, 1, 1), white)
			line.strip.Size = UDim2.fromOffset(210, step*0.96)
			line.label.TextColor3, line.label.UIStroke.Color = ink, ink
			line.label.Text, line.value.Text = row.name, row.text
			line.label.Size, line.value.Size = UDim2.fromOffset(176, step*0.92), UDim2.fromOffset(119, step)
			line.label.Position = UDim2.fromOffset(56, step*0.04)
			local pitch = 219 / math.max(5, row.cells)
			local width = pitch*0.92
			for j = 1, math.max(row.cells, #line.cells) do
				local box = line.cells[j]
				if not box then
					box = image(line.holder, "Box", Shelf.statBoxEmpty, 0, 0, width, width)
					box.ImageColor3 = PaperUI.INK
					local fill = image(box, "Fill", Shelf.statBox, 0, 0, 0, 0)
					fill.Position, fill.Size = UDim2.fromScale(0.09, 0.09), UDim2.fromScale(0.82, 0.82)
					line.cells[j] = box
				end
				box.Visible = j <= row.cells
				box.Position, box.Size = UDim2.fromOffset(379 + (j-1)*pitch, (step-width)/2), UDim2.fromOffset(width, width)
				box.Fill.Visible, box.Fill.ImageColor3 = j <= row.filled, tint
			end
			area(row.name, 33, y, 574, step)
		end
	end
end

-- Same carved toy, cap, face and overalls as HangarWalls. Both arms reach
-- forward here, so the grip and paper can move together around the shoulders.
local mechanic
do
	local DENIM = Color3.fromRGB(52, 98, 190)
	local PEAK = Color3.fromRGB(42, 80, 161)
	local SHIRT = Color3.fromRGB(255, 228, 165)
	local WOOD = Color3.fromRGB(255, 207, 158)
	local SOLE = Color3.fromRGB(178, 117, 65)
	local CHEEK = Color3.fromRGB(236, 138, 128)
	local BARE = Color3.fromRGB(246, 202, 139)
	local EDGE = Color3.fromRGB(193, 133, 79)
	local FADED = Color3.fromRGB(91, 137, 211)

	-- tall is sole to bare crown. Feet on at, facing -Z, his own right is +X.
	function mechanic(parent, at, tall)
		local V, turn, rad = Vector3.new, CFrame.Angles, math.rad
		local round, ball = Enum.PartType.Cylinder, Enum.PartType.Ball
		local up = turn(0, 0, rad(90))
		local function offset(x, y, z)
			return CFrame.new(x * tall, y * tall, z * tall)
		end
		local function put(into, name, size, frame, colour, shape)
			local paint = colour == PaperUI.INK or colour == CHEEK or colour == YELLOW
			local p = part(into, name, size * tall, frame, colour, shape,
				paint and Enum.Material.SmoothPlastic or Enum.Material.Wood)
			return p
		end
		local function oval(name, size, frame, colour, into)
			local p = put(into or parent, name, size, frame, colour)
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = p
		end

		-- Surface frames point out along -Z. Sink each patch through the paint,
		-- leaving just its outer cap visible. Heights are fractions of tall.
		local function rub(into, name, surface, roll, width, height, colour, lift, depth)
			local thick = depth or 0.024
			oval(name, V(width, height, thick),
				surface * offset(0, 0, thick / 2 - lift) * turn(0, 0, rad(roll)), colour, into)
		end
		-- A clipped edge for flakes where the finish has broken away. The
		-- wedge is laid on its side, with its triangular face flush to the mark.
		local function flake(into, name, surface, roll, width, height, colour, corner)
			local flat = surface * offset(0, 0, 0.004) * turn(0, 0, rad(roll))
			put(into, name, V(0.012, height, width), flat * turn(0, rad(corner * 90), 0),
				colour, Enum.PartType.Wedge)
		end
		-- Use the ellipsoid's normal, not its centre line, even at the thin bill.
		local function skin(frame, rx, ry, rz, yaw, pitch)
			local a, b = rad(yaw), rad(pitch)
			local x, y, z = -math.sin(a) * math.cos(b), math.sin(b), -math.cos(a) * math.cos(b)
			local point = V(rx * x, ry * y, rz * z) * tall
			return frame * CFrame.lookAt(point, point + V(x / rx, y / ry, z / rz))
		end

		-- The outer edges of inclined cylinders form the taper. Their angled
		-- ends stay inside the sole and the rounded top of the trousers.
		put(parent, "Sole", V(0.041, 0.508, 0.508), at * offset(0, 0.0205, 0) * up, SOLE, round)
		oval("Waist", V(0.443, 0.103, 0.443), at * offset(0, 0.329, 0), DENIM)
		for i = 0, 19 do
			local spoke = at * turn(0, rad(18 * i), 0)
			put(parent, "Trousers", V(0.288, 0.320, 0.320),
				spoke * offset(0, 0.164, -0.076) * turn(rad(6.6), 0, 0) * up, DENIM, round)
		end

		local function rim(angle, y)
			return at * turn(0, rad(angle), 0) * offset(0, y, -0.254)
		end
		local function leg(angle, h, around)
			return at * turn(0, rad(angle), 0) * offset(0, 0.164, -0.076)
				* turn(rad(6.6), rad(around or 0), 0) * offset(0, h, -0.160)
		end
		-- A knock across the joint, a smaller scrape opposite and a heel strike.
		rub(parent, "RimChip", rim(36, 0.033), -6, 0.073, 0.030, BARE, 0.0027, 0.033)
		flake(parent, "RimChip", rim(41, 0.031), 177, 0.023, 0.017, BARE, -1)
		flake(parent, "HemChip", leg(36, -0.133), 1, 0.045, 0.022, BARE, 1)
		rub(parent, "HemChip", leg(36, -0.128, -4), -24, 0.034, 0.021, BARE, 0.0026)
		rub(parent, "RimChip", rim(-24, 0.014), 9, 0.052, 0.019, BARE, 0.0022)
		flake(parent, "RimChip", rim(-28, 0.018), -24, 0.019, 0.013, BARE, -1)
		rub(parent, "RimChip", rim(166, 0.032), 5, 0.066, 0.029, BARE, 0.0025)
		flake(parent, "HemChip", leg(162, -0.134), 0, 0.044, 0.020, BARE, -1)
		rub(parent, "HemChip", leg(162, -0.116, 5), 29, 0.035, 0.018, EDGE, 0.0022)
		rub(parent, "DenimRub", leg(54, 0.006), 32, 0.088, 0.028, FADED, 0.0019)
		rub(parent, "DenimRub", leg(54, -0.020, 4), 30, 0.053, 0.016, FADED, 0.0018)
		rub(parent, "DenimRub", leg(-36, -0.072), -17, 0.047, 0.018, FADED, 0.0023)
		rub(parent, "DenimRub", leg(-144, 0.043), -28, 0.085, 0.035, FADED, 0.0020)
		rub(parent, "DenimRub", leg(-144, 0.014, -3), -23, 0.043, 0.014, FADED, 0.0022)

		-- The shirt and both straps have the same horizontal axis. Each strap is
		-- one continuous rim, with the lower arc inside the waist.
		local shoulder = at * offset(0, 0.447, 0)
		put(parent, "Shirt", V(0.246, 0.318, 0.318), shoulder, SHIRT, round)
		for s = -1, 1, 2 do
			oval("Shoulder", V(0.170, 0.317, 0.317), shoulder * offset(s * 0.117, 0, 0), SHIRT)
			put(parent, "Strap", V(0.052, 0.336, 0.336), shoulder * offset(s * 0.100, 0, 0), DENIM, round)
		end

		local bib = at * offset(0, 0.394, -0.137) * turn(rad(6), 0, 0)
		put(parent, "Bib", V(0.242, 0.150, 0.073), bib, DENIM)
		for s = -1, 1, 2 do
			oval("Button", V(0.055, 0.055, 0.029), bib * offset(s * 0.100, 0.042, -0.040), YELLOW)
		end
		-- A pale bound edge around the rounded patch pocket.
		local pocket = at * offset(0, 0.257, -0.211) * turn(rad(7.8), 0, 0)
		put(parent, "Binding", V(0.172, 0.104, 0.038), pocket * offset(0, 0.049, 0.004), SHIRT)
		put(parent, "BindingCurve", V(0.034, 0.172, 0.172), pocket * OUT, SHIRT, round)
		put(parent, "Pocket", V(0.144, 0.092, 0.024), pocket * offset(0, 0.041, -0.009), DENIM)
		put(parent, "PocketCurve", V(0.031, 0.144, 0.144), pocket * offset(0, 0, -0.008) * OUT, DENIM, round)
		rub(parent, "PocketChip", pocket * offset(-0.072, 0.087, -0.015), -42, 0.029, 0.020, EDGE, 0.0030, 0.016)
		flake(parent, "PocketChip", pocket * offset(-0.059, 0.076, -0.021), 180, 0.026, 0.022, BARE, 1)
		rub(parent, "PocketChip", pocket * offset(-0.062, 0.073, -0.021), -39, 0.029, 0.021, BARE, 0.0029, 0.017)

		local head = at * offset(0, 0.783, 0) * turn(0, rad(-3), rad(-3))
		put(parent, "Head", V(0.434, 0.434, 0.434), head, WOOD, ball)
		-- The local -Z of each stamp points out along a radius of the head.
		local function face(yaw, pitch, radius)
			return head * turn(0, rad(yaw), 0) * turn(rad(pitch), 0, 0) * offset(0, 0, -radius)
		end
		for s = -1, 1, 2 do
			oval("Eye", V(0.042, 0.065, 0.017), face(s * 21, -1, 0.216), PaperUI.INK)
			oval("Cheek", V(0.069, 0.044, 0.015), face(s * 36, -14, 0.215), CHEEK)
		end
		-- Round-ended ink strokes along a smile on the sphere.
		local previous
		for i = -3, 3 do
			local t = i / 3
			local dot = face(t * 14, -23 + 9 * t * t, 0.216)
			put(parent, "Smile", V(0.018, 0.018, 0.018), dot, PaperUI.INK, ball)
			if previous then
				local a, b = previous.Position, dot.Position
				local stroke = CFrame.lookAt((a + b) / 2, b, at.UpVector) * OUT
				put(parent, "Smile", V((a - b).Magnitude / tall, 0.018, 0.018), stroke, PaperUI.INK, round)
			end
			previous = dot
		end

		local cap = head * turn(rad(8), 0, rad(-5))
		oval("Crown", V(0.487, 0.371, 0.478), cap * offset(0, 0.103, 0.012), DENIM)
		oval("Peak", V(0.471, 0.064, 0.348), cap * offset(0, 0.052, -0.133), PEAK)

		local function crown(yaw, pitch)
			return skin(cap * offset(0, 0.103, 0.012), 0.2435, 0.1855, 0.239, yaw, pitch)
		end
		local function peak(yaw, pitch)
			return skin(cap * offset(0, 0.052, -0.133), 0.2355, 0.032, 0.174, yaw, pitch)
		end
		rub(parent, "BillChip", peak(-19, 0), 1, 0.065, 0.020, BARE, 0.0021, 0.030)
		rub(parent, "BillChip", peak(-16, -22), -14, 0.039, 0.017, BARE, 0.0019, 0.018)
		rub(parent, "BillChip", peak(-25, 2), -12, 0.025, 0.015, EDGE, 0.0020, 0.021)
		rub(parent, "BillChip", peak(25, -6), -6, 0.041, 0.017, BARE, 0.0020, 0.025)
		rub(parent, "CapChip", crown(68, -9), 23, 0.062, 0.028, EDGE, 0.0023)
		flake(parent, "CapChip", crown(67, -8), 23, 0.031, 0.016, BARE, -1)
		rub(parent, "CapChip", crown(71, -12), 44, 0.030, 0.017, BARE, 0.0028)
		rub(parent, "CapChip", crown(-151, -16), -9, 0.073, 0.024, BARE, 0.0024)
		flake(parent, "CapChip", crown(-155, -13), -34, 0.026, 0.017, BARE, 1)
		rub(parent, "CapRub", crown(26, 24), 24, 0.086, 0.028, FADED, 0.0019)
		rub(parent, "CapRub", crown(21, 30), 25, 0.054, 0.016, FADED, 0.0018)
	end
end

local function signHolder(parent, host, origin, spots)
	local feet = origin * C(20.35, 0, 6.3) * turn(0, rad(151), 0)
	local toy = model(parent, "Mechanic", feet)
	mechanic(toy, feet, GUY_TALL)
	local eyes = {}
	for _, p in toy:GetChildren() do
		if p.Name == "Eye" then table.insert(eyes, p.Mesh) end
	end
	local hinge = feet * C(0, 6.48, 0)
	local arms = model(toy, "ArmsAndSign", hinge)
	local grip = feet * C(0, 5.88, -3.49) * turn(0, rad(3), 0) * turn(rad(18), 0, rad(-13.5))
	local paper = sheet(arms, host, "Customize", grip * C(0, -2.05, 0), 13.45, 4.46, 360, 120)
	dress(paper, "orange", 0)
	local action = write(paper, "Action", "Customize", 20, 14, 320, 100, 100)
	action.TextColor3, action.UIStroke.Thickness = rgb(255, 249, 228), 5
	for s = -1, 1, 2 do
		local shoulder = hinge * C(s*2.32, 0, 0)
		local hand = grip * C(s*3.92, 0.12, -0.13)
		local a, b = shoulder.Position, hand.Position
		local grain = rgb(255, 207, 158)
		part(arms, "Joint", Vector3.one*1.36, shoulder, grain, BALL, TIMBER)
		part(arms, "Arm", V((b-a).Magnitude, 1.29, 1.29), CFrame.lookAt((a+b)/2, b, feet.UpVector) * OUT, grain, ROUND, TIMBER)
		part(arms, "Hand", Vector3.one*1.56, hand, grain, BALL, TIMBER)
		part(arms, "Thumb", Vector3.one*0.76, hand * C(-s*0.45, -0.19, -0.4), grain, BALL, TIMBER)
	end
	local signArea = feet * C(0, 7.17, -2.47) * turn(0, rad(12), 0) * turn(rad(15), 0, 0)
	spots.Customize = spot(signArea * C(0, 0.35, 0), 14.74, 14.84)
	local function sign(text)
		action.Text = text or "Customize"
	end
	local blink = false
	local function step(t)
		local wave = math.sin(t * 1.7)
		arms:PivotTo(hinge * turn(rad(2.4*wave), 0, rad(1.25*math.sin(t*1.1))))
		local shut = t % 4.6 > 4.45
		if blink ~= shut then
			blink = shut
			for _, eye in eyes do eye.Scale = shut and V(1, 0.15, 1) or Vector3.one end
		end
	end
	return step, sign
end

function Showroom.build(parent: Instance, origin: CFrame, gui: Instance): Set
	local folder = Instance.new("Folder")
	folder.Name = "HangarShowroom"
	local host = Instance.new("Folder")
	host.Name, host.Parent = "ShowroomPaper", gui
	local first = Instance.new("Folder")
	first.Name, first.Parent = "FirstPage", folder
	local function front(on)
		first.Parent = on and folder or nil
		host.Parent = on and gui or nil
	end
	folder.Destroying:Once(function()
		if not first.Parent then first:Destroy() end
		host:Destroy()
	end)

	local spots = {}
	room(folder, origin)
	local layout, names, pick, tab, slideTabs = board(first, host, origin, spots)
	local stand = turntable(folder, origin)
	local stats = easel(first, host, origin, spots)
	local step, sign = signHolder(first, host, origin, spots)
	layout(5)
	tab("loadouts")
	folder.Parent = parent

	-- Sight through the wheel and the middle hook. A plane standing on its
	-- nose then obscures less of the two neighbouring name tags.
	local eye = origin * C(-3.25, 24, 56) * turn(0,rad(-3.34),0) * turn(rad(-10.6), 0, 0)
	local function cameraFor(aspect)
		-- The red Back strip is fixed to the screen. Give it a clear patch
		-- left of the ring on phones and room beyond the easel on tablets.
		local phone = math.clamp((aspect - 16/9) / (19.5/9 - 16/9), 0, 1)
			* math.clamp(1 - (aspect - 19.5/9)*1.85, 0, 1)
		local tablet = math.clamp((16/9 - aspect) / (16/9 - 4/3), 0, 1)
		local halfHeight = math.max(432, 750 / aspect)
		return eye * turn(0, rad(3.3*phone + 0.55*tablet), 0), math.deg(2 * math.atan(halfHeight / 1320))
	end
	-- HangarStage can reuse a model between tabs. Its size has to fit both.
	return {
		folder = folder, front = front, clipboard = clipboard, cameraFor = cameraFor, layout = layout, slotSize = 11.45,
		names = names, pick = pick, tab = tab, slideTabs = slideTabs, stand = stand,
		hover = origin * C(0, 1.645 + 3 + 2.2, 0) * turn(0, rad(42), 0), heroSize = 17.35,
		spots = spots, stats = stats, step = step, sign = sign,
	}
end

return Showroom
