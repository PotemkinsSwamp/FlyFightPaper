-- The fold cam (Alan's idea; docs/plan/FIRST-MINUTES-PLAN.md piece 6). Folded by another plane, you watch your own
-- plane tear apart for a moment; then the camera whips over to the plane that got you and films a fly-by: it comes at
-- the camera and passes, and the camera settles behind it and follows. A box at the bottom shows that pilot's skin,
-- the weapon that folded you and their trail, their name and rank; under it "Tap to refold" from the usual wait on
-- (a tap, a click or Space; an early one is remembered). Do nothing and you watch for up to combat.fold_cam_seconds
-- (the server's rule: FlightService:watch); looking at a buy keeps it longer (`interested`). On your screen only. (No
-- victory roll: Alan 2026-12-03.)
-- No fold cam for practice, for a crash nobody gets the fold for, or when the folder is already down.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Gameplay = require(Root.Generated.Gameplay)
local Throw = require(script.Parent.LaunchThrow)
local PaperUI = require(script.Parent.PaperUI)
local NameLine = require(script.Parent.NameLine)
local Unlock = require(script.Parent.UnlockMoment)
local Report = require(script.Parent.Report)
local Customize = require(script.Parent.HangarCustomize)
local Opening = require(script.Parent.ChestOpening) -- (the printed cards' sheets)
local Assets = require(Root.Shared.UIAssets)
local Looks = require(Root.Shared.LooksRules)
local Prices = require(Root.Shared.RobuxPrices)
local Ranks = require(Root.Shared.Ranks)
local ScreenFit = require(script.Parent.ScreenFit)
local Audio = require(script.Parent.Audio)
local PartBuyNote = require(script.Parent.PartBuyNote)
local MatchBoard = require(script.Parent.MatchBoard)
local PilotCard = require(script.Parent.PilotCard)
local Reactions = require(script.Parent.Reactions)

-- Timing, in seconds.
local WAIT = 0.9 -- your own plane tearing apart first
local WHIP = { 0.5, 0.8 } -- the camera's flight over to the folder: 120 studs away or nearer, to 600 or farther
local RIDE = 2.6 -- the fly-by, from the camera's arrival
local SETTLE = 1.6 -- then the camera's move round to behind the plane, where it stays
local GONE = 1.5 -- the folder is folded itself: your desk comes this long after
-- The camera. The chase camera's field of view is 72; this is a longer lens that tightens as the plane passes.
local ARC = 0.12 -- the whip rises this share of its length (45 studs at most): over the rooftops, not through them
local LENS, CLOSER, KICK = 50, 2, 10 -- field of view on arrival, how much it tightens over the ride, how much wider mid-whip
local WIDE = 54 -- field of view of the follow view
local TIGHT = 30 -- and how much wider when a wall pushes the camera right up to the plane
local CLEAR = 5 -- studs of open air kept round the line of sight
-- The plane stays sharp and what is behind or in front of it goes soft (Roblox's own camera blur, as the winners'
-- cutscene uses): it stands out from a busy town, and a prop close to the lens turns into a soft shape.
local BLUR_FAR, BLUR_NEAR = 0.2, 0.5
-- Where the camera sits against the folder as the ride starts and ends, in plane lengths (16 to 24 studs): to its
-- side, above it, ahead of it. It starts ahead and ends behind: the plane overtakes the camera.
local FROM, TO = Vector3.new(1.15, 0.28, 1.6), Vector3.new(1.45, 0.2, -0.55)
local BACK = 1.15 -- all of these 15% farther (Alan 2026-12-04: the shot was a little too close to the plane)
local FOLLOW = Vector3.new(0.95, 0.5, -1.25) -- and for the follow view: behind it and well to the side (out of its trail), a little above
local HIGH = 0.16 -- the folder sits this many plane lengths above the middle of the picture: the box is under it
local LEAD = math.rad(4) -- the folder sits this far off the middle of the picture: room ahead of its nose
-- What shows (1080p sizes; Alan 2026-12-03 and 04): three of the Hangar's rarity cards (their skin, the weapon that
-- folded you, wider, their trail) in a row at the bottom on a computer (at the side "you don't notice it"), in a column
-- at the left on a phone (it fits there); under the row, or at the bottom middle on a phone, one line with the rank then
-- the name, then "Tap to refold" on a paper that darkens from light to deep green over the wait before you may refold
-- (a reload: no numbers, the colour counts it; deeper than the Buy's green, which means "buy"). The skin's and trail's
-- cards are printed with a picture of the look, their words on two small plates
-- (docs/decisions/2026-12-04-fold-cam-cards-printed-pictures.md). A skin or trail that isn't yours has two buttons
-- along its card's bottom, Find in Hangar and Buy now (`lookCard`); yours, or the weapon's card when it isn't selling,
-- a plate over the bottom-right corner saying so. The card's words stay clear of them.
local BOX_AT, POP = 0.15, 0.25 -- seconds after the camera arrives; its pop-in
local SIDE, MIDDLE = Vector2.new(350, 192), Vector2.new(420, 192) -- the cards' sizes
local ROW_GAP, COL_GAP, COL_X = 24, 30, 24 -- the gaps between cards in the row and the column; the column's gap from the left edge
local ROW = Vector2.new(SIDE.X * 2 + MIDDLE.X + ROW_GAP * 2, MIDDLE.Y)
local COLUMN = Vector2.new(MIDDLE.X, MIDDLE.Y * 3 + COL_GAP * 2)
local BUY = Vector2.new(220, 55) -- the plate saying it is yours, over a card's corner
local OUT = Vector2.new(16, 18) -- how far it and the buttons stick out past the card's right and bottom edges
-- The two buttons: Find in Hangar's width, Buy now's, their height, the gap between them, their letters. Each strip at
-- its own picture's shape (yellow 539 x 140, green 499 x 125: never cut or stretched); the words fill ROOM of its width
-- (its pins sit in the top corners).
local HANGAR_W, BUYNOW_W, PAIR_H, PAIR_GAP, PAIR_SIZE, ROOM = 177, 184, 46, 6, 36, 0.84
local BOX_W, BOX_H = 700, 166 -- name and "Tap to refold"
local WHO, AGAIN = 0, 68 -- their tops
local WAITING, READY = Color3.fromRGB(214, 240, 206), Color3.fromRGB(34, 96, 52)
local WHITE, YELLOW = Color3.new(1, 1, 1), Color3.fromRGB(255, 222, 40)
-- The printed cards. The prints: sheets of 15 cells (3 x 5 of 341 x 187, every 341 x 204: the box's own size, so
-- nothing is blown up and the torn edges stay crisp), fixed slots in the looks config
-- (.planning/first-minutes/fold-cards/cards.py pack). The plates: the Hangar's white label paper in charcoal, its
-- own shape (never stretched): what it is, then the name; a long name drops to SMALL, then its plate grows (Alan
-- 2026-12-04: bigger words; the sizes match cards.py's KIND, NAME, SMALL).
local BROWN, PLATE = Color3.fromRGB(58, 54, 52), 313 / 90 -- (charcoal: Alan's pick 2026-12-04, white words read on it over every print)
local KIND, NAME, SMALL, EDGE = { 16, 150, 30 }, { 100, 262, 40 }, 33, 44 -- top (the name's: middle), width, letters; paper kept round the words
-- The weapon's card as the buy moment (Alan 2026-12-13, his pick B of Codex's three: .planning/fold-buy/look-b.png).
-- Folded by a paid gun you don't own, the card grows, turns a little and stands in front of its neighbours, a touch
-- taller for the chest badge's red sticker (its words below) slapped across its top-left corner (wobbling as the chest
-- badges do); "Weapon" moves right of the sticker, the picture and name move down, and a big Buy now strip along its
-- bottom opens the buy note (PartBuyNote) at once. It sits a little higher than in the picture so Buy now stays clear
-- of the name line under the row (Codex's picture crowded it). It grows from its own middle, over both neighbours alike
-- (Alan 2026-12-13: shifted left as in the picture it covered the skin and not the trail). Sizes in the card's own
-- units, measured off the picture.
local GROW, TURN, SELL_H, RISE = 1.3, -3, 210, 56 -- its scale, tilt, height; how much higher
local STICKER = { 119.5, 11.7, 270, 80, -12 } -- the sticker's middle, size and tilt
-- Its words: one of these a showing, at random, never the last showing's (Alan's pick, 2026-12-13).
local SLAPS = { "Want it?", "Payback time!", "Check it out!" }
local lastSlap = math.random(#SLAPS)
local OVER, UNDER, INSET = 60, 20, 24 -- on a phone: room kept for the sticker above the card, the strip below it, its tip at the left
local SPREAD = 48 -- on a computer the side cards move this much apart while it sells, their buttons clear of it

local FoldCam = {}
local planes = workspace:WaitForChild("Planes")

local function outCubic(x) x = 1 - math.clamp(x, 0, 1); return 1 - x * x * x end
local function inOutCubic(x)
	x = math.clamp(x, 0, 1)
	return x < 0.5 and 4 * x * x * x or 1 - (-2 * x + 2) ^ 3 / 2
end
local function outBack(x) x = math.clamp(x, 0, 1) - 1; return 1 + 2.7 * x * x * x + 1.7 * x * x end

-- The plane that folded you, when the fold cam should show it.
function FoldCam.folder(event)
	local me = tostring(Players.LocalPlayer.UserId)
	if event.kind ~= "death" or event.practice or event.cause == "fresh" or event.victimId ~= me or not event.killerId or event.killerId == me then return nil end
	local model = planes:FindFirstChild(tostring(event.killerId))
	return model and model:GetAttribute("State") == "FLYING" and model:FindFirstChild("Root") and model or nil
end

function FoldCam.start(getPlane)
	local params = RaycastParams.new()
	params.FilterType, params.RespectCanCollide = Enum.RaycastFilterType.Include, true
	params.FilterDescendantsInstances = { workspace:FindFirstChild("Arena") or workspace:WaitForChild("GreyboxRoom") }
	-- How much of the way from one point to another is open air (1 = all of it).
	local function open(from, to)
		local way = to - from
		local hit = workspace:Spherecast(from, 1.5, way, params)
		return hit and hit.Distance / way.Magnitude or 1
	end

	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "FoldCam", true, false, 4, false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling -- (a card's pieces always draw on it; the selling card over its neighbours)
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local box = Instance.new("Frame")
	box.Name, box.BackgroundTransparency, box.AnchorPoint = "Box", 1, Vector2.new(0.5, 1)
	box.Position, box.Size, box.Parent = UDim2.new(0.5, 0, 1, -14), UDim2.fromOffset(BOX_W, BOX_H), gui
	local pop = Instance.new("UIScale")
	pop.Parent = box
	local column = Instance.new("Frame") -- the three cards: a row or a column (`place`)
	column.Name, column.BackgroundTransparency, column.Parent = "Cards", 1, gui
	local popCards = Instance.new("UIScale")
	popCards.Parent = column
	-- White (or yellow) words with the dark edge, centred: the words that float over the game.
	local function floating(key, text, y, h, size, colour)
		local label = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(box, key, text, 0, y, BOX_W, h, size)))
		label.TextColor3, label.TextXAlignment = colour, Enum.TextXAlignment.Center
		return label
	end
	local name = floating("Name", "", WHO, 62, 56, YELLOW)
	-- White words with the dark edge filling a paper (a plate or a button), centred.
	local function on(paper, key, text, w, h, size)
		local label = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(paper, key, text, 0, 0, w, h, size)))
		label.Size, label.TextColor3, label.TextXAlignment = UDim2.fromScale(1, 1), WHITE, Enum.TextXAlignment.Center
		return label
	end
	local AGAIN_W = 340
	local againPaper = PaperUI.image(box, "RefoldPaper", Assets.hangarShelf.statLabel, (BOX_W - AGAIN_W) / 2, AGAIN, AGAIN_W, AGAIN_W / PLATE)
	againPaper.ScaleType = Enum.ScaleType.Stretch -- (sized to its own shape)
	local again = on(againPaper, "Refold", "Tap to refold", AGAIN_W, AGAIN_W / PLATE, 44)
	-- Folded by your rival, or the pilot you are in a challenge with (Alan 2026-12-16): the count between you, up top for as
	-- long as the fold cam shows: "You 1 - 3 Mia" (MatchBoard). Their number slams up to the new count.
	local RIVAL, TALLY = 820, 0.4 -- the board's width; seconds to the slam
	local board = MatchBoard.new(gui, "Rival", RIVAL)
	local rivalBoard, rivalPop = board.frame, board.pop
	local MINE, THEIRS = Color3.fromRGB(125, 205, 255), { rival = Color3.fromRGB(214, 160, 255), challenge = Color3.fromRGB(140, 235, 160) }
	local you = board.say("You", "You", 0, 46, 75, 150, 76, MINE, Enum.TextXAlignment.Right)
	local myCount = board.say("Mine", "", 0, 46, 100, 150, 142, MINE)
	local dash = board.say("Dash", "-", 0, 46, 70, 150, 90)
	local theirCount = board.say("Theirs", "", 0, 46, 100, 150, 142)
	local theirPop = Instance.new("UIScale")
	theirPop.Parent = theirCount
	local rivalName = board.say("Name", "", 0, 46, 390, 150, 76, nil, Enum.TextXAlignment.Left)
	-- The row stays in the middle of the paper whatever the name's length; a long name gets all the room there is.
	local function nameRival(text)
		local room = math.clamp((utf8.len(text) or #text) * 21, 70, 390) -- (about 20 a letter, measured in Play)
		local x = (RIVAL - 350 - room) / 2
		for _, piece in { { you, 0 }, { myCount, 85 }, { dash, 180 }, { theirCount, 245 }, { rivalName, 350 } } do
			piece[1].Position = UDim2.fromOffset(x + piece[2], 46)
		end
		rivalName.Size, rivalName.Text = UDim2.fromOffset(room, 150), text
		NameLine.draw(rivalName, { text }, room) -- (shrinks what still doesn't fit)
	end
	-- One rarity card: a line saying what it is, the thing's name under it as big as fits (the binder's cards scale
	-- their names the same way), its words ending above the Buy strip and centred in the room left (Alan 2026-12-04:
	-- nothing ever covers the words; they shrink instead). `left`: room kept for a picture. Returns card and name.
	local function card(key, size, what, left)
		local paper = PaperUI.image(column, key, Assets.hangar.cardWide, 0, 0, size.X, size.Y)
		local across = size.X * 0.8 - left
		local kind = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(paper, "Kind", what, size.X * 0.1 + left, size.Y * 0.08, across, size.Y * 0.26, math.round(size.Y * 0.22))))
		local top, bottom = size.Y * 0.32, size.Y - BUY.Y + OUT.Y - 8
		local label = PaperUI.loud(PaperUI.words(paper, "Name", "", size.X * 0.1 + left, top, across, bottom - top, 56))
		kind.TextXAlignment, label.TextXAlignment, label.TextWrapped, label.TextScaled = Enum.TextXAlignment.Center, Enum.TextXAlignment.Center, true, true
		kind.TextColor3 = WHITE -- (white with the dark edge: Alan 2026-12-04)
		local most = Instance.new("UITextSizeConstraint")
		most.MaxTextSize, most.MinTextSize, most.Parent = 56, 22, label
		return paper, label
	end
	-- A skin's or trail's card: the torn paper (printed in `fill`) and its two plates, tilted a little, `lean` apart.
	-- Returns the paper and a function that writes the name.
	local function printed(key, what, lean)
		local paper = PaperUI.image(column, key, Assets.hangar.cardWide, 0, 0, SIDE.X, SIDE.Y)
		paper.ScaleType = Enum.ScaleType.Stretch -- (the prints are drawn for the card's size here)
		local function plate(name, text, y, w, size, turn)
			local strip = PaperUI.image(paper, name, Assets.hangarShelf.statLabel, (SIDE.X - w) / 2, y, w, w / PLATE, turn)
			strip.ImageColor3, strip.ScaleType = BROWN, Enum.ScaleType.Stretch
			return strip, on(strip, "Words", text, w, w / PLATE, size)
		end
		plate("Kind", what, KIND[1], KIND[2], KIND[3], 1.5 * lean)
		local strip, label = plate("Name", "", NAME[1] - NAME[2] / PLATE / 2, NAME[2], NAME[3], -1.2 * lean)
		return paper, function(text)
			label.Text, label.TextSize = text, NAME[3]
			strip.Size = UDim2.fromOffset(NAME[2], NAME[2] / PLATE)
			task.spawn(function() -- (measuring waits on Roblox; most names fit as they are)
				local params = Instance.new("GetTextBoundsParams")
				params.Text, params.Font, params.Size, params.Width = text, label.FontFace, NAME[3], 4000
				local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
				local room = NAME[2] - EDGE
				if not ok or label.Text ~= text or bounds.X <= room then return end
				local size = math.clamp(math.floor(NAME[3] * room / bounds.X), SMALL, NAME[3])
				local w = math.max(NAME[2], bounds.X * size / NAME[3] + EDGE)
				label.TextSize, strip.Size = size, UDim2.fromOffset(w, w / PLATE)
			end)
		end
	end
	local skinCard, skinName = printed("Skin", "Skin", 1)
	local gunCard, gunName = card("Weapon", MIDDLE, "Weapon", 124)
	local trailCard, trailName = printed("Trail", "Trail", -1)
	local grow = Instance.new("UIScale")
	grow.Parent = gunCard
	local gunKind = gunCard:FindFirstChild("Kind")
	local plain = { gunKind.Position, gunKind.Size, gunName.Position, gunName.Size } -- (the card's words when it isn't selling)
	-- This showing's weapon card is the buy moment; its sticker and Buy now, each with a UIScale for their slam and pop.
	local selling, sticker, stickPop, buyNow, buyPop = false, nil, nil, nil, nil
	local knocks = 0 -- (each of its two knocks sounds once a showing)
	local stop -- (below: ends a showing)
	local reactButton -- the React strip, when there is one
	local made = {} -- what one showing put in the box (the weapon's picture, the Buy strips): cleared with it
	local rest = {} -- each card's place (`place`); the buy moment moves the cards from there
	-- A row at the bottom (a computer) or a column at the left (a phone).
	local function place(phone)
		local apart = selling and SPREAD or 0
		local at = { -apart, SIDE.X + ROW_GAP, SIDE.X + MIDDLE.X + ROW_GAP * 2 + apart }
		local y = 0 -- (the column: down from the top, room kept round a selling card)
		for k, paper in { skinCard, gunCard, trailCard } do
			local sells = k == 2 and selling
			local size = if sells then UDim2.fromOffset(MIDDLE.X, SELL_H) else paper.Size -- (the grown size, whatever the moment's at)
			local g = sells and GROW or 1
			local w, h = size.X.Offset * g, size.Y.Offset * g
			if phone then
				y += sells and OVER * g or 0
				paper.Position = UDim2.fromOffset(w / 2 + (sells and INSET * g or 0), y + h / 2)
				y += h + COL_GAP + (sells and UNDER * g or 0)
			else
				paper.Position = UDim2.fromOffset(at[k] + size.X.Offset / 2, size.Y.Offset / 2 - (sells and RISE or 0))
			end
			rest[paper] = paper.Position
		end
		column.Size = if phone then UDim2.fromOffset(COLUMN.X, y - COL_GAP) else UDim2.fromOffset(ROW.X, ROW.Y)
		column.AnchorPoint = phone and Vector2.new(0, 0.5) or Vector2.new(0.5, 1)
	end
	-- A plate over a card's bottom-right corner: "Yours", "Soon" (a trail coming with a skin not out yet), or "Level N"
	-- for free gear that comes with its level.
	local function plate(paper, say)
		local size = paper.Size
		local strip = PaperUI.image(paper, "Have", Assets.hangarShelf.statLabel, size.X.Offset - BUY.X + OUT.X, size.Y.Offset - BUY.Y + OUT.Y - 8, BUY.X, BUY.X / PLATE, -2)
		strip.ImageColor3, strip.ScaleType = BROWN, Enum.ScaleType.Stretch
		on(strip, "Words", say, BUY.X, BUY.Y, 40)
		table.insert(made, strip)
		return strip
	end
	local owned, profile = {}, nil
	local onCard, showing = {}, {} -- each look card's plate or buttons, and the look it shows
	-- What was sent to Roblox's purchase box from here: id -> its count's name (`bought` when it arrives).
	-- ponytail: a box cancelled here and the same thing bought later elsewhere in the session counts here too; clear
	-- `asked` on Roblox's purchase-finished signal if the dashboard shows that matters.
	local asked = {}
	-- Interest in a buy (Alan 2026-12-13): the mouse on one of the box's buttons, the buy note open, Roblox's purchase
	-- box open from here (it makes you wait before Buy), the unlock paper of what you just bought, or a menu over it (Find
	-- in Hangar opens the Hangar over the fold cam; Back comes back to it). While it lasts the fold cam stays (the server
	-- holds your desk: "foldHold"), and a whole fold cam (combat.fold_cam_seconds) after: "the timer resets". A tap
	-- off the buttons still refolds.
	local hovered, boxAt = nil, nil -- the button under the mouse; when Roblox's box was asked for (nil: closed)
	local function interested()
		return hovered ~= nil and hovered.Parent ~= nil or PartBuyNote.isOpen() or PilotCard.isOpen()
			or Opening.busy() -- (a bought look's unlock paper, up until Done: Alan 2026-12-13)
			or Root:GetAttribute("OverlayOpen") == true -- (the Hangar from Find in Hangar, or any menu, over it)
			or boxAt ~= nil and os.clock() - boxAt < Gameplay.combat.fold_cam_hold_max_seconds -- (a box never heard closing)
	end
	local function watched(button)
		button.MouseEnter:Connect(function() hovered = button end)
		button.MouseLeave:Connect(function() if hovered == button then hovered = nil end end)
		return button
	end
	game:GetService("MarketplaceService").PromptProductPurchaseFinished:Connect(function(userId)
		if userId == Players.LocalPlayer.UserId then boxAt = nil end
	end)
	-- A skin's or trail's card (Alan 2026-12-13): yours, a plate; not yours, two buttons along its bottom. Find in Hangar
	-- asks for your desk, ends the fold cam and opens the Hangar's Customize on that look, where Back brings you straight
	-- back to the game (Alan 2026-12-04). Buy now opens Roblox's purchase box over the fold cam, so a cancel on either
	-- leaves the other ("you can click cancel on any one of those and then go to the other one"). A look not sold for
	-- Robux (a trail that comes with its skin, a beta capsule skin) has Find in Hangar only: the Hangar says how to get it.
	-- Counted from the start (Report.offer "fold skin" / "fold trail"): seen, each button, bought.
	local function lookCard(paper, item)
		for _, thing in onCard[paper] or {} do thing:Destroy() end
		onCard[paper], showing[paper] = {}, item
		if Looks.owns(profile, item.id) or item.pendingSkin then
			table.insert(onCard[paper], plate(paper, item.pendingSkin and "Soon" or "Yours"))
			return
		end
		local count = "fold " .. item.kind
		Report.offer(count, "seen")
		local function strip(key, art, text, x, w, turn, press)
			local button = watched(PaperUI.button(paper, key, art, "", x, SIDE.Y - PAIR_H + OUT.Y, w, PAIR_H, turn, press))
			PaperUI.fitWords(on(button, "Words", text, w, PAIR_H, PAIR_SIZE), w * ROOM)
			table.insert(onCard[paper], button)
			table.insert(made, button)
		end
		-- (on its outer side: the skin's at its left, the trail's at its right, away from the weapon's card)
		local left = if paper == skinCard then -OUT.X else SIDE.X + OUT.X - BUYNOW_W - PAIR_GAP - HANGAR_W
		strip("FindInHangar", Assets.mainmenu.strip.yellow, "Find in Hangar", left, HANGAR_W, -2, function()
			Report.offer(count, "find in hangar")
			hovered = nil -- (the Hangar covers the button: its MouseLeave may never come)
			-- Over the fold cam, which waits behind it; Back comes back to it (Alan 2026-12-13).
			require(script.Parent.MenuController).show("hangar", true, "customize", item.kind, item.id)
		end)
		if item.robux and (item.kind == "skin" or item.sold) then
			strip("BuyNow", Assets.mainmenu.strip.green, "Buy now", left + HANGAR_W + PAIR_GAP, BUYNOW_W, 2, function()
				Report.offer(count, "buy now")
				asked[item.id], boxAt = count, os.clock()
				Root.RoundAction:FireServer(profile and profile.mock == true and Prices.buyAction or "buyProduct", "look_" .. item.id)
			end)
		end
	end
	-- Fills the box for a showing: `who` = name, level, prestige; `weapon` = the Catalog id of the part that folded you.
	local function fill(folder, who, weapon)
		for _, thing in made do thing:Destroy() end
		table.clear(made); reactButton = nil
		selling, sticker, knocks = false, nil, 0
		name.Text = who[1] or ""
		NameLine.draw(name, who[2] and { { level = who[2], prestige = who[3] }, { text = " " .. Ranks.name(who[2]) .. "  ", colour = WHITE }, who[1] or "" } or nil, BOX_W)
		-- (the box is narrow now: a long line shrinks to fit it)
		for _, look in { { skinCard, skinName, "Skin", "Plain paper" }, { trailCard, trailName, "Trail", "No trail" } } do
			local item = Looks.item(folder:GetAttribute(look[3]) or "")
			local sheet, cell, offset = Opening.print(item and item.id or "") -- (no look, or its sheet not uploaded: the plain card)
			local paper = look[1]
			paper.Image, paper.ImageColor3 = sheet or Assets.hangar.cardWide, sheet and WHITE or Customize.tint(item and item.tier)
			paper.ImageRectSize = sheet and cell or Vector2.zero
			paper.ImageRectOffset = sheet and offset or Vector2.zero
			look[2](item and item.name or look[4])
			onCard[paper], showing[paper] = nil, nil
			if item then lookCard(paper, item) end
		end
		local item
		for _, each in Unlock.items(0, 999) do if each.part.id == weapon then item = each end end
		gunCard.Visible = item ~= nil
		if not item then return end
		local part, level = item.part, Players.LocalPlayer:GetAttribute("Level") or 1
		selling = not owned[part.id] and not item.free
		gunName.Text, gunCard.ImageColor3 = part.name, Customize.tint()
		gunCard.Size = UDim2.fromOffset(MIDDLE.X, selling and SELL_H or MIDDLE.Y)
		gunCard.ScaleType = selling and Enum.ScaleType.Stretch or Enum.ScaleType.Fit -- (its torn paper a touch taller)
		gunCard.Rotation, gunCard.ZIndex, grow.Scale = selling and TURN or 0, selling and 2 or 1, selling and GROW or 1
		gunKind.Position, gunKind.Size = if selling then UDim2.fromOffset(250, 24) else plain[1], if selling then UDim2.fromOffset(152, 50) else plain[2]
		gunName.Position, gunName.Size = if selling then UDim2.fromOffset(160, 88) else plain[3], if selling then UDim2.fromOffset(226, 62) else plain[4]
		local frame, turn = Unlock.view(gunCard, item, selling and 37 or 34, selling and 48 or 26, selling and 124 or 140, selling and 124 or 140)
		turn(0.6, nil, nil, 0.92) -- (a steady three-quarter look, filling its space)
		table.insert(made, frame)
		if not selling then
			plate(gunCard, (owned[part.id] or level >= part.min_level) and "Yours" or "Level " .. part.min_level) -- (owned, or free gear)
			return
		end
		Report.offer("fold weapon", "seen")
		local strip = watched(PaperUI.button(gunCard, "BuyNow", Assets.mainmenu.strip.green, "", 60, 152, 300, 75, 2, function()
			Report.offer("fold weapon", "tapped")
			PartBuyNote.show(part, function()
				asked[part.id], boxAt = "fold weapon", os.clock()
				Root.RoundAction:FireServer("buyProduct", "part_" .. part.id)
			end)
		end, 50))
		-- (its own shape, 4 to 1: wider, as in the picture, stretched its paper and blurred it; Alan 2026-12-13)
		on(strip, "Words", "Buy now", 300, 75, 58)
		-- The sticker: the chest badge's two paper layers (white die-cut backing, red paper on it), each with its own soft
		-- shadow, then the words; it turns as one. Flatter than the chest badge's (one line of words, as in the picture).
		local s = STICKER
		sticker = PaperUI.image(gunCard, "Sticker", "", s[1] - s[3] / 2, s[2] - s[4] / 2, s[3], s[4], s[5])
		sticker.ZIndex = 3
		local function layer(name, id, x, y, w, h, dx, dy)
			for _, shade in { true, false } do
				local piece = PaperUI.image(sticker, name .. (shade and "Shadow" or ""), id, x + (shade and dx or 0), y + (shade and dy or 0), w, h)
				piece.ScaleType, piece.ZIndex = Enum.ScaleType.Stretch, 3
				if shade then piece.ImageColor3, piece.ImageTransparency = Color3.new(0, 0, 0), 0.75 end
			end
		end
		layer("Back", Assets.shop.chestBadgeBack, 0, 0, s[3], s[4], 4, 6)
		layer("Red", Assets.shop.chestBadgeRed, s[3] * 0.0696, s[4] * 0.0855, s[3] * 0.861, s[4] * 0.826, 2, 3) -- (the chest badge's even rim)
		lastSlap = (lastSlap + math.random(1, #SLAPS - 1) - 1) % #SLAPS + 1
		local words = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(sticker, "Words", SLAPS[lastSlap], 32, 8, s[3] - 64, s[4] - 16, 48)))
		words.TextColor3, words.TextXAlignment, words.ZIndex = WHITE, Enum.TextXAlignment.Center, 3
		PaperUI.fitWords(words, 170) -- (the short "Want it?" grows to fill as much red as the long ones, which shrink to about 40)
		table.insert(made, strip)
		table.insert(made, sticker)
		-- Both wait for their beat (`moment`), each with its own scale for the slam and the pop.
		stickPop, buyPop = Instance.new("UIScale"), Instance.new("UIScale")
		stickPop.Parent, buyPop.Parent, buyNow = sticker, strip, strip
		sticker.Visible, strip.Visible = false, false
	end
	-- The buy moment (Alan 2026-12-13, his beats): the row pops in with the weapon card plain-sized; a beat later it swells
	-- past its size, tilting, then slams down with a knock, its neighbours jolted; the sticker slams on as it lands (the
	-- FIRST FOLD! stamp's slam and knock), settles and wobbles; Buy now pops in last and breathes. `r`: seconds since the
	-- camera arrived; `phone`: the column.
	local SWELL_AT, SWELL, SLAM, PEAK = BOX_AT + POP + 0.3, 0.15, 0.12, 1.5 -- when it swells, for how long, the slam; how big
	local LAND = SWELL_AT + SWELL + SLAM
	local STICK, BUY_AT = 0.15, LAND + 0.15 -- the sticker's fall; Buy now's pop
	local function knock(n) if knocks < n then knocks = n; Audio.play("chestKnock") end end
	local function moment(r, phone)
		local s -- the card's scale
		if r < SWELL_AT then s = 1
		elseif r < SWELL_AT + SWELL then s = 1 + (PEAK - 1) * outCubic((r - SWELL_AT) / SWELL)
		elseif r < LAND then local x = (r - SWELL_AT - SWELL) / SLAM; s = PEAK + (GROW * 0.94 - PEAK) * x * x
		else local u = r - LAND; s = GROW - GROW * 0.06 * math.exp(-8 * u) * math.cos(14 * u); knock(1) end
		local f = (s - 1) / (GROW - 1) -- (0 plain, 1 grown; past 1 in the swell)
		grow.Scale, gunCard.Rotation = s, TURN * f
		gunCard.Size = UDim2.fromOffset(MIDDLE.X, MIDDLE.Y + (SELL_H - MIDDLE.Y) * math.clamp(f, 0, 1))
		local at = rest[gunCard]
		gunCard.Position = if phone then at + UDim2.fromOffset((MIDDLE.X / 2 + INSET) * (s - GROW), 0)
			else UDim2.fromOffset(at.X.Offset, MIDDLE.Y / 2 + (at.Y.Offset - MIDDLE.Y / 2) * f)
		local u = r - LAND -- the neighbours' jolt: pushed away at the hit, wobbling back
		local d = if u > 0 and u < 0.5 then 10 * math.exp(-12 * u) * math.cos(24 * u) else 0
		skinCard.Position = rest[skinCard] + (if phone then UDim2.fromOffset(0, -d) else UDim2.fromOffset(-d, 0))
		trailCard.Position = rest[trailCard] + (if phone then UDim2.fromOffset(0, d) else UDim2.fromOffset(d, 0))
		sticker.Visible = u > 0
		if u > 0 then
			local x = u / STICK
			local w = u - STICK -- (after it lands: settling, then the chest badges' wobble)
			stickPop.Scale = if x < 1 then 2 + (0.88 - 2) * x * x else 1 - 0.12 * math.exp(-6 * w) * math.cos(12 * w)
			sticker.Rotation = STICKER[5] + (if x < 1 then -6 else -6 * math.exp(-5 * w) * math.cos(10 * w) + 5 * math.sin(3 * w) * math.clamp(w / 0.6, 0, 1))
			if x >= 1 then knock(2) end
		end
		local b = r - BUY_AT
		buyNow.Visible = b > 0
		buyPop.Scale = outBack(b / 0.2) * (1 + 0.04 * math.sin(4 * math.max(0, b - 0.2)))
	end

	local focus = Instance.new("DepthOfFieldEffect")
	focus.Name, focus.Enabled, focus.Parent = "FoldCamFocus", false, workspace.CurrentCamera

	-- The fold cam now: folder, mine, began, who; then from, fov, whip, arc, side, long, yaw, pull, last, lens.
	local shot
	-- The folder's own small name tag hides while the caption names it.
	local function ownTag(on)
		local own = shot.folder.Parent and shot.folder:FindFirstChild("Root") and shot.folder.Root:FindFirstChild("PilotName")
		if own then own.Enabled = on end
	end
	-- The pictures Loading keeps drawn 99% see-through so they stay loaded (KeepDrawn, KeepDrawnPlay) stack into a faint
	-- shape at the left over the shot (Alan 2026-12-04, as in the winners' scene): hidden while the fold cam shows.
	local function keptDrawn(on)
		if Root:GetAttribute("Cutscene") then return end -- (the winners' scene has them)
		for _, name in { "KeepDrawn", "KeepDrawnPlay" } do
			local layer = Players.LocalPlayer.PlayerGui:FindFirstChild(name)
			if layer then layer.Enabled = on end
		end
	end
	function stop()
		if not shot then return end
		if shot.mine then Report.view("fold cam", os.clock() - shot.began) end
		keptDrawn(true)
		ownTag(true)
		for _, thing in made do thing:Destroy() end
		table.clear(made); reactButton = nil
		focus.Enabled = false
		gui.Enabled = false
		shot, hovered, boxAt = nil, nil, nil
	end
	-- Your profile, and what you own. A buy started here that has arrived is counted, and a card showing it says Yours.
	Root:WaitForChild("ProfileView").OnClientEvent:Connect(function(view)
		profile, owned = view, view.ownership or owned
		local got = false
		for id, count in asked do
			if owned[id] or Looks.owns(view, id) then asked[id], got = nil, true; Report.offer(count, "bought") end
		end
		if not (got and shot) then return end
		for paper, item in showing do if Looks.owns(view, item.id) then lookCard(paper, item) end end
	end)
	-- "Tap to refold": asks the server for the desk (it never comes sooner than the usual wait; an early ask is remembered).
	local flight = Root:WaitForChild("FlightAction")
	local function refold() flight:FireServer("refold") end
	game:GetService("UserInputService").InputBegan:Connect(function(input, taken)
		-- (a press on a button of the box is `taken`: never a refold; nor one on Roblox's purchase box or the buy note)
		if taken or not (shot and shot.mine) or interested() then return end
		local kind, key = input.UserInputType, input.KeyCode
		if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch or key == Enum.KeyCode.Space
			or key == Enum.KeyCode.Return or key == Enum.KeyCode.ButtonA then refold() end
	end)
	-- who: the folder's name, level and prestige. mine: your folded plane (nil: a dev showing, which skips the wait).
	-- weapon: the Catalog id of the part that folded you (nil: none to show).
	function FoldCam.show(folder, who, mine, weapon)
		stop()
		shot = { folder = folder, who = who, mine = mine, weapon = weapon, began = os.clock() - (mine and 0 or WAIT) }
		keptDrawn(false)
	end

	Root:WaitForChild("CombatEvents").OnClientEvent:Connect(function(events)
		for _, event in events do
			local folder, mine = FoldCam.folder(event), getPlane()
			if folder and mine then
				FoldCam.show(folder, { event.killer, event.killerLevel, event.killerPrestige }, mine, event.how and event.how.weapon)
			elseif event.kind == "death" and event.victimId == tostring(Players.LocalPlayer.UserId) then
				refold() -- (no fold cam to watch: the usual wait, whatever the server planned)
			end
		end
	end)

	RunService:BindToRenderStep("FoldCam", Enum.RenderPriority.Camera.Value + 2, function(dt)
		if not shot then return end
		local t, mine = os.clock() - shot.began, shot.mine
		-- Interested in a buy: the server holds your desk (every half second), and the shot stays a moment after.
		if interested() then
			shot.keen = os.clock()
			if mine and os.clock() - (shot.held or 0) > 0.5 then shot.held = os.clock(); flight:FireServer("foldHold") end
		end
		local keen = os.clock() - (shot.keen or -math.huge) < Gameplay.combat.fold_cam_seconds + 1
		-- Your new plane is at the desk (or the watch ran out): the chase camera has it again.
		if t > Gameplay.combat.fold_cam_seconds + (mine and 1 or 0) and not keen
			or mine and (getPlane() ~= mine or not mine.Parent or mine:GetAttribute("State") ~= "DESTROYED") then
			stop()
			return
		end
		if t < WAIT then return end
		local camera = workspace.CurrentCamera
		local body = shot.folder.Parent and shot.folder:FindFirstChild("Root")
		local state = body and shot.folder:GetAttribute("State")
		if not body or state == "DESTROYED" or state == "DESK" then
			-- Folded itself, or landed: the camera holds still, then your desk comes.
			focus.Enabled = false
			gui.Enabled = shot.shown == true and not Root:GetAttribute("OverlayOpen") -- (back from a menu: the cards again)
			if not shot.last then refold(); stop(); return end
			camera.CFrame, camera.FieldOfView = shot.last, shot.lens
			shot.gone = shot.gone or t
			if t - shot.gone > GONE and not keen then refold() end
			return
		end
		local at = body.Position
		local look = body.CFrame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z)
		-- The camera turns with the folder slowly (a loop flips its heading; the camera swings round, never jumps).
		if flat.Magnitude > 0.2 then
			local yaw = math.atan2(-flat.X, -flat.Z)
			shot.yaw = shot.yaw and shot.yaw + math.atan2(math.sin(yaw - shot.yaw), math.cos(yaw - shot.yaw)) * (1 - math.exp(-3 * dt)) or yaw
		end
		local heading = CFrame.Angles(0, shot.yaw or 0, 0)
		if not shot.from then
			shot.from, shot.fov, shot.pull = camera.CFrame, camera.FieldOfView, 1
			-- The camera keeps its distance in plane lengths.
			-- ponytail: a throwaway copy just to measure; LaunchThrow.planeCopy is the one measure of a plane's look.
			local copy, size = Throw.planeCopy(shot.folder)
			if copy then copy:Destroy() end
			shot.long = size and math.max(size.X, size.Z) or 16
			local far = (shot.from.Position - at).Magnitude
			shot.whip = WHIP[1] + (WHIP[2] - WHIP[1]) * math.clamp((far - 120) / 480, 0, 1)
			shot.arc = math.min(45, far * ARC)
			-- The side with more open air, now and where the folder will be when the ride ends; a tie goes to the near side.
			local ahead, best = body.AssemblyLinearVelocity * RIDE, -1
			for _, side in { 1, -1 } do
				local near = (shot.from.Position - at):Dot(heading.RightVector) * side > 0 and 0.05 or 0
				local score = open(at, at + heading * (Vector3.new(side * FROM.X, FROM.Y, -FROM.Z) * shot.long))
					+ open(at + ahead, at + ahead + heading * (Vector3.new(side * TO.X, TO.Y, -TO.Z) * shot.long)) + near
				if score > best then best, shot.side = score, side end
			end
			ownTag(false)
			fill(shot.folder, shot.who, shot.weapon)
			local me, kind = Players.LocalPlayer, nil
			for _, each in { { "challenge", "ChallengeId", "ChallengeMe", "ChallengeThem" }, { "rival", "RivalId", "RivalMe", "RivalThem" } } do
				if not kind and me:GetAttribute(each[2]) == shot.folder.Name then
					kind, shot.rival = each[1], me:GetAttribute(each[4]) or 0
					myCount.Text = tostring(me:GetAttribute(each[3]) or 0)
				end
			end
			rivalBoard.Visible = kind ~= nil
			if kind then
				board.paint(kind, kind:upper())
				theirCount.TextColor3, rivalName.TextColor3 = THEIRS[kind], THEIRS[kind]
				theirCount.Text, theirPop.Scale = tostring(math.max(shot.rival - 1, 0)), 1
				nameRival(shot.who[1] or "")
			end
			-- Getting back at them: a bounty or a challenge, from here (PilotCard).
			local who = { id = shot.folder.Name, name = shot.who[1], level = shot.who[2], prestige = shot.who[3] }
			local w, h, words = 168, 44, 34
			if PaperUI.isPhone() then w, h, words = 262, 69, 52 end -- (they came out 15 points high; they grow outwards)
			for _, each in { { "Bounty", "yellow", 168 - w, PilotCard.canBounty, PilotCard.bounty, "BountySet" }, { "Challenge", "green", BOX_W - 168, PilotCard.canChallenge, PilotCard.challenge, "ChallengeOk" } } do
				if mine and each[4](who.id) then
					local button = PaperUI.button(box, each[1], Assets.mainmenu.strip[each[2]], each[1], each[3], AGAIN + 46 - h / 2, w, h, 0, function() each[5](who) end, words)
					table.insert(made, watched(button))
					Players.LocalPlayer:GetAttributeChangedSignal(each[6]):Once(function() button.Visible = false end) -- (used: it goes)
				end
			end
			-- A crayon reaction for them (Reactions): opens the six, or puts them away.
			if mine and Reactions.can(who.id) then
				reactButton = PaperUI.button(box, "React", Assets.mainmenu.strip.blue, "React", BOX_W - 168 + (PilotCard.canChallenge(who.id) and w + 14 or 0), AGAIN + 46 - h / 2, w, h, 0, function()
					if Reactions.isOpen(who.id) then Reactions.close() else Reactions.offer(who.id, who.name) end
				end, words)
				table.insert(made, watched(reactButton))
			end
		end
		local side, long = shot.side, shot.long
		local ride = t - WAIT - shot.whip -- seconds since the camera arrived
		local u, v = math.clamp(ride / RIDE, 0, 1), inOutCubic((ride - RIDE) / SETTLE)
		local rel = FROM:Lerp(TO, u):Lerp(FOLLOW, v) * long * BACK
		local offset = heading * Vector3.new(side * rel.X, rel.Y, -rel.Z)
		-- Pull in at once when a wall comes between, and quickly when something hangs close beside the line of sight
		-- (it would fill the front of the picture); ease back out after.
		local hit, near = workspace:Spherecast(at, 1.5, offset, params), workspace:Spherecast(at, CLEAR, offset, params)
		local pull = hit and math.max(5, hit.Distance - 0.5) / offset.Magnitude or 1
		local roomy = math.min(pull, near and math.max(5, near.Distance) / offset.Magnitude or 1)
		shot.pull = pull < shot.pull and pull or shot.pull + (roomy - shot.pull) * (1 - math.exp(-(roomy < shot.pull and 8 or 3) * dt))
		local eye = at + offset * shot.pull
		-- (pulled in by a wall the plane goes back to the middle of the picture, and the lens widens to keep all of it in)
		local room = math.clamp(shot.pull * 2 - 1, 0, 1)
		local function facing(from)
			return CFrame.lookAt(from, at - Vector3.yAxis * HIGH * long * room) * CFrame.Angles(0, -side * LEAD * room * (1 - v), 0)
		end
		if ride < 0 then
			-- The whip: it turns to find the folder early, then rushes in over the rooftops.
			local w = (t - WAIT) / shot.whip
			local e = inOutCubic(w)
			local spot = shot.from.Position:Lerp(eye, e) + Vector3.yAxis * shot.arc * math.sin(math.pi * e)
			camera.CFrame = CFrame.new(spot) * shot.from.Rotation:Lerp(facing(spot).Rotation, outCubic(w * 1.7))
			shot.lens = shot.fov + (LENS - shot.fov) * e + KICK * math.sin(math.pi * w)
		else
			camera.CFrame = facing(eye)
			shot.lens = LENS - CLOSER * u + (WIDE - LENS + CLOSER) * v - 2.5 * math.exp(-7 * ride) * math.sin(11 * ride) -- (a small bump as it lands)
		end
		shot.lens += (1 - shot.pull) * TIGHT
		camera.FieldOfView = shot.lens
		shot.last = camera.CFrame
		local sharp = math.clamp((t - WAIT) / shot.whip, 0, 1) -- (the blur comes in over the whip)
		focus.FocusDistance, focus.InFocusRadius = (camera.CFrame.Position - at).Magnitude, long * 1.2
		focus.FarIntensity, focus.NearIntensity, focus.Enabled = BLUR_FAR * sharp, BLUR_NEAR * sharp, true

		-- The box: pops in as the camera lands. "Tap to refold": its paper darkens over the usual wait (the server's word
		-- on when it ends); the words are faint until then (an early tap is remembered all the same).
		local view = camera.ViewportSize
		local phone = ScreenFit.kind() == "phone"
		local grow = outBack((ride - BOX_AT) / POP)
		pop.Scale = math.min(view.Y / 1080, view.X / 1400) * grow
		popCards.Scale = (if phone then pop.Scale else math.min(view.Y / 1080, view.X / (ROW.X + 40 + (selling and SPREAD * 2 or 0))) * grow)
		if phone ~= shot.phone then shot.phone = phone; place(phone) end
		-- (a computer: the row sits just over the name and "Tap to refold", clear of its Buy strips; Alan 2026-12-04 tried
		-- them swapped and kept this: the cards stay where the eye already is)
		column.Position = if phone then UDim2.new(0, COL_X, 0.5, 0) else UDim2.new(0.5, 0, 1, -14 - (BOX_H + OUT.Y + 14) * pop.Scale)
		shot.shown = ride > BOX_AT
		gui.Enabled = shot.shown and not Root:GetAttribute("OverlayOpen") -- (hidden under a menu: Find in Hangar's)
		if selling and sticker then moment(ride, phone) end
		if reactButton then reactButton.Visible = Reactions.can(shot.folder.Name) end -- (sent: it goes)
		if shot.rival then
			rivalPop.Scale = pop.Scale * 0.68
			rivalBoard.Position = UDim2.new(0.5, 0, 0, 146 * math.min(view.Y / 1080, view.X / 1400)) -- (under the match strip, over the plane)
			local since = ride - BOX_AT - POP - TALLY
			if since >= 0 then
				if not shot.tallied then shot.tallied = true; theirCount.Text = tostring(shot.rival); Audio.play("chestKnock") end
				theirPop.Scale = 1 + 0.9 * math.exp(-9 * since) * math.cos(12 * since)
			end
		end
		local from = mine and mine:GetAttribute("RefoldAt")
		local wait = Gameplay.combat.respawn_seconds
		local left = if mine then (from and from - workspace:GetServerTimeNow() or wait) else wait - t
		local done = math.clamp(1 - left / wait, 0, 1)
		againPaper.ImageColor3 = WAITING:Lerp(READY, done)
		again.TextTransparency = done >= 1 and 0 or 0.55
	end)
end

return FoldCam
