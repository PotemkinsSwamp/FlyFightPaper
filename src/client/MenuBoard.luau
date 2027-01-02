-- The main menu, the Launch Desk (Alan 2027-01-02, docs/plan/NEW-MENU.md, docs/decisions/2027-01-02-launch-desk.md): your own plane in
-- its hangar behind the screen (MenuDesk), and round its edges the paper buttons. Play throws that plane: one press, no second Launch.
-- Places are the approved pictures' own (docs/plan/menu-concepts): a PC's stage is 900 high, a phone's 780, and as wide as the screen;
-- every piece hangs from a corner, an edge or the middle, so no screen shape pulls them apart or cuts them off.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local UIAssets = require(Root.Shared.UIAssets)
local Art = UIAssets.mainmenu
local PaperUI = require(script.Parent.PaperUI)
local TreasureMap = require(script.Parent.TreasureMap)
local InviteFriends = require(script.Parent.InviteFriends)
local ClassBoard = require(script.Parent.ClassBoard)
local WhatsNew = require(script.Parent.WhatsNew)
local Guide = require(script.Parent.Guide)
local MenuDesk = require(script.Parent.MenuDesk)
local ProfileCard = require(script.Parent.ProfileCard)
local TornPaper = require(script.Parent.TornPaper)
local Ranks = require(Root.Shared.Ranks)
local Schedule = require(Root.Shared.ClassSchedule)
local ChestArtwork = require(script.Parent.ChestArtwork)
local GiftLayout = require(script.Parent.GiftCalendarLayout)
local Economy = require(Root.Shared.EconomyRules)
local EconomyConfig = require(Root.Generated.Economy)
local Board = {}

local STAGE = { pc = { w = 1580, h = 900 }, phone = { w = 1660, h = 780 } } -- the least width everything fits in, and the height
local INK, CREAM, NAVY, RED = PaperUI.INK, Color3.fromRGB(255, 248, 232), Color3.fromRGB(32, 52, 92), Color3.fromRGB(176, 28, 32)
-- The profile card's torn papers (ProfileCard): each with its soft shadow.
local PAPERS = { badge = { 0, 321, 726, 219 }, stat1 = { 0, 710, 376, 156 }, stat2 = { 382, 710, 376, 153 }, stat3 = { 0, 546, 376, 158 }, stat4 = { 382, 546, 376, 157 },
	photo = { 0, 0, 302, 315 }, sky = { 308, 0, 236, 234 } }

-- The day's clock: "6h 12m", minutes only under an hour (rounded up: never "0m" while the day still runs).
local function timeLeft(seconds)
	local minutes = math.max(0, math.ceil(seconds / 60))
	return minutes < 60 and minutes .. "m" or ("%dh %dm"):format(minutes // 60, minutes % 60)
end

-- { x, y, w, h } from the corner, edge or middle (ax, ay) of the stage.
local function place(ax, ay, r)
	return UDim2.new(ax, r[1] + r[3] / 2, ay, r[2] + r[4] / 2), UDim2.fromOffset(r[3], r[4])
end
local function put(piece, ax, ay, pc, phone)
	local at, size = place(ax, ay, pc)
	PaperUI.set(piece, { Position = at, Size = size })
	if phone then
		local there, big = place(ax, ay, phone)
		PaperUI.phone(piece, { Position = there, Size = big })
	end
	return piece
end
local function cut(label, name)
	local r = PAPERS[name]
	label.Image, label.ScaleType = UIAssets.profile.pieces1, Enum.ScaleType.Stretch
	label.ImageRectOffset, label.ImageRectSize = Vector2.new(r[1], r[2]), Vector2.new(r[3], r[4])
	return label
end
-- A picture inside a button, by shares of it (it grows with the button under the pointer): its middle, and its height; `shape` wide to high.
local function inside(piece, x, y, h, shape)
	piece.AnchorPoint, piece.Position, piece.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(x, y), UDim2.fromScale(h * shape, h)
	piece.SizeConstraint, piece.ZIndex = Enum.SizeConstraint.RelativeYY, 2
	return piece
end
local function picture(parent, name, id, x, y, h, shape, turn)
	return inside(PaperUI.image(parent, name, id, 0, 0, 1, 1, turn), x, y, h, shape or 1)
end

-- The small pictures no sheet has (a cart, a gear, a friend, the play mark), drawn from plain shapes in our ink, 100 units square.
local function drawing(parent, name, x, y, h)
	local holder = inside(Instance.new("Frame"), x, y, h, 1)
	holder.Name, holder.BackgroundTransparency, holder.Parent = name, 1, parent
	return function(cx, cy, w, tall, colour, round, turn, edge)
		local f = Instance.new("Frame")
		f.BorderSizePixel, f.BackgroundColor3, f.AnchorPoint, f.Rotation = 0, colour, Vector2.new(0.5, 0.5), turn or 0
		f.Position, f.Size, f.ZIndex, f.Parent = UDim2.fromScale(cx / 100, cy / 100), UDim2.fromScale(w / 100, tall / 100), 2, holder
		if round then
			local corner = Instance.new("UICorner")
			corner.CornerRadius, corner.Parent = UDim.new(round, 0), f
		end
		if edge then
			local line = Instance.new("UIStroke")
			line.Color, line.Thickness, line.Parent = INK, edge, f
		end
		return f
	end, holder
end
local DRAW = {
	cart = function(parent, x, y, h)
		local draw, holder = drawing(parent, "Picture", x, y, h)
		draw(14, 14, 24, 9, INK, 0.5, 4); draw(31, 42, 9, 62, INK, 0.5, -14); draw(61, 75, 58, 9, INK, 0.5)
		draw(62, 42, 64, 42, INK, 0.16); draw(62, 42, 52, 30, Color3.fromRGB(52, 170, 236), 0.1)
		for _, cx in { 46, 80 } do draw(cx, 90, 19, 19, INK, 0.5); draw(cx, 90, 8, 8, CREAM, 0.5) end
		picture(holder, "Star", UIAssets.results.goldStar, 0.62, 0.42, 0.27, 152 / 142).ZIndex = 3
	end,
	gear = function(parent, x, y, h)
		local draw = drawing(parent, "Picture", x, y, h)
		for i = 0, 3 do draw(50, 50, 20, 98, INK, 0.2, i * 45) end
		draw(50, 50, 74, 74, INK, 0.5); draw(50, 50, 28, 28, CREAM, 0.5)
	end,
	friend = function(parent, x, y, h)
		local draw = drawing(parent, "Picture", x, y, h)
		local blue, green = Color3.fromRGB(38, 120, 190), Color3.fromRGB(44, 140, 70)
		draw(36, 76, 62, 44, blue, 0.42, 0, 2); draw(36, 30, 40, 40, blue, 0.5, 0, 2)
		draw(88, 46, 34, 11, green, 0.3); draw(88, 46, 11, 34, green, 0.3)
	end,
	-- Two halves, each a box cut from corner to corner by a hard see-through step; an ink one under a cream one.
	play = function(parent, x, y, h)
		local _, holder = drawing(parent, "Picture", x, y, h)
		for i, each in { { INK, 1, 0 }, { Color3.fromRGB(255, 252, 244), 0.72, -0.045 } } do
			for half = 0, 1 do
				local w, tall = 0.9 * each[2], 0.5 * each[2]
				local f = Instance.new("Frame")
				f.BorderSizePixel, f.BackgroundColor3, f.AnchorPoint = 0, each[1], Vector2.new(0, half == 0 and 1 or 0)
				f.Position, f.Size, f.ZIndex, f.Parent = UDim2.fromScale(0.5 - w / 2 + each[3], 0.5 + (half == 0 and 0.012 or -0.012)), UDim2.fromScale(w, tall), 1 + i, holder
				local step = Instance.new("UIGradient")
				step.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.497, 0), NumberSequenceKeypoint.new(0.503, 1), NumberSequenceKeypoint.new(1, 1) })
				step.Rotation, step.Parent = (half == 0 and -1 or 1) * math.deg(math.atan2(w, tall)), f
			end
		end
	end,
}

-- Words in a button, by shares of it: its middle and its size. size: the letters' height on a PC's stage, and a phone's.
local function label(button, text, x, y, w, h, size, phoneSize, colour)
	local words = PaperUI.loud(PaperUI.words(button, "Words", text, 0, 0, 10, 10, size))
	words.AnchorPoint, words.Position, words.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(x, y), UDim2.fromScale(w, h)
	words.TextXAlignment, words.ZIndex = Enum.TextXAlignment.Center, 3
	if colour then words.TextColor3 = colour end
	PaperUI.fitWords(words, function() return button.Size.X.Offset * w end)
	if phoneSize then PaperUI.phone(words, { TextSize = phoneSize }) end
	return words
end

-- actions = { play, duel, hangar, settings, tutorial, crash, shop (may be nil), missions, emotes, rewards, boosts, codes (may be nil), chests }
function Board.new(playerGui, actions)
	local player = Players.LocalPlayer
	local isStudio = RunService:IsStudio()
	local cover, sheet = PaperUI.screen(playerGui, "MenuBoard", {}, 1)
	cover.BackgroundColor3 = Color3.fromRGB(150, 105, 60) -- (what shows until the plane stands there: below)
	-- A soft dark edge at the top and the foot, so the papers stand off the bright room.
	for i, turn in { 90, -90 } do
		local shade = Instance.new("Frame")
		shade.Name, shade.BorderSizePixel, shade.BackgroundColor3, shade.ZIndex = "Shade", 0, Color3.fromRGB(17, 11, 5), 0
		shade.AnchorPoint, shade.Position, shade.Size = Vector2.new(0, i - 1), UDim2.fromScale(0, i - 1), UDim2.fromScale(1, 0.24)
		local fade = Instance.new("UIGradient")
		fade.Transparency, fade.Rotation, fade.Parent = NumberSequence.new(0.5, 1), turn, shade
		shade.Parent = cover
	end
	-- The stage: in the sheet (which waits out of sight for its pictures), but at its own scale and the screen's own shape.
	local stage = Instance.new("Frame")
	stage.Name, stage.BackgroundTransparency, stage.AnchorPoint, stage.Position = "Stage", 1, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	local stageScale = Instance.new("UIScale")
	stageScale.Parent, stage.Parent = stage, sheet
	local groups = {}
	for _, name in { "Top", "Left", "Right", "Bottom" } do
		local group = Instance.new("Frame")
		group.Name, group.BackgroundTransparency, group.Size, group.Parent = name, 1, UDim2.fromScale(1, 1), stage
		groups[name] = group
	end
	local pieces = {}
	local pictures = {} -- what does a small gesture when its turn comes (below)
	local function button(group, name, paper, ax, ay, pc, phone, tilt, press)
		local made = PaperUI.button(groups[group], name, "", "", 0, 0, pc[3], pc[4], tilt, press)
		made.Label.Visible = false
		if PAPERS[paper] then cut(made, paper) end
		put(made, ax, ay, pc, phone)
		if not PAPERS[paper] then TornPaper.dress(made, paper, #pieces % 4) end
		table.insert(pieces, made)
		return made
	end

	-- Top left: who you are. A press unfolds it into the whole card (below).
	local unfold
	local badge = button("Top", "Profile", "badge", 0, 0, { 205, 6, 352, 116 }, { 286, 6, 366, 126 }, -1, function() unfold(true) end)
	cut(picture(badge, "Sky", "", 0.155, 0.5, 0.56), "sky")
	local face = picture(badge, "Face", "", 0.155, 0.53, 0.5)
	cut(picture(badge, "Photo", "", 0.155, 0.5, 0.78, 302 / 315), "photo")
	local name = label(badge, player.DisplayName, 0.57, 0.34, 0.5, 0.4, 56, 60)
	name.TextXAlignment = Enum.TextXAlignment.Left
	local rank = inside(Ranks.badge(1, 0), 0.365, 0.66, 0.34, 1)
	rank.Parent = badge
	local level = label(badge, "", 0.62, 0.67, 0.38, 0.36, 42, 44, NAVY)
	level.TextXAlignment = Enum.TextXAlignment.Left
	local arrow = drawing(badge, "Arrow", 0.885, 0.52, 0.3)
	arrow(32, 50, 56, 15, NAVY, 0.5, 40); arrow(68, 50, 56, 15, NAVY, 0.5, -40)
	task.spawn(function()
		local ok, id = pcall(Players.GetUserThumbnailAsync, Players, math.max(player.UserId, 1), Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		if ok then face.Image = id end
	end)

	-- Top middle: today's mode, there only while the server names one (Today). A tap: the Class Schedule.
	local today = button("Top", "Today", "stat2", 0.5, 0, { -195, 3, 390, 126 }, { -207, 3, 414, 126 }, 1, ClassBoard.open)
	today.Visible = false
	label(today, "TODAY", 0.5, 0.3, 0.3, 0.3, 38, 42, RED)
	local clock = label(today, "", 0.76, 0.3, 0.26, 0.3, 36, 38, NAVY)
	local dayName = label(today, "", 0.63, 0.63, 0.58, 0.44, 58, 62)
	local shownMode, dayPicture
	local function day()
		local mode = Root:GetAttribute("Today")
		if not Schedule.NAMES[mode] then mode = nil end
		if mode then clock.Text = Root:GetAttribute("NextDayAt") and timeLeft(Root:GetAttribute("NextDayAt") - workspace:GetServerTimeNow()) or "" end
		if mode == shownMode then return end
		shownMode, today.Visible = mode, mode ~= nil
		if dayPicture then dayPicture:Destroy(); dayPicture = nil end
		if mode then
			dayPicture = ClassBoard.picture(today, mode, 0, 0, 100, 76)
			dayPicture.ScaleType = Enum.ScaleType.Fit
			inside(dayPicture, 0.18, 0.48, 0.66, 1.25)
			dayName.Text = Schedule.NAMES[mode]
		end
	end

	-- Top right: your Paper, Codes, and Settings (Feedback and What's New are in there).
	local purse = put(cut(PaperUI.image(groups.Top, "Paper", "", 0, 0, 10, 10, -1), "stat1"), 1, 0, { -532, 11, 223, 104 }, { -566, 13, 241, 112 })
	table.insert(pieces, purse)
	picture(purse, "Picture", UIAssets.shop.iconPaperSmall, 0.22, 0.48, 0.52, 626 / 476)
	local paper = label(purse, "0", 0.62, 0.48, 0.5, 0.6, 56, 60)
	if actions.codes then
		local codes = button("Top", "Codes", "stat4", 1, 0, { -312, 11, 210, 104 }, { -328, 13, 227, 112 }, 1, actions.codes)
		picture(codes, "Picture", UIAssets.shop.tabTicket, 0.23, 0.48, 0.34, 1.9)
		label(codes, "Codes", 0.63, 0.48, 0.46, 0.6, 54, 58)
	end
	local settings = button("Top", "Settings", "board", 1, 0, { -94, 20, 77, 77 }, { -100, 21, 83, 83 }, -2, actions.settings)
	DRAW.gear(settings, 0.5, 0.49, 0.68)

	-- The two columns: a picture over its word.
	local TILE = { pc = { h = 124, top = 176, step = 148, edge = 31 }, phone = { h = 129, top = 165, step = 147, edge = 30 } }
	local function tile(group, title, row, tilt, press, paperName, size)
		local function rect(t)
			local w = t.h * 1.07
			return { group == "Left" and t.edge or -t.edge - w, t.top + (row - 1) * t.step, w, t.h }
		end
		local made = button(group, title, paperName or "board", group == "Left" and 0 or 1, 0, rect(TILE.pc), rect(TILE.phone), tilt, press)
		label(made, title, 0.5, 0.78, 0.9, 0.3, size or 48, (size or 48) + 2)
		return made
	end
	if actions.shop then DRAW.cart(tile("Left", "Shop", 1, 1.6, actions.shop, "goldBoard"), 0.5, 0.37, 0.52) end
	local hangar = tile("Left", "Hangar", 2, -1.5, actions.hangar)
	picture(hangar, "Plane", Art.plane, 0.54, 0.33, 0.44, 226 / 195)
	picture(hangar, "Wrench", UIAssets.deskMenu.wrench, 0.5, 0.45, 0.4, 1.3, -8)
	picture(tile("Left", "Emotes", 3, 1.5, actions.emotes), "Picture", Art.smiley, 0.5, 0.37, 0.48)
	local missions = tile("Right", "Missions", 1, -1.6, actions.missions, nil, 44)
	picture(missions, "Board", UIAssets.ingame.clipboard, 0.5, 0.37, 0.56, 0.78, 6)
	picture(missions, "Star", UIAssets.results.goldStar, 0.51, 0.4, 0.26, 152 / 142, 6)
	local rewards = tile("Right", "Rewards", 2, 1.5, actions.rewards)
	picture(rewards, "Picture", UIAssets.shop.iconGiftBox, 0.5, 0.37, 0.56)
	TreasureMap.notify(rewards, 42, 46) -- the red "!" hops while a prize or a gift waits there

	-- The chests: a count of what waits; the chest hops as if something inside wants out, its lid bumping at each landing. Silent (Alan).
	local chests = tile("Right", "Chests", 3, -1.5, function() actions.chests() end)
	local chest = picture(chests, "Chest", Art.boardChest, 0.5, 0.64, 0.56, 512 / 479)
	chest.ImageRectSize, chest.AnchorPoint = Vector2.new(512, 479), Vector2.new(0.5, 1)
	local FEET, CHEST = chest.Position, chest.Size
	local count = PaperUI.bang(chests, 42, 46)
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
			chest.Position = FEET - UDim2.fromScale(0, lift)
			chest.Size = UDim2.fromScale(CHEST.X.Scale * (1 + 0.07 * squash), CHEST.Y.Scale * (1 - 0.12 * squash))
			chest.Rotation, chest.ImageRectOffset = turn, Vector2.new(lid and 512 or 0, 0)
			task.wait()
		end
		chest.Position, chest.Size, chest.Rotation, chest.ImageRectOffset = FEET, CHEST, 0, Vector2.zero
	end
	local shownAt = 0 -- (no hop while the pieces pop in)
	task.spawn(function() -- two hops, then a rest: every 3 s while chests wait, every 10 s with none
		while chest.Parent do
			task.wait(waiting > 0 and 3 or 10)
			if cover.Visible and os.clock() - shownAt > 1.5 then hop(0.1); hop(0.05) end
		end
	end)

	-- The Free chest for joining our group (Alan 2026-12-07, docs/decisions/2026-12-07-reminders-box-timing-and-free-chest.md), beside
	-- Chests: the trail chest in slowly turning rays with a pulsing FREE! and a green strip. Any tap: Roblox's join box; once the
	-- server has paid its chest it opens as a trail, and the piece is gone for good (InviteFriends.hasGroup).
	local free = Instance.new("Frame")
	free.Name, free.BackgroundTransparency, free.Visible, free.Parent = "FreeChest", 1, false, groups.Right
	free.AnchorPoint, free.Size = Vector2.new(1, 0.5), UDim2.fromOffset(366, 160)
	local freeScale = Instance.new("UIScale")
	freeScale.Parent = free
	PaperUI.onPhone(function(phone)
		local t = phone and TILE.phone or TILE.pc
		freeScale.Scale, free.Position = phone and 0.9 or 0.8, UDim2.new(1, -t.edge - t.h * 1.07 - 14, 0, t.top + 2 * t.step + t.h / 2)
	end)
	-- When the server's chest arrives (one more Paper chest in stock) the board opens it as a trail. A tap while one is
	-- on its way does nothing; after 20 s with no chest a tap tries again.
	local asked, paperStock = nil, 0 -- (asked: the Paper chests in stock at the tap)
	local joinStrip
	local function checking(on) joinStrip.Label.Text = on and "Checking..." or "Join our group" end
	local function join()
		if asked then return end
		local before = paperStock
		-- (the dev test skips Roblox's join box: Studio can't join, and its box hides from screenshots while it waits)
		local dev = isStudio and workspace:GetAttribute("DevFreeChest")
		if dev or InviteFriends.joinGroup() then
			asked = before; checking(true)
			if dev then Root.RoundAction:FireServer("groupJoined", true) end -- (what the join box's yes sends; true: Studio's again)
			task.delay(20, function() if asked == before then asked = nil; checking(false) end end)
		end
	end
	local catch = Instance.new("TextButton") -- (taps on the chest and its rays)
	catch.Name, catch.Text, catch.BackgroundTransparency, catch.AutoButtonColor = "Catch", "", 1, false
	catch.Size, catch.Parent = UDim2.new(0, 132, 1, 0), free
	catch.Activated:Connect(join)
	joinStrip = PaperUI.button(free, "Join", Art.strip.green, "Join our group", 106, 62, 254, 76, 1, join, 42)
	local rays = PaperUI.image(free, "Rays", UIAssets.shop.rays, 2, 21, 128, 128, 0)
	ChestArtwork.picture(PaperUI.image(free, "TrailChest", "", 6, 31, 108, 108, -4), { id = "trail_paper" })
	local burst = PaperUI.image(free, "Burst", UIAssets.shop.burstNew, 12, 4, 84, 60, 8)
	local freeWord = PaperUI.loud(PaperUI.words(burst, "Free", "FREE!", 0, 0, 84, 60, 26))
	freeWord.Size, freeWord.TextXAlignment = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center
	task.spawn(function() -- the rays turn; every 3 s the burst swells and settles
		local start = os.clock()
		while free.Parent do
			if free.Visible and cover.Visible then
				local t = os.clock() - start
				local swell = 1 + 0.12 * math.sin(math.pi * math.min(t % 3 / 0.5, 1))
				rays.Rotation, burst.Size = t * 24 % 360, UDim2.fromOffset(84 * swell, 60 * swell)
			end
			RunService.RenderStepped:Wait()
		end
	end)
	if isStudio then
		workspace:GetAttributeChangedSignal("DevFreeChest"):Connect(function() if workspace:GetAttribute("DevFreeChest") then free.Visible = true end end)
	end

	-- The foot: a picture beside its word.
	local function foot(title, text, paperName, ax, pc, phone, tilt, press, words)
		local made = button("Bottom", title, paperName, ax, 1, pc, phone, tilt, press)
		label(made, text, words[1], 0.48, words[2], 0.6, 54, 58)
		return made
	end
	local invite = foot("Invite", "Invite", "stat2", 0, { 24, -118, 217, 104 }, { 24, -127, 237, 114 }, -1, function() actions.invite() end, { 0.64, 0.46 })
	DRAW.friend(invite, 0.23, 0.48, 0.48)
	invite.Visible = false
	task.spawn(function() invite.Visible = InviteFriends.canInvite() or isStudio end) -- (Studio can't send one; the page can be looked at)
	local bonus = PaperUI.bang(invite, 42, 46) -- the friends here now and what they add: "+10%"
	bonus.BackgroundColor3 = Color3.fromRGB(44, 128, 62)
	bonus.Position = UDim2.new(1, -58, 0, 4)
	local function friends()
		local percent = math.round((player:GetAttribute("FriendsHere") or 0) * EconomyConfig.friends.paper_per_friend * 100)
		bonus.Visible, bonus.Bang.Text = percent > 0, "+" .. percent .. "% Paper"
		local w, h = PaperUI.isPhone() and 172 or 158, PaperUI.isPhone() and 46 or 42
		bonus.Size, bonus.Bang.Size, bonus.Bang.TextSize = UDim2.fromOffset(w, h), UDim2.fromOffset(w, h), h * 0.82
	end
	PaperUI.onPhone(function() task.defer(friends) end)
	player:GetAttributeChangedSignal("FriendsHere"):Connect(friends)
	local training = foot("Training", "Training", "stat3", 0, { 247, -118, 253, 104 }, { 269, -127, 269, 114 }, 1, actions.tutorial, { 0.63, 0.5 })
	picture(training, "Target", UIAssets.ingame.bountyTarget, 0.2, 0.48, 0.6)
	local red = picture(training, "Plane", Art.plane, 0.2, 0.48, 0.34, 226 / 195)
	red.ImageColor3 = Color3.fromRGB(255, 70, 64)
	-- The Crash Course's tag on Training (Alan 2026-12-24), once its offer was answered no: its chest and two words. The tag starts it.
	do
		local tag = Instance.new("TextButton")
		tag.Name, tag.Text, tag.AutoButtonColor, tag.BackgroundTransparency, tag.Visible = "CrashTag", "", false, 1, false
		tag.AnchorPoint, tag.Size, tag.Rotation, tag.Parent = Vector2.new(0.5, 1), UDim2.fromOffset(236, 92), 2, groups.Bottom
		tag.Position = UDim2.new(0, 374, 1, -122)
		PaperUI.phone(tag, { Position = UDim2.new(0, 404, 1, -130) })
		TornPaper.dress(tag, "tagGold", 1)
		ChestArtwork.picture(PaperUI.image(tag, "Chest", "", 14, 8, 80, 80), require(Root.Shared.LooksRules).chest(EconomyConfig.crash_course.chest))
		local words = PaperUI.words(tag, "Words", "2 minutes,\n1 chest", 98, 12, 138, 72, 32)
		words.TextWrapped = true
		tag.Activated:Connect(actions.crash)
		Root:WaitForChild("ProfileView").OnClientEvent:Connect(function(profile)
			local lessons = type(profile) == "table" and profile.lessons
			tag.Visible = type(lessons) == "table" and lessons.tipCrash == true and not lessons.crash
		end)
	end
	if actions.boosts then
		local boosts = foot("Boosts", "Boosts", "stat4", 1, { -255, -118, 231, 104 }, { -271, -127, 247, 114 }, 1, actions.boosts, { 0.64, 0.5 })
		Guide.set(picture(boosts, "Bolt", "", 0.21, 0.48, 0.62), "bolt")
		require(script.Parent.BoostsScreen).count(boosts, 42, 46) -- how many boosts you have
	end

	-- Play answers at once (Alan 2026-10-28: no sign a tap landed, so players tap again and again): "Starting..." for a moment, and
	-- while a room move is made (Routing). The server's message (a move that failed twice) shows on a slip over the plane.
	local playWords, playMark, pressedAt = nil, nil, -9
	local function starting(on)
		playWords.Text, playMark.Visible = on and "Starting..." or "Play", not on
		playWords.Position = UDim2.fromScale(on and 0.5 or 0.6, 0.48)
	end
	local function pressPlay()
		pressedAt = os.clock(); starting(true)
		task.delay(3, function() if os.clock() - pressedAt >= 3 and not player:GetAttribute("Routing") then starting(false) end end)
		actions.play()
	end
	local play = button("Bottom", "Play", "yellow", 0.5, 1, { -226, -137, 452, 117 }, { -232, -139, 464, 119 }, -1, pressPlay)
	DRAW.play(play, 0.31, 0.5, 0.64)
	playMark = play.Picture
	playWords = label(play, "Play", 0.6, 0.48, 0.5, 0.9, 112, 114)
	local duel = button("Bottom", "Duel", "red", 0.5, 1, { 245, -126, 279, 103 }, { 251, -129, 297, 105 }, 1.2, actions.duel)
	for i, colour in { Color3.fromRGB(70, 140, 255), Color3.fromRGB(255, 250, 238) } do
		local plane = picture(duel, "Plane", Art.plane, i == 1 and 0.18 or 0.4, 0.53, 0.5, 226 / 195)
		plane.ImageColor3, plane.Rotation = colour, i == 2 and -82 or 0 -- (nose to nose)
	end
	picture(duel, "Star", UIAssets.results.goldStar, 0.29, 0.27, 0.24, 152 / 142).ZIndex = 3
	label(duel, "Duel", 0.72, 0.48, 0.4, 0.8, 76, 80)
	-- On a torn slip of its own (2026-12-22), the Gift Calendar's, already loaded.
	local torn = GiftLayout.pieces.torn5
	local slip = put(PaperUI.image(groups.Top, "MessageSlip", UIAssets.dailygift.sheets[torn.sheet], 0, 0, 10, 10, -0.6), 0.5, 0, { -360, 138, 720, 87 })
	slip.ImageRectOffset, slip.ImageRectSize, slip.Visible = Vector2.new(torn.rx, torn.ry), Vector2.new(torn.pw, torn.ph), false
	local moving = PaperUI.words(slip, "MenuMessage", "", 40, 17, 640, 52, 44)
	moving.TextXAlignment = Enum.TextXAlignment.Center
	PaperUI.fitWords(moving, 640)

	-- The whole profile card, unfolded from the badge: the three on the left make room. Its X, a tap beside it or Escape folds it again,
	-- and that tap presses nothing behind.
	local holder = Instance.new("Frame")
	holder.Name, holder.BackgroundTransparency, holder.Size, holder.Visible, holder.ZIndex = "Unfolded", 1, UDim2.fromOffset(ProfileCard.W, ProfileCard.H), false, 9
	holder.Rotation, holder.Parent = -1, stage
	local unfolding = Instance.new("UIScale")
	unfolding.Parent = holder
	local beside = Instance.new("TextButton")
	beside.Name, beside.Text, beside.AutoButtonColor, beside.BorderSizePixel, beside.Visible = "Beside", "", false, 0, false
	beside.AnchorPoint, beside.Position, beside.Size, beside.ZIndex = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.new(1, 1200, 1, 1200), 8
	beside.BackgroundColor3, beside.BackgroundTransparency, beside.Parent = Color3.fromRGB(17, 11, 5), 0.84, stage
	beside.Activated:Connect(function() unfold(false) end)
	local soak = Instance.new("TextButton") -- (a tap on the card itself stays on it)
	soak.Name, soak.Text, soak.BackgroundTransparency, soak.Size, soak.Parent = "Soak", "", 1, UDim2.fromScale(1, 1), holder
	local card = ProfileCard.new(holder, 0, 0)
	PaperUI.button(holder, "Fold", Art.boxRed, "X", ProfileCard.W - 62, 12, 50, 50, 2, function() unfold(false) end, 34).ZIndex = 3
	local open = false
	local function cardAt()
		local phone = PaperUI.isPhone()
		return UDim2.fromOffset(phone and 27 or 21, phone and 118 or 99), phone and 0.97 or 1.137
	end
	function unfold(on, quick)
		if open == on then return end
		open = on
		beside.Visible, groups.Left.Visible, badge.Visible = on, not on, not on
		if not quick then require(script.Parent.Audio).opened("paper") end
		local at, scale = cardAt()
		local small = UDim2.fromOffset(PaperUI.isPhone() and 286 or 205, 10)
		if on then
			holder.Visible, holder.Position, unfolding.Scale = true, small, 0.3
			local info = TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			TweenService:Create(holder, info, { Position = at }):Play()
			TweenService:Create(unfolding, info, { Scale = scale }):Play()
		elseif quick then holder.Visible = false
		else
			local info = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			TweenService:Create(holder, info, { Position = small }):Play()
			TweenService:Create(unfolding, info, { Scale = 0.3 }):Play()
			task.delay(0.14, function() if not open then holder.Visible = false end end)
		end
	end
	PaperUI.onPhone(function() if open then holder.Position, unfolding.Scale = cardAt() end end)

	-- Bring a friend (Alan 2026-11-30, docs/decisions/2026-11-30-bring-friends.md), as one page over the menu: what you get, how it
	-- works, the chests (each filling in as a friend you invited opens theirs) and Invite, Roblox's own window.
	local page, thanked = nil, 0
	local function closePage() if page then page:Destroy(); page = nil end end
	function actions.invite()
		closePage()
		require(script.Parent.Audio).opened("paper")
		local gui, window = ClassBoard.popup("InvitePage", 1120, 800, 1)
		page = gui
		ClassBoard.paper(window, "Edge", "blueBoard", 0, 0, 0, 1120, 800)
		local cream = ClassBoard.paper(window, "Sheet", "board", 1, 26, 26, 1068, 748)
		ClassBoard.words(ClassBoard.paper(cream, "Title", "tagGreen", 0, 214, 24, 640, 124, -1), "Bring a friend!", 40, 0, 560, 124, 84)
		for i, line in { "1. Invite a friend who's new to the game", "2. They play one whole match", "3. They open their gift chest, you get yours" } do
			ClassBoard.words(cream, line, 70, 160 + (i - 1) * 62, 928, 60, 52)
		end
		ClassBoard.words(cream, "Each friend gives you the next chest:", 70, 358, 928, 52, 44)
		local list = EconomyConfig.friends.inviter_chests
		for i, id in list do
			local each = PaperUI.image(cream, "Chest" .. i, "", 534 - #list * 75 + (i - 1) * 150, 410, 140, 140)
			each.ZIndex = 3
			ChestArtwork.picture(each, { id = i <= thanked and id or "paper" })
			each.ImageColor3, each.ImageTransparency = i <= thanked and Color3.new(1, 1, 1) or Color3.fromRGB(125, 125, 125), i <= thanked and 0 or 0.35
		end
		ClassBoard.words(cream, "Friends in your match: +10% Paper each (up to 5)", 70, 552, 928, 52, 44)
		PaperUI.button(cream, "Invite", UIAssets.deskMenu.stripGreen, "Invite", 274, 612, 520, 118, -1, InviteFriends.invite, 84).ZIndex = 5
		PaperUI.button(window, "Close", UIAssets.shop.close, "", 992, 14, 112, 112, 0, closePage, 10).ZIndex = 6
	end

	-- One picture after another does something small, every couple of seconds (Alan 2027-01-02: "some liveliness"): a swing and a little
	-- hop; Play's mark nudges forward. Never two at once.
	for _, each in { { play, "Picture" }, { hangar, "Wrench" }, { missions, "Star" }, { training, "Plane" }, { groups.Left.Emotes, "Picture" }, { play, "Picture" },
		{ rewards, "Picture" }, { duel, "Star" }, { actions.shop and groups.Left.Shop or hangar, "Picture" }, { actions.boosts and groups.Bottom.Boosts or rewards, "Bolt" } } do
		local piece = each[1]:FindFirstChild(each[2])
		if piece then table.insert(pictures, { piece = piece, rest = piece.Position, turn = piece.Rotation, nudge = each[1] == play }) end
	end
	task.spawn(function()
		local i = 0
		while cover.Parent do
			task.wait(1.6)
			if not cover.Visible or os.clock() - shownAt < 2 then continue end
			i = i % #pictures + 1
			local one, start = pictures[i], os.clock()
			while true do
				local t = (os.clock() - start) / 0.9
				if t >= 1 then break end
				local swing = math.sin(t * math.pi * 4) * (1 - t)
				one.piece.Position = one.rest + (if one.nudge then UDim2.fromScale(0.03 * math.abs(swing), 0) else UDim2.fromScale(0, -0.05 * math.abs(swing)))
				if not one.nudge then one.piece.Rotation = one.turn + 11 * swing end
				RunService.RenderStepped:Wait()
			end
			one.piece.Position, one.piece.Rotation = one.rest, one.turn
		end
	end)

	PaperUI.popIn(cover, pieces)
	-- The stage is as big as the safe area lets it be; the two top papers give way to Roblox's own buttons (more with its voice button).
	local topScale, top = {}, {}
	for _, piece in { badge, today } do -- (in a holder each, which moves and shrinks; the paper in it pops in and grows under the pointer)
		local at = Instance.new("Frame")
		at.Name, at.BackgroundTransparency, at.AnchorPoint, at.Size, at.Parent = piece.Name .. "Place", 1, Vector2.new(0.5, 0.5), UDim2.fromOffset(2, 2), groups.Top
		topScale[piece], top[piece] = Instance.new("UIScale"), at
		topScale[piece].Parent, piece.Parent = at, at
		PaperUI.set(piece, { Position = UDim2.fromScale(0.5, 0.5) })
		PaperUI.phone(piece, { Position = UDim2.fromScale(0.5, 0.5) })
	end
	local safe = playerGui:WaitForChild("SafeArea")
	local function fit()
		local room, least = safe.AbsoluteSize, PaperUI.isPhone() and STAGE.phone or STAGE.pc
		if room.X < 2 then return end
		local scale = math.min(room.X / least.w, room.Y / least.h)
		stageScale.Scale = scale / math.max(sheet.UIScale.Scale, 0.001)
		stage.Size = UDim2.fromOffset(room.X / scale, room.Y / scale)
		local phone = PaperUI.isPhone()
		local clear = (GuiService.TopbarInset.Min.X - safe.AbsolutePosition.X) / scale + 14 -- where Roblox's buttons end
		local x = math.max(phone and 286 or 205, clear)
		local right = room.X / scale - (phone and 566 or 532) - 8 -- where the Paper begins
		local wide, tall, middle = phone and 366 or 352, phone and 126 or 116, phone and 414 or 390
		local share = math.clamp((right - x - 10) / (wide + (shownMode and middle or 0)), 0.6, 1)
		for _, each in topScale do each.Scale = share end
		top[badge].Position = UDim2.fromOffset(x + wide * share / 2, 8 + tall * share / 2)
		local at = math.clamp(room.X / scale / 2, x + (wide + middle / 2) * share + 10, math.max(x + (wide + middle / 2) * share + 10, right - middle * share / 2))
		top[today].Position = UDim2.fromOffset(at, 6 + 63 * share)
	end
	for _, signal in { safe:GetPropertyChangedSignal("AbsoluteSize"), sheet.UIScale:GetPropertyChangedSignal("Scale"), GuiService:GetPropertyChangedSignal("TopbarInset"),
		today:GetPropertyChangedSignal("Visible") } do signal:Connect(function() task.defer(fit) end) end
	PaperUI.onPhone(function() task.defer(fit) end)
	day(); fit()
	for _, key in { "Today", "NextDayAt" } do Root:GetAttributeChangedSignal(key):Connect(day) end

	-- The view behind: plain paper brown until the plane stands there (Loading keeps its own screen up that long: Drawn).
	local since = 0
	local function look()
		local seen = MenuDesk.ready() or os.clock() - since > 4
		cover:SetAttribute("Drawn", seen and sheet.Visible)
		cover.BackgroundTransparency = seen and 1 or 0
		return seen
	end
	local away = { Top = UDim2.fromOffset(0, -190), Left = UDim2.fromOffset(-220, 0), Right = UDim2.fromOffset(480, 0), Bottom = UDim2.fromOffset(0, 230) }
	cover:GetPropertyChangedSignal("Visible"):Connect(function()
		MenuDesk.show(cover.Visible)
		if not cover.Visible then ClassBoard.close(); WhatsNew.close(); closePage(); unfold(false, true); return end
		shownAt, since = os.clock(), os.clock()
		for _, group in groups do group.Position = UDim2.new() end
		if not look() or not cover:GetAttribute("Drawn") then
			task.spawn(function() repeat task.wait() until not cover.Visible or look() and cover:GetAttribute("Drawn") end)
		end
	end)

	-- The pages over the menu lead back to its buttons; they go when the board does.
	ClassBoard.play = pressPlay
	WhatsNew.menu, WhatsNew.duel = cover, actions.duel
	function WhatsNew.card() unfold(true) end -- there is the rank

	-- (The gift plane, GiftMoment, comes from off the left of the screen and leaves the same way. These two only hold its place, as the
	-- old board's own plane and pin did, in its 1920 x 1080 sheet.)
	local from, pin = Instance.new("Frame"), Instance.new("Frame")
	from.Position, from.Size, pin.Size = UDim2.fromOffset(-320, 760), UDim2.fromOffset(226, 195), UDim2.fromOffset(34, 34)
	local self = { frame = cover, plane = from, pin = pin, stage = stage }
	-- Play has its plane: the papers leave by the nearest edge, and the view stays (MenuDesk).
	function self.clear()
		unfold(false, true); closePage()
		for key, group in groups do TweenService:Create(group, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = away[key] }):Play() end
	end
	function self.fold() if open then unfold(false) end end -- Escape
	function self.update(_, profile)
		MenuDesk.update(profile)
		card.update(profile)
		day()
		paper.Text = PaperUI.commas(player:GetAttribute("Paper") or 0)
		level.Text = "Level " .. (Economy.levelForXP(math.max(0, math.floor((profile and profile.xp or 0) * 1000))) or 1)
		Ranks.set(rank, player:GetAttribute("Rank") or 1, player:GetAttribute("Prestige") or 0)
		thanked = Economy.inviterChestIndex(profile and profile.friends and profile.friends.thanked or 0)
		local stock = profile and profile.chests and profile.chests.stock or {}
		paperStock = stock.paper or 0
		if asked and paperStock > asked then -- the group's chest came: open it as a trail (ProfileView shows the prize)
			asked = nil; checking(false)
			if isStudio then workspace:SetAttribute("DevFreeChest", nil) end
			Root.RoundAction:FireServer("openChest", { chest = "trail_paper", opened = profile.chests.opened, source = "earned" })
		end
		free.Visible = asked ~= nil or profile ~= nil and InviteFriends.hasGroup(profile) or isStudio and workspace:GetAttribute("DevFreeChest") == true
		waiting = 0
		for _, n in stock do waiting += n end
		count.Visible, count.Bang.Text = waiting > 0, waiting > 9 and "9+" or tostring(waiting)
		moving.Text = player:GetAttribute("MenuMessage") or ""
		slip.Visible = moving.Text ~= ""
		if player:GetAttribute("Routing") == true then starting(true) elseif os.clock() - pressedAt >= 3 then starting(false) end
	end
	return self
end

return Board
