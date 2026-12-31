-- The shop (docs/decisions/2026-12-19-roblox-shop-follows-the-steam-look.md): one sheet of drawing paper on a cork board in
-- a wooden frame. Featured (the week's dearest look large over a crayon sky, live in 3D, two more, and the starter pack or
-- your next gun or booster), Deals (the week's eight, client/Deals), Chests, Parts, Boosts with the two passes, and Paper. Every page
-- fits the screen; nothing scrolls. Positions are the approved pictures' pixels (.planning/steam-shop-concept, 1672 x 941;
-- `K` turns them into sheet units); the papers are client/PaperPieces's.
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Commerce = require(Root.Generated.Commerce)
local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
local Assets = require(Root.Shared.UIAssets)
local Art = Assets.shop
local PaperUI = require(script.Parent.PaperUI)
local P = require(script.Parent.PaperPieces)
local Deals = require(script.Parent.Deals)
local TokenBadge = require(script.Parent.TokenBadge)
local Upgrades = require(Root.Shared.PartUpgrades)
local Aircraft = require(Root.Shared.Aircraft)
local Audio = require(script.Parent.Audio)
local HangarTrailPreview = require(script.Parent.HangarTrailPreview)
local PlaneLooks = require(script.Parent.PlaneLooks)
local Report = require(script.Parent.Report)
local Unlock = require(script.Parent.UnlockMoment)
local Prices = require(game.ReplicatedStorage.FlyFightPaper.Shared.RobuxPrices) -- Roblox's price for this player
local Chests = require(script.Parent.HangarChests)
local ChestOpening = require(script.Parent.ChestOpening)
local ChanceBar = require(script.Parent.ChanceBar)
local Widgets = require(script.Parent.HangarWidgets)
local Looks = require(Root.Shared.LooksRules)
local ShopScreen = {}

local K = PaperUI.W / 1672 -- concept pixels -> sheet units
local TEXT = 1.3 -- Kalam draws smaller letters than the concept's lettering at the same size
local INK, WHITE = PaperUI.INK, Color3.new(1, 1, 1)
local PREVIEW = Prices.selling -- the whole shop (RobuxPrices); outside Studio before "live", only Chests
-- The Robux prices Alan approved (docs/plan/SHOP-PRICES-PLAN.md). Display only: real prices must come from Roblox's
-- product info once live sales are approved (docs/systems/economy-and-shop.md).
local PRICE = {
	-- 2x boosts cheaper so the order holds against Double this match (docs/decisions/2026-11-12-double-this-match.md)
	xp_boost_15m = 10, xp_boost_30m = 15, xp_boost_60m = 25, xp_boost_180m = 69, xp_boost_300m = 99,
	paper_boost_15m = 10, paper_boost_30m = 15, paper_boost_60m = 25, paper_boost_180m = 69, paper_boost_300m = 99,
	paper_pack_1500 = 99, paper_pack_5000 = 299, paper_pack_7500 = 549, paper_pack_15000 = 799, paper_pack_40000 = 1999, paper_jar = 199,
	permanent_2x_xp = 1499, permanent_2x_paper = 999,
}
-- Value stickers (true per Robux: bigger packs and longer boosts give more for each Robux).
-- Paper packs per Robux: 40,000 20.0, 15,000 18.8, 5,000 16.7, 1,500 15.2, the 7,500 decoy 13.7 (SHOP-MONEY-PLAN).
local BADGE = { paper_pack_15000 = "Good Value", paper_pack_40000 = "Most Value",
	paper_boost_180m = "Good Value", paper_boost_300m = "Most Value", xp_boost_180m = "Good Value", xp_boost_300m = "Most Value" }
-- Pictures grow with the amount: small, stack (5,000 and the 7,500 decoy), pile, box (the 40,000 anchor).
local PACK_ICON = { paper_pack_1500 = "iconPaperSmall", paper_pack_5000 = "iconStack", paper_pack_7500 = "iconStack",
	paper_pack_15000 = "iconPaperPile", paper_pack_40000 = "iconPaperBox" }
local JAR = require(Root.Generated.Economy).paper_jar -- share, cap_paper, min_break_paper
-- The jar drawings (empty, and the same jar full): where the paper sits, as shares of the picture's height from its top.
local JAR_BOTTOM, JAR_TOP = 0.97, 0.2
-- How a real part is shown in a card, by kind: { turn, tilt } in degrees. Flat parts from nearly above, the rest at a
-- three-quarter angle. An item can give its own `pose` instead.
local POSE = { wings = { 0, -65 }, tail = { 62, -14 }, default = { 35, -25 } }
-- A part's still 3D picture at its pose, centred as seen: inside its round reach (to stay in a circle), or filling that
-- share of its box when given one.
local function still(parent, item, x, y, w, h, pose, fill)
	local view, turn, size = Unlock.view(parent, item, x, y, w, h)
	pose = pose or POSE[item.kind] or POSE.default
	turn(math.rad(pose[1]), math.rad(pose[2]), not fill and size.Magnitude / 2 / math.tan(math.rad(20)) * 1.05 or nil, fill)
	return view
end
-- The starter pack preview (example contents, Alan's OK pending: docs/decisions/2026-11-11-shop-direction.md).
local STARTER = { price = 99, seconds = (2 * 24 + 14) * 3600 + 5 * 60,
	items = { { token = true, label = "1 Upgrade Token" }, { icon = "iconStack", label = "1,500 Paper" }, { icon = "iconClockStar", label = "1 hour\n2x XP" }, { chest = "paper", label = "Paper Skin\nChest" } } } -- Alan 2026-11-12: 2x XP, not 2x Paper

local TIER = { common = "Common", rare = "Rare", legendary = "Legendary", mythical = "Mythical" }
local SKIN_POSE, TRAIL_POSE = { -128, -24 }, { 52, -30 } -- where the camera stands (turn, tilt): a skin's nose comes to the lower left, a trail runs there
local THREE = { { 50, 562 }, { 580, 1092 }, { 1110, 1622 } } -- three cards in a row
for key, value in { starter = true, id = "starter_pack", name = "Starter pack" } do STARTER[key] = value end

local commas = PaperUI.commas
local function now() return math.floor(workspace:GetServerTimeNow()) end -- the server's clock: every timer and day ends at once for everyone

local function duration(seconds)
	local minutes = seconds // 60
	if minutes < 60 then return minutes .. " min" end
	local hours = minutes / 60
	return hours == 1 and "1 hour" or string.format("%g hours", hours)
end

-- A giftable item's picture and words ("+5,000 Paper", "30 min of 2x XP"): the gift note and the gift moment.
function ShopScreen.itemLook(key)
	for _, product in Commerce.products do
		if product.key == key then
			if product.benefit == "paper_balance" then return Art[PACK_ICON[key] or "iconPaperSmall"], "+" .. PaperUI.commas(product.amount) .. " Paper" end
			local xp = product.benefit == "xp_seconds"
			return xp and Art.iconClockStar or Art.iconClockPaper, duration(product.amount) .. " of 2x " .. (xp and "XP" or "Paper")
		end
	end
	local chest = require(Root.Shared.LooksRules).chest(string.match(key, "^chest:(.+)$") or "") -- invite and group gifts
	if chest then return Art.iconGiftBox, chest.name end
	return Art.iconGiftBox, "A gift"
end
-- A Roblox player's head picture (their avatar, on a see-through background).
function ShopScreen.headshot(id) return "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150" end

-- The Paper jar picture (pixels in parent): the empty jar, and the full one showing below the paper's level (the two
-- drawings line up exactly). Keep the box wider than the jar: the picture's height fills it, so the level shares hold.
-- The jar's paper level for `inside` Paper (the report card animates it). Clipping is switched off under a turned
-- frame, so keep the jar out of rotated parents.
function ShopScreen.jarLevel(jar, inside)
	local level = JAR_BOTTOM - (JAR_BOTTOM - JAR_TOP) * math.clamp(inside / JAR.cap_paper, 0, 1)
	local clip = jar.Filled
	clip.Visible, clip.Position, clip.Size = inside > 0, UDim2.fromScale(0, level), UDim2.fromScale(1, 1 - level)
	clip.Full.Position, clip.Full.Size = UDim2.fromScale(0.5, (0.5 - level) / (1 - level)), UDim2.fromScale(1, 1 / (1 - level)) -- (pictures sit by their middle)
end

function ShopScreen.jarPicture(parent, inside, x, y, w, h)
	local jar = PaperUI.image(parent, "Jar", Art.jarEmpty, x, y, w, h)
	local clip = Instance.new("Frame")
	clip.Name, clip.BackgroundTransparency, clip.ClipsDescendants, clip.Parent = "Filled", 1, true, jar
	PaperUI.image(clip, "Full", Art.jarFull, 0, 0, 1, 1)
	ShopScreen.jarLevel(jar, inside)
	return jar
end

-- api = { buy(key), back() }
function ShopScreen.new(playerGui, api)
	local cover, sheet = PaperUI.screen(playerGui, "ShopScreen", {})
	cover.Active = true -- (a tap on its empty paper stops here: from the desk it opened the goals board or the chest behind)
	cover.BackgroundTransparency = 0
	-- The cork and its wooden frame are as big as the window, whatever its shape; the paper hangs in the middle.
	local function wall(name, image, z, how)
		local label = Instance.new("ImageLabel")
		label.Name, label.Image, label.BackgroundTransparency, label.Size, label.ZIndex, label.ScaleType, label.Parent = name, image, 1, UDim2.fromScale(1, 1), z, how, cover
		return label
	end
	wall("Cork", Assets.shopdeals.cork, 2, Enum.ScaleType.Crop)
	local wood = wall("Wood", Assets.shopdeals.frame, 3, Enum.ScaleType.Slice)
	wood.SliceCenter, sheet.ZIndex = Rect.new(60, 60, 740, 740), 4
	local function frame() wood.SliceScale = math.max(0.2, cover.AbsoluteSize.Y / 941 * 0.72) end
	cover:GetPropertyChangedSignal("AbsoluteSize"):Connect(frame)
	frame()
	local board = Instance.new("Frame") -- what comes over the paper: the notes and a chest's own pages
	board.Name, board.BackgroundTransparency, board.Size, board.ZIndex, board.Parent = "Board", 1, UDim2.fromOffset(PaperUI.W, PaperUI.H), 3, sheet

	local moving = {} -- pieces the loop below animates: { inst, kind, phase, size, pos, rot, ... }
	local function move(inst, kind, phase, extra)
		local entry = { inst = inst, kind = kind, phase = phase or 0, size = inst.Size, pos = inst.Position, rot = inst.Rotation }
		for key, value in extra or {} do entry[key] = value end
		table.insert(moving, entry)
		return inst
	end

	-- A picture in a box given as concept-pixel corners (relative to its parent's concept origin), stretched to it.
	local function pic(parent, name, id, x0, y0, x1, y1, rot)
		local label = PaperUI.image(parent, name, id, x0 * K, y0 * K, (x1 - x0) * K, (y1 - y0) * K, rot)
		label.ScaleType = Enum.ScaleType.Stretch
		return label
	end
	local function fit(label) label.ScaleType = Enum.ScaleType.Fit; return label end
	-- Body copy uses ink on paper. White, chalk and yellow lettering use a black edge.
	local function say(parent, name, text, x0, y0, x1, y1, size, opts)
		opts = opts or {}
		local label = PaperUI.words(parent, name, text, x0 * K, y0 * K, (x1 - x0) * K, (y1 - y0) * K, math.round(size * K * TEXT))
		label.TextXAlignment = opts.left and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
		if opts.color then
			label.TextColor3 = opts.color
			PaperUI.blackOutline(label)
		end
		if opts.loud then PaperUI.loud(label) end
		if opts.rot then label.Rotation = opts.rot end
		if not opts.grow then PaperUI.fitWords(label, (x1 - x0) * K * 0.96) end -- too long: smaller, never past its box
		return label
	end
	-- A paper button (hover grow, press squish from PaperUI) in a concept-pixel box.
	local function press(parent, name, id, x0, y0, x1, y1, callback, rot)
		local button = PaperUI.button(parent, name, id, "", x0 * K, y0 * K, (x1 - x0) * K, (y1 - y0) * K, rot or 0, callback, 10)
		button.ScaleType = Enum.ScaleType.Stretch
		return button
	end

	-- A short note at the bottom of the paper (the server's replies).
	local note = P.strip(board, "NoteTape", "tan", 400, 846, 1272, 908)
	local noteWords = P.say(note, "Words", "", 30, 0, 842, 62, 32, true)
	note.ZIndex, noteWords.ZIndex = 5, 5
	local localNote, localUntil = "", 0
	local function showNote()
		local text = os.clock() < localUntil and localNote or (game.Players.LocalPlayer:GetAttribute("MenuMessage") or "")
		note.Visible, board.NoteTapeShadow.Visible, noteWords.Text = text ~= "", text ~= "", text
	end
	local function preview(text)
		localNote, localUntil = text, os.clock() + 4
		showNote()
		task.delay(4.1, showNote)
	end
	game.Players.LocalPlayer:GetAttributeChangedSignal("MenuMessage"):Connect(showNote)
	showNote()

	local openPicker, startGifting, endGifting, giftFor -- (the gift note, below; giftFor: the friend picked here before an item)

	-- A note over a darkened shop that can't be clicked through.
	local function overNote(name)
		local frame = Instance.new("Frame")
		frame.Name, frame.BackgroundTransparency, frame.Size, frame.ZIndex, frame.Visible = name, 1, UDim2.fromScale(1, 1), 7, false
		frame.Parent = board
		local shade = Instance.new("TextButton") -- past the screen's edges, so nothing behind can be clicked
		shade.Name, shade.Text, shade.AutoButtonColor, shade.BorderSizePixel = "Shade", "", false, 0
		shade.BackgroundColor3, shade.BackgroundTransparency, shade.AnchorPoint = Color3.new(0, 0, 0), 0.45, Vector2.new(0.5, 0.5)
		shade.Position, shade.Size, shade.Parent = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(3, 3), frame
		return frame
	end

	local notePaper = P.note

	-- ===== "Wait for more?" before breaking a Paper jar that isn't full (Alan 2026-11-12) =====
	local jarNote = overNote("JarNote")
	local jarPaper = notePaper(jarNote, 376, 270, 1296, 690, function() jarNote.Visible = false end)
	P.strip(jarPaper, "Title", "tan", 250, 44, 670, 118)
	P.say(jarPaper.Title, "Words", "Are you sure?", 20, 0, 400, 74, 46, true)
	for i, line in { "The jar always costs " .. Prices.robux("paper_jar", PRICE.paper_jar) .. " Robux, and it keeps", "filling up to " .. commas(JAR.cap_paper) .. " Paper." } do -- (Alan 2026-11-12: no more than that)
		P.say(jarPaper, "Line" .. i, line, 60, 92 + i * 54, 860, 146 + i * 54, 36)
	end
	for i, each in { { "Break it now", "green", 90 }, { "Keep filling", "cream2", 490 } } do
		local button = P.button(jarPaper, each[2], each[2], each[3], 284, each[3] + 340, 368, function()
			jarNote.Visible = false
			if i == 1 then api.buy("paper_jar") end
		end)
		P.say(button, "Words", each[1], 14, 0, 326, 84, 42, true)
	end

	-- ===== Card pieces =====
	local showConfirm -- (the gift note, below)
	-- A card's gift button (Paper packs and timed boosts only: docs/decisions/2026-11-13-gift-a-friend.md). While gifting
	-- to a friend picked from the top, they pulse and go straight to "A gift for Sam".
	local function gift(parent, x0, y0, x1, y1, key)
		local button = P.button(parent, "Gift", "mythical", x0, y0, x1, y1, function()
			if giftFor then showConfirm(giftFor, key) else openPicker(key) end
		end)
		local w, h = x1 - x0, y1 - y0
		P.fit(P.pic(button, "Icon", Art.giftWhite, w * 0.2, h * 0.16, w * 0.8, h * 0.84))
		if giftFor then move(button, "pulse") end
	end
	-- ===== Gift a friend (docs/decisions/2026-11-13-gift-a-friend.md, docs/plan/GIFT-PLAN.md) =====
	-- Your Roblox friends (the ones in this server first), ten to a page; tap one and the server checks they can get it
	-- (played before, under 10 gifts waiting, not already 2x forever), then "A gift for Sam" with the price. From the top's
	-- button no item is picked yet: the shop stays "gifting to Sam" until a card's gift button. Looks like the shop since
	-- 2026-12-19 (Alan: the yellow note "looks really horrible").
	local me = game.Players.LocalPlayer
	local giftNote = overNote("GiftNote")
	local NOTE_W, NOTE_H = 1240, 846
	local giftPaper = notePaper(giftNote, 216, 48, 216 + NOTE_W, 48 + NOTE_H, function() giftNote.Visible = false end)
	local function giftTitle(text)
		for _, name in { "Title", "TitleShadow" } do if giftPaper:FindFirstChild(name) then giftPaper[name]:Destroy() end end
		local strip = P.strip(giftPaper, "Title", "rare", 54, 36, 534, 118, -1)
		P.fit(P.pic(strip, "Icon", Art.giftWhite, 22, 12, 80, 70))
		local words = P.say(strip, "Words", text, 92, 0, 462, 82, 48, true) -- (only a very long name gets smaller)
		words.TextColor3 = WHITE
		PaperUI.blackOutline(words)
	end
	local function layer(name)
		local frame = Instance.new("Frame")
		frame.Name, frame.BackgroundTransparency, frame.Size, frame.Parent = name, 1, UDim2.fromScale(1, 1), giftPaper
		return frame
	end
	local picker, confirm = layer("Picker"), layer("Confirm")
	-- Search (Alan 2026-11-13): type part of a friend's name.
	P.strip(picker, "SearchPaper", "paper", 566, 42, 1096, 112)
	local search = Instance.new("TextBox")
	search.Name, search.BackgroundTransparency, search.ClearTextOnFocus, search.Text = "Search", 1, false, ""
	search.PlaceholderText, search.PlaceholderColor3 = "Search for a friend", Color3.fromRGB(110, 92, 74)
	search.FontFace, search.TextSize, search.TextColor3 = PaperUI.font, math.round(32 * K * TEXT), INK
	search.Position, search.Size, search.Parent = UDim2.fromOffset(24 * K, 4 * K), UDim2.fromOffset(482 * K, 62 * K), picker.SearchPaper
	local giftLine = P.say(picker, "Line", "", 60, 126, 1180, 178, 34)
	local grid = layer("Friends")
	grid.Parent = picker

	local REASON = { not_played = "%s hasn't played yet. Invite them first!", full = "%s has 10 gifts waiting! Try again after they play.",
		not_friend = "You can only send gifts to friends.", self = "You can't send a gift to yourself." }
	local SHORT = { not_played = "Not played", full = "10 waiting", not_friend = "Not a friend", self = "You" }
	local function reason(check, f) return string.format(REASON[check.status] or "Gifts are busy. Try again shortly.", f.name) end
	local checks, tiles = {}, {} -- friend id -> the server's last answer; friend id -> their card's pieces
	local friends, fetchedAt, asking, giftItem = nil, -math.huge, nil, nil
	local everyone, pickWords, turned = {}, "", 1 -- the friends found (before the search), the line's words above them, the page

	-- A friend's head on a bit of the shop's crayon sky, their name on a strip over its cut-off bottom.
	local function friendCard(parent, f, i, x0, y0, callback)
		local card = P.card(parent, "Friend" .. i, i % 2 + 1, x0, y0, x0 + 212, y0 + 262, callback)
		local sky = P.pic(card, "Sky", Assets.shopdeals.sky, -8, 4, 220, 218) -- (all of it: its edges are loose crayon strokes)
		local head = fit(pic(card, "Face", ShopScreen.headshot(f.id), 20, 24, 192, 196))
		Instance.new("UICorner", head).CornerRadius = UDim.new(0.3, 0) -- (Roblox cuts shoulders straight)
		P.strip(card, "NamePaper", "cream", 10, 192, 202, 244)
		P.say(card.NamePaper, "Name", f.name, 12, 0, 180, 52, 29, true)
		return { card = card, sky = sky, head = head }
	end
	-- A friend who can't get a gift: greyed, with a short why on a grey strip.
	local function mark(id)
		local tile, check = tiles[id], checks[id]
		if not tile or not tile.card.Parent or tile.card:FindFirstChild("Why") or not check or not SHORT[check.status] then return end
		tile.sky.ImageColor3, tile.head.ImageTransparency = Color3.fromRGB(190, 190, 190), 0.45
		P.strip(tile.card, "Why", "common", 22, 132, 190, 182, -3)
		P.say(tile.card.Why, "Words", SHORT[check.status], 8, 0, 160, 50, 27, true)
	end
	local ROOM = 10
	local pages, showing = 1, {} -- how many pages, and whose
	local function drawFriends(found)
		showing = found
		for _, child in grid:GetChildren() do child:Destroy() end
		table.clear(tiles)
		pages = math.max(1, math.ceil(#found / ROOM))
		turned = math.clamp(turned, 1, pages)
		for i = 1, math.min(ROOM, #found - (turned - 1) * ROOM) do
			local f = found[(turned - 1) * ROOM + i]
			tiles[f.id] = friendCard(grid, f, i, 60 + (i - 1) % 5 * 227, 190 + (i - 1) // 5 * 278, function()
				local check = checks[f.id]
				if check and check.status == "ok" and os.clock() - check.at < 90 then -- (the server keeps its answer for 120 s)
					if giftItem then showConfirm(f, giftItem) else startGifting(f) end
					return
				end
				if check and SHORT[check.status] and os.clock() - check.at < 60 then giftLine.Text = reason(check, f); return end
				asking = f
				giftLine.Text = "Checking " .. f.name .. "..."
				api.action:FireServer("giftCheck", f.id)
				task.delay(8, function() if asking == f then asking = nil; giftLine.Text = "Gifts are busy. Try again shortly." end end)
			end)
			mark(f.id)
		end
		if pages > 1 then
			for _, way in { { "Back", -1, 330 }, { "More", 1, 730 } } do
				local to = turned + way[2]
				if to < 1 or to > pages then continue end
				local button = P.button(grid, way[1], "tan", way[3], 752, way[3] + 180, 818, function() turned = to; drawFriends(found) end)
				P.say(button, "Words", way[1], 10, 0, 170, 66, 38, true)
			end
			P.say(grid, "Pages", turned .. " of " .. pages, 530, 752, 710, 818, 34)
		end
	end
	require(script.Parent.PageTurn).on(grid, function() return pages end, function(by) turned += by; drawFriends(showing) end)
	-- Your Roblox friends, from Roblox (kept a minute). Studio: workspace DevGiftSelf puts you first, to test alone.
	local function fetchFriends(done)
		if friends and os.clock() - fetchedAt < 60 then done(friends, true); return end
		task.spawn(function()
			local found = {}
			local ok = pcall(function()
				local pages = game.Players:GetFriendsAsync(me.UserId)
				while true do
					for _, f in pages:GetCurrentPage() do
						if f.Username == "Account Deleted" or f.DisplayName == "Account Deleted" then continue end -- (Roblox lists them; they can't play)
						table.insert(found, { id = f.Id, name = f.DisplayName ~= "" and f.DisplayName or f.Username, user = f.Username, here = game.Players:GetPlayerByUserId(f.Id) ~= nil })
					end
					if pages.IsFinished then break end
					pages:AdvanceToNextPageAsync()
				end
			end)
			table.sort(found, function(a, b) if a.here ~= b.here then return a.here end; return a.name:lower() < b.name:lower() end)
			if RunService:IsStudio() and workspace:GetAttribute("DevGiftSelf") then table.insert(found, 1, { id = me.UserId, name = me.DisplayName, user = me.Name, here = true }) end
			if ok then friends, fetchedAt = found, os.clock() end
			done(found, ok)
		end)
	end
	-- The friends whose name or username has the search words in it.
	local function matching()
		local words = search.Text:lower()
		if words == "" then return everyone end
		local hits = {}
		for _, f in everyone do
			if f.name:lower():find(words, 1, true) or (f.user or ""):lower():find(words, 1, true) then table.insert(hits, f) end
		end
		return hits
	end
	search:GetPropertyChangedSignal("Text"):Connect(function()
		if not picker.Visible or #everyone == 0 then return end
		local hits = matching()
		turned = 1
		drawFriends(hits)
		giftLine.Text = #hits > 0 and pickWords or "No friend called \"" .. search.Text .. "\""
	end)
	openPicker = function(key)
		giftItem = key
		search.Text, everyone, turned = "", {}, 1
		drawFriends({})
		giftNote.Visible, confirm.Visible, picker.Visible = true, false, true
		giftTitle("Gift a friend")
		local what = key and select(2, ShopScreen.itemLook(key))
		giftLine.Text = "Finding your friends..."
		fetchFriends(function(found, ok)
			if not giftNote.Visible or confirm.Visible then return end
			everyone = found
			pickWords = what and "Who gets " .. what .. "?" or "Pick a friend"
			local hits = matching()
			drawFriends(hits)
			giftLine.Text = #found == 0 and (ok and "Add friends on Roblox, then come back!" or "Couldn't find your friends. Try again shortly.")
				or #hits == 0 and "No friend called \"" .. search.Text .. "\"" or pickWords
		end)
	end
	-- Read order as on Featured: the gift large on the sky, who gets it, then the green button.
	showConfirm = function(f, key)
		giftItem = key
		giftNote.Visible, picker.Visible, confirm.Visible = true, false, true
		for _, child in confirm:GetChildren() do child:Destroy() end
		giftTitle("A gift for " .. f.name)
		local check = checks[f.id] or {}
		local icon, words = ShopScreen.itemLook(key)
		P.pic(confirm, "Sky", Assets.shopdeals.sky, 40, 146, 770, 720)
		move(fit(pic(confirm, "Icon", icon, 210, 190, 600, 560)), "bob", 0)
		P.strip(confirm, "Amount", "cream", 190, 590, 620, 668)
		P.say(confirm.Amount, "Words", words, 16, 0, 414, 78, 42, true)
		friendCard(confirm, f, 1, 884, 150)
		local xp = key:match("^xp_") ~= nil
		local line = "They get it next time they play."
		if (xp and check.ownsXP) or (key:match("^paper_boost") and check.ownsPaper) then
			line = f.name .. " already has 2x " .. (xp and "XP" or "Paper") .. " forever."
		else
			local price = Prices.robux("gift_" .. key, PRICE[key])
			local button = P.button(confirm, "Buy", "green", 800, 452, 1180, 568, function()
				giftNote.Visible = false
				api.action:FireServer("buyGift", { friend = f.id, key = key })
				if giftFor then endGifting() end
			end)
			P.row(button, "Cost", 0, 2, 380, 116, { { picture = P.ROBUX, w = 72 }, { commas(price), 68, name = "Price" } }, nil, 18)
		end
		P.say(confirm, "Line", line, 780, 580, 1200, 632, 32)
		local back = P.button(confirm, "Back", "red", 890, 690, 1090, 762, function() openPicker(key) end)
		P.say(back, "Words", "Back", 10, 0, 190, 72, 40, true)
	end
	me:GetAttributeChangedSignal("GiftCheck"):Connect(function()
		local ok, check = pcall(function() return game:GetService("HttpService"):JSONDecode(me:GetAttribute("GiftCheck") or "") end)
		if not ok or type(check) ~= "table" or type(check.id) ~= "number" then return end
		check.at = os.clock(); checks[check.id] = check
		mark(check.id)
		local f = asking
		if not f or f.id ~= check.id then return end
		asking = nil
		if check.status ~= "ok" then giftLine.Text = reason(check, f)
		elseif giftItem then showConfirm(f, giftItem)
		else startGifting(f) end
	end)

	-- ===== Sections (each draws from its top y in scroll pixels and returns the next top) =====
	local shown, lastProfile

	-- ===== What the pages draw from =====
	local shown, lastProfile
	local chestState, chestUi = {}, Widgets.new()
	local chestCtx = {ui = chestUi, side = board, api = api, state = chestState}
	chestCtx.render = function()
		chestCtx.profile = lastProfile
		chestUi.begin()
		if lastProfile then
			Chests.receive(chestCtx)
			if chestState.chestPanel then Chests.draw(chestCtx) end
		end
		chestUi.finish()
	end
	local function selectChest(chest, where)
		if lastProfile then Chests.show(chestCtx, nil, chest.family, chest.id, where) end
	end

	local state = { page = PREVIEW and "Featured" or "Chests", family = "skin" } -- page; big: what is seen large (a look, or STARTER); order: the week's looks, yours last, as they were when the shop opened
	local page, draw, open
	local ticking = {} -- words that count a time down: { label, text() }

	-- The planes: the player's own, wearing the skin or pulling the trail, each in a small world of its own.
	local views, waiting = {}, {}
	local function loadout()
		local builds = lastProfile and lastProfile.presets
		local n = builds and math.clamp(me:GetAttribute("SelectedPreset") or 1, 1, #builds)
		return builds and builds[n].loadout, n
	end
	-- The camera where everything in `points` just fits the picture, in its middle
	local function aim(one)
		local camera, turn = one.camera, CFrame.Angles(0, math.rad(one.yaw), 0) * CFrame.Angles(math.rad(one.pitch), 0, 0)
		local slope, aspect = math.tan(math.rad(camera.FieldOfView / 2)), one.view.Size.X.Offset / one.view.Size.Y.Offset
		one.at, one.far = one.points[1], 10
		for _ = 1, 5 do
			local orbit, far = CFrame.new(one.at) * turn, 0
			for _, point in one.points do
				local q = orbit:PointToObjectSpace(point)
				far = math.max(far, q.Z + math.max(math.abs(q.X) / aspect, math.abs(q.Y)) / slope / one.fill)
			end
			local x0, x1, y0, y1 = math.huge, -math.huge, math.huge, -math.huge
			for _, point in one.points do
				local q = orbit:PointToObjectSpace(point)
				local x, y = q.X / (far - q.Z), q.Y / (far - q.Z)
				x0, x1, y0, y1 = math.min(x0, x), math.max(x1, x), math.min(y0, y), math.max(y1, y)
			end
			one.at += turn * Vector3.new((x0 + x1) / 2 * far, (y0 + y1) / 2 * far, 0)
			one.far = far
		end
	end
	local function look(one, sway)
		one.camera.CFrame = CFrame.new(one.at) * CFrame.Angles(0, math.rad(one.yaw + sway), 0) * CFrame.Angles(math.rad(one.pitch), 0, 0) * CFrame.new(0, 0, one.far)
	end
	local function corners(points, at, half)
		for x = -1, 1, 2 do for y = -1, 1, 2 do for z = -1, 1, 2 do table.insert(points, at * Vector3.new(x * half.X, y * half.Y, z * half.Z)) end end end
	end
	-- A wide piece of a plane is a triangle in its box: its nose, its wing tips at the back and its fin.
	local function plan(points, at, half)
		for _, p in { Vector3.new(0, 0, -1), Vector3.new(1, 0, 1), Vector3.new(-1, 0, 1), Vector3.new(0, 1, 1), Vector3.new(0, -1, 0.3) } do table.insert(points, at * (p * half)) end
	end
	local function build(one)
		local item, view = one.item, one.view
		local plane, n = loadout()
		if not plane then return end
		local world, model = Instance.new("WorldModel"), Instance.new("Model")
		world.Parent, model.Parent = view, world
		if not Aircraft.build(model, plane, Catalog, true) then return end
		local worn = item.kind == "skin" and item.id or (Looks.worn(lastProfile.looks, "loadout" .. n))
		PlaneLooks.fold(model, plane)
		PlaneLooks.dressPreview(model, worn ~= "" and worn or nil)
		if not view.Parent or not model:FindFirstChild("Appearance") then return end
		local camera = Instance.new("Camera")
		camera.FieldOfView, camera.Parent, view.CurrentCamera, one.camera = 30, view, camera, camera
		one.points = {}
		local _, whole = model:GetBoundingBox()
		for _, part in model.Appearance:GetDescendants() do
			if part:IsA("BasePart") and part.Transparency < 1 and part.LocalTransparencyModifier < 1 and not part:GetAttribute("SkinHidden") then
				(part.Size.X > whole.X * 0.6 and plan or corners)(one.points, part.CFrame, part.Size / 2)
			end
		end
		if #one.points == 0 then return end
		local trail = item.kind == "trail" and item.id or one.large and item.trail or nil
		if trail then
			one.effect = HangarTrailPreview.new(world, model, trail)
			if one.effect and item.kind == "trail" then -- two seconds of it at once, then the camera goes as near as what is really there allows: some trails are short
				aim(one)
				look(one, 0)
				for _ = 1, 30 do one.effect:step(1 / 15, camera) end
				corners(one.points, CFrame.new(one.effect.tail + Vector3.new(0, 0, one.effect.length * 0.75)), Vector3.one) -- (soft smoke is drawn flat, not as parts: most of the trail's length always shows)
				for _, piece in one.effect.folder:GetDescendants() do
					if piece:IsA("BasePart") and piece.Transparency < 0.8 and piece.Size.Magnitude < one.effect.length and (piece.Position - one.effect.tail).Magnitude < one.effect.length * 1.4 then corners(one.points, piece.CFrame, piece.Size * 0.45) end
				end
			end
		end
		aim(one)
		look(one, 0)
		one.ready = true
	end
	-- large: the one on the sky, which turns slowly by itself and has its trail behind it
	local function plane(parent, item, x0, y0, x1, y1, large)
		local pose = item.kind == "trail" and TRAIL_POSE or SKIN_POSE
		local view = Instance.new("ViewportFrame")
		view.Name, view.BackgroundTransparency, view.ZIndex = "Plane", 1, 2
		view.Position, view.Size = UDim2.fromOffset(x0 * K, y0 * K), UDim2.fromOffset((x1 - x0) * K, (y1 - y0) * K)
		view.Ambient, view.LightColor, view.LightDirection = Color3.fromRGB(150, 150, 158), Color3.fromRGB(255, 250, 235), Vector3.new(0.35, -1, 0.55)
		view.Parent = parent
		if item.kind == "skin" then
			local w, h = x1 - x0, y1 - y0
			local under = P.pic(parent, "PlaneShadow", "soft", x0 + w * 0.08, y0 + h * 0.66, x0 + w * 0.98, y0 + h * 1.02)
			under.ImageColor3, under.ImageTransparency, under.ZIndex = Color3.fromRGB(45, 30, 25), 0.68, 1
		end
		local one = { view = view, item = item, yaw = pose[1], pitch = pose[2], large = large, fill = large and 0.84 or 0.95, swing = 0, clock = 0 }
		table.insert(views, one)
		table.insert(waiting, one)
		return one
	end
	local function putAway()
		for _, one in views do if one.effect then one.effect:destroy() end end
		table.clear(views); table.clear(waiting); table.clear(moving); table.clear(ticking)
	end

	-- ===== The paper, its tabs and the page on it. A phone has its tabs down the left side: along the top they were too
	-- small to tap (Alan's yes, 2026-12-19). Everything on the paper is in the approved pictures' pixels. =====
	local hold, tabs, home -- the paper with the tabs; tab name -> its strip; where the page sits { x, y, scale }
	local phone = false
	local function wallet(parent, x0, y0, x1, y1)
		P.strip(parent, "Wallet", "paper", x0, y0, x1, y1)
		P.row(parent.Wallet, "Have", 14, 0, x1 - x0 - 14, y1 - y0, { { picture = Art.iconPaperSmall, w = 58, h = 46 }, { commas(me:GetAttribute("Paper") or 0), 36, name = "Amount" } })
		local amount = parent.Wallet.Have.Amount
		table.insert(ticking, { amount, function() return commas(me:GetAttribute("Paper") or 0) end })
	end
	local function giftFriend(parent, x0, y0, x1, y1)
		local button = P.button(parent, "GiftFriend", "rare", x0, y0, x1, y1, function()
			if giftFor then endGifting() else openPicker(nil) end
		end)
		P.fit(P.pic(button, "Icon", Art.giftWhite, 12, 12, 62, y1 - y0 - 12))
		local words = P.say(button, "Words", giftFor and "For " .. giftFor.name or "Gift", 64, 0, x1 - x0 - 12, y1 - y0, 32, true)
		words.TextColor3 = WHITE
		PaperUI.blackOutline(words)
	end
	local TABS = PREVIEW and { { "Featured", 164 }, { "Deals", 118 }, { "Chests", 134 }, { "Parts", 114 }, { "Boosts", 134 }, { "Paper", 118 }, { "Codes", 116 } } or { { "Chests", 150 } }
	local function setUp(isPhone)
		phone = isPhone
		if hold then hold:Destroy() end
		local scale, room = sheet.UIScale.Scale, playerGui.SafeArea.AbsoluteSize
		-- wide: what is clear of the notch. more: how much further the paper itself reaches at each side.
		local wide = phone and scale > 0 and math.clamp(room.X / scale / K, 1672, 2080) or 1672
		local more = phone and scale > 0 and math.max(0, (cover.AbsoluteSize.X / scale / K - wide) / 2) or 0
		hold = Instance.new("Frame")
		hold.Name, hold.BackgroundTransparency, hold.AnchorPoint = "Hold", 1, Vector2.new(0.5, 0)
		hold.Position, hold.Size, hold.Parent = UDim2.fromScale(0.5, 0), UDim2.fromOffset(wide * K, PaperUI.H), sheet
		local foot = phone and 966 or 914 -- (a phone's paper reaches down to the frame: its page starts lower)
		P.sheet(hold, 36 - more, 38, wide + more - 28, foot + 4, Color3.fromRGB(30, 15, 5), 0.6)
		P.sheet(hold, 30 - more, 30, wide + more - 30, foot)
		tabs = {}
		local function leave() if state.from then open(state.from) else api.back() end end -- (from one thing seen large: back to the page it was on)
		local function tab(name, x0, y0, x1, y1)
			local strip = P.button(hold, "Tab" .. name, "paper", x0, y0, x1, y1, function()
				if state.page ~= name or state.big then Audio.opened("paper"); open(name) end
			end)
			P.say(strip, "Words", name, 6, 0, x1 - x0 - 6, y1 - y0, phone and 42 or 34, true)
			tabs[name] = strip
		end
		if phone then
			-- The strips start under Roblox's own buttons (menu, chat, mic): Back was drawn behind them, so on a phone
			-- nobody could leave the shop (2026-12-19).
			local bar = GuiService.TopbarInset.Max.Y - GuiService:GetGuiInset().Y - sheet.AbsolutePosition.Y
			local top = scale > 0 and math.clamp(bar / scale / K + 8, 54, 200) or 54
			local low = 936 -- the page's bottom: inside the part of the screen a phone keeps clear
			local pitch = (low - top) / (#TABS + 1)
			local tall = math.min(pitch - 12, 112)
			local edge = math.max(10, 50 - more)
			-- The page starts there too: its top row (Skin chests, the headings) lay under the same buttons. Room left
			-- over at the sides is shared out.
			local fits = math.min((wide - 2 * edge - 222) / 1572, (low - top) / 784)
			edge += (wide - 2 * edge - 222 - 1572 * fits) / 2
			P.button(hold, "Back", "red", edge, top, edge + 206, top + tall, leave, -1)
			P.say(hold.Back, "Words", "Back", 0, 0, 206, tall, 46, true)
			for i, each in TABS do tab(each[1], edge, top + i * pitch, edge + 206, top + i * pitch + tall) end
			home = { edge + 222 - 50 * fits, top + (low - top - 784 * fits) / 2 - 126 * fits, fits }
		else
			P.button(hold, "Back", "red", 54, 50, 222, 124, leave, -1)
			P.say(hold.Back, "Words", "Back", 0, 0, 168, 74, 42, true)
			local x = 236
			for _, each in TABS do tab(each[1], x, 52, x + each[2], 122); x += each[2] + 10 end
			home = { 20.9, 14.5, 0.975 }
		end
		if lastProfile and cover.Visible then draw() end
	end

	-- ===== The pages (50 to 1622 across, 126 to 906 down) =====
	local function heading(name, text, y, x1)
		P.strip(page, name, "tan", 50, y, x1, y + 62)
		P.say(page[name], "Words", text, 24, 0, x1 - 74, 62, 42, true)
	end
	local function aside(x0, y, text) -- text: words, or a function for words that count down
		P.strip(page, "Aside" .. y, "cream3", x0, y, 1622, y + 58)
		local label = P.say(page["Aside" .. y], "Words", type(text) == "function" and text() or text, 20, 0, 1602 - x0, 58, 31, true)
		if type(text) == "function" then table.insert(ticking, { label, text }) end
	end
	local function left(seconds)
		if seconds >= 86400 then return string.format("%dd %dh", seconds // 86400, seconds % 86400 // 3600) end
		return string.format("%dh %02dm", seconds // 3600, seconds % 3600 // 60)
	end
	local function newDeals() return (select(2, Deals.now()) and "New deals in " or "New looks in ") .. left(Deals.left()) end
	local function owned(item) return lastProfile ~= nil and Looks.owns(lastProfile, item.id) end
	local function starterOn()
		local ends = me:GetAttribute("StarterPackEnds")
		return PREVIEW and (ends == nil or ends > now()) and Chests.purchaseLabel(lastProfile, "starter_pack", Prices.robux("starter_pack", STARTER.price)) ~= nil
	end
	local function bob(piece) return move(piece, "bob", #moving * 1.3) end
	local function icon(parent, name, id, x0, y0, x1, y1) return bob(P.fit(P.pic(parent, name, id, x0, y0, x1, y1))) end
	local function chestIcon(parent, chest, x0, y0, x1, y1)
		local picture = P.fit(P.pic(parent, "ChestPicture", Assets.hangarShelf.chestAtlas, x0, y0, x1, y1))
		ChestOpening.picture(picture, chest)
		return picture
	end
	-- The green button: the Robux symbol and the price (usual: crossed out before it, a real one only), or a word.
	local function pay(parent, x0, y0, x1, y1, price, size, callback, usual, word)
		local button = P.button(parent, "Buy", "green", x0, y0, x1, y1, callback)
		local row = word and { { word, size } } or { { picture = P.ROBUX, w = size * 1.05 } }
		if usual and usual > price then table.insert(row, { commas(usual), size * 0.62, name = "Usual", cross = 1 }) end
		if not word then table.insert(row, { commas(price), size, name = "Price" }) end
		P.row(button, "Cost", 0, 2, x1 - x0, y1 - y0, row, nil, size * 0.26)
		return button
	end
	local function paperPay(parent, name, x0, y0, x1, y1, amount, size, callback)
		local button = P.button(parent, name, "cream2", x0, y0, x1, y1, callback)
		P.row(button, "Cost", 0, 2, x1 - x0, y1 - y0, { { picture = Art.iconPaperSmall, w = size * 1.35, h = size * 1.1 }, { commas(amount), size, name = "Amount" } }, nil, 7)
	end
	local function sticker(card, text, kind, x0, y0, x1, y1, rot)
		local paper = P.strip(card, "Sticker", kind, x0, y0, x1, y1, rot or -4)
		paper.ZIndex, card.StickerShadow.ZIndex = 3, 3
		P.say(paper, "Words", text, 8, 0, x1 - x0 - 8, y1 - y0, 27, true).ZIndex = 3
	end
	-- The week's looks, the dearest first; what you have goes to the end. Settled when the shop opens: nothing jumps away
	-- under the mouse when you buy it.
	local function looks()
		local week = Deals.now()
		if state.week ~= week.week or state.told ~= Root:GetAttribute("WeeklyDeals") or not state.order then
			state.week, state.told, state.order = week.week, Root:GetAttribute("WeeklyDeals"), Deals.shown(function(id) return owned({ id = id }) end)
		end
		return state.order
	end
	local function anyDeal()
		for _, item in looks() do if Deals.on(item.id) then return true end end
		return false
	end
	local function seeBig(item, from)
		Audio.opened("paper")
		state.big, state.from = item, from
		if not item.starter then Report.looking(item.id); Report.offer("deals", "opened") end
		draw()
	end
	local function kindOf(item) return item.trail and "Skin and trail" or item.kind == "skin" and "Skin" or "Trail" end

	-- A part's still 3D picture, bobbing (as the starter pack's wings).
	local function partView(parent, item, x0, y0, x1, y1)
		return bob(still(parent, item, x0 * K, y0 * K, (x1 - x0) * K, (y1 - y0) * K, item.pose, 0.9))
	end
	-- Paper buy (at your level) or Unlock now for Robux, the Hangar's two ways (Paper short: the shop's note says how much).
	local spentAt = -9 -- (the next part's price comes up where this one's was: a double click must not buy that too)
	local function buyPaper(part)
		local short = part.paper_price - (me:GetAttribute("Paper") or 0)
		if os.clock() - spentAt < 1.5 then return end
		if short > 0 then preview(string.format("%s costs %s Paper. You need %s more.", part.name, commas(part.paper_price), commas(short)))
		else spentAt = os.clock(); api.action:FireServer("purchasePart", part.id) end
	end
	local function unlockNow(part)
		require(script.Parent.PartBuyNote).show(part, function() api.action:FireServer("buyProduct", "part_" .. part.id) end)
	end
	-- The parts you don't have yet (not the free ones or presets), lowest level first.
	local function lockedParts()
		local list, have = {}, lastProfile and lastProfile.ownership or {}
		for _, item in Unlock.items(0, 999) do
			if not item.free and not have[item.part.id] then table.insert(list, item) end
		end
		return list
	end
	-- Your next part (docs/plan/SHOP-MONEY-PLAN.md F): the part that last folded you (the fold screen's goal), else the
	-- part you're closest to buying, else the next level's part.
	local function nextPart()
		local level = me:GetAttribute("Level") or 1
		local locked, pick = lockedParts(), nil
		for _, item in locked do
			if item.part.id == me:GetAttribute("FoldGoal") then return item end
			if item.part.min_level <= level and (not pick or item.part.paper_price < pick.part.paper_price) then pick = item end
		end
		return pick or locked[1]
	end
	local function partLine(part)
		local level, gap = me:GetAttribute("Level") or 1, part.paper_price - (me:GetAttribute("Paper") or 0)
		return level < part.min_level and "Unlocks at level " .. part.min_level
			or gap > 0 and commas(gap) .. " more Paper" or "You have the Paper!"
	end

	-- The pack holds a chest: its prizes and their chances are one press away wherever the pack is sold (Roblox's rule).
	local function chances(parent, x0, y0, x1, y1, size)
		local button = P.button(parent, "ChestOdds", "cream2", x0, y0, x1, y1, function() selectChest(Looks.chest("paper"), "odds") end)
		P.say(button, "Words", "Prizes & odds", 12, 0, x1 - x0 - 12, y1 - y0, size, true)
	end
	local function starterPage()
		chances(page, 810, 595, 1090, 644, 28)
		icon(page, "Bag", Art.iconGiftBag, 130, 190, 500, 590).ZIndex = 2
		for i, item in STARTER.items do
			local x, y = 520 + (i - 1) % 2 * 290, 180 + (i - 1) // 2 * 215
			local words = item.label
			if item.token then bob((Unlock.view(page, { kind = "token" }, (x + 70) * K, y * K, 140 * K, 138 * K))).ZIndex = 2
			elseif item.chest then bob(chestIcon(page, Looks.chest(item.chest), x + 50, y, x + 230, y + 138)).ZIndex = 2
			else icon(page, "Icon" .. i, Art[item.icon], x + 50, y, x + 230, y + 138).ZIndex = 2 end
			P.strip(page, "Label" .. i, "cream", x, y + 142, x + 280, y + 196)
			P.say(page["Label" .. i], "Words", (string.gsub(words, "\n", " ")), 12, 0, 268, 54, 30, true)
		end
	end
	-- The green price buys at once wherever it stands: on the big offer and on every small card (Alan 2026-12-20).
	local function buyLook(item) return function() api.buy(Deals.buyKey(item.id)) end end
	-- The starter pack at once too, no chest page between (Alan 2026-12-20: "it should just buy the starter pack"); its
	-- chest opens by itself when it comes (self.update).
	local packChests -- how many bought Paper chests you had as you pressed
	local function buyStarter()
		local chests = lastProfile and lastProfile.chests
		packChests = chests and chests.paidStock and chests.paidStock.paper or 0
		api.buy("starter_pack")
	end
	-- One thing seen large on the drawn sky, with its tier, what it is and its price: Featured's top, and Deals' pop-up.
	-- Returns its plane.
	local function large(page, item)
		local shownPlane
		P.pic(page, "Sky", Assets.shopdeals.sky, 70, 132, 1136, 640)
		if item.starter then starterPage() else
			shownPlane = plane(page, item, 70, 134, 1150, 640, true)
			-- A long trail runs off the drawing: the paper comes over its end bit by bit, so it has no straight edge.
			for _, side in { { 1040, 1152, 0 }, { 64, 130, 180 } } do
				local over = P.pic(page, "Soft", Assets.shopdeals.sheet[1], side[1], 130, side[2], 642)
				over.ImageRectOffset, over.ImageRectSize = Vector2.new(560, 100), Vector2.new(side[2] - side[1], 420)
				over.ZIndex = 2
				local fade = Instance.new("UIGradient")
				fade.Transparency, fade.Rotation, fade.Parent = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.6, 0), NumberSequenceKeypoint.new(1, 0) }), side[3], over
			end
		end
		-- what it is, and what it costs
		if item.starter then
			P.strip(page, "TierTag", "yellow", 1172, 170, 1430, 234, -2)
			P.say(page.TierTag, "Words", "For new players", 14, 0, 244, 64, 32, true)
		else
			P.strip(page, "TierTag", item.tier, 1172, 170, 1410, 234, -2)
			P.say(page.TierTag, "Words", TIER[item.tier], 14, 0, 224, 64, 38, true)
		end
		P.say(page, "Name", item.name, 1166, 248, 1626, 350, 76, true, Enum.TextXAlignment.Left)
		P.say(page, "Kind", item.starter and "One time only" or kindOf(item), 1172, 352, 1622, 402, 34, false, Enum.TextXAlignment.Left)
		local function under(text)
			local label = P.say(page, "Until", text(), 1150, 568, 1622, 618, 31)
			table.insert(ticking, { label, text })
		end
		if item.starter then
			-- The crossed-out price is only ever the real one (docs/decisions/2026-11-25-real-prices-only.md): what its
			-- pieces cost bought one by one at today's prices.
			local real = Prices.robux("upgrade_token") + Prices.robux("paper_pack_1500", PRICE.paper_pack_1500)
				+ Prices.robux("xp_boost_60m", PRICE.xp_boost_60m) + Prices.robux("chest_paper", Looks.chest("paper").robux)
			pay(page, 1150, 424, 1622, 560, Prices.robux("starter_pack", STARTER.price), 78, buyStarter, real)
			-- The real timer: from the first time the player came in, saved (StarterPackEnds).
			local ends = me:GetAttribute("StarterPackEnds") or now() + STARTER.seconds
			under(function() return "Offer ends in " .. left(math.max(0, ends - now())) end)
		elseif owned(item) then
			P.strip(page, "Yours", "cream", 1150, 434, 1622, 550)
			P.say(page.Yours, "Words", "You own it", 10, 0, 462, 116, 54, true)
			P.say(page, "Until", "Wear it in the hangar", 1150, 560, 1622, 610, 31)
		else
			local price, usual = Deals.price(item.id)
			pay(page, 1150, 424, 1622, 560, price, 78, buyLook(item), usual)
			if table.find(looks(), item) then under(newDeals) end
		end
		return shownPlane
	end
	local function featured()
		local list = looks()
		local item = state.big or list[1]
		large(page, item)
		-- Two more, and the starter pack while you can still get it, then your next part.
		local rest, third = {}, nil
		for _, other in list do if other ~= item and #rest < 2 then table.insert(rest, other) end end
		local part = nextPart()
		if starterOn() and not item.starter then third = STARTER elseif part then third = { next = part } elseif item.starter then third = list[3] end
		table.insert(rest, third)
		for i, other in rest do
			local x0, x1 = table.unpack(#rest == 3 and THREE[i] or ({ { 50, 827 }, { 845, 1622 } })[i])
			local w, one = x1 - x0, nil
			local card = P.card(page, other.starter and "StarterPack" or other.next and "NextPart" or "More" .. i, #rest == 3 and 3 or 4, x0, 650, x1, 878, function()
				if other.next then Audio.opened("paper"); open("Parts") else seeBig(other, state.from or "Featured") end
			end, function(on) if one then one.over = on end end)
			local half = w * 0.5
			if other.starter then
				icon(card, "Bag", Art.iconGiftBag, 24, 8, half - 24, 216)
				P.say(card, "Name", "Starter pack", half - 14, 22, w - 22, 78, 37, true)
				P.price(card, Prices.robux("starter_pack", STARTER.price), nil, half - 4, 84, w - 60, 144, 42, nil, buyStarter)
				chances(card, half - 2, 156, w - 30, 210, 28)
			elseif other.next then
				partView(card, other.next, 14, 20, half - 10, 206)
				P.say(card, "Tag", "Your next part", half - 10, 34, w - 22, 78, 28)
				P.say(card, "Name", other.next.part.name, half - 10, 76, w - 22, 132, 37, true)
				local goal = other.next.part
				if (me:GetAttribute("Level") or 1) >= goal.min_level and (me:GetAttribute("Paper") or 0) >= goal.paper_price then
					paperPay(card, "BuyPaper", half - 6, 136, w - 26, 200, goal.paper_price, 33, function() buyPaper(goal) end) -- (you have the Paper: bought from here)
				else P.say(card, "Line", partLine(goal), half - 10, 134, w - 22, 180, 28) end
			else
				one = plane(card, other, 10, 6, half + 4, 222)
				P.say(card, "Name", other.name, half + 4, 48, w - 24, 104, 37, true)
				if owned(other) then P.say(card, "Yours", "You own it", half + 4, 116, w - 24, 170, 32)
				else
					local price, usual = Deals.price(other.id)
					P.price(card, price, usual, half - 4, 118, w - 34, 172, 35, i, buyLook(other))
				end
			end
		end
	end

	-- A deal seen up close, over the Deals (Alan 2026-12-20: it used to turn the shop to Featured): the same drawn sky, tier,
	-- name and price, on a paper of its own.
	local peekNote, peekPaper, peekPlane = overNote("Peek"), nil, nil
	local function closePeek()
		state.peek, peekNote.Visible = nil, false
		Report.looking(nil)
		if peekPlane then
			if peekPlane.effect then peekPlane.effect:destroy(); peekPlane.effect = nil end
			for _, list in { views, waiting } do local at = table.find(list, peekPlane); if at then table.remove(list, at) end end
		end
		if peekPaper then peekPaper:Destroy() end
		peekPaper, peekPlane = nil, nil
	end
	local function drawPeek()
		if peekPaper then peekPaper:Destroy() end
		-- (64 to 1626 across and 130 to 637 down is what `large` draws; a phone's is as big as its screen lets it, under Roblox's buttons)
		local s, x0, y0 = phone and 0.94 or 0.845, phone and 62 or 136, phone and 182 or 215
		local w, h = 1562 * s + 80, 507 * s + 76
		peekPaper = P.note(peekNote, x0, y0, x0 + w, y0 + h, closePeek)
		local inner = Instance.new("Frame")
		inner.Name, inner.BackgroundTransparency, inner.Size = "Large", 1, UDim2.fromOffset(PaperUI.W, PaperUI.H)
		inner.Position, inner.Parent = UDim2.fromOffset((40 - 64 * s) * K, (36 - 130 * s) * K), peekPaper
		Instance.new("UIScale", inner).Scale = s
		peekPlane = large(inner, state.peek)
		peekNote.Visible = true
	end
	local function peek(item)
		Audio.opened("paper")
		state.peek = item
		Report.looking(item.id); Report.offer("deals", "opened")
		drawPeek()
	end
	local function dealsPage()
		heading("Title", "This week's deals", 134, 500)
		aside(1200, 136, newDeals)
		for i, item in looks() do
			local col, row = (i - 1) % 4, (i - 1) // 4
			local x0, y0 = 50 + col * 397.5, 210 + row * 318
			local one
			local card = P.card(page, "Deal_" .. item.id, i % 2 + 1, x0, y0, x0 + 380, y0 + 304, function() peek(item) end, function(on) if one then one.over = on end end)
			one = plane(card, item, item.kind == "trail" and 14 or 8, 10, 372, 224)
			if item.kind == "trail" then
				-- Smoke runs past its window: the card's own paper comes over the edge bit by bit, so it is never cut straight.
				for _, side in { { 12, 8, 76, 226, 0 }, { 12, 176, 372, 226, 270 } } do
					local over = P.pic(card, "Soft", Assets.shopdeals.cards, side[1], side[2], side[3], side[4])
					over.ImageRectOffset, over.ImageRectSize, over.ZIndex = Vector2.new(90, 60), Vector2.new(side[3] - side[1], side[4] - side[2]), 2
					local fade = Instance.new("UIGradient")
					fade.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.15, 0), NumberSequenceKeypoint.new(1, 1) })
					fade.Rotation, fade.Parent = side[5], over
				end
				P.strip(card, "Kind", "cream3", 14, 14, 112, 52, -2).ZIndex = 3
				P.say(card.Kind, "Words", "Trail", 6, 0, 92, 38, 25, true).ZIndex = 3
			end
			P.strip(card, "NamePaper", "cream", 12, 228, 186, 274)
			P.say(card.NamePaper, "Name", item.name, 8, 0, 166, 46, 27, true)
			if owned(item) then P.say(card, "Yours", "You own it", 190, 228, 366, 274, 28)
			else
				local price, usual = Deals.price(item.id)
				P.price(card, price, usual, 182, 228, 368, 274, 28, i, buyLook(item))
			end
			P.tierLine(card, item.tier, 18, 280, 362)
		end
		local way = P.button(page, "AllLooks", "tan", 520, 850, 1152, 906, function() api.hangar() end)
		P.say(way, "Words", "All skins and trails are in the hangar", 24, 0, 608, 56, 31, true)
	end

	-- Four chests at a time, skins or trails (Alan's yes, 2026-12-19).
	local function chestsPage()
		for i, each in { { "skin", "Skin chests", 50, 330 }, { "trail", "Trail chests", 342, 622 } } do
			local family, text, x0, x1 = table.unpack(each)
			local button = P.button(page, "Family" .. i, family == state.family and "yellow" or "tan", x0, 130, x1, 192, function()
				if state.family ~= family then Audio.opened("paper"); state.family = family; draw() end
			end)
			P.say(button, "Words", text, 14, 0, x1 - x0 - 14, 62, 38, true)
		end
		if phone then wallet(page, 1380, 128, 1622, 194) end
		local saved = lastProfile and lastProfile.chests
		local canPay, n = lastProfile and lastProfile.chestPaperAllowed == true, 0
		for _, chest in Looks.config().chests do
			if chest.family ~= state.family then continue end
			local x0, y0 = 50 + n % 2 * 795, 210 + n // 2 * 352
			local label = canPay and PREVIEW and Chests.purchaseLabel(lastProfile, "chest_" .. chest.id, chest.robux)
			-- Straight to this chest's prizes, chances and price, never the shelf with all of them (Alan 2026-12-20: "2 extra steps").
			local card = P.card(page, "Chest_" .. chest.id, n % 2 + 1, x0, y0, x0 + 777, y0 + 338, function() selectChest(chest, label and "robux" or "odds") end)
			chestIcon(card, chest, 18, 40, 298, 306)
			local pitch, worth
			if label then pitch, worth = Chests.pitch(chest, saved and saved.misses) end
			P.say(card, "Name", Chests.baseName(chest), 300, 48, 516, 108, 46, true)
			local stock = {}
			local earned, paid = saved and saved.stock[chest.base] or 0, saved and saved.paidStock and saved.paidStock[chest.id] or 0
			if earned > 0 then table.insert(stock, earned .. " earned") end
			if canPay and paid > 0 then table.insert(stock, paid .. " purchased") end
			P.say(card, "Stock", #stock > 0 and table.concat(stock, " / ") or "View chest", 300, 106, 516, 146, 29)
			if not ChanceBar.draw(PaperUI, card, "Chance", chest, saved and saved.misses, 312 * K, 158 * K, 436 * K, 58 * K) then -- (nothing to wait for: every one is the best it can be)
				P.strip(card, "Always", "legendary", 340, 160, 720, 216)
				P.say(card.Always, "Words", "Legendary every time", 14, 0, 366, 56, 32, true)
			end
			if canPay then
				paperPay(card, "BuyPaper", 310, 234, label and 540 or 748, 312, chest.cost, 38, function() selectChest(chest, "buy") end)
				if label then
					pay(card, 554, 234, 748, 312, Prices.robux("chest_" .. chest.id, chest.robux), 42, function() selectChest(chest, "robux") end)
				end
				if pitch then
					-- What it might give and what that is worth (Alan 2026-12-13): the red die-cut sticker on the card's corner,
					-- tilted and wobbling slowly, built from its paper layers, each with its own soft shadow.
					local tag = pic(card, "Badge", "", 514, 8, 770, 115, 6)
					tag.ZIndex = 3
					local function layer(name, id, lx0, ly0, lx1, ly1, dx, dy)
						local shade = pic(tag, name .. "Shadow", id, lx0 + dx, ly0 + dy, lx1 + dx, ly1 + dy)
						shade.ImageColor3, shade.ImageTransparency, shade.ZIndex = Color3.new(0, 0, 0), 0.75, 3
						pic(tag, name, id, lx0, ly0, lx1, ly1).ZIndex = 3
					end
					layer("Back", Art.chestBadgeBack, 0, 0, 256, 107, 4, 6)
					layer("Red", Art.chestBadgeRed, 18, 9, 238, 97.5, 2, 3)
					say(tag, "Words", pitch, 29, 18, 227, 57, 37, { color = WHITE, loud = true }).ZIndex = 3
					say(tag, "Worth", worth, 40, 55, 216, 88, 27, { color = WHITE, loud = true }).ZIndex = 3
					move(tag, "wobble", n)
				end
			else
				local earn = P.button(card, "HowToEarn", "cream2", 380, 234, 680, 312, function() selectChest(chest, "progress") end)
				P.say(earn, "Words", "How to earn", 12, 0, 288, 78, 36, true)
			end
			n += 1
		end
	end

	-- Your plane's four parts with what each is now and one press to upgrade it, then guns and boosters (the approved picture,
	-- .planning/upgrade-screens/2-shop.jpg; docs/plan/PART-UPGRADES-PLAN.md).
	local function tokens() return Upgrades.tokens(lastProfile, me:GetAttribute("Level") or 1) end
	local function payFor(part) return Upgrades.pay(lastProfile, me:GetAttribute("Level") or 1, me:GetAttribute("Paper") or 0, part.id) end
	local function upgrade(part)
		local mine, plane, choices = lastProfile, (loadout()), {}
		local how, why = payFor(part)
		-- (Enough Paper and a token too: the token's choices come after, each filling the bar.)
		local stage, filled = Upgrades.stage(mine.upgrades, part.id)
		for way, name in how == "paper" and tokens() > 0 and Upgrades.ways(part) or {} do
			choices[way + #Upgrades.ways(part)] = { text = name .. " to " .. Upgrades.CONDITIONS[stage + 2], gain = Upgrades.gain(Catalog, plane, mine.upgrades, part.id, way, "token"), token = true,
				go = function() api.action:FireServer("upgradePart", { part = part.id, way = way, how = "token" }) end }
		end
		for way, name in Upgrades.ways(part) do
			choices[way] = { text = name, gain = Upgrades.gain(Catalog, plane, mine.upgrades, part.id, way, how), robux = how == "robux" and Prices.robux("upgrade_token") or nil, token = how == "token", paper = how == "paper" and Upgrades.price(mine.upgrades, part.id) or nil,
				go = function() api.action:FireServer(how == "robux" and "buyUpgrade" or "upgradePart", { part = part.id, way = way, how = how }) end }
		end
		require(script.Parent.PartBuyNote).upgrade(part.name, string.format("%s: %d of %d to %s.", Upgrades.CONDITIONS[stage + 1], filled, Upgrades.BAR, Upgrades.CONDITIONS[stage + 2]), choices, why)
	end
	local function badge(parent, x, y, size)
		local round = Instance.new("Frame")
		round.Name, round.BackgroundTransparency, round.Position, round.Size = "Badge", 1, UDim2.fromOffset(x * K, y * K), UDim2.fromOffset(size * K, size * K)
		round.Parent = parent
		TokenBadge.fill(round)
	end
	local function partsPage()
		local level, plane, have = me:GetAttribute("Level") or 1, (loadout()), tokens()
		if phone then wallet(page, 1380, 128, 1622, 194) end
		heading("Title", "Your plane", 134, 376)
		local tx = phone and 1070 or 1312
		P.strip(page, "Tokens", "cream3", tx, 132, tx + (phone and 296 or 310), 198)
		badge(page.Tokens, 34, 4, 58)
		P.say(page.Tokens, "Words", have == 1 and "1 token" or have .. " tokens", 100, 0, phone and 284 or 296, 66, 38, true)
		for i, slot in { "body", "nose", "wings", "tail" } do
			local part = Catalog:get(plane[slot])
			local x0, w = 50 + (i - 1) * 397.5, 379.5
			local stage, filled = Upgrades.stage(lastProfile.upgrades, part.id)
			local card = P.card(page, "Plane" .. i, i % 2 + 1, x0, 208, x0 + w, 556)
			P.pic(card, "Shadow", "soft", 70, 118, w - 70, 172).ImageColor3 = Color3.fromRGB(45, 30, 25)
			card.Shadow.ImageTransparency = 0.68
			partView(card, { kind = slot, part = part }, 40, 8, w - 40, 158)
			P.strip(card, "NamePlate", "cream", 40, 160, w - 40, 212)
			P.say(card.NamePlate, "Name", part.name, 14, 0, w - 94, 52, 36, true)
			local row = P.row(card, "Condition", 20, 216, w - 20, 262, { { Upgrades.CONDITIONS[stage + 1], 31, plain = true } }, nil, 14)
			for box = 1, Upgrades.BAR do
				local cell = Instance.new("Frame")
				cell.Name, cell.LayoutOrder, cell.Size, cell.BorderSizePixel = "Box" .. box, 10 + box, UDim2.fromOffset(28 * K, 28 * K), 0
				cell.BackgroundColor3, cell.BackgroundTransparency = Color3.fromRGB(70, 206, 62), (box <= filled or stage == 3) and 0 or 1
				local edge = Instance.new("UIStroke")
				edge.Color, edge.Thickness, edge.Parent = INK, 3, cell
				cell.Parent = row
			end
			if stage == 3 then
				P.strip(card, "Done", "cream2", 70, 268, w - 70, 334)
				P.say(card.Done, "Words", "Done", 10, 0, w - 150, 66, 38, true)
				continue
			end
			local how = payFor(part)
			if how == "paper" then paperPay(card, "Upgrade", 60, 266, w - 60, 336, Upgrades.price(lastProfile.upgrades, part.id), 40, function() upgrade(part) end)
			elseif how ~= "robux" then
				local button = P.button(card, "Upgrade", "green", 60, 266, w - 60, 336, function() upgrade(part) end)
				badge(button, 18, 9, 52)
				P.say(button, "Words", "Upgrade", 74, 0, w - 132, 70, 38, true)
			else pay(card, 70, 266, w - 70, 336, Prices.robux("upgrade_token"), 42, function() upgrade(part) end) end
		end
		-- Guns and boosters: your next one, then two of the five others nearest your level, new every day at UTC midnight (the daily
		-- gift's day; docs/plan/SHOP-MONEY-PLAN.md H); which two is personal.
		heading("Guns", "Guns and boosters", 576, 474)
		local near = lockedParts()
		if #near == 0 then
			P.strip(page, "AllYours", "cream", 420, 706, 1252, 820)
			P.say(page.AllYours, "Words", "Every gun and booster is yours. Wow!", 30, 0, 802, 114, 48, true)
			return
		end
		local day = now() // 86400
		aside(1200, 578, function() return "New parts in " .. left(math.max(0, (day + 1) * 86400 - now())) end)
		local pick = { nextPart() }
		table.sort(near, function(a, b) return math.abs(a.part.min_level - level) < math.abs(b.part.min_level - level) end)
		local pool, rng = {}, Random.new(day * 7919 + me.UserId) -- ponytail: picked on the client; a server pick if it ever matters
		for _, item in near do if item.part.id ~= pick[1].part.id and #pool < 5 then table.insert(pool, item) end end
		while #pick < 3 and #pool > 0 do table.insert(pick, table.remove(pool, rng:NextInteger(1, #pool))) end
		for i, item in pick do
			local x0, x1 = table.unpack(THREE[i])
			local each, w = item.part, x1 - x0
			local small = P.card(page, "Gun" .. i, i % 2 + 1, x0, 648, x1, 904)
			P.pic(small, "Shadow", "soft", 24, 182, 246, 240).ImageColor3 = Color3.fromRGB(45, 30, 25)
			small.Shadow.ImageTransparency = 0.68
			partView(small, item, 14, 12, 252, 230)
			P.say(small, "Name", each.name, 258, 14, w - 18, 66, 36, true)
			local can = level >= each.min_level
			P.say(small, "Line", partLine(each), 258, 66, w - 18, 102, 26)
			if can then paperPay(small, "BuyPaper", 262, 106, w - 22, 168, each.paper_price, 33, function() buyPaper(each) end) end
			if PREVIEW then pay(small, 262, can and 176 or 130, w - 22, can and 240 or 204, (Prices.part(each, level)), 38, function() unlockNow(each) end) end
		end
	end

	local function boostsPage()
		local boosts = lastProfile and lastProfile.boosts or {}
		for i, info in { { "paper", "Paper", Art.iconPassPaper, Art.iconClockPaper, "permanentPaper", "permanent_2x_paper" }, { "xp", "XP", Art.iconPassStar, Art.iconClockStar, "permanentXP", "permanent_2x_xp" } } do
			local resource, what, passIcon, clock, forever, pass = table.unpack(info)
			local rest = boosts[resource .. "Seconds"] or 0
			-- The pass: for good.
			local x0 = 50 + (i - 1) * 795
			local card = P.card(page, "Pass" .. i, 4, x0, 128, x0 + 777, 306)
			icon(card, "Icon", passIcon, 22, 18, 182, 160)
			P.say(card, "Name", "2x " .. what .. " Forever", 188, 26, 560, 88, 44, true)
			P.say(card, "What", rest > 0 and not boosts[forever] and left(rest) .. " of 2x " .. what .. " left" or "Double " .. what .. " from every match", 188, 88, 560, 136, 27)
			if boosts[forever] then
				P.strip(card, "Yours", "cream", 572, 50, 750, 128)
				P.say(card.Yours, "Words", "Yours", 8, 0, 170, 78, 40, true)
			else pay(card, 572, 46, 752, 130, Prices.robux(pass, PRICE[pass]), 46, function() api.buy(pass) end) end
			-- The same for a while: five lengths in a row.
			local n, top = 0, 320 + (i - 1) * 298
			for _, product in Commerce.products do
				if product.benefit ~= resource .. "_seconds" then continue end
				local cx = 50 + n * 317.5
				n += 1
				local small = P.card(page, product.key, n % 2 + 1, cx, top, cx + 302, top + 284)
				P.say(small, "Name", "2x " .. what, 14, 24, 288, 70, 38, true)
				icon(small, "Icon", clock, 76, 68, 226, 168)
				P.say(small, "Time", duration(product.amount), 14, 164, 288, 208, 36, true)
				gift(small, 16, 212, 82, 270, product.key)
				if boosts[forever] then -- a timed boost does nothing for you once yours is forever (the server refuses it too); a friend can still get one
					P.strip(small, "Yours", "cream", 92, 212, 286, 270)
					P.say(small.Yours, "Words", "Yours", 8, 0, 186, 58, 34, true)
				else pay(small, 92, 210, 286, 272, Prices.robux(product.key, PRICE[product.key]), 38, function() api.buy(product.key) end) end
				local value = BADGE[product.key]
				if value then sticker(small, value, value == "Most Value" and "mythical" or "rare", 130, -16, 296, 28, 4) end
			end
		end
	end

	-- A card with its picture at the left; at the right a big line, a small line and its buttons.
	local function paperPage()
		heading("Title", "Paper", 134, 260)
		if phone then
			giftFriend(page, 1140, 128, 1366, 194)
			wallet(page, 1380, 128, 1622, 194)
		else aside(1000, 136, "Paper buys guns, boosters and chests") end
		-- Biggest first, so the first price seen is the big one (docs/plan/SHOP-MONEY-PLAN.md); the Paper jar closes the last row.
		local packs = {}
		for _, product in Commerce.products do if product.benefit == "paper_balance" then table.insert(packs, product) end end
		table.sort(packs, function(a, b) return a.amount > b.amount end)
		table.insert(packs, { jar = true })
		local used = string.split(me:GetAttribute("FirstBuysUsed") or "", ",")
		for i, product in packs do
			local x0, x1 = table.unpack(THREE[(i - 1) % 3 + 1])
			local y0 = 224 + (i - 1) // 3 * 346
			local card = P.card(page, product.jar and "PaperJar" or product.key, i % 2 + 1, x0, y0, x1, y0 + 326)
			if product.jar then
				-- It fills as you play (docs/decisions/2026-11-12-paper-jar-rules.md); from min_break_paper it breaks for 199
				-- R$, after a "wait for more" note unless it's full.
				local inside = me:GetAttribute("PaperJar") or 0
				local full = inside >= JAR.cap_paper
				bob(ShopScreen.jarPicture(card, inside, 14 * K, 40 * K, 226 * K, 250 * K))
				P.say(card, "Amount", commas(inside) .. " Paper", 240, 48, 490, 118, 44, true)
				P.say(card, "Name", full and "Your jar is full!" or "in your Paper jar", 240, 124, 490, 170, 30)
				if inside >= JAR.min_break_paper then
					pay(card, 250, 206, 480, 290, Prices.robux("paper_jar", PRICE.paper_jar), 46, function()
						if full then api.buy("paper_jar") else jarNote.Visible = true end
					end)
				else
					P.strip(card, "Wait", "cream2", 244, 206, 486, 290)
					P.say(card.Wait, "Words", "Breaks at " .. commas(JAR.min_break_paper), 12, 0, 230, 84, 31, true)
				end
				continue
			end
			icon(card, "Icon", (ShopScreen.itemLook(product.key)), 18, 48, 240, 290)
			local first = not table.find(used, product.key) -- the first buy of each pack is double (the server decides; this only shows it)
			if first then -- its usual amount crossed out, the doubled one large beside it (Alan 2026-12-19)
				P.say(card, "Double", commas(product.amount * 2), 240, 44, 490, 122, 60, true).Rotation = -5
				P.row(card, "Usual", 240, 126, 490, 174, { { commas(product.amount), 32, cross = i, plain = true }, { "Paper", 32, plain = true } })
				sticker(card, "First buy 2x", "yellow", 12, -10, 200, 42)
			else P.say(card, "Amount", commas(product.amount) .. " Paper", 240, 60, 490, 140, 46, true) end
			local value = BADGE[product.key]
			if value then
				local kind, vx = value == "Most Value" and "mythical" or "rare", 334
				P.strip(card, "Value", kind, vx, -10, vx + 170, 38, 3)
				P.say(card.Value, "Words", value, 8, 0, 162, 48, 25, true)
			end
			gift(card, 244, 208, 322, 288, product.key)
			pay(card, 332, 206, 490, 290, Prices.robux(product.key, PRICE[product.key]), 44, function() api.buy(product.key) end)
		end
	end
	-- A code from a creator's video (docs/plan/COME-BACK-TOMORROW-PLAN.md, Codes): type it, press Use, and under it what
	-- every code gives. The server decides (CodeReply: a count, then its words).
	local function codesPage()
		local function white(label) label.TextColor3 = WHITE; PaperUI.blackOutline(label); return label end
		local top = P.card(page, "Code", 4, 50, 128, 1622, 476)
		for i, half in Art.cardFeatured do P.pic(top, "Crayon" .. i, half, 14 + (i - 1) * 772, 12, 14 + i * 772, 336) end
		-- Round the box: a present at each side in its rays, a ticket, and stars.
		local function present(name, picture, x, y, w, h, rot)
			move(P.fit(P.pic(top, name .. "Rays", Art.rays, x - 146, y - 146, x + 146, y + 146)), "spin", x)
			move(P.fit(P.pic(top, name, picture, x - w / 2, y - h / 2, x + w / 2, y + h / 2, rot)), "wobble", x)
		end
		present("Box", Art.iconGiftBox, 186, 176, 190, 190, -6)
		present("Bag", Art.iconGiftBag, 1386, 176, 176, 204, 6)
		for i, star in { { 384, 70, 54, -14 }, { 344, 288, 38, 10 }, { 452, 34, 30, 20 }, { 1196, 58, 54, 14 }, { 1244, 290, 40, -12 }, { 1120, 36, 30, -20 }, { 60, 50, 34, 12 }, { 1290, 40, 34, 8 } } do
			local x, y, half = star[1], star[2], star[3] / 2
			move(P.fit(P.pic(top, "Star" .. i, Art.sparkle, x - half, y - half, x + half, y + half, star[4])), "bob", i * 1.7)
		end
		white(P.say(top, "Title", "Got a code?", 480, 18, 1092, 122, 78, true)).Rotation = -2
		P.strip(top, "Type", "cream", 372, 132, 914, 232)
		local box = Instance.new("TextBox")
		box.Name, box.BackgroundTransparency, box.ClearTextOnFocus, box.Text = "Box", 1, false, state.code or ""
		box.PlaceholderText, box.PlaceholderColor3 = "Type it here", Color3.fromRGB(110, 92, 74)
		box.FontFace, box.TextSize, box.TextColor3 = PaperUI.font, math.round(46 * K * TEXT), INK
		box.Position, box.Size, box.Parent = UDim2.fromOffset(30 * K, 6 * K), UDim2.fromOffset(482 * K, 88 * K), top.Type
		local function send()
			if box.Text:match("%S") then state.code = box.Text; api.action:FireServer("useCode", box.Text) end
		end
		box.FocusLost:Connect(function(enter) if enter then send() end end)
		local use = P.button(top, "Use", "green", 928, 132, 1200, 232, function()
			send()
		end)
		P.say(use, "Words", "Use code", 14, 0, 258, 100, 48, true)
		local function reply()
			for _, name in { "Hint", "Reply", "ReplyShadow" } do if top:FindFirstChild(name) then top[name]:Destroy() end end
			local said = me:GetAttribute("CodeReply")
			said = said ~= state.oldReply and said:match("\n(.+)") or nil
			if not said then white(P.say(top, "Hint", "Find a code in our creators' videos", 400, 248, 1172, 312, 38, true)); return end
			box.ClearTextOnFocus = true -- (answered: the next tap starts a new one)
			P.strip(top, "Reply", said:find("^Code used") and "yellow" or "red", 400, 248, 1172, 314)
			P.say(top.Reply, "Words", said, 24, 0, 748, 66, 38, true)
		end
		reply()
		-- Shown in capitals: letter by letter with a real keyboard, but only once the box is left with a phone's. A phone's keyboard
		-- keeps its own copy of the word being typed, and changing the box under it doubled letters (Alan 2026-12-30).
		local Input = game:GetService("UserInputService")
		local function capitals()
			local loud, at = box.Text:upper(), box.CursorPosition
			if box.Text ~= loud then box.Text = loud; if at > 0 then box.CursorPosition = at end end
		end
		box.FocusLost:Connect(capitals)
		box:GetPropertyChangedSignal("Text"):Connect(function()
			if Input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse and not Input.OnScreenKeyboardVisible then capitals() end
			state.code = box.Text
		end)
		local listen = me:GetAttributeChangedSignal("CodeReply"):Connect(reply)
		top.Destroying:Connect(function() listen:Disconnect() end)
		if phone then wallet(page, 1366, 116, 1622, 186) end
		local got = lastProfile and lastProfile.codeUsed
		for i, each in { { "600 Paper", "Yours right away", Color3.fromRGB(255, 160, 50) }, { "Sticker chest", "Waits in Chests", Color3.fromRGB(60, 205, 255) }, { "15 min 2x XP", "Start it when you like", Color3.fromRGB(170, 100, 255) } } do
			local x0, x1 = table.unpack(THREE[i])
			local card, w = P.card(page, "Gift" .. i, i % 2 + 1, x0, 520, x1, 906), x1 - x0
			local colour = P.card(card, "Colour", i % 2 + 1, 14, 14, w - 14, 372)
			for _, part in colour.Torn:GetChildren() do part.ImageColor3 = each[3] end
			move(P.fit(P.pic(card, "Rays", Art.rays, w / 2 - 116, 26, w / 2 + 116, 258)), "spin", i)
			if i == 2 then bob(chestIcon(card, Looks.chest("sticker"), w / 2 - 115, 52, w / 2 + 115, 236))
			else icon(card, "Icon", i == 1 and Art.iconPaperPile or Art.iconClockStar, w / 2 - 115, 52, w / 2 + 115, 236) end
			white(P.say(card, "Name", each[1], 24, 250, w - 24, 316, 54, true))
			if got then sticker(card, "Yours!", "green", w - 190, 24, w - 26, 82, 6) end
			white(P.say(card, "Line", each[2], 24, 312, w - 24, 358, 32, true))
		end
		P.strip(page, "Gives", "yellow", 536, 456, 1136, 530, -1)
		P.say(page.Gives, "Words", "A code gives you", 24, 0, 576, 74, 46, true)
	end
	local PAGES = { Codes = codesPage, Featured = featured, Deals = dealsPage, Chests = chestsPage, Parts = partsPage, Boosts = boostsPage, Paper = paperPage }

	-- What the open page shows: drawn again only when this changes, so a click never lands on a button just replaced.
	local function facts()
		local profile = lastProfile
		local list = { state.page, state.big and (state.big.id or "starter") or "", state.family, giftFor and giftFor.id or 0, profile ~= nil,
			profile and profile.chestPaperAllowed == true or false, me:GetAttribute("Level") or 1, starterOn(), Root:GetAttribute("WeeklyDeals") or "", Deals.now().week }
		if state.page == "Featured" or state.page == "Deals" or state.big then
			table.insert(list, (loadout()) or 0)
			for _, item in looks() do table.insert(list, owned(item)) end
		end
		if state.page == "Featured" or state.page == "Parts" then
			local count = 0
			for _ in profile and profile.ownership or {} do count += 1 end
			if state.page == "Parts" and profile then table.insert(list, { profile.upgrades, profile.tokensBought, (loadout()) }) end
			table.insert(list, count); table.insert(list, me:GetAttribute("Paper") or 0); table.insert(list, me:GetAttribute("FoldGoal") or ""); table.insert(list, now() // 86400)
		elseif state.page == "Chests" then table.insert(list, profile and profile.chests or 0)
		elseif state.page == "Codes" then table.insert(list, profile and profile.codeUsed or false)
		elseif state.page == "Boosts" then
			local boosts = profile and profile.boosts or {}
			table.insert(list, { boosts.permanentXP == true, boosts.permanentPaper == true, (boosts.xpSeconds or 0) // 60, (boosts.paperSeconds or 0) // 60 })
		elseif state.page == "Paper" then table.insert(list, { me:GetAttribute("FirstBuysUsed") or "", me:GetAttribute("PaperJar") or 0 }) end
		return game:GetService("HttpService"):JSONEncode(list)
	end
	draw = function()
		if state.big and state.big.starter and not starterOn() then state.big, state.from = nil, nil end -- (just bought)
		if state.page == "Deals" and not anyDeal() then state.page = "Featured" end
		shown = facts()
		putAway()
		if page then page:Destroy() end
		page = Instance.new("Frame")
		page.Name, page.BackgroundTransparency, page.Size = "Page", 1, UDim2.fromOffset(PaperUI.W, PaperUI.H)
		page.Position = UDim2.fromOffset(home[1] * K, home[2] * K)
		local scale = Instance.new("UIScale")
		scale.Scale, scale.Parent, page.Parent = home[3], page, hold
		for name, tab in tabs do
			P.colour(tab, name == state.page and "yellow" or "paper")
			tab.Visible = name ~= "Deals" or anyDeal()
			hold["Tab" .. name .. "Shadow"].Visible = tab.Visible
		end
		for _, name in { "GiftFriend", "GiftFriendShadow", "Wallet", "WalletShadow" } do if hold:FindFirstChild(name) then hold[name]:Destroy() end end
		if not phone then
			if PREVIEW then giftFriend(hold, 1204, 52, 1394, 122) end
			wallet(hold, 1406, 52, 1620, 122)
		end
		if lastProfile then
			PAGES[state.big and "Featured" or state.page]()
			if state.page == "Deals" and not state.sawDeals then state.sawDeals = true; Report.offer("deals", "seen") end
			if state.peek then drawPeek() end -- (the pages are drawn anew: the pop-up over them too)
		end
	end
	open = function(name)
		if state.peek then closePeek() end
		state.page, state.big, state.from = name, nil, nil
		if name == "Codes" then state.code, state.oldReply = nil, me:GetAttribute("CodeReply") end
		Report.looking(nil)
		draw()
	end
	PaperUI.onPhone(setUp)
	cover:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if phone then task.defer(setUp, true) end end) -- (a phone's sheet is as wide as its screen)

	-- ===== The loop, only while the shop is open: the planes turn, the pictures bob, the times count down =====
	local clock, second = 0, 0
	RunService.RenderStepped:Connect(function(dt)
		if not cover.Visible then return end
		clock += dt
		second += dt
		if second >= 1 then
			second = 0
			for _, each in ticking do each[1].Text = each[2]() end
			if Deals.now().week ~= state.week and state.order then state.order = nil; draw() end -- (a new week while the shop is open)
		end
		local next = table.remove(waiting, 1) -- (one a picture: eight at once made the game stop for a moment)
		if next and next.view.Parent then task.spawn(build, next) end
		for _, one in views do
			if not one.ready then continue end
			if one.effect then -- (a card's trail 30 times a second is plenty: three at once cost a third of the frames)
				one.late = (one.late or 0) + dt
				if one.large or one.late >= 1 / 31 then one.effect:step(one.late, one.camera); one.late = 0 end
			end
			local want = (one.large or one.over) and 1 or 0
			one.swing += (want - one.swing) * math.min(1, dt * 4)
			if one.swing > 0.004 then
				one.clock += dt
				look(one, math.sin(one.clock * (one.large and 0.5 or 1.1)) * (one.large and 9 or 12) * one.swing)
			elseif one.clock > 0 then
				one.clock = 0
				look(one, 0)
			end
		end
		for _, m in moving do
			local inst, p = m.inst, m.phase
			if m.kind == "spin" then -- rays: turn slowly and breathe
				local s = 1 + 0.05 * math.sin(clock * 2 + p)
				inst.Rotation, inst.Size = m.rot + clock * 25 + p * 40, UDim2.fromOffset(m.size.X.Offset * s, m.size.Y.Offset * s)
			elseif m.kind == "bob" then inst.Position = m.pos + UDim2.fromOffset(0, 4 * K * math.sin(clock * 2.6 + p))
			elseif m.kind == "wobble" then inst.Rotation = m.rot + 4 * math.sin(clock * 3 + p)
			elseif m.kind == "pulse" then
				local s = 1 + 0.04 * math.sin(clock * 4)
				if inst.Rotation == m.rot then inst.Size = UDim2.fromOffset(m.size.X.Offset * s, m.size.Y.Offset * s) end -- (not while the mouse is on it)
			end
		end
	end)
	-- The paper drops into its frame.
	cover:GetPropertyChangedSignal("Visible"):Connect(function()
		if cover.Visible then
			state.page, state.big, state.from, state.order, state.sawDeals = PREVIEW and "Featured" or "Chests", nil, nil, nil, nil
			local rest = UDim2.fromScale(0.5, 0)
			hold.Position = rest - UDim2.fromOffset(0, 46)
			TweenService:Create(hold, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = rest }):Play()
			draw()
		else
			if state.peek then closePeek() end
			chestState.chestPanel, shown, packChests = nil, nil, nil
			chestCtx.render()
			putAway()
			if page then page:Destroy(); page = nil end
		end
	end)

	local self = { frame = cover }
	-- Open on a tab, or on one card by name (the report card's "See your jar" opens on PaperJar).
	function self.jump(name)
		open(tabs[name] and name or name == "PaperJar" and tabs.Paper and "Paper" or name == "Passes" and tabs.Boosts and "Boosts" or TABS[1][1])
	end
	-- Where the shop stands now, as a function that puts it there again (MenuController: Back from the Hangar it opened).
	function self.here()
		local name = state.page
		return function() if tabs[name] then open(name) end end
	end
	function self.update(_, profile)
		lastProfile = profile
		local wallet = profile and profile.chests
		if packChests and cover.Visible and wallet and wallet.paidStock and (wallet.paidStock.paper or 0) > packChests then
			packChests = nil
			api.action:FireServer("openChest", { chest = "paper", opened = wallet.opened, source = "paidStock" })
		end
		chestCtx.render()
		showNote()
		if cover.Visible and facts() ~= shown then draw() end
	end
	-- Gifting to a friend picked from the top: the button says who, the gift buttons pulse; tap it again to stop.
	startGifting = function(f)
		giftFor, giftNote.Visible = f, false
		open("Paper")
		preview("Now tap the gift button on a Paper pack or boost.")
	end
	endGifting = function()
		giftFor = nil
		draw()
	end
	-- The server's starter pack and first-buy answers arrive as attributes: redraw when one changes.
	local WATCHED = { StarterPackEnds = true, FirstBuysUsed = true, PaperJar = true, Paper = true }
	me.AttributeChanged:Connect(function(name)
		if WATCHED[name] and cover.Visible and facts() ~= shown then draw() end
	end)
	return self
end

return ShopScreen
