-- The clothesline vote between two matches (docs/plan/COME-BACK-TOMORROW-PLAN.md, "The clothesline vote"; .planning/beta-05/08,
-- 07, 07b): the server's VoteView hung across the top of the hangar. Only the cards take taps.
-- start(playerGui, here): here() = true while you sit at your desk in the break between two matches.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local P = require(script.Parent.PaperPieces)
local ScreenFit = require(script.Parent.ScreenFit)
local DayArt = require(script.Parent.DayArt)
local LightMode = require(script.Parent.LightMode)
local Quick = require(script.Parent.QuickLaunch)
local ChooseMode = require(script.Parent.ChooseMode)

local VoteLine = {}
local K, MODES = P.K, ChooseMode.MODES
local W, GAP = 240, 18 -- a card's width and the room between two (concept pixels, as everything here)
local ROPE, SAG = Rect.new(48, 32, 976, 72), 40 -- the line's picture without its two end pins (pixels from its own corner row), and how far its middle hangs
local STAY, LATE = 1.2, 4 -- seconds: the chosen card stays; "the match after this" is up
local ME = tostring(game:GetService("Players").LocalPlayer.UserId)

local function holder(parent, name, w, h, anchorY)
	local frame = Instance.new("Frame")
	frame.Name, frame.BackgroundTransparency, frame.AnchorPoint = name, 1, Vector2.new(0.5, anchorY or 0)
	frame.Size, frame.Parent = UDim2.fromOffset(w * K, h * K), parent
	return frame
end

-- The clothespin a card hangs by.
local function pin(card)
	local art = DayArt.put(card, "Pin", "clothespin", (W / 2 - 22) * K, -40 * K, 44 * K, 78 * K)
	art.ZIndex = 5
	if art.Image ~= "" then return end
	art.BackgroundTransparency, art.BackgroundColor3 = 0, Color3.fromRGB(214, 160, 90)
	art.Position, art.Size = UDim2.fromOffset(W / 2 * K, -2 * K), UDim2.fromOffset(20 * K, 66 * K)
	Instance.new("UICorner", art).CornerRadius = UDim.new(0, 6)
	ChooseMode.dot(art, "Spring", Color3.fromRGB(120, 120, 125), 9, 30, 12)
end

local function makeCard(line, mode, today, tapped)
	local card = holder(line, "Card_" .. mode, W, 300)
	local back = P.card(card, "Back", 1, 0, 0, W, 300, tapped)
	ChooseMode.tint(back, MODES[mode][3])
	P.card(back, "Paper", 2, 11, 11, W - 11, 289)
	local patch = P.card(back, "Patch", 3, 24, 24, W - 24, 164)
	ChooseMode.tint(patch, MODES[mode][3]:Lerp(Color3.new(1, 1, 1), 0.45))
	ChooseMode.picture(back, mode, 42, 36, W - 42, 156).ZIndex = 2
	local name = P.strip(back, "Name", "yellow", 18, 168, W - 18, 228)
	P.say(name, "Words", MODES[mode][1], 8, 0, W - 44, 60, MODES[mode][1]:find("\n") and 21 or 26, true)
	pin(card)
	local made = { frame = card, back = back, heads = {}, scale = Instance.new("UIScale") }
	made.scale.Parent = card
	if today then
		local label = P.strip(back, "Today", "red", 0, 12, 98, 52, -6) -- (clear of the clothespin)
		label.ZIndex = 3
		local words = P.say(label, "Words", "TODAY", 6, 0, 92, 40, 20, true)
		words.TextColor3 = Color3.new(1, 1, 1)
		PaperUI.blackOutline(words)
	end
	if mode == "CHOOSE" then
		local price = P.strip(back, "Price", "green", 40, 234, W - 40, 282)
		local _, row = P.row(price, "Price", 0, 0, W - 80, 48, { { picture = P.ROBUX, w = 30 }, { "?", 28 } })
		made.price = row[2]
		return made
	end
	-- Who voted: at most four round heads, "+3" for the rest, and the number under them.
	for i = 1, 4 do
		local head = PaperUI.image(back, "Head" .. i, "", 0, 226 * K, 26 * K, 26 * K)
		head.BackgroundTransparency, head.BackgroundColor3, head.ZIndex = 0, Color3.fromRGB(255, 248, 232), 2
		Instance.new("UICorner", head).CornerRadius = UDim.new(0.5, 0)
		made.heads[i] = head
	end
	made.more = P.say(back, "More", "", 0, 224, 40, 254, 19, true)
	made.votes = P.say(back, "Votes", "", 22, 248, W - 22, 276, 22, true)
	-- Your own vote: a green check, not colour alone.
	local check = ChooseMode.dot(back, "Check", Color3.fromRGB(60, 175, 50), W - 30, 30, 52)
	for i, stroke in { { 18, 30, 16, 45 }, { 31, 25, 30, -50 } } do -- { x, y, length, turn }
		local bar = Instance.new("Frame")
		bar.Name, bar.AnchorPoint, bar.BorderSizePixel, bar.BackgroundColor3, bar.ZIndex = "Tick" .. i, Vector2.new(0.5, 0.5), 0, Color3.new(1, 1, 1), 4
		bar.Position, bar.Size, bar.Rotation, bar.Parent = UDim2.fromOffset(stroke[1] * K, stroke[2] * K), UDim2.fromOffset(stroke[3] * K, 8 * K), stroke[4], check
	end
	made.check = check
	return made
end

local function fillCard(card, data)
	if card.price then card.price.Text = ChooseMode.price(); return false end
	local voters = data.votes or {}
	local shown, mine = math.min(#voters, 4), false
	for _, id in voters do mine = mine or tostring(id) == ME end
	local x = (W - shown * 33 - (#voters > 4 and 40 or 0)) / 2
	for i, head in card.heads do
		head.Visible = i <= shown
		if i <= shown then
			head.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(voters[i]) .. "&w=48&h=48"
			head.Position = UDim2.fromOffset((x + (i - 1) * 33 + 15) * K, 239 * K)
		end
	end
	card.more.Visible = #voters > 4
	card.more.Text, card.more.Position = "+" .. (#voters - 4), UDim2.fromOffset((x + 4 * 33) * K, 224 * K)
	card.votes.Text = #voters .. (#voters == 1 and " vote" or " votes")
	card.check.Visible = mine
	return mine
end

local function build(playerGui, tapped)
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "VoteLine", true, false, 6, false -- over the desk's tap-to-fly
	gui.ScreenInsets, gui.ZIndexBehavior, gui.Parent = Enum.ScreenInsets.None, Enum.ZIndexBehavior.Sibling, playerGui
	local ui = { gui = gui, cards = {}, list = {} }

	ui.line = holder(gui, "Line", 1100, 340)
	-- (it runs on past both sides of the screen: its ends never show, Alan 2027-01-01; `fit` gives its width)
	local rope = DayArt.put(ui.line, "Rope", "clothesline", 0, 0, 1, 1)
	rope.ScaleType, rope.AnchorPoint = Enum.ScaleType.Stretch, Vector2.new(0.5, 0)
	rope.ImageRectOffset += Vector2.new(ROPE.Min.X - 8, ROPE.Min.Y)
	rope.ImageRectSize = Vector2.new(ROPE.Width, ROPE.Height)
	ui.rope = rope

	ui.heading = holder(gui, "Heading", 540, 64, 0.5)
	local words = P.strip(ui.heading, "Words", "cream", 0, 4, 390, 60, -0.6)
	P.say(words, "Words", "Vote for next round", 10, 0, 380, 56, 30, true)
	local timer = P.strip(ui.heading, "Timer", "yellow", 398, 4, 540, 60, 0.8)
	P.fit(P.pic(timer, "Clock", Assets.shop.iconClockStar, 10, 8, 50, 48))
	ui.timer = timer
	ui.seconds = P.say(timer, "Words", "", 50, 0, 136, 56, 30, true)

	-- "Next: Gold Rush, picked by Mia", and "The match after this" for your own.
	ui.note = holder(gui, "Note", 460, 230, 0.5)
	local back = P.card(ui.note, "Back", 1, 0, 0, 460, 230)
	ChooseMode.tint(back, Color3.fromRGB(255, 200, 40))
	P.card(back, "Paper", 2, 14, 14, 446, 216)
	local top = P.strip(back, "Top", "red", 70, 26, 390, 78, -1)
	ui.top = P.say(top, "Words", "", 14, 0, 306, 52, 28, true)
	ui.top.TextColor3 = Color3.new(1, 1, 1)
	PaperUI.blackOutline(ui.top)
	ui.mode = P.say(back, "Mode", "", 30, 84, 430, 154, 52, true)
	ui.who = P.say(back, "Who", "", 30, 156, 430, 200, 28, true)
	for _, x in { 30, 430 } do ChooseMode.dot(ui.note, "Pin", Color3.fromRGB(235, 185, 30), x, 26, 30) end

	ui.scales = {}
	for _, piece in { ui.line, ui.heading, ui.note } do
		ui.scales[piece] = Instance.new("UIScale")
		ui.scales[piece].Parent = piece
	end

	function ui.hang(view)
		local modes = {}
		for _, data in view.cards do table.insert(modes, data.mode) end
		local key = table.concat(modes, ",") .. "|" .. tostring(view.day)
		if key ~= ui.key then
			ui.key = key
			for _, card in ui.cards do card.frame:Destroy() end
			ui.cards, ui.list = {}, {}
			for i, mode in modes do
				if not MODES[mode] then continue end
				local card = makeCard(ui.line, mode, mode == view.day, function() tapped(mode) end)
				card.x = (550 + (i - (#modes + 1) / 2) * (W + GAP)) * K
				ui.cards[mode] = card
				table.insert(ui.list, card)
			end
		end
		for _, data in view.cards do
			local card = ui.cards[data.mode]
			if card then
				-- (yours hangs a little lower and bigger)
				local mine = fillCard(card, data)
				card.scale.Scale = mine and 1.06 or 1
				local off = card.x / K - 550
				local up = SAG * (off / (ui.half or 700)) ^ 2 -- (the line is higher towards its ends)
				card.frame.Position, card.frame.Rotation = UDim2.fromOffset(card.x, ((mine and 40 or 28) - up) * K), 0
				card.frame.Visible = true
			end
		end
	end

	-- Everything but the chosen card drops off the line.
	function ui.drop(chosen)
		for i, card in ui.list do
			if card ~= ui.cards[chosen] then
				TweenService:Create(card.frame, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
					{ Position = UDim2.fromOffset(card.x, 1400 * K), Rotation = i % 2 == 0 and 25 or -25 }):Play()
			end
		end
	end

	return ui
end

-- Sizes for this screen: four cards side by side under Roblox's bar (phone 844 x 390 and PC 1280 x 720 alike).
local function fit(ui, clock)
	local view, bar = ScreenFit.view(), GuiService.TopbarInset
	if view == ui.view and bar == ui.bar and clock == ui.clock then return end
	ui.view, ui.bar, ui.clock = view, bar, clock
	ui.timer.Visible, ui.heading.TimerShadow.Visible = clock, clock
	local f = math.min(view.X / 1400, view.Y / 660) -- screen points a concept pixel
	for _, scale in ui.scales do scale.Scale = f / K end
	ui.half = view.X / f / 2 + 20
	ui.rope.Position, ui.rope.Size = UDim2.new(0.5, 0, 0, -34 * K), UDim2.fromOffset(ui.half * 2 * K, 62 * K)
	local high = bar.Height > 0 and bar.Height or 58
	ui.line.Position = UDim2.new(0.5, 0, 0, bar.Min.Y + high + 22 * f)
	-- The heading sits in the top bar, clear of the Menu button (MenuController: 180 wide, 92 on a phone).
	local menu = bar.Min.X + 10 + (PaperUI.isPhone() and 92 or 180) + 8
	ui.heading.Position = UDim2.fromOffset(math.max(view.X / 2 + (clock and 0 or 75 * f), menu + 270 * f), bar.Min.Y + high / 2)
	ui.note.Position = UDim2.fromScale(0.5, 0.45)
end

function VoteLine.start(playerGui, here)
	local choose = ChooseMode.start(playerGui)
	local ui, view, step
	local ending, done -- os.clock the chosen card goes; the vote has been shown to its end
	local late, told = nil, {} -- your pick that has to wait: { mode, place, till }; modes already said
	local written, seconds -- what the note and the clock say now

	local function tapped(mode)
		if ending or not (view and view.open) then return end
		if mode == "CHOOSE" then choose.open(view) else Root.RoundAction:FireServer("vote", mode) end
	end

	local function frame()
		local at = here() == true
		choose.step(view, at)
		local on = at and not Root:GetAttribute("OverlayOpen") and not Root:GetAttribute("Showroom") and not Quick.sheet and not Root:GetAttribute("MenuView")
		local now = os.clock()
		if ending and (now >= ending or not at) then ending, done = nil, true end

		-- Paid, but another goes first: said once.
		if on and view and not late then
			for _, pick in view.mine or {} do
				if pick.place >= 2 and not told[pick.mode] then
					told[pick.mode], late = true, { mode = pick.mode, place = pick.place, till = now + LATE }
					break
				end
			end
		end
		if late and now >= late.till then late = nil end

		local note = on and (late or view and view.picked)
		local cards = on and not note and (ending or view and view.open and not done and #(view.cards or {}) > 0)
		if not ui then
			if not (note or cards) then return end
			ui = build(playerGui, tapped)
			if view and view.open then ui.hang(view) end
		end
		fit(ui, view ~= nil and view.endsAt ~= nil)
		ui.gui.Enabled = not not (note or cards)
		ui.note.Visible, ui.line.Visible = not not note, not not cards
		ui.heading.Visible = not not cards and not ending
		if note then
			if note == written then return end
			written = note
			local mode = MODES[note.mode]
			ui.top.Text = late and (late.place == 2 and "The match after this" or "In " .. late.place .. " matches") or "Next"
			ui.mode.Text = mode and mode[1]:gsub("\n", " ") or note.mode
			ui.who.Text = late and "your pick" or "picked by " .. tostring(note.name)
		elseif cards and not ending then
			local left = math.ceil(math.max(0, (view.endsAt or 0) - workspace:GetServerTimeNow()))
			if left ~= seconds then seconds, ui.seconds.Text = left, left .. "s" end
			if not LightMode.on() then
				for i, card in ui.list do card.frame.Rotation = math.sin(now * 1.6 + i) * 0.9 end
			end
		end
	end

	local function run()
		if step then return end
		step = RunService.Heartbeat:Connect(function()
			frame()
			if view or ending or choose.isOpen() then return end
			step:Disconnect()
			step, late = nil, nil
			if ui then ui.gui.Enabled = false end
		end)
	end

	task.spawn(function()
		Root:WaitForChild("VoteView").OnClientEvent:Connect(function(new)
			view = new
			if view and view.open then
				done, ending = false, nil
				if ui then ui.hang(view) end
			elseif view and view.chosen and not view.picked and not done and not ending and ui and ui.line.Visible and ui.gui.Enabled then
				-- The vote closed: the chosen card stays a moment, the others drop.
				ending = os.clock() + STAY
				if view.cards and #view.cards > 0 then ui.hang(view) end
				ui.drop(view.chosen)
			end
			local waits = {}
			for _, pick in view and view.mine or {} do waits[pick.mode] = true end
			if view then
				for mode in told do if not waits[mode] then told[mode] = nil end end
			end
			if view then run() end
		end)
	end)
end

return VoteLine
