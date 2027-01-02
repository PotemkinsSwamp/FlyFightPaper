-- Settings: the blue binder (Alan's pick B, 2026-12-14; concept .planning/settings-redo/B-blue-binder.jpg, drawn by
-- .planning/settings-redo/concepts.py, whose numbers these are). An overlay: the screen it was opened from stays behind,
-- dimmed (MenuController). The sections are paper strips on the blue page; the open one's settings are on the cream
-- page. One layout for PCs, tablets and phones (the sheet fits the safe area; every word is 44 or more, about 15 points
-- on a phone). On/off settings are tick boxes; a chosen option gets the red tick as well as yellow; buttons that do
-- something are the menu's green strip. Sliders are pencils on rulers.
local Input = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local UI = require(Root.Shared.UIAssets)
local Art = UI.settings
local PaperUI = require(script.Parent.PaperUI)
local Touch = require(script.Parent.TouchControls)
local Audio = require(script.Parent.Audio)
local KeyBinds = require(Root.Shared.KeyBinds)
local Options = require(script.Parent.Options)
local SettingsScreen = {}

local SECTIONS = { "Controls", "Sound", "Screen", "Crosshair" }
local COLORS = { "red", "blue", "green", "yellow", "purple", "white" }
-- The crosshair's colours as FlightHUD draws them ("blue" is the light blue that shows best against the sky).
local SWATCH = { green = Color3.fromRGB(60, 255, 90), red = Color3.fromRGB(255, 60, 70), blue = Color3.fromRGB(0, 235, 255),
	yellow = Color3.fromRGB(255, 225, 40), purple = Color3.fromRGB(190, 110, 255), white = Color3.fromRGB(250, 250, 250) }
local DARK = Color3.fromRGB(62, 66, 84) -- the stickers' and the preview's dark paper: every colour stands out on it
local WHITE = Color3.new(1, 1, 1)
local BX, BY = 276, 90 -- the binder's corner
local X = BX + 683 + 84 -- the cream page's writing, right of the rings
-- Pieces cut from the Mission Planner's packed pictures (assets/ui/planner/ready/PlannerLayout.txt).
-- Sizes here are the concept's (PIL's em); Roblox's TextSize is Kalam's whole line, 1.594 of that (MissionsScreen).
local function T(size) return size * 1.594 end
local ROWS = { { 0, 0, 802, 249 }, { 0, 255, 802, 252 }, { 0, 513, 808, 251 } } -- plain cream strips (pieces1)
local TICKBOX, TICK = { 587, 197, 147, 149 }, { 740, 197, 149, 146 } -- (pieces2)

-- api = { save(settings), back(), moving(on) }
function SettingsScreen.new(playerGui, api)
	local cover, sheet = PaperUI.screen(playerGui, "SettingsScreen", {}) -- an overlay
	cover.Parent.DisplayOrder = 11
	-- It catches every tap, so the screen behind can't be pressed through it; only its X goes back.
	local blocker = Instance.new("TextButton")
	blocker.Name, blocker.Text, blocker.BackgroundTransparency, blocker.AutoButtonColor = "Blocker", "", 1, false
	blocker.Size, blocker.ZIndex, blocker.Parent = UDim2.fromScale(1, 1), 0, cover
	local image, words = PaperUI.image, PaperUI.words
	local settings
	local refresh = {}
	local function save() api.save(settings) end

	-- Words written on the paper, their baseline at `line` (Kalam's line is 1.61 sizes tall, its baseline 1.07 down).
	local function write(parent, name, text, x, line, size, w)
		return PaperUI.ink(parent, name, text, x, line - 1.07 * size, w or 540, 1.61 * size, T(size), Enum.TextXAlignment.Left)
	end
	-- The game's white letters with the dark edge, centred on (cx, cy).
	local function loud(parent, name, text, cx, cy, size, w)
		local label = PaperUI.blackOutline(words(parent, name, text, cx - w / 2, cy - 0.805 * size, w, 1.61 * size, T(size)))
		label.TextColor3, label.TextXAlignment = WHITE, Enum.TextXAlignment.Center
		return label
	end
	local function cut(parent, name, id, rect, x, y, w, h)
		local label = image(parent, name, id, x, y, w, h)
		label.ImageRectOffset, label.ImageRectSize, label.ScaleType = Vector2.new(rect[1], rect[2]), Vector2.new(rect[3], rect[4]), Enum.ScaleType.Stretch
		return label
	end
	-- A paper button's words as the concept writes them: white with the dark edge, not the loud style's extra weight.
	local function whiteWords(b)
		b.Label:SetAttribute("Loud", false)
		PaperUI.blackOutline(b.Label).TextColor3 = WHITE
		return b
	end
	-- A paper button with white words, its paper drawn to the box as the concept draws it (on a phone a sliced tab
	-- came out streaky with a flat bottom).
	local function button(parent, name, id, text, x, y, w, h, size, callback)
		local b = PaperUI.button(parent, name, id, text, x, y, w, h, 0, callback, T(size))
		b.ScaleType = Enum.ScaleType.Stretch
		return whiteWords(b)
	end

	-- The binder, its title tape and the close X (on the page's corner, as Missions has it).
	image(sheet, "BinderLeft", UI.hangarShelf.binderLeft, BX, BY, 683, 954)
	image(sheet, "BinderRight", UI.hangarShelf.binderRight, BX + 683, BY, 684, 954)
	image(sheet, "TitleTape", UI.ingame.tapeLabel, BX + 50, BY + 46, 560, 92, -2)
	loud(sheet, "Title", "Settings", BX + 330, BY + 94, 70, 480).Rotation = -2
	local drawn = image(sheet, "Plane", UI.mainmenu.plane, BX + 450, BY + 790, 130, 113) -- (in a match; at the main menu two strips lie there)
	local closeBox = image(sheet, "CloseBox", UI.mainmenu.boxRed, BX + 683 + 548, BY + 34, 100, 98)
	local close = Instance.new("ImageButton")
	close.Name, close.BackgroundTransparency, close.Image, close.Size, close.Parent = "Close", 1, "", UDim2.fromScale(1, 1), closeBox
	close.Activated:Connect(function() api.back() end)
	PaperUI.tapArea(close).Activated:Connect(function() api.back() end)
	loud(closeBox, "X", "X", 50, 53, 66, 100)

	-- The pages, one per section.
	local pages = {}
	for i, name in SECTIONS do
		local page = Instance.new("Frame")
		page.Name, page.BackgroundTransparency, page.Size, page.Parent = name, 1, UDim2.fromScale(1, 1), sheet
		pages[i] = page
	end

	-- A pencil on a ruler. Drag the pencil (or press the ruler); the value saves when it's let go.
	local function slider(page, key, x, y, lo, hi, step, show, minLabel, maxLabel)
		local w, rh = 380, 25
		local from, travel = 30, w - 100 -- the pencil's middle moves along here: its tip stops at the ruler's end, short of the tag
		local ruler = image(page, key .. "Ruler", Art.ruler, x, y, w, rh)
		ruler.ScaleType = Enum.ScaleType.Stretch
		local pencil = Instance.new("ImageButton")
		pencil.Name, pencil.Image, pencil.BackgroundTransparency, pencil.AnchorPoint = key .. "Pencil", Art.pencil, 1, Vector2.new(0.5, 0.5)
		pencil.Size, pencil.ScaleType, pencil.ZIndex, pencil.Parent = UDim2.fromOffset(140, 49), Enum.ScaleType.Fit, 3, page
		local tag = image(page, key .. "Tag", Art.tag, x + w + 14, y + rh / 2 - 36, 132, 72)
		local value = PaperUI.ink(tag, "Value", "", 0, 0, 132, 72, T(44))
		value.Size = UDim2.fromScale(1, 1)
		write(page, key .. "Min", minLabel, x + 6, y + rh + 48, 44, 160)
		write(page, key .. "Max", maxLabel, x + w - 166, y + rh + 48, 44, 160).TextXAlignment = Enum.TextXAlignment.Right
		refresh[key] = function()
			local t = math.clamp((settings[key] - lo) / (hi - lo), 0, 1) -- (older saves' steering went to 3)
			pencil.Position = UDim2.fromOffset(x + from + travel * t, y + rh / 2)
			value.Text = show(settings[key])
		end
		local dragging = false -- the mouse button or the finger that holds the pencil
		local function follow(screenX)
			local a, s = ruler.AbsolutePosition.X, ruler.AbsoluteSize.X
			local t = math.clamp((screenX - a - s * from / w) / (s * travel / w), 0, 1)
			settings[key] = math.clamp(math.round((lo + t * (hi - lo)) / step) * step, lo, hi)
			refresh[key]()
			Options.apply(settings) -- heard and felt while dragging; saved on release
		end
		local function grab(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = input; follow(input.Position.X) end
		end
		pencil.InputBegan:Connect(grab)
		PaperUI.tapArea(pencil, true).InputBegan:Connect(grab) -- (a phone's finger-sized grab)
		-- The ruler is thin (8 points on a small phone): a press a little above or below it counts too.
		local track = Instance.new("TextButton")
		track.Name, track.Text, track.BackgroundTransparency, track.AnchorPoint, track.ZIndex = key .. "Track", "", 1, Vector2.new(0.5, 0.5), 2
		track.Position, track.Size, track.Parent = UDim2.fromOffset(x + w / 2, y + rh / 2), UDim2.fromOffset(w + 20, 80), page
		PaperUI.phone(track, { Size = UDim2.fromOffset(w + 20, 136) })
		track.InputBegan:Connect(grab)
		Input.InputChanged:Connect(function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input == dragging) then follow(input.Position.X) end
		end)
		Input.InputEnded:Connect(function(input)
			if dragging and (input == dragging or input.UserInputType == Enum.UserInputType.MouseButton1 and dragging.UserInputType == Enum.UserInputType.MouseButton1) then dragging = false; save() end
		end)
	end
	local function percent(v) return string.format("%d%%", math.round(v * 100)) end

	-- A tick box and its words on a line; the whole row switches it. name: the row's own name when one setting has a
	-- row on two pages (Launch throw: a PC's and a touch screen's Controls).
	local function tickRow(page, key, label, line, name, size)
		name = name or key
		cut(page, name .. "Box", UI.planner.pieces2, TICKBOX, X, line - 54, 62, 62)
		local tick = cut(page, name .. "Tick", UI.planner.pieces2, TICK, X - 3, line - 70, 71, 70)
		write(page, name .. "Label", label, X + 84, line, size or 52, 420)
		local row = Instance.new("TextButton")
		row.Name, row.Text, row.BackgroundTransparency, row.AutoButtonColor = name .. "Row", "", 1, false
		row.Position, row.Size, row.ZIndex, row.Parent = UDim2.fromOffset(X - 10, line - 72), UDim2.fromOffset(520, 92), 4, page
		local function flip() settings[key] = not settings[key]; refresh[name](); save() end
		row.Activated:Connect(flip)
		PaperUI.tapArea(row, true).Activated:Connect(flip)
		refresh[name] = function() tick.Visible = settings[key] == true end
	end

	-- A row of choices: the chosen one yellow with the red tick. One word size for the row, the largest that fits
	-- its longest word ("Medium") on the paper (about 13 points on a phone; was 11).
	local CH = 92
	local function choices(page, key, y, options, widths)
		local at, x = {}, X -- (each paper as wide as its word asks: four in one row, the words as big as ever)
		for i in options do at[i] = x; x += widths[i] + 5 end
		local row, tick = {}, cut(page, key .. "Tick", UI.planner.pieces2, TICK, 0, y - 30, 56, 55)
		tick.ZIndex = 5
		local longest = options[1]
		for i, option in options do
			row[option] = button(page, key .. option, Art.tabOff, option, at[i], y, widths[i], CH, 40,
				function() settings[key] = option; refresh[key](); save() end)
			if #option > #longest then longest = option end
		end
		task.spawn(function()
			local params = Instance.new("GetTextBoundsParams")
			params.Text, params.Font, params.Size, params.Width = longest, PaperUI.font, T(40), 100000
			local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
			if not ok then return end
			local size = math.min(T(40), math.floor(T(40) * widths[table.find(options, longest)] * 0.7 / bounds.X))
			for _, tab in row do tab.Label.TextSize = size end
		end)
		refresh[key] = function()
			for option, tab in row do tab.Image = settings[key] == option and Art.tabOn or Art.tabOff end
			local i = table.find(options, settings[key]) or 1
			tick.Position = UDim2.fromOffset(at[i] + widths[i] - 56 + 28, y - 30 + 27.5) -- (inside the page's edge)
		end
	end

	-- Controls. Touch screens: steering, their buttons' places, auto-fire, speed match; a PC: the mouse and its keys.
	local controls = pages[1]
	local touchOnly, pcOnly = Instance.new("Frame"), Instance.new("Frame")
	touchOnly.Name, pcOnly.Name = "Touch", "PC"
	for _, f in { touchOnly, pcOnly } do f.BackgroundTransparency, f.Size, f.Parent = 1, UDim2.fromScale(1, 1), controls end
	local steer = write(controls, "SensitivityLabel", "", X, BY + 200, 52)
	-- 1 (the default) in the middle; the top was 3 until Alan's phone run (2026-10-28).
	slider(controls, "sensitivity", X, BY + 236, 0.2, 1.8, 0.1, function(v) return string.format("%.1f", v) end, "0.2", "1.8")
	-- Move FIRE, 2, BOOST and BRAKE over the game (TouchControls' editor; docs/plan/CONTROLS-PLAN.md). Every menu steps
	-- aside while they're dragged: the main menu stayed up behind Settings and hid the buttons (a playtester, 2026-12-19).
	local move = PaperUI.button(touchOnly, "MoveButtons", UI.mainmenu.strip.green, "Move buttons", X, BY + 350, 430, 108, 0, function()
		api.moving(true)
		Touch.editLayout(function(layout)
			api.moving(false)
			if layout ~= false then settings.touchLayout = layout; save() end
		end)
	end, T(48))
	whiteWords(move)
	-- (78 apart, was 95, to fit the fifth with each tick clear of the box above: Alan 2026-12-14)
	tickRow(touchOnly, "launchThrow", "Launch throw", BY + 528) -- the kid's throw when you press LAUNCH (LaunchThrow)
	tickRow(touchOnly, "autoShoot", "Auto-fire", BY + 606) -- each gun shoots by itself while its own shots land
	tickRow(touchOnly, "fasterOnFire", "Fast gun on FIRE", BY + 684) -- the faster gun on the big button (CombatController)
	tickRow(touchOnly, "speedMatch", "Speed match", BY + 762) -- close behind an enemy, your speed eases to theirs
	tickRow(touchOnly, "aimGuide", "Aim guide", BY + 840) -- pulls the nose toward the plane you chase (AimHelp.hold)
	-- A PC's keys (docs/plan/CONTROLS-PLAN.md part 2): click a key's tab, press the new key.
	tickRow(pcOnly, "launchThrow", "Launch throw", BY + 378, "launchThrowPc")
	tickRow(pcOnly, "aimGuide", "Aim help", BY + 452, "aimGuidePc") -- new players only: it eases off with their takedowns (AimHelp.mouse)
	write(pcOnly, "KeysLabel", "Keys", X, BY + 536, 52, 200)
	local waiting -- the action whose key the next key press sets
	local keyTabs = {}
	for i, a in { { "boost", "Boost" }, { "brake", "Brake" }, { "gotIt", "Got it" } } do
		local line = BY + 618 + (i - 1) * 88
		write(pcOnly, a[1] .. "Word", a[2], X + 10, line, 52, 230)
		keyTabs[a[1]] = button(pcOnly, a[1] .. "Key", Art.tabOff, "", X + 250, line - 56, 190, 70, 40, function()
			waiting = a[1]; refresh.keys()
		end)
	end
	whiteWords(PaperUI.button(pcOnly, "ResetKeys", UI.mainmenu.strip.green, "Reset keys", X, BY + 826, 260, 65, 0, function()
		waiting, settings.keys = nil, nil; refresh.keys(); save()
	end, T(36)))
	refresh.keys = function()
		local keys = KeyBinds.current(settings.keys)
		for action, tab in keyTabs do
			tab.Image, tab.Label.Text = waiting == action and Art.tabOn or Art.tabOff, waiting == action and "Press a key" or KeyBinds.name(keys[action])
		end
	end
	Input.InputBegan:Connect(function(input)
		if not waiting or input.UserInputType ~= Enum.UserInputType.Keyboard then return end
		local key = input.KeyCode.Name
		if KeyBinds.name(key) then
			settings.keys, waiting = KeyBinds.set(settings.keys, waiting, key), nil
			refresh.keys(); save()
		else
			keyTabs[waiting].Label.Text = "Not that key" -- (it has another job: a letter, Shift, Ctrl, Alt or Space)
		end
	end)
	local buzz = touchOnly:Clone() -- (on the Sound page)
	buzz:ClearAllChildren()
	buzz.Name, buzz.Parent = "Buzz", pages[2]
	tickRow(buzz, "vibration", "Vibration", BY + 840) -- a tap when your shots land (HitFeel)
	refresh.device = function()
		local touch = Touch.active()
		touchOnly.Visible, pcOnly.Visible, buzz.Visible = touch, not touch, touch
		steer.Text = touch and "Steering speed" or "Mouse sensitivity"
	end
	Input:GetPropertyChangedSignal("PreferredInput"):Connect(refresh.device) -- (a touch laptop switching mid-screen)
	Root:GetAttributeChangedSignal("DevTouch"):Connect(refresh.device)

	-- Sound
	write(pages[2], "SoundLabel", "Sound", X, BY + 230, 52)
	slider(pages[2], "sound", X, BY + 266, 0, 1, 0.05, percent, "0%", "100%")
	write(pages[2], "MusicLabel", "Music", X, BY + 500, 52)
	slider(pages[2], "music", X, BY + 536, 0, 1, 0.05, percent, "0%", "100%")
	local voiceOnly = Instance.new("Frame") -- (shown with Roblox's voice chat on)
	voiceOnly.Name, voiceOnly.BackgroundTransparency, voiceOnly.Size, voiceOnly.Parent = "Voice", 1, UDim2.fromScale(1, 1), pages[2]
	tickRow(voiceOnly, "enemyVoice", "Enemies hear me", BY + 740) -- 5 s after a fold in a team round (VoiceService)

	-- Screen (Graphics quality: Options.luau; Match tips: the notes in your first matches)
	write(pages[3], "QualityLabel", "Graphics quality", X, BY + 230, 52)
	choices(pages[3], "graphics", BY + 262, { "Auto", "Low", "Medium", "High" }, { 124, 110, 176, 124 }) -- (Auto: LightMode decides)
	tickRow(pages[3], "legacyCamera", "Crazy Camera Flight", BY + 450, nil, 47) -- loops, rolls, shake and rush: the camera from before 2026-12-24 (ChaseCamera)
	tickRow(pages[3], "matchTips", "Match tips", BY + 542)
	tickRow(pages[3], "reactMenu", "React menu", BY + 634) -- the six drawings coming up after a fold (Reactions)
	tickRow(pages[3], "reducedShake", "Reduced shake", BY + 726)
	local legacyOnly = Instance.new("Frame") -- (only the Crazy Camera Flight ever turns over)
	legacyOnly.Name, legacyOnly.BackgroundTransparency, legacyOnly.Size, legacyOnly.Parent = "LegacyOnly", 1, UDim2.fromScale(1, 1), pages[3]
	tickRow(legacyOnly, "stayUpright", "Stay upright", BY + 818) -- upside down for half a second: the plane rolls level (FlightRules.upright)
	refresh.legacyCamera = (function(base)
		return function() base(); legacyOnly.Visible = settings.legacyCamera == true end
	end)(refresh.legacyCamera)

	-- Crosshair: six stickers on a dark backing sheet (the chosen one bigger, with the tick), and the crosshair itself.
	local cross = pages[4]
	write(cross, "ColorLabel", "Color", X, BY + 200, 52)
	local sy = BY + 224
	image(cross, "StickerSheet", UI.shop.tabCream, X, sy, 330, 280).ImageColor3 = DARK
	local top = sy + (280 - (2 * 78 + 16)) / 2
	local stickers = {}
	for i, color in COLORS do
		local dot = Instance.new("ImageButton")
		dot.Name, dot.Image, dot.BackgroundTransparency, dot.AnchorPoint = "Sticker" .. color, Art.sticker[color], 1, Vector2.new(0.5, 0.5)
		dot.Position = UDim2.fromOffset(X + 32 + ((i - 1) % 3) * 94 + 39, top + (i - 1) // 3 * 94 + 39)
		dot.Size, dot.Parent = UDim2.fromOffset(78, 78), cross
		local function pick() settings.crosshairColor = color; refresh.color(); save() end
		dot.Activated:Connect(pick)
		PaperUI.tapArea(dot).Activated:Connect(pick)
		stickers[color] = dot
	end
	local pickedTick = cut(cross, "PickedTick", UI.planner.pieces2, TICK, 0, 0, 60, 59)
	pickedTick.ZIndex = 3
	local plate = image(cross, "Preview", UI.shop.tabCream, X + 354, sy + 45, 190, 161)
	plate.ImageColor3 = DARK
	local ring = image(plate, "Ring", UI.hud.ring, 95 - 38, 80 - 38, 76, 76)
	write(cross, "SizeLabel", "Size", X, BY + 610, 52)
	choices(cross, "crosshairSize", BY + 642, { "Small", "Medium", "Large" }, { 178, 178, 178 })
	refresh.color = function()
		local chosen = settings.crosshairColor
		for color, dot in stickers do dot.Size = UDim2.fromOffset(color == chosen and 92 or 78, color == chosen and 92 or 78) end
		local i = table.find(COLORS, chosen) or 2
		-- (its corner of the sticker, clear of the next sticker)
		pickedTick.Position = UDim2.fromOffset(X + 32 + ((i - 1) % 3) * 94 + 29 + 30, top + (i - 1) // 3 * 94 + 35 + 29.5)
		ring.ImageColor3 = SWATCH[chosen] or SWATCH.blue
	end
	refresh.crosshairSize = (function(base)
		return function()
			base()
			local s = ({ Small = 0.75, Medium = 1, Large = 1.4 })[settings.crosshairSize] or 1
			ring.Size = UDim2.fromOffset(76 * s, 76 * s)
		end
	end)(refresh.crosshairSize)

	-- A save the server refused says so, at the foot of the page (it used to show nowhere).
	local notSaved = write(sheet, "NotSaved", "", X, BY + 900, 40, 560)
	notSaved.TextColor3 = Color3.fromRGB(190, 30, 30)
	PaperUI.fitWords(notSaved, 560)

	-- The sections on the blue page: plain cream strips; the open one yellow, bigger and pulled toward the page.
	local open, plainTabs, openTabs = 1, {}, {}
	local function show(i)
		open = i
		for k, page in pages do page.Visible = k == i end
		for k in SECTIONS do plainTabs[k].Visible, openTabs[k].Visible = k ~= i, k == i end
	end
	for i, name in SECTIONS do
		local y = BY + 196 + (i - 1) * 150
		local function turn()
			if open == i then return end
			Audio.opened("paper")
			show(i)
			pages[i].Position = UDim2.fromOffset(30, 0)
			TweenService:Create(pages[i], TweenInfo.new(0.15, Enum.EasingStyle.Quad), { Position = UDim2.fromOffset(0, 0) }):Play()
		end
		local rect = ROWS[(i - 1) % 3 + 1]
		local plain = PaperUI.button(sheet, "Section" .. name, UI.planner.pieces1, name, BX + 66, y, 440, 440 * rect[4] / rect[3], 0, turn, T(50))
		plain.ImageRectOffset, plain.ImageRectSize, plain.ScaleType = Vector2.new(rect[1], rect[2]), Vector2.new(rect[3], rect[4]), Enum.ScaleType.Stretch
		whiteWords(plain)
		plainTabs[i] = plain
		local chosen = PaperUI.button(sheet, "Open" .. name, Art.tabOn, name, BX + 110, y - 6, 500, 142, 0, turn, T(54))
		chosen.ScaleType = Enum.ScaleType.Stretch -- (wider than its file: as the concept draws it)
		whiteWords(chosen)
		openTabs[i] = chosen
	end
	-- At the main menu, two more under them (Alan 2027-01-02: off the menu itself, into Settings).
	local more = Instance.new("Frame")
	more.Name, more.BackgroundTransparency, more.Size, more.Parent = "More", 1, UDim2.fromScale(1, 1), sheet
	for i, each in { { "Feedback", UI.mainmenu.strip.blue, function() api.feedback() end }, { "What's new", UI.mainmenu.strip.yellow, function() api.news() end } } do
		whiteWords(PaperUI.button(more, each[1], each[2], each[1], BX + 50 + (i - 1) * 276, BY + 796, 262, 84, i == 1 and -1 or 1, each[3], T(40)))
	end
	show(1)
	cover:GetPropertyChangedSignal("Visible"):Connect(function()
		more.Visible = not game:GetService("Players").LocalPlayer:GetAttribute("InMatch")
		drawn.Visible = not more.Visible
		if cover.Visible then show(1) else waiting = nil end -- opens on Controls; a key wait ends when it closes
	end)

	SettingsScreen.section = show -- (the Crash Course opens a section: 1 Controls, 2 Sound, 3 Screen, 4 Crosshair)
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
		settings.graphics = settings.graphics or "Auto"
		settings.autoShoot = settings.autoShoot ~= false
		settings.fasterOnFire = settings.fasterOnFire ~= false
		settings.speedMatch = settings.speedMatch ~= false
		settings.aimGuide = settings.aimGuide ~= false
		settings.stayUpright = settings.stayUpright ~= false
		settings.legacyCamera = settings.legacyCamera == true
		settings.vibration = settings.vibration ~= false
		settings.launchThrow = settings.launchThrow ~= false
		settings.reactMenu = settings.reactMenu ~= false
		settings.enemyVoice = settings.enemyVoice ~= false
		voiceOnly.Visible = player:GetAttribute("VoiceOn") == true
		for _, fn in refresh do fn() end
	end
	return self
end

return SettingsScreen
