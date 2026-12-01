-- Main menu as a classroom bulletin board (Alan's approved concept: assets/references/ui-concepts/main-menu.png).
local TweenService = game:GetService("TweenService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local UIAssets = require(Root.Shared.UIAssets)
local Art = UIAssets.mainmenu
local PaperUI = require(script.Parent.PaperUI)
local TreasureMap = require(script.Parent.TreasureMap)
local InviteFriends = require(script.Parent.InviteFriends)
local ChestArtwork = require(script.Parent.ChestArtwork)
local Economy = require(Root.Shared.EconomyRules)
local EconomyConfig = require(Root.Generated.Economy)
local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
local HOLD_SECONDS = 2
local Board = {}

-- actions = { play, hangar, settings, tutorial, prestige, shop (Studio only, may be nil), missions, emotes, rewards }
function Board.new(playerGui, actions)
	local cover, sheet = PaperUI.screen(playerGui, "MenuBoard", Art.bg)
	local image, button = PaperUI.image, PaperUI.button
	local pieces = {
		image(sheet, "Drawing1", Art.drawing1, 105, 180, 390, 400, -4),
		image(sheet, "Drawing2", Art.drawing2, 165, 610, 450, 380, 3),
		image(sheet, "Photo", Art.photo, 1290, 610, 520, 390, 2), -- (a little smaller: the friends tag sits under it)
		image(sheet, "Title", Art.title, 450, 105, 1010, 340, -1),
	}
	-- The stats card drawn at 80% (Alan 2026-11-18: its words fit comfortably), its top kept under the alphabet strip,
	-- so Shop and Missions stack under it above the photo (measured on the real art: 15, 15 and 25 sheet pixels apart).
	local CARD_SCALE = 0.8
	local card = image(sheet, "StatsCard", Art.card, 1465, 63, 370, 470, 3)
	local cardScale = Instance.new("UIScale")
	cardScale.Scale, cardScale.Parent = CARD_SCALE, card
	local stats = PaperUI.words(card, "Stats", "", 70, 70, 290, 380, 44)
	stats.TextYAlignment, stats.LineHeight = Enum.TextYAlignment.Top, 1.15
	table.insert(pieces, card)
	local levelBar = require(script.Parent.LevelBar).new(card, 56, 282, 280, 27)
	-- Phones: the level words were 8-10 points (then 12-13 on a small phone: 40 is 14 points there, ScreenCheck); these
	-- sizes are before the card's 80%, so they still come out at 40.
	PaperUI.phone(card.Level, { TextSize = 50, Size = UDim2.fromOffset(200, 43) })
	PaperUI.phone(card.XPCount, { TextSize = 50 })
	PaperUI.phone(card.NextUnlock, { TextSize = 50 })

	local buttons = Instance.new("Frame")
	buttons.Name, buttons.BackgroundTransparency, buttons.Size = "Buttons", 1, UDim2.fromOffset(PaperUI.W, PaperUI.H)
	buttons.Parent = sheet
	-- Play answers at once (Alan 2026-10-28: no sign a tap landed, so players tap again and again): "Starting..." for
	-- a moment, and while a room move is made (Routing) the server's message shows above it.
	local play, pressedAt = nil, -9
	play = button(buttons, "Play", Art.strip.yellow, "Play", 690, 445, 540, 140, -1, function()
		pressedAt = os.clock(); play.Label.Text = "Starting..."
		task.delay(3, function() if os.clock() - pressedAt >= 3 and not game:GetService("Players").LocalPlayer:GetAttribute("Routing") then play.Label.Text = "Play" end end)
		actions.play()
	end, 100)
	table.insert(pieces, play)
	local moving = PaperUI.words(buttons, "MenuMessage", "", 600, 395, 720, 46, 30)
	moving.TextXAlignment, moving.TextScaled = Enum.TextXAlignment.Center, true
	table.insert(pieces, button(buttons, "Hangar", Art.strip.blue, "Hangar", 710, 600, 500, 120, 1, actions.hangar))
	table.insert(pieces, button(buttons, "Settings", Art.strip.green, "Settings", 710, 735, 500, 120, -1, actions.settings))
	table.insert(pieces, button(buttons, "Tutorial", Art.strip.red, "Training", 715, 870, 490, 120, 0.5, actions.tutorial))
	-- A small phone draws the sheet at a third: 130 tall is a 46-point tap there (ScreenCheck asks 44).
	for _, name in { "Hangar", "Settings", "Tutorial" } do PaperUI.phone(buttons[name], { Size = UDim2.fromOffset(500, 130) }) end
	-- Shop, Missions, Emotes, Rewards: four small strips two by two under the stats card and centred on it (its middle
	-- is x 1650), Shop and Missions reaching a little past its left edge and clear of the paper plane (Alan 2026-11-28;
	-- they were three 200 x 54 strips in one column). 180 x 46 is the strip's own shape.
	-- Phones (Alan 2026-11-28, .planning/playtime/phone-main-menu-big-strips.jpg): 64 x 16 points there, their tap areas
	-- over each other. So one column of 420 x 107 strips under the card in the last number's order, 137 apart (46-point
	-- taps that never overlap on an iPhone-size screen), words 72 like Hangar's share of its strip; the photo gives up
	-- its place. A PC and a tablet keep the two by two. Then a little smaller, 380 x 96 and 122 apart (44-point taps
	-- that meet on an iPhone-size screen), so the friends tag fits under them (Alan 2026-11-30).
	for _, s in {
		{ "Shop", Art.strip.yellow, 1466, 481, 3, 1 }, { "Emotes", Art.strip.green, 1654, 481, -2, 3 },
		{ "Missions", Art.strip.blue, 1466, 537, 3, 2 }, { "Rewards", Art.strip.red, 1654, 537, -2, 4 },
	} do
		local name, art, x, y, tilt, row = table.unpack(s)
		local action = actions[string.lower(name)]
		if action then
			local strip = button(buttons, name, art, name, x, y, 180, 46, tilt, action, 28)
			table.insert(pieces, strip)
			PaperUI.phone(strip, { Size = UDim2.fromOffset(380, 96), Position = UDim2.fromOffset(1676, 448 + row * 122) })
			PaperUI.phone(strip.Label, { TextSize = 64 })
		end
	end
	-- The friends tag (FriendsTag, Alan 2026-11-30): under the photo on a PC, under the strips on a phone.
	local friendsTag = require(script.Parent.FriendsTag).new(sheet)
	friendsTag.Size, friendsTag.Position, friendsTag.Rotation = UDim2.fromOffset(150, 52), UDim2.fromOffset(1550, 1040), -1
	PaperUI.phone(friendsTag, { Size = UDim2.fromOffset(240, 84), Position = UDim2.fromOffset(1676, 1032) })
	table.insert(pieces, friendsTag)
	PaperUI.phone(pieces[3], { Visible = false }) -- the photo
	-- Rewards opens the Treasure Map; a red "!" hops on it while a prize waits there.
	if actions.rewards then TreasureMap.notify(buttons.Rewards, 30, 64) end
	-- Prestige (docs/systems/economy-and-shop.md): a button on the stats card at max level, then a confirm sheet that
	-- says what goes and what stays; holding the button for two seconds confirms, so it can't happen by accident.
	local prestigeButton = button(card, "Prestige", Art.strip.red, "Prestige", 60, 400, 250, 56, -2, function() end, 32)
	-- a finger-sized strip on a phone (44+ points on a small one; sizes before the card's 80%)
	PaperUI.phone(prestigeButton, { Size = UDim2.fromOffset(375, 160) })
	PaperUI.phone(prestigeButton.Label, { TextSize = 52 })
	local confirm = Instance.new("Frame")
	confirm.Name, confirm.BackgroundColor3, confirm.BackgroundTransparency = "PrestigeConfirm", Color3.fromRGB(20, 14, 8), 0.45
	confirm.Size, confirm.Visible, confirm.ZIndex, confirm.Parent = UDim2.fromOffset(PaperUI.W, PaperUI.H), false, 5, sheet
	local note = image(confirm, "Note", Art.card, 640, 120, 640, 813, 1) -- the stats card's paper, same shape
	local text = PaperUI.words(note, "Text", "", 125, 120, 470, 470, 34)
	text.TextWrapped, text.TextYAlignment, text.LineHeight = true, Enum.TextYAlignment.Top, 1.1
	local hold = button(note, "Hold", Art.strip.red, "Hold to prestige", 95, 620, 300, 90, -1, function() end, 34)
	local holdFill = Instance.new("Frame")
	holdFill.Name, holdFill.BackgroundColor3, holdFill.BackgroundTransparency, holdFill.BorderSizePixel = "Fill", Color3.fromRGB(255, 255, 255), 0.55, 0
	holdFill.Size, holdFill.Parent = UDim2.fromScale(0, 1), hold
	local cancel = button(note, "Cancel", Art.strip.green, "Cancel", 410, 628, 170, 80, 2, function() confirm.Visible = false end, 32)
	PaperUI.phone(hold, { Size = UDim2.fromOffset(300, 128) }); PaperUI.phone(cancel, { Size = UDim2.fromOffset(170, 128) }) -- 44+ point taps
	local holding = 0
	local function press()
		holding += 1
		local mine, started = holding, os.clock()
		while holding == mine and confirm.Visible do
			local done = (os.clock() - started) / HOLD_SECONDS
			holdFill.Size = UDim2.fromScale(math.min(done, 1), 1)
			if done >= 1 then confirm.Visible = false; actions.prestige(); break end
			task.wait()
		end
		holdFill.Size = UDim2.fromScale(0, 1)
	end
	local function release() holding += 1 end
	for _, target in { hold, hold.Hit } do -- (Hit: its phone tap area, PaperUI.button)
		target.MouseButton1Down:Connect(press)
		target.MouseButton1Up:Connect(release)
		target.MouseLeave:Connect(release)
	end
	local shown = { profile = nil }
	prestigeButton.Activated:Connect(function()
		local profile = shown.profile; if not profile then return end
		local starter, lost = Economy.starterOwnership(Catalog), 0
		for id in pairs(profile.ownership or {}) do if not starter[id] then lost += 1 end end
		local next = (game.Players.LocalPlayer:GetAttribute("Prestige") or 0) + 1
		text.Text = string.format("Prestige to rank %d?\n\nGoes: your level (back to 1) and %d part%s you own. Earn or buy them again.\n\n"
			.. "Stays: your %d Paper, cosmetics, boosts and stats.\n\nYou get: a rank %d star and a prestige-only prize.",
			next, lost, lost == 1 and "" or "s", game.Players.LocalPlayer:GetAttribute("Paper") or 0, next)
		confirm.Visible = true
	end)

	-- Bring a friend (Alan 2026-11-30, his pick of three: docs/decisions/2026-11-30-bring-friends.md): a pinned note in the
	-- bottom-left drawing's place: what you get, the chests you get (inviter_chests, each filling in as a friend you
	-- invited opens theirs) and an Invite strip (Roblox's invite window). Where Roblox says you can't invite, the drawing.
	-- Tapping the note (or its "See how it works" strip, in the old line's place) flips it over (Alan's pick C): the back,
	-- drawn bigger so its words read on a phone, says how it works, with Invite at the bottom and an X to turn it back.
	local inviteNote = image(sheet, "InviteNote", UIAssets.range.tag, 175, 600, 430, 441, 3)
	inviteNote.ScaleType = Enum.ScaleType.Stretch -- (squashed by the flip; both sides keep the art's own shape, 998 x 1024)
	local flip -- (below)
	local function side(name, w, h)
		local frame = Instance.new("Frame")
		frame.Name, frame.BackgroundTransparency, frame.Size, frame.Parent = name, 1, UDim2.fromOffset(w, h), inviteNote
		local catch = Instance.new("TextButton") -- the whole side flips it; its strips sit on top
		catch.Name, catch.Text, catch.BackgroundTransparency, catch.Size, catch.Parent = "Flip", "", 1, UDim2.fromScale(1, 1), frame
		catch.Activated:Connect(function() flip() end)
		return frame
	end
	local front = side("Front", 430, 441)
	-- (under the paper's own pin)
	local inviteTitle = PaperUI.loud(PaperUI.words(front, "Title", "Bring a friend!", 30, 92, 370, 52, 46))
	inviteTitle.TextXAlignment = Enum.TextXAlignment.Center
	local howButton = button(front, "HowItWorks", Art.strip.blue, "See how it works", 55, 146, 320, 48, -1, function() flip() end, 28)
	local inviteChests = {}
	for i in EconomyConfig.friends.inviter_chests do
		inviteChests[i] = image(front, "Chest" .. i, "", 40 + (i - 1) * 72, 200, 70, 70)
	end
	local inviteButton = button(front, "Invite", Art.strip.green, "Invite", 25, 290, 380, 90, -1, InviteFriends.invite, 56)
	-- The back: the steps, each friend's chest in order (in their colours), that it starts again, the friends' +10%.
	local BACK_W, BACK_H = 600, 615
	local back = side("Back", BACK_W, BACK_H)
	back.Visible = false
	local backTitle = PaperUI.loud(PaperUI.words(back, "Title", "How it works", 40, 108, 520, 50, 44))
	local steps = PaperUI.words(back, "Steps", "1. Invite a friend who's new to the game\n2. They play one whole match"
		.. "\n3. They open their gift chest, you get yours", 55, 164, 490, 108, 28)
	steps.TextYAlignment, steps.TextWrapped = Enum.TextYAlignment.Top, true
	local chestsLine = PaperUI.words(back, "ChestsLine", "Each friend gives you the next chest:", 40, 276, 520, 34, 28)
	local chestCount = #EconomyConfig.friends.inviter_chests
	for i, id in EconomyConfig.friends.inviter_chests do
		ChestArtwork.picture(image(back, "Chest" .. i, "", (BACK_W - chestCount * 86 + 22) / 2 + (i - 1) * 86, 314, 64, 64), { id = id })
	end
	local again = PaperUI.words(back, "Again", "After 5 it starts again.", 40, 384, 520, 34, 28)
	local together = PaperUI.words(back, "Together", "Friends in your match: +10% Paper each (up to 5)", 60, 424, 480, 66, 28)
	together.TextWrapped = true
	for _, w in { backTitle, chestsLine, again, together } do w.TextXAlignment = Enum.TextXAlignment.Center end
	button(back, "Invite", Art.strip.green, "Invite", 120, 496, 360, 84, -1, InviteFriends.invite, 52)
	button(back, "Close", Art.boxRed, "X", 498, 66, 54, 54, 2, function() flip() end, 34)
	-- Phones (the board drawn at about a third): the note bigger, the title, the chests and a 44-point strip;
	-- the back bigger still (its words come out at about 17 points on a phone).
	local inviteScale = Instance.new("UIScale")
	inviteScale.Parent = inviteNote
	PaperUI.onPhone(function(phone) inviteScale.Scale = phone and 1.15 or 1 end)
	PaperUI.phone(inviteNote, { Position = UDim2.fromOffset(390, 818) })
	PaperUI.phone(inviteTitle, { TextSize = 60, Position = UDim2.fromOffset(20, 90), Size = UDim2.fromOffset(390, 68) })
	PaperUI.phone(howButton, { Size = UDim2.fromOffset(340, 58), Position = UDim2.fromOffset(215, 189) })
	PaperUI.phone(howButton.Label, { TextSize = 38 })
	for i, c in inviteChests do PaperUI.phone(c, { Size = UDim2.fromOffset(72, 72), Position = UDim2.fromOffset(71 + (i - 1) * 72, 256) }) end
	PaperUI.phone(inviteButton, { Size = UDim2.fromOffset(380, 100), Position = UDim2.fromOffset(215, 350) })
	PaperUI.phone(inviteButton.Label, { TextSize = 64 })
	-- The flip: the note squashes to an edge, then opens out as the other side (grown and moved up on the back), and
	-- taps just after it are ignored (a second tap would land on the new side: design-theory 2.6).
	local flipped, busy = false, false
	local function place(toBack) -- where each side rests: size, centre, tilt, scale
		local phone = PaperUI.isPhone()
		return toBack and UDim2.fromOffset(BACK_W, BACK_H) or UDim2.fromOffset(430, 441),
			toBack and (phone and UDim2.fromOffset(520, 540) or UDim2.fromOffset(400, 560)) or UDim2.fromOffset(390, phone and 818 or 820.5),
			toBack and -1 or 3, toBack and (phone and 1.65 or 1.15) or (phone and 1.15 or 1)
	end
	local function show(toBack)
		flipped, front.Visible, back.Visible = toBack, not toBack, toBack
		local size, position, rotation, scale = place(toBack)
		inviteNote.Size, inviteNote.Position, inviteNote.Rotation, inviteScale.Scale = size, position, rotation, scale
	end
	flip = function()
		if busy then return end
		busy = true
		local toBack = not flipped
		front.Visible, back.Visible = false, false
		local squash = TweenService:Create(inviteNote, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Size = UDim2.fromOffset(0, inviteNote.Size.Y.Offset) })
		squash:Play()
		squash.Completed:Wait()
		local size, position, rotation, scale = place(toBack)
		inviteNote.Size = UDim2.fromOffset(0, size.Y.Offset)
		local open = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(inviteNote, open, { Size = size, Position = position, Rotation = rotation }):Play()
		local grow = TweenService:Create(inviteScale, open, { Scale = scale })
		grow:Play()
		grow.Completed:Wait()
		show(toBack)
		task.delay(0.3, function() busy = false end)
	end
	-- Back to the front whenever the board hides or the screen changes size.
	cover:GetPropertyChangedSignal("Visible"):Connect(function() if not cover.Visible then show(false) end end)
	PaperUI.onPhone(function() show(false) end)
	inviteNote.Visible = false
	task.spawn(function()
		-- Studio can't send invites; it shows the note anyway so it can be checked there.
		local can = InviteFriends.canInvite() or game:GetService("RunService"):IsStudio()
		inviteNote.Visible, pieces[2].Visible = can, not can
	end)
	table.insert(pieces, inviteNote)

	PaperUI.popIn(cover, pieces)
	-- Each time the board shows, the plane flies in to its spot and only then is pinned (Alan 2026-10-17): a pushpin
	-- pops in on its nose (the plane picture has no pin of its own).
	local plane = image(sheet, "Plane", Art.plane, 1230, 443, 226, 195, 0)
	local pin = image(sheet, "PlanePin", UIAssets.hud.pinRed, 1415, 433, 34, 34, 0)
	local home, pinSize = plane.Position, pin.Size
	cover:GetPropertyChangedSignal("Visible"):Connect(function()
		if not cover.Visible then return end
		pin.Size, plane.Position, plane.Rotation = UDim2.fromOffset(0, 0), UDim2.fromOffset(-200, 760), 24
		local fly = TweenService:Create(plane, TweenInfo.new(1.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = home, Rotation = 0 })
		fly.Completed:Connect(function(state)
			if state == Enum.PlaybackState.Completed then
				TweenService:Create(pin, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = pinSize }):Play()
			end
		end)
		fly:Play()
	end)

	local self = { frame = cover, plane = plane, pin = pin } -- (plane, pin: the gift moment flies this plane, GiftMoment)
	function self.update(player, profile)
		local s = profile and profile.statistics or {}
		stats.Text = string.format("Paper %d\nPlanes downed %d\nWins %d\nMatches %d",
			player:GetAttribute("Paper") or 0, s.eliminations or 0, s.wins or 0, s.matches or 0)
		levelBar.set(profile and profile.xp or 0)
		shown.profile = profile
		-- Each chest in its own colours once that many invited friends have opened theirs; until then a plain grey chest
		-- shape (the Paper chest's picture, greyed), so a filled one stands out. The chests repeat (Alan 2026-11-30): the
		-- note shows this round's, a full round staying full until the next friend starts the next.
		local thanked = Economy.inviterChestIndex(profile and profile.friends and profile.friends.thanked or 0)
		for i, c in inviteChests do
			ChestArtwork.picture(c, { id = i <= thanked and EconomyConfig.friends.inviter_chests[i] or "paper" })
			c.ImageColor3, c.ImageTransparency = i <= thanked and Color3.new(1, 1, 1) or Color3.fromRGB(125, 125, 125), i <= thanked and 0 or 0.35
		end
		local level = Economy.levelForXP(math.floor((profile and profile.xp or 0) * 1000))
		prestigeButton.Visible = level == EconomyConfig.level_cap
			and (player:GetAttribute("Prestige") or 0) < (EconomyConfig.prestige_max or 10)
		if not prestigeButton.Visible then confirm.Visible = false end
		local routing = player:GetAttribute("Routing") == true
		moving.Text = player:GetAttribute("MenuMessage") or ""
		if routing then play.Label.Text = "Starting..." elseif os.clock() - pressedAt >= 3 then play.Label.Text = "Play" end
	end
	return self
end

return Board
