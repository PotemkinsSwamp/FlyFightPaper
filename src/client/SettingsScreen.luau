-- Settings on a taped sheet of lined paper (Alan's approved concept: assets/references/ui-concepts/settings.png).
-- Sliders are pencils on rulers, crosshair colours are dot stickers, choices are paper tabs.
local Input = game:GetService("UserInputService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Art = require(Root.Shared.UIAssets).settings
local PaperUI = require(script.Parent.PaperUI)
local Touch = require(script.Parent.TouchControls)
local KeyBinds = require(Root.Shared.KeyBinds)
local SettingsScreen = {}

local COLORS = { "red", "blue", "green", "yellow", "purple", "white" }
local SWATCH = { green = Color3.fromRGB(60, 255, 90), red = Color3.fromRGB(255, 60, 70), blue = Color3.fromRGB(0, 235, 255),
	yellow = Color3.fromRGB(255, 225, 40), purple = Color3.fromRGB(190, 110, 255), white = Color3.fromRGB(250, 250, 250) }
local SIZES = { "Small", "Medium", "Large" }

-- api = { save(settings), back() }
function SettingsScreen.new(playerGui, api)
	local cover, sheet = PaperUI.screen(playerGui, "SettingsScreen", Art.bg)
	local image, words = PaperUI.image, PaperUI.words
	local settings
	local refresh = {}
	local function save() api.save(settings) end

	local Options = require(script.Parent.Options)
	-- A pencil on a ruler. Drag the pencil (or click the ruler); the value saves when the mouse is released.
	local function slider(key, label, y, lo, hi, step, show, minLabel, maxLabel)
		words(sheet, key .. "Label", label, 285, y - 72, 520, 60, 52)
		local ruler = image(sheet, key .. "Ruler", Art.ruler, 280, y, 510, 72) -- (the ruler keeps its own thin shape)
		local pencil = Instance.new("ImageButton")
		pencil.Name, pencil.Image, pencil.BackgroundTransparency, pencil.AnchorPoint = key .. "Pencil", Art.pencil, 1, Vector2.new(0.5, 0.5)
		pencil.Size, pencil.ScaleType, pencil.ZIndex, pencil.Parent = UDim2.fromOffset(150, 52), Enum.ScaleType.Fit, 3, sheet
		local tag = image(sheet, key .. "Tag", Art.tag, 810, y - 8, 120, 88)
		local value = words(tag, "Value", "", 0, 0, 120, 88, 44)
		value.Size, value.TextXAlignment = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center
		-- Phones: the ends' words were about 10 points.
		PaperUI.phone(words(sheet, key .. "Min", minLabel, 285, y + 74, 120, 36, 30), { Size = UDim2.fromOffset(160, 50), TextSize = 42 })
		local max = words(sheet, key .. "Max", maxLabel, 690, y + 74, 100, 36, 30)
		max.TextXAlignment = Enum.TextXAlignment.Right
		PaperUI.phone(max, { Position = UDim2.fromOffset(630, y + 74), Size = UDim2.fromOffset(160, 50), TextSize = 42 })
		local left, width = 280 + 40, 510 - 80 -- the pencil's travel inside the ruler's ends
		refresh[key] = function()
			local t = math.clamp((settings[key] - lo) / (hi - lo), 0, 1) -- (older saves' steering went to 3)
			pencil.Position = UDim2.fromOffset(left + width * t, y + 36)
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
	words(sheet, "ColorLabel", "Crosshair color", 1020, 262, 520, 60, 52)
	local check = image(sheet, "Check", Art.check, 0, 0, 60, 60)
	check.ZIndex = 3 -- above the stickers
	for i, color in COLORS do
		local dot = Instance.new("ImageButton")
		dot.Name, dot.Image, dot.BackgroundTransparency = "Sticker" .. color, Art.sticker[color], 1
		dot.Position, dot.Size, dot.Parent = UDim2.fromOffset(1010 + (i - 1) * 88, 345), UDim2.fromOffset(82, 82), sheet
		local function pick() settings.crosshairColor = color; refresh.color(); save() end
		dot.Activated:Connect(pick)
		PaperUI.tapArea(dot, true).Activated:Connect(pick) -- (taller on a phone; the row is too close to grow sideways)
	end
	local card = image(sheet, "CrosshairCard", Art.crosshairCard, 1570, 270, 180, 180, 2)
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
		check.Position = UDim2.fromOffset(1010 + (i - 1) * 88 + 41, 386)
		stroke.Color = SWATCH[settings.crosshairColor] or SWATCH.blue
	end

	-- A row of paper tabs; the chosen one is bright.
	local function tabs(key, label, y, options, names, onImage, x)
		x = x or 1020
		words(sheet, key .. "Label", label, x, y - 72, x == 1020 and 600 or 400, 60, 52)
		local row = {}
		for i, option in options do
			local tab = PaperUI.button(sheet, key .. tostring(option), Art.tabOff, names[i], x + (i - 1) * 200, y, 185, 82, 0,
				function() settings[key] = option; refresh[key](); save() end, 40)
			PaperUI.phone(tab, { Size = UDim2.fromOffset(185, 104) }) -- taller for a finger on a phone
			PaperUI.phone(tab.Label, { TextSize = 48 })
			row[option] = tab
		end
		refresh[key] = function()
			for option, tab in row do tab.Image = settings[key] == option and onImage or Art.tabOff end
		end
	end
	tabs("crosshairSize", "Crosshair size", 540, SIZES, SIZES, Art.tabOn)
	tabs("reducedShake", "Reduced shake", 720, { true, false }, { "On", "Off" }, Art.tabGreen)
	tabs("matchTips", "Match tips", 720, { true, false }, { "On", "Off" }, Art.tabGreen, 1440) -- the tips in your first matches
	tabs("quality", "Graphics quality", 895, { "Low", "Medium", "High" }, { "Low", "Medium", "High" }, Art.tabOn)
	-- Touch screens: Match tips is one tab (tap to switch, like Auto-fire), which leaves room beside it for Launch throw.
	-- (Launch throw used to take the Phone buttons' corner there and sat on top of Move, which could not be tapped.)
	local tipsOne = PaperUI.button(sheet, "MatchTipsOne", Art.tabOff, "On", 1440, 720, 185, 82, 0,
		function() settings.matchTips = not settings.matchTips; refresh.matchTips(); save() end, 40)
	PaperUI.phone(tipsOne, { Size = UDim2.fromOffset(185, 104) })
	PaperUI.phone(tipsOne.Label, { TextSize = 48 })
	local tipsPair = refresh.matchTips
	refresh.matchTips = function()
		tipsPair()
		local touch = Touch.active()
		sheet.matchTipstrue.Visible, sheet.matchTipsfalse.Visible, tipsOne.Visible = not touch, not touch, touch
		tipsOne.Image, tipsOne.Label.Text = settings.matchTips and Art.tabGreen or Art.tabOff, settings.matchTips and "On" or "Off"
	end
	-- Touch screens only: FIRE shoots by itself while the dot is on target (CombatController). One tab: tap to switch.
	local autoLabel = words(sheet, "AutoFireLabel", "Auto-fire", 1640, 468, 260, 60, 52)
	local auto = PaperUI.button(sheet, "AutoFire", Art.tabOff, "On", 1640, 540, 185, 82, 0,
		function() settings.autoFire = not settings.autoFire; refresh.autoFire(); save() end, 40)
	PaperUI.phone(auto, { Size = UDim2.fromOffset(185, 104) })
	PaperUI.phone(auto.Label, { TextSize = 48 })
	refresh.autoFire = function()
		autoLabel.Visible, auto.Visible = Touch.active(), Touch.active()
		auto.Image, auto.Label.Text = settings.autoFire and Art.tabGreen or Art.tabOff, settings.autoFire and "On" or "Off"
	end
	-- Touch screens only: move FIRE, 2, BOOST and BRAKE (TouchControls' editor; docs/plan/CONTROLS-PLAN.md). The sheet
	-- steps aside while you drag them over the game.
	-- (Right of the crosshair card. The whole ScreenGui is switched off while editing: MenuController re-shows the
	-- cover on every profile refresh.)
	local buttonsLabel = words(sheet, "PhoneButtonsLabel", "Phone buttons", 1775, 262, 260, 60, 52)
	local move = PaperUI.button(sheet, "MoveButtons", Art.tabOn, "Move", 1775, 334, 185, 82, 0, function()
		cover.Parent.Enabled = false
		Touch.editLayout(function(layout)
			cover.Parent.Enabled = true
			if layout ~= false then settings.touchLayout = layout; save() end
		end)
	end, 40)
	PaperUI.phone(move, { Size = UDim2.fromOffset(185, 96) })
	PaperUI.phone(move.Label, { TextSize = 48 })
	refresh.moveButtons = function() buttonsLabel.Visible, move.Visible = Touch.active(), Touch.active() end
	-- PC only: change your keys (docs/plan/CONTROLS-PLAN.md part 2): a sticky note over the sheet, one tab per action.
	-- Click a tab, press a key. Clicking outside the note closes it.
	local UI = require(Root.Shared.UIAssets)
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
	local keysLabel = words(sheet, "ControlsLabel", "Controls", 1775, 262, 260, 60, 52)
	local change = PaperUI.button(sheet, "ChangeKeys", Art.tabOn, "Keys", 1775, 334, 185, 82, 0, function() panel.Visible = true; refresh.keys() end, 40)
	refresh.controls = function() keysLabel.Visible, change.Visible = not Touch.active(), not Touch.active() end
	-- Touch screens only: close behind an enemy your speed eases down to its speed (FlightController, SpeedMatch).
	local matchLabel = words(sheet, "SpeedMatchLabel", "Speed match", 285, 945, 300, 60, 52)
	local match = PaperUI.button(sheet, "SpeedMatch", Art.tabOff, "On", 600, 935, 185, 82, 0,
		function() settings.speedMatch = not settings.speedMatch; refresh.speedMatch(); save() end, 40)
	PaperUI.phone(match.Label, { TextSize = 48 })
	refresh.speedMatch = function()
		matchLabel.Visible, match.Visible = Touch.active(), Touch.active()
		match.Image, match.Label.Text = settings.speedMatch and Art.tabGreen or Art.tabOff, settings.speedMatch and "On" or "Off"
	end
	-- The kid's throw when you press LAUNCH (LaunchThrow): one tab, tap to switch. It takes the room the device leaves
	-- free: beside the crosshair sizes on a PC (a phone has Auto-fire there), beside Match tips' one tab on a phone.
	local throwLabel = words(sheet, "LaunchThrowLabel", "Launch throw", 1640, 468, 320, 60, 52)
	local throw = PaperUI.button(sheet, "LaunchThrow", Art.tabOff, "On", 1640, 540, 185, 82, 0,
		function() settings.launchThrow = not settings.launchThrow; refresh.launchThrow(); save() end, 40)
	PaperUI.phone(throw, { Size = UDim2.fromOffset(185, 104) })
	PaperUI.phone(throw.Label, { TextSize = 48 })
	refresh.launchThrow = function()
		local x, y = 1640, 468
		if Touch.active() then x, y = 1720, 648 end
		throwLabel.Position, throw.Position = UDim2.fromOffset(x, y), UDim2.fromOffset(x + 185 / 2, y + 72 + 82 / 2)
		throw.Image, throw.Label.Text = settings.launchThrow and Art.tabGreen or Art.tabOff, settings.launchThrow and "On" or "Off"
	end
	refresh.crosshairSize = (function(base)
		return function()
			base()
			local s = ({ Small = 0.75, Medium = 1, Large = 1.4 })[settings.crosshairSize] or 1
			ring.Size, dotPreview.Size = UDim2.fromOffset(60 * s, 60 * s), UDim2.fromOffset(16 * s, 16 * s)
		end
	end)(refresh.crosshairSize)

	-- Red like every Back (Alan 2026-10-28: green, it looked like the tabs beside it).
	-- At the strip's own shape, under the Graphics row (Alan 2026-11-09: it sat over the High tab).
	local back = PaperUI.button(sheet, "Back", require(Root.Shared.UIAssets).range.stripRed, "Back", 1590, 985, 300, 66, 3, api.back, 44)
	PaperUI.phone(back, { Position = UDim2.fromOffset(1740, 1012), Size = UDim2.fromOffset(330, 73) })
	PaperUI.phone(back.Label, { TextSize = 48 })

	-- A save the server refused says so, written on the sheet beside Back like the labels (it used to show nowhere).
	local notSaved = words(sheet, "NotSaved", "", 1000, 988, 560, 60, 52)
	notSaved.TextColor3 = Color3.fromRGB(190, 30, 30)
	PaperUI.fitWords(notSaved, 560)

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
