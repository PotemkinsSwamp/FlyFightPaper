-- The Crash Course's offer (Alan 2026-12-24, docs/decisions/2026-12-24-crash-course-and-calm-camera.md): one sheet of paper over the
-- game: the Sticker chest, how long the course takes and that this chest is its prize, what that chest costs in the shop (its real Robux
-- price), Play and Keep fighting. MenuController shows it once, after a first match or at the desk on the next visit. A no is a no.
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
-- even: two equal buttons, the no in the yellow that flies. Yields; true = yes, false = no, nil = a round or a duel started over it.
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
	while not closed do
		task.wait(0.1)
		if Root:GetAttribute("Duel") then close(nil) end -- (nor over a duel: asked again after the next match)
	end
	press:Disconnect()
	watch:Disconnect()
	return answer
end

local function offer(card, text)
	local kind = require(Root.Generated.Economy).crash_course.chest
	local chest = Looks.chest(kind)
	PaperUI.image(card, "Rays", Assets.shop.rays, 60, 116, 360, 360).ImageTransparency = 0.35
	local picture = require(script.Parent.ChestArtwork).picture(PaperUI.image(card, "Chest", "", 96, 148, 288, 288), chest)
	picture.ZIndex = 2
	local line = PaperUI.words(card, "Line", text, 424, 112, 380, 236, 46)
	line.TextWrapped, line.TextScaled = true, true
	Instance.new("UITextSizeConstraint", line).MaxTextSize = 46
	local worth = Instance.new("Frame")
	worth.Name, worth.BackgroundTransparency, worth.Size, worth.Position, worth.Rotation, worth.Parent = "Worth", 1, UDim2.fromOffset(350, 84), UDim2.fromOffset(428, 366), -1.5, card
	TornPaper.dress(worth, "tagGold", 0)
	local price = PaperUI.loud(PaperUI.words(worth, "Words", "Worth " .. Prices.robux("chest_" .. kind, chest.robux) .. " Robux", 24, 12, 302, 60, 42))
	price.TextXAlignment, price.TextScaled, price.ZIndex = Enum.TextXAlignment.Center, true, 3
	Instance.new("UITextSizeConstraint", price).MaxTextSize = 42
end
-- After a match. half: they flew the first desk's quick lesson, so only its second half is left.
function CrashOffer.show(hold, half)
	return CrashOffer.ask(hold, 660, half and "Halfway there!" or "Crash Course", "Play", "Keep fighting", function(card)
		offer(card, half and "Finish the Crash Course and win this chest!\nIt takes 1 minute." or "Do the Crash Course and win this chest!\nIt takes 2 minutes.")
	end)
end
-- The very first desk (FirstVisit). True: the quick lesson, the course's first half; the rest is offered after the first match. Alan 2026-12-30:
-- the chest is for the whole course, either way, so that is said first and each button says what it does.
function CrashOffer.start(hold)
	return CrashOffer.ask(hold, 780, "Welcome, pilot!", "Quick lesson", "Play now", function(card)
		offer(card, "Finish the whole Crash Course and win this chest!")
		for i, text in { "Now: its first part,\nunder 1 minute.", "Play first. The whole\ncourse later: 2 minutes." } do
			local plate = Instance.new("Frame")
			plate.Name, plate.BackgroundTransparency, plate.Size, plate.Position, plate.Rotation, plate.Parent = "Way" .. i, 1, UDim2.fromOffset(376, 112), UDim2.fromOffset(i == 1 and 45 or 439, 482), i == 1 and -0.8 or 0.8, card
			TornPaper.dress(plate, "cream", i)
			local words = PaperUI.words(plate, "Words", text, 22, 12, 332, 88, 37)
			words.TextXAlignment, words.TextYAlignment, words.TextScaled, words.ZIndex = Enum.TextXAlignment.Center, Enum.TextYAlignment.Center, true, 3
			Instance.new("UITextSizeConstraint", words).MaxTextSize = 37
		end
	end, true)
end

return CrashOffer
