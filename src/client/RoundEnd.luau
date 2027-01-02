-- The round end, played out in the room (Alan 2026-10-17, docs/decisions/2026-10-17-rounds-never-stop.md):
-- "Pencils down!", then the winners' cutscene (WinnersCutscene) with the results card; then the vote lap card (fly
-- through a ring, or press 1/2/3); then the next round's name. No menu opens.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local MatchRules = require(Root.Shared.MatchRules)
local Rounds = require(Root.Generated.Gameplay).rounds
local UIArt = require(Root.Shared.UIAssets)
local Ranks = require(Root.Shared.Ranks)
local RankPoints = require(Root.Shared.RankPoints)
local PER_RANK = require(Root.Generated.Gameplay).ranks.per_rank
local NameLine = require(script.Parent.NameLine)
local PaperUI = require(script.Parent.PaperUI)
local Report = require(script.Parent.Report)
local Audio = require(script.Parent.Audio)
local Cutscene = require(script.Parent.WinnersCutscene)
local Crowd = require(script.Parent.WinnersCrowd)
local WinnersSound = require(script.Parent.WinnersSound)
local LevelBar = require(script.Parent.LevelBar)
local PilotCard = require(script.Parent.PilotCard)
local CommerceRules = require(Root.Shared.CommerceRules)
local Prices = require(Root.Shared.RobuxPrices) -- Roblox's price for this player
local JarRules = require(Root.Generated.Economy).paper_jar
local TALLY_MAX = require(Root.Generated.Economy).tally.max_marks
local TallyMarks = require(Root.Shared.TallyMarks)
local TallyHelp = require(script.Parent.TallyHelp)
local FirstVisit = require(script.Parent.FirstVisit)
local TweenService = game:GetService("TweenService")

local MODES = { { "FFA", "Free-for-all" }, { "TDM", "Team dogfight" }, { "CONTROL", "Airspace Control" },
	{ "GRAB", "Paper Grab" }, { "INK", "Ink Spill" }, { "HOMEWORK", "Homework Turn-In" }, { "GOLD", "Gold Rush" }, { "LAST", "Last Plane Flying" }, { "BLIMP", "Blimp Battle" } }
local CLOSE_DEAF = 0.5 -- seconds: presses this soon after the card comes up don't close it (a thumb was still shooting)
local PLACES = { "1st", "2nd", "3rd" } -- then "4th".."12th" (ponytail: a room holds 12; 21st and up would need more)

local RoundEnd = {}

local function modeName(code)
	for _, mode in MODES do if mode[1] == code then return mode[2] end end
	return tostring(code)
end

function RoundEnd.start()
	local player = Players.LocalPlayer
	local cover, sheet = PaperUI.screen(player:WaitForChild("PlayerGui"), "RoundEnd", {}, true)
	cover.Parent.DisplayOrder = 6 -- under the menus, over the flight HUD
	cover.Active = false
	local words, image, button = PaperUI.words, PaperUI.image, PaperUI.button
	local help, showHelp = TallyHelp.new(player.PlayerGui), nil -- (showHelp: below, where your card is known)

	-- Top banner: a notebook strip with big crayon words and a smaller line under it.
	local banner = image(sheet, "Banner", UIArt.hud.notebook, 560, 106, 800, 150) -- (under the match strip, which counts down to the round)
	banner.ScaleType = Enum.ScaleType.Stretch
	-- Phones: the banner drops below Roblox's top bar, where the Menu button and match strip sit.
	PaperUI.phone(banner, { Position = UDim2.fromOffset(960, 245) })
	local headline = words(banner, "Headline", "", 80, 18, 650, 80, 72) -- (right of the red line; "Airspace Control" shrinks to fit)
	headline.TextScaled = true
	Instance.new("UITextSizeConstraint", headline).MaxTextSize = 72
	headline.TextXAlignment, headline.FontFace = Enum.TextXAlignment.Center, Font.fromEnum(Enum.Font.PermanentMarker)
	local subline = PaperUI.phone(words(banner, "Subline", "", 40, 92, 720, 44, 34), { TextSize = 40 })
	subline.TextXAlignment = Enum.TextXAlignment.Center

	-- Results card, a school report card (docs/plan/REPORT-CARD-PLAN.md, Alan 2026-11-11): the top five and your own
	-- row with folds, assists, crashes, points and a red-pen grade from their place; the teacher's note about the round;
	-- your Paper and XP with your level bar filling up. The card picture is only paper, printing and lines
	-- (tools/art/report_card.py); every word is game text. Free-for-all: one card on the right, its top box your place.
	-- Team rounds (Alan 2026-10-29: see both scores side by side): a card per team, Red left and Blue right, its top box
	-- the team score; the winners' card has the gold star.
	local card = Instance.new("Frame")
	card.Name, card.BackgroundTransparency, card.Size, card.Parent = "Results", 1, UDim2.fromOffset(1920, 1080), sheet
	-- Every cell keeps to its own column (Alan 2026-10-29: a long name ran into the numbers): its words are `size`
	-- points (`phoneSize` on a phone) and shrink, on one line, until they fit.
	local function cell(page, name, text, x, y, w, h, size, centred, phoneSize)
		local label = words(page, name, text, x, y, w, h, size)
		label.TextWrapped, label.TextScaled = false, true -- (this order: turning wrap off after turns shrink off)
		if centred then label.TextXAlignment = Enum.TextXAlignment.Center end
		local cap = Instance.new("UITextSizeConstraint")
		cap.Parent = label
		PaperUI.onPhone(function(phone) cap.MaxTextSize = phone and phoneSize or size end)
		return label
	end
	-- The card's table (keep in step with report_card.py): place | pupil | folds | assists | crashes | pts | grade.
	local COLS = { 40, 92, 268, 336, 418, 500, 568, 640 }
	local NUMBERS = { { "Folds", "kills" }, { "Assists", "assists" }, { "Crashes", "deaths" }, { "Pts", "contribution" } }
	local ROWS, ROW_TOP, ROW_PITCH = 6, 236, 58
	local NAVY, INK, RED_PEN = Color3.fromRGB(38, 58, 116), Color3.fromRGB(28, 48, 120), Color3.fromRGB(200, 38, 38)
	local PENCIL, FAINT = Color3.fromRGB(64, 64, 72), 0.85 -- tally marks held, and the faint ones still to earn
	-- Printed words in a typewriter face, heads in round print, the teacher's note in red pen; names and numbers ink.
	local PRINTED, HEADS, PEN = Font.fromEnum(Enum.Font.SpecialElite), Font.fromEnum(Enum.Font.FredokaOne), Font.fromEnum(Enum.Font.IndieFlower)
	local function style(label, font, colour)
		if font then label.FontFace = font end
		label.TextColor3 = colour
		return label
	end
	local function ring(page, name, x, y, w, h)
		local loop = image(page, name, UIArt.results.redRing, x, y, w, h)
		loop.ScaleType, loop.Visible = Enum.ScaleType.Stretch, false
		return loop
	end
	local function makePage(name)
		local page = image(card, name, UIArt.results.reportCard, 1220, 40, 680, 900)
		page.ScaleType = Enum.ScaleType.Stretch
		local fit = Instance.new("UIScale")
		fit.Name, fit.Parent = "Fit", page
		local it = { page = page, rows = {} }
		-- A tap on the card puts the tally help away; its buttons still do their own job (Alan 2026-12-02).
		local paperHit = Instance.new("TextButton")
		paperHit.Name, paperHit.Text, paperHit.BackgroundTransparency, paperHit.Size = "PaperHit", "", 1, UDim2.fromScale(1, 1)
		paperHit.Parent = page
		paperHit.Activated:Connect(function() help.hide() end)
		style(cell(page, "School", "PAPER FLIGHT 101", 150, 52, 330, 34, 26, false, 30), PRINTED, NAVY)
		style(cell(page, "Title", "REPORT CARD", 150, 84, 330, 62, 56, false, 56), HEADS, NAVY)
		it.term = style(cell(page, "Term", "", 150, 146, 330, 30, 22, false, 28), PRINTED, NAVY)
		-- Top right box: your place (circled) or the team's score.
		it.boxLabel = style(cell(page, "BoxLabel", "", 504, 52, 132, 30, 21, true, 26), PRINTED, NAVY)
		it.boxRing = ring(page, "BoxRing", 512, 88, 116, 78)
		it.boxValue = style(cell(page, "BoxValue", "", 520, 92, 100, 70, 60, true, 60), nil, RED_PEN)
		-- Your card's box holds your tally marks instead (Alan 2026-12-02, docs/plan/TALLY-MARKS-PLAN.md): all 20 faint, the
		-- ones you hold in pencil, the Paper they add in red pen.
		it.tallyLabel = style(cell(page, "TallyLabel", "Tally marks", 510, 54, 120, 26, 19, true, 24), PRINTED, NAVY)
		it.tallySet, it.tallyPieces = TallyMarks.new(page, 513, 86, 50, 24, 14, 6, 2, PENCIL)
		it.tallyPaper = style(cell(page, "TallyPaper", "", 498, 140, 118, 28, 29, true, 32), PEN, RED_PEN) -- (left of the "?")
		-- After the first game's help (TallyHelp): a "?" written in the box's corner, and the whole box opens the note.
		it.tallyAsk = style(cell(page, "TallyAsk", "?", 616, 134, 26, 34, 32, true, 36), PEN, NAVY)
		it.tallyHit = Instance.new("TextButton")
		it.tallyHit.Name, it.tallyHit.Text, it.tallyHit.BackgroundTransparency = "TallyHit", "", 1
		it.tallyHit.Position, it.tallyHit.Size, it.tallyHit.Parent = UDim2.fromOffset(500, 40), UDim2.fromOffset(148, 130), page
		it.tallyHit.Activated:Connect(function() if help.showing then help.hide() else showHelp(false) end end)
		for k, head in { "", "Pupil", "Folds", "Assists", "Crashes", "Pts", "Grade" } do
			if head ~= "" then
				style(cell(page, "Head" .. head, head, COLS[k] + 5, ROW_TOP - 40, COLS[k + 1] - COLS[k] - 10, 34, 24, head ~= "Pupil", 28), HEADS, NAVY)
			end
		end
		for i = 1, ROWS do
			local y = ROW_TOP + (i - 1) * ROW_PITCH
			local highlight = image(page, "Mine" .. i, UIArt.results.rowHighlight, COLS[1] + 3, y + 4, COLS[8] - COLS[1] - 6, ROW_PITCH - 8)
			highlight.ScaleType, highlight.Visible = Enum.ScaleType.Stretch, false
			local function at(k, key, size, phoneSize)
				return style(cell(page, key .. i, "", COLS[k] + 4, y + 6, COLS[k + 1] - COLS[k] - 8, ROW_PITCH - 12, size, k ~= 2, phoneSize), nil, INK)
			end
			local row = { highlight = highlight, place = at(1, "Place", 30, 38), name = at(2, "Name", 30, 38), numbers = {} }
			-- The pupil's rank badge before the name (shared/Ranks); the name moves over to make room.
			row.badge = Ranks.badge(1, 0)
			row.badge.Position, row.badge.Size, row.badge.ZIndex = UDim2.fromOffset(COLS[2] + 2, y + 13), UDim2.fromOffset(32, 32), row.name.ZIndex
			row.badge.Visible, row.badge.Parent = false, page
			row.name.Position = row.name.Position + UDim2.fromOffset(34, 0)
			row.name.Size = row.name.Size - UDim2.fromOffset(34, 0)
			for k, column in NUMBERS do row.numbers[column[2]] = at(k + 2, column[1], 30, 40) end
			-- A tap on a name shows that pilot's profile, nothing more: the card says who did what (Alan 2026-12-16).
			local tap = Instance.new("TextButton")
			tap.Name, tap.Text, tap.BackgroundTransparency, tap.ZIndex = "Tap" .. i, "", 1, row.name.ZIndex + 3
			tap.Position, tap.Size, tap.Parent = UDim2.fromOffset(COLS[1], y), UDim2.fromOffset(COLS[3] - COLS[1], ROW_PITCH), page
			tap.Activated:Connect(function()
				local p = row.pilot
				if p then PilotCard.show({ id = p.actorId, name = p.displayName, level = p.level, rank = p.rank, prestige = p.prestige, kills = p.kills, assists = p.assists }) end
			end)
			row.ring = ring(page, "GradeRing" .. i, COLS[7] + 5, y + 7, COLS[8] - COLS[7] - 10, ROW_PITCH - 14)
			row.grade = style(at(7, "Grade", 38, 44), nil, RED_PEN)
			it.rows[i] = row
		end
		local noteY = ROW_TOP + ROWS * ROW_PITCH + 16
		style(cell(page, "NoteLabel", "Teacher's note:", 46, noteY + 4, 186, 36, 22, false, 28), PRINTED, NAVY)
		it.note = style(cell(page, "Note", "", 242, noteY - 2, 388, 44, 36, false, 40), PEN, RED_PEN)
		-- The winners' gold star, stuck by the note (the note gets shorter to make room).
		it.star = image(page, "Star", UIArt.results.goldStar, 562, noteY - 10, 70, 66)
		it.star.Rotation = -12
		it.pocket = style(cell(page, "PocketLabel", "Your pocket money:", 46, noteY + 62, 246, 40, 24, false, 28), PRINTED, NAVY)
		it.earned = style(cell(page, "Earned", "", 296, noteY + 58, 338, 46, 34, false, 38), nil, INK)
		it.xpBar = LevelBar.new(page, 64, noteY + 112, 556, 34, false, true)
		PaperUI.phone(page.Level, { TextSize = 44, Size = UDim2.fromOffset(250, 41) })
		PaperUI.phone(page.XPCount, { TextSize = 36 })
		PaperUI.phone(page.NextUnlock, { TextSize = 36 })
		return it
	end
	-- The A+ emote (src/client/emotes/APlus.luau) finds "Results" and these two pages by name and copies the shown one
	-- onto its flying card: a rename here breaks it.
	local pages = { makePage("Page1"), makePage("Page2") }
	-- Your Rank Points (picture .planning/beta-05/28): your badge, a crayon bar to the next one and what this match moved. It takes
	-- the next-unlock line's place on your page (that line said the way to the next rank; the bar shows it).
	local rankRow = Instance.new("Frame")
	rankRow.Name, rankRow.BackgroundTransparency, rankRow.Size, rankRow.Visible = "RankRow", 1, UDim2.fromOffset(680, 900), false
	local function rankBadge(x)
		local badge = Ranks.badge(1, 0)
		badge.AnchorPoint, badge.Position, badge.Size, badge.Parent = Vector2.new(0.5, 0.5), UDim2.fromOffset(x, 838), UDim2.fromOffset(48, 48), rankRow
		return badge
	end
	local myBadge, nextBadge = rankBadge(90), rankBadge(480)
	local swell = Instance.new("UIScale")
	swell.Parent = myBadge
	image(rankRow, "Frame", UIArt.results.xpFrame, 122, 822, 324, 32).ScaleType = Enum.ScaleType.Stretch
	local FILL_W, FILL_H = 311, 21
	local function fill(name)
		local bar = image(rankRow, name, UIArt.results.xpFill, 128, 838, 0, FILL_H)
		bar.ScaleType, bar.AnchorPoint = Enum.ScaleType.Stretch, Vector2.new(0, 0.5)
		return bar
	end
	local gainFill, oldFill = fill("Gain"), fill("Old") -- (what you had, a shade darker, over what you have)
	oldFill.ImageColor3 = Color3.fromRGB(190, 190, 190)
	local moved = style(cell(rankRow, "Change", "", 514, 816, 112, 44, 36, true, 42), nil, INK)
	local function barWidth(points, rank)
		return UDim2.fromOffset(FILL_W * (rank >= #Ranks.NAMES and 1 or math.clamp(points / PER_RANK - (rank - 1), 0, 1)), FILL_H)
	end
	-- Double this match (docs/decisions/2026-11-12-double-this-match.md, Alan 2026-11-12): one big green button taped
	-- under your own card: pay once to get this match's Paper and XP again. Only at 75+ Paper, while the card is up (the
	-- time left runs down on it), once a match, and not after 3 buys today (the calm rule P). The server locks the
	-- amounts when you press; a "Worth N R$!" sticker pops in with a bounce and keeps gently pulsing.
	local pressedFor, pressedAt, offerMatch, offerEnds = nil, 0, nil, 0
	local function pressDouble()
		help.hide()
		if pressedFor == offerMatch or player:GetAttribute("MatchDoubled") == offerMatch then return end
		pressedFor, pressedAt = offerMatch, os.clock()
		Root.RoundAction:FireServer("doubleMatch")
	end
	local offer = PaperUI.robuxButton(card, "PaperOffer", 60, 872, 560, 140, "", "", 40, pressDouble)
	offer.Visible = false
	offer.Price.Position = UDim2.fromOffset(0, 24) -- the amounts and price under the line
	-- The line sits left of the sticker; the sticker stays on the button (above it is the card's next-unlock line).
	local offerLine = words(offer, "Line", "", 20, 14, 380, 40, 30)
	offerLine.TextXAlignment = Enum.TextXAlignment.Center
	local offerAmount, offerIcon, offerPrice = offer.Price.Word1, offer.Price.Robux, offer.Price.Word3
	local worth = image(offer, "Worth", UIArt.shop.stickerWhite, 390, -12, 200, 66, 8)
	worth.ImageColor3, worth.ZIndex = Color3.fromRGB(40, 110, 240), offer.ZIndex + 2 -- the shop's "Good Value" sticker
	local worthWords = PaperUI.loud(words(worth, "Words", "", 0, 0, 200, 66, 30))
	worthWords.TextXAlignment, worthWords.ZIndex = Enum.TextXAlignment.Center, worth.ZIndex
	local worthScale = Instance.new("UIScale")
	worthScale.Parent = worth
	local offerLeft -- whole seconds shown on the button
	worthWords.Size = UDim2.fromScale(1, 1)
	-- Beside the Paper jar (Alan 2026-11-12: the row fits inside the card's width; the Double panel big, with words big
	-- enough to read and a buy button that looks like one): yellow paper (two greens clashed; sliced so its tacks keep
	-- their shape) holds the heading, the amounts and the time left on the left, and on the right the "Worth" sticker
	-- above the buy button with the price, bouncing: the green paper the panel used to be (lime looked bad on yellow).
	local PANEL = Vector2.new(466, 160)
	local offerAmounts = words(offer, "Amounts", "", 12, 58, 290, 40, 34)
	local offerTime = words(offer, "Time", "", 12, 102, 290, 40, 32)
	for _, label in { offerAmounts, offerTime } do label.TextXAlignment = Enum.TextXAlignment.Center end
	PaperUI.fitWords(offerAmounts, 264) -- big amounts: smaller, never past the column
	-- (Slice cuts are in the packed picture's pixels, first/UISheets: yellow 539 x 140, green 499 x 125. Cut for the old
	-- full-size pictures they lost the right-hand tack and tore the edge flat, 2026-12-19.)
	offer.SliceScale = 0.6
	local offerBuy = PaperUI.robuxButton(offer, "Buy", 288, 64, 160, 66, "", "", 42, pressDouble)
	offerBuy.Price.Word1.Visible, offerBuy.ZIndex = false, offer.ZIndex + 1
	offerBuy.ScaleType, offerBuy.SliceCenter, offerBuy.SliceScale = Enum.ScaleType.Slice, Rect.new(59, 46, 440, 79), 0.53
	local buyBounce = Instance.new("UIScale")
	buyBounce.Parent = offerBuy
	local offerCompact, offerSelling = false, true
	local function shapeOffer(compact, selling)
		offerCompact, offerSelling = compact, selling
		PaperUI.set(offer, { Size = compact and UDim2.fromOffset(PANEL.X, PANEL.Y) or UDim2.fromOffset(560, 140) })
		offer.ScaleType = compact and Enum.ScaleType.Slice or Enum.ScaleType.Fit
		offer.Image = compact and UIArt.mainmenu.strip.yellow or UIArt.mainmenu.strip.green
		offer.SliceCenter = compact and Rect.new(64, 53, 475, 90) or Rect.new(0, 0, 0, 0) -- (the tacks stay in the corners)
		offer.Price.Visible, offerAmount.Visible = not compact, not compact
		offerAmounts.Visible, offerTime.Visible, offerBuy.Visible = compact, compact and selling, compact and selling
		offerLine.TextSize = compact and (selling and 44 or 46) or 30
		if compact then
			-- selling: words on the left, buy button on the right; paid or pressed: the words across the middle
			offerLine.Position, offerLine.Size = UDim2.fromOffset(selling and 12 or 0, selling and 6 or 26), UDim2.fromOffset(selling and 290 or PANEL.X, 52)
			offerAmounts.Position, offerAmounts.Size = UDim2.fromOffset(selling and 12 or 0, selling and 58 or 84), UDim2.fromOffset(selling and 290 or PANEL.X, 40)
			worth.Position, worth.Size, worth.Rotation, worthWords.TextSize = UDim2.fromOffset(362, 31), UDim2.fromOffset(142, 48), 5, 26 -- (clear of the right-hand tack)
		else
			offerLine.Position, offerLine.Size = UDim2.fromOffset(selling and 20 or 0, 14), UDim2.fromOffset(selling and 380 or 560, 40)
			worth.Position, worth.Size, worth.Rotation, worthWords.TextSize = UDim2.fromOffset(490, 21), UDim2.fromOffset(200, 66), 8, 30
		end
	end

	-- What went into your Paper jar this match (Alan's pick 2026-11-12, docs/decisions/2026-11-12-paper-jar-rules.md): the
	-- glass jar at the end of the Double this match row under your card, paper scraps dropping in as the card comes up,
	-- the level rising from before the match to now, a big crayon "+165!" popping out, and its own small pulsing yellow
	-- button ("Break the jar!" from min_break_paper, else "See your jar"; both open the shop on the jar card). Only where the shop
	-- is (Studio until go-live). The amount is the jar's change since the round started; the final bonus can land after
	-- the card shows, so it follows the PaperJar attribute. The whole row fits inside the card's width (Alan 2026-11-12):
	-- the Double panel on the left, the jar with its short yellow button under it on the right. The jar sits on the card
	-- frame, not the page: a turned page (team rounds) switches off the clipping that draws its level.
	local JAR_ROW = { x = 478, y = 836, w = 200, h = 186 } -- page pixels: the right end on the card's right edge
	local OFFER_AT = { home = 340, besideJar = 237 } -- the Double button's middle (page pixels)
	local JAR_MID = Vector2.new(100, 63) -- the jar's middle (row pixels): where the scraps fall and "+165!" pops from
	local jarRow = Instance.new("Frame")
	jarRow.Name, jarRow.BackgroundTransparency, jarRow.AnchorPoint = "JarRow", 1, Vector2.new(0.5, 0.5)
	jarRow.Size, jarRow.Visible, jarRow.Parent = UDim2.fromOffset(JAR_ROW.w, JAR_ROW.h), false, card
	local jarFit = Instance.new("UIScale")
	jarFit.Parent = jarRow
	local Shop = require(script.Parent.ShopScreen)
	local jar = Shop.jarPicture(jarRow, 0, 43, 0, 114, 126)
	local jarBump = Instance.new("UIScale")
	jarBump.Parent = jar
	-- The six torn scraps on the Range's scrap picture (pixel boxes), each falling into the jar.
	local SCRAPS = { { 93, 0, 130, 167 }, { 248, 29, 75, 100 }, { 310, 85, 138, 115 }, { 0, 140, 128, 104 }, { 280, 216, 99, 105 }, { 115, 218, 111, 148 } }
	local SCRAP_X = { -45, 35, -15, 55, -55, 15 } -- where each starts, beside the jar's middle
	local scraps = {}
	for i, box in SCRAPS do
		local scrap = image(jarRow, "Scrap" .. i, UIArt.range.scrap, 0, 0, box[3] * 0.48, box[4] * 0.48)
		scrap.ImageRectOffset, scrap.ImageRectSize, scrap.ZIndex = Vector2.new(box[1], box[2]), Vector2.new(box[3], box[4]), 3
		scraps[i] = scrap
	end
	-- Where "+165!" comes to rest (row pixels; Alan 2026-11-12): above the jar's right shoulder, turned 30 degrees, its "+"
	-- (the box's left end: the words start there, so longer amounts reach right) just under the level bar, never over it.
	local AMOUNT_AT = Vector2.new(172, 20)
	local jarAmount = PaperUI.loud(words(jarRow, "Amount", "", 0, 0, 150, 66, 52))
	jarAmount.AnchorPoint, jarAmount.TextXAlignment, jarAmount.TextColor3, jarAmount.ZIndex, jarAmount.Rotation = Vector2.new(0.5, 0.5), Enum.TextXAlignment.Left, Color3.fromRGB(255, 222, 40), 4, 30
	PaperUI.fitWords(jarAmount, 150)
	local amountInk = Instance.new("UIStroke") -- the shop's part-name look: yellow crayon with a thick ink edge
	amountInk.Color, amountInk.Thickness, amountInk.LineJoinMode, amountInk.Parent = PaperUI.INK, 5, Enum.LineJoinMode.Round, jarAmount
	local amountPop = Instance.new("UIScale")
	amountPop.Parent = jarAmount
	local jarButton = button(jarRow, "SeeJar", UIArt.mainmenu.strip.green, "See your jar", 0, 130, 200, 56, 2, function()
		help.hide()
		require(script.Parent.MenuController).show("shop", false, "PaperJar")
	end, 28)
	local jarPulse = Instance.new("UIScale")
	jarPulse.Parent = jarButton
	-- 0 to 1 with an overshoot: the bounce the Double button's sticker and the jar pieces pop in with
	local function popIn(t, length)
		local x = math.clamp(t / length, 0, 1) - 1
		return math.max(0, 1 + 2.70158 * x ^ 3 + 1.70158 * x ^ 2)
	end

	-- The mission news (docs/decisions/2026-11-18-daily-and-weekly-missions.md): when this match finished a mission, the
	-- report card's gold star slams down on your card's top edge, a torn notebook slip pops out from under it across the
	-- card's top-left corner (the star pins it), the Training board's crayon tick draws itself, and the star pulses.
	-- Its words only say a mission is done (Alan: "we don't need to tell them what mission they completed"). Page pixels:
	-- it rides on your own page, so it scales and turns with it.
	local slip = image(card, "MissionSlip", UIArt.hud.slip, -130, -24, 640, 67, -4)
	slip.Visible, slip.ZIndex = false, 3
	local slipWords = style(words(slip, "Words", "Mission done! Check your Missions.", 118, 8, 500, 52, 32), PEN, RED_PEN)
	slipWords.ZIndex = 4
	local tick = image(slip, "Tick", UIArt.trainingboard.tick, 34, -30, 92, 84, 0)
	tick.ZIndex = 5
	local drawn = Instance.new("UIGradient") -- the tick's pen stroke: shown left to right, so it looks drawn
	drawn.Transparency, drawn.Rotation, drawn.Parent = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.45, 0), NumberSequenceKeypoint.new(0.55, 1), NumberSequenceKeypoint.new(1, 1),
	}), 0, tick
	local slipScale = Instance.new("UIScale")
	slipScale.Parent = slip
	-- Over the slip's right end and the card's top edge, where its tape was; low enough to stay on a 16:9 screen (the card
	-- sits 39 page pixels from the top) and left of the "Your place" box (Play check 2026-11-18).
	local missionStar = image(card, "MissionStar", UIArt.results.goldStar, 401, -32, 108, 101, -12)
	missionStar.Visible, missionStar.ZIndex = false, 6
	local starScale = Instance.new("UIScale")
	starScale.Parent = missionStar

	-- The X that puts the card away (Alan 2026-12-26: "I wish I could just tap off"); a press beside the card does too, below.
	local closeCard
	local closeX = button(card, "Close", UIArt.mainmenu.boxRed, "X", 0, 0, 84, 84, 2, function() closeCard() end, 56)
	closeX.AnchorPoint, closeX.ZIndex = Vector2.new(0.5, 0.5), 9
	PaperUI.loud(closeX.Label).ZIndex = 9

	local state = { phase = nil, snap = nil, stage = "banner", profileXP = nil, mine = nil, minePage = 1, cardAt = 0 }
	local function showJar(layout)
		local inside = player:GetAttribute("PaperJar") or 0
		local added = math.max(0, inside - (state.jarStart or inside))
		local full = inside >= JarRules.cap_paper
		jarRow.Visible = layout ~= nil and Prices.selling and state.mine ~= nil and (added > 0 or full)
		state.jarInside, state.jarAdded = inside, added
		offer.Position = UDim2.fromOffset(jarRow.Visible and OFFER_AT.besideJar or OFFER_AT.home, 942)
		shapeOffer(jarRow.Visible, offerSelling)
		if not jarRow.Visible then return end
		-- the row's middle on screen: the page's middle plus the row's spot on the page, scaled and turned with it
		local page = pages[state.minePage].page
		local scale, turn = page.Fit.Scale, math.rad(page.Rotation)
		local off = Vector2.new(JAR_ROW.x + JAR_ROW.w / 2 - 340, JAR_ROW.y + JAR_ROW.h / 2 - 450) * scale
		jarRow.Position = page.Position + UDim2.fromOffset(off.X * math.cos(turn) - off.Y * math.sin(turn), off.X * math.sin(turn) + off.Y * math.cos(turn))
		jarFit.Scale = scale
		jarAmount.Text = added > 0 and "+" .. PaperUI.commas(added) .. "!" or "Full!"
		jarButton.Label.Text = inside >= JarRules.min_break_paper and "Break the jar!" or "See your jar"
	end
	local function show(part) for _, child in { banner, card } do child.Visible = child == part or (type(part) == "table" and table.find(part, child) ~= nil) end end

	local TEAM_NAMES = { ["team:1"] = "Red team", ["team:2"] = "Blue team" }
	-- Where the pages sit (centre x, y, scale, turn): free-for-all one page on the right; team rounds two smaller pages
	-- side by side, turned a little.
	local LAYOUT = { solo = { { 1560, 490, 1, 0 } }, teams = { { 1060, 439, 0.8, 1.5 }, { 1636, 439, 0.8, -1.5 } } }
	local function placeWord(place) return PLACES[place] or place .. "th" end
	-- A page's rows: the top five of `list` and, if you're not among them, you on the last line. gradeOf: a pilot's
	-- grade (results only).
	local function fillRows(it, list, rank, gradeOf)
		local myLine = state.mine and table.find(list, state.mine)
		for i, row in it.rows do
			local p = list[i]
			if i == ROWS and myLine and myLine >= ROWS then p = state.mine end
			row.pilot = p
			local place = p and rank(p, p == state.mine and myLine or i)
			row.place.Text = place and placeWord(place) or ""
			row.name.Text = p and p.displayName or ""
			row.badge.Visible = p ~= nil and p.level ~= nil
			if row.badge.Visible then Ranks.set(row.badge, p.rank, p.prestige) end
			for key, label in row.numbers do label.Text = p and tostring(math.floor(p[key] or 0)) or "" end
			row.grade.Text = p and gradeOf and gradeOf(p) or ""
			row.ring.Visible = row.grade.Text == "A+"
			row.highlight.Visible = p ~= nil and p == state.mine
		end
	end
	-- A card's top: the term (mode, and the team on a team card) and the top right box: the team's score on a team card
	-- (a team dogfight counts folds, Airspace Control zone points, Paper Grab balls, Homework hand-ins), else your place, circled.
	local function heading(it, snap, teamId, yourPlace)
		it.term.Text = "Term: " .. modeName(snap.mode) .. (teamId and ", " .. TEAM_NAMES[teamId] or "")
		-- Your card (free-for-all the first, team rounds your team's) shows your tally marks; the other team's its score.
		local mine = state.mine ~= nil and (teamId == nil and it == pages[1] or teamId ~= nil and state.mine.teamId == teamId)
		it.boxLabel.Visible, it.tallyLabel.Visible, it.tallyPaper.Visible = not mine, mine, mine
		it.tallyAsk.Visible, it.tallyHit.Visible = mine, mine
		it.boxLabel.Text = teamId and "Team score" or "Your place"
		it.boxValue.Text = mine and "" or teamId and tostring(math.floor(snap.teams[teamId] or 0)) or yourPlace and placeWord(yourPlace) or ""
		it.boxRing.Visible = not mine and not teamId and yourPlace ~= nil
		local held = player:GetAttribute("TallyMarks") or 0
		local tally = mine and (state.mine.tally or { marks = held, added = 0 }) or nil
		if not tally then it.tallySet(0, 1); return end
		-- The marks this match paid with, then (once a match) the new ones filling in and the percent going up.
		local before, after = tally.marks, math.min(TALLY_MAX, tally.marks + (tally.added or 0))
		local key = snap.matchId
		if key and state.tallyShown == key then return end -- (drawn, or filling in, for this match already)
		state.tallyShown = key or state.tallyShown
		it.tallySet(key and before or after, FAINT)
		it.tallyPaper.Text = "+" .. (key and before or after) .. "% Paper"
		if not key or after == before then return end
		task.spawn(function() -- (a moment after the card is on screen: it can come after the winners' scene)
			local waited = 0
			while not (card.Visible and it.page.Visible) and waited < 40 do waited += task.wait(0.1) end
			task.wait(0.8)
			for i = before + 1, after do
				for _, piece in it.tallyPieces[i] do TweenService:Create(piece, TweenInfo.new(0.35), { BackgroundTransparency = 0 }):Play() end
				task.wait(0.4)
			end
			it.tallyPaper.Text = "+" .. after .. "% Paper"
		end)
	end
	-- The teacher's note and gold star (results only; the note is shorter beside the star).
	local function note(it, text, star)
		it.note.Text, it.star.Visible = text, star
		it.note.Size = UDim2.fromOffset(star and 300 or 388, 44)
		NameLine.draw(it.note, nil, 0)
	end
	local function layOut(name, count)
		for k, spot in LAYOUT[name] do
			local page = pages[k].page
			page.Position, page.Fit.Scale, page.Rotation = UDim2.fromOffset(spot[1], spot[2]), spot[3], spot[4]
		end
		pages[2].page.Visible = count > 1
		closeX.Position = name == "teams" and UDim2.fromOffset(1890, 70) or UDim2.fromOffset(1870, 54) -- the last page's top right corner
	end
	local function fillResults(snap)
		local result = snap.result or {}
		-- The card's order is the winners' moment's order (Alan 2026-11-24: "The winner circle matches the report
		-- card"): by place, and pilots without a place (a tie, the losing team) in the order the results came in, which
		-- is the server's own (points, folds, assists, fewest crashes, then lots) and what MatchRules.winners goes by.
		-- (It was by points alone, and equal points came out in any order: not the stand's.)
		local list, came = table.clone(result.participants or {}), {}
		for i, p in list do came[p] = i end
		table.sort(list, function(a, b)
			if (a.place or 99) ~= (b.place or 99) then return (a.place or 99) < (b.place or 99) end
			return came[a] < came[b]
		end)
		local me = player.DisplayName
		state.mine = nil
		for _, p in list do if p.displayName == me then state.mine = p end end
		-- Studio: workspace DevMatchPaper fakes your Paper this match (XP to match), to see the Double button and the jar
		local fake = RunService:IsStudio() and workspace:GetAttribute("DevMatchPaper")
		if fake and state.mine then state.mine.paper, state.mine.doublePaper, state.mine.xp = fake, fake, math.floor(fake * 0.68 / 0.363) end
		local teamRound = MatchRules.teams(snap.mode) and snap.teams ~= nil
		-- Grades from each pilot's place in the whole class: free-for-all the place shown; a team round by points across
		-- both teams (its places only rank the winning team, so the losing team's best got a C; seen in Play 2026-11-11).
		local function gradeOf(p)
			local place = not teamRound and p.place
			if not place then
				place = 1
				for _, other in list do if (other.contribution or 0) > (p.contribution or 0) then place += 1 end end
			end
			return MatchRules.grade(place, #list)
		end
		layOut(teamRound and "teams" or "solo", teamRound and 2 or 1)
		state.minePage = 1
		for k, it in pages do
			local teamId = teamRound and "team:" .. k or nil
			-- Free-for-all: your card is page 1 (page 2 is hidden; the 2x note and level bar hid with it, Alan 2026-11-12).
			local mine = state.mine ~= nil and (teamRound and state.mine.teamId == teamId or not teamRound and k == 1)
			if mine then state.minePage = k end
			heading(it, snap, teamId, state.mine and state.mine.place)
			it.pocket.Visible = mine
			-- "(2x)" when 2x Paper paid part of it, "(3x)" with a boost on top of the pass (Alan 2026-11-12 couldn't tell whether his 2x had worked)
			local doubled = mine and (state.mine.doublePaper or 0) > (state.mine.missedPaper or state.mine.doublePaper or 0)
			-- Flying with friends (Alan 2026-11-30): +10% Paper per Roblox friend while they were in the match (counted live),
			-- beside the Paper: the friends who counted and the Paper they added.
			local friends = mine and state.mine.friends or 0
			local extra = (doubled and math.max(2, state.mine.paperTimes or 2) .. "x" or "") .. (doubled and friends > 0 and ", " or "") .. (friends > 0 and string.format("%d friend%s +%d", friends, friends == 1 and "" or "s", state.mine.friendPaper or 0) or "")
			it.earned.Text = mine and string.format("+%d Paper%s   +%d XP", state.mine.paper or 0, extra ~= "" and " (" .. extra .. ")" or "", state.mine.xp or 0) or ""
			if teamId then
				-- (both scores are in the cards' top boxes, side by side)
				local won = not result.draw and result.winningTeam == teamId
				-- Your card's box holds your tally marks, so its note gives the score (the other card's box still shows theirs).
				local other = teamId == "team:1" and "team:2" or "team:1"
				local score = mine and string.format(" %d to %d", math.floor(snap.teams[teamId] or 0), math.floor(snap.teams[other] or 0)) or ""
				note(it, (result.draw and (mine and "A tie!" or "A tie! Well flown, everyone.") or won and TEAM_NAMES[teamId] .. " wins!" or "Good try, " .. TEAM_NAMES[teamId] .. "!") .. score, won)
				local team = {}
				for _, p in list do if p.teamId == teamId then table.insert(team, p) end end
				fillRows(it, team, function(_, line) return line end, gradeOf) -- places inside the team
			else
				local lost = snap.result.reason == "blimp" -- (nobody is top of the class: the blimp won)
				note(it, lost and "The blimp wins! Nobody brought it down." or list[1] and "Top of the class: " .. (list[1] == state.mine and "you" or list[1].displayName) .. "!" or "", false)
				if not lost and list[1] and list[1] ~= state.mine and list[1].level then -- the top pupil's rank badge before the name
					NameLine.draw(it.note, NameLine.parts("Top of the class: \1!", { ["\1"] = { list[1].displayName, list[1].rank or 1, list[1].prestige } }), it.note.Size.X.Offset)
				end
				fillRows(it, list, function(p) return p.place end, gradeOf)
			end
			-- An invited player's match that wasn't a real one (Alan 2026-11-30): their invite gift waits, and the note says why.
			if mine and state.mine.giftWaiting then note(it, "Fly and fight a whole match for your gift!", false) end
		end
		-- (the offer says what it pays: Most Wanted Paper is never doubled)
		local paper, xp = state.mine and state.mine.doublePaper or 0, state.mine and state.mine.xp or 0
		local price, worthRobux = CommerceRules.matchDoublePrice(paper)
		price = price and Prices.robux("match_double_" .. price, price)
		offerMatch = snap.matchId or true
		offerEnds = os.clock() + (snap.phaseEndsAt and snap.serverTime and snap.phaseEndsAt - snap.serverTime or 0)
		local paid = player:GetAttribute("MatchDoubled") == offerMatch
		-- pressed: "One moment..." until it pays; back to the offer if nothing came within 10 s (a cancelled buy)
		local pressed = not paid and pressedFor == offerMatch and os.clock() - pressedAt < 10
		if not pressed and not paid and pressedFor == offerMatch then pressedFor = nil end
		offer.Visible = Prices.selling and price ~= nil and (paid or pressed or (player:GetAttribute("BuysToday") or 0) < 3)
		if offer.Visible then
			offerLine.Text = paid and "Doubled! Thanks!" or pressed and "One moment..." or "Double this match!"
			offerLeft = nil -- (the time left goes back on next frame)
			offerAmount.Text = string.format("+%s Paper  +%s XP", PaperUI.commas(paper), PaperUI.commas(xp))
			offerAmounts.Text = offerAmount.Text:gsub("  ", "   ")
			local selling = not (paid or pressed)
			offerIcon.Visible, offerPrice.Visible, worth.Visible = selling, selling, selling
			offerSelling = selling -- (laid out by shapeOffer, from showJar below)
			offerPrice.Text, worthWords.Text = tostring(price), "Worth " .. worthRobux .. " R$!"
			offerBuy.Price.Word3.Text = tostring(price)
			offer.Parent = pages[state.minePage].page
		end
		slip.Parent, slip.Visible = pages[state.minePage].page, state.missionDone == true and state.mine ~= nil
		missionStar.Parent = slip.Parent
		showJar(teamRound and "teams" or "solo")
		rankRow.Parent = pages[state.minePage].page
	end
	-- Your level bar fills from where you were before this round to where you are now.
	RunService.RenderStepped:Connect(function()
		if not cover.Visible then return end -- (nothing below shows; it runs again before the first frame that does)
		-- seconds since the card came up; Studio's workspace DevCardTime holds it still (frame-by-frame videos)
		local since = RunService:IsStudio() and workspace:GetAttribute("DevCardTime") or os.clock() - state.cardAt
		local mine = state.mine
		local ready = state.phase == "RESULTS" and cover.Visible and mine ~= nil and state.profileXP ~= nil
		local shown = ready and card.Visible
		if offer.Visible and worth.Visible then
			local left = math.max(0, math.ceil(offerEnds - os.clock()))
			if left ~= offerLeft then
				offerLeft = left
				if offerCompact then offerTime.Text = left .. "s left" else offerLine.Text = "Double this match! " .. left .. "s left" end
			end
			-- pop in with a bounce (an overshooting ease) as the card comes up, then a gentle pulse
			local t = since - 0.8
			worthScale.Scale = t < 0.45 and popIn(t, 0.45) or 1 + 0.06 * math.sin((t - 0.45) * 4)
			buyBounce.Scale = t < 0.45 and popIn(t, 0.45) or 1 + 0.08 * math.abs(math.sin((t - 0.45) * 3.2))
		end
		if jarRow.Visible then
			-- The jar pops in, six scraps drop in one after another (the jar bumps as each lands), the level rises from
			-- before the match to now, then "+165!" pops out of the jar to above it; the button pulses all along.
			local t, added = since, state.jarAdded
			local bump = 0
			for i, scrap in scraps do
				local p = (t - 0.6 - (i - 1) * 0.2) / 0.6 -- each falls for 0.6 s
				scrap.Visible = added > 0 and p >= 0 and p < 1
				if scrap.Visible then
					scrap.Position = UDim2.fromOffset(JAR_MID.X + SCRAP_X[i] * (1 - p * 0.8), JAR_MID.Y - 330 + 340 * p * p) -- falling faster, into the middle
					scrap.Rotation, scrap.ImageTransparency = i * 60 + p * (i % 2 == 0 and 240 or -240), math.max(0, p - 0.7) / 0.3
				end
				bump += math.max(0, 1 - math.abs(p - 1) * 6) * 0.05
			end
			jarBump.Scale = popIn(t - 0.2, 0.4) * (1 + bump)
			local fill = math.clamp((t - 0.8) / 1.6, 0, 1)
			Shop.jarLevel(jar, state.jarInside - added * (1 - fill) ^ 2)
			local at = added > 0 and 2.5 or 0.6 -- "Full!" with nothing new: right away
			local out = math.clamp((t - at) / 0.35, 0, 1)
			local at2 = JAR_MID:Lerp(AMOUNT_AT, out)
			jarAmount.Position = UDim2.fromOffset(at2.X, at2.Y - (out == 1 and 4 * math.sin((t - at) * 3) or 0))
			amountPop.Scale = popIn(t - at, 0.45)
			jarPulse.Scale = popIn(t - 0.4, 0.4) * (1 + 0.05 * math.sin(t * 4))
		end
		missionStar.Visible = slip.Visible
		if slip.Visible then
			-- once the card is up (or when the news comes, if later): the star falls from big and see-through onto its spot
			-- in 0.2 s and squashes as it lands; the slip pops out from under it, the tick draws itself, the star pulses
			local t = since - math.max(1.2, (state.slipAt or 0) - state.cardAt)
			local fall = math.clamp(t / 0.2, 0, 1)
			missionStar.ImageTransparency, missionStar.Rotation = 1 - fall, -12 - 50 * (1 - fall)
			starScale.Scale = t < 0.2 and 2.6 - 1.6 * fall * fall
				or t < 0.45 and 1 - 0.12 * math.sin((t - 0.2) / 0.25 * math.pi)
				or 1 + 0.06 * math.sin((t - 0.45) * 4)
			slipScale.Scale = popIn(t - 0.3, 0.4)
			drawn.Offset = Vector2.new(-0.55 + math.clamp((t - 0.75) / 0.5, 0, 1) * 1.1, 0)
		end
		for k, it in pages do it.xpBar.show(shown and k == state.minePage) end
		-- The rank bar runs from the points as the round began to now, 0.8 s, once the sheet has settled (the new ones can land later).
		local points = player:GetAttribute("RankPoints")
		rankRow.Visible = shown and points ~= nil and rankRow.Parent ~= nil
		if rankRow.Visible then
			rankRow.Parent.NextUnlock.Visible = false
			local from = state.rankStart or points
			local p = math.clamp((since - math.max(0.6, (state.rankAt or 0) - state.cardAt)) / 0.8, 0, 1)
			local value = from + (points - from) * p
			local held = player:GetAttribute("Rank") or 1 -- (kept for the season: it can stand above what the points say)
			local rank = p == 1 and held or math.max(state.rankWas or held, math.min(held, RankPoints.rank(value)))
			if rank ~= state.rankShown then
				if state.rankShown and rank > state.rankShown and not state.swellAt then state.swellAt = since end
				state.rankShown = rank
				Ranks.set(myBadge, rank, player:GetAttribute("Prestige") or 0)
				nextBadge.Visible = rank < #Ranks.NAMES
				Ranks.set(nextBadge, rank + 1, 0)
			end
			swell.Scale = 1 + (state.swellAt and 0.35 * math.sin(math.clamp((since - state.swellAt) / 0.4, 0, 1) * math.pi) or 0)
			gainFill.Size, oldFill.Size = barWidth(value, rank), barWidth(math.min(from, value), rank)
			local change = points - from
			if change ~= state.change then
				state.change = change
				moved.Text = change > 0 and "+" .. change or change < 0 and tostring(change) or ""
				moved.TextColor3 = change > 0 and Color3.fromRGB(30, 130, 50) or Color3.fromRGB(140, 30, 30)
			end
		end
		-- While the winners' moment hides the card the bar is kept, unseen, where it will start: the A+ emote's card
		-- is a copy of this page, made before it comes up (src/client/emotes/APlus.luau).
		if not ready then return end
		local xpBar = pages[state.minePage].xpBar
		-- ponytail: "before" assumes the profile already holds this round's XP (it is paid as it is earned).
		local after = math.max(state.profileXP, mine.xp or 0)
		local before = math.max(0, after - (mine.xp or 0))
		local t = shown and math.clamp((since - 0.5) / 1.5, 0, 1) or 0
		xpBar.set(before + (after - before) * (1 - (1 - t) ^ 2))
	end)
	Root:WaitForChild("ProfileView").OnClientEvent:Connect(function(profile)
		state.profileXP = profile.xp
		if type(profile.lessons) == "table" then state.lessons = profile.lessons end
	end)
	-- The first game's tally help, once per account (saved like a Match Tip; the dev "tips again" button shows it again).
	local function wantsHelp()
		local known = Root:GetAttribute("DevTipsAgain") and {} or state.lessons
		if FirstVisit.firstMatch or FirstVisit.after then return false end -- (one thing at a time: the first match's end has its chest and "What next?")
		return not state.helpSeen and state.mine ~= nil and known ~= nil and known.tipTally ~= true
	end
	Root:GetAttributeChangedSignal("DevTipsAgain"):Connect(function() state.helpSeen = nil end)

	local function winnerLine(snap)
		local result = snap.result or {}
		if result.reason == "blimp" then return "The blimp wins! Nobody brought it down" end
		if result.draw then return "It's a tie!" end
		if result.winningTeam then return result.winningTeam == "team:1" and "Red team wins!" or "Blue team wins!" end
		local first = MatchRules.winners(result)[1]
		if first and first.displayName ~= player.DisplayName and first.level then -- the winner's rank badge before the name
			return first.displayName .. " wins the round!", NameLine.parts("\1 wins the round!", { ["\1"] = { first.displayName, first.rank or 1, first.prestige } })
		end
		return first and (first.displayName == player.DisplayName and "You win the round!" or first.displayName .. " wins the round!") or "Round over"
	end

	local update
	-- The card goes and your own Hangar is behind it, whoever is still reading theirs (RoundRuntime:cardClosed).
	function closeCard()
		if state.closed or state.phase ~= "RESULTS" or state.stage ~= "card" or not cover.Visible or help.showing or state.helping
			or os.clock() - state.cardAt < CLOSE_DEAF then return end
		state.closed = true
		Report.view("report card", os.clock() - state.cardAt)
		Audio.opened("paper")
		Cutscene.stop()
		Crowd.stop()
		if state.stopSound then state.stopSound(); state.stopSound = nil end
		PilotCard.close()
		Root:SetAttribute("CardUp", nil)
		Root:SetAttribute("HangarBreak", true)
		Root:SetAttribute("WinnersMoment", nil)
		Root.RoundAction:FireServer("cardClosed")
		update(state.snap)
	end
	-- The tally help beside your card where it is (Alan 2026-12-02: the card never moves for it), in sheet pixels.
	function showHelp(first)
		local page = pages[state.minePage].page
		local scale, turn = page.Fit.Scale, math.rad(page.Rotation)
		local function at(x, y) -- a page pixel on the sheet (pages turn about their middle)
			local off = Vector2.new(x - 340, y - 450) * scale
			return Vector2.new(page.Position.X.Offset, page.Position.Y.Offset)
				+ Vector2.new(off.X * math.cos(turn) - off.Y * math.sin(turn), off.X * math.sin(turn) + off.Y * math.cos(turn))
		end
		local under = (offer.Visible or jarRow.Visible) and 1030 or 910 -- (the Double button and jar under it stay lit)
		local corners = { at(-12, -12), at(692, -12), at(-12, under), at(692, under) }
		local low, high = corners[1], corners[1]
		for _, c in corners do low, high = low:Min(c), high:Max(c) end
		local box, half = at(573.5, 104.5), Vector2.new(70.5, 61.5) * scale
		help.show({ card = { low, high }, box = { box - half, box + half } }, first, function()
			state.helping = false
			-- The card is read once its help is put away, also after the results time ended under it (Alan 2026-12-05:
			-- "What next?" never came; the help is put away in the break, where CardRead below isn't reached).
			if player:GetAttribute("InMatch") and state.snap then Root:SetAttribute("CardRead", state.snap.matchId or true) end
			if state.snap then update(state.snap) end
		end)
	end
	function update(snap)
		state.snap = snap
		-- The report card stays up under the tally help until it's put away (Alan 2026-12-02); putting it away shows this.
		if help.showing and snap.phase ~= "RESULTS" then return end
		local inMatch = player:GetAttribute("InMatch")
		if snap.phase ~= state.phase then
			-- Telemetry: how long the report card was up in the results (from when it showed).
			if state.phase == "RESULTS" and state.stage == "card" and state.cardAt and not state.closed then Report.view("report card", os.clock() - state.cardAt) end
			state.phase, state.closed = snap.phase, nil
			Root:SetAttribute("CardUp", nil)
			if snap.phase == "ACTIVE" then -- (the jar line's start; this match hasn't finished a mission yet)
				state.jarStart, state.missionDone, slip.Visible = player:GetAttribute("PaperJar") or 0, false, false
				state.rankStart, state.rankWas = player:GetAttribute("RankPoints"), player:GetAttribute("Rank")
				state.rankShown, state.swellAt, state.change = nil, nil, nil
			end
			Cutscene.stop()
			Crowd.stop()
			if state.stopSound then state.stopSound(); state.stopSound = nil end
			Root:SetAttribute("WinnersMoment", snap.phase == "RESULTS" and inMatch or nil) -- the match music fades out for it (Audio)
			Root:SetAttribute("HangarBreak", snap.phase == "HANGAR" and inMatch or nil) -- the break: everybody at their desk, with Launch (QuickLaunch)
			if snap.phase == "RESULTS" and inMatch and snap.result and snap.result.reason == "blimp" then
				state.stage, state.cardAt = "card", os.clock() -- (the blimp won: nobody stands on the winners' stand)
			elseif snap.phase == "RESULTS" and inMatch and not Root:GetAttribute("DevReplaying") then -- (a Director replay is filming: the live match's ending stays out of it)
				local song = WinnersSound.TRACKS[Root:GetAttribute("DevWinnersSong")] -- the dev panel's "end: <song>" buttons, once
				Root:SetAttribute("DevWinnersSong", nil)
				state.stopSound = WinnersSound.play(song or WinnersSound.TRACKS[WinnersSound.pick()])
				state.stage, state.cardAt = "card", os.clock() -- stays on the card if the cutscene can't play
				require(script.Parent.MenuController).away(); PilotCard.close()
				Cutscene.play(MatchRules.winners(snap.result), function(stage)
					if stage == "card" and state.stage ~= "card" then state.cardAt = os.clock() end
					state.stage = stage
					if state.snap then update(state.snap) end
				end, snap.matchId) -- (the match's id: the dice for the bots' emotes, the same on every screen)
				Crowd.start(MatchRules.winners(snap.result))
			end
		end
		if not inMatch or snap.phase ~= "RESULTS" or state.closed then
			cover.Visible = false
			return
		end
		-- The Hangar's room shows through its own screen, so nothing of the round's end goes over it while it's open.
		-- Nor over a hangar where one lit thing waits (FirstVisit).
		cover.Visible = not Root:GetAttribute("Showroom") and not Root:GetAttribute("OneLitThing")
		if not cover.Visible then return end
		local first = state.stage == "card" and not state.helping and wantsHelp()
		if first then
			state.helping, state.helpSeen = true, true
			Root.RoundAction:FireServer("lessonDone", "tipTally")
		end
		fillResults(snap)
		local line, parts = winnerLine(snap)
		headline.Text, subline.Text = "Pencils down!", line
		NameLine.draw(subline, parts, 720)
		show(state.stage == "banner" and banner or state.stage == "card" and card or nil)
		if first then showHelp(true) end
		-- Your card is up and its help put away: a first visit's held Gift Calendar comes next (MenuController).
		if state.stage == "card" and not state.helping and inMatch then
			Root:SetAttribute("CardRead", snap.matchId or true)
			Root:SetAttribute("CardUp", true) -- (there is room beside it: MatchNotices)
		end
	end
	Root:WaitForChild("RoundView").OnClientEvent:Connect(update)
	-- Joined, or left, in the middle of a break (above, only a new phase says it: their Launch flew into a round that was over).
	player:GetAttributeChangedSignal("InMatch"):Connect(function()
		Root:SetAttribute("HangarBreak", state.phase == "HANGAR" and player:GetAttribute("InMatch") or nil)
	end)
	player:GetAttributeChangedSignal("RankPoints"):Connect(function() state.rankAt = os.clock() end)
	Root:GetAttributeChangedSignal("OneLitThing"):Connect(function() if state.snap then update(state.snap) end end)
	-- The Hangar opened during the winners' scene ends the scene on this screen (both want the camera); the report card
	-- is there when the Hangar closes.
	Root:GetAttributeChangedSignal("Showroom"):Connect(function()
		if Root:GetAttribute("Showroom") and state.phase == "RESULTS" and state.stage ~= "card" then
			Cutscene.stop()
			Crowd.stop()
			state.stage, state.cardAt = "card", os.clock()
		end
		if state.snap then update(state.snap) end
	end)
	-- The server's news that this match's statistics finished at least one mission (RoundRuntime).
	task.spawn(function()
		Root:WaitForChild("MissionsFinished").OnClientEvent:Connect(function(finished)
			if type(finished) ~= "table" or #finished == 0 or state.missionDone then return end
			state.missionDone, state.slipAt = true, os.clock()
			if state.snap and state.snap.phase == "RESULTS" then update(state.snap) end
		end)
	end)
	player:GetAttributeChangedSignal("MatchDoubled"):Connect(function() if state.snap then update(state.snap) end end)
	player:GetAttributeChangedSignal("PaperJar"):Connect(function() if state.snap and state.snap.phase == "RESULTS" then update(state.snap) end end)
	-- A press beside the card. Whatever lies there and takes presses itself (the standings, the Menu button, a notice, the card's own
	-- paper) has it first: those come here as taken.
	Input.InputBegan:Connect(function(input, taken)
		local kind = input.UserInputType
		if not taken and (kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.ButtonB) then closeCard() end
	end)
end

return RoundEnd
