-- Classroom chest picker and reward sheet. Ownership, spending and the draw are server decisions.
local Root = game.ReplicatedStorage.FlyFightPaper
local Assets = require(Root.Shared.UIAssets)
local Looks = require(Root.Shared.LooksRules)
local Commerce = require(Root.Generated.Commerce)
local Rules = require(Root.Shared.CommerceRules)
local Prices = require(Root.Shared.RobuxPrices) -- Roblox's price for this player
local Daily = require(Root.Generated.Economy).daily_gift
local Opening = require(script.Parent.ChestOpening)
local PaperUI = require(script.Parent.PaperUI)
local ChanceBar = require(script.Parent.ChanceBar)
local Widgets = require(script.Parent.HangarWidgets)

local Chests = {}
local TIERS = { "common", "rare", "legendary", "mythical" }
local TIER_NAMES = { common = "Common", rare = "Rare", legendary = "Legendary", mythical = "Mythical" }
local TIER_PAPER = {
	common = Color3.fromRGB(236, 235, 213), rare = Color3.fromRGB(155, 218, 250),
	legendary = Color3.fromRGB(255, 195, 105), mythical = Color3.fromRGB(219, 169, 246),
}
local catalog = Rules.catalog(Commerce)

function Chests.purchaseLabel(profile, key, previewPrice)
	if not profile or profile.chestPaperAllowed ~= true then return nil end
	local offer = catalog and catalog.byKey[key]
	local live = catalog and catalog.mode == "live" and catalog.authorized and offer and offer.enabled and offer.productID
	if (profile.mock and Commerce.mode == "mock") or live then return Prices.robux(key, previewPrice) .. " Robux" end -- Roblox's price for this player (decision 2026-12-06)
	return nil
end

-- What the chest might give, at Roblox's price for this player (LooksRules.chestPitch; Alan 2026-12-13, short and punchy:
-- "too robotic" as a sentence): the headline "1 in 5 RARE!" / "ALWAYS LEGENDARY!" and "Worth 199 R$".
function Chests.pitch(chest, misses)
	local words, item = Looks.chestPitch(chest.id, misses)
	if not words then return nil end
	return (words == "Always" and "ALWAYS" or words) .. " " .. TIER_NAMES[item.tier]:upper() .. "!",
		"Worth " .. PaperUI.commas(Prices.robux("look_" .. item.id, item.robux)) .. " R$"
end

function Chests.baseName(chest)
	return (chest.name:gsub(" Treasure Chest$", ""))
end

local function familyName(chest)
	return chest.family == "trail" and "Trail" or "Skin"
end

local function title(chest)
	return Chests.baseName(chest) .. " " .. familyName(chest) .. " Chest"
end

local function paperValue(value)
	return PaperUI.commas(value) .. " Paper"
end

-- `exact` (one prize's own chance): Roblox's paid-random-items rule asks for four places past the first digit that isn't 0.
local function percentage(value, exact)
	local places = if exact and value > 0 and value < 1 then 4 - math.floor(math.log10(value)) else 4
	return (string.format("%." .. places .. "f", value):gsub("0+$", ""):gsub("%.$", "")) .. "%"
end

local function center(label)
	label.TextXAlignment = Enum.TextXAlignment.Center
	return label
end

local function chestPicture(ui, parent, chest, x, y, w, h, name)
	local image = ui.image(parent, name or "ChestPicture", Assets.hangarShelf.chestAtlas, x, y, w, h)
	Opening.picture(image, chest)
	return image
end

function Chests.show(ctx, tier, family, id, page)
	family = family or ctx.state.slot or "skin"
	local selected = id and Looks.chest(id)
	if not selected then
		for _, chest in Looks.config().chests do
			if chest.family == family and (not tier or chest.weights[tier] > 0) then selected = chest; break end
		end
	end
	if not selected then return end
	-- direct: a page opened straight from a Shop card; leaving it goes back to the Shop, not to the chests' own page.
	ctx.state.chestPanel = {selected = selected, page = page, direct = page ~= nil}
	game.Players.LocalPlayer:SetAttribute("MenuMessage", nil)
	ctx.render()
end

local open
local last -- how the chest now opening was opened from a chest page (Chests.another repeats it)

function Chests.receive(ctx)
	local state, wallet = ctx.state, ctx.profile and ctx.profile.chests
	local panel = state.chestPanel
	if not wallet or not panel then return end
	if panel.boughtAt ~= nil and wallet.paidStock and (wallet.paidStock[panel.selected.id] or 0) > panel.boughtAt then
		panel.boughtAt = nil
		if not panel.direct then panel.page = nil end -- (from the Shop it opens over this chest's own page, not the shelf)
		task.defer(function()
			if state.chestPanel == panel and not panel.expected then open(ctx, "paidStock") end
		end)
		return
	end
	if panel.expected == nil or wallet.opened <= panel.expected then return end
	-- The opening itself shows the prize (Alan 2026-12-04: no "You found" sheet after it). After it the player is back on
	-- the page they came from (Alan 2026-12-15): the chests, on the same chest, or the Shop's cards.
	if panel.direct then state.chestPanel = nil
	else panel.expected, panel.retry, panel.source, panel.page = nil, nil, nil, nil end
end

local function go(ctx, page)
	local panel = ctx.state.chestPanel
	if panel.expected ~= nil and page ~= nil then return end
	if page == nil then panel.boughtAt = nil end
	panel.page = page
	ctx.render()
end

open = function(ctx, source)
	local panel, wallet = ctx.state.chestPanel, ctx.profile.chests
	if not panel or not wallet then return end
	if panel.expected ~= nil and (not panel.retry or source ~= panel.source) then return end
	if source ~= "earned" and ctx.profile.chestPaperAllowed ~= true then return end
	if source == "paper" and panel.page ~= "buy" then return end
	panel.expected, panel.source, panel.retry = panel.expected or wallet.opened, source, nil
	local sent = (panel.sent or 0) + 1
	panel.sent = sent
	last = { ctx = ctx, id = panel.selected.id, source = source, direct = panel.direct }
	game.Players.LocalPlayer:SetAttribute("MenuMessage", nil)
	ctx.api.action:FireServer("openChest", { chest = panel.selected.id, opened = panel.expected, source = source })
	ctx.render()
	task.delay(5, function()
		if ctx.state.chestPanel == panel and panel.expected ~= nil and sent == panel.sent and not Opening.busy() then -- (busy: it came, the prize is up)
			panel.retry = true
			ctx.render()
		end
	end)
end

-- Asks for the Robux purchase; the chest opens by itself once it arrives (Chests.receive).
local asked -- the page waiting on Roblox's window
game:GetService("MarketplaceService").PromptProductPurchaseFinished:Connect(function(_, _, bought)
	-- Closed without buying: the page offers the button again instead of waiting.
	local ctx, panel = asked and asked.ctx, asked and asked.panel
	if bought or not panel or ctx.state.chestPanel ~= panel or panel.boughtAt == nil then return end
	panel.boughtAt, asked = nil, nil
	ctx.render()
end)
local function askRobux(ctx, key)
	local panel = ctx.state.chestPanel
	if panel.boughtAt ~= nil then return end
	asked = { ctx = ctx, panel = panel }
	panel.boughtAt = ctx.profile.chests.paidStock and ctx.profile.chests.paidStock[panel.selected.id] or 0
	game.Players.LocalPlayer:SetAttribute("MenuMessage", nil)
	ctx.api.action:FireServer(ctx.profile.mock == true and not Prices.live and "mockProduct" or "buyProduct", key)
	ctx.render()
end

local function action(ui, parent, id, text, x, y, w, h, enabled, callback, size)
	local art = enabled and Assets.hangar.buttonGreen or Assets.unlock.buttonCream
	local btn = ui.button(parent, id, art, text, x, y, w, h, -1, function()
		if enabled then callback() end
	end, size or 43)
	btn.ImageColor3 = enabled and Color3.new(1, 1, 1) or Color3.fromRGB(169, 172, 164)
	return btn
end

-- Use the Shop's own two payment signs everywhere a chest can be bought.
local function payment(ui, parent, id, currency, text, x, y, w, h, enabled, callback, size)
	local robux = currency == "robux"
	local art = robux and Assets.shop.buyGreen or Assets.shop.labelDark
	local btn = ui.button(parent, id, art, robux and "" or text, x, y, w, h, 0, function()
		if enabled then callback() end
	end, size)
	btn.ImageColor3 = enabled and Color3.new(1, 1, 1) or Color3.fromRGB(171, 172, 169)
	if not robux then
		btn.Label.TextColor3 = Color3.new(1, 1, 1)
		PaperUI.blackOutline(btn.Label)
		return btn
	end
	btn.ScaleType = Enum.ScaleType.Stretch
	local row = ui.instance(btn, "Price", "Frame")
	row.Size, row.BackgroundTransparency = UDim2.fromScale(1, 1), 1
	local layout = ui.instance(row, "Layout", "UIListLayout")
	layout.FillDirection, layout.SortOrder = Enum.FillDirection.Horizontal, Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment, layout.VerticalAlignment = Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0, 10)
	local icon = ui.image(row, "Robux", "rbxasset://textures/ui/common/robux@3x.png", 0, 0, size, size)
	icon.LayoutOrder, icon.ImageColor3 = 1, PaperUI.INK
	local amount = PaperUI.loud(ui.words(row, "Amount", text, 0, 0, 0, h, size))
	amount.AutomaticSize, amount.LayoutOrder = Enum.AutomaticSize.X, 2
	return btn
end

-- The price that asks to be pressed (Alan 2026-12-20: "bouncing and popping because it's telling me to click on it"):
-- the Treasure Map's hop and shake, a little bigger in the air. It stands still while Roblox's window is up.
local function hops(ui, btn, ready)
	local scale, new = ui.instance(btn, "Pop", "UIScale")
	btn:SetAttribute("Hops", ready)
	if not new then return end
	local m, step = { gui = btn, rest = btn.Position, hop = 0, turn = 0, shakeAt = -1 }, nil
	step = game:GetService("RunService").RenderStepped:Connect(function()
		if not btn.Parent then step:Disconnect(); return end
		m.ready = btn:GetAttribute("Hops")
		PaperUI.sway(m, os.clock(), 0)
		scale.Scale = 1 + 0.08 * m.hop / 14
	end)
end

-- "Buy another" on a chest's prize (Alan 2026-12-15: "continuously buy the same chest over and over without having to
-- navigate"): the same chest again. Earned and bought ones still in stock open first ("Open another"); then its price in
-- Paper with the Robux one under it. `latest` returns the newest profile. nil for a chest opened anywhere but a chest
-- page. Each sign: draw(parent, x, y, w, h, size, pressed) puts it on the Shop's own payment sign; ready: it can be
-- pressed; go: does it; leaves: Roblox's window comes next, not the chest.
function Chests.another(chest, latest)
	local how, profile = last, latest()
	last = nil
	if not how or how.id ~= chest.id then return nil end
	local source, wallet = how.source, profile.chests
	local left = source == "earned" and wallet.stock[chest.base] or source == "paidStock" and wallet.paidStock and wallet.paidStock[chest.id] or 0
	local function page(name)
		local ctx = how.ctx
		ctx.profile = latest()
		ctx.state.chestPanel = { selected = chest, page = name, direct = how.direct }
		return ctx
	end
	local offer = { head = "Buy another", signs = {}, odds = function() page("odds").render() end }
	if left > 0 then
		offer.head = "Open another"
		offer.signs[1] = { ready = true, go = function() open(page(nil), source) end, draw = function(parent, x, y, w, h, size, pressed)
			action(Widgets.new(), parent, "Sign", left .. " left", x, y, w, h, true, pressed, size)
		end }
		return offer
	end
	if profile.chestPaperAllowed ~= true then return nil end
	local function pay(currency, text, ready, leaves, go)
		table.insert(offer.signs, { ready = ready, leaves = leaves, go = go, draw = function(parent, x, y, w, h, size, pressed)
			payment(Widgets.new(), parent, "Sign_" .. currency, currency, text, x, y, w, h, ready, pressed, size)
		end })
	end
	local short = chest.cost - (profile.paper or 0)
	pay("paper", short > 0 and "Need " .. paperValue(short) or paperValue(chest.cost), short <= 0, false, function() open(page("buy"), "paper") end)
	local key = "chest_" .. chest.id
	if Chests.purchaseLabel(profile, key, chest.robux) then
		pay("robux", tostring(Prices.robux(key, chest.robux)), true, true, function() askRobux(page("robux"), key) end)
	end
	return offer
end

local function backButton(ctx, sheet, x)
	ctx.ui.button(sheet, "ChestBack", Assets.range.stripRed, "Back", x, 131, 262, 77, -1, function()
		local panel = ctx.state.chestPanel
		if panel.direct and panel.expected == nil then ctx.state.chestPanel = nil; ctx.render() else go(ctx, nil) end
	end, 44)
end

local function chestShelf(ctx, sheet)
	local ui, panel, wallet = ctx.ui, ctx.state.chestPanel, ctx.profile.chests
	local selected, balance = panel.selected, ctx.profile.paper or 0
	local busy = panel.expected ~= nil
	local phone = PaperUI.isPhone() -- (there a small screen showed these words at 10 to 12 points; 46 here is 14)
	local function switch(chest)
		if busy or panel.selected == chest then return end
		panel.boughtAt, panel.selected = nil, chest
		ctx.render()
	end
	center(PaperUI.loud(ui.words(sheet, "Heading", "Treasure chests", 130, 126, 652, 72, 55)))
	for i, family in {"skin", "trail"} do
		local key = family == "trail" and "trail_" .. selected.base or selected.base
		ui.button(sheet, family .. "Family", family == selected.family and Assets.hangar.buttonGreen or Assets.unlock.buttonCream,
			family == "skin" and "Skins" or "Trails", 143 + (i-1)*324, 202, 306, 83, 0, function() switch(Looks.chest(key)) end, 42)
	end
	local i = 0
	for _, chest in Looks.config().chests do
		if chest.family ~= selected.family then continue end
		local x, y = 131 + i % 2 * 335, 306 + math.floor(i / 2) * 232
		local card = ui.button(sheet, chest.id, chest == selected and Assets.hangar.cardSelectedSquare or Assets.hangar.cardSquare,
			"", x, y, 318, 221, 0, function() switch(chest) end)
		-- (the words end well above the card's torn bottom edge: "0 earned" used to lie on it)
		if phone then chestPicture(ui, card, chest, 75, 8, 169, 100) else chestPicture(ui, card, chest, 61, 9, 196, 116) end
		center(PaperUI.loud(ui.words(card, "Name", Chests.baseName(chest), 28, phone and 105 or 121, 262, phone and 50 or 43, phone and 46 or 37)))
		center(ui.words(card, "Stock", string.format("%d earned", wallet and wallet.stock[chest.base] or 0), 29, phone and 149 or 158, 260, phone and 46 or 41, phone and 44 or 31))
		i += 1
	end
	ui.button(sheet, "ChestGoals", Assets.mainmenu.strip.blue, "How to earn chests", 166, 807, 584, 108, -1, function() go(ctx, "progress") end, 44)

	center(PaperUI.loud(ui.words(sheet, "ChestTitle", title(selected), 808, 136, 693, 74, 50)))
	center(ui.words(sheet, "Balance", "Your Paper  " .. PaperUI.commas(balance), 841, 213, 616, 56, phone and 46 or 40))
	local odds, row = Looks.chestOdds(selected.id, wallet and wallet.misses), 0
	for _, tier in TIERS do
		if not odds[tier] or odds[tier] <= 0 then continue end
		local x, y = 850 + row % 2 * 324, 287 + math.floor(row / 2) * 54
		ui.words(sheet, tier, TIER_NAMES[tier], x, y, 166, 50, phone and 46 or 36)
		local chance = ui.words(sheet, tier .. "Odds", percentage(odds[tier]), x + 151, y, 126, 50, phone and 46 or 35)
		chance.TextXAlignment = Enum.TextXAlignment.Right
		row += 1
	end
	-- The climbing chance's bar under the odds (a chest that always gives its best has none).
	ChanceBar.draw(ui, sheet, "ShelfChance", selected, wallet and wallet.misses, 846, 402, 622, 66)
	ui.button(sheet, "ChestOdds", Assets.mainmenu.strip.blue, "Prizes & odds", 892, 487, 523, 86, 0, function() go(ctx, "odds") end, 42)
	local count = wallet and wallet.stock[selected.base] or 0
	local paid = wallet and wallet.paidStock and wallet.paidStock[selected.id] or 0
	local canPay = ctx.profile.chestPaperAllowed == true
	local label = busy and panel.source == "earned" and (panel.retry and "Retry opening" or "Opening") or "Open earned (" .. count .. ")"
	action(ui, sheet, "OpenEarned", label, 854, 581, 605, 92, count > 0 and (not busy or panel.retry), function() open(ctx, "earned") end)
	if paid > 0 and canPay then
		action(ui, sheet, "OpenPurchased", "Open purchased (" .. paid .. ")", 854, 670, 605, 88, not busy or panel.retry, function() open(ctx, "paidStock") end)
	end
	local notice = nil
	if canPay then
		payment(ui, sheet, "BuyChest", "paper", paperValue(selected.cost), 828, 765, 338, 92, balance >= selected.cost and not busy,
			function() go(ctx, "buy") end, phone and 46 or 37)
		local price = Chests.purchaseLabel(ctx.profile, "chest_" .. selected.id, selected.robux)
		if price then
			payment(ui, sheet, "BuyRobux", "robux", tostring(Prices.robux("chest_" .. selected.id, selected.robux)), 1182, 778, 264, 66, not busy,
				function() go(ctx, "robux") end, phone and 46 or 37)
		end
		if balance < selected.cost then notice = "Need " .. paperValue(selected.cost - balance) .. " more for the Paper option." end
	else
		notice = "Earn this chest through play."
	end
	-- No earned chest to open: the greyed button's reason (Alan's list 2026-12-12), unless the line has other news.
	if not notice and count == 0 and not busy then notice = "Earn chests from missions, gifts and the map." end
	if panel.retry then notice = game.Players.LocalPlayer:GetAttribute("MenuMessage") or "Still waiting. You can retry." end
	if notice then
		local line = center(ui.words(sheet, "Status", notice, 828, 866, 647, 69, 32))
		line.TextWrapped = true
	end
end

local function oddsPage(ctx, sheet)
	local ui, panel = ctx.ui, ctx.state.chestPanel
	local selected = panel.selected
	local paying = ctx.profile.chestPaperAllowed == true
	local costsPaper = panel.page == "buy" and paying
	local robux = panel.page == "robux" and paying
	local balance = ctx.profile.paper or 0
	local misses = ctx.profile.chests and ctx.profile.chests.misses
	local odds, counts = Looks.chestOdds(selected.id, misses)
	backButton(ctx, sheet, 1356)
	chestPicture(ui, sheet, selected, 436, 104, 211, 180)
	-- A chest you already have, opened from here: the Shop's card comes straight to this page (Alan 2026-12-20).
	local wallet, busy = ctx.profile.chests, panel.expected ~= nil
	local earned, bought = wallet and wallet.stock[selected.base] or 0, wallet and wallet.paidStock and wallet.paidStock[selected.id] or 0
	local yours = panel.direct and not costsPaper and panel.boughtAt == nil and (earned > 0 and "earned" or paying and bought > 0 and "paidStock") or nil
	local heading = costsPaper and "Confirm Paper purchase" or "Prizes & odds"
	ui.words(sheet, "PageHeading", heading, 657, 128, 674, 49, 36)
	PaperUI.loud(ui.words(sheet, "OddsTitle", title(selected), 651, 175, 680, 76, 57))
	local sentence = costsPaper and ("Open for " .. paperValue(selected.cost) .. ". Your balance is " .. paperValue(balance) .. ".")
		or ("Get one " .. familyName(selected):lower() .. " per opening. If you already own it, you get Paper.")
	center(ui.words(sheet, "Terms", sentence, 171, 265, 1335, 55, 36))

	-- Header and scroll body share the same four column centres, including on a phone.
	local listX, listWidth = 183, 1326
	local function columns(parent, prefix, x, y, name, chance, refund, collection, header)
		local size = header and 37 or 36
		local item = ui.words(parent, prefix .. "Name", name, x + 45, y, 439, 52, size)
		local oddsText = center(ui.words(parent, prefix .. "Odds", chance, x + 500, y, 202, 52, size))
		if #chance > 8 then PaperUI.fitWords(oddsText, 202) end -- (0.0016667%)
		local paper = center(ui.words(parent, prefix .. "Refund", refund, x + 725, y, 259, 52, size))
		local status = center(ui.words(parent, prefix .. "Collection", collection, x + 1000, y, 278, 52, size))
		if header then
			for _, label in {item, oddsText, paper, status} do PaperUI.loud(label) end
		end
	end
	columns(sheet, "Heading", listX, 332, familyName(selected), "Chance", "If duplicate", "Collection", true)
	local list = ui.instance(sheet, "PossibleSkins", "ScrollingFrame")
	local pitch, worth = nil, nil
	if robux then pitch, worth = Chests.pitch(selected, misses) end
	local climbs = selected.climb ~= nil
	local foot = (pitch or climbs) and 90 or 0 -- (the pitch's slip and the chance's bar take the list's foot)
	local listHeight = ((costsPaper or robux or yours) and 371 or 471) - foot
	list.Position, list.Size = UDim2.fromOffset(listX, 394), UDim2.fromOffset(listWidth, listHeight)
	list.BackgroundTransparency, list.BorderSizePixel = 1, 0
	list.ScrollBarImageColor3, list.ScrollBarThickness = PaperUI.INK, 13
	list.ScrollingDirection, list.ElasticBehavior = Enum.ScrollingDirection.Y, Enum.ElasticBehavior.Never
	local lastTier, y = nil, 0
	for _, item in Looks.chestItems(selected.id, misses) do
		local tier = item.tier
		if tier ~= lastTier then
			if lastTier then y += 15 end
			local divider = ui.image(list, "Divider_" .. tier, Assets.ingame.tapeLabel, 6, y, listWidth - 37, 63)
			divider.ScaleType, divider.ImageColor3 = Enum.ScaleType.Stretch, TIER_PAPER[tier]
			PaperUI.loud(ui.words(divider, "Tier", TIER_NAMES[tier], 52, 4, 366, 54, 38))
			center(PaperUI.loud(ui.words(divider, "TierOdds", percentage(odds[tier]) .. " total", 468, 4, 256, 54, 36)))
			y += 69
			lastTier = tier
		end
		local chance = percentage(odds[tier] / counts[tier], true)
		local status = ctx.profile.looks.owned[item.id] and "Owned" or "Unowned"
		columns(list, item.id, 0, y, item.name, chance, paperValue(Looks.duplicateRefund(item.id)), status, false)
		y += 55
	end
	list.CanvasSize = UDim2.fromOffset(0, y + 7)
	if list:GetAttribute("Chest") ~= selected.id then
		list:SetAttribute("Chest", selected.id)
		list.CanvasPosition = Vector2.zero
	end
	-- (Roblox asks that a chance that moves is explained in numbers; the bar itself only shows it, Alan 2026-12-15.)
	local rounding = "Chances are rounded, so together they may not make exactly 100%."
	if climbs then rounding = "Each opening without a " .. Looks.chanceName(selected.id) .. " adds " .. selected.climb.step .. "% to its chance, until you get one. Chances are rounded." end
	center(ui.words(sheet, "Rounding", rounding, 208, 402 + listHeight, 1277, 48, 36))
	if pitch then
		-- What it might give (Alan 2026-12-13), on a pinned notebook slip over the Robux price, as the shop card's sticker.
		local x, w = climbs and 180 or 340, climbs and 670 or 1000 -- (beside the chance's bar, or alone in the middle)
		local shade = ui.image(sheet, "PitchShadow", Assets.hud.slip, x + 4, 746, w, 80)
		shade.ScaleType, shade.ImageColor3, shade.ImageTransparency = Enum.ScaleType.Stretch, Color3.new(0, 0, 0), 0.8
		local slip = ui.image(sheet, "Pitch", Assets.hud.slip, x, 740, w, 80)
		slip.ScaleType, slip.Rotation = Enum.ScaleType.Stretch, -0.6
		ui.image(slip, "Pin", Assets.hud.pinRed, 16, -12, 46, 46)
		local words = center(PaperUI.loud(ui.words(slip, "Words", pitch .. "  " .. worth, 100, 8, w - 140, 64, 48))) -- right of the holes and red line
		PaperUI.fitWords(words, w - 140)
	end
	if climbs then ChanceBar.draw(ui, sheet, "PageChance", selected, misses, 0, 0, 628, 68).Position = UDim2.fromOffset(pitch and 872 or 532, 460 + listHeight) end
	if costsPaper then
		local allowed = ctx.profile.chests ~= nil and balance >= selected.cost and (not busy or panel.retry)
		local label = busy and (panel.retry and "Retry this opening" or "Opening") or "Spend " .. paperValue(selected.cost)
		payment(ui, sheet, "ConfirmPaper", "paper", label, 201, 835, 615, 96, allowed, function() open(ctx, "paper") end, 43)
		local status = panel.retry and (game.Players.LocalPlayer:GetAttribute("MenuMessage") or "Still waiting. You can retry.")
			or balance < selected.cost and "Need " .. paperValue(selected.cost - balance) .. " more."
		if status then
			local text = center(ui.words(sheet, "Status", status, 839, 839, 590, 83, 34))
			text.TextWrapped = true
		end
	elseif robux then
		local practice = ctx.profile.mock == true and not Prices.live
		local key = "chest_" .. selected.id
		local price = Prices.robux("chest_" .. selected.id, selected.robux)
		local ready = panel.boughtAt == nil and not busy and Chests.purchaseLabel(ctx.profile, key, price) ~= nil
		-- Robux's own symbol and the price, no words (Alan 2026-12-20)
		hops(ui, payment(ui, sheet, "ConfirmRobux", "robux", PaperUI.commas(price), 266, 843, 478, 100, ready, function() askRobux(ctx, key) end, 62), ready)
		local help = practice and "Studio practice. No Robux are spent." or "Roblox shows the final price before purchase."
		if panel.boughtAt ~= nil then help = game.Players.LocalPlayer:GetAttribute("MenuMessage") or "Waiting for the purchase. Back returns to the chests." end
		if not yours then center(ui.words(sheet, "Status", help, 853, 842, 593, 98, 32)).TextWrapped = true end
	end
	if yours then
		local label = busy and (panel.retry and "Retry opening" or "Opening") or yours == "earned" and "Open earned (" .. earned .. ")" or "Open purchased (" .. bought .. ")"
		action(ui, sheet, "OpenYours", label, robux and 853 or 547, 846, 593, 92, not busy or panel.retry, function() open(ctx, yours) end)
	end
end

local function progressPage(ctx, sheet)
	local ui = ctx.ui
	backButton(ctx, sheet, 160)
	center(PaperUI.loud(ui.words(sheet, "GoalsTitle", "Earn treasure chests", 448, 132, 829, 76, 53)))
	center(ui.words(sheet, "GoalsNote", "Play a match each day to open your free gift.", 216, 232, 1237, 59, 40))
	local streak = ctx.profile.dailyGift
	for i = 1, #Daily.rewards // 7 do -- the chest closing each week of the 28 days
		local base = Daily.rewards[i * 7].chest
		local y = 316 + (i - 1) * 85
		chestPicture(ui, sheet, Looks.chest(base), 196, y, 132, 82, base.."Picture")
		ui.words(sheet, base.."Rule", "Day " .. i * 7, 381, y + 10, 350, 62, 40)
		PaperUI.loud(ui.words(sheet, base.."Reward", Chests.baseName(Looks.chest(base)) .. " chest", 800, y + 10, 570, 62, 43))
	end
	local day = streak and Rules.dailyGiftDay(streak, Rules.giftToday(streak, require(Root.Shared.DevClock).now(), game.Players.LocalPlayer:GetAttribute("DayOffset"))) or 1
	center(ui.words(sheet, "Streak", "Day " .. day .. " of 28. A missed day can be saved.", 190, 666, 1289, 62, 37))
	center(ui.words(sheet, "Mission", "Daily and weekly missions earn chests too. Open Missions from the main menu.", 115, 761, 1440, 70, 38))
end

function Chests.draw(ctx)
	Opening.prepare(ctx.state.chestPanel.selected)
	local ui = ctx.ui
	local dim = ui.instance(ctx.side.Parent, "ChestCover", "TextButton")
	dim.Text, dim.AutoButtonColor, dim.BorderSizePixel = "", false, 0
	dim.BackgroundColor3, dim.BackgroundTransparency = Color3.fromRGB(32, 28, 24), 0.32
	dim.Position, dim.Size, dim.ZIndex = UDim2.fromOffset(-1920, -1080), UDim2.fromOffset(5760, 3240), 20
	local sheet = ui.image(dim, "ChestSheet", Assets.hangarShelf.statsWide, 1920 + 102, 1080 + 13, 1716, 1054)
	sheet.ScaleType = Enum.ScaleType.Stretch
	local page = ctx.state.chestPanel.page
	if page == "progress" then
		progressPage(ctx, sheet)
	elseif page == "buy" or page == "robux" or page == "odds" then
		oddsPage(ctx, sheet)
		return
	else
		chestShelf(ctx, sheet)
	end
	ui.button(sheet, "CloseChest", Assets.mainmenu.boxRed, "X", 1531, 131, 87, 87, 1, function()
		ctx.state.chestPanel = nil
		ctx.render()
	end, 50)
end

return Chests
