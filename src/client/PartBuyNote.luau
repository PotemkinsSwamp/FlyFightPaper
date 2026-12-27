-- The note before Roblox's buy box on every Robux part purchase (Alan 2026-12-12 and 2026-12-13: too wordy for a line
-- beside the button, so a note pops up and Buy is pressed again on it). It shows the part's price and, above your
-- level, the price of getting it early, then what Prestige does to the part (CommerceRules.prestigeWarning).
-- Opened from the Hangar's buy row and its "Not enough Paper" note, the fold cam's weapon card and the shop's part cards.
-- The "Not enough Paper" note (PartBuyNote.short) is the same paper: both ways to get the part.
-- Layered paper, no sticky note or tape (Alan 2026-12-13): a cream sheet, the title on a pinned blue strip laid
-- over its top edge (yellow on a dark plate was hard to read, his word), each line on a pinned notebook slip, the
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
local LINE, SLIP, GAP = 68, 100, 24 -- one line of the 54-point words; a slip's height; between slips (pins stay clear)
local TOP = 136 -- the first slip, under the title strip
local WHITE = Color3.new(1, 1, 1) -- the usual lettering on paper pieces: white with a dark edge (Alan 2026-12-02)
local RED = Color3.fromRGB(170, 30, 30) -- can't afford: red words that also say how much (design rule 1.9)
local cover, sheet, note

-- A piece of paper lying on the one under it: its own soft shadow first, then the paper.
local function paper(parent, name, id, x, y, w, h, turn)
	local shade = PaperUI.image(parent, name .. "Shadow", id, x + 4, y + 6, w, h, turn)
	shade.ScaleType, shade.ImageColor3, shade.ImageTransparency = Enum.ScaleType.Stretch, Color3.new(0, 0, 0), 0.8
	local piece = PaperUI.image(parent, name, id, x, y, w, h, turn)
	piece.ScaleType = Enum.ScaleType.Stretch
	return piece
end

local function close()
	cover.Visible = false
	-- Its 3D planes (WearPicker's) go too: hidden they still take memory, and every open builds the note afresh.
	if note then for _, item in note:GetDescendants() do if item:IsA("ViewportFrame") then item:Destroy() end end end
end

-- A fresh cream sheet h tall in the middle of the screen, its title on the pinned blue strip over the top edge.
local function sheetFor(h, title)
	if not cover then
		cover, sheet = PaperUI.screen(Players.LocalPlayer:WaitForChild("PlayerGui"), "PartBuyNote", {})
		cover.Parent.DisplayOrder = 20 -- over every menu and the fold cam it can be opened from
		-- An overlay catches every tap: only its own buttons leave it (docs/workshop/lessons.md).
		local catch = Instance.new("TextButton")
		catch.Name, catch.Text, catch.AutoButtonColor, catch.BackgroundTransparency = "Catch", "", false, 1
		catch.Size, catch.ZIndex, catch.Parent = UDim2.fromScale(1, 1), 0, cover
	end
	if note then note:Destroy() end
	-- The chest prize's cream sheet, sliced so its torn edges keep their shape at this size.
	note = PaperUI.image(sheet, "Note", Assets.ingame.prizePaper, (PaperUI.W - W) / 2, (PaperUI.H - h) / 2, W, h)
	-- (Roblox keeps the 1650 x 760 picture at 1024 x 472: the slice is in those pixels.)
	note.ScaleType, note.SliceCenter, note.SliceScale = Enum.ScaleType.Slice, Rect.new(93, 93, 931, 379), W / 1024
	Instance.new("UIScale", note).Scale = PaperUI.isPhone() and math.min(1.25, 1060 / (h + 100)) or 1 -- a phone's sheet is drawn at about a third: the note fills more of it, never past its edges
	local plate = paper(note, "Plate", Assets.mainmenu.strip.blue, (W - 800) / 2, -34, 800, 124, -1.5)
	local name = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(plate, "Name", title, 60, 12, 680, 96, 68)))
	name.TextColor3, name.TextXAlignment = WHITE, Enum.TextXAlignment.Center
	PaperUI.fitWords(name, 680)
	return note
end

-- The i-th pinned notebook slip under the title, its words in dark crayon (white letters on white paper read as
-- hollow outlines here, seen in Play 2026-12-13); returns the next free height.
local function slip(i, text, colour)
	local y = TOP + (i - 1) * (SLIP + GAP)
	local piece = paper(note, "Slip" .. i, Assets.hud.slip, (W - 1000) / 2 + (i == 1 and -8 or 8), y, 1000, SLIP, i == 1 and -0.8 or 0.7)
	PaperUI.image(piece, "Pin", Assets.hud.pinRed, 16, -12, 46, 46)
	local words = PaperUI.loud(PaperUI.words(piece, "Words", text, 100, 12, 860, SLIP - 20, 56)) -- right of the slip's holes and red line
	words.TextXAlignment, words.TextColor3 = Enum.TextXAlignment.Center, colour or PaperUI.INK
	PaperUI.fitWords(words, 860)
	return y + SLIP + GAP
end

function PartBuyNote.isOpen() return cover ~= nil and cover.Visible end -- (the fold cam waits while it is)

local function shown()
	cover.Visible = true
	Audio.opened()
end
-- The same paper for another question (WearPicker: which loadouts a prize goes on): the sheet, then open, then close.
PartBuyNote.sheet, PartBuyNote.open, PartBuyNote.close = sheetFor, shown, close

-- part: the catalog's row; buy(): opens Roblox's buy box (the screen's own action).
function PartBuyNote.show(part, buy)
	local level = Players.LocalPlayer:GetAttribute("Level") or 1
	local total, base, skip = Prices.part(part, level)
	local lines = { string.format("The part: %s Robux", PaperUI.commas(base)) }
	if skip > 0 then table.insert(lines, string.format("To get it before Level %d: %s Robux", part.min_level, PaperUI.commas(skip))) end
	-- The paper fits its words: a skip adds a price slip and the warning's last sentence (one sentence a line).
	local warnLines = skip > 0 and 3 or 2
	local warnY = TOP + #lines * (SLIP + GAP) - GAP + 26
	local buttonY = warnY + warnLines * LINE + 18
	sheetFor(buttonY + 104 + 72, part.name)
	for i, line in lines do slip(i, line) end
	local warning = PaperUI.words(note, "Prestige", (Rules.prestigeWarning(part.min_level, level):gsub("%. ", ".\n")), SIDE, warnY, W - 2 * SIDE, warnLines * LINE, 54)
	warning.TextXAlignment, warning.TextWrapped = Enum.TextXAlignment.Center, true
	PaperUI.robuxButton(note, "Buy", 290, buttonY, 480, 104, "Buy", PaperUI.commas(total), 52, function() close(); buy() end)
	PaperUI.button(note, "Cancel", Assets.mainmenu.strip.red, "Cancel", 810, buttonY, 300, 104, 1, close, 52)
	shown()
end

-- Short of Paper for a part (Alan 2026-11-12: a pop-up with both ways to get it, not a line under the cards; 2026-12-13:
-- the same paper as the buy note, no sticky note). have: your Paper; getPaper(): the shop; buy(): as for show.
function PartBuyNote.short(part, have, getPaper, buy)
	local level = Players.LocalPlayer:GetAttribute("Level") or 1
	sheetFor(TOP + 2 * (SLIP + GAP) + 26 + 104 + 72, "Not enough Paper")
	slip(1, string.format("%s costs %s Paper.", part.name, PaperUI.commas(part.paper_price)))
	local buttonY = slip(2, string.format("You need %s more.", PaperUI.commas(part.paper_price - have)), RED) + 26
	-- Paper's own yellow (the Hangar's Paper buy button), so it isn't the title strip's blue.
	PaperUI.button(note, "GetPaper", Assets.mainmenu.strip.yellow, "Get Paper", 230, buttonY, 400, 104, -1, function() close(); getPaper() end, 52)
	PaperUI.robuxButton(note, "UnlockNow", 690, buttonY, 480, 104, "Unlock now", PaperUI.commas((Prices.part(part, level))), 48,
		function() PartBuyNote.show(part, buy) end)
	-- The close X in its usual top-right corner, on the sheet.
	PaperUI.button(note, "Close", Assets.mainmenu.boxRed, "X", W - 130, 40, 72, 72, 2, close, 44)
	shown()
end

-- An upgrade Paper can't make now (why: its level, or too little Paper): a token fills the rest of the bar
-- (left: its small upgrades) all the same. One of yours, or for Robux (price) and used
-- on it at once. adds: "+3 Speed"; to: the condition it reaches; getPaper(): the shop, when Paper is all that is missing.
function PartBuyNote.token(name, way, adds, to, left, why, price, getPaper, go)
	local warnY = TOP + 3 * (SLIP + GAP) - GAP + 26
	local buttonY = warnY + 2 * LINE + 18
	sheetFor(buttonY + 104 + 72, price and "1 upgrade token" or "Use a token?")
	slip(1, string.format("%s: %s, %s", name, way, adds))
	slip(2, string.format("It becomes %s.", to))
	slip(3, why, why:find("^It saves") and Color3.fromRGB(21, 105, 39) or RED) -- (you picked the token yourself: good news)
	local words = PaperUI.words(note, "Prestige", (left < 3 and string.format("A token fills just the last %s now.\n", left == 1 and "box" or left .. " boxes") or "A token fills all three boxes at once.\n") .. "Upgrades start over when you prestige.", SIDE, warnY, W - 2 * SIDE, 2 * LINE, 54)
	words.TextXAlignment, words.TextWrapped = Enum.TextXAlignment.Center, true
	local x = getPaper and 690 or 290
	local function use() close(); go() end
	if price then PaperUI.robuxButton(note, "Buy", x, buttonY, 480, 104, "Buy", PaperUI.commas(price), 52, use)
	else PaperUI.button(note, "Use", Assets.mainmenu.strip.green, "Use 1 token", x, buttonY, 480, 104, -1, use, 52) end
	if getPaper then
		PaperUI.button(note, "GetPaper", Assets.mainmenu.strip.yellow, "Get Paper", 230, buttonY, 400, 104, -1, function() close(); getPaper() end, 52)
		PaperUI.button(note, "Close", Assets.mainmenu.boxRed, "X", W - 130, 40, 72, 72, 2, close, 44)
	else PaperUI.button(note, "Cancel", Assets.mainmenu.strip.red, "Cancel", 810, buttonY, 300, 104, 1, close, 52) end
	shown()
end

-- The shop's Upgrade: what the part is now and its choices, one a line (name, what it adds, its button). choices[i] = { text, gain
-- (nil: top speed reached), paper = its Paper, robux = a price, or token = uses one of yours; go() }.
-- why: what keeps Paper from paying for it.
function PartBuyNote.upgrade(title, now, choices, why)
	local warnY = TOP + (1 + #choices) * (SLIP + GAP) + 6
	sheetFor(warnY + 2 * LINE + 66, title)
	slip(1, now)
	for i, choice in choices do
		local y = TOP + i * (SLIP + GAP)
		local piece = paper(note, "Choice" .. i, Assets.hud.slip, 120, y, 780, SLIP, i == 1 and 0.5 or -0.5)
		local words = PaperUI.loud(PaperUI.words(piece, "Words", choice.text .. ": " .. (choice.gain or "top speed reached"), 84, 12, 670, SLIP - 20, 52))
		words.TextXAlignment, words.TextColor3 = Enum.TextXAlignment.Center, choice.gain and PaperUI.INK or Color3.fromRGB(110, 100, 92)
		PaperUI.fitWords(words, 670)
		local function go() close(); choice.go() end
		if not choice.gain then continue end
		if choice.robux then PaperUI.robuxButton(note, "Buy" .. i, 930, y - 2, 340, 104, "Buy", PaperUI.commas(choice.robux), 52, go)
		else
			local button = PaperUI.button(note, "Use" .. i, Assets.mainmenu.strip[choice.paper and "yellow" or "green"], choice.paper and PaperUI.commas(choice.paper) .. " Paper" or choice.token and "Use 1 token" or "Free", 930, y - 2, 340, 104, 1, go, 50)
			PaperUI.fitWords(button.Label, 300)
		end
	end
	local words = PaperUI.words(note, "Prestige", (why and why .. " A token skips that.\n" or "Unfold gives you everything back.\n") .. "Upgrades start over when you prestige.", SIDE, warnY, W - 2 * SIDE, 2 * LINE, 54)
	words.TextXAlignment, words.TextWrapped = Enum.TextXAlignment.Center, true
	PaperUI.button(note, "Close", Assets.mainmenu.boxRed, "X", W - 130, 40, 72, 72, 2, close, 44)
	shown()
end

-- Once, to whoever bought plane parts before they were free (Alan 2026-12-27): sorry, what you got back (credit:
-- PartUpgrades.credit), and how parts and tokens work now. done(): it was read.
function PartBuyNote.paidBack(credit, done)
	local commas, tokens = PaperUI.commas, credit.tokens .. (credit.tokens == 1 and " upgrade token" or " upgrade tokens")
	local plateY = TOP + 2 * (SLIP + GAP) + 10
	local wordsY = plateY + 104
	local buttonY = wordsY + 4 * 66 + 22
	sheetFor(buttonY + 104 + 64, "Plane parts are free now")
	slip(1, "Sorry, the game has changed. To pay you back:")
	slip(2, credit.tokens == 0 and "The " .. commas(credit.paper) .. " Paper you spent."
		or credit.paper == 0 and tokens .. " for the " .. commas(credit.robux) .. " Robux you spent."
		or commas(credit.paper) .. " Paper, and " .. tokens .. " for your " .. commas(credit.robux) .. " Robux.")
	local plate = paper(note, "How", Assets.mainmenu.strip.green, (W - 620) / 2, plateY, 620, 92, 0.8)
	local head = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(plate, "Words", "How parts work now", 50, 6, 520, 76, 54)))
	head.TextColor3, head.TextXAlignment = WHITE, Enum.TextXAlignment.Center
	PaperUI.fitWords(head, 520)
	for i, line in {
		"Every part is yours, and starts out Crumpled.",
		"Every three upgrades make it Creased, Crisp, then Mint.",
		"Upgrades cost Paper. One token makes three, at any level.",
		"You earn a free token every 10 levels.",
	} do
		local words = PaperUI.words(note, "Line" .. i, line, SIDE - 30, wordsY + (i - 1) * 66, W - 2 * SIDE + 60, 66, 54)
		words.TextXAlignment = Enum.TextXAlignment.Center
		PaperUI.fitWords(words, W - 2 * SIDE + 60)
	end
	PaperUI.button(note, "OK", Assets.mainmenu.strip.green, "Got it", (W - 340) / 2, buttonY, 340, 104, -1, function() close(); done() end, 52)
	shown()
end

-- Unfold: every upgrade taken back (Alan 2026-12-25). back, sheets: the tokens and the Paper you get; paper: its price now (0 = free, the first
-- time; the Paper that comes back pays for it too); next: the price after it; have: your Paper; go(nil) pays with Paper, go("robux") opens Roblox's box; getPaper(): the shop.
function PartBuyNote.unfold(back, sheets, paper, next, have, robux, go, getPaper)
	have += sheets
	local short = paper > have
	local third = paper == 0 and string.format("This one is free. The next costs %s Paper.", PaperUI.commas(next)) or short and string.format("You need %s more Paper.", PaperUI.commas(paper - have)) or nil
	local top = TOP + (third and 3 or 2) * (SLIP + GAP) + 26
	sheetFor(top + 104 + 72, "Unfold everything?")
	slip(1, "Every part goes back to Crumpled.")
	local tokens, sheetsBack = back == 1 and "1 token" or back .. " tokens", PaperUI.commas(sheets) .. " Paper"
	slip(2, string.format("You get %s back.", sheets == 0 and tokens or back == 0 and sheetsBack or tokens .. " and " .. sheetsBack))
	if third then slip(3, third, short and RED or nil) end
	if paper == 0 then
		PaperUI.button(note, "Unfold", Assets.mainmenu.strip.green, "Unfold, free", 270, top, 480, 104, -1, function() close(); go(nil) end, 52)
		PaperUI.button(note, "Cancel", Assets.mainmenu.strip.red, "Cancel", 830, top, 300, 104, 1, close, 52)
	else
		PaperUI.button(note, "Paper", Assets.mainmenu.strip.yellow, short and "Get Paper" or PaperUI.commas(paper) .. " Paper", 230, top, 440, 104, -1,
			function() close(); if short then getPaper() else go(nil) end end, 52)
		PaperUI.robuxButton(note, "Robux", 730, top, 440, 104, "or", PaperUI.commas(robux), 52, function() close(); go("robux") end)
		PaperUI.button(note, "Close", Assets.mainmenu.boxRed, "X", W - 130, 40, 72, 72, 2, close, 44)
	end
	shown()
end

return PartBuyNote
