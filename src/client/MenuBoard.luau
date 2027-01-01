-- Main menu as a classroom bulletin board (Alan's approved concept: assets/references/ui-concepts/main-menu.png).
local TweenService = game:GetService("TweenService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local UIAssets = require(Root.Shared.UIAssets)
local Art = UIAssets.mainmenu
local PaperUI = require(script.Parent.PaperUI)
local TreasureMap = require(script.Parent.TreasureMap)
local InviteFriends = require(script.Parent.InviteFriends)
local ClassBoard = require(script.Parent.ClassBoard)
local WhatsNew = require(script.Parent.WhatsNew)
local Schedule = require(Root.Shared.ClassSchedule)
local ChestArtwork = require(script.Parent.ChestArtwork)
local GiftLayout = require(script.Parent.GiftCalendarLayout)
local Economy = require(Root.Shared.EconomyRules)
local EconomyConfig = require(Root.Generated.Economy)
local Board = {}

-- The day's clock: "6h 12m", minutes only under an hour (rounded up: never "0m" while the day still runs).
local function timeLeft(seconds)
	local minutes = math.max(0, math.ceil(seconds / 60))
	return minutes < 60 and minutes .. "m" or ("%dh %dm"):format(minutes // 60, minutes % 60)
end

-- actions = { play, duel, hangar, settings, tutorial, prestige, shop (Studio only, may be nil), missions, emotes, rewards, chests }
function Board.new(playerGui, actions)
	local cover, sheet = PaperUI.screen(playerGui, "MenuBoard", Art.bg)
	local image, button = PaperUI.image, PaperUI.button
	local pieces = {
		image(sheet, "Drawing1", Art.drawing1, 105, 180, 390, 400, -4),
		image(sheet, "Drawing2", Art.drawing2, 165, 610, 450, 380, 3),
		image(sheet, "Title", Art.title, 450, 105, 1010, 340, -1),
	}
	-- The quick profile card, the "student ID" (Alan 2026-12-04, ProfileCard), in the stats note's place; a little lower
	-- than the note was (room under the alphabet strip, level with the drawing on the left), the same on PC and phone.
	-- The classroom photo gives up its place on a PC too (it already did on a phone): the strips sit under the card.
	-- Drawn 15% bigger (Alan 2026-12-04), growing down and to the right from its top-left corner, so it stays clear of
	-- the title and the paper plane.
	local ProfileCard = require(script.Parent.ProfileCard)
	local CARD_X, CARD_Y = 1460, 215
	local card = ProfileCard.new(sheet, CARD_X, CARD_Y)
	table.insert(pieces, card.frame)

	local buttons = Instance.new("Frame")
	buttons.Name, buttons.BackgroundTransparency, buttons.Size = "Buttons", 1, UDim2.fromOffset(PaperUI.W, PaperUI.H)
	buttons.Parent = sheet
	-- Play answers at once (Alan 2026-10-28: no sign a tap landed, so players tap again and again): "Starting..." for
	-- a moment, and while a room move is made (Routing). The server's message (a move that failed twice) shows above the title.
	local play, playIt, pressedAt = nil, nil, -9 -- (playIt: the day's card's "Play it", the same button to the player)
	local function starting(on)
		play.Label.Text = on and "Starting..." or "Play"
		playIt.Label.Text = on and "Starting..." or "Play it"
	end
	local function pressPlay()
		pressedAt = os.clock(); starting(true)
		task.delay(3, function() if os.clock() - pressedAt >= 3 and not game:GetService("Players").LocalPlayer:GetAttribute("Routing") then starting(false) end end)
		actions.play()
	end
	play = button(buttons, "Play", Art.strip.yellow, "Play", 690, 445, 540, 140, -1, pressPlay, 100)
	table.insert(pieces, play)
	-- On a torn slip of its own (2026-12-22: over the title's edge it was unreadable), the Gift Calendar's, already loaded.
	local torn = GiftLayout.pieces.torn5
	local slip = image(buttons, "MessageSlip", UIAssets.dailygift.sheets[torn.sheet], 561, 12, 798, 96, -0.6)
	slip.ImageRectOffset, slip.ImageRectSize = Vector2.new(torn.rx, torn.ry), Vector2.new(torn.pw, torn.ph)
	local moving = PaperUI.words(slip, "MenuMessage", "", 39, 20, 720, 54, 30)
	moving.TextXAlignment, moving.TextScaled = Enum.TextXAlignment.Center, true
	-- Duel in Play's shadow (0.5 beta update, .planning/beta-05/01-main-menu.jpg); Settings went down beside Feedback.
	local duel = button(buttons, "Duel", Art.strip.red, "Duel", 710, 600, 500, 120, 1, actions.duel, 84)
	table.insert(pieces, duel)
	table.insert(pieces, button(buttons, "Hangar", Art.strip.blue, "Hangar", 710, 735, 500, 120, -1, actions.hangar))
	table.insert(pieces, button(buttons, "Tutorial", Art.strip.green, "Tutorials", 715, 870, 490, 120, 0.5, actions.tutorial))
	local settings = button(buttons, "Settings", Art.strip.green, "Settings", 735, 1003, 214, 69, 1, actions.settings, 34)
	table.insert(pieces, settings)
	PaperUI.phone(settings.Label, { TextSize = 46 })
	-- The Crash Course's tag on Training (Alan 2026-12-24), once its offer was answered no: its chest and two words. The tag starts it.
	do
		local tag = Instance.new("TextButton")
		tag.Name, tag.Text, tag.AutoButtonColor, tag.BackgroundTransparency, tag.Visible = "CrashTag", "", false, 1, false
		tag.AnchorPoint, tag.Position, tag.Size, tag.Rotation, tag.Parent = Vector2.new(0.5, 0.5), UDim2.fromOffset(1334, 934), UDim2.fromOffset(236, 92), 3, buttons
		require(script.Parent.TornPaper).dress(tag, "tagGold", 1)
		require(script.Parent.ChestArtwork).picture(image(tag, "Chest", "", 14, 8, 80, 80), require(Root.Shared.LooksRules).chest(require(Root.Generated.Economy).crash_course.chest))
		local words = PaperUI.words(tag, "Words", "2 minutes,\n1 chest", 98, 12, 138, 72, 29)
		words.TextWrapped = true
		tag.Activated:Connect(actions.crash)
		Root:WaitForChild("ProfileView").OnClientEvent:Connect(function(profile)
			local lessons = type(profile) == "table" and profile.lessons
			tag.Visible = type(lessons) == "table" and lessons.tipCrash == true and not lessons.crash
		end)
	end
	-- Feedback (Alan 2026-12-19: "a small one"): under Training beside Settings, the size of the strips under the profile card.
	local feedback = button(buttons, "Feedback", Art.strip.blue, "Feedback", 971, 1003, 214, 69, -1, actions.feedback, 34)
	table.insert(pieces, feedback)
	PaperUI.phone(feedback.Label, { TextSize = 46 })
	-- A small phone draws the sheet at a third: 130 tall is a 46-point tap there (ScreenCheck asks 44).
	for _, name in { "Duel", "Hangar", "Tutorial" } do PaperUI.phone(buttons[name], { Size = UDim2.fromOffset(500, 130) }) end
	-- Shop, Missions, Emotes, Rewards, and Boosts under them: strips two by two under the profile card, as wide as the card together
	-- (Alan's sketch 2026-12-04; before, a phone had one column of big strips). The art keeps its own 180 x 46 shape in
	-- the box; the box is a little taller to take taps.
	local STRIP_W, STRIP_H, STRIP_Y = 214, 69, CARD_Y + ProfileCard.H + 10
	for _, s in {
		{ "Shop", Art.strip.yellow, 0, 0, 2 }, { "Emotes", Art.strip.green, 1, 0, -2 },
		{ "Missions", Art.strip.blue, 0, 1, 2 }, { "Rewards", Art.strip.red, 1, 1, -2 },
		{ "Codes", Art.strip.green, 0, 2, -2 }, { "Boosts", Art.strip.yellow, 1, 2, 2 }, -- (Boosts: Alan 2026-12-19. Codes: straight to the shop's Codes page, 2026-12-30)
	} do
		local name, art, col, row, tilt = table.unpack(s)
		local action = actions[string.lower(name)]
		if action then
			local strip = button(buttons, name, art, name, CARD_X + col * (STRIP_W + 9), STRIP_Y + row * (STRIP_H + 2), STRIP_W, STRIP_H, tilt, action, 34)
			table.insert(pieces, strip)
			PaperUI.phone(strip.Label, { TextSize = 46 })
		end
	end
	-- The chests (Alan 2026-12-04): the four chests in one, on a yellow Chests strip between the plane and the strips; a
	-- count of earned chests waiting on its lid. It hops and thuds as if something inside wants out, the lid bumping up a
	-- crack at each landing (.planning/board-chest/preview-hop.mp4); silent (Alan). Both halves of its picture: shut, bumped.
	-- Both 95 higher than first drawn (Alan 2026-12-07): room for the Free chest under them.
	local CW, CH = 200, 187
	local feet = UDim2.fromOffset(1232 + CW / 2, 633 + CH)
	local chest = Instance.new("ImageButton")
	chest.Name, chest.Image, chest.BackgroundTransparency, chest.AnchorPoint = "Chest", Art.boardChest, 1, Vector2.new(0.5, 1)
	chest.ImageRectSize, chest.Position, chest.Size, chest.Parent = Vector2.new(512, 479), feet, UDim2.fromOffset(CW, CH), buttons
	table.insert(pieces, chest)
	local chestsStrip = button(buttons, "Chests", Art.strip.yellow, "Chests", 1232, 805, 200, 69, 2, function() actions.chests() end, 34)
	table.insert(pieces, chestsStrip)
	PaperUI.phone(chestsStrip.Label, { TextSize = 46 })
	chest.Activated:Connect(function() actions.chests() end)
	PaperUI.tapArea(chest).Activated:Connect(function() actions.chests() end)
	local badge = Instance.new("Frame") -- a red count on the lid's corner (a number, not colour alone)
	badge.Name, badge.AnchorPoint, badge.Position, badge.Size = "Count", Vector2.new(0.5, 0.5), UDim2.fromScale(0.85, 0.14), UDim2.fromOffset(40, 40)
	badge.BackgroundColor3, badge.Visible, badge.ZIndex, badge.Parent = Color3.fromRGB(214, 60, 52), false, 3, chest
	Instance.new("UICorner", badge).CornerRadius = UDim.new(0.5, 0)
	local ring = Instance.new("UIStroke", badge)
	ring.Color, ring.Thickness, ring.ApplyStrokeMode = Color3.fromRGB(255, 246, 226), 3, Enum.ApplyStrokeMode.Border
	local countText = Instance.new("TextLabel")
	countText.Name, countText.BackgroundTransparency, countText.Size, countText.FontFace = "Number", 1, UDim2.fromScale(1, 1), PaperUI.font
	countText.TextSize, countText.TextColor3, countText.ZIndex, countText.Parent = 31, Color3.new(1, 1, 1), 4, badge
	local numberEdge = Instance.new("UIStroke", countText)
	numberEdge.Color, numberEdge.Thickness = PaperUI.INK, 1.5
	local waiting = 0
	local function hop(height)
		local start = os.clock()
		while chest.Parent do
			local t = os.clock() - start
			if t > 0.45 then break end
			local lift, squash, turn, lid = 0, 0, 0, false
			if t < 0.14 then lift = height * (1 - (1 - t / 0.14) ^ 2) -- up
			elseif t < 0.26 then lift = height * (1 - ((t - 0.14) / 0.12) ^ 2) -- down
			else -- the thud: squashed, a shake, the lid bumped up a crack
				local u = (t - 0.26) / 0.19
				squash, turn, lid = 1 - u, 3 * math.sin(u * math.pi * 3) * (1 - u), u < 0.6
			end
			chest.Position = feet - UDim2.fromOffset(0, lift)
			chest.Size = UDim2.fromOffset(CW * (1 + 0.07 * squash), CH * (1 - 0.12 * squash))
			chest.Rotation, chest.ImageRectOffset = turn, Vector2.new(lid and 512 or 0, 0)
			task.wait()
		end
		chest.Position, chest.Size, chest.Rotation, chest.ImageRectOffset = feet, UDim2.fromOffset(CW, CH), 0, Vector2.zero
	end
	local shownAt = 0 -- (no hop while the board's pieces pop in)
	cover:GetPropertyChangedSignal("Visible"):Connect(function() shownAt = os.clock() end)
	task.spawn(function() -- two hops, then a rest: every 3 s while chests wait, every 10 s with none
		while chest.Parent do
			task.wait(waiting > 0 and 3 or 10)
			if cover.Visible and os.clock() - shownAt > 1.5 then hop(26); hop(14) end
		end
	end)

	-- The Free chest (Alan 2026-12-07, his pick C of three looks, .planning/free-chest/looks-close.jpg; the decision
	-- docs/decisions/2026-12-07-reminders-box-timing-and-free-chest.md): under Chests, the Paper trail chest in slowly
	-- turning rays with a pulsing FREE! burst, a green "Join our group" strip and the reasons on a torn plate, clear of
	-- the Training strip and the friends tag. The rays are light from behind the chest, so they show over the strip and
	-- the plate (Alan). Any tap: Roblox's join box for the group; once the server has paid its chest it opens as a
	-- trail (the chest prize Alan OK'd, nothing else over the menu), and the piece is gone for good (InviteFriends.hasGroup). The same on a phone,
	-- a little bigger, the friends tag moved aside for it (Alan). Studio: the dev menu's Free chest shows it again and
	-- pays a chest on the tap (a Studio player is usually a member).
	local free = Instance.new("Frame") -- its pieces in its own units, from its top-left corner on the sheet
	free.Name, free.BackgroundTransparency, free.Visible, free.Parent = "FreeChest", 1, false, buttons
	free.Position, free.Size = UDim2.fromOffset(1206, 866), UDim2.fromOffset(366, 184)
	local freeScale = Instance.new("UIScale")
	freeScale.Parent = free
	PaperUI.onPhone(function(phone) freeScale.Scale = phone and 1.15 or 1 end)
	local isStudio = game:GetService("RunService"):IsStudio()
	-- When the server's chest arrives (one more Paper chest in stock) the board opens it as a trail. A tap while one is
	-- on its way does nothing; after 20 s with no chest a tap tries again.
	local asked, paperStock = nil, 0 -- (asked: the Paper chests in stock at the tap)
	local joinStrip
	-- While it waits the strip says so (Alan's list 2026-12-12, "greyed buttons say why": taps did nothing, wordlessly).
	local function checking(on) joinStrip.Label.Text = on and "Checking..." or "Join our group" end
	local function join()
		if asked then return end
		local before = paperStock
		-- (the dev test skips Roblox's join box: Studio can't join, and its box hides from screenshots while it waits)
		local dev = isStudio and workspace:GetAttribute("DevFreeChest")
		if dev or InviteFriends.joinGroup() then
			asked = before;checking(true)
			if dev then Root.RoundAction:FireServer("groupJoined", true) end -- (what the join box's yes sends; true: Studio's again)
			task.delay(20, function() if asked == before then asked = nil;checking(false) end end)
		end
	end
	local catch = Instance.new("TextButton") -- (taps on the chest, the rays and the plate)
	catch.Name, catch.Text, catch.BackgroundTransparency, catch.AutoButtonColor = "Catch", "", 1, false
	catch.Size, catch.Parent = UDim2.new(0, 132, 1, 0), free -- (the chest only: the Codes strip lies beside it)
	catch.Activated:Connect(join)
	-- Drawn in this order: the strip and the plate, then the rays over them, the chest, the burst on top.
	joinStrip = button(free, "Join", Art.strip.green, "Join our group", 106, 78, 254, 72, 1, join, 38) -- (under the Codes strip)
	-- The plate: one of the Gift Calendar's hand-torn plates, at its own shape (never stretched).
	local torn = require(script.Parent.GiftCalendarLayout).pieces.torn4
	local why = image(free, "Why", UIAssets.dailygift.sheets[torn.sheet], 4, 150, 46 * torn.w / torn.h, 46, -1)
	why.ImageRectOffset, why.ImageRectSize, why.ScaleType = Vector2.new(torn.rx, torn.ry), Vector2.new(torn.pw, torn.ph), Enum.ScaleType.Stretch
	local whyWords = PaperUI.words(why, "Words", "Ideas · Feedback · News", 0, 0, 1, 1, 25)
	whyWords.Size, whyWords.TextXAlignment = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center
	-- A phone has Codes and Boosts lower, so the strip too; the plate's words were too small to read there.
	PaperUI.onPhone(function(phone) why.Visible = not phone end)
	PaperUI.phone(joinStrip, { Position = joinStrip.Position + UDim2.fromOffset(0, 30) })
	local rays = image(free, "Rays", UIAssets.shop.rays, 2, 21, 128, 128, 0)
	local freeChest = ChestArtwork.picture(image(free, "TrailChest", "", 6, 31, 108, 108, -4), { id = "trail_paper" })
	local burst = image(free, "Burst", UIAssets.shop.burstNew, 12, 4, 84, 60, 8) -- (clear of the strip at its biggest)
	local freeWord = PaperUI.loud(PaperUI.words(burst, "Free", "FREE!", 0, 0, 84, 60, 23))
	freeWord.Size, freeWord.TextXAlignment = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center
	for _, piece in { freeChest, joinStrip, why } do table.insert(pieces, piece) end
	task.spawn(function() -- the rays turn; every 3 s the burst swells and settles
		local start = os.clock()
		while free.Parent do
			if free.Visible and cover.Visible then
				local t = os.clock() - start
				local swell = 1 + 0.12 * math.sin(math.pi * math.min(t % 3 / 0.5, 1))
				rays.Rotation, burst.Size = t * 24 % 360, UDim2.fromOffset(84 * swell, 60 * swell)
			end
			game:GetService("RunService").RenderStepped:Wait()
		end
	end)
	if isStudio then
		workspace:GetAttributeChangedSignal("DevFreeChest"):Connect(function() if workspace:GetAttribute("DevFreeChest") then free.Visible = true end end)
	end

	-- The friends tag (FriendsTag, Alan 2026-11-30): under the strips (bigger on a phone).
	local friendsTag = require(script.Parent.FriendsTag).new(sheet)
	friendsTag.Size, friendsTag.Position, friendsTag.Rotation = UDim2.fromOffset(173, 60), UDim2.fromOffset(CARD_X + STRIP_W * 1.5 + 9, STRIP_Y + 3 * (STRIP_H + 2) + 36), -1
	-- (on a phone it sits lower, under Rewards, leaving room for the Free chest drawn bigger there)
	PaperUI.phone(friendsTag, { Size = UDim2.fromOffset(220, 77), Position = UDim2.fromOffset(1790, 1030) })
	table.insert(pieces, friendsTag)
	-- Rewards opens the Treasure Map; a red "!" hops on it while a prize waits there.
	if actions.rewards then TreasureMap.notify(buttons.Rewards, 30, 64) end
	if actions.boosts then require(script.Parent.BoostsScreen).count(buttons.Boosts, 36, 64) end -- how many boosts you have
	-- (a phone: lower, or its tap area lies over the lower half of Rewards)
	for i, name in { "Codes", "Boosts" } do
		if buttons:FindFirstChild(name) then PaperUI.phone(buttons[name], { Position = UDim2.fromOffset(CARD_X + STRIP_W * (i - 0.5) + 9 * (i - 1), 950) }) end
	end

	-- The day's card (.planning/beta-05/01-main-menu.jpg): there only while the server names a mode (Today). It hangs where
	-- the drawing was, and the friends note moves down and shrinks a little under it. A tap on it: the Class Schedule.
	local dayCard = ClassBoard.box(sheet, "DayCard", 75, 145, 420, 520, -1.5)
	dayCard.Visible = false
	if UIAssets.day.dayCard then
		require(script.Parent.DayArt).put(dayCard, "Paper", "dayCard", 0, 0, 420, 520)
	else
		ClassBoard.paper(dayCard, "Back", "redBoard", 0, 0, 0, 420, 520)
		ClassBoard.paper(dayCard, "Front", "board", 1, 16, 14, 388, 492)
	end
	local whole = Instance.new("TextButton")
	whole.Name, whole.Text, whole.BackgroundTransparency, whole.Size, whole.ZIndex, whole.Parent = "Open", "", 1, UDim2.fromScale(1, 1), 2, dayCard
	whole.Activated:Connect(ClassBoard.open)
	local todayWord = ClassBoard.words(ClassBoard.paper(dayCard, "Today", "tagRed", 0, 50, 28, 320, 80, -2), "TODAY", 20, 0, 280, 80, 62)
	todayWord.TextColor3 = Color3.new(1, 1, 1)
	PaperUI.blackOutline(todayWord)
	local dayPicture
	local dayName = ClassBoard.words(dayCard, "", 34, 356, 352, 62, 54)
	local clock = ClassBoard.paper(dayCard, "Time", "row", 2, 139, 272, 142, 84, 2)
	clock.ZIndex = 4
	image(clock, "Alarm", UIAssets.targets["alarm-clock"], 48, 4, 46, 46).ZIndex = 3
	local clockWords = ClassBoard.words(clock, "", 8, 46, 126, 44, 38)
	playIt = button(dayCard, "PlayIt", Art.strip.green, "Play it", 45, 420, 330, 84, -1, pressPlay, 60)
	playIt.ZIndex = 5
	image(dayCard, "PinLeft", UIAssets.hud.pinRed, 26, -16, 46, 46).ZIndex = 4
	image(dayCard, "PinRight", UIAssets.hud.pinBlue, 348, -16, 46, 46).ZIndex = 4
	local drawingScale = Instance.new("UIScale")
	drawingScale.Parent = pieces[2]
	local shownMode
	local placeNote -- (below)
	local function day()
		local mode = Root:GetAttribute("Today")
		if not Schedule.NAMES[mode] then mode = nil end
		if mode then
			clockWords.Text = timeLeft((Root:GetAttribute("NextDayAt") or 0) - workspace:GetServerTimeNow())
			clock.Visible = Root:GetAttribute("NextDayAt") ~= nil
		end
		if mode == shownMode then return end
		shownMode = mode
		if dayPicture then dayPicture:Destroy(); dayPicture = nil end
		if mode then
			dayPicture = ClassBoard.picture(dayCard, mode, 50, 116, 320, 158)
			dayName.Text = Schedule.NAMES[mode]
		end
		dayCard.Visible, pieces[1].Visible = mode ~= nil, mode == nil
		drawingScale.Scale = mode and 0.85 or 1 -- (the drawing that stands in for the note where nobody can be invited)
		pieces[2].Position = mode and UDim2.fromOffset(285, 868) or UDim2.fromOffset(390, 800)
		placeNote()
	end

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
	inviteNote.ZIndex = 2 -- (its back, turned over, lies over the day's card)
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
		local phone, under = PaperUI.isPhone(), shownMode ~= nil -- (under the day's card: lower and smaller)
		return toBack and UDim2.fromOffset(BACK_W, BACK_H) or UDim2.fromOffset(430, 441),
			toBack and (phone and UDim2.fromOffset(520, 540) or UDim2.fromOffset(400, 560))
				or under and UDim2.fromOffset(285, 868) or UDim2.fromOffset(390, phone and 818 or 820.5),
			toBack and -1 or 3, toBack and (phone and 1.65 or 1.15) or under and 0.88 or (phone and 1.15 or 1)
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
		require(script.Parent.Audio).opened("paper") -- the note turned over, and turned back (its close is animated too)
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
	placeNote = function() show(false) end
	for _, name in { "Today", "NextDayAt" } do Root:GetAttributeChangedSignal(name):Connect(day) end
	day()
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

	-- The pages over the menu lead back to its buttons; they go when the board does.
	ClassBoard.play = pressPlay
	WhatsNew.menu, WhatsNew.duel = cover, actions.duel
	function WhatsNew.card() -- the profile card swells twice: there is the rank
		local grow = card.frame:FindFirstChildOfClass("UIScale")
		TweenService:Create(grow, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 1, true), { Scale = ProfileCard.SCALE * 1.18 }):Play()
	end
	cover:GetPropertyChangedSignal("Visible"):Connect(function()
		if not cover.Visible then ClassBoard.close(); WhatsNew.close() end
	end)

	local self = { frame = cover, plane = plane, pin = pin } -- (plane, pin: the gift moment flies this plane, GiftMoment)
	function self.update(player, profile)
		card.update(profile)
		day()
		-- Each chest in its own colours once that many invited friends have opened theirs; until then a plain grey chest
		-- shape (the Paper chest's picture, greyed), so a filled one stands out. The chests repeat (Alan 2026-11-30): the
		-- note shows this round's, a full round staying full until the next friend starts the next.
		local thanked = Economy.inviterChestIndex(profile and profile.friends and profile.friends.thanked or 0)
		for i, c in inviteChests do
			ChestArtwork.picture(c, { id = i <= thanked and EconomyConfig.friends.inviter_chests[i] or "paper" })
			c.ImageColor3, c.ImageTransparency = i <= thanked and Color3.new(1, 1, 1) or Color3.fromRGB(125, 125, 125), i <= thanked and 0 or 0.35
		end
		local stock = profile and profile.chests and profile.chests.stock or {}
		paperStock = stock.paper or 0
		if asked and paperStock > asked then -- the group's chest came: open it as a trail (ProfileView shows the prize)
			asked = nil;checking(false)
			if isStudio then workspace:SetAttribute("DevFreeChest", nil) end
			Root.RoundAction:FireServer("openChest", { chest = "trail_paper", opened = profile.chests.opened, source = "earned" })
		end
		free.Visible = asked ~= nil or profile ~= nil and InviteFriends.hasGroup(profile) or isStudio and workspace:GetAttribute("DevFreeChest") == true
		waiting = 0
		for _, n in stock do waiting += n end
		badge.Visible, countText.Text = waiting > 0, waiting > 9 and "9+" or tostring(waiting)
		local routing = player:GetAttribute("Routing") == true
		moving.Text = player:GetAttribute("MenuMessage") or ""
		slip.Visible = moving.Text ~= ""
		if routing then starting(true) elseif os.clock() - pressedAt >= 3 then starting(false) end
	end
	return self
end

return Board
