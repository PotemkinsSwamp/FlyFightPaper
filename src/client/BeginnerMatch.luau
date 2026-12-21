-- The friend message (Alan 2026-12-20, docs/decisions/2026-12-20-matchmaking-mix.md): a beginner who arrives in a
-- players' room with a friend there is asked, before the menu can be used, whether to play one beginner match first.
-- The server asks (player attribute BeginnerOffer, Matchmaking:offer) and acts on the answer (beginnerChoice): "Play
-- beginner match" moves them to a room of their own, "Join friend" keeps them. One notebook sheet, the beta welcome's
-- (BetaWelcome: every line on a ruled line, right of the red margin), the two buttons taped on its lines; everything
-- behind is dimmed and takes no taps. Studio: Dev > Time capsule > "Friend message".
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local UIArt = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local Sheet = require(script.Parent.BetaWelcome)
local BeginnerMatch = {}

local W, H = Sheet.SHEET_W, Sheet.SHEET_H
local RULE, LEFT, INNER = Sheet.RULE, Sheet.LEFT, Sheet.INNER
-- [ruled line] = its words (Alan's sentence, then what happens next).
local LETTER = {
	[2] = "We recommend playing one beginner match",
	[3] = "to learn the game before joining other",
	[4] = "players.",
	[6] = "In a beginner match you fly with bots.",
	[7] = "After it, you fly back to your friend.",
}

local showing = false
function BeginnerMatch.showing() return showing end

function BeginnerMatch.show(playerGui, done)
	if showing then return end
	showing = true
	require(script.Parent.Audio).opened("paper")
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "BeginnerMatch", true, false, 31 -- (over the beta welcome)
	local dim = Instance.new("TextButton") -- (a button so taps behind it land nowhere)
	dim.Name, dim.Text, dim.AutoButtonColor, dim.BorderSizePixel = "Dim", "", false, 0
	dim.BackgroundColor3, dim.BackgroundTransparency, dim.Size, dim.Parent = Color3.new(0, 0, 0), 0.45, UDim2.fromScale(1, 1), gui
	local sheet = Instance.new("Frame")
	sheet.Name, sheet.BackgroundTransparency, sheet.Size, sheet.Rotation = "Letter", 1, UDim2.fromOffset(W, H), -1
	sheet.AnchorPoint, sheet.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	local fit = Instance.new("UIScale")
	fit.Parent, sheet.Parent = sheet, gui
	PaperUI.image(sheet, "Sheet", UIArt.unlock.sheet, 0, 0, W, H)
	Sheet.title(sheet, "Your friend is here!")
	for k, text in LETTER do Sheet.write(sheet, "Line" .. k, text, k, LEFT, INNER) end

	local function answer(choice)
		if not showing then return end
		showing = false
		gui:Destroy()
		Root.RoundAction:FireServer("beginnerChoice", choice)
		if done then done() end
	end
	-- The recommended one first, greener and bigger (design-theory 2.8); both on the sheet's own lines.
	local play = PaperUI.button(sheet, "PlayBeginner", UIArt.mainmenu.strip.green, "Play beginner match", LEFT - 6, RULE[10] + 4, INNER + 12, 118, -1,
		function() answer("beginner") end, 54)
	local join = PaperUI.button(sheet, "JoinFriend", UIArt.mainmenu.strip.blue, "Join friend", LEFT + 52, RULE[14] + 4, INNER - 104, 104, 1,
		function() answer("friend") end, 50)
	for _, button in { play, join } do button.Label.TextColor3 = Color3.new(1, 1, 1); PaperUI.blackOutline(button.Label) end

	-- Whole on every screen: as big as fits, never scrolled.
	local grow = 1
	local function size()
		local view = gui.AbsoluteSize
		if view.X < 2 then return end
		fit.Scale = math.min((view.X - 30) / W, (view.Y - 16) / H, 1.15) * grow
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
	gui.Parent = playerGui
	PaperUI.popUp(function(k) grow = k; size() end)
end

-- Shows the question whenever the server asks it, outside a match. done: the menu's redraw.
function BeginnerMatch.start(playerGui, done)
	local player = Players.LocalPlayer
	local function check()
		if player:GetAttribute("BeginnerOffer") and not player:GetAttribute("InMatch") then BeginnerMatch.show(playerGui, done) end
	end
	player:GetAttributeChangedSignal("BeginnerOffer"):Connect(check)
	check()
end

return BeginnerMatch
