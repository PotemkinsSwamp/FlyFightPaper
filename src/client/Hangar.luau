-- Hangar: a showroom of your builds, and a Customize binder that edits one. The first page is a real room
-- (HangarStage, Alan 2026-12-19): your planes hang on a pegboard, the picked one floats over a turntable with its name
-- and stats on an easel; tapping a hung plane picks the build you fly (in the Range it swaps your plane, and the board
-- holds only the Range's builds). The mechanic's Customize sign opens the binder (HangarCustomize; plan
-- docs/plan/HANGAR-PLAN.md). Saving makes a build the one you fly next, and at your desk "Save & fly" also refolds it.
local Root = game.ReplicatedStorage.FlyFightPaper
local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
local Aircraft = require(Root.Shared.Aircraft)
local Builder = require(Root.Shared.BuilderModel)
local Assets = require(Root.Shared.UIAssets)
local Art, Shelf = Assets.hangar, Assets.hangarShelf
local PaperUI = require(script.Parent.PaperUI)
local ScreenFit = require(script.Parent.ScreenFit)
local HangarStage = require(script.Parent.HangarStage)
local Customize = require(script.Parent.HangarCustomize)
local Parts = require(script.Parent.HangarParts)
local QuickBuild = require(Root.Shared.QuickBuild)
local ProfileCard = require(script.Parent.ProfileCard)
local TornPaper = require(script.Parent.TornPaper)
local PlaneLooks = require(script.Parent.PlaneLooks)
local Upgrades = require(Root.Shared.PartUpgrades)
local HangarTrailPreview = require(script.Parent.HangarTrailPreview)
local HangarWidgets = require(script.Parent.HangarWidgets)
local Chests = require(script.Parent.HangarChests)
local Report = require(script.Parent.Report)
local Hangar = {}

-- Studio dev mode: every part counts as owned at the level cap, and "Fly this build" sends the draft straight
-- to your plane for testing. Nothing here is saved or bought; live servers ignore it.
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
-- Not with the level test account (Alan's dev switch, docs/workshop/testing.md): it shows what that player sees.
local function sameValues(a, b)
	if a == b then return true end
	if type(a) ~= "table" or type(b) ~= "table" then return false end
	for key, value in a do
		if not sameValues(value, b[key]) then return false end
	end
	for key in b do
		if a[key] == nil then return false end
	end
	return true
end
local function devMode() return RunService:IsStudio() and game.Players.LocalPlayer:GetAttribute("DevAll") ~= false end
local everything = {}
for _, list in { Catalog.weapons, Catalog.utilities } do for _, part in list do everything[part.id] = true end end
for _, list in Catalog.structuresBySlot do for _, part in list do everything[part.id] = true end end

-- Bar ranges cover every body/nose/wing/tail swap on the starter build (measured 2026-10-08).
local STATS = {
	{ "Health", "red", "red", function(s) return s.health end, 60, 340, "%.0f" },
	{ "Speed", "blue", "blue", function(s) return s.speed end, 60, 150, "%.0f" },
	-- Turning is two stats (Alan): Climb = nose up/down (tail), Swerve = side to side (wings). Kid words, not pitch/yaw.
	{ "Climb", "green", "green", function(s) return s.pitch end, 70, 200, "%.0f" },
	{ "Swerve", "green", "green", function(s) return s.yaw end, 70, 175, "%.0f", Color3.fromRGB(150, 230, 255) },
	{ "Lift", "yellow", "orange", function(s) return s.lift end, 45, 120, "%.0fs" }, -- (every body with every part and load: 2026-12-15)
}
Hangar.STATS = STATS -- the in-game hangar menu shows the same rows
local NAME_MAX = 20 -- letters in a build's name (HangarService checks it too)
-- Mount tags on the Gear page, by mount size (picked to show on red or blue paper and the sky-blue photo).
local MOUNT_COLOURS = { light = Color3.fromRGB(70, 185, 80), medium = Color3.fromRGB(250, 200, 30), heavy = Color3.fromRGB(150, 80, 215) }
-- The Range's builds are a separate set (Alan 2026-10-21: "look slightly different so it's recognizable"): a pink tab,
-- pink photo paper, a pinned note on the shelf screen, a pink binder titled "Range Customize".
local RANGE_PINK, SKY_BLUE = Color3.fromRGB(240, 110, 130), Color3.fromRGB(140, 185, 230)
Hangar.RANGE_PINK = RANGE_PINK
-- Label and box colours on the stat sheet (white pieces, tinted).
local STAT_COLOURS = {
	Health = Color3.fromRGB(230, 90, 90), Speed = Color3.fromRGB(80, 140, 230), Climb = Color3.fromRGB(90, 180, 90),
	Swerve = Color3.fromRGB(90, 190, 200), Lift = Color3.fromRGB(245, 150, 60), Weight = Color3.fromRGB(175, 130, 220),
}
Hangar.STAT_COLOURS = STAT_COLOURS -- the desk's quick menu tints its rows the same

-- What a plane photo fetches before it shows: its visible parts and their looks.
local function photoAssets(model)
	local assets = {}
	for _, part in model.Appearance:GetChildren() do
		if part:IsA("BasePart") and not part:GetAttribute("SkinHidden") then
			table.insert(assets, part)
			for _, child in part:GetDescendants() do
				if child:IsA("SurfaceAppearance") or child:IsA("Decal") then table.insert(assets, child) end
			end
		end
	end
	return assets
end

-- Skins load ahead (Alan 2026-11-30, docs/decisions/2026-11-30-skins-load-ahead.md): once the join's loading is done,
-- each skin's photo is built out of sight on the build you fly, one at a time, exactly as a click builds it, so a later
-- click is one quick switch (crane and dragon took ~30 s from a click). Dragon and crane first, then the other shape
-- skins, then the hangar's order. It keeps going in matches: one small plane drawn faintly (a look's packs stream only
-- while drawn), then a pause. Its times go to the load log (LoadLog.note) for phone checks.
local WARM_DRAWN, WARM_GAP = 3, 5 -- seconds each skin stays drawn, and the pause before the next
local warming = false
function Hangar.warmSkins(getProfile)
	if warming then return end
	warming = true
	local player = game.Players.LocalPlayer
	local function getLoadout() -- the build you fly (the server's rule: your class's build, else your picked build)
		local class, presets = player:GetAttribute("SelectedClass"), getProfile() and getProfile().presets
		if class then return Catalog:classLoadout(class, 50) end
		local build = presets and presets[player:GetAttribute("SelectedPreset") or 1]
		return build and build.loadout
	end
	local Loading = require(script.Parent.Loading)
	local SkinFit = require(Root.Shared.SkinFit)
	local skins = require(Root.Shared.LooksRules).config().skins
	local rank, order = {}, {}
	for i, skin in skins do
		rank[skin.id] = if skin.id == "dragon" or skin.id == "origami_crane" then i elseif SkinFit.shapes[skin.id] then 100 + i else 200 + i
		table.insert(order, skin.id)
	end
	table.sort(order, function(a, b) return rank[a] < rank[b] end)
	task.spawn(function()
		while not (Loading.finished and getLoadout()) do task.wait(1) end
		-- Last in line (Alan 2026-12-14): after the sounds too (60 s at most); a click builds its own skin at once anyway.
		local since = os.clock()
		while not workspace:GetAttribute("SoundsLoaded") and os.clock() - since < 60 do task.wait(1) end
		local gui = Instance.new("ScreenGui")
		gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "SkinsAhead", false, -10
		gui.Parent = player.PlayerGui
		local times, started = {}, os.clock()
		for _, id in order do
			-- A slow device leaves it while a match is on (Alan 2026-12-26: memory first; a skin may show a moment late in the hangar).
			while Root:GetAttribute("LightMode") and player:GetAttribute("InMatch") do task.wait(2) end
			local loadout = getLoadout()
			local view = Instance.new("ViewportFrame")
			-- About the hangar photo's size: a phone fetches a look only as sharp as it's drawn.
			view.Size, view.Position, view.ImageTransparency, view.BackgroundTransparency, view.Interactable = UDim2.fromScale(0.45, 0.6), UDim2.fromScale(0.3, 0.2), require(game.ReplicatedFirst.FlyFightPaper.Unseen), 1, false
			local world = Instance.new("WorldModel")
			world.Parent = view
			local model = Instance.new("Model")
			model.Parent = world
			local camera = Instance.new("Camera")
			camera.Parent, view.CurrentCamera = view, camera
			view.Parent = gui
			local asked = os.clock()
			local ok = pcall(function()
				if not (Aircraft.build(model, Builder.new(Catalog, loadout).candidate, Catalog, true) and PlaneLooks.dressPreview(model, id)) then error("not built") end
				local center, size = model:GetBoundingBox()
				camera.CFrame = CFrame.lookAt(center.Position + Vector3.new(1, 0.8, 1).Unit * size.Magnitude, center.Position)
				ContentProvider:PreloadAsync(photoAssets(model))
				-- Once it has its shape it stands still (PlaneLooks): moving, it was drawn anew every frame, 4 to 6 ms a frame,
				-- 3 s out of every 8, while you flew (2026-12-21).
				task.wait(0.2)
				model:SetAttribute("Still", true)
			end)
			table.insert(times, string.format("%s %s", id, if ok then string.format("%.1f", os.clock() - asked) else "failed"))
			task.wait(WARM_DRAWN)
			view:Destroy()
			task.wait(WARM_GAP)
		end
		gui:Destroy()
		local line = string.format("%d in %.0f s: %s", #order, os.clock() - started, table.concat(times, ", "))
		print("FlyFightPaper skins ahead: " .. line)
		Root.RoundAction:FireServer("skinsAhead", line)
	end)
end

-- api = { action = RoundAction remote, back(), flown() (after Save & fly), fly(loadout) (Studio only) }
function Hangar.new(playerGui, api)
	local cover, sheet = PaperUI.screen(playerGui, "HangarScreen", Shelf.bg)
	cover.Active = true -- (a tap on its empty paper stops here: from the desk it opened the goals board or the chest behind)
	local backdrop = cover:FindFirstChild("Backdrop") -- the cork: behind the binder only (the first page is the room)
	local ui = HangarWidgets.new()
	local image, words, button = ui.image, ui.words, ui.button
	local content = Instance.new("Frame")
	content.Name, content.BackgroundTransparency, content.Size, content.Parent = "Content", 1, UDim2.fromOffset(PaperUI.W, PaperUI.H), sheet
	content.ZIndex = 2 -- in front of the shelf, so Customize stands on its top board (Alan 2026-10-21)

	local player = game.Players.LocalPlayer
	local state = { preset = player:GetAttribute("SelectedPreset") or 1, page = "shelf", slot = "body", mount = 1, angle = 0.5, pitch = -0.5, names = {} }
	-- Your plane waiting at its desk: only then can Save & fly refold it.
	local function atDesk()
		local plane = workspace:FindFirstChild("Planes") and workspace.Planes:FindFirstChild(tostring(player.UserId))
		return player:GetAttribute("InMatch") == true and plane ~= nil and plane:GetAttribute("State") == "DESK"
	end
	-- In the Range the hangar edits the Range's own five builds: every part, never flown in matches (TUTORIAL-PLAN).
	local function inRange()
		local plane = workspace:FindFirstChild("Planes") and workspace.Planes:FindFirstChild(tostring(player.UserId))
		return plane ~= nil and plane:GetAttribute("Pinned") ~= nil
	end
	local profile, render
	-- Customize is the board in the room (HangarParts). The old binder stays until Alan has compared them (Dev > Account >
	-- "Customize").
	local function onBoard() return Root:GetAttribute("OldHangar") ~= true end
	state.undo, state.sent = {}, {}
	-- The board saves by itself, a moment after the last change. sent: the build just saved, shown until the save is back.
	local function flush()
		if not state.dirty then return end
		state.dirty = nil
		local range, loadout = state.range and profile.rangePresets ~= nil, Builder.clone(state.builder.candidate)
		state.sent[(range and "range" or "my") .. state.preset] = { loadout = loadout, at = os.clock() }
		api.action:FireServer(range and "saveRangePreset" or "savePreset", { slot = state.preset, name = state.builds[state.preset].name, loadout = loadout })
	end
	local function commit()
		if state.classes and not state.range then return end -- (a preset's build is fixed: only its skin and trail change)
		local now = os.clock()
		state.dirty = now
		task.delay(0.8, function() if state.dirty == now then flush() end end)
	end
	cover:GetPropertyChangedSignal("Visible"):Connect(function() if not cover.Visible then flush() end end)
	local displayed, pending, previewNote -- the last complete plane and the one currently loading

	-- Back: from Customize to the shelf (unsaved changes ask once first), from the shelf out of the Hangar; opened from
	-- the fold cam's Buy (`state.direct`), straight back to the game (Alan 2026-12-04: you came in from the match).
	local back = PaperUI.button(sheet, "Back", Assets.range.stripRed, "Back", 22, 47, 300, 66, -3, function() -- the strip's own shape, clear of the photo
		if state.page == "shelf" then api.back(); return end
		if onBoard() then
			flush()
			local direct = state.direct
			state.page, state.trying, state.tryLook, state.swap, state.said, state.direct, state.before = "shelf", nil, nil, nil, nil, nil, nil
			if direct then api.back() else render() end
			return
		end
		if state.unsaved and not state.dropAsk then state.dropAsk = true; render(); return end
		local direct = state.direct
		state.page, state.trying, state.tryLook, state.dropAsk, state.direct = "shelf", nil, nil, nil, nil
		state.builder:reset(state.builds[state.preset].loadout, state.preset)
		if direct then api.back(); return end
		render()
	end, 54)
	back.ZIndex = 5
	-- Phones: in the top right corner, far from Roblox's own buttons (Alan 2026-12-20: below them, over the board's edge, it
	-- was "atrocious"). The corner is the screen's, clear of a notch; the sheet is narrower. `render` puts it there.
	local BACK_W, BACK_H = 300, 130 -- (130: a 44-point tap on a small phone)
	PaperUI.phone(back, { Size = UDim2.fromOffset(BACK_W, BACK_H) })
	local function corner() return (PaperUI.W + ScreenFit.view().X / ScreenFit.scale(0)) / 2 - BACK_W - 14 end -- Back's left edge on the sheet

	-- Tapping a hung plane picks that build: the one you fly next (in the Range it swaps your plane). On the Presets
	-- board it picks that ready-made plane (they can be flown but not changed).
	local function pick(i)
		if state.classes and not state.range then
			local class = state.builds[i]
			if not class or class.locked or class.id == player:GetAttribute("SelectedClass") then return end
			state.preset = i
			state.builder:reset(class.loadout, i)
			api.action:FireServer("selectClass", class.id)
		else
			if not state.builds[i] or (i == state.preset and not player:GetAttribute("SelectedClass")) then return end
			state.preset, state.trying, state.dropAsk = i, nil, nil
			state.builder:reset(state.builds[i].loadout, i)
			if state.range then api.action:FireServer("range", "load" .. i) else api.action:FireServer("selectPreset", i) end
		end
		render()
	end
	player:GetAttributeChangedSignal("SelectedClass"):Connect(function() if render and state.page == "shelf" then render() end end)
	local function switchShelf(classes)
		state.classes, state.builder, state.trying, state.dropAsk = classes, nil, nil, nil
		state.preset = 1
		local picked = player:GetAttribute("SelectedClass")
		if classes then
			for i, class in Catalog:classes() do if class.id == picked then state.preset = i end end
		elseif not picked then
			state.preset = player:GetAttribute("SelectedPreset") or 1
		end
		render()
	end
	-- Presets are the fixed planes, loadouts your own (in this code `class` is a preset and `preset` a saved loadout: the
	-- save keeps its names).
	local function board(act) return function(...) if state.ctx then act(state.ctx, ...) end end end
	local taps = {
		kind = board(Parts.turnTo), card = board(Parts.card), page = board(Parts.page), mount = board(Parts.mount),
		act = function(i) if state.acts and state.acts[i] then state.acts[i]() end end,
		pick = pick,
		tab = function(presets) if presets ~= (state.classes == true) then switchShelf(presets) end end,
		customize = function()
			state.page, state.slot, state.trying, state.tryLook = "customize", state.classes and not state.range and "skin" or "body", nil, nil
			if onBoard() then
				if state.slot == "body" then state.slot = "weapons" end
				state.undo, state.before, state.mount, state.pages = {}, nil, nil, nil
			end
			require(script.Parent.Audio).opened("paper") -- the binder opens
			render()
		end,
		rename = function() state.renaming = true; render() end,
	}
	local stage = HangarStage.new(cover, Catalog, taps)

	local function choose(pick, ...)
		state.builder.message = ""
		local ok, reason = pick(state.builder, ...)
		if not ok then
			reason = tostring(reason)
			if reason=="two weapon types per plane" then reason = "Two gear types per plane: one for left click, one for right click."
			elseif reason:find("capacity exceeds") then reason = "Too much weight for this body. Take some gear off or pick a bigger body."
			elseif reason:find("incompatible with ordered mount") then reason = "That gear is too big for that mount." end
			state.builder.message = reason
		end
		render()
	end
	-- Gear goes where it fits, moving others around if needed (BuilderModel.placeWeapon, Alan's note 20).
	local function placeWeapon(id)
		local ok, result = state.builder:placeWeapon(id, state.mount)
		if ok then state.mount = result end
		return ok, result
	end

	-- The stat sheet (concept hangar-shelf-screen.png): taped notebook paper, a coloured paper label per stat, five
	-- crayon boxes and the real number written after them, then the weight row (how much gear this body carries, "4/6").
	-- It lays itself out to fit its box (the shelf screen's is wide, the binder's tall). compare: the stats to measure
	-- against (the saved build while you try parts, or your build while looking at a part to buy); each number then
	-- shows its change in green or red (Alan 2026-10-21: the boxes alone lost the exact numbers).
	local GAIN, LOSS = "#1e7a32", "#b4231e"
	-- Where each stat name's letters fall inside a Kalam Bold line, in text sizes (left, right, top, bottom; measured in
	-- Studio 2026-11-08). Speed and Weight reach lower for their p and g.
	local LABEL_INK = {
		Health = { 0.032, 1.832, 0.160, 0.660 }, Speed = { 0, 1.651, 0.149, 0.819 }, Climb = { 0.021, 1.576, 0.160, 0.660 },
		Swerve = { 0, 1.907, 0.192, 0.660 }, Lift = { 0.032, 1.076, 0.160, 0.660 }, Weight = { 0.043, 1.917, 0.160, 0.830 },
	}
	-- The two stats papers at their own shapes and where they can be written on (fractions of the picture: right of the red
	-- margin, left of the torn right edge, under the tape, above the torn bottom edge).
	local PAPERS = {
		-- The original paper (Customize): each row written between two of its ruled lines (`lines`: where they cross the
		-- paper's middle, the first under the tape), the label, boxes and number at the sizes they always had (Alan
		-- 2026-11-10: "it fits inside the paper, like it's written on the lines"). label, box: widths, as shares of the paper.
		tall = { id = Shelf.statsPaper, shape = 720 / 800, area = { 0.15, 0.156, 0.955, 0.94 },
			lines = { 190 / 800, 266 / 800, 346 / 800, 431 / 800, 513 / 800, 597 / 800, 680 / 800 }, label = 0.3, box = 0.0583 },
		-- The same paper widened on both sides of its tape (tools/art/widen_paper.py; Hangar page): rows fill it evenly.
		wide = { id = Shelf.statsWide, shape = 926 / 800, area = { 0.12, 0.155, 0.94, 0.925 } },
	}
	local LABEL_SHAPE = 313 / 90 -- the stat label strip's own shape
	-- The stats paper at (x, y), `w` across, at its own shape (Alan 2026-11-09: papers never stretch, and the rows sit
	-- inside the paper with the same room above them, under the tape, as below them). `note`: a line written under the
	-- rows (the Presets page). Returns its height.
	local function statSheet(stats, compare, x, y, w, kind, note)
		local paper = PAPERS[kind or "tall"]
		local h = w / paper.shape
		-- Retained children can be older than a new sheet. Use explicit paper, strip, and ink layers.
		image(content, "StatsSheet", paper.id, x, y, w, h).ZIndex = 1
		local ax, ay = x + w * paper.area[1], y + h * paper.area[2]
		local aw, ah = w * (paper.area[3] - paper.area[1]), h * (paper.area[4] - paper.area[2])
		local rowTop, rowHeight, labelH, boxSize, gap, cap, wordScale
		if paper.lines then
			rowTop = function(i) return y + h * paper.lines[i] end
			rowHeight = function(i) return h * (paper.lines[i + 1] - paper.lines[i]) end
			labelH, boxSize, gap, wordScale = w * paper.label / LABEL_SHAPE, w * paper.box, w * 0.026, 1.15
			cap = function(i) return math.floor(rowHeight(i) * 0.9) end
		else
			local rows = #STATS + 1 + (note and 0.8 or 0)
			local rowH = ah / (rows + 0.7) -- 0.35 of a row free above and below
			ay += rowH * 0.35
			if note then
				local line = words(content, "ClassNote", note, ax, ay + rowH * (#STATS + 1), aw, rowH * 0.8, math.floor(rowH * 0.42))
				line.ZIndex, line.TextXAlignment = 3, Enum.TextXAlignment.Center
				if not line:GetAttribute("Fitted") then
					line:SetAttribute("Fitted", true)
					PaperUI.fitWords(line, aw)
				end
			end
			-- Label, five boxes and the number share the row's width: on a narrow paper they all shrink together.
			labelH, boxSize, gap, wordScale = rowH * 0.82, rowH * 0.62, rowH * 0.2, 1
			local fit = math.min(1, (aw - rowH * 1.1 - gap * 2) / (labelH * LABEL_SHAPE + 5 * boxSize * 1.14))
			labelH, boxSize = labelH * fit, boxSize * fit
			rowTop = function(i) return ay + (i - 1) * rowH end
			rowHeight = function() return rowH end
			cap = function() return math.floor(rowH * 0.62 * math.max(fit, 0.8)) end
		end
		local labelW = labelH * LABEL_SHAPE
		-- The number after the boxes, with its change when there is one (the font shrinks to fit the column).
		local function number(i, name, from, text, change)
			local top, rowH = rowTop(i), rowHeight(i)
			local value = words(content, name .. "Value", text, from, top + rowH * 0.1, ax + aw - from, rowH * 0.8, 40)
			value.ZIndex, value.RichText, value.TextScaled = 3, true, true
			local most = value:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
			most.MaxTextSize, most.Parent = cap(i), value
			if change and math.abs(change) >= 0.5 then
				value.Text = string.format('%s <font color="%s">%+.0f</font>', text, change > 0 and GAIN or LOSS, change)
			end
		end
		local function row(i, name, tint, filled, cells)
			local top, rowH = rowTop(i), rowHeight(i)
			local strip = image(content, name .. "Row", Shelf.statLabel, ax, top + (rowH - labelH) / 2, labelW, labelH)
			strip.ZIndex, strip.ImageColor3 = 2, tint
			-- The name sits in the middle of the label's visible paper (the art's opaque part: 2-98% across, 7-88% down),
			-- its letters with even room above and below and to the sides (Alan 2026-11-08: they filled the box). One size
			-- for every row: the tallest word (Weight, with its g) keeps 18% of the paper's height above and below.
			local boxX, boxW = ax + labelW * 0.022, labelW * 0.962
			local boxY, boxH = top + (rowH - labelH) / 2 + labelH * 0.067, labelH * 0.811
			local size = math.min(boxH * 0.64 / 0.67 * wordScale, boxW * 0.8 / 1.91)
			local ink = LABEL_INK[name] or LABEL_INK.Health
			local label = words(content, name .. "Name", name, boxX + boxW / 2 - (ink[1] + ink[2]) / 2 * size,
				boxY + boxH / 2 - (ink[3] + ink[4]) / 2 * size, 2.2 * size, size, size)
			label.ZIndex, label.TextYAlignment = 3, Enum.TextYAlignment.Top
			-- More than five boxes (Weight on a big body) share the five boxes' width.
			local cell = math.min(boxSize, boxSize * 5 / math.max(cells, 5))
			local from = ax + labelW + gap
			for k = 1, cells do
				local box = image(content, name .. "Box" .. k, k <= filled and Shelf.statBox or Shelf.statBoxEmpty, from + (k - 1) * cell * 1.14, top + (rowH - cell) / 2, cell, cell)
				box.ZIndex, box.ImageColor3 = 2, tint
			end
			return label, from + 5 * boxSize * 1.14 + gap * 0.6
		end
		for i, entry in STATS do
			local name, _, _, get, lo, hi, format = table.unpack(entry)
			local value = stats and get(stats) or lo
			local _, after = row(i, name, STAT_COLOURS[name], math.clamp(math.ceil((value - lo) / (hi - lo) * 5), 1, 5), 5)
			if stats then number(i, name, after, string.format(format, value), compare and value - get(compare)) end
		end
		if stats then
			local i = #STATS + 1
			local label, after = row(i, "Weight", STAT_COLOURS.Weight, stats.used_capacity, math.max(stats.capacity, 1))
			label.TextColor3 = stats.used_capacity >= stats.capacity and Color3.fromRGB(170, 30, 30) or PaperUI.INK
			number(i, "Weight", after, string.format("%d/%d", stats.used_capacity, stats.capacity)) -- its boxes already show the change
		end
		return h
	end

	-- The build's name on masking tape with a pencil (concept hangar-name-tape-a.png), on both screens: click the name
	-- or the pencil to type a new one (up to NAME_MAX letters, Roblox-filtered on the server). size = letter size.
	local function nameTag(parent, x, y, w, h, size)
		local build = state.builds[state.preset]
		image(parent, "NameTape", Assets.ingame.tapeLabel, x, y, w, h).ZIndex = 3 -- (the tape keeps its own shape)
		local nameBox, newBox = ui.instance(parent, "BuildName", "TextBox")
		if not nameBox:IsFocused() then nameBox.Text = build.name end
		nameBox.ZIndex = 4
		nameBox.PlaceholderText, nameBox.ClearTextOnFocus = "Name this build", false
		nameBox.Position, nameBox.Size, nameBox.BackgroundTransparency = UDim2.fromOffset(x + 30, y), UDim2.fromOffset(w - 130, h), 1
		nameBox.FontFace, nameBox.TextSize, nameBox.TextColor3 = PaperUI.font, size, PaperUI.INK
		nameBox.TextTruncate, nameBox.Parent = Enum.TextTruncate.AtEnd, parent
		if newBox then PaperUI.loud(PaperUI.crayon(nameBox)) end -- the build's name reads like a title (Alan 2026-11-08)
		local pencil = ui.instance(parent, "Rename", "ImageButton")
		pencil.Name, pencil.Image, pencil.BackgroundTransparency, pencil.Rotation = "Rename", Assets.settings.pencil, 1, -35
		-- (On a phone a bigger pencil: 26 tall was a 9-point tap. Square on a PC too: the picture keeps its shape, and its slim stick was half missed.)
		pencil.AnchorPoint, pencil.Position, pencil.Size = Vector2.new(0.5, 0.5), UDim2.fromOffset(x + w - 55, y + h / 2), UDim2.fromOffset(PaperUI.isPhone() and 130 or 96, PaperUI.isPhone() and 130 or 96)
		pencil.ZIndex, pencil.ScaleType, pencil.Parent = 4, Enum.ScaleType.Fit, parent
		if not newBox then return end
		pencil.Activated:Connect(function() nameBox:CaptureFocus() end)
		-- Clicking in selects the whole name, so typing replaces it (Ctrl+A isn't something a kid knows).
		nameBox.Focused:Connect(function() nameBox.SelectionStart, nameBox.CursorPosition = 1, #nameBox.Text + 1 end)
		nameBox:GetPropertyChangedSignal("Text"):Connect(function()
			if utf8.len(nameBox.Text) and utf8.len(nameBox.Text) > NAME_MAX then nameBox.Text = nameBox.Text:sub(1, utf8.offset(nameBox.Text, NAME_MAX + 1) - 1) end
		end)
		nameBox.FocusLost:Connect(function()
			local build = state.builds[state.preset]
			local name = nameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
			if name == "" or name == build.name then nameBox.Text = build.name; return end
			api.action:FireServer("renamePreset", { range = state.range, slot = state.preset, name = name })
			-- The save takes a couple of seconds: show the new name meanwhile instead of the old one (Alan 2026-10-21).
			state.names[(state.range and "range" or "my") .. state.preset] = { name = name, at = os.clock() }
			render()
		end)
	end

	local function putAway() -- no plane photo on this page: a loading one goes, the finished one waits for the next photo
		if pending then pending:Destroy(); pending = nil end
		if displayed then displayed.Parent = nil end
	end

	-- The plane in 3D. box = (x, y, w, h). On the shelf screen it sits on taped sky-blue paper; bare (the binder's
	-- left page, which is blue already) it fills the box with no paper (Alan 2026-10-21: a stretched photo looked bad).
	-- diagram (Gear page): a still view from above and behind (nose up) with a numbered tag on every mount.
	-- under: room kept free at the photo's bottom (its name tape sits there, on the photo).
	-- mystery: an unowned Secret skin (Alan 2026-12-11): no plane at all, a crayon drawing of its shape (that picture's id,
	-- or true for a "?" until it has one) on a ruled sheet taped to the page, the sheet the Trails tab lays there.
	local function preview(draft, box, diagram, bare, under, parent, skin, trailID, mystery)
		local content = parent or content
		local px, py, pw, ph = table.unpack(box)
		local vx, vy, vw, vh = px, py, pw, ph
		if mystery then
			putAway()
			local w = math.min(pw, ph * 720 / 800)
			local h = w * 800 / 720
			local sheet = image(content, "MysteryPaper", Shelf.statsPaper, px + (pw - w) / 2, py + (ph - h) / 2, w, h)
			sheet.ScaleType, sheet.ImageColor3 = Enum.ScaleType.Stretch, Color3.fromRGB(249, 249, 250)
			if mystery == true then -- (inside the sheet's clear area: 15-95.5% across, 15.6-94% down)
				PaperUI.loud(ui.words(sheet, "Unknown", "?", w * 0.3, h * 0.3, w * 0.5, h * 0.5, 220)).TextXAlignment = Enum.TextXAlignment.Center
			else
				local drawing = image(sheet, "Drawing", "rbxassetid://" .. mystery, w * 0.17, h * 0.25, w * 0.76, h * 0.56)
				drawing.ScaleType = Enum.ScaleType.Fit
			end
			return
		end
		local trailPage = trailID ~= nil
		local trailPaper
		if trailPage then
			-- Keep the ruled sheet at its printed shape. Its lines give the cloaking wake something to bend.
			vw = math.min(pw, ph * 720 / 800)
			vh = vw * 800 / 720
			vx, vy = px + (pw - vw)/2, py + (ph - vh)/2
			trailPaper = image(content, "TrailPaper", Shelf.statsPaper, vx, vy, vw, vh)
			trailPaper.ScaleType, trailPaper.ImageColor3 = Enum.ScaleType.Stretch, Color3.fromRGB(249, 249, 250)
		elseif not bare then
			local paper = image(content, "PreviewPaper", Art.preview, px, py, pw, ph, 0)
			paper.ScaleType, paper.ImageColor3 = Enum.ScaleType.Stretch, state.range and Color3.fromRGB(235, 165, 195) or SKY_BLUE
			vx, vy, vw, vh = px + pw * 0.07, py + ph * 0.13, pw * 0.86, ph * 0.74 - (under or 0)
		end
		-- The same plane in the same spot as the last redraw keeps its photo; a new plane loads behind the old one and
		-- swaps in when its pictures are ready (Alan 2026-11-14: every click reloaded the whole screen).
		local spot = content.Name .. table.concat(box, ",")
		local key = spot .. HttpService:JSONEncode({draft.body, draft.nose, draft.wings, draft.tail, draft.utility or "", draft.weapon_mounts, skin or "", diagram == true, under or 0, trailPage})
		if pending and pending:GetAttribute("PlaneKey") ~= key then
			pending:Destroy()
			pending = nil
		end
		if displayed then
			displayed.Position, displayed.Size = UDim2.fromOffset(vx, vy), UDim2.fromOffset(vw, vh)
			displayed.Parent = content
		end
		local ready = displayed and displayed:GetAttribute("PlaneKey") == key
		local view = if ready then displayed else pending
		if not ready then
			previewNote = ui.words(content, "PlanePreviewStatus", pending and pending:GetAttribute("PreviewError") and "Preview unavailable" or "Loading preview", vx, vy + vh - 40, vw, 40, 28)
			previewNote.TextXAlignment, previewNote.ZIndex = Enum.TextXAlignment.Center, 4
		end
		if view then
			view.Parent = content
			view:SetAttribute("PreviewTrail", trailID)
		else
			view = Instance.new("ViewportFrame")
			pending = view
			view:SetAttribute("PlaneKey", key)
			view:SetAttribute("PreviewReady", false)
			view:SetAttribute("PreviewTrail", trailID)
			-- Keep the viewport drawing while the last photo covers it. This starts streaming the engine's PBR packs.
			view.ImageTransparency = require(game.ReplicatedFirst.FlyFightPaper.Unseen)
			view.ZIndex, view.Name, view.BackgroundTransparency = 2, "PlanePreview", 1
			view.Position, view.Size = UDim2.fromOffset(vx, vy), UDim2.fromOffset(vw, vh)
			-- Softer fill and a warm key light so the folds show shading instead of flat colour.
			view.Ambient, view.LightColor, view.LightDirection = Color3.fromRGB(140, 140, 150), Color3.fromRGB(255, 250, 235), Vector3.new(-0.6, -1, -0.4)
			view.Parent = content
			local world = Instance.new("WorldModel")
			world.Parent = view
			local model = Instance.new("Model")
			model.Parent = world
			local built = Aircraft.build(model, draft, Catalog, true)
			local camera = Instance.new("Camera")
			camera.Parent, view.CurrentCamera, camera.FieldOfView = view, camera, if trailPage then 20 else 45
			-- Every build fills the same frame (Alan): the camera backs off until the plane's longer side (wingspan or
			-- nose to tail) nearly fills the frame's height; the wider frame takes the corners when it turns.
			local center, size = model:GetBoundingBox()
			-- (A frame taller than wide is limited by its width instead.)
			local distance = math.max(size.X, size.Z) / 2 * 1.05 / math.sin(math.rad(camera.FieldOfView / 2)) / math.min(1, vw / vh)
			local effect, currentTrail
			local target, cameraDistance = center.Position, distance
			local trailAngle, trailPitch = math.rad(7), -math.rad(28)
			local trailBounds
			local function aim()
				local angle, pitch = state.angle, state.pitch
				if trailPage then angle, pitch = trailAngle, trailPitch end
				if diagram then angle, pitch = 0, -1.2 end
				local orbit = CFrame.new(target) * CFrame.Angles(0, angle, 0) * CFrame.Angles(pitch, 0, 0)
				if trailBounds then
					-- Fit the plane and the narrow plume separately. Treating both as one full-width box
					-- wastes most of the sheet on empty foreground either side of the wake.
					local slope = math.tan(math.rad(camera.FieldOfView / 2))
					cameraDistance = 0
					for _, point in trailBounds do
						local q = orbit:PointToObjectSpace(point)
						cameraDistance = math.max(cameraDistance, q.Z + math.max(math.abs(q.X) / (vw/vh * 0.78), math.abs(q.Y) / 0.90) / slope)
					end
				end
				camera.CFrame = orbit * CFrame.new(0, 0, cameraDistance)
				if skin == "holographic" then
					-- Light the side of the foil being inspected. Keep the usual key for top views.
					local below = math.max(0, math.sin(pitch))
					local blend = below * below * (3 - 2 * below)
					view.LightDirection = Vector3.new(-0.6, 2 * blend - 1, -0.4)
				end
			end
			aim()
			-- Drag to turn the plane (mouse or a finger): sideways spins it, up and down tips it over to see the top or the
			-- underside.
			local last, finger
			local function press(input) return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch end
			view.InputBegan:Connect(function(input) if press(input) then last, finger = input.Position, input end end)
			view.InputEnded:Connect(function(input) if input == finger or input.UserInputType == Enum.UserInputType.MouseButton1 then last, finger = nil, nil end end)
			view.InputChanged:Connect(function(input)
				if last and not diagram and (input.UserInputType == Enum.UserInputType.MouseMovement or input == finger) then
					local dx, dy = (input.Position.X - last.X) * 0.015, (input.Position.Y - last.Y) * 0.015
					if trailPage then
						trailAngle += dx
						trailPitch = math.clamp(trailPitch - dy, -math.pi/2, math.pi/2)
					else
						state.angle += dx
						state.pitch = math.clamp(state.pitch - dy, -1.5, 1.5)
					end
					last = input.Position; aim()
				end
			end)
			-- Turns slowly by itself while nobody is dragging it.
			local spin = RunService.RenderStepped:Connect(function(dt)
				if displayed ~= view or not view.Parent or not cover.Visible then return end
				if trailPage then
					local selected = view:GetAttribute("PreviewTrail")
					local paper = view.Parent:FindFirstChild("TrailPaper")
					if not paper then return end
					if selected ~= currentTrail or (effect and effect.glass and effect.glass.Parent ~= paper) then
						if effect then effect:destroy(); effect = nil end
						currentTrail = selected
						if selected and selected ~= "" then effect = HangarTrailPreview.new(world, model, selected, paper) end
						-- In plane space the nose points toward -Z. The wake extends aft toward +Z.
						local nose = center.Position.Z - size.Z/2
						local aft = effect and effect.tail.Z + effect.length or center.Position.Z + size.Z/2
						target = Vector3.new(center.Position.X, center.Position.Y, nose + (aft - nose) * 0.55)
						trailBounds = {}
						local function boxCorners(frame, half)
							for x = -1, 1, 2 do
								for y = -1, 1, 2 do
									for z = -1, 1, 2 do
										table.insert(trailBounds, frame * Vector3.new(x * half.X, y * half.Y, z * half.Z))
									end
								end
							end
						end
						for _, part in model.Appearance:GetChildren() do
							if part:IsA("BasePart") and part.Transparency < 1 and part.LocalTransparencyModifier < 1 then
								boxCorners(part.CFrame, part.Size / 2)
							end
						end
						if effect then
							-- Sparks and smoke spread in the middle and fade away at the end.
							boxCorners(effect.frame * CFrame.new(0, 0, effect.length * 0.55), Vector3.new(2.8, 2.4, 0))
							table.insert(trailBounds, effect.frame * Vector3.new(0, -1.6, effect.length))
						end
						aim()
					end
					if effect then effect:step(dt, camera) end
				elseif not last and not diagram then state.angle += dt * 0.35; aim() end
			end)
			view.Destroying:Connect(function()
				spin:Disconnect()
				if effect then effect:destroy() end
			end)
			task.defer(function()
				local failedAsset
				local ran, loaded = pcall(function()
					if pending ~= view or not built then return false end
					if skin and not PlaneLooks.dressPreview(model, skin) then return false end
					if pending ~= view or not model.Parent then return false end
					local assets = photoAssets(model)
					local fetched = #assets > 0
					ContentProvider:PreloadAsync(assets, function(asset, status)
						if status ~= Enum.AssetFetchStatus.Success then
							fetched, failedAsset = false, tostring(asset) .. " (" .. status.Name .. ")"
						end
					end)
					return fetched
				end)
				if ran and loaded then RunService.RenderStepped:Wait() end
				if pending ~= view or not view.Parent then return end
				if not (ran and loaded) then
					view:SetAttribute("PreviewError", true)
					previewNote.Text = "Preview unavailable"
					warn("Hangar could not load plane preview", skin or draft.body, failedAsset or (not ran and loaded) or "model unavailable")
					return
				end
				local old = displayed
				displayed, pending = view, nil
				aim()
				view.ImageTransparency = 0
				view:SetAttribute("PreviewReady", true)
				if old then old:Destroy() end
				previewNote:Destroy()
				previewNote = nil
			end)
		end
		if diagram then
			local camera = view.CurrentCamera
			local body = Catalog:get(draft.body)
			local tan = math.tan(math.rad(camera.FieldOfView / 2))
			for i = 1, body.mount_count do
				-- Where the mount sits on screen (the preview has no flight body, so model space is the plane's frame).
				local at = camera.CFrame:PointToObjectSpace(Aircraft.mountOffset(i, body.visual_scale / 2, Aircraft.wingFit(draft.body, draft.wings, body.wing_shift), draft.weapon_mounts[i] or nil))
				local x = vx + vw * (0.5 + at.X / -at.Z / (2 * tan * vw / vh))
				local y = vy + vh * (0.5 - at.Y / -at.Z / (2 * tan))
				local chosen = i == state.mount
				-- Twice the size on a phone (Alan 2026-10-28: the numbers were too small to tap).
				local big = PaperUI.isPhone() and 2 or 1
				local r = (chosen and 19 or 15) * big
				local tag = button(content, "Mount" .. i, "", tostring(i), x - r, y - r, r * 2, r * 2, 0, function() state.mount = i; render() end, (chosen and 30 or 24) * big)
				tag.BackgroundTransparency, tag.BackgroundColor3, tag.ZIndex, tag.Label.ZIndex = 0, MOUNT_COLOURS[body.mount_types[i]], 3, 4
				local corner = tag:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",tag)
				corner.CornerRadius = UDim.new(0.5, 0)
				local ring = tag:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
				ring.Thickness, ring.Color, ring.Parent = chosen and 5 or 3, chosen and Color3.fromRGB(255, 255, 255) or PaperUI.INK, tag
			end
		end
	end

	local function save(fly)
		state.dropAsk = nil
		local range = state.range and profile.rangePresets ~= nil
		api.action:FireServer(range and "saveRangePreset" or "savePreset", { slot = state.preset, name = state.builds[state.preset].name, loadout = state.draft, fly = fly })
		if not fly then return end
		-- Save & fly closes the Hangar once the server says "Saved..."; a refusal keeps it open with the server's words
		-- (they used to arrive on a closed screen). No answer in time closes it as before.
		local before, asked = player:GetAttribute("MenuAnswer"), os.clock()
		while os.clock() - asked < 1.5 do
			local reply = player:GetAttribute("MenuAnswer") -- (HangarService:message: a count, then the words)
			if reply ~= before then
				if not reply:find("^%d+\nSaved") then return end
				break
			end
			task.wait(0.05)
		end
		api.flown()
	end

	-- The easel's rows for a plane: the binder's stats and its weight. against: the plane to show the changes from.
	-- wasUpgrades: that plane's upgrades then (an upgrade just made); upgrades: this one's, if not yours now.
	local function statRows(loadout, against, wasUpgrades, upgrades)
		local stats = Catalog:deriveStats(loadout, upgrades or profile.upgrades)
		local was, rows = against and Catalog:deriveStats(against, wasUpgrades or profile.upgrades), {}
		local function changed(now, before)
			local by = math.round(now) - math.round(before)
			return by ~= 0 and by or nil
		end
		for i, entry in STATS do
			local name, _, _, get, lo, hi, format = table.unpack(entry)
			local value = get(stats)
			rows[i] = { name = name, filled = math.clamp(math.ceil((value - lo) / (hi - lo) * 5), 1, 5), cells = 5, text = string.format(format, value), change = was and changed(value, get(was)) }
		end
		table.insert(rows, { name = "Weight", filled = stats.used_capacity, cells = math.max(stats.capacity, 1), change = was and changed(stats.used_capacity, was.used_capacity),
			text = string.format("%d/%d", stats.used_capacity, stats.capacity), warn = stats.used_capacity >= stats.capacity })
		return rows
	end
	-- Renaming (the easel's name or pencil was tapped): the name tape comes up to type on, at the top so a phone's keyboard
	-- doesn't cover it, and goes when the typing is done.
	local function renameTag(classes)
		if not state.renaming or classes then return end
		nameTag(content, 710, 70, 500, 68, 46)
		local box = content:FindFirstChild("BuildName")
		if box and not box:GetAttribute("Typing") then
			box:SetAttribute("Typing", true)
			box.FocusLost:Connect(function() state.renaming = nil; task.defer(render) end)
			task.defer(function() if box.Parent then box:CaptureFocus() end end)
		end
	end
	-- Customize as a board in the room (HangarParts, HangarStage), with your Paper, Undo and Fly laid over it.
	local setPaper = setmetatable({}, { __mode = "k" })
	-- The token plate moves until your first token is used, once you have flown a match (the plan: nothing new before it).
	-- One loop for the plate, stopped with it.
	local function beckon(plate, on)
		if plate:GetAttribute("Beckons") == on then return end
		plate:SetAttribute("Beckons", on)
		if not on then return end
		task.spawn(function()
			local grow = plate:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", plate)
			while plate.Parent and plate:GetAttribute("Beckons") do
				grow.Scale = 1 + 0.05 * math.max(0, math.sin(os.clock() * 4))
				RunService.RenderStepped:Wait()
			end
			grow.Scale = 1
		end)
	end
	local function drawBoard(builds, plane, range, classes, ownership, level)
		local phone = PaperUI.isPhone()
		local ctx = {
			state = state, builder = state.builder, profile = profile, range = range, classes = classes, catalog = Catalog, plane = plane, level = level,
			name = builds[state.preset].name, phone = phone, per = stage.perPage(phone), api = api, ui = ui, side = content, render = render, commit = commit, rows = statRows,
			clone = Builder.clone, same = Builder.equal,
			owned = function(part) return devMode() or range or Catalog:owns(profile.ownership, part.id, level) end,
			tryOn = function(act) -- a scratch copy that may wear anything
				local scratch = Builder.new(Catalog, state.builder.candidate, everything, 1e9)
				return act(scratch) and scratch.candidate or nil
			end,
		}
		Chests.receive(ctx)
		local view = Parts.describe(ctx)
		state.ctx, state.acts, state.draft = ctx, view.acts, state.builder.candidate
		stage.parts(view)
		-- Undo and Fly stand under the turntable, clear of the board, on any screen.
		local fit = ScreenFit.scale(0)
		local left = (PaperUI.W - ScreenFit.view().X / fit) / 2 -- the screen's left edge, on the sheet
		local stand, edge = stage.middle()
		local flyW = range and 340 or 250
		local flyX = math.min((stand - content.AbsolutePosition.X) / fit + 6, (edge - content.AbsolutePosition.X) / fit - flyW - 16) -- (from the sheet itself: a phone's notch had it over the <- arrow)
		local ranging = range and Root:GetAttribute("TutorialLesson") == "range" -- (the Range itself: your real upgrades work there)
		local paperShown = not range or state.practice ~= nil or ranging
		if paperShown then
			local holder, new = ui.instance(content, "PaperCount", "Frame")
			if new then
				holder.BackgroundTransparency = 1
				holder.Size = UDim2.fromOffset(130 * ProfileCard.PAPER_SHAPE, 130)
				setPaper[holder] = ProfileCard.paperSquare(holder, holder.Size.X.Offset)
			end
			holder.Position = UDim2.fromOffset(phone and left + 40 or 352, phone and 150 or 24)
			setPaper[holder](state.practice and state.practice.paper or player:GetAttribute("Paper") or profile.paper or 0)
		end
		local function strip(name, paper, label, x, y, w, h, turn, act, size)
			local got = button(content, name, "", label, x, y, w, h, turn, act, size)
			TornPaper.dress(got, paper, turn > 0 and 1 or 0)
			return got
		end
		-- Your tokens beside it, and Unfold once one is used. Not on the Presets board (nothing to upgrade there), nor in a lesson (its Paper is enough).
		local upgrading = not classes and not Root:GetAttribute("TutorialOpen")
		local plateW = 130 * ProfileCard.PAPER_SHAPE
		if upgrading or ranging then
			local tokens, used, sheets = Parts.tokens(ctx)
			local x, y = (phone and left + 40 or 352) + plateW + 44, phone and 150 or 24
			local holder, new = ui.instance(content, "TokenCount", "TextButton")
			if new then
				holder.BackgroundTransparency, holder.Text, holder.AutoButtonColor = 1, "", false
				holder.AnchorPoint, holder.Size = Vector2.new(0.5, 0.5), UDim2.fromOffset(plateW, 130)
				setPaper[holder] = ProfileCard.paperSquare(holder, plateW, true)
				PaperUI.onPress(holder, function() if state.ctx then Parts.toUpgrade(state.ctx) end end)
			end
			holder.Position = UDim2.fromOffset(x + plateW / 2, y + 65)
			setPaper[holder](tokens)
			beckon(holder, used == 0 and tokens > 0 and (profile.statistics and profile.statistics.matches or 0) > 0)
			if used + sheets > 0 and not atDesk() then
				strip("Unfold", "cream", "Unfold", x + plateW / 2 - 110, y + 142, 220, phone and 122 or 74, 2, function() Parts.unfold(ctx) end, phone and 60 or 46)
			end
		end
		-- Quick build: four buttons under the turntable, between the easel and the board. A phone has one that opens them.
		if upgrading and state.slot ~= "skin" and state.slot ~= "trail" then
			local middle, right = (stand - content.AbsolutePosition.X) / fit, (edge - content.AbsolutePosition.X) / fit - 16
			local half = math.min(326, right - middle)
			local function choice(i, x, y, w, h, size)
				local kind = QuickBuild.KINDS[i]
				strip("Quick" .. i, "cream", kind, x, y, w, h, i % 2 == 0 and 1 or -1, function() Parts.quick(ctx, kind) end, size)
			end
			if not phone then
				local w = (half * 2 - 3 * 12) / 4
				local tag = strip("QuickTag", "tape", "Quick build", middle - 160, 796, 320, 54, -0.6, function() end, 44)
				tag.Interactable = false
				for i = 1, 4 do choice(i, middle - half + (i - 1) * (w + 12), 858, w, 68, 46) end
			elseif state.quick then
				for i = 1, 4 do choice(i, flyX - 230 + (i - 1) % 2 * 245, i < 3 and 690 or 814, 235, 112, 62) end
			else
				strip("QuickOpen", "cream", "Quick build", flyX - 230, 814, 480, 112, -1, function() state.quick = true; render() end, 66)
			end
		end
		if view.canUndo then strip("Undo", "cream", "Undo", flyX - 230, 944, 210, 96, -2, function() Parts.undo(ctx) end, 50) end
		strip("Fly", "orange", range and "Test in Range" or "Fly", flyX, 936, flyW, 108, 1.5, function()
			-- The plane on this page is the one you fly, also when another was picked (a preset picked, then Customize on Loadout 1).
			local class = classes and builds[state.preset].id or nil
			if not range and (class ~= player:GetAttribute("SelectedClass") or not class and state.preset ~= (player:GetAttribute("SelectedPreset") or 1)) then
				api.action:FireServer(class and "selectClass" or "selectPreset", class or state.preset)
			end
			state.dirty = nil
			if class then -- (its build can't change, so there is nothing to save: its own slot number is a loadout's)
				if atDesk() then api.flown() else api.play() end
			elseif range or atDesk() then save(true)
			elseif devMode() then api.fly()
			else
				state.dirty = os.clock()
				flush()
				api.play()
			end
		end, 58)
		renameTag(classes)
		if state.chestPanel then Chests.draw(ctx) end
	end

	-- The screen's name for telemetry (Report): the Range's hangar is practice, not a shop.
	local function screenName() return state.range and "range" or state.page == "customize" and "customize" or "hangar" end
	-- A lesson's Hangar (the Hangar Tour, the Crash Course) has upgrades of its own: every part Crumpled and Paper to fill one bar
	-- (Alan 2026-12-26), so a lesson never spends yours and works again on a replay. Nothing of it is sent to the server.
	local real, worn -- the profile as it came; the Range plane wearing the practice upgrades
	local function practise()
		local on = state.range and real ~= nil and Root:GetAttribute("TutorialOpen") == true and Root:GetAttribute("TutorialLesson") ~= "range"
		if on ~= (state.practice ~= nil) then state.practice, state.made = on and { upgrades = {}, paper = Upgrades.BAR * Upgrades.price({}, "") } or nil, nil end
		profile = real
		if on then
			profile = table.clone(real)
			profile.upgrades, profile.ownership = state.practice.upgrades, {}
		end
		if real then PlaneLooks.upgrades = profile.upgrades end
	end
	Root:GetAttributeChangedSignal("TutorialOpen"):Connect(function()
		if not state.practice or Root:GetAttribute("TutorialOpen") then return end
		practise()
		if worn and worn.Parent then worn:SetAttribute("Conditions", Upgrades.plane(state.draft, real.upgrades)) end
		worn, state.before, state.upgradesBefore = nil, nil, nil
		task.defer(function() if cover.Visible then render() end end) -- (the whole lesson skipped with the Hangar open: your own again)
	end)
	render = function()
		practise()
		ui.begin()
		local customizing = state.page == "customize" and onBoard()
		local room = (state.page == "shelf" or customizing) and profile ~= nil
		cover.BackgroundTransparency = room and 1 or 0
		if backdrop then backdrop.Visible = not room end
		if not room then stage.hide(); state.renaming = nil end
		-- A small computer screen: Back drops until its word clears Roblox's own buttons, which never shrink (1366 x 768,
		-- 2026-12-19). 80 is its drawn height, kept from 1080p up.
		if PaperUI.isPhone() then
			back.Position = UDim2.fromOffset(corner() + BACK_W / 2, BACK_H / 2)
		else
			back.Position = UDim2.fromOffset(22 + BACK_W / 2, math.max(80, GuiService.TopbarInset.Max.Y / ScreenFit.scale(0) * 1.1 + 16))
		end
		if not profile then ui.finish(); return end
		-- Telemetry (Report): the page shown, and a card tried on that isn't yours yet (not in the Range: practice).
		local part, look = state.trying, not state.trying and state.tryLook
		local tried = state.page == "customize" and not state.range and (part or look)
		local owned = part and Catalog:owns(profile.ownership, part.id, player:GetAttribute("Level") or 1)
			or look and profile.looks and profile.looks.owned[look.id] == true
		Report.looking(tried and not owned and tried.id or nil)
		if cover.Visible then Report.screen(screenName()) end
		local range = state.range and profile.rangePresets ~= nil
		local classes = state.classes and not range
		local builds = range and profile.rangePresets or profile.presets
		if classes then
			builds = {}
			for i, class in Catalog:classes() do
				local own = player:GetAttribute("Level") or 1
				builds[i] = { id = class.id, name = class.name, loadout = Catalog:classLoadout(class.id, 50), locked = own < class.min_level and class.min_level or nil }
			end
		end
		-- A plane's key in the save's looks.worn (LooksRules.plane): its skin and trail belong to it, like its weapons
		-- (Alan 2026-12-19: "that goes on the loadout. It doesn't go on the account").
		local function planeKey(i) return range and "range" .. i or classes and "class:" .. builds[i].id or "loadout" .. i end
		for i, build in builds do -- a build the board just saved, until the save is back
			local sent = not classes and state.sent[(range and "range" or "my") .. i]
			if sent and os.clock() - sent.at < 8 then
				if builds == profile.presets or builds == profile.rangePresets then builds = table.clone(builds) end
				builds[i] = { name = build.name, loadout = sent.loadout }
			end
		end
		local dev = devMode()
		local level = (dev or range or classes) and 50 or player:GetAttribute("Level") or 1
		local ownership = (dev or range or classes) and everything or profile.ownership
		local saved = builds[state.preset].loadout
		state.builder = state.builder or Builder.new(Catalog, saved, ownership, level)
		state.builder:update({ selectedLoadout = saved, selectedRevision = state.preset, profile = { ownership = ownership, level = level, upgrades = profile.upgrades } })
		local builder = state.builder
		local draft = builder.candidate
		state.builds, state.draft = builds, draft
		-- A rename still saving (or just saved: the server may have filtered it) shows the typed name for 10 s.
		for i, build in builds do
			local pending = state.names[(range and "range" or "my") .. i]
			if pending and os.clock() - pending.at < 10 then build.name = pending.name end
		end
		-- Unsaved: the draft differs from the saved build (compared after the same mount clean-up the draft had).
		local savedBuild = Builder.new(Catalog, saved).candidate
		state.unsaved = not Builder.equal(draft, savedBuild)

		if state.page == "shelf" then
			putAway() -- (ui.finish below clears the binder: with the photo still in it, the next Customize broke, 2026-12-19)
			local class = player:GetAttribute("SelectedClass")
			local skins = {} -- the skin each plane wears (nothing tried on here)
			for i in builds do skins[i] = Customize.shownSkin({ state = {}, profile = profile, plane = planeKey(i) }) end
			local ring -- the plane you fly: your class's on the Presets board, your picked build on your own (none while you fly a preset)
			if classes then
				for i, build in builds do if build.id == class then ring = i end end
			elseif not (class and not range) then ring = state.preset end
			-- The easel's page: the same rows as the binder's stats paper (statSheet).
			local rows = statRows(draft)
			if classes then table.remove(rows) end -- (no weight: a preset can't be rebuilt, and its note takes the room)
			stage.show({ builds = builds, ring = ring, classes = classes == true, range = range == true,
				tabs = not range and not Root:GetAttribute("TutorialOpen"), skins = skins, skin = skins[state.preset], draft = draft,
				title = builds[state.preset].name, rows = rows, sign = classes and "Skins & trails" or "Customize",
				-- Presets: how to fly each one, on the paper under the rows (Alan 2026-12-23).
				note = classes and Catalog:classById(builds[state.preset].id).description or nil })
			if range then
				-- Purple, and under Back on a phone (Alan 2026-10-28: red and on top of the moved Back, it read as a second Back).
				-- At the strip's own shape (1024 x 227), the words between its ends. Short enough to clear the first plane's ring.
				local note = image(content, "RangeNote", Assets.range.stripPurple, 15, PaperUI.isPhone() and 390 or 170, 232, 51, -4)
				local text = words(note, "Label", "Practice only", 22, 0, 188, 51, 36)
				text.TextXAlignment = Enum.TextXAlignment.Center
				if not text:GetAttribute("Fitted") then text:SetAttribute("Fitted", true); PaperUI.fitWords(text, 188) end
			end
			renameTag(classes)
			ui.finish()
			return
		end
		if customizing then
			putAway()
			drawBoard(builds, planeKey(state.preset), range, classes, ownership, level)
			ui.finish()
			return
		end
		local binder = ui.instance(content, "BinderSide", "Frame")
		binder.Name, binder.BackgroundTransparency, binder.Size, binder.Parent = "BinderSide", 1, UDim2.fromOffset(PaperUI.W, PaperUI.H), content
		binder.Position = UDim2.fromOffset(0, PaperUI.H * (1 - Customize.BINDER_SCALE) / 2) -- the same cork above and below
		local shrink = binder:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
		shrink.Scale, shrink.Parent = Customize.BINDER_SCALE, binder
		Customize.draw(binder, {
			ui = ui, side = content, -- the unshrunk sheet: the stats paper, Save and Fly sit there
			corner = PaperUI.isPhone() and corner() or nil, -- a phone's Back starts here: your Paper stands left of it
			state = state, builder = builder, draft = draft, profile = profile, range = range, classes = classes, dev = devMode(), catalog = Catalog,
			plane = planeKey(state.preset), -- whose skin and trail the Skins and Trails pages show and change
			owned = function(part) return devMode() or range or Catalog:owns(profile.ownership, part.id, player:GetAttribute("Level") or 1) end,
			choose = choose, placeWeapon = placeWeapon, statSheet = statSheet, preview = preview, nameTag = nameTag,
			-- A card being tried on: the same change on a scratch copy of the build, so the real one is untouched.
			tryOn = function(pick, any) -- any: a part you don't own yet, or above your level
				local scratch = Builder.new(Catalog, draft, any and everything or ownership, any and 1e9 or level)
				return pick(scratch) and scratch.candidate or nil
			end,
			save = save, atDesk = atDesk, api = api, render = render, mountColours = MOUNT_COLOURS,
		})
		ui.finish()
	end

	local self = { frame = cover, screen = screenName }
	-- The Hangar Tour (TutorialLessons) watches what the player does here (page, tab, picked build, spot, draft) and
	-- can turn back to the binder or close it. ponytail: there is one Hangar screen, so a module field is enough.
	-- api and fly: the board's own taps, and its Fly (the Crash Course's hangar walk presses them: CrashCourse).
	Hangar.tour = { api = taps, fly = function() save(true) end, state = state, render = function() render() end, close = function() api.flown() end, whirl = function() stage.whirl() end,
		-- The Range's plane wears the lesson's upgrades too, on this screen.
		wear = function(plane)
			if not state.practice or not state.draft then return end
			local conditions = Upgrades.plane(state.draft, state.practice.upgrades)
			if plane:GetAttribute("Conditions") ~= conditions then worn = plane; plane:SetAttribute("Conditions", conditions) end
		end }
	-- Only refresh for displayed data. Dictionary order can change between identical network snapshots.
	local shown
	local account
	function self.update(player, newProfile)
		-- Another account (the Dev menu's level account, the test account): nothing of the one before stays in here.
		local now = tostring(player:GetAttribute("DevAll")) .. tostring(player:GetAttribute("TestAccount"))
		if account ~= now then
			if account then
				state.builder, state.dirty, state.unsaved, state.wearing, state.trying, state.tryLook, state.swap, state.before = nil, nil, nil, nil, nil, nil, nil, nil
				state.undo, state.sent, shown = {}, {}, nil
			end
			account = now
		end
		local key = newProfile and {player:GetAttribute("Paper") or newProfile.paper, newProfile.ownership, newProfile.upgrades, newProfile.tokensBought, newProfile.unfolds, newProfile.looks, newProfile.presets, newProfile.rangePresets, newProfile.chests, newProfile.chestPaperAllowed, newProfile.dailyGift, newProfile.capsule,
			player:GetAttribute("MenuMessage"), atDesk(), player:GetAttribute("Level"), devMode(), PaperUI.isPhone()}
		if sameValues(key, shown) and #content:GetChildren() > 0 then return end
		shown, real = key, newProfile
		render()
	end
	function self.draft() return state.draft end
	-- Opening the hangar shows the shelf on the build you fly, unless you left changes unsaved: then it reopens
	-- Customize on them. Opened in the Range it shows the Range's builds (switching lists drops the other list's draft).
	-- page "customize" (the desk's Customize button) opens straight on the binder; slot: on that tab, on your own
	-- loadout even if you fly a preset (the unlock card's Put it on / See it). part: a part's or look's id to open trying
	-- on, its Buy showing (the fold cam's Buy, Alan 2026-12-04). Opened straight on the binder, Back leaves the Hangar: the
	-- room is not where you were (Alan 2026-12-20).
	function self.open(page, slot, part)
		state.chestPanel = nil
		local range = inRange()
		local selected = range and (player:GetAttribute("RangeSlot") or 1) or player:GetAttribute("SelectedPreset") or 1
		local unsaved = range == state.range and state.unsaved
		if range ~= state.range then state.builder = nil end
		state.range = range
		-- A preset opens on the Presets board, even from the desk's Customize (nothing on it can be changed); the Hangar Tour
		-- always uses your own loadouts.
		local looks = slot == "skin" or slot == "trail"
		local classes = (not slot or looks) and not range and not unsaved and not Root:GetAttribute("TutorialOpen") and player:GetAttribute("SelectedClass") ~= nil
		if classes and not looks then page = nil end
		if classes ~= (state.classes == true) then state.builder = nil end
		state.classes = classes
		if classes then
			for i, class in Catalog:classes() do if class.id == player:GetAttribute("SelectedClass") then selected = i end end
		end
		state.page, state.dropAsk, state.trying, state.tryLook = (unsaved or page == "customize") and "customize" or "shelf", nil, nil, nil
		if page == "customize" and (slot or not unsaved) then state.slot = slot or "body" end
		state.direct = page == "customize" or nil
		local try = part ~= nil and state.page == "customize" and state.slot == slot
		if try and (slot == "skin" or slot == "trail") then
			state.tryLook = require(Root.Shared.LooksRules).item(part)
			state.focusLook = part
		elseif try then
			state.trying = Catalog:get(part)
		end
		if onBoard() then
			if state.slot == "body" and not slot then state.slot = "weapons" end
			state.undo, state.before, state.mount, state.pages, state.swap, state.said, state.focus = {}, nil, nil, nil, nil, nil, part
		end
		if not unsaved then
			state.preset = selected
			if state.builder and state.builds and state.builds[selected] then state.builder:reset(state.builds[selected].loadout, selected) end
		end
		shown = nil
	end
	return self
end

return Hangar
