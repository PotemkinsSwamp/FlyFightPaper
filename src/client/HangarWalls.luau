-- Your own hangar while your plane is parked in it (Alan 2026-12-18, docs/decisions/2026-12-18-hangar-you-can-look-around.md).
-- The plane parks 25 studs behind the hangar's middle (10 from its back wall) to make room on the side walls ahead of it,
-- so the desk camera (24 behind the plane) sits 14 studs past the hangar's back wall: on your screen only, your hangar is drawn without its back (the launch
-- throw's cut shell, LaunchThrow.HANGAR_PIECES) while you are parked. The back is behind the camera.
-- On its side walls, built like the picture Alan picked (.planning/hangar-look/boards-concept-on-screenshot.png): left a
-- cork board of today's goals (tap: Missions), right a pegboard with a clipboard page of the plane on the desk (its name,
-- Health and Lift on the Pit stop sheet's scale) and two crayons on hooks. They hang flat on the walls from 16.5 to 45.5 studs ahead of the plane
-- (14.5 inside the mouth), the nearest stretch of side wall a 16:9 screen shows from the desk. They only show when the place holds Assets.HangarBoards (Cork,
-- Pegboard, Clipboard: free Creator Store models 6798421007, 17236013245, 9329135728; .planning/hangar-look/
-- prep-boards.lua), which no place or project file does yet. Only their owner sees them.
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local Missions = require(script.Parent.MissionsScreen)
local dress = require(script.Parent.TornPaper).dress
local Throw = require(script.Parent.LaunchThrow)
local RunService = game:GetService("RunService")
local Scripts = script.Parent
local function say(text) return require(Root.Shared.TouchWords).say(text, require(Scripts.TouchControls).active()) end -- ("Click" is "Tap" on a phone)

local HangarWalls = {}

local WALL = 1.5 -- the side wall's inside, in from the hangar mesh's box (inner half-width 53.5 of 55)
local LIFT = 5 -- each board's foot above the floor (the desk camera's eye is about 9.5 up)
local LEAN = math.rad(7) -- boards lean in at the top as the wall curves in (about 3 studs in by 24 up)
local BOARD, TALL = 29, 21 -- each board's width and height (taller than the models: room for words big enough to read from the desk)
-- The boards' middles ahead of the plane. From the desk camera a 16:9 screen shows the side walls only from about 17.5
-- studs ahead of the plane on (the mouth is 60 ahead): the boards start there.
local AHEAD = 31 -- (flat on the wall: Alan 2026-12-18, a board swung 10 degrees toward the camera was "hanging off of the hangar way too much")
local PPS = 40 -- picture pixels per stud on the paper
local RED, BLUE, YELLOW, GREEN = Color3.fromRGB(215, 45, 40), Color3.fromRGB(40, 95, 205), Color3.fromRGB(240, 185, 30), Color3.fromRGB(45, 160, 75)
local PURPLE = Color3.fromRGB(165, 49, 226) -- (the middle slip's pins: the picture's yellow pin vanishes on golden cork)
local HONEY, CORK = Color3.fromRGB(222, 156, 84), Color3.fromRGB(232, 178, 104) -- the cork's wood frame and its face
local TAN, RIM = Color3.fromRGB(236, 176, 104), Color3.fromRGB(226, 156, 84) -- the pegboard's face and its rim
local FADED = Color3.fromRGB(150, 140, 132)
local TITLE = { w = 20, h = 4.4, x = 0, y = 6.45, size = 124 } -- the cork's title slip (studs; words in pixels)
local GOAL = { w = 25, h = 3.9, top = 2.2, gap = 0.35, size = 96 } -- each goal's slip, the first one's middle `top` up
local MARGIN, PROGRESS = 1.1, 7 -- a slip's clear margin inside its torn edge and its progress column (studs)
local CLIP = { w = 18.5, h = 17, x = -3.35 } -- the clipboard (studs), its middle left of the pegboard's
-- The clipboard's page is the Pit stop sheet's notebook paper (assets/ui/hangarshelf/ready/stats-paper.png, 720 x 800),
-- shown from `top` down at the page's width. In the picture's own pixels: the red margin line and the torn right edge
-- (words stay between `left` and `right`), its ruled lines' fall to the right (`slope`, degrees), and the ruled lines the
-- name and the two rows stand on (their heights halfway across).
local SHEET = { w = 720, h = 800, top = 150, left = 122, right = 678, slope = 1.95, title = 266, rows = { 431, 597 } }
local NAME, ROW, CELL, GAP, DROP = 112, 84, 66, 5, 0.27 -- words and crayon cells (the picture's pixels); a line of words' box ends `DROP` of its size under its ruled line
local CELLS = 5
-- The toy mechanic (Alan 2026-12-18): a wooden peg doll built from plain parts (no uploads) on the floor right of the
-- plane, in front of the pegboard's far end: `x` right of the hangar's middle, `ahead` of the plane, `tall` to the top of
-- his head, turned `turn` degrees from facing straight back up the hangar toward the pegboard's own facing (the desk
-- camera sees him three-quarters on). Tapping him or his sign opens the Pit stop sheet.
local GUY = { x = 17, ahead = 6, tall = 13, turn = 60 }
-- His sign: a torn paper on a craft stick beside him, facing the camera; its middle `x` and `ahead` as his, `up` the floor.
local SIGN = { x = 7.2, ahead = 8, up = 13.8, w = 11.8, h = 6.2, size = 100 }
local FLOOR = 0.3 -- the hangar's card floor above its box's bottom
local WOOD, DENIM, STEEL = Color3.fromRGB(233, 192, 140), Color3.fromRGB(52, 98, 190), Color3.fromRGB(142, 148, 160)
local CHEEK, SHIRT = Color3.fromRGB(236, 138, 128), Color3.fromRGB(214, 62, 52)
-- What his sign says, one line at a time (each says what a tap does), a new one every WORDS_EVERY seconds.
-- (two short lines each, so every one is written at the same big size)
local LINES = { "Change planes?\nClick me.", "New weapons?\nClick me.", "Pit stop?\nClick me." }
local HURT = "Plane hurt?\nHit Repair."
local WORDS_EVERY = 8
local WRENCH_UP = 166 -- his wrench arm, degrees up from hanging: held high in his left hand, the one nearer the desk camera

-- A board flat on the hangar's side wall (side -1 left, 1 right) `z` along the hangar, its foot LIFT up, leaning in
-- with the wall; `size` its pivot box. The CFrame of its pivot (front toward the plane's side of the hangar; facing
-- you, its +X is your left).
local function onWall(hangar, side, z, size)
	local half = hangar.Size / 2
	local up = hangar.CFrame:VectorToWorldSpace(Vector3.new(-side * math.sin(LEAN), math.cos(LEAN), 0))
	local inward = hangar.CFrame:VectorToWorldSpace(Vector3.new(-side, 0, 0))
	local normal = (inward - up * inward:Dot(up)).Unit
	local foot = hangar.CFrame * Vector3.new(side * (half.X - WALL), -half.Y + LIFT, z)
	local centre = foot + up * (size.Y / 2) + normal * (size.Z / 2)
	return CFrame.lookAt(centre, centre + normal, up)
end

-- A copy of a board model made `width` x `height` across and up its pivot: scaled evenly as far as both allow, then
-- stretched the rest of the way (the clipboard, made for a tall page, holds a wide one; from the desk a stretched
-- pegboard hole is under a pixel).
local function copy(name, width, height)
	local model = Root.Assets.HangarBoards[name]:Clone()
	local _, size = model:GetBoundingBox()
	local even = math.min(width / size.X, height / size.Y)
	model:ScaleTo(model:GetScale() * even)
	local pivot = model:GetPivot()
	local k = Vector3.new(width / (size.X * even), height / (size.Y * even), 1)
	local function grow(axis) return math.abs(axis.X) > 0.5 and k.X or math.abs(axis.Y) > 0.5 and k.Y or 1 end
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			local at = pivot:ToObjectSpace(p.CFrame)
			local by = Vector3.new(grow(at.XVector), grow(at.YVector), grow(at.ZVector))
			p.Size *= by
			p.CFrame = pivot * (at.Rotation + at.Position * k)
			local mesh = p:FindFirstChildWhichIsA("SpecialMesh")
			if mesh then mesh.Scale *= by end
		end
	end
	return model, (select(2, model:GetBoundingBox()))
end
-- How far in front of `model`'s pivot (along its look) the front face of `part` is.
local function faceDepth(model, part)
	return -model:GetPivot():PointToObjectSpace(part.CFrame * Vector3.new(0, 0, -part.Size.Z / 2)).Z
end
local function paperGui(playerGui, name, part, face, studs)
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Adornee, gui.Face = name, part, face or Enum.NormalId.Front
	gui.SizingMode, gui.PixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud, PPS
	gui.LightInfluence, gui.ResetOnSpawn, gui.ZIndexBehavior = 0.4, false, Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui -- (in PlayerGui: taps reach it and the loader draws packed pictures)
	return gui, studs * PPS
end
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
-- Words in crayon (PaperUI.ink), shrinking to fit their box.
local function write(parent, name, text, x, y, w, h, size, align)
	local label = PaperUI.ink(parent, name, text, x, y, w, h, size, align or Enum.TextXAlignment.Left)
	label.TextWrapped, label.TextScaled = true, true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize, cap.Parent = size, label
	return label
end
local function part(parent, name, size, cf, colour, shape, material)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, cf, colour, material or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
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

-- The peg doll: `tall` studs to the top of his head, his feet on `at`, facing its look. Blue overalls and a red shirt
-- painted on a wooden peg, a round wooden head with a cap, dot eyes, pink cheeks and a smile, a card wrench in his raised left hand.
-- Returns the wrench arm (a model) and armAt(degrees): its place with the arm swung that far up from hanging.
local function mechanic(parent, at, tall)
	local H = tall
	local round, ball = Enum.PartType.Cylinder, Enum.PartType.Ball
	local UP = CFrame.Angles(0, 0, math.rad(90)) -- (a cylinder part's axis is its X: this stands it up)
	local function put(into, name, size, where, colour, shape, material)
		local p = part(into, name, size * H, where, colour, shape, material)
		p.CastShadow = true
		return p
	end
	local function on(x, y, z) return at * CFrame.new(x * H, y * H, z * H) end -- (his front is -z)
	local wood = Enum.Material.SmoothPlastic -- (Roblox's Wood grain reads as sandpaper at a toy's size: varnished instead)
	put(parent, "Foot", Vector3.new(0.05, 0.46, 0.46), on(0, 0.025, 0) * UP, DENIM:Lerp(Color3.new(0, 0, 0), 0.25), round)
	put(parent, "Legs", Vector3.new(0.3, 0.42, 0.42), on(0, 0.15, 0) * UP, DENIM, round)
	put(parent, "Body", Vector3.new(0.24, 0.4, 0.4), on(0, 0.42, 0) * UP, SHIRT, round)
	put(parent, "Shoulders", Vector3.one * 0.4, on(0, 0.52, 0), SHIRT, ball)
	put(parent, "Head", Vector3.one * 0.4, on(0, 0.8, 0), WOOD, ball, wood)
	put(parent, "Bib", Vector3.new(0.2, 0.17, 0.05), on(0, 0.375, -0.185), DENIM)
	put(parent, "Pocket", Vector3.new(0.09, 0.06, 0.012), on(0, 0.36, -0.212), DENIM:Lerp(Color3.new(1, 1, 1), 0.22))
	for _, s in { -1, 1 } do
		put(parent, "Strap", Vector3.new(0.04, 0.16, 0.05), on(s * 0.075, 0.53, -0.172), DENIM)
		put(parent, "Button", Vector3.one * 0.04, on(s * 0.075, 0.445, -0.212), YELLOW, ball)
	end
	-- The cap: a squashed ball over the top of the head, a round brim out the front, a button on top.
	local cap = put(parent, "Cap", Vector3.new(0.46, 0.24, 0.46), on(0, 0.92, 0), DENIM)
	local squash = Instance.new("SpecialMesh")
	squash.MeshType, squash.Parent = Enum.MeshType.Sphere, cap
	put(parent, "Brim", Vector3.new(0.03, 0.3, 0.3), on(0, 0.868, -0.17) * CFrame.Angles(math.rad(-8), 0, 0) * UP, DENIM:Lerp(Color3.new(0, 0, 0), 0.2), round)
	put(parent, "CapButton", Vector3.one * 0.06, on(0, 1.04, 0), DENIM:Lerp(Color3.new(0, 0, 0), 0.2), ball)
	-- The face, on the head's ball: `yaw` degrees round from straight ahead, `pitch` up, `deep` from the head's middle.
	local function face(yaw, pitch, deep)
		local a, b = math.rad(yaw), math.rad(pitch)
		return on(math.sin(a) * math.cos(b) * deep, 0.8 + math.sin(b) * deep, -math.cos(a) * math.cos(b) * deep)
	end
	for _, s in { -1, 1 } do
		put(parent, "Eye", Vector3.one * 0.05, face(s * 17, -3, 0.19), PaperUI.INK, ball)
		put(parent, "Cheek", Vector3.one * 0.075, face(s * 34, -17, 0.172), CHEEK, ball)
	end
	for k = -5, 5 do
		local yaw = k * 2.8
		put(parent, "Smile", Vector3.one * 0.022, face(yaw, -15 - 7 * (1 - (k / 5) ^ 2), 0.195), PaperUI.INK, ball)
	end
	-- Arms, each built hanging from its shoulder (his right is +x) and swung up about it: the right a little out, the left
	-- high with the wrench.
	local function arm(side, degrees)
		local model = Instance.new("Model")
		model.Name = side < 0 and "WrenchArm" or "Arm"
		local function armAt(angle) return on(side * 0.19, 0.5, 0) * CFrame.Angles(0, 0, math.rad(side * angle)) end
		local base = armAt(degrees)
		local function hang(x, y) return base * CFrame.new(x * H, y * H, 0) end
		put(model, "Arm", Vector3.new(0.2, 0.085, 0.085), hang(0, -0.1) * UP, SHIRT, round)
		put(model, "Hand", Vector3.one * 0.11, hang(0, -0.22), WOOD, ball, wood)
		if side < 0 then
			put(model, "WrenchHandle", Vector3.new(0.065, 0.44, 0.036), hang(0, -0.38), STEEL)
			put(model, "WrenchEnd", Vector3.new(0.036, 0.13, 0.13), hang(0, -0.15) * OUT, STEEL, round)
			put(model, "WrenchJaw", Vector3.new(0.19, 0.065, 0.036), hang(0, -0.62), STEEL)
			for _, s in { -1, 1 } do put(model, "WrenchProng", Vector3.new(0.056, 0.1, 0.036), hang(s * 0.067, -0.7), STEEL) end
		end
		model.WorldPivot = base
		model.Parent = parent
		return model, armAt
	end
	arm(1, 16)
	return arm(-1, WRENCH_UP)
end

-- api.goals(): the goals board was tapped. api.pit(): the mechanic or his sign was tapped. api.name(): the name of the plane on the desk. api.boxes(stat, value): how
-- many of the Pit stop sheet's five boxes that much Health or Lift fills.
function HangarWalls.new(playerGui, api)
	local open -- { hangar, shell, at }: your hangar drawn without its back
	local boards -- { folder, guis, slipsAt, slips, cells, name }
	local missions
	local loading = false

	-- A spot on the cork as you see it: `x` studs right of its middle, `y` up, turned `turn` degrees.
	local function onCork(x, y, turn) return boards.slipsAt * CFrame.new(-x, y, 0) * CFrame.Angles(0, 0, math.rad(turn or 0)) end
	-- A torn cream slip of `w` x `h` studs at `at` on the cork, with its picture canvas (pixels).
	local function slip(name, at, w, h, turn)
		local p = part(boards.folder, name, Vector3.new(w, h, 0.05), at, Color3.new(1, 1, 1))
		p.Transparency = 1
		local gui, px = paperGui(playerGui, "Hangar" .. name, p, Enum.NormalId.Front, Vector2.new(w, h))
		local paper = frame(gui, "Paper", 0, 0, px.X, px.Y)
		dress(paper, "cream", turn)
		return p, gui, paper, px
	end

	-- The goals: three wide slips stacked under the title, the goal written on the left, its progress in a column on the
	-- right (crayon tallies up to 10, a box for a one-off, "120 / 350" beyond, a gold star once done); a big pin at each
	-- slip's left end and a small one at its right.
	local function drawGoals()
		if not boards then return end
		for _, g in boards.slips do g:Destroy() end
		boards.slips = {}
		local list = (missions and missions.daily) or {}
		for i = 1, math.min(3, #list) do
			local m = list[i]
			local w, h = GOAL.w, GOAL.h
			local at = onCork(0, GOAL.top - (i - 1) * (h + GOAL.gap), ({ -0.8, 0.6, -0.4 })[i])
			local p, gui, paper, px = slip("Goal" .. i, at, w, h, i - 1)
			local column = PROGRESS * PPS -- the progress column's width, inside the paper's right margin
			local inset = MARGIN * PPS
			local tall = GOAL.size * 1.25
			local words = write(paper, "Words", Missions.describe(m), inset * 1.6, px.Y * 0.1, px.X - 2.6 * inset - column, px.Y * 0.8, GOAL.size)
			words.TextYAlignment, words.TextTruncate = Enum.TextYAlignment.Center, Enum.TextTruncate.AtEnd
			words:FindFirstChildOfClass("UITextSizeConstraint").MinTextSize = GOAL.size * 0.5 -- (a very long goal ends "..." rather than shrink past reading: the Missions screen has it whole)
			local now, target = Missions.counts(m)
			local cx, cy = px.X - inset - column / 2, px.Y / 2 -- the column's middle
			if now >= target then
				image(paper, "Star", Assets.results.goldStar, cx - 50, cy - 47, 100, 94, 8)
			elseif target == 1 then
				local tick = frame(paper, "Box", cx - 32, cy - 32, 64, 64, 3)
				local edge = Instance.new("UIStroke")
				edge.Color, edge.Thickness, edge.Parent = PaperUI.INK, 6, tick
			elseif target <= 10 then
				local step = math.min(30, column / target)
				for k = 1, target do
					local mark = write(paper, "Tally" .. k, "|", cx + (k - 1 - (target - 1) / 2) * step - 15, cy - 50, 30, 100, 90, Enum.TextXAlignment.Center)
					if k > now then mark.TextColor3 = FADED; mark:FindFirstChildOfClass("UIStroke").Color = FADED end
				end
			else
				write(paper, "Count", PaperUI.commas(now) .. " / " .. PaperUI.commas(target), cx - column / 2, cy - tall / 2, column, tall, GOAL.size, Enum.TextXAlignment.Center)
			end
			local colour = ({ BLUE, PURPLE, GREEN })[i]
			pin(boards.folder, p.CFrame * CFrame.new(w / 2 - 0.5, h / 2 - 1, 0), colour, 1.3)
			pin(boards.folder, p.CFrame * CFrame.new(-(w / 2 - 0.45), 0.3, 0), colour, 0.9)
			table.insert(boards.slips, p)
			table.insert(boards.slips, gui)
		end
	end

	local function build(hangar, planeZ)
		local folder = Instance.new("Folder")
		folder.Name = "HangarWalls"
		local guis = {}
		local z = planeZ - AHEAD
		-- Left: the cork board of today's goals, golden in a honey wood frame.
		local cork, size = copy("Cork", BOARD, TALL)
		local corkAt = onWall(hangar, -1, z, size)
		cork:PivotTo(corkAt)
		cork.Parent = folder
		local face
		for _, d in cork:GetDescendants() do
			if d:IsA("Decal") then face, d.Color3 = d.Parent, Color3.fromRGB(255, 205, 140) -- (warmer: the model's cork is pale)
			elseif d:IsA("BasePart") and d.Material == Enum.Material.Wood then d.Color = HONEY
			elseif d:IsA("BasePart") and d.Transparency > 0 then d.Transparency = 1 -- (the model's brown glaze over the cork)
			end
		end
		face.Color = CORK
		local slipsAt = corkAt * CFrame.new(0, 0, -(faceDepth(cork, face) + 0.06))
		boards = { folder = folder, guis = guis, slipsAt = slipsAt, slips = {} }
		local title, gui, paper, px = slip("GoalsTitle", onCork(TITLE.x, TITLE.y, 2), TITLE.w, TITLE.h, 2)
		table.insert(guis, gui)
		local words = write(paper, "Words", "Today's goals", px.X * 0.08, px.Y * 0.03, px.X * 0.84, px.Y * 0.74, TITLE.size, Enum.TextXAlignment.Center)
		words.TextYAlignment = Enum.TextYAlignment.Bottom
		crayonLine(paper, RED, px.X * 0.18, px.Y * 0.74, px.X * 0.64, 14).Rotation = -1.5
		pin(folder, title.CFrame * CFrame.new(TITLE.w / 2 - 0.9, TITLE.h / 2 - 0.5, 0), RED, 1.3)
		pin(folder, title.CFrame * CFrame.new(-(TITLE.w / 2 - 0.7), -0.4, 0), RED, 1)
		-- (a tap anywhere on the cork opens Missions: the mouse's ray must find the cork's part)
		face.CanQuery = true
		local tapGui = paperGui(playerGui, "HangarGoalsTap", face, Enum.NormalId.Front, Vector2.zero)
		table.insert(guis, tapGui)
		local tap = Instance.new("TextButton")
		tap.Name, tap.Text, tap.BackgroundTransparency, tap.Size = "Open", "", 1, UDim2.fromScale(1, 1)
		tap.Parent = tapGui
		tap.Activated:Connect(function() api.goals() end)

		-- Right: the tan pegboard (its dark back shows through the holes; a tan rim over the back's edge, blue caps on
		-- the corners), your plane's clipboard on it and two crayons on hooks.
		local peg, pegSize = copy("Pegboard", BOARD, TALL)
		local pegAt = onWall(hangar, 1, z, pegSize)
		peg:PivotTo(pegAt)
		peg.Parent = folder
		for _, d in peg:GetDescendants() do
			if d:IsA("PartOperation") and d.Material ~= Enum.Material.Wood then d.UsePartColor, d.Color, d.Material = true, TAN, Enum.Material.SmoothPlastic end
		end
		local front = pegSize.Z / 2
		local rim, deep = 1.5, pegSize.Z + 0.5
		for _, s in { -1, 1 } do
			part(folder, "PegRim", Vector3.new(pegSize.X, rim, deep), pegAt * CFrame.new(0, s * (pegSize.Y - rim) / 2, -0.25), RIM, nil, Enum.Material.Wood)
			part(folder, "PegRim", Vector3.new(rim, pegSize.Y - 2 * rim, deep), pegAt * CFrame.new(s * (pegSize.X - rim) / 2, 0, -0.25), RIM, nil, Enum.Material.Wood)
			for _, t in { -1, 1 } do
				part(folder, "PegCap", Vector3.new(0.5, 1.5, 1.5), pegAt * CFrame.new(s * (pegSize.X - rim) / 2, t * (pegSize.Y - rim) / 2, -(front + 0.7)) * OUT, BLUE, Enum.PartType.Cylinder)
			end
		end
		local clip, clipSize = copy("Clipboard", CLIP.w, CLIP.h)
		clip:PivotTo(pegAt * CFrame.new(-CLIP.x, -0.2, -(front + clipSize.Z / 2 + 0.05)))
		clip.Parent = folder
		crayon(folder, pegAt * CFrame.new(-9.6, 4, -(front + 0.85)), RED)
		crayon(folder, pegAt * CFrame.new(-9.6, -3.2, -(front + 0.85)), BLUE)
		-- The page: a flat piece of its own on the clipboard's paper, upright, so its picture is cut at the page's edges (a
		-- turned picture frame is never cut, and the paper's own faces would need a quarter turn).
		local sheet = clip:FindFirstChild("Paper", true)
		local pageSize = Vector2.new(CLIP.w - 1, sheet.Size.Z + 0.5) -- (wider than the model's paper: most of the board)
		local pageAt = clip:GetPivot().Rotation + sheet.Position + clip:GetPivot().LookVector * 0.04 - clip:GetPivot().UpVector * 0.15
		local pagePart = part(folder, "Page", Vector3.new(pageSize.X, pageSize.Y, 0.05), pageAt, Color3.new(1, 1, 1))
		pagePart.Transparency = 1
		gui, px = paperGui(playerGui, "HangarPlane", pagePart, Enum.NormalId.Front, pageSize)
		table.insert(guis, gui)
		local page = frame(gui, "Page", 0, 0, px.X, px.Y)
		page.ClipsDescendants = true
		-- The page, written on the notebook paper: the plane's name on a ruled line with a blue crayon line under it, then
		-- Health and Lift two ruled lines apart, each its name and five crayon cells, right of the red margin line.
		-- (Nothing here sits in a turned frame: a turned frame's pictures are never cut, and the cells fill by being cut.)
		local s = px.X / SHEET.w -- the picture's pixels to the page's
		image(page, "Paper", Assets.hangarShelf.statsPaper, 0, -SHEET.top * s, px.X, SHEET.h * s)
		local fall = math.tan(math.rad(SHEET.slope))
		-- Where the ruled line `foot` is at `x` across (the picture's pixels), down the page (the page's).
		local function ruled(foot, x) return (foot - SHEET.top + (x - SHEET.w / 2) * fall) * s end
		-- Words standing on the ruled line `foot` from `x`, `w` wide, turned with the line (the picture's pixels).
		local function words(name, text, foot, x, w, size, align)
			local label = write(page, name, text, x * s, ruled(foot, x + w / 2) - size * (1.25 - DROP) * s, w * s, size * 1.25 * s, size * s, align)
			label.TextYAlignment, label.Rotation = Enum.TextYAlignment.Bottom, SHEET.slope
			return label
		end
		local wide, mid = SHEET.right - SHEET.left, (SHEET.left + SHEET.right) / 2
		local name = words("Name", "", SHEET.title, SHEET.left, wide, NAME, Enum.TextXAlignment.Center)
		local under = crayonLine(page, BLUE, 0, ruled(SHEET.title, mid) + 8 * s, 0, 12 * s)
		under.Rotation = SHEET.slope
		name:GetPropertyChangedSignal("TextBounds"):Connect(function() -- (the crayon line is as long as the name)
			local w = math.min(wide * s, name.TextBounds.X * 1.05)
			under.Position, under.Size = UDim2.fromOffset(mid * s - w / 2, under.Position.Y.Offset), UDim2.fromOffset(w, 12 * s)
		end)
		local cell = CELL * s
		local first = SHEET.right - (CELLS * (CELL + GAP) - GAP)
		local cells = {}
		for n, row in { { "Health", "red" }, { "Lift", "orange" } } do
			local stat, colour = row[1], row[2]
			local foot = SHEET.rows[n]
			words(stat, stat, foot, SHEET.left, first - 12 - SHEET.left, ROW)
			local list = {}
			for k = 1, CELLS do
				local x = first + (k - 1) * (CELL + GAP)
				local y = ruled(foot, x + CELL / 2) - (CELL + 6) * s
				local empty = image(page, stat .. "Cell" .. k, Assets.hangar.bar.empty, x * s, y, cell, cell)
				local fill = frame(page, stat .. "Fill" .. k, x * s, y, cell, cell)
				fill.ClipsDescendants = true
				image(fill, "Crayon", Assets.hangar.bar[colour], 0, 0, cell, cell)
				local hatch = frame(page, stat .. "Hatch" .. k, x * s, y, cell, cell)
				hatch.Visible = false
				for j = -1, 1 do -- three red crayon strokes across the cell: health a Repair gives back
					local long = (j == 0 and 0.8 or 0.42) * cell
					local stroke = frame(hatch, "Stroke", (0.5 + j * 0.22) * cell - long / 2, (0.5 + j * 0.22 - 0.06) * cell, long, cell * 0.12, -45)
					stroke.BackgroundTransparency, stroke.BackgroundColor3 = 0.15, RED
				end
				list[k] = { empty = empty, clip = fill, hatch = hatch, size = cell }
			end
			cells[stat] = list
		end
		boards.cells, boards.name = cells, name

		-- The mechanic and his sign.
		local half = hangar.Size / 2
		local function floorAt(x, ahead, up) return hangar.CFrame * Vector3.new(x, -half.Y + FLOOR + (up or 0), planeZ - ahead) end
		local function toward(degrees) return hangar.CFrame:VectorToWorldSpace(Vector3.new(-math.sin(math.rad(degrees)), 0, math.cos(math.rad(degrees)))) end
		local guy = Instance.new("Model")
		guy.Name = "Mechanic"
		local feet = floorAt(GUY.x, GUY.ahead)
		local wrench, armAt = mechanic(guy, CFrame.lookAt(feet, feet + toward(GUY.turn)), GUY.tall)
		guy.Parent = folder
		local waving = true -- until he's tapped (this visit)
		boards.wave = RunService.Heartbeat:Connect(function()
			local swing = waving and 9 * math.sin(os.clock() * 6) or 4 * math.sin(os.clock() * 1.5)
			wrench:PivotTo(armAt(WRENCH_UP + swing))
		end)
		local signAt = floorAt(SIGN.x, SIGN.ahead, SIGN.up)
		local camera = floorAt(0, -24, 10) -- (about the desk camera's eye)
		local signFace = CFrame.lookAt(signAt, Vector3.new(camera.X, signAt.Y, camera.Z))
		local stick = part(folder, "SignStick", Vector3.new(SIGN.up, 0.55, 0.2), signFace * CFrame.new(0, -SIGN.up / 2, 0.12) * CFrame.Angles(0, 0, math.rad(90)), WOOD, nil, Enum.Material.Wood)
		stick.CastShadow = true
		local signPart = part(folder, "Sign", Vector3.new(SIGN.w, SIGN.h, 0.05), signFace, Color3.new(1, 1, 1))
		signPart.Transparency, signPart.CanQuery = 1, true
		gui, px = paperGui(playerGui, "HangarMechanicSign", signPart, Enum.NormalId.Front, Vector2.new(SIGN.w, SIGN.h))
		table.insert(guis, gui)
		local signPaper = frame(gui, "Paper", 0, 0, px.X, px.Y)
		dress(signPaper, "row", 1)
		boards.words = write(signPaper, "Words", "", px.X * 0.1, px.Y * 0.12, px.X * 0.8, px.Y * 0.76, SIGN.size, Enum.TextXAlignment.Center)
		boards.words.TextYAlignment = Enum.TextYAlignment.Center
		-- (taps: the sign itself, and a clear pane in front of him, bigger than he is, facing the camera)
		local pane = part(folder, "MechanicTap", Vector3.new(GUY.tall * 0.8, GUY.tall * 1.15, 0.05), CFrame.lookAt(feet, Vector3.new(camera.X, feet.Y, camera.Z)) * CFrame.new(0, GUY.tall * 0.55, -GUY.tall * 0.3), Color3.new(1, 1, 1))
		pane.Transparency, pane.CanQuery = 1, true
		for _, target in { signPart, pane } do
			local over = paperGui(playerGui, "HangarMechanicTap", target, Enum.NormalId.Front, Vector2.zero)
			table.insert(guis, over)
			local button = Instance.new("TextButton")
			button.Name, button.Text, button.BackgroundTransparency, button.Size = "Open", "", 1, UDim2.fromScale(1, 1)
			button.Parent = over
			button.Activated:Connect(function()
				waving = false
				api.pit()
			end)
		end
		folder.Parent = workspace
		drawGoals()
	end
	local function unbuild()
		if not boards then return end
		for _, g in boards.guis do g:Destroy() end
		for _, s in boards.slips do s:Destroy() end
		if boards.wave then boards.wave:Disconnect() end
		boards.folder:Destroy()
		boards = nil
	end

	-- A row's five cells for a plane that has `own` of them (the Pit stop sheet's boxes; the rest are faint): `share` of
	-- its own are coloured in; with `cap` (the share wear leaves, health only) the empty cells under it are hatched in
	-- red: what a Repair gives back.
	local function show(row, own, share, cap)
		for k, cell in row do
			local f = math.clamp(share * own - (k - 1), 0, 1)
			cell.clip.Size = UDim2.fromOffset(cell.size * f, cell.size)
			cell.empty.ImageTransparency = k > own and 0.5 or 0
			cell.hatch.Visible = cap ~= nil and f < 1 and k - 1 < cap * own - 0.01
		end
	end

	local function close()
		unbuild()
		if not open then return end
		open.shell:Destroy()
		-- (during the launch throw the throw has the hangar hidden and shows it again itself)
		if open.hangar.Parent and not Root:GetAttribute("Cutscene") then Throw.show(open.hangar, false) end
		open = nil
	end
	local self = {}
	function self.missions(list)
		missions = list
		drawGoals()
	end
	-- Called with the desk (every 0.1 s, from RenderStepped). Open while parked, pop-ups over the desk included (the
	-- camera stays put under them); not during the launch throw (it shows its own cut) or photo mode (the camera roams).
	function self.update(live, _visible)
		local body = live and live.Parent and live:FindFirstChild("Root")
		if not body or live:GetAttribute("State") ~= "DESK" or Root:GetAttribute("Cutscene") or Root:GetAttribute("PhotoMode") then close(); return end
		if boards then
			local full, liftMax = live:GetAttribute("OriginalHealth") or 120, live:GetAttribute("LiftMax") or 90
			show(boards.cells.Health, api.boxes("Health", full), (live:GetAttribute("Health") or 0) / full, (live:GetAttribute("MaxHealth") or full) / full)
			show(boards.cells.Lift, api.boxes("Lift", liftMax), (live:GetAttribute("Lift") or 0) / liftMax)
			boards.name.Text = api.name()
			local hurt = (live:GetAttribute("Health") or full) < (live:GetAttribute("MaxHealth") or full) - 0.5
			boards.words.Text = say(hurt and HURT or LINES[math.floor(os.clock() / WORDS_EVERY) % #LINES + 1])
		end
		if loading or open and (open.at - body.Position).Magnitude < 1 then return end
		close()
		local hangar = Throw.hangarAt(body.Position)
		if not hangar then return end
		loading = true -- (the cut loads once when the game starts, LaunchThrow.start; a first desk before that waits here)
		local pieces = Throw.hangarPieces(hangar)
		loading = false
		if not pieces then return end
		pieces.left:Destroy()
		pieces.right:Destroy()
		pieces.shell.Name, pieces.shell.Parent = "HangarOpenBack", workspace
		Throw.show(hangar, true)
		open = { hangar = hangar, shell = pieces.shell, at = body.Position }
		if Root.Assets:FindFirstChild("HangarBoards") then build(hangar, hangar.CFrame:PointToObjectSpace(body.Position).Z) end
	end
	return self
end

return HangarWalls
