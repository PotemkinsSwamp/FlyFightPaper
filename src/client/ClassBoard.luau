-- The Class Schedule (.planning/beta-05/02-class-schedule.jpg): the week's special modes on the green board, today first,
-- a page over the main menu. Also the helpers its neighbours share (the day's card, WhatsNew). No prices here.
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Schedule = require(Root.Shared.ClassSchedule)
local PaperUI = require(script.Parent.PaperUI)
local DayArt = require(script.Parent.DayArt)
local dress = require(script.Parent.TornPaper).dress
local ClassBoard = {} -- ClassBoard.play: what "Play it" does (MenuBoard sets it: exactly Play)
local player = Players.LocalPlayer
local V = Vector2.new

-- Its picture (DayArt), and until that is uploaded our own plane in the mode's colour (the name is always beside it).
local PICTURES = {
	GRAB = { "ballRed", Color3.fromRGB(255, 92, 84) }, INK = { "inkPlane", Color3.fromRGB(70, 100, 230) },
	HOMEWORK = { "aPlus", Color3.fromRGB(120, 214, 120) }, GOLD = { "crown", Color3.fromRGB(255, 208, 30) },
	LAST = { "bulb", Color3.fromRGB(255, 244, 170) }, BLIMP = { "blimp", Color3.fromRGB(214, 160, 100) },
	PICK = { "voteBox", Color3.fromRGB(214, 176, 255) },
}
function ClassBoard.picture(parent, mode, x, y, w, h)
	local each = PICTURES[mode]
	if each and Assets.day[each[1]] then return DayArt.put(parent, "Picture", each[1], x, y, w, h) end
	local plane = PaperUI.image(parent, "Picture", Assets.mainmenu.plane, x, y, w, h)
	plane.ImageColor3 = each and each[2] or Color3.new(1, 1, 1)
	return plane
end

-- A box from its top left, turned about its middle.
function ClassBoard.box(parent, name, x, y, w, h, tilt)
	local frame = Instance.new("Frame")
	frame.Name, frame.BackgroundTransparency, frame.AnchorPoint, frame.Rotation = name, 1, V(0.5, 0.5), tilt or 0
	frame.Position, frame.Size, frame.Parent = UDim2.fromOffset(x + w / 2, y + h / 2), UDim2.fromOffset(w, h), parent
	return frame
end
function ClassBoard.paper(parent, name, look, turn, x, y, w, h, tilt)
	local frame = ClassBoard.box(parent, name, x, y, w, h, tilt)
	dress(frame, look, turn)
	return frame
end
-- Loud words centred in their box, smaller if too long for it.
function ClassBoard.words(parent, text, x, y, w, h, size)
	local label = PaperUI.loud(PaperUI.words(parent, "Words", text, x, y, w, h, size))
	label.TextXAlignment, label.ZIndex = Enum.TextXAlignment.Center, 3
	PaperUI.fitWords(label, w)
	return label
end
local box, paper, words = ClassBoard.box, ClassBoard.paper, ClassBoard.words

-- A pop-up over the menu: a dim that soaks up taps, and a w x h stage as big as the screen lets it be (never over `most`).
function ClassBoard.popup(name, w, h, most)
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = name, true, false, 31
	gui.ScreenInsets, gui.ZIndexBehavior = Enum.ScreenInsets.DeviceSafeInsets, Enum.ZIndexBehavior.Sibling
	local dim = Instance.new("TextButton") -- (wider than the screen: it covers the notch's sides too)
	dim.Name, dim.Text, dim.AutoButtonColor, dim.BorderSizePixel = "Dim", "", false, 0
	dim.AnchorPoint, dim.Position, dim.Size = V(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.new(1, 400, 1, 400)
	dim.BackgroundColor3, dim.BackgroundTransparency, dim.Parent = Color3.new(0, 0, 0), 0.45, gui
	local stage = box(gui, "Window", 0, 0, w, h)
	stage.Position = UDim2.fromScale(0.5, 0.5)
	local fit = Instance.new("UIScale")
	fit.Parent = stage
	local grow = 1
	local function size()
		local view = gui.AbsoluteSize
		if view.X < 2 then return end
		fit.Scale = math.min((view.X - 16) / w, (view.Y - 10) / h, most) * grow
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
	gui.Parent = player.PlayerGui
	PaperUI.popUp(function(k) grow = k; size() end)
	return gui, stage
end

local COLOURS = { -- the weekday's slip
	Monday = "paleBlue", Tuesday = "tagGold", Wednesday = "lilac", Thursday = "tagRed", Friday = "tagGreen", Saturday = "orange", Sunday = "paleBlue",
}

local gui
function ClassBoard.showing() return gui ~= nil end
function ClassBoard.close()
	if gui then gui:Destroy(); gui = nil end
end

local function card(stage, i, day, mode, x, y)
	local frame = box(stage, "Day" .. i, x, y, 400, 400, i % 2 == 0 and 0.8 or -0.8)
	if day.isToday then paper(frame, "Edge", "goldBoard", i, -12, -12, 424, 424) end
	paper(frame, "Sheet", "board", i, 0, 0, 400, 400)
	PaperUI.image(frame, "Pin", i % 2 == 0 and Assets.hud.pinRed or Assets.hud.pinBlue, 173, -28, 54, 54).ZIndex = 4
	local weekday = day.weekday:sub(1, 3)
	if day.isToday then
		words(paper(frame, "Weekday", COLOURS[day.weekday], 0, 26, 28, 150, 72, -2), weekday, 10, 0, 130, 72, 48)
		words(paper(frame, "Today", "tagRed", 1, 180, 24, 196, 76, 2), "TODAY", 12, 0, 172, 76, 48)
	else
		words(paper(frame, "Weekday", COLOURS[day.weekday], 0, 90, 24, 220, 74, -1), weekday, 15, 0, 190, 74, 52)
	end
	local name = mode and Schedule.NAMES[mode] or "Normal matches"
	if day.isToday then
		ClassBoard.picture(frame, mode, 70, 104, 260, 120)
		words(frame, name, 24, 224, 352, 64, 54)
		local play = PaperUI.button(frame, "PlayIt", Assets.deskMenu.stripGreen, "Play it", 45, 292, 310, 94, -1, function()
			ClassBoard.close()
			if ClassBoard.play then ClassBoard.play() end
		end, 64)
		play.ZIndex = 5
	else
		ClassBoard.picture(frame, mode, 70, 102, 260, 140)
		local label = words(frame, name:gsub("^Steal the ", "Steal the\n"), 24, 244, 352, day.isTomorrow and 96 or 130, 58)
		label.TextWrapped = true
		if day.isTomorrow then words(paper(frame, "Tomorrow", "row", 2, 90, 340, 220, 52, -2), "Tomorrow", 10, 0, 200, 52, 36) end
	end
end

function ClassBoard.open()
	if gui or player:GetAttribute("InMatch") then return end
	require(script.Parent.Audio).opened("board")
	local made, stage = ClassBoard.popup("ClassBoard", 1860, 1060, 1)
	gui = made
	-- The shop window's green board: its four tiles.
	for i, id in Assets.shop.window do
		local tile = PaperUI.image(stage, "Board" .. i, id, 10 + (i - 1) % 2 * 920, 10 + (i - 1) // 2 * 520, 920, 520)
		tile.ScaleType = Enum.ScaleType.Stretch
	end
	local title = words(stage, "Class Schedule", 430, 38, 1000, 120, 96)
	title.TextColor3 = Color3.new(1, 1, 1)
	PaperUI.blackOutline(title)
	PaperUI.button(stage, "Close", Assets.shop.close, "", 1690, 52, 112, 112, 0, ClassBoard.close, 10).ZIndex = 5
	local ready = {}
	for _, mode in string.split(Root:GetAttribute("DaysReady") or "", ",") do ready[mode] = true end
	for i, day in Schedule.week(workspace:GetServerTimeNow(), ready) do
		local mode = day.isToday and Root:GetAttribute("Today") or day.mode -- (the server's word for today)
		if i <= 4 then card(stage, i, day, mode, 80 + (i - 1) * 434, 172)
		else card(stage, i, day, mode, 297 + (i - 5) * 434, 594) end
	end
end

player:GetAttributeChangedSignal("InMatch"):Connect(function() if player:GetAttribute("InMatch") then ClassBoard.close() end end)

return ClassBoard
