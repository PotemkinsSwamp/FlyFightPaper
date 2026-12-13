-- The note before Roblox's buy box on every Robux part purchase (Alan 2026-12-12 and 2026-12-13: too wordy for a line
-- beside the button, so a note pops up and Buy is pressed again on it). It shows the part's price and, above your
-- level, the price of getting it early, then what Prestige does to the part (CommerceRules.prestigeWarning).
-- Opened from the Hangar's buy row and its "Not enough Paper" note, the fold offer card and the shop's part cards.
-- Layered paper, no sticky note or tape (Alan 2026-12-13): a cream sheet, the part's name on a pinned blue strip laid
-- over its top edge (yellow on a dark plate was hard to read, his word), each price on a pinned notebook slip, the
-- Prestige words on the sheet, the buttons on paper strips.
local Players = game:GetService("Players")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Rules = require(Root.Shared.CommerceRules)
local Prices = require(Root.Shared.RobuxPrices) -- Roblox's price for this player
local PaperUI = require(script.Parent.PaperUI)
local Audio = require(script.Parent.Audio)

local PartBuyNote = {}
local W, SIDE = 1400, 150 -- the sheet's width; clear paper beside the words
local LINE, SLIP = 68, 100 -- one line of the 54-point words; a price slip's height
local WHITE = Color3.new(1, 1, 1) -- the usual lettering on paper pieces: white with a dark edge (Alan 2026-12-02)
local cover, sheet, note

-- A piece of paper lying on the one under it: its own soft shadow first, then the paper.
local function paper(parent, name, id, x, y, w, h, turn)
	local shade = PaperUI.image(parent, name .. "Shadow", id, x + 4, y + 6, w, h, turn)
	shade.ScaleType, shade.ImageColor3, shade.ImageTransparency = Enum.ScaleType.Stretch, Color3.new(0, 0, 0), 0.8
	local piece = PaperUI.image(parent, name, id, x, y, w, h, turn)
	piece.ScaleType = Enum.ScaleType.Stretch
	return piece
end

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
	local priceLines = { string.format("The part: %s Robux", PaperUI.commas(base)) }
	if skip > 0 then table.insert(priceLines, string.format("To get it before Level %d: %s Robux", part.min_level, PaperUI.commas(skip))) end
	-- The paper fits its words: a skip adds a price slip and the warning's last sentence (one sentence a line).
	local warnLines = skip > 0 and 3 or 2
	local GAP = 24 -- between the two slips: the second one's pin stays clear of the first
	local priceY = 136
	local warnY = priceY + #priceLines * (SLIP + GAP) - GAP + 26
	local buttonY = warnY + warnLines * LINE + 18
	local H = buttonY + 104 + 72
	-- The chest prize's cream sheet, sliced so its torn edges keep their shape at this size.
	note = PaperUI.image(sheet, "Note", Assets.ingame.prizePaper, (PaperUI.W - W) / 2, (PaperUI.H - H) / 2, W, H)
	-- (Roblox keeps the 1650 x 760 picture at 1024 x 472: the slice is in those pixels.)
	note.ScaleType, note.SliceCenter, note.SliceScale = Enum.ScaleType.Slice, Rect.new(93, 93, 931, 379), W / 1024
	Instance.new("UIScale", note).Scale = PaperUI.isPhone() and 1.25 or 1 -- a phone's sheet is drawn at about a third: the note fills more of it
	local plate = paper(note, "Plate", Assets.mainmenu.strip.blue, (W - 800) / 2, -34, 800, 124, -1.5)
	local name = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(plate, "Name", part.name, 60, 12, 680, 96, 68)))
	name.TextColor3, name.TextXAlignment = WHITE, Enum.TextXAlignment.Center
	for i, line in priceLines do
		local slip = paper(note, "Price" .. i, Assets.hud.slip, (W - 1000) / 2 + (i == 1 and -8 or 8), priceY + (i - 1) * (SLIP + GAP), 1000, SLIP, i == 1 and -0.8 or 0.7)
		PaperUI.image(slip, "Pin", Assets.hud.pinRed, 16, -12, 46, 46)
		-- Dark crayon on the slip (white letters on white paper read as hollow outlines here, seen in Play 2026-12-13).
		local words = PaperUI.loud(PaperUI.words(slip, "Words", line, 100, 12, 860, SLIP - 20, 56)) -- right of the slip's holes and red line
		words.TextXAlignment = Enum.TextXAlignment.Center
	end
	local warning = PaperUI.words(note, "Prestige", (Rules.prestigeWarning(part.min_level, level):gsub("%. ", ".\n")), SIDE, warnY, W - 2 * SIDE, warnLines * LINE, 54)
	warning.TextXAlignment, warning.TextWrapped = Enum.TextXAlignment.Center, true
	local function close() cover.Visible = false end
	PaperUI.robuxButton(note, "Buy", 290, buttonY, 480, 104, "Buy", PaperUI.commas(total), 52, function() close(); buy() end)
	PaperUI.button(note, "Cancel", Assets.mainmenu.strip.red, "Cancel", 810, buttonY, 300, 104, 1, close, 52)
	cover.Visible = true
	Audio.opened()
end

return PartBuyNote
