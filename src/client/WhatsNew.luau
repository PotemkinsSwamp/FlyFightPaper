-- For players who come back after the 0.5 update (.planning/beta-05/03 and 04): "Things have changed!" once, over the main
-- menu, and behind its "Show me" one page with a button straight to each new thing. Seen saves in `lessons`.
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local ClassBoard = require(script.Parent.ClassBoard)
local DayArt = require(script.Parent.DayArt)
local WhatsNew = {} -- MenuBoard sets: menu (its cover), duel() (the Duel button's job), card() (points out the profile card)
local player = Players.LocalPlayer
local paper, words, box = ClassBoard.paper, ClassBoard.words, ClassBoard.box
local KEY = "whatsNew05" -- (the server must allow it: ProfileSchema.TIPS)
local YELLOW, GREEN, LILAC = Color3.fromRGB(255, 232, 160), Color3.fromRGB(204, 238, 190), Color3.fromRGB(220, 194, 255)

local gui
local shown = false -- once a visit, whatever the save says
function WhatsNew.showing() return gui ~= nil end
function WhatsNew.close()
	if gui then gui:Destroy(); gui = nil end
end

-- A cream paper in another pale colour: "board" for a square one, "row" for a long one (the square can't be drawn that long).
local function tinted(parent, name, look, colour, turn, x, y, w, h, tilt)
	local frame = paper(parent, name, look, turn, x, y, w, h, tilt)
	for _, part in frame.Paper:GetChildren() do
		if part.Name == "Part" then part.ImageColor3 = colour end
	end
	return frame
end

local function duels(parent, x, y, w)
	for i, colour in { Color3.fromRGB(255, 92, 84), Color3.fromRGB(96, 156, 255) } do
		local art = PaperUI.image(parent, "Plane", Assets.mainmenu.plane, x + (i - 1) * w / 2, y, w / 2, w / 2 * 589 / 680)
		art.ImageColor3, art.ZIndex = colour, 3
		if i == 2 then art.ImageRectOffset, art.ImageRectSize = Vector2.new(680, 0), Vector2.new(-680, 589) end
	end
end
-- The chalkboard, or until it is uploaded a green board with six coloured slips.
local function modes(parent, x, y, w, h)
	if Assets.day.chalkboard then DayArt.put(parent, "Chalkboard", "chalkboard", x, y, w, h).ZIndex = 3; return end
	local board = box(parent, "Chalkboard", x, y, w, h)
	board.BackgroundTransparency, board.BackgroundColor3, board.ZIndex = 0, Color3.fromRGB(34, 92, 62), 3
	local wood = Instance.new("UIStroke")
	wood.Color, wood.Thickness, wood.Parent = Color3.fromRGB(176, 108, 54), 8, board
	for i, colour in { Color3.fromRGB(96, 190, 240), Color3.fromRGB(240, 130, 200), Color3.fromRGB(255, 214, 60), Color3.fromRGB(150, 100, 220), Color3.fromRGB(140, 214, 70), Color3.fromRGB(80, 150, 240) } do
		local slip = box(board, "Slip", w * (0.08 + (i - 1) % 3 * 0.3), h * (0.14 + (i - 1) // 3 * 0.4), w * 0.24, h * 0.3)
		slip.BackgroundTransparency, slip.BackgroundColor3, slip.BorderSizePixel, slip.ZIndex = 0, colour, 0, 4
	end
end
local function star(parent, x, y, w)
	PaperUI.image(parent, "Star", Assets.results.goldStar, x, y, w, w).ZIndex = 3
end

local function button(parent, name, text, x, y, w, h, press, size)
	local made = PaperUI.button(parent, name, Assets.deskMenu.stripGreen, text, x, y, w, h, -1, press, size)
	made.ZIndex = 5
end

-- The blue-edged cream sheet with a red title and the X, both pages'.
local function sheet(stage, title, wide)
	paper(stage, "Edge", "blueBoard", 0, 0, 0, 1180, 880)
	local cream = paper(stage, "Sheet", "board", 1, 26, 26, 1128, 828)
	local head = paper(cream, "Title", "tagRed", 0, (1128 - wide) / 2, 26, wide, 150, -1)
	words(head, title, 30, 0, wide - 60, 150, 96)
	PaperUI.button(stage, "Close", Assets.shop.close, "", 1050, 14, 116, 116, 0, WhatsNew.close, 10).ZIndex = 6
	return cream
end

local function window()
	WhatsNew.close()
	local made, stage = ClassBoard.popup("WhatsNew", 1180, 880, 1)
	gui = made
	return stage
end

local function new()
	local cream = sheet(window(), "What's new", 660)
	for i, row in {
		{ "Duels", "One on one, first to 3", "Play", YELLOW, function() if WhatsNew.duel then WhatsNew.duel() end end },
		{ "New modes", "A new one every day", "See", GREEN, ClassBoard.open },
		{ "Ranks", "Now by how well you fly", "See", LILAC, function() if WhatsNew.card then WhatsNew.card() end end },
	} do
		local title, line, label, colour, go = table.unpack(row)
		local strip = tinted(cream, "Row" .. i, "row", colour, i, 44, 200 + (i - 1) * 202, 1040, 188)
		if i == 1 then duels(strip, 40, 46, 220)
		elseif i == 2 then modes(strip, 50, 40, 200, 112)
		else star(strip, 75, 20, 150) end
		words(strip, title, 280, 20, 400, 92, 76).TextXAlignment = Enum.TextXAlignment.Left
		words(strip, line, 280, 112, 400, 54, 40).TextXAlignment = Enum.TextXAlignment.Left
		button(strip, label, label, 690, 36, 326, 116, function() -- (the strip is 4 times as wide as high: narrower, and it is too low for its word)
			WhatsNew.close()
			go()
		end, 58)
	end
end

local function changed()
	local cream = sheet(window(), "Things have changed!", 950)
	for i, tile in { { "Duels", YELLOW }, { "New modes", GREEN }, { "Ranks", LILAC } } do
		local each = tinted(cream, "Tile" .. i, "board", tile[2], i, 44 + (i - 1) * 354, 210, 332, 390, i == 2 and 0 or (i - 2) * 1.2)
		if i == 1 then duels(each, 30, 70, 272)
		elseif i == 2 then modes(each, 40, 60, 252, 180)
		else star(each, 66, 45, 200) end
		words(each, tile[1], 16, 264, 300, 92, 64)
	end
	button(cream, "ShowMe", "Show me", 214, 626, 700, 170, new, 120)
end

-- Settings' "What's new".
function WhatsNew.open()
	require(script.Parent.Audio).opened("paper")
	new()
end

-- Once, to somebody who has played before, and only with nothing else on or over the main menu.
function WhatsNew.offer(profile)
	local lessons = profile and profile.lessons
	if shown or not Root:GetAttribute("Today") or type(lessons) ~= "table" or lessons[KEY] or not profile.statistics or profile.statistics.matches < 3
		or profile.mock and not player:GetAttribute("TestAccount") then return end
	if not (WhatsNew.menu and WhatsNew.menu.Visible) or player:GetAttribute("InMatch") or player:GetAttribute("NewPilot")
		or Root:GetAttribute("OverlayOpen") or Root:GetAttribute("TutorialOpen") or require(script.Parent.Tutorial).arriving
		or ClassBoard.showing() or require(script.Parent.DuelMenu).showing() or require(script.Parent.BetaWelcome).showing()
		or require(script.Parent.BeginnerMatch).showing() or require(script.Parent.InviteWelcome).showing()
		or require(script.Parent.RewardNotice).showing() or require(script.Parent.UnlockMoment).playing()
		or require(script.Parent.GiftMoment).playing() or require(script.Parent.ChestOpening).busy()
		or require(script.Parent.BoostsScreen).asking() or require(script.Parent.CodeGift).busy() then return end
	shown = true
	require(script.Parent.Audio).opened("paper")
	changed()
	Root.RoundAction:FireServer("lessonDone", KEY)
end

player:GetAttributeChangedSignal("InMatch"):Connect(function() if player:GetAttribute("InMatch") then WhatsNew.close() end end)

return WhatsNew
