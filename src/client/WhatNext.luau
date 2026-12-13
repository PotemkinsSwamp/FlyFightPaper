-- "What next?" (FIRST-MINUTES-PLAN piece 7; look OK'd by Alan 2026-12-04, .planning/what-next/preview.py): once, at
-- the end of a first visit's first match, after the report card and the Gift Calendar, a notebook sheet over the game
-- with three strips: Keep playing (the pick, biggest: just closes it), Learn more (the main menu, then the Training
-- board), Main menu (leaves the match). Alan 2026-12-05 (it came up mid-flight with the mouse locked): everything
-- behind is dimmed and takes no taps, and the mouse is free while it shows (choices.hold). The next round starting
-- puts it away too. MenuController shows it.
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local UIArt = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local ScreenFit = require(script.Parent.ScreenFit)
local WhatNext = {}

local SHEET_W, SHEET_H = 470, 631 -- the unlock moment's notebook sheet at 470 points wide (763 x 1024 picture)
local ROWS = { -- picture, width, height (each strip's own shape), words, word size, the line under it
	{ "green", 400, 100, "Keep playing", 48, "The next match, right here" },
	{ "blue", 330, 85, "Learn more", 36, "Short lessons in Training" },
	{ "red", 330, 85, "Main menu", 36, "Hangar, shop and rewards" },
}

-- choices: hold(on): frees the mouse and pauses the controls (MenuController's); learn(), menu(): what those strips do.
function WhatNext.show(choices)
	require(script.Parent.Audio).opened("paper")
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "WhatNext", true, false, 8
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local dim = Instance.new("TextButton") -- (a button so taps behind it land nowhere)
	dim.Name, dim.Text, dim.AutoButtonColor, dim.BorderSizePixel = "Dim", "", false, 0
	dim.BackgroundColor3, dim.BackgroundTransparency, dim.Size, dim.Parent = Color3.new(0, 0, 0), 0.45, UDim2.fromScale(1, 1), gui
	choices.hold(true)
	local card = Instance.new("Frame")
	card.Name, card.BackgroundTransparency, card.AnchorPoint = "Card", 1, Vector2.new(0.5, 0.5)
	card.Position, card.Size, card.Rotation = UDim2.fromScale(0.5, 0.52), UDim2.fromOffset(SHEET_W, SHEET_H), 1.2
	local fit = Instance.new("UIScale")
	fit.Parent, card.Parent = card, gui
	local grow = 1
	local function size() fit.Scale = math.min(ScreenFit.scale(ScreenFit.NOTE), (gui.AbsoluteSize.Y - 60) / (SHEET_H + 60)) * grow end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
	PaperUI.popUp(function(k) grow = k; size() end)

	local closed = false
	local function close()
		if closed then return end
		closed = true
		gui:Destroy()
		choices.hold(false)
	end
	PaperUI.image(card, "Sheet", UIArt.unlock.sheet, 0, 0, SHEET_W, SHEET_H)
	local tape = PaperUI.image(card, "Title", UIArt.unlock.tape, SHEET_W / 2 - 180, -46, 360, 99)
	PaperUI.blackOutline(PaperUI.loud(PaperUI.words(tape, "Words", "What next?", 0, -2, 360, 99, 56)))
	tape.Words.TextColor3, tape.Words.TextXAlignment = Color3.new(1, 1, 1), Enum.TextXAlignment.Center
	local y = 125
	for i, row in ROWS do
		local pick = i == 1 and close or i == 2 and function() close(); choices.learn() end or function() close(); choices.menu() end
		local strip = PaperUI.button(card, row[4], UIArt.mainmenu.strip[row[1]], row[4], SHEET_W / 2 + 12 - row[2] / 2, y, row[2], row[3], 0, pick, row[5])
		strip.Label.TextColor3 = Color3.new(1, 1, 1)
		PaperUI.blackOutline(strip.Label)
		PaperUI.ink(card, "Line" .. i, row[6], 40, y + row[3] + 2, SHEET_W - 56, 30, 24)
		y += row[3] + 68
	end

	-- The next round starting puts it away (ignored, it doesn't wait).
	local watch
	watch = Root:WaitForChild("RoundView").OnClientEvent:Connect(function(snap)
		if closed then watch:Disconnect() elseif type(snap) == "table" and snap.phase == "ACTIVE" then watch:Disconnect(); close() end
	end)
	return close
end

return WhatNext
