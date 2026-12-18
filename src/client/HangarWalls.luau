-- The hangar's two boards (Alan 2026-12-18, docs/decisions/2026-12-18-hangar-you-can-look-around.md): on the left a cork
-- board of today's goals (tap it: the Missions pop-up), on the right a pegboard with "Your plane" (Health, Lift and Boost
-- as the flying screen's crayon cells; the health a Repair gives back hatched in red, worn cells faded). They stand in this
-- desk's own hangar beside the plane, leaning on a stand and turned to the desk camera, with a classroom pencil cup. Only their owner sees them (made here, never on the server) and nothing can hit them. Every picture is
-- one the game already loads.
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Sheets = require(game.ReplicatedFirst:WaitForChild("FlyFightPaper"):WaitForChild("UISheets"))
local PaperUI = require(script.Parent.PaperUI)
local Missions = require(script.Parent.MissionsScreen)
local dress = require(script.Parent.TornPaper).dress

local HangarWalls = {}

local CAMERA = Vector3.new(0, 8, 24) -- the desk camera from the plane (ChaseCamera: 24 behind, 2 + 6 up)
local LEAN = math.rad(8) -- each board leans back on its stand
-- Each board from the plane (studs: right, ahead; it stands on the floor found below), its face's size in studs and the
-- picture drawn on it in pixels. Each stands 40 studs from the desk camera, 43 degrees off its middle, so a 16:9 screen
-- shows it whole at its side as in the concepts (a board facing the camera that far off looks about twice as wide as it
-- is); the pegboard keeps clear of the time capsule's box (right 24, ahead 17).
local GOALS = { right = -27.3, ahead = 5.3, w = 10.4, h = 16, px = 520 }
local PLANE = { right = 27.3, ahead = 5.3, w = 11.2, h = 16, px = 560 }
local CUP = { right = -20, ahead = 5, scale = 0.11 } -- a classroom pencil cup at the goals board's inner foot
local CORK_WASH = Color3.fromRGB(228, 205, 175) -- a cream wash over the desk's orange cork: the concept's light tan
local WOOD, PEG, HOLE = Color3.fromRGB(214, 170, 115), Color3.fromRGB(198, 152, 102), Color3.fromRGB(78, 52, 30)
local FADED = Color3.fromRGB(175, 165, 155)
local CLIP = { 200, 0, 310, 190 } -- the clipboard's metal clip, cut from its picture (ingame/ready/clipboard.png)
-- The notebook page (hangarshelf/ready/stats-wide.png, 926 x 800): the ruled lines its words sit on (the title just
-- under the clip, then a row every other line), the red margin, its torn right edge and its tape (the clip's jaw covers
-- it: middle and foot), in its pixels.
local PAGE = { w = 926, h = 800, lines = { 188, 342, 509, 676 }, margin = 104, right = 900, tape = { 465, 112 } }
local CELLS, CELL = 5, 44 -- the concept's five crayon cells a row (each a fifth), drawn this many pixels

-- A picture on a label; flipped across or down. Pieces packed in a sheet are cut from it here (the loader would reset a
-- flip): first/UISheets.
local function art(label, id, flipX, flipY, inset)
	local s = Sheets[id]
	if not s then label.Image = id; return label end
	local d = inset or 0
	local x, y, w, h = s[2] + d, s[3] + d, s[4] - 2 * d, s[5] - 2 * d
	label.Image = s[1]
	label.ImageRectOffset = Vector2.new(x + (flipX and w or 0), y + (flipY and h or 0))
	label.ImageRectSize = Vector2.new(flipX and -w or w, flipY and -h or h)
	return label
end
local function image(parent, name, id, x, y, w, h, rotation)
	local label = Instance.new("ImageLabel")
	label.Name, label.BackgroundTransparency = name, 1
	label.Position, label.Size, label.Rotation = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), rotation or 0
	label.Parent = parent
	return art(label, id)
end
local function box(parent, name, x, y, w, h, rotation)
	local f = Instance.new("Frame")
	f.Name, f.BackgroundTransparency, f.BorderSizePixel = name, 1, 0
	f.Position, f.Size, f.Rotation, f.Parent = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), rotation or 0, parent
	return f
end
-- Words written in crayon on the paper (PaperUI.ink), shrinking to fit their box.
local function write(parent, name, text, x, y, w, h, size, align)
	local label = PaperUI.ink(parent, name, text, x, y, w, h, size, align or Enum.TextXAlignment.Left)
	label.TextWrapped, label.TextScaled = true, true
	local cap = Instance.new("UITextSizeConstraint")
	cap.MaxTextSize, cap.Parent = size, label
	return label
end
-- A crayon line under a title: the red or blue crayon cell's scribble drawn long and thin.
local function underline(parent, colour, x, y, w)
	local line = image(parent, "Underline", Assets.hangar.bar[colour], x, y, w, 12, -1.5)
	line.ScaleType = Enum.ScaleType.Stretch
	return line
end

local function part(model, name, size, at, colour, material)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color = name, size, at, colour
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Parent = model
	return p
end
-- A board standing at the model's pivot (its bottom middle, on the floor), face toward -Z, leaning back on a stand
-- like a desk photo frame. `rim`: a wooden frame round the face. Returns the model and the face's part.
local function stand(name, w, h, rim, faceColour)
	local model = Instance.new("Model")
	model.Name = name
	local lift = rim and 1 or 0.3
	local tilt = CFrame.Angles(LEAN, 0, 0)
	local face = part(model, "Face", Vector3.new(w, h, 0.4), tilt * CFrame.new(0, lift + h / 2, 0), faceColour, Enum.Material.Wood)
	if rim then
		for _, bar in { { 0, h / 2 + 0.5, w + 2, 1 }, { 0, -h / 2 - 0.5, w + 2, 1 }, { w / 2 + 0.5, 0, 1, h }, { -w / 2 - 0.5, 0, 1, h } } do
			part(model, "Rim", Vector3.new(bar[3], bar[4], 1.1), face.CFrame * CFrame.new(bar[1], bar[2], 0.2), WOOD, Enum.Material.Wood)
		end
	end
	local top = (tilt * CFrame.new(0, lift + h * 0.62, 0.5)).Position
	local foot = Vector3.new(0, 0.2, top.Z + top.Y * 0.42)
	part(model, "Stand", Vector3.new(1.6, 0.4, (top - foot).Magnitude), CFrame.lookAt((top + foot) / 2, foot), WOOD, Enum.Material.Wood)
	model.WorldPivot = CFrame.identity
	return model, face
end
local function canvas(playerGui, name, face, board)
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Adornee, gui.Face = name, face, Enum.NormalId.Front
	gui.SizingMode, gui.PixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud, board.px / board.w
	gui.LightInfluence, gui.ResetOnSpawn, gui.ClipsDescendants = 0.6, false, true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = playerGui -- (in PlayerGui, so taps reach it and the loader draws packed pictures)
	return gui
end

-- The cork: the desk's cork strip side by side, every other one mirrored and its ragged rim cut off, so no seam shows;
-- a cream wash calms its orange.
local function cork(parent, w, h)
	local tall = h / 2
	local wide = tall * 234 / 733
	for row = 0, 1 do
		for col = 0, math.ceil(w / wide) - 1 do
			local tile = image(parent, "Cork", Assets.deskMenu.corkStrip, col * wide, row * tall, wide + 1, tall + 1)
			art(tile, Assets.deskMenu.corkStrip, col % 2 == 1, row == 1, 10)
		end
	end
	local wash = box(parent, "Wash", 0, 0, w, h)
	wash.BackgroundTransparency, wash.BackgroundColor3 = 0.64, CORK_WASH
end
-- The pegboard's holes in rows, with a blue peg in each corner.
local function pegs(parent, w, h)
	local step = 64
	for y = step / 2, h, step do
		for x = step / 2, w, step do
			local hole = box(parent, "Hole", x - 8, y - 8, 16, 16)
			hole.BackgroundTransparency, hole.BackgroundColor3 = 0, HOLE
			Instance.new("UICorner", hole).CornerRadius = UDim.new(0.5, 0)
		end
	end
	for _, at in { { 1, 1 }, { w // step, 1 }, { 1, h // step }, { w // step, h // step } } do
		image(parent, "Peg", Assets.hud.pinBlue, (at[1] - 0.5) * step - 22, (at[2] - 0.5) * step - 22, 44, 44)
	end
end

-- One goal's slip: the goal in words, then its progress: tallies up to five, a box for a one-off, "1,200 / 2,000"
-- beyond; a gold star once done.
local PINS = { Assets.hud.pinRed, Assets.hud.pinBlue, Assets.shop.pin }
local function slip(parent, index, m, x, y, w, h)
	local paper = box(parent, "Goal" .. index, x, y, w, h, ({ -1.5, 1, -0.5 })[index])
	dress(paper, "cream", index - 1)
	image(paper, "Pin", PINS[index], w / 2 - 22, -14, 44, 44)
	write(paper, "Words", Missions.describe(m), 30, 18, w - 140, h * 0.54, 54)
	local now, target = Missions.counts(m)
	local done = now >= target
	if done then
		image(paper, "Star", Assets.results.goldStar, w - 116, (h - 92) / 2, 96, 90, 8)
	elseif target == 1 then
		local tick = box(paper, "Box", w - 98, (h - 60) / 2, 60, 60, 3)
		local edge = Instance.new("UIStroke")
		edge.Color, edge.Thickness, edge.Parent = PaperUI.INK, 5, tick
	end
	if target > 1 and target <= 5 then
		for k = 1, target do
			local mark = write(paper, "Tally" .. k, "|", 36 + (k - 1) * 28, h * 0.6, 28, h * 0.36, 76, Enum.TextXAlignment.Center)
			if k > now then mark.TextColor3 = FADED; mark:FindFirstChildOfClass("UIStroke").Color = FADED end
		end
	elseif target > 5 then
		write(paper, "Count", PaperUI.commas(now) .. " / " .. PaperUI.commas(target), 36, h * 0.68, w - 160, h * 0.24, 50)
	end
end

-- api.goals(): the cork board was tapped.
function HangarWalls.new(playerGui, api)
	local holder, goalsGui, planeGui, built
	local goals, plane, cells = {}, {}, {}
	local missions

	local function drawGoals()
		local list = goalsGui:FindFirstChild("Slips")
		if list then list:Destroy() end
		list = box(goalsGui, "Slips", 0, 0, GOALS.px, GOALS.px * GOALS.h / GOALS.w)
		for i, m in (missions and missions.daily) or {} do
			if i > 3 then break end
			slip(list, i, m, 26, 164 + (i - 1) * 210, GOALS.px - 52, 200)
		end
	end

	local function build()
		holder = Instance.new("Folder")
		holder.Name = "HangarWalls"
		-- Left: the cork board of today's goals.
		local W, H = GOALS.px, GOALS.px * GOALS.h / GOALS.w
		goals.model, goals.face = stand("GoalsBoard", GOALS.w, GOALS.h, true, Color3.fromRGB(196, 140, 84))
		goals.model.Parent = holder
		goals.face.CanQuery = true -- (a SurfaceGui is tapped through its part: the mouse's ray must find it)
		goalsGui = canvas(playerGui, "HangarGoals", goals.face, GOALS)
		cork(goalsGui, W, H)
		local title = box(goalsGui, "Title", 40, 30, W - 80, 120, 1.5)
		dress(title, "cream", 2)
		write(title, "Words", "Today's goals", 20, 8, W - 120, 86, 96, Enum.TextXAlignment.Center)
		underline(title, "red", 70, 90, W - 220)
		drawGoals()
		local tap = Instance.new("TextButton")
		tap.Name, tap.Text, tap.BackgroundTransparency, tap.Size, tap.ZIndex = "Open", "", 1, UDim2.fromScale(1, 1), 10
		tap.Parent = goalsGui
		tap.Activated:Connect(function() api.goals() end)

		-- Right: the pegboard with your plane's notebook page, hung on a peg by a clip.
		W, H = PLANE.px, PLANE.px * PLANE.h / PLANE.w
		plane.model, plane.face = stand("PlaneBoard", PLANE.w, PLANE.h, false, PEG)
		plane.model.Parent = holder
		planeGui = canvas(playerGui, "HangarPlane", plane.face, PLANE)
		local back = box(planeGui, "Board", 0, 0, W, H)
		back.BackgroundTransparency, back.BackgroundColor3 = 0, PEG
		pegs(planeGui, W, H)
		local s = (W - 60) / PAGE.w
		local pw, ph = PAGE.w * s, PAGE.h * s
		local page = image(planeGui, "Page", Assets.hangarShelf.statsWide, (W - pw) / 2, (H - ph) / 2 + 40, pw, ph, 1)
		local cw, ch = CLIP[3] * s * 1.1, CLIP[4] * s * 1.1
		-- (the clip's jaw bites the page's top; the title sits clear below it)
		local clip = image(planeGui, "Clip", Assets.ingame.clipboard, page.Position.X.Offset + PAGE.tape[1] * s - cw / 2,
			page.Position.Y.Offset + PAGE.tape[2] * s - ch, cw, ch)
		clip.ImageRectOffset, clip.ImageRectSize = Vector2.new(CLIP[1], CLIP[2]), Vector2.new(CLIP[3], CLIP[4])
		local function onLine(n, tall) return PAGE.lines[n] * s - tall * 0.78 end -- the words' feet on ruled line n
		local left = (PAGE.margin + 24) * s
		write(page, "Title", "Your plane", left, onLine(1, 66), 250, 66, 76)
		underline(page, "blue", left, PAGE.lines[1] * s + 4, 250)
		for n, row in { { "Health", "red" }, { "Lift", "orange" }, { "Boost", "blue" } } do
			local name, colour = row[1], row[2]
			local y = PAGE.lines[n + 1] * s
			local first = PAGE.right * s - 30 - CELLS * (CELL + 4) -- (30 clear of the torn edge)
			local words = write(page, name, name, left, onLine(n + 1, 62), first - left - 6, 62, 66)
			local list = {}
			for k = 1, CELLS do
				local x = first + (k - 1) * (CELL + 4)
				local empty = image(page, name .. "Cell" .. k, Assets.hangar.bar.empty, x, y - CELL - 2, CELL, CELL)
				local fillClip = box(page, name .. "Fill" .. k, x, y - CELL - 2, CELL, CELL)
				fillClip.ClipsDescendants = true
				local fill = image(fillClip, "Crayon", Assets.hangar.bar[colour], 0, 0, CELL, CELL)
				local hatch = box(page, name .. "Hatch" .. k, x + 4, y - CELL + 2, CELL - 8, CELL - 8)
				hatch.ClipsDescendants, hatch.Visible = true, false
				for j = 0, 2 do -- three red crayon strokes across the cell: health a Repair gives back
					local stroke = box(hatch, "Stroke", j * 15 - 16, (CELL - 8) / 2 - 2, 64, 5, -50)
					stroke.BackgroundTransparency, stroke.BackgroundColor3 = 0.15, Color3.fromRGB(215, 40, 35)
				end
				list[k] = { empty = empty, clip = fillClip, fill = fill, hatch = hatch }
			end
			cells[name] = { words = words, cells = list }
		end

		local decor = workspace:FindFirstChild("Arena") and workspace.Arena:FindFirstChild("ClassroomDecor")
		local cup = decor and decor:FindFirstChild("PencilCupN1")
		if cup then
			cup = cup:Clone()
			cup:ScaleTo(cup:GetScale() * CUP.scale)
			cup.WorldPivot = (cup:GetBoundingBox()) -- (pivot at its middle: placed by its box below)
			for _, p in cup:GetDescendants() do if p:IsA("BasePart") then p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false end end
			cup.Name, cup.Parent = "PencilCup", holder
			goals.cup = cup
		end
		built = true
	end

	-- Five cells holding `value` out of `max` (FlightHUD's crayon cells, a fifth each); `cap` (in cells): cells past it
	-- are worn (faded) and `mend`: the empty cells under the cap are hatched (what a Repair gives back).
	local function show(row, value, max, cap, mend)
		for k, cell in row.cells do
			local f = max > 0 and math.clamp(value / max * CELLS - (k - 1), 0, 1) or 0
			cell.clip.Size = UDim2.fromOffset(CELL * f, CELL)
			cell.empty.ImageTransparency = cap and k - 1 >= cap - 0.01 and 0.75 or 0
			cell.hatch.Visible = mend == true and f < 1 and k - 1 < cap - 0.01
		end
	end

	local placedAt
	local self = {}
	function self.missions(list)
		missions = list
		if built then drawGoals() end
	end
	-- Called with the desk (every 0.1 s): shown while the plane is in its hangar.
	function self.update(live, visible)
		local body = live and live:FindFirstChild("Root")
		if not visible or not body or live:GetAttribute("State") ~= "DESK" then
			if holder then holder.Parent = nil; goalsGui.Enabled, planeGui.Enabled = false, false end
			placedAt = nil
			return
		end
		if not built then build() end
		holder.Parent, goalsGui.Enabled, planeGui.Enabled = workspace, true, true
		local health, cap, full = live:GetAttribute("Health") or 0, live:GetAttribute("MaxHealth") or 120, live:GetAttribute("OriginalHealth") or 120
		show(cells.Health, health, full, cap / full * CELLS, true)
		show(cells.Lift, live:GetAttribute("Lift") or 0, live:GetAttribute("LiftMax") or 90)
		local boostMax = live:GetAttribute("BoostMax") or 0
		show(cells.Boost, live:GetAttribute("Boost") or 0, boostMax)
		cells.Boost.words.Visible = boostMax > 0
		for _, cell in cells.Boost.cells do cell.empty.Visible, cell.clip.Visible = boostMax > 0, boostMax > 0 end
		if placedAt and (placedAt - body.Position).Magnitude < 1 then return end
		placedAt = body.Position
		local _, yaw = body.CFrame:ToOrientation()
		local base = CFrame.new(body.Position) * CFrame.Angles(0, yaw, 0)
		local eye = (base * CFrame.new(CAMERA)).Position
		local ignore = RaycastParams.new()
		ignore.FilterDescendantsInstances = { live, holder }
		local function floorAt(right, ahead)
			local spot = (base * CFrame.new(right, 0, -ahead)).Position
			local floor = workspace:Raycast(spot + Vector3.yAxis * 4, Vector3.yAxis * -40, ignore)
			return Vector3.new(spot.X, floor and floor.Position.Y or spot.Y, spot.Z)
		end
		for _, b in { { goals.model, GOALS }, { plane.model, PLANE } } do
			local at = floorAt(b[2].right, b[2].ahead)
			b[1]:PivotTo(CFrame.lookAt(at, Vector3.new(eye.X, at.Y, eye.Z)))
		end
		if goals.cup then
			local at = floorAt(CUP.right, CUP.ahead)
			local _, size = goals.cup:GetBoundingBox()
			goals.cup:PivotTo(CFrame.new(at + Vector3.yAxis * size.Y / 2) * CFrame.Angles(0, yaw, 0))
		end
	end
	return self
end

return HangarWalls
