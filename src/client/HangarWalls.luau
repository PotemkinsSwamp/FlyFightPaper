-- Your own hangar while your plane is parked in it (Alan 2026-12-18, docs/decisions/2026-12-18-hangar-you-can-look-around.md).
-- The plane parks 15 studs further back to make room on the side walls ahead of it, so the desk camera (24 behind the
-- plane) sits just past the hangar's back wall: on your screen only, your hangar is drawn without its back (the launch
-- throw's cut shell, LaunchThrow.HANGAR_PIECES) while you are parked. The back is behind the camera.
-- On its side walls (a rough, not the look Alan picked: the decision's "The picture to build"): left a cork board of
-- today's goals (tap: Missions), right a pegboard with a clipboard of the plane's bars. They only show when the place holds
-- Assets.HangarBoards (Cork, Pegboard, Clipboard: free Creator Store models 6798421007, 17236013245, 9329135728), which
-- no place or project file does yet. Only their owner sees them.
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local Missions = require(script.Parent.MissionsScreen)
local dress = require(script.Parent.TornPaper).dress
local Throw = require(script.Parent.LaunchThrow)

local HangarWalls = {}

local WALL = 1.5 -- the side wall's inside, in from the hangar mesh's box (inner half-width 53.5 of 55)
local LIFT = 3 -- each board's foot above the floor
local LEAN = math.rad(7) -- boards lean in at the top as the wall curves in (about 3 studs in by 24 up)
local BOARD = 34 -- each board's width
local AHEAD = 20 -- the boards' middles ahead of the plane
local CLIP = 18 -- the clipboard's height (the pegboard is about 20)
local PPS = 40 -- picture pixels per stud on the paper
local PIN_COLOURS = { Color3.fromRGB(215, 45, 40), Color3.fromRGB(40, 95, 205), Color3.fromRGB(240, 185, 30), Color3.fromRGB(45, 160, 75) }
local FADED = Color3.fromRGB(175, 165, 155)
local CELLS, CELL, GAP = 5, 44, 5 -- the plane page's crayon cells (pixels)
local TITLE = { w = 18, h = 3.8, y = 6.4, size = 116 } -- the cork's title slip (studs; words in pixels)
local GOAL = { w = 28, h = 3.7, top = 2.15, gap = 0.5 } -- each goal's slip, the first one's middle `top` up
local MARGIN, PROGRESS = 1.1, 6 -- a slip's clear margin inside its torn edge and its progress column (studs)
local WORDS, PAGE_TITLE, ROW_WORDS = 72, 104, 68 -- word sizes (pixels at PPS)

-- The desk-hangar under the plane (as LaunchThrow.stage finds it), nil away from a desk.
local function hangarAt(position)
	local toys = workspace:FindFirstChild("Arena") and workspace.Arena:FindFirstChild("CityToys")
	for _, toy in toys and toys:GetChildren() or {} do
		if toy.Name == "desk-hangar" and toy:IsA("BasePart") and ((toy.Position - position) * Vector3.new(1, 0, 1)).Magnitude < 20 then return toy end
	end
	return nil
end

-- A board on the hangar's side wall (side -1 left, 1 right) `z` along the hangar, its foot LIFT up, leaning in;
-- `size` its pivot box. The CFrame of its pivot (front toward the plane's side of the hangar; facing you, its +X is
-- your left).
local function onWall(hangar, side, z, size)
	local half = hangar.Size / 2
	local up = hangar.CFrame:VectorToWorldSpace(Vector3.new(-side * math.sin(LEAN), math.cos(LEAN), 0))
	local inward = hangar.CFrame:VectorToWorldSpace(Vector3.new(-side, 0, 0))
	local normal = (inward - up * inward:Dot(up)).Unit
	local foot = hangar.CFrame * Vector3.new(side * (half.X - WALL), -half.Y + LIFT, z)
	local centre = foot + up * (size.Y / 2) + normal * (size.Z / 2)
	return CFrame.lookAt(centre, centre + normal, up)
end

local function copy(name, width, height)
	local model = Root.Assets.HangarBoards[name]:Clone()
	local _, size = model:GetBoundingBox()
	model:ScaleTo(model:GetScale() * (width and width / size.X or height / size.Y))
	local _, scaled = model:GetBoundingBox()
	return model, scaled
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
-- Words in crayon (PaperUI.ink), shrinking to fit their box.
local function write(parent, name, text, x, y, w, h, size, align)
	local label = PaperUI.ink(parent, name, text, x, y, w, h, size, align or Enum.TextXAlignment.Left)
	label.TextWrapped, label.TextScaled = true, true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize, cap.Parent = size, label
	return label
end
local function part(parent, name, size, cf, colour, shape)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, cf, colour, Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = parent
	return p
end
-- A pushpin through `at` (its look out of the board): a round head and a short neck.
local function pin(parent, at, colour)
	local turn = CFrame.Angles(0, math.rad(90), 0) -- (a cylinder part's axis is its X)
	part(parent, "PinHead", Vector3.new(0.45, 1.1, 1.1), at * CFrame.new(0, 0, -0.55) * turn, colour, Enum.PartType.Cylinder)
	part(parent, "PinNeck", Vector3.new(0.4, 0.5, 0.5), at * CFrame.new(0, 0, -0.15) * turn, colour:Lerp(Color3.new(1, 1, 1), 0.25), Enum.PartType.Cylinder)
end

-- api.goals(): the goals board was tapped.
function HangarWalls.new(playerGui, api)
	local open -- { hangar, shell, at }: your hangar drawn without its back
	local boards -- { folder, guis, slipsAt, slips, cells, spread }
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

	-- Concept 1's goals: three slips stacked under the title, the goal written on the left at one size (two lines when
	-- long), its progress in a column on the right (tallies up to 5, a box for a one-off, "120 / 350" beyond, a gold star
	-- once done); a pin in each slip's top corners.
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
			local words = write(paper, "Words", Missions.describe(m), inset, inset * 0.3, px.X - 2 * inset - column, px.Y - inset * 0.6, WORDS)
			words.TextYAlignment = Enum.TextYAlignment.Center
			local now, target = Missions.counts(m)
			local cx, cy = px.X - inset - column / 2, px.Y / 2 -- the column's middle
			if now >= target then
				image(paper, "Star", Assets.results.goldStar, cx - 55, cy - 52, 110, 104, 8)
			elseif target == 1 then
				local tick = frame(paper, "Box", cx - 34, cy - 34, 68, 68, 3)
				local edge = Instance.new("UIStroke")
				edge.Color, edge.Thickness, edge.Parent = PaperUI.INK, 6, tick
			elseif target <= 5 then
				for k = 1, target do
					local mark = write(paper, "Tally" .. k, "|", cx + (k - 1 - (target - 1) / 2) * 30 - 15, cy - 55, 30, 110, 100, Enum.TextXAlignment.Center)
					if k > now then mark.TextColor3 = FADED; mark:FindFirstChildOfClass("UIStroke").Color = FADED end
				end
			else
				write(paper, "Count", PaperUI.commas(now) .. " / " .. PaperUI.commas(target), cx - column / 2, cy - 50, column, 100, WORDS, Enum.TextXAlignment.Center)
			end
			for _, side in { -1, 1 } do pin(boards.folder, p.CFrame * CFrame.new(side * (w / 2 - 0.6), h / 2 - 0.45, 0), PIN_COLOURS[i + 1]) end
			table.insert(boards.slips, p)
			table.insert(boards.slips, gui)
		end
	end

	local function build(hangar, planeZ)
		local folder = Instance.new("Folder")
		folder.Name = "HangarWalls"
		local guis = {}
		local z = planeZ - AHEAD
		-- Left: the cork board of today's goals.
		local cork, size = copy("Cork", BOARD)
		local corkAt = onWall(hangar, -1, z, size)
		cork:PivotTo(corkAt)
		cork.Parent = folder
		local face
		for _, d in cork:GetDescendants() do if d:IsA("Decal") then face = d.Parent end end
		local slipsAt = corkAt * CFrame.new(0, 0, -(faceDepth(cork, face) + 0.06))
		boards = { folder = folder, guis = guis, slipsAt = slipsAt, slips = {} }
		local title, gui, paper, px = slip("GoalsTitle", onCork(-3, TITLE.y, -2), TITLE.w, TITLE.h, 2)
		table.insert(guis, gui)
		local words = write(paper, "Words", "Today's goals", 0, px.Y * 0.04, px.X, px.Y * 0.7, TITLE.size, Enum.TextXAlignment.Center)
		words.TextYAlignment = Enum.TextYAlignment.Bottom
		image(paper, "Underline", Assets.hangar.bar.red, px.X * 0.2, px.Y * 0.74, px.X * 0.56, 14, -1.5).ScaleType = Enum.ScaleType.Stretch
		for _, side in { -1, 1 } do pin(folder, title.CFrame * CFrame.new(side * (TITLE.w / 2 - 1), TITLE.h / 2 - 0.55, 0), PIN_COLOURS[1]) end
		-- (a tap anywhere on the cork opens Missions: the mouse's ray must find the cork's part)
		face.CanQuery = true
		local tapGui = paperGui(playerGui, "HangarGoalsTap", face, Enum.NormalId.Front, Vector2.zero)
		table.insert(guis, tapGui)
		local tap = Instance.new("TextButton")
		tap.Name, tap.Text, tap.BackgroundTransparency, tap.Size = "Open", "", 1, UDim2.fromScale(1, 1)
		tap.Parent = tapGui
		tap.Activated:Connect(function() api.goals() end)

		-- Right: the pegboard, your plane's clipboard on it.
		local peg, pegSize = copy("Pegboard", BOARD)
		local pegAt = onWall(hangar, 1, z, pegSize)
		peg:PivotTo(pegAt)
		peg.Parent = folder
		local clip, clipSize = copy("Clipboard", nil, CLIP)
		clip:PivotTo(pegAt * CFrame.new(0, -0.3, -(pegSize.Z / 2 + clipSize.Z / 2 + 0.05)))
		clip.Parent = folder
		local sheet = clip:FindFirstChild("Paper", true)
		-- (the paper's Top face draws its picture across the clipboard's height: the page is turned a quarter to read)
		gui, px = paperGui(playerGui, "HangarPlane", sheet, Enum.NormalId.Top, Vector2.new(sheet.Size.X, sheet.Size.Z))
		table.insert(guis, gui)
		local page = frame(gui, "Page", px.Y / 2, px.X / 2, px.X, px.Y, 90)
		page.AnchorPoint = Vector2.new(0.5, 0.5)
		-- Concept 2's page: the title centred under the clip with a blue crayon line, then a row each for Health, Lift and
		-- Boost: the name on the left, five crayon cells on the right, the rows spread evenly down the page.
		local pw, ph = px.X, px.Y
		local inset = pw * 0.06
		local title = write(page, "Title", "Your plane", inset, ph * 0.06, pw - 2 * inset, ph * 0.18, PAGE_TITLE, Enum.TextXAlignment.Center)
		title.TextYAlignment = Enum.TextYAlignment.Bottom
		image(page, "Underline", Assets.hangar.bar.blue, pw * 0.2, ph * 0.25, pw * 0.5, 14, -1.5).ScaleType = Enum.ScaleType.Stretch
		local cellsWide = CELLS * CELL + (CELLS - 1) * GAP
		local cells, rows = {}, {}
		for n, row in { { "Health", "red" }, { "Lift", "orange" }, { "Boost", "blue" } } do
			local name, colour = row[1], row[2]
			local line = frame(page, name .. "Row", inset, 0, pw - 2 * inset, CELL)
			local first = line.Size.X.Offset - cellsWide
			local words = write(line, name, name, 0, -14, first - 10, CELL + 28, ROW_WORDS)
			words.TextYAlignment = Enum.TextYAlignment.Center
			local list = {}
			for k = 1, CELLS do
				local x = first + (k - 1) * (CELL + GAP)
				local empty = image(line, "Cell" .. k, Assets.hangar.bar.empty, x, 0, CELL, CELL)
				local fillClip = frame(line, "Fill" .. k, x, 0, CELL, CELL)
				fillClip.ClipsDescendants = true
				image(fillClip, "Crayon", Assets.hangar.bar[colour], 0, 0, CELL, CELL)
				local hatch = frame(line, "Hatch" .. k, x + 5, 5, CELL - 10, CELL - 10)
				hatch.ClipsDescendants, hatch.Visible = true, false
				for j = 0, 2 do -- three red crayon strokes across the cell: health a Repair gives back
					local stroke = frame(hatch, "Stroke", j * 16 - 18, (CELL - 10) / 2 - 3, 70, 6, -50)
					stroke.BackgroundTransparency, stroke.BackgroundColor3 = 0.15, Color3.fromRGB(215, 40, 35)
				end
				list[k] = { empty = empty, clip = fillClip, hatch = hatch }
			end
			cells[name] = { words = words, cells = list, line = line }
			rows[n] = line
		end
		-- The rows shown share the page below the title evenly (Boost only with a booster).
		local function spread(count)
			local top, bottom = ph * 0.31, ph * 0.93
			local step = (bottom - top) / count
			for n, line in rows do
				line.Visible = n <= count
				line.Position = UDim2.fromOffset(inset, top + (n - 0.5) * step - CELL / 2)
			end
		end
		spread(3)
		boards.cells, boards.spread = cells, spread
		folder.Parent = workspace
		drawGoals()
	end
	local function unbuild()
		if not boards then return end
		for _, g in boards.guis do g:Destroy() end
		for _, s in boards.slips do s:Destroy() end
		boards.folder:Destroy()
		boards = nil
	end

	-- Five cells holding `value` out of `max` (the flying screen's crayon cells, a fifth each); cells past `cap` are worn
	-- (faded); `mend`: the empty cells under the cap are hatched (what a Repair gives back).
	local function show(row, value, max, cap, mend)
		for k, cell in row.cells do
			local f = max > 0 and math.clamp(value / max * CELLS - (k - 1), 0, 1) or 0
			cell.clip.Size = UDim2.fromOffset(CELL * f, CELL)
			cell.empty.ImageTransparency = cap and k - 1 >= cap - 0.01 and 0.75 or 0
			cell.hatch.Visible = mend == true and f < 1 and k - 1 < cap - 0.01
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
			local health, cap, full = live:GetAttribute("Health") or 0, live:GetAttribute("MaxHealth") or 120, live:GetAttribute("OriginalHealth") or 120
			show(boards.cells.Health, health, full, cap / full * CELLS, true)
			show(boards.cells.Lift, live:GetAttribute("Lift") or 0, live:GetAttribute("LiftMax") or 90)
			local boostMax = live:GetAttribute("BoostMax") or 0
			show(boards.cells.Boost, live:GetAttribute("Boost") or 0, boostMax)
			boards.spread(boostMax > 0 and 3 or 2)
		end
		if loading or open and (open.at - body.Position).Magnitude < 1 then return end
		close()
		local hangar = hangarAt(body.Position)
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
