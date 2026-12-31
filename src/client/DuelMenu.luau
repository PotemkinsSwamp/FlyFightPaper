-- The windows from the main menu into a duel (docs/systems/duels.md; pictures .planning/beta-05/10 to 12 and 16): one or two a side, a friend
-- beside you, looking for somebody, who was found, the bot that matches you; and the note when a friend asks you along.
-- The server decides (server/DuelLobby); this shows what it says. Everything is the game's own paper, tinted.
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Ranks = require(Root.Shared.Ranks)
local PaperUI = require(script.Parent.PaperUI)
local Screens = require(script.Parent.DuelScreens)
local ScreenFit = require(script.Parent.ScreenFit)
local Loading = require(script.Parent.Loading)
local dress = require(script.Parent.TornPaper).dress
local Config = require(Root.Generated.Gameplay).duel
local DuelMenu = {}
local player = Players.LocalPlayer
local V = Vector2.new
local W, H = 1480, 980 -- the window, in its own units: as big as the screen lets it be
local WHITE = Color3.new(1, 1, 1)
local RED, BLUE = Color3.fromRGB(255, 92, 84), Color3.fromRGB(96, 156, 255) -- (the white plane, tinted)
local RESTFUL = 0.45 -- the dim over the menu

local gui, stage, fit, clock, notice
local page, size, party, asking, asks -- which window; planes a side; the server's party and question
local quietUntil = 0 -- "Keep waiting": the three buttons come again then
local closed -- the menu's redraw
local draw

local function send(act, more)
	local value = more or {}
	value.act, value.size = act, size
	Root.RoundAction:FireServer("duel", value)
end

local function box(parent, name, x, y, w, h, turn)
	local frame = Instance.new("Frame")
	frame.Name, frame.BackgroundTransparency, frame.AnchorPoint, frame.Rotation = name, 1, V(0.5, 0.5), turn or 0
	frame.Position, frame.Size, frame.Parent = UDim2.fromOffset(x + w / 2, y + h / 2), UDim2.fromOffset(w, h), parent
	return frame
end
local function paper(parent, name, look, turn, x, y, w, h, tilt)
	local frame = box(parent, name, x, y, w, h, tilt)
	dress(frame, look, turn)
	return frame
end
local function words(parent, text, x, y, w, h, textSize)
	local k = math.max(1, textSize / 100) -- (Roblox draws no letters over 100: bigger ones are scaled up)
	local label = PaperUI.loud(PaperUI.words(parent, "Words", text, x, y, w / k, h / k, textSize / k))
	label.TextXAlignment, label.ZIndex = Enum.TextXAlignment.Center, 3
	if k > 1 then
		local grow = Instance.new("UIScale")
		grow.Scale, grow.Parent = k, label
	end
	PaperUI.fitWords(label, w / k)
	return label
end
local function slip(parent, name, look, turn, x, y, w, h, text, textSize, tilt)
	local frame = paper(parent, name, look, turn, x, y, w, h, tilt)
	return frame, words(frame, text, w * 0.08, 0, w * 0.84, h, textSize)
end
local function pin(parent, x, y, blue)
	PaperUI.image(parent, "Pin", blue and Assets.hud.pinBlue or Assets.hud.pinRed, x - 27, y - 27, 54, 54).ZIndex = 4
end
local STRIP = { green = "stripGreen", blue = "stripBlue", red = "stripRed", yellow = "stripYellow" }
local function button(parent, name, look, text, x, y, w, h, press, textSize, tilt)
	local made = PaperUI.button(parent, name, Assets.deskMenu[STRIP[look]], text, x, y, w, h, tilt or 0, press, textSize)
	made.ZIndex = 5
	return made
end
-- A bar of plain paper, for the plus, the arrow and the X (white shapes on their colour).
local function bar(parent, x, y, w, h, turn)
	local f = box(parent, "Bar", x - w / 2, y - h / 2, w, h, turn)
	f.BackgroundTransparency, f.BackgroundColor3, f.BorderSizePixel, f.ZIndex = 0, Color3.fromRGB(252, 246, 234), 0, 6
	Instance.new("UICorner", f).CornerRadius = UDim.new(0.3, 0)
	return f
end
local function round(name, x, y, color, press)
	local made = PaperUI.button(stage, name, Assets.shop.circlePale, "", x, y, 124, 124, 0, press)
	made.ImageColor3, made.ZIndex = color, 5
	return made
end
local function cross() local b = round("Close", W - 134, 6, Color3.fromRGB(240, 60, 56), function() DuelMenu.close() end);bar(b, 62, 62, 70, 17, 45);bar(b, 62, 62, 70, 17, -45) end
local function arrow(press) local b = round("Back", 10, 6, Color3.fromRGB(60, 130, 250), press);bar(b, 66, 62, 60, 16);bar(b, 48, 49, 42, 16, -45);bar(b, 48, 75, 42, 16, 45) end
local function title(text, wide) slip(stage, "Title", "row", 0, (W - wide) / 2, 2, wide, 134, text, 104) end

local function plane(parent, x, y, w, tint, right, turn)
	local art = PaperUI.image(parent, "Plane", Assets.mainmenu.plane, x, y, w, w * 589 / 680, turn or 0)
	art.ImageColor3, art.ZIndex = tint, 3
	if not right then art.ImageRectOffset, art.ImageRectSize = V(680, 0), V(-680, 589) end
	return art
end

local function versus(x, y)
	local star = PaperUI.image(stage, "Versus", Assets.shop.burstNew, x - 130, y - 100, 260, 200)
	star.ZIndex = 6
	words(star, "VS", 40, 44, 180, 112, 88).ZIndex = 7
end

-- A card's people: their pictures side by side with names under them; an empty place shows `empty`.
local function people(card, list, places, empty, ranks)
	local wide, high = card.Size.X.Offset, card.Size.Y.Offset
	local pic = places == 1 and 300 or 262
	local gap = (wide - places * pic) / (places + 1)
	for i = 1, places do
		local x, y, who = gap + (i - 1) * (pic + gap), places == 1 and 64 or 66, list[i]
		if who then
			Screens.face(card, x, y, pic, who.id, i % 2 == 1 and -1.5 or 1.5)
			slip(card, "Name", "row", i, x - 14, y + pic + 14, pic + 28, 82, who.id == player.UserId and "You" or who.name, 54)
			if ranks and places == 1 then
				local badge = Ranks.badge(who.rank, who.prestige)
				badge.Position, badge.Size, badge.ZIndex, badge.Parent = UDim2.fromOffset(wide / 2 - 154, high - 104), UDim2.fromOffset(78, 78), 3, card
				words(card, Ranks.name(who.rank), wide / 2 - 68, high - 104, 230, 78, 58).TextXAlignment = Enum.TextXAlignment.Left
			end
		elseif empty == "plus" then
			local add = PaperUI.button(card, "Invite", "", "", x, y, pic, pic, 0, function() page = "friends";draw() end)
			dress(add, "greenBoard", 0)
			add.ZIndex = 5
			bar(add, pic / 2, pic / 2, pic * 0.5, pic * 0.14);bar(add, pic / 2, pic / 2, pic * 0.14, pic * 0.5)
			slip(card, "Name", "row", i, x - 24, y + pic + 14, pic + 48, 82, asking and "Asked..." or "Invite friend", 50)
		elseif empty == "bot" then
			Screens.face(card, x, y, pic, nil, i % 2 == 1 and -1.5 or 1.5)
			slip(card, "Name", "row", i, x - 14, y + pic + 14, pic + 28, 82, "Bot", 54)
		else
			words(paper(card, "Nobody", "board", i, x, y, pic, pic), "?", 0, 0, pic, pic, 170)
		end
	end
end

local PAGES = {}

function PAGES.choose()
	title("Duel", 560);cross()
	for i, each in { { "1 v 1", "blueBoard", 1 }, { "2 v 2", "redBoard", 2 } } do
		local card = paper(stage, "Card" .. i, each[2], i, i == 1 and 40 or 760, 160, 680, 790, i == 1 and -0.6 or 0.6)
		pin(card, i == 1 and 40 or 640, 36, i == 1)
		local function press() size = each[3];page = "set";draw();send("set") end
		local whole = Instance.new("TextButton") -- (the whole card takes the tap)
		whole.Name, whole.Text, whole.BackgroundTransparency, whole.Size, whole.ZIndex, whole.Parent = "Tap", "", 1, UDim2.fromScale(1, 1), 4, card
		whole.Activated:Connect(press)
		words(card, each[1], 60, 24, 560, 180, 170)
		local sheet = paper(card, "Sheet", "board", i, 56, 214, 568, 344)
		if i == 1 then plane(sheet, 38, 72, 230, RED, true, 0);plane(sheet, 300, 72, 230, BLUE, false, 0)
		else
			plane(sheet, 60, 24, 180, WHITE, true, 0);plane(sheet, 60, 176, 180, Color3.fromRGB(120, 214, 120), true, 0)
			plane(sheet, 330, 24, 180, Color3.fromRGB(255, 168, 70), false, 0);plane(sheet, 330, 176, 180, Color3.fromRGB(255, 226, 80), false, 0)
		end
		button(card, "Play", "green", "Play", 110, 590, 460, 160, press, 110)
	end
end

-- The two cards facing each other, for the windows after the first one.
local function sides(y, high, mine, foes, emptyMine, emptyFoes, ranks)
	local wide = size == 1 and 500 or 650
	local left, right = W / 2 - wide - 30, W / 2 + 30
	local one, two = paper(stage, "Mine", "blueBoard", 1, left, y, wide, high, -0.6), paper(stage, "Foes", "redBoard", 2, right, y, wide, high, 0.6)
	pin(one, 38, 34, true);pin(two, wide - 38, 34, false)
	people(one, mine, size, emptyMine, ranks);people(two, foes, size, emptyFoes, ranks)
	versus(W / 2, y + high / 2 - (size == 1 and 40 or 0))
end
local function me() return { id = player.UserId, name = player.DisplayName, level = player:GetAttribute("Level") or 1, prestige = player:GetAttribute("Prestige") or 0, rank = player:GetAttribute("Rank") or 1 } end
-- You and the friend who came, you first.
local function mine()
	local list = party and party.people or { me() }
	if #list == 2 and list[2].id == player.UserId then list = { list[2], list[1] } end
	return list
end

function PAGES.set()
	local both = mine()
	title(size == 1 and "1 v 1" or "2 v 2", 560);cross();arrow(function() send("stop");page = "choose";draw() end)
	if size == 1 then sides(180, 560, { both[1] }, { both[2] }, nil, "plus") else sides(210, 490, both, {}, "plus", "nobody") end
	local ready = size == 1 and #both == 2
	button(stage, "Start", "green", ready and "Fight!" or "Start matchmaking", 200, 776, 1080, 180, function() Loading.town(function() send("look") end) end, 116)
end

function PAGES.look()
	title("Looking for players", 800)
	local time = paper(stage, "Time", "row", 2, W / 2 - 190, 140, 380, 96)
	PaperUI.image(time, "Alarm", Assets.targets["alarm-clock"], 40, 8, 80, 80).ZIndex = 3
	clock = words(time, "", 130, 0, 200, 96, 66)
	local both = mine()
	sides(268, 490, size == 1 and { both[1] } or both, {}, "nobody", "nobody")
	if workspace:GetServerTimeNow() < math.max(party.since + Config.search_seconds, quietUntil) then
		button(stage, "Leave", "red", "Leave", W / 2 - 230, 800, 460, 150, DuelMenu.close, 90)
	else
		button(stage, "Bots", "blue", size == 1 and "Play a bot" or "Play bots", 20, 800, 450, 150, function() page = "bot";draw() end, 84, -1)
		button(stage, "Wait", "yellow", "Keep waiting", 490, 800, 540, 150, function() quietUntil = workspace:GetServerTimeNow() + Config.search_seconds;draw() end, 92)
		button(stage, "Leave", "red", "Leave", 1050, 800, 410, 150, DuelMenu.close, 84, 1)
	end
end

function PAGES.bot()
	local x, wide = 240, 1000
	paper(stage, "Edge", "blueBoard", 0, x - 34, 40, wide + 68, 890, -0.6)
	local sheet = paper(stage, "Sheet", "board", 1, x, 72, wide, 826)
	slip(sheet, "Title", "red", 0, 40, 44, wide - 80, 170, size == 1 and "A bot that matches you" or "Bots that match you", 92)
	Screens.face(sheet, 170, 246, 230, nil, -2);Screens.face(sheet, 600, 246, 230, player.UserId, 2)
	for i = 0, 2 do bar(sheet, 446 + i * 54, 361, 36, 14).BackgroundColor3 = Color3.fromRGB(40, 90, 200) end
	words(sheet, size == 1 and "It plays at your level." or "They play at your level.", 60, 494, wide - 120, 110, 84)
	button(sheet, "Fight", "green", "Fight!", 60, 620, 520, 172, function() Loading.town(function() send("bots") end) end, 116)
	button(sheet, "Back", "yellow", "Back", 620, 636, 320, 140, function() page = "look";draw() end, 76, 1)
end

function PAGES.found()
	title(("First to %d"):format(Config.wins), 700)
	sides(size == 1 and 170 or 210, size == 1 and 580 or 490, party.people, party.foes, "bot", "bot", true)
	if party.said then
		slip(stage, "Waiting", "row", 1, W / 2 - 420, 800, 840, 140, "Waiting for their yes", 84)
	else
		button(stage, "Fight", "green", "Fight!", 150, 780, 720, 180, function() Loading.town(function() send("found", { yes = true }) end) end, 124, -1)
		button(stage, "No", "yellow", "No thanks", 900, 796, 430, 146, function() send("found", { yes = false }) end, 76, 1)
	end
	clock = words(slip(stage, "Left", "row", 3, W - 170, 20, 150, 104, "", 10), "", 10, 0, 130, 104, 70)
end

-- Friends in this server first, one tap asks them; everybody else through Roblox's own window.
function PAGES.friends()
	title("Invite a friend", 760);cross();arrow(function() page = "set";draw() end)
	local sheet = paper(stage, "Sheet", "board", 0, 240, 170, 1000, 580)
	local here = {}
	local loading = words(sheet, "Looking...", 60, 200, 880, 140, 76)
	local mineStage = stage
	task.spawn(function()
		for _, other in Players:GetPlayers() do
			local ok, friends = false, false
			if other ~= player then ok, friends = pcall(player.IsFriendsWithAsync, player, other.UserId) end
			if ok and friends and #here < 4 then table.insert(here, other) end
		end
		if stage ~= mineStage then return end
		loading.Text = #here == 0 and "No friends in this room" or ""
		for i, other in here do
			local y = 30 + (i - 1) * 132
			Screens.face(sheet, 60, y, 118, other.UserId, i % 2 == 1 and -2 or 2)
			words(sheet, other.DisplayName, 200, y, 420, 118, 64)
			local asked = asks and asks.id == other.UserId and asks.state
			local ask = button(sheet, "Ask" .. i, asked and asked ~= "asked" and "red" or "green", asked == "asked" and "Asked..." or asked == "no" and "Not now" or asked == "busy" and "Busy" or "Ask", 640, y + 6, 310, 106, function()
				if not asked then send("ask", { id = other.UserId }) end
			end, 62)
			if asked then ask.Interactable = false end
		end
	end)
	button(stage, "Roblox", "blue", "Invite from Roblox", 300, 786, 880, 164, require(script.Parent.InviteFriends).invite, 100)
end

function PAGES.go()
	slip(stage, "Go", "tagGreen", 0, W / 2 - 420, H / 2 - 100, 840, 200, "Here we go!", 130, -1)
end

local function open()
	if gui then return end
	require(script.Parent.Audio).opened("paper")
	gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "DuelMenu", true, false, 32
	gui.ScreenInsets, gui.ZIndexBehavior = Enum.ScreenInsets.DeviceSafeInsets, Enum.ZIndexBehavior.Sibling
	local dim = Instance.new("TextButton") -- (taps behind it land nowhere; a border wider than the screen covers the notch's sides too)
	dim.Name, dim.Text, dim.AutoButtonColor, dim.BorderSizePixel = "Dim", "", false, 0
	dim.AnchorPoint, dim.Position, dim.Size = V(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.new(1, 400, 1, 400)
	dim.BackgroundColor3, dim.BackgroundTransparency, dim.Parent = Color3.new(0, 0, 0), RESTFUL, gui
	gui.Parent = player.PlayerGui
end

function draw()
	open()
	if stage then stage:Destroy() end
	clock = nil
	stage = box(gui, "Window", 0, 0, W, H)
	stage.Position = UDim2.fromScale(0.5, 0.5)
	fit = Instance.new("UIScale")
	fit.Parent = stage
	local view = gui.AbsoluteSize
	fit.Scale = math.min((view.X - 24) / W, (view.Y - 14) / H, 1)
	PAGES[page]()
end

function DuelMenu.showing() return gui ~= nil end
function DuelMenu.open()
	party, asks, asking, quietUntil = nil, nil, false, 0
	page = "choose"
	draw()
end
local function shut()
	if not gui then return end
	gui:Destroy()
	gui, stage, clock, party, page = nil, nil, nil, nil, nil
	if closed then closed() end
end
function DuelMenu.close() send("stop");shut() end

-- The note at the side: a friend asks you along (Y and N on a keyboard: the mouse is the aim in flight).
local heard
local function ask(question)
	if notice then notice:Destroy();notice = nil end
	if heard then heard:Disconnect();heard = nil end
	if not question then return end
	require(script.Parent.Audio).play("chestKnock")
	notice = Instance.new("ScreenGui")
	notice.Name, notice.IgnoreGuiInset, notice.ResetOnSpawn, notice.DisplayOrder = "DuelAsked", true, false, 33
	notice.ScreenInsets, notice.ZIndexBehavior = Enum.ScreenInsets.DeviceSafeInsets, Enum.ZIndexBehavior.Sibling
	local card = paper(notice, "Card", "lilac", 0, 0, 0, 640, 250, 1)
	card.AnchorPoint, card.Position = V(1, 0.5), UDim2.new(1, -16, 0.42, 0)
	local scale = Instance.new("UIScale")
	scale.Scale, scale.Parent = ScreenFit.scale(0.34) * (PaperUI.isPhone() and 1.3 or 1), card
	Screens.face(card, 34, 40, 170, question.id, -2)
	words(card, ("%s: %s?"):format(question.name, question.size == 1 and "1 v 1" or "2 v 2"), 220, 24, 390, 96, 62)
	local keys = not Input.TouchEnabled
	local function answer(yes)
		ask(nil)
		if yes then Loading.town(function() Root.RoundAction:FireServer("duel", { act = "reply", yes = true }) end)
		else Root.RoundAction:FireServer("duel", { act = "reply", yes = false }) end
	end
	for _, each in { { "Join", "green", "Y", 214, 216, true }, { "No", "red", "N", 440, 172, false } } do
		local made = PaperUI.button(card, each[1], "", keys and ("%s (%s)"):format(each[1], each[3]) or each[1], each[4], 122, each[5], 100, 0, function() answer(each[6]) end, 56)
		dress(made, each[2], 0) -- (whole paper at this height: a strip's picture would shrink to fit its width)
		made.Label.ZIndex = 3
	end
	heard = Input.InputBegan:Connect(function(input, taken)
		if taken then return end
		if input.KeyCode == Enum.KeyCode.Y then answer(true) elseif input.KeyCode == Enum.KeyCode.N then answer(false) end
	end)
	notice.Parent = player.PlayerGui
end

local FROM = { SET = "set", LOOK = "look", FOUND = "found", GO = "go" }
local asksText
-- done: the menu's redraw, once the window is away.
function DuelMenu.start(done)
	closed = done
	Root:WaitForChild("DuelLobby").OnClientEvent:Connect(function(view, question)
		local text = question and question.id .. ":" .. question.untilAt or nil
		if text ~= asksText then asksText = text;ask(question) end
		if not view then
			party = nil
			if page and page ~= "choose" and page ~= "set" then shut() end
			return
		end
		local before = party
		party, size, asks, asking = view, view.size, view.asked, view.asked ~= nil and view.asked.state == "asked"
		local now = FROM[view.phase]
		if now == "set" and page == "friends" and #view.people == 1 then now = "friends" end
		if now == "look" and page == "bot" and before and before.phase == "LOOK" then return end -- (reading about the bot; the looking goes on)
		if now == "look" and page ~= "look" then quietUntil = 0 end
		page = now
		draw()
	end)
	Root:WaitForChild("DuelView").OnClientEvent:Connect(function(view) if view then shut() end end)
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() if gui then task.defer(function() if gui then draw() end end) end end)
	task.spawn(function()
		local offered
		while true do
			task.wait(0.2)
			if not (gui and party) then continue end
			local now = workspace:GetServerTimeNow()
			if page == "look" and clock then
				local seconds = math.max(0, math.floor(now - party.since))
				clock.Text = ("%d:%02d"):format(seconds // 60, seconds % 60)
				local due = now >= math.max(party.since + Config.search_seconds, quietUntil)
				if due ~= offered then offered = due;draw() end
			elseif page == "found" and clock then clock.Text = tostring(math.max(0, math.ceil(party.untilAt - now))) end
		end
	end)
end

return DuelMenu
