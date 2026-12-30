-- The Crash Course's offer (Alan 2026-12-24, docs/decisions/2026-12-24-crash-course-and-calm-camera.md): one sheet of paper over the
-- game: the Sticker chest, "3 minutes. Finish it and this chest is yours.", what that chest costs in the shop (its real Robux price),
-- Play and Keep fighting. MenuController shows it once, after a first match or at the desk on the next visit. A no is a no.
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Looks = require(Root.Shared.LooksRules)
local Prices = require(Root.Shared.RobuxPrices)
local PaperUI = require(script.Parent.PaperUI)
local TornPaper = require(script.Parent.TornPaper)
local CrashOffer = {}

local W = 860 -- 1080p sizes

-- The course's question sheet: a title, what draw(card) puts on it, a yes and a no. hold(on): frees the mouse and pauses the controls.
-- even: two equal buttons, the no in the yellow that flies. Yields; true = yes, false = no, nil = a round started over it, or CrashOffer.close().
function CrashOffer.ask(hold, H, heading, yes, nope, draw, even)
	require(script.Parent.Audio).opened("paper")
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "CrashOffer", true, false, 13
	gui.ZIndexBehavior, gui.Parent = Enum.ZIndexBehavior.Sibling, Players.LocalPlayer:WaitForChild("PlayerGui")
	local dim = Instance.new("TextButton") -- (a button so taps behind it land nowhere)
	dim.Name, dim.Text, dim.AutoButtonColor, dim.BorderSizePixel = "Dim", "", false, 0
	dim.BackgroundColor3, dim.BackgroundTransparency, dim.Size, dim.Parent = Color3.new(0, 0, 0), 0.45, UDim2.fromScale(1, 1), gui
	hold(true)
	local card = PaperUI.image(gui, "Card", Assets.ingame.prizePaper, 0, 0, W, H)
	card.AnchorPoint, card.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.53)
	card.ScaleType, card.SliceCenter, card.SliceScale = Enum.ScaleType.Slice, Rect.new(93, 93, 931, 379), 1.1
	local fit, grow = Instance.new("UIScale"), 1
	fit.Parent = card
	local function size() fit.Scale = math.min(gui.AbsoluteSize.Y / 1080 * (PaperUI.isPhone() and 1.3 or 1), gui.AbsoluteSize.Y / (H + 130), gui.AbsoluteSize.X / (W + 200)) * grow end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
	PaperUI.popUp(function(k) grow = k; size() end)

	local title = PaperUI.image(card, "Title", Assets.mainmenu.strip.blue, (W - 720) / 2, -44, 720, 128, -1)
	title.ScaleType = Enum.ScaleType.Stretch
	local words = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(title, "Words", heading, 60, 12, 600, 100, 76)))
	words.TextColor3, words.TextXAlignment = Color3.new(1, 1, 1), Enum.TextXAlignment.Center

	draw(card)

	local answer, closed = nil, false
	local function close(value)
		if closed then return end
		answer, closed = value, true
		gui:Destroy()
		hold(false)
	end
	CrashOffer.close = close
	local play = PaperUI.button(card, "Play", Assets.mainmenu.strip.green, yes, even and 48 or 62, H - 172, even and 370 or 400, 122, 1, function() close(true) end, 74)
	PaperUI.blackOutline(play.Label).TextColor3 = Color3.new(1, 1, 1)
	local no = PaperUI.button(card, "No", even and Assets.mainmenu.strip.yellow or Assets.mainmenu.strip.red, nope, even and 442 or 492, even and H - 172 or H - 162, even and 370 or 310, even and 122 or 102, -1, function() close(false) end, even and 74 or 44)
	PaperUI.blackOutline(no.Label).TextColor3 = Color3.new(1, 1, 1)
	local press = game:GetService("UserInputService").InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.ButtonA then close(true) elseif input.KeyCode == Enum.KeyCode.ButtonB then close(false) end
	end)
	local seen -- the phase when it came up: at the desk of a running round it stays; a round starting over it puts it away
	local watch = Root:WaitForChild("RoundView").OnClientEvent:Connect(function(snap)
		if type(snap) ~= "table" then return end
		if seen and seen ~= "ACTIVE" and snap.phase == "ACTIVE" then close(nil) end
		seen = snap.phase
	end)
	while not closed do task.wait(0.1) end
	press:Disconnect()
	watch:Disconnect()
	return answer
end

local function offer(card, flown)
	local kind = require(Root.Generated.Economy).crash_course.chest
	local chest = Looks.chest(kind)
	PaperUI.image(card, "Rays", Assets.shop.rays, 60, 116, 360, 360).ImageTransparency = 0.35
	local picture = require(script.Parent.ChestArtwork).picture(PaperUI.image(card, "Chest", "", 96, 148, 288, 288), chest)
	picture.ZIndex = 2
	local line = PaperUI.words(card, "Line", "Now that you've played, want to " .. (flown and "finish" or "do") .. " the Crash Course for a reward?" .. (flown and "" or "\nIt takes 3 minutes."), 424, 112, 380, 236, 46)
	line.TextWrapped, line.TextScaled = true, true
	Instance.new("UITextSizeConstraint", line).MaxTextSize = 46
	local worth = Instance.new("Frame")
	worth.Name, worth.BackgroundTransparency, worth.Size, worth.Position, worth.Rotation, worth.Parent = "Worth", 1, UDim2.fromOffset(350, 84), UDim2.fromOffset(428, 366), -1.5, card
	TornPaper.dress(worth, "tagGold", 0)
	local price = PaperUI.loud(PaperUI.words(worth, "Words", "Worth " .. Prices.robux("chest_" .. kind, chest.robux) .. " Robux", 24, 12, 302, 60, 42))
	price.TextXAlignment, price.TextScaled, price.ZIndex = Enum.TextXAlignment.Center, true, 3
	Instance.new("UITextSizeConstraint", price).MaxTextSize = 42
end
-- flown: the quick lesson was had, so only the second half is left.
function CrashOffer.show(hold, flown) return CrashOffer.ask(hold, 660, "Crash Course", "Play", "Keep fighting", function(card) offer(card, flown) end) end
-- A question in words (the course's own: "Crazy flying?").
function CrashOffer.question(hold, heading, text, yes, no)
	return CrashOffer.ask(hold, 480, heading, yes or "Yes!", no or "No thanks", function(card)
		local line = PaperUI.words(card, "Line", text, 80, 104, 700, 180, 50)
		line.TextWrapped, line.TextScaled, line.TextXAlignment = true, true, Enum.TextXAlignment.Center
		Instance.new("UITextSizeConstraint", line).MaxTextSize = 50
	end, yes ~= nil)
end
-- The very first desk (FirstVisit). True: the lesson.
function CrashOffer.start(hold)
	return CrashOffer.question(hold, "Welcome, pilot!", "Want a 1-minute quick lesson\nto learn how to play?\nOr play now and learn later?", "Quick lesson", "Play now")
end

return CrashOffer
