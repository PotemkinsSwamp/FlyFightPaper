-- The gun a first match unlocked (Alan 2026-12-24: "you unlocked this thing, equip it in the hangar"): once, after the podium, the
-- report card and the welcome chest, one sheet of paper with its picture, "You unlocked the Point Popper!" and one button, Equip
-- it, which brings the desk, where it stands lit on the workbench (FirstVisit.bench). It replaces "What next?" with its three
-- choices. The next round starting puts it away: the gun is on the workbench whenever they come. MenuController shows it.
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local UnlockCard = {}

local W, H, DISC, BUTTON = 760, 700, 330, Vector2.new(440, 115) -- 1080p sizes

-- item: UnlockMoment.items' entry; hold(on): frees the mouse and pauses the controls (MenuController's); equip(): the button. Yields
-- until it is gone.
function UnlockCard.show(item, hold, equip)
	require(script.Parent.Audio).opened("paper")
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "UnlockCard", true, false, 8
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
	local function size() fit.Scale = math.min(gui.AbsoluteSize.Y / 1080 * (PaperUI.isPhone() and 1.25 or 1), gui.AbsoluteSize.Y / (H + 150), gui.AbsoluteSize.X / (W + 260)) * grow end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
	PaperUI.popUp(function(k) grow = k; size() end)

	local title = PaperUI.image(card, "Title", Assets.mainmenu.strip.blue, (W - 900) / 2, -46, 900, 128, -1)
	title.ScaleType = Enum.ScaleType.Stretch
	local words = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(title, "Words", "You unlocked the " .. item.part.name .. "!", 60, 12, 780, 100, 66)))
	words.TextColor3, words.TextXAlignment = Color3.new(1, 1, 1), Enum.TextXAlignment.Center
	PaperUI.fitWords(words, 780)
	PaperUI.image(card, "Disc", Assets.shop.circlePale, (W - DISC) / 2, 128, DISC, DISC)
	local picture = require(script.Parent.UnlockMoment).view(card, item, (W - DISC * 0.84) / 2, 128 + DISC * 0.08, DISC * 0.84, DISC * 0.84)
	picture.ZIndex = 2

	local closed = false
	local function close()
		if closed then return end
		closed = true
		gui:Destroy()
		hold(false)
	end
	local button = PaperUI.button(card, "Equip", Assets.mainmenu.strip.green, "Equip it", (W - BUTTON.X) / 2, H - BUTTON.Y - 76, BUTTON.X, BUTTON.Y, 1, function() equip(); close() end, 68)
	PaperUI.blackOutline(button.Label).TextColor3 = Color3.new(1, 1, 1)
	local press = game:GetService("UserInputService").InputBegan:Connect(function(input) if input.KeyCode == Enum.KeyCode.ButtonA then equip(); close() end end)
	local watch = Root:WaitForChild("RoundView").OnClientEvent:Connect(function(snap) if type(snap) == "table" and snap.phase == "ACTIVE" then close() end end)
	while not closed do task.wait(0.1) end
	press:Disconnect()
	watch:Disconnect()
end

return UnlockCard
