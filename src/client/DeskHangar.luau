-- The desk as a pit stop (Alan 2026-12-17, docs/decisions/2026-12-17-desk-becomes-a-pit-stop.md, picked in the mock-up):
-- shown while your plane sits in its desk hangar. Only what a landing needs, so the runway, the match strip and the kill
-- feed stay in view: the plane itself is the launch (tap or flick it, or Space, Enter or A; a plate under it says so with
-- the hangar's safety time), Invite friends bottom-right (the friends tag's scrap with a blue strip under it; Alan
-- 2026-12-18) and Repair just above that, only while you're hurt. Invite friends pops a small paper up over the
-- button, the main menu's "Bring a friend!" note made short: the chests you've earned, the friends' bonus, Invite, and
-- "How it works" on its other page. (A Rewards strip bottom-left was tried the same
-- night and refused: the Treasure Map's door is the toy chest by the goals board, HangarWalls; X on a controller.) The toy mechanic in the hangar (HangarWalls; Y on a controller) opens the Pit stop sheet: there is no
-- Pit stop button any more (Alan 2026-12-18: "we have the mechanic guy now"). The sheet:
-- your five loadouts or the six presets as photos taped on a strip of the desk's cork, the tapped plane's big photo and
-- stats, Customize, Fresh plane and Fly this (free: health and wear carry over as a share, ServiceRules.carry). Missions
-- is the hangar's cork board (HangarWalls). Builds only change at the desk (Alan 2026-10-17).
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local Root = game.ReplicatedStorage.FlyFightPaper
local Rooms = require(Root.Shared.Rooms)
local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
local Looks = require(Root.Shared.LooksRules)
local Rules = require(Root.Shared.ServiceRules)
local Capsule = require(Root.Shared.Capsule)
local Builder = require(Root.Shared.BuilderModel)
local Assets = require(Root.Shared.UIAssets)
local Shelf, Desk = Assets.hangarShelf, Assets.deskMenu
local Hangar = require(script.Parent.Hangar)
local PaperUI = require(script.Parent.PaperUI)
local PlaneLooks = require(script.Parent.PlaneLooks)
local PlanePhoto = require(script.Parent.PlanePhoto)
local ScreenFit = require(script.Parent.ScreenFit)
local Audio = require(script.Parent.Audio)
local Touch = require(script.Parent.TouchControls)
local FriendsTag = require(script.Parent.FriendsTag)
local InviteFriends = require(script.Parent.InviteFriends)
local Report = require(script.Parent.Report)
local ChestArtwork = require(script.Parent.ChestArtwork)
local Unlock = require(script.Parent.UnlockMoment)
local FirstVisit = require(script.Parent.FirstVisit)
local Quick = require(script.Parent.QuickLaunch)
local EconomyRules = require(Root.Shared.EconomyRules)
local Friends = require(Root.Generated.Economy).friends
local dress = require(script.Parent.TornPaper).dress
local DeskHangar = {}
local player = Players.LocalPlayer
local WHITE = Color3.new(1, 1, 1)
local ANY_LEVEL = 1e9 -- (a preset's photo shows its plane whatever your level)

-- The plane photos (PlanePhoto: the photo piece's shape, a view on it, a plane in the view).
local viewport, showBuild, BLUE, PHOTO_RATIO = PlanePhoto.viewport, PlanePhoto.show, PlanePhoto.BLUE, PlanePhoto.RATIO
local TILTS = { -4, 3, -2, 4, -3, 2 }
-- The time capsule's box in the hangar: the plane's own scale; studs right of and ahead of the plane; its turn in degrees.
local BOX = { scale = 2.26, right = 33, ahead = 47, turn = 148 } -- (at the end of the hangar by the right wall: Alan 2026-12-23)

-- Both are drawn on a stage the size of the screen they were laid out on, scaled to fit the screen's safe area: a PC's
-- 1920 x 1080, a phone's 852 x 393 points (the mock-up's). x, y, w, h; then word sizes.
local STAGE = { pc = Vector2.new(1920, 1080), phone = Vector2.new(852, 393) }
-- The desk row (Alan 2026-12-18): no LAUNCH button, the plane is the launch. Bottom-right, from
-- the bottom up: the blue Invite friends strip, the friends tag's scrap lapping onto it, and Repair. Strips at their
-- own shape (4.24 x 1).
-- repair, invite: x, y, w, h, words. tag: x, y, w, h (its words are 52% of its height). plate: the plate under the plane (w, h, words);
-- note: the tape over the plane for news (w, h, words); gap: from the plane; flick: how far up a press moves to be a
-- flick (screen points); swoosh: its thickness. Words at least about 30 pixels at 1080p and 21 on a phone (a notched
-- iPhone's safe area squeezes the 852-point stage to 0.86: 18 points on the glass).
local ROW = {
	pc = { repair = { 1430, 764, 450, 106, 50 }, invite = { 1430, 944, 450, 106, 50 },
		tag = { 1540, 884, 230, 80 },
		plate = { 340, 92, 30 }, note = { 320, 72, 30 }, gap = 14, pin = 30, swoosh = 16 },
	phone = { repair = { 596, 230, 248, 60, 28 }, invite = { 596, 327, 248, 58, 26 },
		tag = { 660, 296, 120, 42 },
		plate = { 216, 62, 21 }, note = { 220, 48, 21 }, gap = 4, pin = 14, swoosh = 9 },
}
local FLICK = 24
-- The invite paper over the Invite friends button (stage units, the paper's pieces from its own corner). paper: x, y,
-- w, h. close: x, y, size. title, invite, how: x, y, w, h, words. chest: x, y, size, gap. count, bonus, steps, again:
-- x, y, w, h. words: the body's size. Both pages keep the title, Invite and the blue strip in place; the middle changes.
local POP = {
	pc = { paper = { 1410, 424, 480, 452 }, close = { 410, 16, 54 }, title = { 70, 24, 340, 52, 44 }, chest = { 51, 90, 66, 12 },
		count = { 24, 164, 432, 36 }, bonus = { 34, 202, 412, 72 }, steps = { 34, 88, 412, 148 }, again = { 24, 240, 432, 36 },
		invite = { 70, 284, 340, 80, 46 }, how = { 100, 368, 280, 66, 34 }, words = 30 },
	phone = { paper = { 536, 8, 308, 282 }, close = { 256, 8, 44 }, title = { 56, 10, 196, 32, 26 }, chest = { 33, 48, 42, 8 },
		count = { 12, 94, 284, 26 }, bonus = { 16, 120, 276, 52 }, steps = { 16, 44, 276, 100 }, again = { 12, 146, 284, 26 },
		invite = { 44, 174, 220, 52, 28 }, how = { 59, 228, 190, 45, 21 }, words = 21 },
}
-- The sheet (Alan 2026-12-17: the cream board, the photos taped on the desk's cork; 2026-12-18: nothing collides but a
-- "Flying" tag on its photo, so the title, tabs and X each have their own room).
-- Words at least 30 pixels at 1080p and 21 on a phone, 18 points on a notched iPhone (Alan 2026-12-18): papers grown to fit.
local SHEET = {
	pc = { board = { 300, 110, 1320, 900 }, title = { 340, 136, 470, 111, 72 }, pin = 40, close = { 1512, 140, 76 },
		tabs = { { 836, 160, 220, 64 }, { 1072, 160, 400, 64 }, 32 }, cork = { 340, 268, 1240, 214 }, corkPad = 24, gap = 24,
		thumb = 190, tape = { 176, 46, 30 }, flying = { 84, 40, 30 },
		hint = { 350, 860, 440, 100, 30 }, big = { 360, 508, 400 }, bigTape = { 380, 56, 36 },
		-- the notebook sheet at its own shape; rows stand on its ruled lines, right of the red margin (rows: label x, w;
		-- boxes x, size, gap; number x, w; words; each row's foot; the weapons lines' feet)
		stats = { 800, 504, 440, 488 }, notebook = true,
		rows = { lx = 73, lw = 128, bx = 206, bs = 18, bg = 2, nx = 310, nw = 120, size = 30, feet = { 113, 161, 208, 260 }, weapons = { 310, 361 } },
		custom = { 1250, 520, 320, 90, 40 }, fresh = { 1260, 636, 300, 80, 38 }, plate = { 1290, 722, 240, 50, 30 }, fly = { 1230, 800, 360, 112, 64 } },
	-- a phone: the cork across the whole sheet (bigger photos), the hint over the buttons on the right
	phone = { board = { 12, 6, 828, 381 }, title = { 24, 12, 150, 44, 26 }, pin = 15, close = { 782, 12, 46 },
		tabs = { { 186, 14, 112, 42 }, { 308, 14, 230, 42 }, 21 }, cork = { 22, 62, 808, 116 }, corkPad = 10, gap = 10,
		thumb = 124, tape = { 104, 28, 21 }, flying = { 58, 28, 21 },
		hint = { 466, 182, 364, 64, 21 }, big = { 24, 188, 178 }, bigTape = { 168, 30, 21 },
		-- plain cream paper here: the notebook's ruled lines are too close together at this size for rows to stand on them
		stats = { 212, 186, 246, 196 }, notebook = false,
		rows = { lx = 12, lw = 84, bx = 102, bs = 12, bg = 2, nx = 174, nw = 66, size = 21, feet = { 36, 65, 94, 123 }, weapons = { 152, 178 } },
		custom = { 466, 250, 178, 46, 22 }, fresh = { 652, 250, 178, 46, 22 }, plate = { 671, 298, 140, 30, 21 }, fly = { 466, 330, 364, 52, 34 } },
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

-- What a preset is for, on the hint's two lines: as many of its "how to fly it" sentences (catalog.json classes) as fit.
local function inShort(text)
	local out = ""
	for sentence in text:gmatch("[^.]+%.") do
		if #out + #sentence <= 66 then out ..= sentence end
	end
	return out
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
-- How many of a stat's five boxes `value` fills: one at the first number, five at the second (the Pit stop sheet, and
-- the hangar's clipboard page: HangarWalls).
local SCALE = { Health = { 60, 340 }, Speed = { 60, 150 }, Lift = { 45, 120 }, Boost = { 0, 7 } }
local function boxes(stat, value)
	if value <= 0 then return 0 end
	local low, high = SCALE[stat][1], SCALE[stat][2]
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
	local stallBox -- the shop stall's, the same way
	local benchBox -- what stands on the workbench, the same way
	local mechanicBox -- the toy mechanic's box on the screen (set once the hangar's furniture exists): the first visit's note points at it

	local presets, preset = nil, player:GetAttribute("SelectedPreset") or 1
	local classes = Catalog:classes()
	local looks -- the save's looks: what each plane wears (a skin belongs to the plane, Alan 2026-12-19)
	local worn -- Studio's dev try-on as last shown (it goes on every photo)
	local function skinOf(key)
		if PlaneLooks.devSkin ~= nil then return PlaneLooks.devSkin ~= "" and PlaneLooks.devSkin or nil end
		local skin = Looks.flown(looks, key)
		return skin ~= "" and skin or nil
	end
	local live -- the plane on the desk now (update)
	local sheet -- the open Pit stop sheet's pieces, or nil
	local openSheet, closeSheet

	-- The row along the bottom, rebuilt when the screen turns into a phone or back.
	local row, rowScale, launch, repair, plate, plateWords, plateSafe, notePaper, note
	local invite, tag
	local pinned = {} -- pieces kept at the screen's right edge however wide it is: the piece, its x and width on the stage
	-- (some phones and accounts can't send invites: then just the scrap with its bonus, as the Menu board hides its button)
	-- (worded as the PC version's pack expects it, D:/FlyFightSteam tools/make_pack.py: no Roblox invites there)
	local upgrades -- the pilot's own (PartUpgrades)
	local thanked = 0 -- how many invited friends have opened their gift chest (the profile's)
	local pop, closeInvite -- the invite paper while it is up
	local canInvite = false
	task.spawn(function() canInvite = require(script.Parent.InviteFriends).canInvite() or game:GetService("RunService"):IsStudio() end)
	-- The workbench was tapped (HangarBench): the gun is bolted on and saved to this loadout, or the ready-made plane is folded on the desk.
	local walls
	local function takeBench()
		local thing = live and not live:GetAttribute("ServiceBusy") and FirstVisit.bench()
		if not thing then return false end
		local plane = live
		return walls.take(plane, function()
			if thing.kind == "gun" then
				Unlock.took(thing.prize)
				api.round:FireServer("savePreset", { slot = thing.prize.slot, loadout = thing.prize.loadout, bolt = true })
			else
				api.round:FireServer("selectClass", thing.id)
				api.round:FireServer("service", "refold")
			end
			FirstVisit.taken(thing)
		end, FirstVisit.ready)
	end
	local function fitRow()
		local stage = STAGE[kind()]
		local view = layer.AbsoluteSize
		if not row or view.X <= 0 then return end
		local s = math.min(view.X / stage.X, view.Y / stage.Y)
		rowScale.Scale = s
		-- as wide as the screen, so the buttons sit in its corners however wide it is (Studio's wide window)
		row.Size = UDim2.fromOffset(math.max(view.X / s, stage.X), stage.Y)
		for _, p in pinned do p[1].Position = UDim2.new(1, p[2] + p[3] / 2 - stage.X, 0, p[1].Position.Y.Offset) end
		if pop then pop.frame.Size, pop.scale.Scale = row.Size, s end
	end
	-- Fly: what a tap or flick of the plane, Space, Enter or a controller's A does (today's throw, Bootstrap).
	local function go()
		if cover.Visible and not sheet and not Root:GetAttribute("OverlayOpen") and not require(script.Parent.Loading).holding then walls.cut(); api.flight("launch") end -- (holding: still behind a first visit's loading screen; Overlay: Space or A is the pop-up's)
	end
	-- A flick draws a chalky crayon swoosh on up the screen from the plane, the way it went (cosmetic only). Screen
	-- pixels, on the layer itself: the desk's pieces hide on the frame the throw starts.
	local function swoosh(from, way, length)
		local thick = ROW[kind()].swoosh * rowScale.Scale
		for i, offset in { 0, 0.5 } do
			local line = PaperUI.image(layer, "Swoosh", Assets.shop.chalkLine, 0, 0, length, thick * (1 - offset))
			local side = Vector2.new(-way.Y, way.X) * thick * 1.6 * offset
			local middle = from + way * length / 2 + side
			line.AnchorPoint, line.Position = Vector2.new(0.5, 0.5), UDim2.fromOffset(middle.X, middle.Y)
			line.Rotation, line.ScaleType, line.ZIndex = math.deg(math.atan2(way.Y, way.X)), Enum.ScaleType.Stretch, 4
			local ahead = middle + way * length * 0.35
			TweenService:Create(line, TweenInfo.new(0.45 + 0.1 * i, Enum.EasingStyle.Quad), { ImageTransparency = 1,
				Position = UDim2.fromOffset(ahead.X, ahead.Y), Size = UDim2.fromOffset(length * 1.3, line.Size.Y.Offset) }):Play()
			task.delay(0.6, function() line:Destroy() end)
		end
	end
	-- The invite paper: a tap anywhere else, its X, or the desk going away puts it down. A clear button over the whole
	-- screen under it takes that tap (so it doesn't also throw the plane).
	local catch = Instance.new("TextButton")
	catch.Name, catch.Text, catch.BackgroundTransparency, catch.AutoButtonColor = "InviteCatch", "", 1, false
	catch.Size, catch.ZIndex, catch.Visible, catch.Parent = UDim2.fromScale(1, 1), 2, false, cover
	closeInvite = function()
		if pop then pop.frame:Destroy() end
		pop, catch.Visible = nil, false
	end
	catch.Activated:Connect(closeInvite)
	-- A first visit's desk (FirstDesk: FirstVisit): a tap anywhere flies, so nothing else in the hangar can be opened yet.
	local anywhere = Instance.new("TextButton")
	anywhere.Name, anywhere.Text, anywhere.BackgroundTransparency, anywhere.AutoButtonColor = "TapAnywhere", "", 1, false
	anywhere.Size, anywhere.ZIndex, anywhere.Visible, anywhere.Parent = UDim2.fromScale(1, 1), 0, false, cover
	anywhere.Activated:Connect(go)
	local function openInvite(back)
		closeInvite()
		local P, stage = POP[kind()], STAGE[kind()]
		-- (a frame the row's size and scale, over the catch: the paper sits at the screen's right edge like the buttons)
		local frame = Instance.new("Frame")
		frame.Name, frame.BackgroundTransparency, frame.AnchorPoint, frame.ZIndex = "InvitePop", 1, Vector2.new(0.5, 1), 3
		frame.Position, frame.Size, frame.Parent = UDim2.fromScale(0.5, 1), row.Size, cover
		local scale = Instance.new("UIScale")
		scale.Scale, scale.Parent = rowScale.Scale, frame
		local x, y, w, h = table.unpack(P.paper)
		local paper = holder(frame, "Paper", 0, y, w, h, -1)
		paper.Position = UDim2.new(1, x + w / 2 - stage.X, 0, y + h / 2)
		paper.Active = true -- (a tap on the paper itself is not "anywhere else")
		dress(paper, "board")
		local grow = Instance.new("UIScale")
		grow.Parent = paper
		pop = { frame = frame, scale = scale }
		catch.Visible = true
		local function line(name, text, spot)
			local words = PaperUI.words(paper, name, text, spot[1], spot[2], spot[3], spot[4], P.words)
			words.TextXAlignment, words.TextWrapped = Enum.TextXAlignment.Center, true
			return words
		end
		local tx, ty, tw, th, ts = table.unpack(P.title)
		local title = PaperUI.loud(PaperUI.words(paper, "Title", back and "How it works" or "Bring a friend!", tx, ty, tw, th, ts))
		title.TextXAlignment = Enum.TextXAlignment.Center
		PaperUI.fitWords(title, tw)
		local cx, cy, cs = table.unpack(P.close)
		white(PaperUI.button(paper, "Close", Assets.mainmenu.boxRed, "X", cx, cy, cs, cs, 2, closeInvite, math.floor(cs * 0.7)).Label)
		if back then
			line("Steps", "1. Invite a new player\n2. They play one whole match\n3. They open their gift chest, you get yours", P.steps).TextYAlignment = Enum.TextYAlignment.Top
			PaperUI.fitWords(line("Again", "After " .. #Friends.inviter_chests .. " chests it starts again.", P.again), P.again[3])
		else
			-- This round's chests, each in its own colours once that many friends have opened theirs (as the Menu board's note).
			local got = EconomyRules.inviterChestIndex(thanked)
			local ox, oy, size, gap = table.unpack(P.chest)
			for i, id in Friends.inviter_chests do
				local chest = PaperUI.image(paper, "Chest" .. i, "", ox + (i - 1) * (size + gap), oy, size, size)
				ChestArtwork.picture(chest, { id = i <= got and id or "paper" })
				chest.ImageColor3, chest.ImageTransparency = i <= got and WHITE or Color3.fromRGB(125, 125, 125), i <= got and 0 or 0.35
			end
			line("Count", got .. " of " .. #Friends.inviter_chests .. " chests earned", P.count)
			line("Bonus", string.format("Friends in your match:\n+%d%% Paper each (up to %d)", math.round(Friends.paper_per_friend * 100), Friends.max_friends), P.bonus)
		end
		local ix, iy, iw, ih, is = table.unpack(P.invite)
		PaperUI.button(paper, "Invite", Desk.stripGreen, "Invite", ix, iy, iw, ih, -1, function()
			Report.offer("desk invite", "invited")
			closeInvite()
			InviteFriends.invite()
		end, is)
		local hx, hy, hw, hh, hs = table.unpack(P.how)
		PaperUI.button(paper, "How", Desk.stripBlue, back and "Back" or "How it works", hx, hy, hw, hh, 1, function()
			if not back then Report.offer("desk invite", "how") end
			openInvite(not back)
		end, hs)
		Audio.opened("paper")
		PaperUI.popUp(function(k) if grow.Parent then grow.Scale = k end end)
	end
	local function buildRow()
		closeInvite()
		if row then row:Destroy() end
		local R = ROW[kind()]
		local stage = STAGE[kind()]
		row = Instance.new("Frame")
		row.Name, row.BackgroundTransparency, row.AnchorPoint = "Row", 1, Vector2.new(0.5, 1)
		row.Position, row.Size, row.Parent = UDim2.fromScale(0.5, 1), UDim2.fromOffset(stage.X, stage.Y), cover
		rowScale = Instance.new("UIScale")
		rowScale.Parent = row
		-- The plane is the launch (Alan 2026-12-18): an invisible button over it and its plate (placed every frame, see
		-- below). A tap flies; a press that moves up FLICK points is a flick: it flies at once, with a swoosh.
		launch = Instance.new("TextButton")
		launch.Name, launch.Text, launch.BackgroundTransparency, launch.AutoButtonColor, launch.Parent = "Launch", "", 1, false, row
		local press, flickedAt = nil, -9
		launch.InputBegan:Connect(function(input)
			local how = input.UserInputType
			if how == Enum.UserInputType.MouseButton1 or how == Enum.UserInputType.Touch then
				press = { input = input, from = Vector2.new(input.Position.X, input.Position.Y) }
			end
		end)
		launch.Activated:Connect(function() if os.clock() - flickedAt > 1 then go() end end)
		local moved = Input.InputChanged:Connect(function(input)
			if not press then return end
			local mouse = press.input.UserInputType == Enum.UserInputType.MouseButton1
			if input ~= press.input and not (mouse and input.UserInputType == Enum.UserInputType.MouseMovement) then return end
			local move = Vector2.new(input.Position.X, input.Position.Y) - press.from
			if move.Y > -FLICK or -move.Y < math.abs(move.X) * 0.6 then return end
			press, flickedAt = nil, os.clock()
			local top = launch.AbsolutePosition + Vector2.new(launch.AbsoluteSize.X / 2, 0) - layer.AbsolutePosition
			swoosh(top, move.Unit, stage.Y * 0.4 * rowScale.Scale)
			go()
		end)
		local ended = Input.InputEnded:Connect(function(input)
			if press and (input == press.input or input.UserInputType == press.input.UserInputType) then press = nil end
		end)
		row.Destroying:Connect(function() moved:Disconnect(); ended:Disconnect() end)
		-- The plate under the plane: how to fly (or what the desk is busy with) and the hangar's safety time.
		local pw, ph, ps = table.unpack(R.plate)
		plate = holder(row, "Safety", 0, 0, pw, ph)
		plate.AnchorPoint = Vector2.new(0.5, 0)
		dress(plate, "cream", 1)
		plateWords = say(plate, "Words", "", pw * 0.08, ph * 0.08, pw * 0.84, ph * 0.46, ps)
		plateSafe = say(plate, "Safe", "", pw * 0.08, ph * 0.5, pw * 0.84, ph * 0.42, ps)
		-- Repair in the bottom-right corner, only while you're hurt: how much health it gives back.
		local rx, ry, rw, rh, rs = table.unpack(R.repair)
		repair = PaperUI.button(row, "Repair", Desk.stripGreen, "Repair", rx, ry, rw, rh, 1, function() api.round:FireServer("service", "repair") end, rs)
		pins(repair, Assets.hud.pinRed, R.pin)
		repair.Visible = false
		-- Invite friends in the bottom-right corner: the friends tag's scrap (smiley and bonus) lapping onto a blue strip.
		local function ask() Report.offer("desk invite", "tapped"); if pop then closeInvite() else openInvite(false) end end
		local ix, iy, iw, ih, is = table.unpack(R.invite)
		invite = PaperUI.button(row, "Invite", Desk.stripBlue, "Invite friends", ix, iy, iw, ih, 1, ask, is)
		local tx, ty, tw, th = table.unpack(R.tag)
		tag = FriendsTag.new(row, ask)
		tag.Size, tag.Position, tag.Rotation = UDim2.fromOffset(tw, th), UDim2.fromOffset(tx + tw / 2, ty + th / 2), -2
		local rx0, _, rw0 = table.unpack(R.repair)
		pinned = { { repair, rx0, rw0 }, { invite, ix, iw }, { tag, tx, tw } }
		-- News from the desk (a repair done, a plane folded): a tape over the plane for a few seconds.
		local nw, nh, ns = table.unpack(R.note)
		notePaper = PaperUI.image(row, "NotePaper", Assets.ingame.tapeLabel, 0, 0, nw, nh)
		notePaper.ScaleType, notePaper.AnchorPoint = Enum.ScaleType.Stretch, Vector2.new(0.5, 1)
		note = say(notePaper, "Note", "", nw * 0.08, nh * 0.12, nw * 0.84, nh * 0.76, ns)
		note.TextWrapped = true
		fitRow()
		FirstVisit.desk({ cover = cover, launch = launch, fly = go, sheet = function() return sheet end, plane = function() return live end,
			bench = function() if benchBox then return benchBox() end end, onBench = function() if walls then return select(2, walls.bench()) end end })
	end
	buildRow()
	PaperUI.onPhone(function() buildRow() end)
	layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitRow)
	Input.InputBegan:Connect(function(input, processed)
		local key = input.KeyCode
		-- In a lesson Space is the note's "Got it": it threw the plane off the desk under Flight School's last note (seen 2026-12-19).
		local space = key == Enum.KeyCode.Space and not Root:GetAttribute("TutorialOpen")
		if not processed and (space or key == Enum.KeyCode.Return or key == Enum.KeyCode.ButtonA) then go() end
		if not processed and key == Enum.KeyCode.ButtonY and not (cover.Visible and not sheet and takeBench()) then openSheet() end -- (a controller can't tap the workbench, nor the toy mechanic)
		if not processed and key == Enum.KeyCode.ButtonX and cover.Visible and not sheet then -- (nor the treasure chest)
			Report.offer("desk rewards", "tapped")
			require(script.Parent.MenuController).show("playtime", true)
		end
	end)
	-- Every frame the plate sits under the plane, the news over it, and the tap area covers both (at least TAP points).
	-- The plane's box: its pieces' corners as the camera sees them, in the row's units. Piece by piece, so a big plane's
	-- tap area stays off the treasure chest and the mechanic. A corner off the screen still counts, only one behind the
	-- camera (depth 0 or less) doesn't: WorldToViewportPoint's second answer is "on the screen", and giving up on it left
	-- the Toilet Roll with no words and nothing to tap (Alan 2026-12-19, live).
	local placed = { at = 0 } -- when, for which view and row: a still view is measured again 4 times a second (0.4 ms each)
	local function place()
		local camera = workspace.CurrentCamera
		local body = live and live.Parent and live:FindFirstChild("Root")
		if not (camera and body and row and rowScale.Scale > 0) then return end
		if placed.row == row and placed.view == camera.CFrame and os.clock() - placed.at < 0.25 then return end
		placed.row, placed.view, placed.at = row, camera.CFrame, os.clock()
		local low, high = Vector2.new(math.huge, math.huge), -Vector2.new(math.huge, math.huge)
		for _, part in live:GetDescendants() do
			if not part:IsA("BasePart") then continue end
			local at, half = part.CFrame, part.Size / 2
			for corner = 0, 7 do
				local point = camera:WorldToViewportPoint(at * (Vector3.new(corner % 2 * 2 - 1, corner // 2 % 2 * 2 - 1, corner // 4 * 2 - 1) * half))
				if point.Z > 0 then low, high = low:Min(Vector2.new(point.X, point.Y)), high:Max(Vector2.new(point.X, point.Y)) end
			end
		end
		if low.X > high.X then return end -- (all of it behind the camera)
		local s, origin = rowScale.Scale, row.AbsolutePosition
		low, high = (low - origin) / s, (high - origin) / s
		local R, stage, across = ROW[kind()], STAGE[kind()], row.Size.X.Offset
		local middle = (low.X + high.X) / 2
		local pw, ph = plate.Size.X.Offset, plate.Size.Y.Offset
		local x, y = math.clamp(middle, pw / 2, across - pw / 2), math.min(high.Y + R.gap, stage.Y - ph - 8)
		plate.Position = UDim2.fromOffset(x, y)
		notePaper.Position = UDim2.fromOffset(math.clamp(middle, notePaper.Size.X.Offset / 2, across - notePaper.Size.X.Offset / 2), low.Y - R.gap)
		local least = PaperUI.TAP / s
		local left, right = math.min(low.X, x - pw / 2), math.max(high.X, x + pw / 2)
		-- A wide plane's tap area stops short of the mechanic and, as far on the other side, of the treasure chest; and of the shop's stall.
		local guy = mechanicBox()
		if guy then right = math.min(right, (guy.X - origin.X) / s - 8); left = math.max(left, 2 * middle - right) end
		local bench = benchBox() -- (and of what stands on the workbench)
		if bench then right = math.min(right, (bench.X - origin.X) / s - 8) end
		local _, stallEnd = stallBox()
		if stallEnd and (stallEnd.Y - origin.Y) / s > low.Y then left = math.max(left, (stallEnd.X - origin.X) / s + 8) end -- (only where it reaches down beside the plane: the first visit's ring cut the left wing off)
		local top, bottom = low.Y + layer.AbsolutePosition.Y / s, plate.Visible and y + ph or high.Y + layer.AbsolutePosition.Y / s -- (the camera counts from the screen's top, the row from under Roblox's bar: the nose was outside)
		local wide, tall = math.max(right - left, least), math.max(bottom - top, least)
		launch.Position = UDim2.fromOffset((left + right - wide) / 2, (top + bottom - tall) / 2)
		launch.Size = UDim2.fromOffset(wide, tall)
	end
	RunService.RenderStepped:Connect(function() if cover.Visible then place() end end)

	-- What you fly: the photos' planes on each tab.
	local function planes(tab)
		local list = {}
		if tab == "mine" then
			for i = 1, 5 do
				local build = presets and presets[i]
				list[i] = { name = build and build.name or ("Loadout " .. i), loadout = build and build.loadout, pick = { "selectPreset", i }, key = "loadout" .. i, skin = skinOf("loadout" .. i) }
			end
		else
			local level = player:GetAttribute("Level") or 1
			for i, class in classes do
				list[i] = { name = class.name, about = class.description, loadout = Catalog:classLoadout(class.id, ANY_LEVEL), pick = { "selectClass", class.id },
					locked = level < class.min_level and class.min_level or nil, key = "class:" .. class.id, skin = skinOf("class:" .. class.id) }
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
		-- The server says which plane it is (LookKey: two with the same parts can wear different skins).
		local key = live and live:GetAttribute("LookKey")
		for i, plane in list do if plane.key == key and plane.loadout and Builder.equal(plane.loadout, flying) then return i end end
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
			if plane.loadout then showBuild(view, plane.loadout, 0.85, tilt, plane.skin) end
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
		-- My planes / Ready-made planes: the yellow one is the tab you're on (and its words say so too).
		local a, b, tabSize = table.unpack(L.tabs)
		for i, spot in { a, b } do
			local tab = i == 1 and "mine" or "presets"
			S.tabs[i] = strip(stage, i == 1 and "MyPlanes" or "Presets", "cream", 2, i == 1 and "My planes" or "Ready-made planes",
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
		S.hint = PaperUI.words(hint, "Words", "", hw * 0.08, hh * 0.1, hw * 0.84, hh * 0.8, hs) -- (wraps onto a second line: never shrunk)
		S.hint.TextXAlignment, S.hint.TextWrapped = Enum.TextXAlignment.Center, true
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
		S.weapons = PaperUI.words(stats, "Weapons", "", g.lx, 2 * wTop - wFoot, g.nx + g.nw - g.lx - g.size * 0.8, 2 * (wFoot - wTop) + g.size * 0.25, g.size)
		S.weapons.TextXAlignment, S.weapons.TextYAlignment, S.weapons.TextWrapped = Enum.TextXAlignment.Left, Enum.TextYAlignment.Bottom, true
		S.weapons.LineHeight = (wFoot - wTop) / (g.size * 1.25)
		-- The choices, ending on the main one, biggest and last.
		local ux, uy, uw, uh, us = table.unpack(L.custom)
		S.custom = PaperUI.button(stage, "Customize", Shelf.buttonOrange, "Customize", ux, uy, uw, uh, -1, function()
			if S.locked then return end
			choose(function()
				Root:SetAttribute("HangarEdited", true)
				require(script.Parent.MenuController).show("hangar", true, "customize", Unlock.prize() and "weapons" or nil, nil, function() -- (a new weapon: on the weapons; its Back comes back to this sheet)
					for _ = 1, 20 do
						if cover.Visible then openSheet(); return end
						task.wait(0.05)
					end
				end)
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
		local key = S.tab .. S.sel .. tostring(plane.skin)
		if S.shown ~= key then
			S.shown = key
			if plane.loadout then showBuild(S.bigView, plane.loadout, 0.75, -2, plane.skin) else S.bigView:ClearAllChildren() end
			S.bigView.ImageColor3 = plane.locked and Color3.fromRGB(70, 70, 80) or WHITE
			S.bigName.Text = plane.name
		end
		local stats = plane.loadout and Catalog:deriveStats(plane.loadout, upgrades)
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
			set("Health", boxes("Health", stats.health), part < 0.995 and string.format("%d/%d", math.round(stats.health * part), math.round(stats.health)) or tostring(math.round(stats.health)))
			set("Speed", boxes("Speed", stats.speed), tostring(math.round(stats.speed)))
			set("Lift", boxes("Lift", stats.lift), math.round(stats.lift) .. "s")
			set("Boost", boxes("Boost", boost), boost > 0 and (math.round(boost) .. "s") or "none")
			S.weapons.Text = weaponsLine(plane.loadout)
		end
		-- (hurt with something to mend: what Repair would leave on this plane, the line the old hangar note had; Alan 2026-12-18)
		local full = live and live:GetAttribute("OriginalHealth")
		local mended = full and Rules.repair(full, live:GetAttribute("MaxHealth"), live:GetAttribute("Health"))
		S.hint.Text = stats and mended and mended.restored >= 1
				and string.format("You keep %d%% health on any plane.\nRepair leaves %d max health.", math.round(part * 100), math.round(stats.health * mended.lifeMaxHealth / full))
			or part < 0.995 and string.format("Free. You keep your share of health:\n%d%% on any plane.", math.round(part * 100))
			or plane.about and inShort(plane.about) or "Free at your desk. Your streak keeps going."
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
	-- leaning on it, stands in this desk's own hangar, at its end by the right wall, its padlock to the desk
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
		local spot = (CFrame.new(body.Position) * CFrame.Angles(0, yaw, 0) * CFrame.new(BOX.right, 0, -BOX.ahead)).Position
		local ignore = RaycastParams.new()
		ignore.FilterDescendantsInstances = { plane, box }
		local floor = Rooms.raycast(spot + Vector3.yAxis * 4, Vector3.yAxis * -40, ignore)
		local _, size = box:GetBoundingBox()
		box:PivotTo(CFrame.new(spot.X, (floor and floor.Position.Y or spot.Y) + size.Y / 2, spot.Z) * CFrame.Angles(0, yaw + math.rad(BOX.turn), 0))
	end
	-- The hangar's cork board (today's goals; tap: Missions) and pegboard (your plane's name, Health and Lift): HangarWalls.
	walls = require(script.Parent.HangarWalls).new(playerGui, {
		finished = FirstVisit.finished, onBench = FirstVisit.bench, bench = function() takeBench() end,
		goals = function() require(script.Parent.MenuController).show("missions", true) end,
		rewards = function() Report.offer("desk rewards", "tapped"); require(script.Parent.MenuController).show("playtime", true) end,
		shop = function() Report.offer("shop stall", "tapped"); require(script.Parent.MenuController).show("shop", true) end,
		pit = function() Report.offer("mechanic", "tapped"); openSheet() end,
		name = deskName, boxes = boxes,
		owns = function(id) return looks ~= nil and Looks.owns({ looks = looks }, id) end,
	})
	-- Where the toy mechanic is on the screen, as two corners in screen pixels (nil when he isn't in view). Read straight
	-- from the camera each time: kept as a frame inside the desk's own screen it sat beside him on a phone (Alan 2026-12-18).
	local function boxOf(pane)
		local camera = cover.Visible and workspace.CurrentCamera
		if not (pane and camera) then return nil end
		local low, high = Vector2.new(math.huge, math.huge), -Vector2.new(math.huge, math.huge)
		for corner = 0, 3 do
			local point = camera:WorldToViewportPoint(pane.CFrame * (Vector3.new(corner % 2 - 0.5, corner // 2 - 0.5, 0) * pane.Size))
			if point.Z <= 0 then return nil end -- (a corner just off a narrow screen still counts, as in `place`)
			low, high = low:Min(Vector2.new(point.X, point.Y)), high:Max(Vector2.new(point.X, point.Y))
		end
		return low, high
	end
	mechanicBox = function() return boxOf(walls.mechanic()) end
	stallBox = function() return boxOf(walls.stall()) end
	benchBox = function() return boxOf((walls.bench())) end
	Root:WaitForChild("ProfileView").OnClientEvent:Connect(function(profile)
		earned = profile ~= nil and Capsule.earned(profile.capsule)
		thanked = profile and profile.friends and profile.friends.thanked or 0
		walls.missions(profile and profile.missions)
		if profile and profile.presets then
			local changed = HttpService:JSONEncode(profile.presets) ~= HttpService:JSONEncode(presets or {})
			local dressed = HttpService:JSONEncode(profile.looks and profile.looks.worn or {}) ~= HttpService:JSONEncode(looks and looks.worn or {})
			presets, looks, upgrades = profile.presets, profile.looks, profile.upgrades
			if sheet and (dressed or changed and sheet.tab == "mine") then local sel = sheet.sel; showPhotos(); sheet.sel = sel; refresh() end
		end
	end)

	local self = {}
	local BUSY = { refold = "Folding...", repair = "Taping...", refill = "Refilling..." } -- the plane's Service (server DeskService)
	local lastMessage, messageAt = nil, -9 -- desk news ("Service complete", "Your new plane is folded") shows for 4 s
	-- Called by the HUD every 0.1 s: shown while the plane is in its hangar.
	function self.update(plane, visible)
		live = plane
		showBox(plane)
		-- (the hangar's furniture may never stop the rest: an error in it left this whole screen over the flight, 2026-12-29)
		local ok, why = pcall(walls.update, plane, visible)
		if not ok and why ~= self.told then self.told = why; warn("HangarWalls: " .. tostring(why)) end
		if Root:GetAttribute("DeskAway") then visible = false end -- (the Crash Course's three guns have the desk to themselves)
		Quick.sheet = sheet ~= nil
		if visible and not cover.Visible and FirstVisit.finished() > 1 then Report.offer("desk rewards", "seen"); Report.offer("desk invite", "seen") end
		cover.Visible = visible
		if not visible then closeSheet(); closeInvite(); return end
		-- Invite friends steps aside for the Pit stop sheet and the report card (its jar sat on it, 2026-12-19), and stays out of the tutorial's room.
		-- Nor in a first match (NewPilot): nothing to do there but fly; its first desk hides the plate too.
		local corner = not sheet and not Root:GetAttribute("TutorialRoom") and not Root:GetAttribute("WinnersMoment") and not player:GetAttribute("NewPilot") and not Root:GetAttribute("OneLitThing") and FirstVisit.finished() > 1
		anywhere.Visible, plate.Visible = Root:GetAttribute("FirstDesk") == true and not FirstVisit.asking(), not Root:GetAttribute("FirstDesk") and not Root:GetAttribute("HangarBreak") and (not Root:GetAttribute("OneLitThing") or Root:GetAttribute("OneLitThing") == "plane")
		tag.Visible, invite.Visible = corner, corner and canInvite
		if not (corner and canInvite) then closeInvite() end
		local skin = PlaneLooks.devSkin
		if skin ~= worn then
			worn = skin
			if sheet then local sel = sheet.sel; showPhotos(); sheet.sel = sel end
		end
		if sheet then refresh() end
		-- Repair: only while hurt, with how much health it gives back.
		local mended = Rules.repair(plane:GetAttribute("OriginalHealth"), plane:GetAttribute("MaxHealth"), plane:GetAttribute("Health"))
		local gain = mended and math.round(mended.restored) or 0
		repair.Visible = gain >= 1 or plane:GetAttribute("Service") == "repair" and plane:GetAttribute("ServiceBusy") == true
		if gain >= 1 then repair.Label.Text = "Repair +" .. gain end
		-- What the desk is doing. A tap still flies at once, the job done (DeskService; Alan 2026-12-23).
		-- (Refolding: the plane is still pressing flat or springing up on this screen, RefoldShow)
		local busy = plane:GetAttribute("ServiceBusy") and BUSY[plane:GetAttribute("Service")] or Root:GetAttribute("Refolding") and BUSY.refold
		plateWords.Text = busy or Touch.active() and "Tap or flick your plane to fly"
			or Input.PreferredInput == Enum.PreferredInput.Gamepad and "Press A to fly" or "Click or flick your plane to fly"
		plateWords.TextColor3 = busy and Color3.fromRGB(120, 112, 105) or PaperUI.INK
		local remaining = plane:GetAttribute("ProtectionRemaining") or 120
		plateSafe.Text = remaining <= 0 and "Safety used up" or string.format("Safe here %d s", math.ceil(remaining))
		plateSafe.TextColor3 = remaining <= 10 and Color3.fromRGB(200, 40, 30) or remaining <= 30 and Color3.fromRGB(200, 110, 20) or PaperUI.INK
		-- News shows for 4 s on a tape over the plane; the repair and refill say theirs on the plate (DeskCare).
		local message = plane:GetAttribute("Message")
		if message ~= lastMessage then lastMessage, messageAt = message, os.clock() end
		local job = plane:GetAttribute("ServiceBusy") and plane:GetAttribute("Service")
		note.Text = message or ""
		note.Visible = os.clock() - messageAt < 4 and message ~= nil and message ~= "" and job ~= "repair" and job ~= "refill" and not Root:GetAttribute("FirstDesk") and not Root:GetAttribute("OneLitThing")
		notePaper.Visible = note.Visible
	end
	return self
end

return DeskHangar
