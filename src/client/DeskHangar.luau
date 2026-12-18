-- The desk as a pit stop (Alan 2026-12-17, docs/decisions/2026-12-17-desk-becomes-a-pit-stop.md, picked in the mock-up):
-- shown while your plane sits in its desk hangar. Only what a landing needs, along the bottom, so the runway, the match
-- strip and the kill feed stay in view: Pit stop (your plane's name on it) left of LAUNCH (the hangar's safety time on a
-- plate), Repair right of it only while you're hurt (a phone: above the friends tag's corner). Pit stop opens one sheet:
-- your five loadouts or the six presets as photos taped on a strip of the desk's cork, the tapped plane's big photo and
-- stats, Customize, Fresh plane and Fly this (free: health and wear carry over as a share, ServiceRules.carry). Rewards,
-- Missions and Invite friends live on the Menu board (Menu's red count, MenuController). Builds only change at the desk
-- (Alan 2026-10-17).
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local Root = game.ReplicatedStorage.FlyFightPaper
local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
local Aircraft = require(Root.Shared.Aircraft)
local Rules = require(Root.Shared.ServiceRules)
local Capsule = require(Root.Shared.Capsule)
local Builder = require(Root.Shared.BuilderModel)
local Assets = require(Root.Shared.UIAssets)
local Shelf, Desk = Assets.hangarShelf, Assets.deskMenu
local Hangar = require(script.Parent.Hangar)
local PaperUI = require(script.Parent.PaperUI)
local PlaneLooks = require(script.Parent.PlaneLooks)
local ScreenFit = require(script.Parent.ScreenFit)
local Audio = require(script.Parent.Audio)
local dress = require(script.Parent.TornPaper).dress
local DeskHangar = {}
local player = Players.LocalPlayer
local WHITE = Color3.new(1, 1, 1)
local ANY_LEVEL = 1e9 -- (a preset's photo shows its plane whatever your level)

-- A camera framing a model in a ViewportFrame like the Hangar's cubbies: from above and behind, nose away and a
-- little to the side. room: camera distance as a share of "whole model just fits" (smaller = bigger plane).
-- tilt: the photo's turn in degrees; the camera rolls with it (a ViewportFrame itself can't turn).
local function frame(view, model, room, tilt)
	local camera = Instance.new("Camera")
	camera.FieldOfView, camera.Parent, view.CurrentCamera = 40, view, camera
	local box, size = model:GetBoundingBox()
	local distance = math.max(size.X, size.Z) / 2 * 1.1 / math.sin(math.rad(20)) * room
	camera.CFrame = CFrame.new(box.Position) * CFrame.Angles(0, 0.5, 0) * CFrame.Angles(-0.6, 0, 0) * CFrame.new(0, 0, distance)
		* CFrame.Angles(0, 0, math.rad(tilt))
end

local function viewport(parent, name, x, y, w, h)
	local view = Instance.new("ViewportFrame")
	view.Name, view.BackgroundTransparency = name, 1
	view.Position, view.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	view.Ambient, view.LightColor, view.LightDirection = Color3.fromRGB(140, 140, 150), Color3.fromRGB(255, 250, 235), Vector3.new(-0.6, -1, -0.4)
	view.Parent = parent
	return view
end

-- A fresh copy of a build's 3D plane in a view (the old one goes), wearing `skin` (the one you wear is on every build,
-- like the Hangar's shelf).
local function showBuild(view, loadout, room, tilt, skin)
	view:ClearAllChildren()
	local world = Instance.new("WorldModel")
	world.Parent = view
	local model = Instance.new("Model")
	model.Parent = world
	if Aircraft.build(model, loadout, Catalog, true) then frame(view, model, room, tilt) end
	if skin and skin ~= "" then model:SetAttribute("Skin", skin); PlaneLooks.dress(model) end
end

-- The photo piece's sky-blue picture area, as shares of the piece (measured on assets/ui/deskmenu/ready/photo.png).
local BLUE = { 41 / 464, 50 / 384, 422 / 464, 306 / 384 }
local PHOTO_RATIO = 384 / 464
local TILTS = { -4, 3, -2, 4, -3, 2 }
-- The time capsule's box in the hangar: the plane's own scale; studs right of and ahead of the plane; its turn in degrees.
local BOX = { scale = 2.26, right = 24, ahead = 17, turn = 195, phoneRight = 16 } -- phoneRight: a phone's bigger desk buttons covered its padlock at 24

-- Both are drawn on a stage the size of the screen they were laid out on, scaled to fit the screen's safe area: a PC's
-- 1920 x 1080, a phone's 852 x 393 points (the mock-up's). x, y, w, h; then word sizes.
local STAGE = { pc = Vector2.new(1920, 1080), phone = Vector2.new(852, 393) }
-- The desk row, anchored to the bottom of the screen. Strips at their own shape (4.24 x 1); LAUNCH's own shape (3.33 x 1).
-- pit: words, name; plate: the safety plate on LAUNCH (w, h, words); note: the tape over LAUNCH for news.
local ROW = {
	pc = { pit = { 100, 930, 450, 106, 46, 28 }, launch = { 580, 840, 760, 96 }, repair = { 1370, 930, 450, 106, 50 },
		plate = { 260, 48, 26 }, note = { 593, 736, 734, 100, 28 }, pin = 30 },
	phone = { pit = { 20, 318, 240, 62, 24, 16 }, launch = { 276, 296, 300, 40 }, repair = { 596, 250, 240, 62, 24 },
		plate = { 150, 28, 15 }, note = { 284, 250, 284, 44, 15 }, pin = 15 },
}
-- The sheet (Alan 2026-12-17: the cream board, the photos taped on the desk's cork; 2026-12-18: nothing collides but a
-- "Flying" tag on its photo, so the title, tabs and X each have their own room).
local SHEET = {
	pc = { board = { 300, 110, 1320, 900 }, title = { 340, 136, 470, 111, 72 }, pin = 40, close = { 1512, 140, 76 },
		tabs = { { 836, 160, 220, 64 }, { 1072, 160, 220, 64 }, 32 }, cork = { 340, 268, 1240, 214 }, corkPad = 24, gap = 24,
		thumb = 190, tape = { 176, 40, 24 }, flying = { 110, 34, 20 },
		hint = { 350, 862, 440, 92, 25 }, big = { 360, 508, 400 }, bigTape = { 380, 56, 36 },
		-- the notebook sheet at its own shape; rows stand on its ruled lines, right of the red margin (rows: label x, w;
		-- boxes x, size, gap; number x, w; words; each row's foot; the weapons lines' feet)
		stats = { 800, 504, 400, 444 }, notebook = true,
		rows = { lx = 66, lw = 118, bx = 192, bs = 20, bg = 3, nx = 312, nw = 68, size = 24, feet = { 103, 146, 189, 236 }, weapons = { 282, 328 } },
		custom = { 1250, 520, 320, 90, 40 }, fresh = { 1260, 636, 300, 80, 38 }, plate = { 1280, 722, 260, 46, 24 }, fly = { 1230, 800, 360, 112, 64 } },
	phone = { board = { 12, 8, 828, 377 }, title = { 24, 16, 150, 42, 26 }, pin = 15, close = { 782, 14, 46 },
		tabs = { { 190, 18, 112, 40 }, { 312, 18, 104, 40 }, 17 }, cork = { 22, 66, 590, 104 }, corkPad = 10, gap = 10,
		thumb = 96, tape = { 88, 22, 14 }, flying = { 56, 18, 13 },
		hint = { 626, 70, 202, 96, 15 }, big = { 30, 180, 206 }, bigTape = { 190, 30, 18 },
		-- plain cream paper here: the notebook's ruled lines are too close together at this size for rows to stand on them
		stats = { 248, 176, 236, 200 }, notebook = false,
		rows = { lx = 14, lw = 72, bx = 94, bs = 13, bg = 2, nx = 172, nw = 50, size = 14, feet = { 44, 76, 108, 140 }, weapons = { 160, 178 } },
		custom = { 498, 176, 160, 50, 22 }, fresh = { 668, 176, 160, 50, 22 }, plate = { 676, 230, 144, 26, 14 }, fly = { 498, 268, 330, 84, 36 } },
}

local function kind() return PaperUI.isPhone() and "phone" or "pc" end
local function holder(parent, name, x, y, w, h, rotation)
	local box = Instance.new("Frame")
	box.Name, box.BackgroundTransparency, box.BorderSizePixel = name, 1, 0
	box.AnchorPoint, box.Position, box.Size, box.Rotation = Vector2.new(0.5, 0.5), UDim2.fromOffset(x + w / 2, y + h / 2), UDim2.fromOffset(w, h), rotation or 0
	box.Parent = parent
	return box
end
-- Words in a box, centred, smaller when they would not fit the box (or `room`).
local function say(parent, name, text, x, y, w, h, size, room)
	local label = PaperUI.words(parent, name, text, x, y, w, h, size)
	label.TextXAlignment = Enum.TextXAlignment.Center
	PaperUI.fitWords(label, room or w)
	return label
end
local function white(label)
	label.TextColor3 = WHITE
	return PaperUI.blackOutline(PaperUI.loud(label))
end
-- A strip button: torn paper of `look` at its own scale, its words inside the paper you can see.
local function strip(parent, name, look, turn, text, x, y, w, h, rotation, press, size)
	local button = PaperUI.button(parent, name, "", text, x, y, w, h, rotation, press, size)
	dress(button, look, turn)
	return button
end
local function pins(button, id, size)
	for _, side in { 0, 1 } do
		local pin = PaperUI.image(button, "Pin" .. side, id, 0, 0, size, size)
		pin.Position, pin.ZIndex = UDim2.new(side, side == 0 and size or -size, 0, size * 0.8), 3
	end
end

-- A loadout's weapons and booster in words: "2 Paper Pellet Guns, Thumbtack Shooter" (Fighter and Marksman look the same
-- from above).
local function weaponsLine(loadout)
	local counts, order = {}, {}
	for _, id in loadout.weapon_mounts or {} do
		local item = id and Catalog:get(id)
		if item then
			if not counts[item.name] then counts[item.name] = 0; table.insert(order, item.name) end
			counts[item.name] += 1
		end
	end
	local bits = {}
	for _, name in order do
		table.insert(bits, counts[name] > 1 and (counts[name] .. " " .. name .. (name:sub(-1) == "s" and "" or "s")) or name)
	end
	local utility = loadout.utility and Catalog:get(loadout.utility)
	if utility then table.insert(bits, utility.name) end
	return #bits > 0 and table.concat(bits, ", ") or "No weapons"
end
local function boxes(value, low, high)
	if value <= 0 then return 0 end
	return math.clamp(math.ceil(5 * (value - low) / (high - low)), 1, 5)
end

-- api = { flight(action) = FlightAction, round = RoundAction remote, feed = the kill feed's frame (FlightHUD) }
function DeskHangar.new(playerGui, api)
	-- Just pieces over the live game (Alan: you are still in the match, the desk is only pulled up).
	local layer = Instance.new("ScreenGui")
	layer.Name, layer.IgnoreGuiInset, layer.ResetOnSpawn, layer.DisplayOrder = "DeskHangar", true, false, 5 -- under the Menu button (6)
	layer.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets -- (a phone's notch never covers Pit stop)
	layer.ZIndexBehavior, layer.Parent = Enum.ZIndexBehavior.Sibling, playerGui
	local cover = Instance.new("Frame")
	cover.Name, cover.Size, cover.BackgroundTransparency, cover.Visible, cover.Parent = "Cover", UDim2.fromScale(1, 1), 1, false, layer

	local presets, preset = nil, player:GetAttribute("SelectedPreset") or 1
	local classes = Catalog:classes()
	local worn -- the skin your plane wears (Studio's dev try-on first), on every photo
	local live -- the plane on the desk now (update)
	local sheet -- the open Pit stop sheet's pieces, or nil
	local openSheet, closeSheet

	-- The row along the bottom, rebuilt when the screen turns into a phone or back.
	local row, rowScale, launch, pit, pitName, repair, plate, plateWords, notePaper, note
	local function fitRow()
		local stage = STAGE[kind()]
		local view = layer.AbsoluteSize
		if row and view.X > 0 then rowScale.Scale = math.min(view.X / stage.X, view.Y / stage.Y) end
	end
	local function buildRow()
		if row then row:Destroy() end
		local R = ROW[kind()]
		local stage = STAGE[kind()]
		row = Instance.new("Frame")
		row.Name, row.BackgroundTransparency, row.AnchorPoint = "Row", 1, Vector2.new(0.5, 1)
		row.Position, row.Size, row.Parent = UDim2.fromScale(0.5, 1), UDim2.fromOffset(stage.X, stage.Y), cover
		rowScale = Instance.new("UIScale")
		rowScale.Parent = row
		-- LAUNCH! on bright green paper (Alan 2026-10-22), the hangar's safety time on a cream plate on it.
		local x, y, w = table.unpack(R.launch)
		local h = w * 280 / 932
		launch = PaperUI.button(row, "Launch", Desk.launch, "LAUNCH!", x, y, w, h, -1, function() api.flight("launch") end, R.launch[4])
		launch.Label.Position, launch.Label.Size = UDim2.fromScale(0, 0.08), UDim2.fromScale(1, 0.52)
		local pw, ph, ps = table.unpack(R.plate)
		plate = Instance.new("Frame")
		plate.Name, plate.BackgroundTransparency, plate.AnchorPoint, plate.ZIndex = "Safety", 1, Vector2.new(0.5, 0), 2
		plate.Position, plate.Size, plate.Parent = UDim2.fromScale(0.5, 0.6), UDim2.fromOffset(pw, ph), launch
		dress(plate, "cream", 1)
		plateWords = say(plate, "Words", "", pw * 0.1, 0, pw * 0.8, ph, ps)
		-- Pit stop, left of LAUNCH (Alan 2026-12-17: the kill feed is on the right, so the right side stays light): the
		-- plane you fly named under it.
		local px, py, pwid, phei, size, nameSize = table.unpack(R.pit)
		pit = PaperUI.button(row, "PitStop", Desk.stripBlue, "Pit stop", px, py, pwid, phei, -1, function() openSheet() end, size)
		pit.Label.Position, pit.Label.Size = UDim2.fromScale(0, 0.1), UDim2.fromScale(1, 0.5)
		pitName = say(pit, "Plane", "", pwid * 0.2, phei * 0.56, pwid * 0.6, phei * 0.32, nameSize)
		pitName.Position, pitName.Size = UDim2.fromScale(0.2, 0.56), UDim2.fromScale(0.6, 0.32)
		pins(pit, Assets.hud.pinRed, R.pin)
		-- Repair, only while you're hurt: how much health it gives back.
		local rx, ry, rw, rh, rs = table.unpack(R.repair)
		repair = PaperUI.button(row, "Repair", Desk.stripGreen, "Repair", rx, ry, rw, rh, 1, function() api.round:FireServer("service", "repair") end, rs)
		pins(repair, Assets.hud.pinRed, R.pin)
		repair.Visible = false
		-- News from the desk (a repair done, a plane folded): a tape over LAUNCH for a few seconds.
		local nx, ny, nw, nh, ns = table.unpack(R.note)
		notePaper = PaperUI.image(row, "NotePaper", Assets.ingame.tapeLabel, nx, ny, nw, nh)
		notePaper.ScaleType = Enum.ScaleType.Stretch
		note = say(row, "Note", "", nx + nw * 0.08, ny + nh * 0.12, nw * 0.84, nh * 0.76, ns)
		note.TextWrapped = true
		PaperUI.popIn(cover, { pit, launch })
		fitRow()
		require(script.Parent.FirstVisit).desk({ cover = cover, pit = pit, launch = launch, sheet = function() return sheet end })
	end
	buildRow()
	PaperUI.onPhone(function() buildRow() end)
	layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitRow)

	-- What you fly: the photos' planes on each tab.
	local function planes(tab)
		local list = {}
		if tab == "mine" then
			for i = 1, 5 do
				local build = presets and presets[i]
				list[i] = { name = build and build.name or ("Loadout " .. i), loadout = build and build.loadout, pick = { "selectPreset", i } }
			end
		else
			local level = player:GetAttribute("Level") or 1
			for i, class in classes do
				list[i] = { name = class.name, loadout = Catalog:classLoadout(class.id, ANY_LEVEL), pick = { "selectClass", class.id },
					locked = level < class.min_level and class.min_level or nil }
			end
		end
		return list
	end
	local function flyingLoadout()
		local ok, loadout = pcall(HttpService.JSONDecode, HttpService, live and live:GetAttribute("LoadoutData") or "")
		return ok and loadout or nil
	end
	-- Which photo on a tab is the plane on the desk (the picked one when two builds are the same).
	local function flyingIndex(tab, list)
		local flying = flyingLoadout()
		if not flying then return nil end
		local picked = tab == "mine" and not player:GetAttribute("SelectedClass") and preset
		if picked and list[picked] and list[picked].loadout and Builder.equal(list[picked].loadout, flying) then return picked end
		for i, plane in list do if plane.loadout and Builder.equal(plane.loadout, flying) then return i end end
		return nil
	end
	-- The name on Pit stop: the plane on the desk, else the one picked.
	local function deskName()
		for _, tab in { "mine", "presets" } do
			local list = planes(tab)
			local i = flyingIndex(tab, list)
			if i then return list[i].name end
		end
		local class = player:GetAttribute("SelectedClass")
		local picked = class and Catalog:classById(class) or presets and presets[preset]
		return picked and picked.name or ""
	end
	-- Your health as a share of full health (1 = unhurt), from the plane on the desk.
	local function share()
		if not live then return 1 end
		return math.clamp((live:GetAttribute("Health") or 1) / math.max(live:GetAttribute("OriginalHealth") or 1, 1), 0, 1)
	end

	-- The Pit stop sheet, over the dimmed game. Only X closes it (Alan's rule: a pop-up over a screen catches the taps).
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "PitStop", true, false, 11, false
	gui.ScreenInsets, gui.ClipToDeviceSafeArea, gui.ZIndexBehavior, gui.Parent = Enum.ScreenInsets.DeviceSafeInsets, false, Enum.ZIndexBehavior.Sibling, playerGui
	local dim = Instance.new("TextButton")
	dim.Name, dim.Text, dim.AutoButtonColor, dim.BorderSizePixel = "Dim", "", false, 0
	dim.BackgroundColor3, dim.BackgroundTransparency = Color3.fromRGB(25, 18, 12), 0.34
	dim.Position, dim.Size, dim.Parent = UDim2.fromOffset(-300, -300), UDim2.new(1, 600, 1, 600), gui

	local function refresh() end -- (set below: the tapped plane's photo, stats and buttons)
	local function fitSheet()
		if not sheet then return end
		local stage = STAGE[sheet.kind]
		local view = gui.AbsoluteSize
		if view.X > 0 then sheet.base = math.min(view.X / stage.X, view.Y / stage.Y); sheet.scale.Scale = sheet.base end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitSheet)

	-- One tab's photos on the cork: rows of taped photos, the tapped one outlined in yellow crayon, the plane on the desk
	-- tagged "Flying" (the one paper allowed over another's edge: it belongs to its photo).
	local function showPhotos()
		local S, L = sheet, sheet.L
		if S.photos then S.photos:Destroy() end
		local box = Instance.new("Frame")
		box.Name, box.BackgroundTransparency, box.Size, box.Parent = "Photos", 1, S.stage.Size, S.stage
		S.photos, S.slots, S.list = box, {}, planes(S.tab)
		local n = #S.list
		local cx, cy, cw, ch = table.unpack(L.cork)
		local room = cw - 2 * L.corkPad
		local w = math.min(L.thumb, math.floor((room - (n - 1) * L.gap) / n))
		local h = w * PHOTO_RATIO
		local step = n > 1 and (room - w) / (n - 1) or 0
		local tw, th, ts = table.unpack(L.tape)
		tw = math.min(tw, w * 0.92)
		local fw, fh, fs = table.unpack(L.flying)
		for i, plane in S.list do
			local x, y, tilt = cx + L.corkPad + (i - 1) * step, cy + (ch - h) / 2, TILTS[i]
			local back = holder(box, "Photo" .. i, x, y, w, h, tilt)
			PaperUI.image(back, "Paper", Desk.photo, 0, 0, w, h).ScaleType = Enum.ScaleType.Stretch
			local view = viewport(box, "Plane" .. i, x + w * BLUE[1], y + h * BLUE[2], w * (BLUE[3] - BLUE[1]), h * (BLUE[4] - BLUE[2]))
			if plane.loadout then showBuild(view, plane.loadout, 0.85, tilt, worn) end
			view.ImageColor3 = plane.locked and Color3.fromRGB(70, 70, 80) or WHITE
			local front = holder(box, "Front" .. i, x, y, w, h, tilt)
			local tape = holder(front, "Tape", (w - tw) / 2, h * 0.985 - th, tw, th)
			dress(tape, "tape", i % 2)
			say(tape, "Name", plane.locked and ("Level " .. plane.locked) or plane.name, tw * 0.08, 0, tw * 0.84, th, ts)
			local outline = PaperUI.image(front, "Picked", Shelf.outline, -4, -4, w + 8, h + 8)
			outline.ScaleType, outline.SliceCenter, outline.SliceScale = Enum.ScaleType.Slice, Rect.new(48, 48, 432, 432), L == SHEET.phone and 0.2 or 0.4
			local tag = holder(front, "Flying", w - fw - w * 0.06, h * 0.05, fw, fh)
			dress(tag, "tagGreen")
			white(say(tag, "Words", "Flying", fw * 0.1, 0, fw * 0.8, fh, fs))
			local hit = Instance.new("TextButton")
			hit.Name, hit.Text, hit.BackgroundTransparency, hit.Size, hit.Parent = "Pick", "", 1, UDim2.fromScale(1, 1), front
			hit.Activated:Connect(function() S.sel = i; refresh() end)
			S.slots[i] = { outline = outline, tag = tag, front = front }
		end
		S.shown = nil
	end

	local function setTab(tab)
		local S = sheet
		S.tab = tab
		for i, t in { "mine", "presets" } do
			local on = t == tab
			dress(S.tabs[i], on and "yellow" or "cream", on and 1 or 2)
			S.tabs[i].Rotation = on and -1 or 1
		end
		showPhotos()
		S.sel = flyingIndex(tab, S.list) or (tab == "mine" and preset or 1)
		refresh()
	end

	-- The tapped plane: picked on the server (Customize, Fresh plane and Fly this all mean this one), then `after`.
	local function choose(after)
		local plane = sheet.list[sheet.sel]
		api.round:FireServer(plane.pick[1], plane.pick[2])
		if after then after() end
		closeSheet()
	end

	local function buildSheet()
		local k = kind()
		local L = SHEET[k]
		local stage = Instance.new("Frame")
		stage.Name, stage.BackgroundTransparency, stage.AnchorPoint = "Sheet", 1, Vector2.new(0.5, 0.5)
		stage.Position, stage.Size, stage.Parent = UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(STAGE[k].X, STAGE[k].Y), gui
		local scale = Instance.new("UIScale")
		scale.Parent = stage
		sheet = { kind = k, L = L, stage = stage, scale = scale, tabs = {} }
		local S = sheet
		local bx, by, bw, bh = table.unpack(L.board)
		dress(holder(stage, "Board", bx, by, bw, bh), "board")
		-- The title on a blue strip with the scoreboard's blue pins, all on the board.
		local tx, ty, tw, th, ts = table.unpack(L.title)
		local title = holder(stage, "Title", tx, ty, tw, th, -1)
		dress(title, "blue")
		white(say(title, "Words", "PIT STOP", tw * 0.14, th * 0.1, tw * 0.72, th * 0.8, ts))
		for side = 0, 1 do
			local pin = PaperUI.image(title, "Pin" .. side, Assets.hud.pinBlue, side == 0 and tw * 0.02 or tw * 0.98 - L.pin, th * 0.08, L.pin, L.pin)
			pin.ZIndex = 3
		end
		local cx, cy, cs = table.unpack(L.close)
		white(PaperUI.button(stage, "Close", Assets.mainmenu.boxRed, "X", cx, cy, cs, cs, 2, function() closeSheet() end, math.floor(cs * 0.7)).Label)
		-- My planes / Presets: the yellow one is the tab you're on (and its words say so too).
		local a, b, tabSize = table.unpack(L.tabs)
		for i, spot in { a, b } do
			local tab = i == 1 and "mine" or "presets"
			S.tabs[i] = strip(stage, i == 1 and "MyPlanes" or "Presets", "cream", 2, i == 1 and "My planes" or "Presets",
				spot[1], spot[2], spot[3], spot[4], 1, function() if S.tab ~= tab then setTab(tab) end end, tabSize)
			S.tabs[i].Label.TextColor3 = PaperUI.INK
		end
		-- The desk's cork, laid on its side (the picture stands up: a turned holder lays it down).
		local kx, ky, kw, kh = table.unpack(L.cork)
		local cork = holder(stage, "Cork", kx, ky, kw, kh)
		local turn = holder(cork, "Turn", (kw - kh) / 2, (kh - kw) / 2, kh, kw, 90)
		dress(turn, "cork", 0, true)
		-- What a swap does, on a cream plate.
		local hx, hy, hw, hh, hs = table.unpack(L.hint)
		local hint = holder(stage, "Hint", hx, hy, hw, hh)
		dress(hint, "cream", 1)
		S.hint = say(hint, "Words", "", hw * 0.08, hh * 0.1, hw * 0.84, hh * 0.8, hs)
		S.hint.TextWrapped = true
		-- The tapped plane's big photo with its name on tape.
		local gx, gy, gw = table.unpack(L.big)
		local gh = gw * PHOTO_RATIO
		local big = holder(stage, "BigPhoto", gx, gy, gw, gh, -2)
		PaperUI.image(big, "Paper", Desk.photo, 0, 0, gw, gh).ScaleType = Enum.ScaleType.Stretch
		S.bigView = viewport(stage, "BigPlane", gx + gw * BLUE[1], gy + gh * BLUE[2], gw * (BLUE[3] - BLUE[1]), gh * (BLUE[4] - BLUE[2]))
		local front = holder(stage, "BigFront", gx, gy, gw, gh, -2)
		local bw2, bh2, bs2 = table.unpack(L.bigTape)
		local bigTape = holder(front, "Tape", (gw - bw2) / 2, gh * 0.985 - bh2, bw2, bh2)
		dress(bigTape, "tape")
		S.bigName = say(bigTape, "Name", "", bw2 * 0.08, 0, bw2 * 0.84, bh2, bs2)
		-- Its stats, written on the stat sheet: Health, Speed, Lift and Boost, and its weapons.
		local sx, sy, sw, sh = table.unpack(L.stats)
		local stats = holder(stage, "Stats", sx, sy, sw, sh, 1)
		if L.notebook then PaperUI.image(stats, "Paper", Shelf.statsPaper, 0, 0, sw, sh) else dress(stats, "cream", 3) end
		local g = L.rows
		local lh = g.lw * 90 / 313
		S.rows = {}
		for r, stat in { "Health", "Speed", "Lift", "Boost" } do
			local colour = Hangar.STAT_COLOURS[stat == "Boost" and "Swerve" or stat]
			local foot = g.feet[r]
			local label = PaperUI.image(stats, stat .. "Label", Shelf.statLabel, g.lx, foot - lh, g.lw, lh)
			label.ImageColor3 = colour
			say(stats, stat .. "Name", stat, g.lx + g.lw * 0.1, foot - lh, g.lw * 0.8, lh, g.size)
			local cells = {}
			for c = 1, 5 do
				cells[c] = PaperUI.image(stats, stat .. "Box" .. c, Shelf.statBoxEmpty, g.bx + (c - 1) * (g.bs + g.bg), foot - (lh + g.bs) / 2, g.bs, g.bs)
				cells[c].ImageColor3 = colour
			end
			local number = say(stats, stat .. "Number", "", g.nx, foot - lh, g.nw, lh, g.size)
			S.rows[stat] = { cells = cells, number = number }
		end
		local wTop, wFoot = table.unpack(g.weapons)
		-- (two lines at most, each standing on a ruled line: the box ends just under the second, its lines that far apart)
		S.weapons = PaperUI.words(stats, "Weapons", "", g.lx, 2 * wTop - wFoot, g.nx + g.nw - g.lx, 2 * (wFoot - wTop) + g.size * 0.25, g.size)
		S.weapons.TextXAlignment, S.weapons.TextYAlignment, S.weapons.TextWrapped = Enum.TextXAlignment.Left, Enum.TextYAlignment.Bottom, true
		S.weapons.LineHeight = (wFoot - wTop) / (g.size * 1.25)
		-- The choices, ending on the main one, biggest and last.
		local ux, uy, uw, uh, us = table.unpack(L.custom)
		S.custom = PaperUI.button(stage, "Customize", Shelf.buttonOrange, "Customize", ux, uy, uw, uh, -1, function()
			if S.locked then return end
			choose(function()
				Root:SetAttribute("HangarEdited", true)
				require(script.Parent.MenuController).show("hangar", true, "customize")
			end)
		end, us)
		white(S.custom.Label)
		local fx, fy, fw, fh, fs = table.unpack(L.fresh)
		S.fresh = strip(stage, "Fresh", "yellow", 1, "Fresh plane", fx, fy, fw, fh, 1, function()
			if S.locked then return end
			choose(function() api.round:FireServer("service", "fresh") end)
		end, fs)
		white(S.fresh.Label)
		local qx, qy, qw, qh, qs = table.unpack(L.plate)
		local streak = holder(stage, "Streak", qx, qy, qw, qh)
		dress(streak, "cream")
		say(streak, "Words", "ends your streak", qw * 0.1, 0, qw * 0.8, qh, qs)
		local yx, yy, yw, yh, ys = table.unpack(L.fly)
		S.fly = strip(stage, "Fly", "green", 0, "Fly this", yx, yy, yw, yh, 1, function()
			if S.flyOff then return end
			choose(function() api.round:FireServer("service", "refold") end)
		end, ys)
		white(S.fly.Label)
		fitSheet()
	end

	refresh = function()
		local S = sheet
		if not S then return end
		local plane = S.list[S.sel]
		local flyingAt = flyingIndex(S.tab, S.list)
		for i, slot in S.slots do slot.outline.Visible, slot.tag.Visible = i == S.sel, i == flyingAt end
		local key = S.tab .. S.sel .. tostring(worn)
		if S.shown ~= key then
			S.shown = key
			if plane.loadout then showBuild(S.bigView, plane.loadout, 0.75, -2, worn) else S.bigView:ClearAllChildren() end
			S.bigView.ImageColor3 = plane.locked and Color3.fromRGB(70, 70, 80) or WHITE
			S.bigName.Text = plane.name
		end
		local stats = plane.loadout and Catalog:deriveStats(plane.loadout)
		local utility = plane.loadout and plane.loadout.utility and Catalog:get(plane.loadout.utility)
		local boost = utility and utility.boost_seconds or 0
		local part = share()
		local function set(stat, cells, number)
			local row = S.rows[stat]
			for c = 1, 5 do row.cells[c].Image = c <= cells and Shelf.statBox or Shelf.statBoxEmpty end
			row.number.Text = number
		end
		if stats then
			-- Health as it would be on this plane: the same share of its full health (the pit stop's rule).
			set("Health", boxes(stats.health, 60, 340), part < 0.995 and string.format("%d/%d", math.round(stats.health * part), math.round(stats.health)) or tostring(math.round(stats.health)))
			set("Speed", boxes(stats.speed, 60, 150), tostring(math.round(stats.speed)))
			set("Lift", boxes(stats.lift, 45, 120), math.round(stats.lift) .. "s")
			set("Boost", boxes(boost, 0, 7), boost > 0 and (math.round(boost) .. "s") or "none")
			S.weapons.Text = weaponsLine(plane.loadout)
		end
		S.hint.Text = part < 0.995 and string.format("Free. You keep your share of health: %d%% on any plane.", math.round(part * 100))
			or "Free at your desk. Your streak keeps going."
		S.locked = plane.locked ~= nil
		local busy = live and live:GetAttribute("ServiceBusy")
		local flyText = S.locked and ("Opens at level " .. plane.locked) or flyingAt == S.sel and "Flying now" or busy and "Wait..." or "Fly this"
		S.flyOff = flyText ~= "Fly this"
		S.fly.Label.Text = flyText
		dress(S.fly, S.flyOff and "grey" or "green", 0)
		for _, button in { S.custom, S.fresh } do button.ImageTransparency = S.locked and 0.5 or 0 end
		dress(S.fresh, S.locked and "grey" or "yellow", 1)
	end

	openSheet = function()
		if sheet or not cover.Visible then return end
		buildSheet()
		local class = player:GetAttribute("SelectedClass")
		setTab(class and "presets" or "mine")
		gui.Enabled = true
		Root:SetAttribute("PitStopOpen", true) -- (the friends tag steps out of its corner)
		Audio.opened("paper")
		PaperUI.popUp(function(k) if sheet then sheet.scale.Scale = sheet.base * k end end)
	end
	closeSheet = function()
		if not sheet then return end
		sheet.stage:Destroy()
		sheet = nil
		gui.Enabled = false
		Root:SetAttribute("PitStopOpen", nil)
	end
	PaperUI.onPhone(function()
		if sheet then
			local tab, sel = sheet.tab, sheet.sel
			sheet.stage:Destroy(); sheet = nil
			buildSheet(); setTab(tab); sheet.sel = sel; refresh()
		end
	end)

	Players.LocalPlayer:GetAttributeChangedSignal("SelectedPreset"):Connect(function()
		preset = player:GetAttribute("SelectedPreset") or 1
	end)
	-- The earned time capsule (shared/Capsule; docs/decisions/2026-12-12-time-capsule.md): the sealed box, the sword
	-- leaning on it, stands in this desk's own hangar, right of the plane and a little ahead, its padlock to the desk
	-- camera. Only its owner sees it (made here, never on the server), and nothing can hit it.
	local earned, box, boxAt = false, nil, nil
	local function showBox(plane)
		local body = plane and plane:FindFirstChild("Root")
		if not earned or not body then
			if box then box:Destroy(); box, boxAt = nil, nil end
			return
		end
		if plane:GetAttribute("State") ~= "DESK" or (boxAt and (boxAt - body.Position).Magnitude < 1) then return end
		local source = Root:FindFirstChild("Assets") and Root.Assets:FindFirstChild("TimeCapsule")
		if not source then return end
		if not box then
			box = source:Clone()
			box:ScaleTo(BOX.scale)
			for _, part in box:GetDescendants() do if part:IsA("BasePart") then part.CanQuery, part.CanTouch = false, false end end
			box.Parent = workspace
		end
		boxAt = body.Position
		local _, yaw = body.CFrame:ToOrientation()
		local spot = (CFrame.new(body.Position) * CFrame.Angles(0, yaw, 0) * CFrame.new(PaperUI.isPhone() and BOX.phoneRight or BOX.right, 0, -BOX.ahead)).Position
		local ignore = RaycastParams.new()
		ignore.FilterDescendantsInstances = { plane, box }
		local floor = workspace:Raycast(spot + Vector3.yAxis * 4, Vector3.yAxis * -40, ignore)
		local _, size = box:GetBoundingBox()
		box:PivotTo(CFrame.new(spot.X, (floor and floor.Position.Y or spot.Y) + size.Y / 2, spot.Z) * CFrame.Angles(0, yaw + math.rad(BOX.turn), 0))
	end
	Root:WaitForChild("ProfileView").OnClientEvent:Connect(function(profile)
		earned = profile ~= nil and Capsule.earned(profile.capsule)
		if profile and profile.presets then
			local changed = HttpService:JSONEncode(profile.presets) ~= HttpService:JSONEncode(presets or {})
			presets = profile.presets
			if changed and sheet and sheet.tab == "mine" then local sel = sheet.sel; showPhotos(); sheet.sel = sel; refresh() end
		end
	end)

	local self = {}
	local BUSY = { refold = "Folding...", repair = "Taping...", refill = "Refilling..." } -- the plane's Service (server DeskService)
	local lastMessage, messageAt = nil, -9 -- desk news ("Service complete", "Your new plane is folded") shows for 4 s
	-- Called by the HUD every 0.1 s: shown while the plane is in its hangar.
	function self.update(plane, visible)
		live = plane
		showBox(plane)
		cover.Visible = visible
		if not visible then closeSheet(); return end
		local skin = PlaneLooks.devSkin
		if skin == nil then skin = plane:GetAttribute("Skin") end
		if skin ~= worn then
			worn = skin
			if sheet then local sel = sheet.sel; showPhotos(); sheet.sel = sel end
		end
		if sheet then refresh() end
		pitName.Text = deskName()
		-- Repair: only while hurt, with how much health it gives back.
		local mended = Rules.repair(plane:GetAttribute("OriginalHealth"), plane:GetAttribute("MaxHealth"), plane:GetAttribute("Health"))
		local gain = mended and math.round(mended.restored) or 0
		repair.Visible = gain >= 1 or plane:GetAttribute("Service") == "repair" and plane:GetAttribute("ServiceBusy") == true
		if gain >= 1 then repair.Label.Text = "Repair +" .. gain end
		-- While the desk is busy LAUNCH does nothing (the server refuses it): greyed, and its word says why (item 9's rule).
		-- (Refolding: the plane is still pressing flat or springing up on this screen, RefoldShow; LAUNCH waits for it)
		-- (Readying: LAUNCH was pressed and goes by itself once your kid is in the chair, LaunchThrow)
		local busy = plane:GetAttribute("ServiceBusy") and BUSY[plane:GetAttribute("Service")] or Root:GetAttribute("Refolding") and BUSY.refold
			or Root:GetAttribute("Readying") and "Get ready..."
		launch.Label.Text, launch.ImageColor3 = busy or "LAUNCH!", busy and Color3.fromRGB(175, 170, 165) or WHITE
		local remaining = plane:GetAttribute("ProtectionRemaining") or 120
		plateWords.Text = remaining <= 0 and "Safety used up" or string.format("Safe here %d s", math.ceil(remaining))
		plateWords.TextColor3 = remaining <= 10 and Color3.fromRGB(200, 40, 30) or remaining <= 30 and Color3.fromRGB(200, 110, 20) or PaperUI.INK
		-- News shows for 4 s on a tape over LAUNCH; the repair and refill say theirs on LAUNCH (DeskCare).
		local message = plane:GetAttribute("Message")
		if message ~= lastMessage then lastMessage, messageAt = message, os.clock() end
		local job = plane:GetAttribute("ServiceBusy") and plane:GetAttribute("Service")
		note.Text = message or ""
		note.Visible = os.clock() - messageAt < 4 and message ~= nil and message ~= "" and job ~= "repair" and job ~= "refill"
		notePaper.Visible = note.Visible
	end
	return self
end

return DeskHangar
