-- The note before Roblox's buy box on every Robux part purchase (Alan 2026-12-12 and 2026-12-13: too wordy for a line
-- beside the button, so a note pops up and Buy is pressed again on it). It shows the part's price and, above your
-- level, the price of getting it early, then what Prestige does to the part (CommerceRules.prestigeWarning).
-- Opened from the Hangar's buy row and its "Not enough Paper" note, the fold offer card and the shop's part cards.
local Players = game:GetService("Players")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Rules = require(Root.Shared.CommerceRules)
local Prices = require(Root.Shared.RobuxPrices) -- Roblox's price for this player
local PaperUI = require(script.Parent.PaperUI)
local Audio = require(script.Parent.Audio)

local PartBuyNote = {}
local W, TOP, BOTTOM, SIDE = 1400, 120, 85, 150 -- the note's width; clear paper above (its tape), below and beside the words
local LINE = 68 -- one line of the 54-point words
local cover, sheet, note

-- part: the catalog's row; buy(): opens Roblox's buy box (the screen's own action).
function PartBuyNote.show(part, buy)
	if not cover then
		cover, sheet = PaperUI.screen(Players.LocalPlayer:WaitForChild("PlayerGui"), "PartBuyNote", {})
		cover.Parent.DisplayOrder = 20 -- over every menu and the fold card it can be opened from
		-- An overlay catches every tap: only Buy and Cancel leave it (docs/workshop/lessons.md).
		local catch = Instance.new("TextButton")
		catch.Name, catch.Text, catch.AutoButtonColor, catch.BackgroundTransparency = "Catch", "", false, 1
		catch.Size, catch.ZIndex, catch.Parent = UDim2.fromScale(1, 1), 0, cover
	end
	if note then note:Destroy() end
	local level = Players.LocalPlayer:GetAttribute("Level") or 1
	local total, base, skip = Prices.part(part, level)
	-- The paper fits its words: a skip adds a price line and the warning's last sentence (one sentence a line).
	local priceLines, warnLines = skip > 0 and 2 or 1, skip > 0 and 3 or 2
	local priceY = TOP + 100
	local warnY = priceY + priceLines * LINE + 24
	local buttonY = warnY + warnLines * LINE + 30
	local H = buttonY + 104 + BOTTOM
	-- The sticky note sliced so it can be taller than its picture without stretching its tape or peeled corner.
	note = PaperUI.image(sheet, "Note", Assets.ingame.stickyWide, (PaperUI.W - W) / 2, (PaperUI.H - H) / 2, W, H)
	note.ScaleType, note.SliceCenter, note.SliceScale = Enum.ScaleType.Slice, Rect.new(120, 120, 880, 280), W / 1024
	Instance.new("UIScale", note).Scale = PaperUI.isPhone() and 1.25 or 1 -- a phone's sheet is drawn at about a third: the note fills more of it
	local name = PaperUI.loud(PaperUI.words(note, "Name", part.name, SIDE, TOP, W - 2 * SIDE, 90, 72))
	local prices = PaperUI.words(note, "Prices", skip > 0
		and string.format("The part: %s Robux\nTo get it before Level %d: %s Robux", PaperUI.commas(base), part.min_level, PaperUI.commas(skip))
		or string.format("The part: %s Robux", PaperUI.commas(base)), SIDE, priceY, W - 2 * SIDE, priceLines * LINE, 54)
	local warning = PaperUI.words(note, "Prestige", (Rules.prestigeWarning(part.min_level, level):gsub("%. ", ".\n")), SIDE, warnY, W - 2 * SIDE, warnLines * LINE, 54)
	for _, words in { name, prices, warning } do words.TextXAlignment, words.TextWrapped = Enum.TextXAlignment.Center, true end
	local function close() cover.Visible = false end
	PaperUI.robuxButton(note, "Buy", 290, buttonY, 480, 104, "Buy", PaperUI.commas(total), 52, function() close(); buy() end)
	PaperUI.button(note, "Cancel", Assets.mainmenu.strip.red, "Cancel", 810, buttonY, 300, 104, 1, close, 52)
	cover.Visible = true
	Audio.opened()
end

return PartBuyNote
