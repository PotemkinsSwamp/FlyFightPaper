-- Settings on a taped sheet of lined paper (Alan's approved concept: assets/references/ui-concepts/settings.png).
-- Sliders are pencils on rulers, crosshair colours are dot stickers, choices are paper tabs.
-- Each setting is a block of pieces drawn round its own corner. A PC lays the blocks out on the one sheet as drawn. A
-- phone makes it a booklet (Alan 2026-12-14: on a phone settings sat off the paper; his idea): three pages written on
-- the background's own paper, so every setting sits on it, turned with tabs along its top line.
local Input = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local UI = require(Root.Shared.UIAssets)
local Art = UI.settings
local PaperUI = require(script.Parent.PaperUI)
local Touch = require(script.Parent.TouchControls)
local Audio = require(script.Parent.Audio)
local KeyBinds = require(Root.Shared.KeyBinds)
local SettingsScreen = {}

local COLORS = { "red", "blue", "green", "yellow", "purple", "white" }
local SWATCH = { green = Color3.fromRGB(60, 255, 90), red = Color3.fromRGB(255, 60, 70), blue = Color3.fromRGB(0, 235, 255),
	yellow = Color3.fromRGB(255, 225, 40), purple = Color3.fromRGB(190, 110, 255), white = Color3.fromRGB(250, 250, 250) }
local SIZES = { "Small", "Medium", "Large" }

-- The booklet's pages and where each block goes on them: { page, x, y } in the background picture's pixels. Its paper
-- spans 175-1815 across from 215 down, ruled every 40.7 from 281; a label's words sit on a ruled line when its top is 42
-- above it. Two rows a page, on the lines at 403 and 688 (a phone that shows more paper moves the pages down whole
-- lines); x stays right of the red margin line, either side of the middle rule (968) and clear of the notch.
local PAGES = { "Controls", "Sound & screen", "Crosshair" }
local LINE, ROW1, ROW2 = 40.7, 403 - 42, 688 - 42
local BOOK = {
	sensitivity = { 1, 300, ROW1 }, speedMatch = { 1, 300, ROW2 - 10 },
	autoFire = { 1, 1030, ROW1 }, launchThrow = { 1, 1400, ROW1 }, phoneButtons = { 1, 1030, ROW2 }, controls = { 1, 1030, ROW2 },
	matchTips = { 1, 1400, ROW2 },
	sound = { 2, 300, ROW1 }, music = { 2, 300, ROW2 },
	quality = { 2, 1030, ROW1 }, reducedShake = { 2, 1030, ROW2 },
	color = { 3, 300, ROW1 }, crosshairSize = { 3, 300, ROW2 },
}
local CONTENT = { top = 334, bottom = 842 } -- the tabs' bottom edge, and the lowest words (Music's 0% and 100%)
local OPEN_TAB = Color3.fromRGB(255, 214, 92) -- the open page's tab: yellow like a chosen setting

-- api = { save(settings), back() }
function SettingsScreen.new(playerGui, api)
	local cover, sheet = PaperUI.screen(playerGui, "SettingsScreen", Art.bg)
	local image, words = PaperUI.image, PaperUI.words
	local settings
	local refresh = {}
	local function save() api.save(settings) end
	-- A setting's pieces, drawn round its top-left corner (x, y on the PC's sheet).
	local blocks = {}
	local function block(name, x, y)
		local frame = Instance.new("Frame")
		frame.Name, frame.BackgroundTransparency, frame.Size = name, 1, UDim2.fromOffset(0, 0)
		frame.Position, frame.Parent = UDim2.fromOffset(x, y), sheet
		blocks[name] = frame
		return frame
	end

	local Options = require(script.Parent.Options)
	-- A pencil on a ruler. Drag the pencil (or click the ruler); the value saves when the mouse is released.
	local function slider(key, label, y, lo, hi, step, show, minLabel, maxLabel)
		local at = block(key, 280, y - 72)
		words(at, key .. "Label", label, 5, 0, 520, 60, 52)
		local ruler = image(at, key .. "Ruler", Art.ruler, 0, 72, 510, 72) -- (the ruler keeps its own thin shape)
		local pencil = Instance.new("ImageButton")
		pencil.Name, pencil.Image, pencil.BackgroundTransparency, pencil.AnchorPoint = key .. "Pencil", Art.pencil, 1, Vector2.new(0.5, 0.5)
		pencil.Size, pencil.ScaleType, pencil.ZIndex, pencil.Parent = UDim2.fromOffset(150, 52), Enum.ScaleType.Fit, 3, at
		local tag = image(at, key .. "Tag", Art.tag, 530, 64, 120, 88)
		local value = words(tag, "Value", "", 0, 0, 120, 88, 44)
		value.Size, value.TextXAlignment = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center
		-- Phones: the ends' words were about 10 points.
		PaperUI.phone(words(at, key .. "Min", minLabel, 5, 146, 120, 36, 30), { Size = UDim2.fromOffset(160, 50), TextSize = 42 })
		local max = words(at, key .. "Max", maxLabel, 410, 146, 100, 36, 30)
		max.TextXAlignment = Enum.TextXAlignment.Right
		PaperUI.phone(max, { Position = UDim2.fromOffset(350, 146), Size = UDim2.fromOffset(160, 50), TextSize = 42 })
		local left, width = 40, 510 - 80 -- the pencil's travel inside the ruler's ends
		refresh[key] = function()
			local t = math.clamp((settings[key] - lo) / (hi - lo), 0, 1) -- (older saves' steering went to 3)
			pencil.Position = UDim2.fromOffset(left + width * t, 108)
			value.Text = show(settings[key])
		end
		local dragging = false -- the mouse button or the finger (phones) that holds the pencil
		local function follow(screenX)
			local a, s = ruler.AbsolutePosition.X, ruler.AbsoluteSize.X
			local t = math.clamp((screenX - a - s * 40 / 510) / (s * width / 510), 0, 1)
			settings[key] = math.clamp(math.round((lo + t * (hi - lo)) / step) * step, lo, hi)
			refresh[key]()
			Options.apply(settings) -- heard and felt while dragging; saved on release
		end
		local function grab(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = input; follow(input.Position.X) end
		end
		pencil.InputBegan:Connect(grab)
		PaperUI.tapArea(pencil, true).InputBegan:Connect(grab) -- (a phone's finger-sized grab, PaperUI.tapArea)
		ruler.InputBegan:Connect(grab)
		Input.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input == dragging) then follow(input.Position.X) end
		end)
		Input.InputEnded:Connect(function(input)
			if dragging and (input == dragging or input.UserInputType == Enum.UserInputType.MouseButton1 and dragging.UserInputType == Enum.UserInputType.MouseButton1) then dragging = false; save() end
		end)
	end
	-- 1 (the default) in the middle; the top was 3 until Alan's phone run (2026-10-28: "no reason why anybody's using 3").
	slider("sensitivity", "Mouse sensitivity", 345, 0.2, 1.8, 0.1, function(v) return string.format("%.1f", v) end, "0.2", "1.8")
	slider("sound", "Sound", 580, 0, 1, 0.05, function(v) return string.format("%d%%", math.round(v * 100)) end, "0%", "100%")
	slider("music", "Music", 805, 0, 1, 0.05, function(v) return string.format("%d%%", math.round(v * 100)) end, "0%", "100%")

	-- Crosshair colour: dot stickers, a check on the chosen one, and a live preview card.
	local colour = block("color", 1010, 262)
	words(colour, "ColorLabel", "Crosshair color", 10, 0, 520, 60, 52)
	local check = image(colour, "Check", Art.check, 0, 0, 60, 60)
	check.ZIndex = 3 -- above the stickers
	for i, color in COLORS do
		local dot = Instance.new("ImageButton")
		dot.Name, dot.Image, dot.BackgroundTransparency = "Sticker" .. color, Art.sticker[color], 1
		dot.Position, dot.Size, dot.Parent = UDim2.fromOffset((i - 1) * 88, 83), UDim2.fromOffset(82, 82), colour
		local function pick() settings.crosshairColor = color; refresh.color(); save() end
		dot.Activated:Connect(pick)
		PaperUI.tapArea(dot, true).Activated:Connect(pick) -- (taller on a phone; the row is too close to grow sideways)
	end
	local card = image(colour, "CrosshairCard", Art.crosshairCard, 560, 8, 180, 180, 2)
	-- The booklet's Crosshair page has the room: a bigger preview card right of the stickers.
	PaperUI.phone(card, { Position = UDim2.fromOffset(1060, 220), Size = UDim2.fromOffset(340, 340) })
	local ring = Instance.new("Frame")
	ring.Name, ring.AnchorPoint, ring.Position, ring.BackgroundTransparency = "Ring", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), 1
	Instance.new("UICorner", ring).CornerRadius = UDim.new(0.5, 0)
	local stroke = Instance.new("UIStroke", ring)
	stroke.Thickness = 4
	ring.Parent = card
	local dotPreview = Instance.new("Frame")
	dotPreview.AnchorPoint, dotPreview.Position, dotPreview.BackgroundColor3 = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), SWATCH.green
	Instance.new("UICorner", dotPreview).CornerRadius = UDim.new(0.5, 0)
	dotPreview.Parent = card
	refresh.color = function()
		local i = table.find(COLORS, settings.crosshairColor) or 2
		check.Position = UDim2.fromOffset((i - 1) * 88 + 41, 124)
		stroke.Color = SWATCH[settings.crosshairColor] or SWATCH.blue
	end

	-- A row of paper tabs; the chosen one is bright.
	local rows = {}
	local function tabs(key, label, y, options, names, onImage, x)
		x = x or 1020
		local at = block(key, x, y - 72)
		words(at, key .. "Label", label, 0, 0, x == 1020 and 600 or 400, 60, 52)
		local row = {}
		for i, option in options do
			local tab = PaperUI.button(at, key .. tostring(option), Art.tabOff, names[i], (i - 1) * 200, 72, 185, 82, 0,
				function() settings[key] = option; refresh[key](); save() end, 40)
			PaperUI.phone(tab, { Size = UDim2.fromOffset(185, 104) }) -- taller for a finger on a phone
			PaperUI.phone(tab.Label, { TextSize = 48 })
			row[option] = tab
		end
		rows[key] = row
		refresh[key] = function()
			for option, tab in row do tab.Image = settings[key] == option and onImage or Art.tabOff end
		end
		return at
	end
	tabs("crosshairSize", "Crosshair size", 540, SIZES, SIZES, Art.tabOn)
	tabs("reducedShake", "Reduced shake", 720, { true, false }, { "On", "Off" }, Art.tabGreen)
	local tips = tabs("matchTips", "Match tips", 720, { true, false }, { "On", "Off" }, Art.tabGreen, 1440) -- the tips in your first matches
	tabs("quality", "Graphics quality", 895, { "Low", "Medium", "High" }, { "Low", "Medium", "High" }, Art.tabOn)
	-- Touch screens: Match tips is one tab (tap to switch, like Auto-fire), which leaves room beside it for Launch throw.
	-- (Launch throw used to take the Phone buttons' corner there and sat on top of Move, which could not be tapped.)
	local tipsOne = PaperUI.button(tips, "MatchTipsOne", Art.tabOff, "On", 0, 72, 185, 82, 0,
		function() settings.matchTips = not settings.matchTips; refresh.matchTips(); save() end, 40)
	PaperUI.phone(tipsOne, { Size = UDim2.fromOffset(185, 104) })
	PaperUI.phone(tipsOne.Label, { TextSize = 48 })
	local tipsPair = refresh.matchTips
	refresh.matchTips = function()
		tipsPair()
		local touch = Touch.active()
		rows.matchTips[true].Visible, rows.matchTips[false].Visible, tipsOne.Visible = not touch, not touch, touch
		tipsOne.Image, tipsOne.Label.Text = settings.matchTips and Art.tabGreen or Art.tabOff, settings.matchTips and "On" or "Off"
	end
	-- One tab under its label that switches a setting on and off (tap to switch).
	local function toggle(key, name, label, x, y, labelWidth)
		local at = block(key, x, y)
		local word = words(at, name .. "Label", label, 0, 0, labelWidth, 60, 52)
		local tab = PaperUI.button(at, name, Art.tabOff, "On", 0, 72, 185, 82, 0,
			function() settings[key] = not settings[key]; refresh[key](); save() end, 40)
		PaperUI.phone(tab, { Size = UDim2.fromOffset(185, 104) })
		PaperUI.phone(tab.Label, { TextSize = 48 })
		return at, word, tab
	end
	local function showToggle(key, tab)
		tab.Image, tab.Label.Text = settings[key] and Art.tabGreen or Art.tabOff, settings[key] and "On" or "Off"
	end
	-- Touch screens only: FIRE shoots by itself while the dot is on target (CombatController).
	local autoBlock, _, auto = toggle("autoFire", "AutoFire", "Auto-fire", 1640, 468, 260)
	refresh.autoFire = function()
		autoBlock.Visible = Touch.active()
		showToggle("autoFire", auto)
	end
	-- Touch screens only: move FIRE, 2, BOOST and BRAKE (TouchControls' editor; docs/plan/CONTROLS-PLAN.md). The sheet
	-- steps aside while you drag them over the game.
	-- (Right of the crosshair card. The whole ScreenGui is switched off while editing: MenuController re-shows the
	-- cover on every profile refresh.)
	local phoneButtons = block("phoneButtons", 1775, 262)
	words(phoneButtons, "PhoneButtonsLabel", "Phone buttons", 0, 0, 260, 60, 52)
	local move = PaperUI.button(phoneButtons, "MoveButtons", Art.tabOn, "Move", 0, 72, 185, 82, 0, function()
		cover.Parent.Enabled = false
		Touch.editLayout(function(layout)
			cover.Parent.Enabled = true
			if layout ~= false then settings.touchLayout = layout; save() end
		end)
	end, 40)
	PaperUI.phone(move, { Size = UDim2.fromOffset(185, 96) })
	PaperUI.phone(move.Label, { TextSize = 48 })
	refresh.moveButtons = function() phoneButtons.Visible = Touch.active() end
	-- PC only: change your keys (docs/plan/CONTROLS-PLAN.md part 2): a sticky note over the sheet, one tab per action.
	-- Click a tab, press a key. Clicking outside the note closes it.
	local panel = Instance.new("TextButton")
	panel.Name, panel.Text, panel.AutoButtonColor, panel.BackgroundTransparency = "KeysPanel", "", false, 1
	panel.Size, panel.ZIndex, panel.Visible, panel.Parent = UDim2.fromScale(1, 1), 8, false, sheet
	local note = image(panel, "Note", UI.ingame.stickyNote, 560, 170, 800, 740, -1)
	note.Active = true -- (a click on the note isn't a click outside it)
	local hint = words(note, "Hint", "", 70, 96, 660, 70, 44)
	local waiting -- the action whose key the next key press sets
	local keyTabs = {}
	local function row(action, label, i)
		words(note, action .. "Word", label, 90, 40 + i * 130, 280, 80, 56)
		keyTabs[action] = PaperUI.button(note, action .. "Key", Art.tabOff, "", 400, 40 + i * 130, 300, 100, 0, function() waiting = action; refresh.keys() end, 44)
	end
	row("boost", "Boost", 1)
	row("brake", "Brake", 2)
	row("gotIt", "Got it", 3)
	refresh.keys = function()
		local keys = KeyBinds.current(settings.keys)
		for action, tab in keyTabs do
			tab.Image, tab.Label.Text = waiting == action and Art.tabOn or Art.tabOff, waiting == action and "Press a key" or KeyBinds.name(keys[action])
		end
		hint.Text = waiting and "Press the key you want." or "Click a key to change it."
	end
	local function closeKeys() waiting, panel.Visible = nil, false end
	panel.Activated:Connect(closeKeys)
	cover:GetPropertyChangedSignal("Visible"):Connect(function() if not cover.Visible then closeKeys() end end)
	PaperUI.button(note, "Reset", UI.mainmenu.strip.yellow, "Reset", 150, 590, 230, 80, -1, function() waiting, settings.keys = nil, nil; refresh.keys(); save() end, 44)
	PaperUI.button(note, "Done", UI.mainmenu.strip.green, "Done", 420, 590, 230, 80, 1, closeKeys, 44)
	Input.InputBegan:Connect(function(input)
		if not waiting or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
		local key = input.KeyCode.Name
		if KeyBinds.name(key) then
			settings.keys, waiting = KeyBinds.set(settings.keys, waiting, key), nil
			refresh.keys(); save()
		else
			hint.Text = "That key has another job. Try a letter, Shift, Ctrl, Alt or Space."
		end
	end)
	local controls = block("controls", 1775, 262)
	words(controls, "ControlsLabel", "Controls", 0, 0, 260, 60, 52)
	PaperUI.button(controls, "ChangeKeys", Art.tabOn, "Keys", 0, 72, 185, 82, 0, function() panel.Visible = true; refresh.keys() end, 40)
	refresh.controls = function() controls.Visible = not Touch.active() end
	-- Touch screens only: close behind an enemy your speed eases down to its speed (FlightController, SpeedMatch).
	local speedMatch = block("speedMatch", 285, 935)
	words(speedMatch, "SpeedMatchLabel", "Speed match", 0, 10, 300, 60, 52)
	local match = PaperUI.button(speedMatch, "SpeedMatch", Art.tabOff, "On", 315, 0, 185, 82, 0,
		function() settings.speedMatch = not settings.speedMatch; refresh.speedMatch(); save() end, 40)
	PaperUI.phone(match, { Size = UDim2.fromOffset(185, 104) })
	PaperUI.phone(match.Label, { TextSize = 48 })
	refresh.speedMatch = function()
		speedMatch.Visible = Touch.active()
		showToggle("speedMatch", match)
	end
	-- The kid's throw when you press LAUNCH (LaunchThrow): one tab, tap to switch. It takes the room the device leaves
	-- free on a PC's sheet: beside the crosshair sizes on a PC (a touch screen has Auto-fire there), beside Match tips'
	-- one tab on a touch screen. The booklet gives it its own place.
	local throwBlock, _, throw = toggle("launchThrow", "LaunchThrow", "Launch throw", 1640, 468, 320)
	refresh.launchThrow = function()
		if not PaperUI.isPhone() then
			throwBlock.Position = Touch.active() and UDim2.fromOffset(1720, 648) or UDim2.fromOffset(1640, 468)
		end
		showToggle("launchThrow", throw)
	end
	refresh.crosshairSize = (function(base)
		return function()
			base()
			local s = ({ Small = 0.75, Medium = 1, Large = 1.4 })[settings.crosshairSize] or 1
			s *= card.Size.X.Offset / 180 -- (the booklet's bigger card shows a bigger crosshair)
			ring.Size, dotPreview.Size = UDim2.fromOffset(60 * s, 60 * s), UDim2.fromOffset(16 * s, 16 * s)
		end
	end)(refresh.crosshairSize)

	-- Red like every Back (Alan 2026-10-28: green, it looked like the tabs beside it).
	-- At the strip's own shape, under the Graphics row (Alan 2026-11-09: it sat over the High tab).
	local back = PaperUI.button(sheet, "Back", UI.range.stripRed, "Back", 1590, 985, 300, 66, 3, api.back, 44)
	PaperUI.phone(back.Label, { TextSize = 48 })

	-- A save the server refused says so, written on the sheet beside Back like the labels (it used to show nowhere).
	local notSaved = words(sheet, "NotSaved", "", 1000, 988, 560, 60, 52)
	notSaved.TextColor3 = Color3.fromRGB(190, 30, 30)
	PaperUI.fitWords(notSaved, 560)

	-- The phone's booklet, on the background picture (it fills the screen, so its paper is what the phone shows).
	local book = Instance.new("Frame")
	book.Name, book.BackgroundTransparency, book.Size, book.Parent = "Booklet", 1, UDim2.fromScale(1, 1), cover:WaitForChild("Backdrop")
	local body = Instance.new("Frame") -- the pages, moved down whole ruled lines on a phone that shows more of the paper
	body.Name, body.BackgroundTransparency, body.Size, body.Parent = "Pages", 1, UDim2.fromScale(1, 1), book
	local pages, pageTabs, open = {}, {}, 1
	for i in PAGES do
		local page = Instance.new("Frame")
		page.Name, page.BackgroundTransparency, page.Size, page.Visible, page.Parent = "Page" .. i, 1, UDim2.fromScale(1, 1), i == 1, body
		pages[i] = page
	end
	-- How much paper the phone shows: the picture fills the screen and is cropped from the bottom (PaperUI.screen); the
	-- safe area's bottom (above a home bar) is the last row a finger can use. Paper ends at 1000.
	local safe = playerGui:WaitForChild("SafeArea")
	local function centre()
		local full = cover.AbsoluteSize
		if full.X < 2 then return end
		local scale = math.max(full.X / PaperUI.W, full.Y / PaperUI.H)
		local shown = math.min(1000, (safe.AbsolutePosition.Y + safe.AbsoluteSize.Y - cover.AbsolutePosition.Y) / scale)
		local spare = shown - CONTENT.bottom - (ROW1 - CONTENT.top)
		body.Position = UDim2.fromOffset(0, math.max(0, math.floor(spare / 2 / LINE + 0.5)) * LINE)
	end
	cover:GetPropertyChangedSignal("AbsoluteSize"):Connect(centre)
	safe:GetPropertyChangedSignal("AbsoluteSize"):Connect(centre)
	centre()
	local function show(i)
		open = i
		for k, page in pages do page.Visible = k == i end
		for k, tab in pageTabs do tab.ImageColor3 = k == i and OPEN_TAB or Color3.new(1, 1, 1) end
	end
	-- A tab turns to its page: the paper's page sound, the page slides into place.
	for i, name in PAGES do
		-- (one size for the three names, the longest's: a row of names reads as one set)
		pageTabs[i] = PaperUI.button(book, "Tab" .. i, UI.unlock.buttonCream, name, 300 + (i - 1) * 375, 238, 360, 104, i == 2 and 1 or -1, function()
			if open == i then return end
			Audio.opened("paper")
			show(i)
			pages[i].Position = UDim2.fromOffset(40, 0)
			TweenService:Create(pages[i], TweenInfo.new(0.15, Enum.EasingStyle.Quad), { Position = UDim2.fromOffset(0, 0) }):Play()
		end, 52)
	end
	show(1)
	for name, at in BOOK do PaperUI.phone(blocks[name], { Parent = pages[at[1]], Position = UDim2.fromOffset(at[2], at[3]) }) end
	PaperUI.phone(back, { Parent = book, Position = UDim2.fromOffset(1600, 286), Size = UDim2.fromOffset(320, 70) })
	PaperUI.phone(notSaved, { Parent = book, Position = UDim2.fromOffset(1030, 800) })
	PaperUI.onPhone(function(phone) book.Visible = phone end)
	cover:GetPropertyChangedSignal("Visible"):Connect(function() if cover.Visible then show(1) end end) -- opens on its first page

	local self = { frame = cover }
	function self.update(player, profile)
		local reply = player:GetAttribute("MenuMessage") or ""
		notSaved.Text = reply:find("^Settings") and reply or ""
		-- Take the saved settings only when the screen opens, so a background refresh can't undo a drag.
		if not profile or not profile.settings or (settings and cover.Visible) then return end
		settings = profile.settings
		settings.crosshairColor = settings.crosshairColor or "blue"
		settings.crosshairSize = settings.crosshairSize or "Medium"
		settings.matchTips = settings.matchTips ~= false
		settings.autoFire = settings.autoFire ~= false
		settings.speedMatch = settings.speedMatch ~= false
		settings.launchThrow = settings.launchThrow ~= false
		for _, fn in refresh do fn() end
	end
	return self
end

return SettingsScreen
