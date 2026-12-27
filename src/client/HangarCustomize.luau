-- The Hangar's Customize screen: an open school binder (Alan's pick 2026-10-20: assets/references/ui-concepts/
-- hangar-customize-b.png). Index tabs down its edge pick a category, the left page shows the plane (the Gear page shows
-- its numbered mounts), the right page holds the cards, and the stat sheet and Save sit beside it.
-- Categories are a list so it can grow: skins, trails and part skins later are one more TABS row plus their page.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Root = game.ReplicatedStorage.FlyFightPaper
local Schema = require(Root.Shared.ProfileSchema)
local CombatRules = require(Root.Shared.CombatRules)
local Assets = require(Root.Shared.UIAssets)
local CommerceRules = require(Root.Shared.CommerceRules)
local Deals = require(script.Parent.Deals)
local Prices = require(Root.Shared.RobuxPrices) -- Roblox's price for this player
local Art, Binder = Assets.hangar, Assets.hangarShelf
local Looks = require(Root.Shared.LooksRules)
local PaperUI = require(script.Parent.PaperUI)
local PlaneLooks = require(script.Parent.PlaneLooks)
local Chests = require(script.Parent.HangarChests)
local Capsule = require(Root.Shared.Capsule)
local BetaWelcome = require(script.Parent.BetaWelcome)
local PartBuyNote = require(script.Parent.PartBuyNote)
local ProfileCard = require(script.Parent.ProfileCard)
local ScreenFit = require(script.Parent.ScreenFit)
local Customize = {}

-- slot = the build part it edits; Gear is the weapons (Alan 2026-10-20). Tints follow the concept's tabs.
Customize.TABS = {
	{ slot = "body", label = "Body", tint = Color3.fromRGB(255, 215, 60) },
	{ slot = "nose", label = "Nose", tint = Color3.fromRGB(240, 110, 130) },
	{ slot = "wings", label = "Wings", tint = Color3.fromRGB(175, 130, 220) },
	{ slot = "tail", label = "Tail", tint = Color3.fromRGB(90, 150, 230) },
	{ slot = "weapons", label = "Gear", tint = Color3.fromRGB(110, 190, 100) },
	{ slot = "boost", label = "Boost", tint = Color3.fromRGB(245, 150, 60) },
	-- Skins and Trails (Alan 2026-11-13): how the plane looks. Each plane wears its own (Alan 2026-12-19).
	{ slot = "skin", label = "Skins", tint = Color3.fromRGB(70, 195, 185) },
	{ slot = "trail", label = "Trails", tint = Color3.fromRGB(225, 95, 85) },
}

-- Binder layout (sheet pixels): the two halves meet at the rings; the plane photo fills the left page.
local BINDER_X, BINDER_Y, PAGE_W, PAGE_H = 20, 165, 630, 920
-- Everything of the binder (title, pages, tabs, cards, plane) is drawn this much smaller, from the sheet's top left,
-- so the stats paper beside it can be bigger (Alan 2026-11-09). The stats paper, Save and Fly are on the full sheet.
Customize.BINDER_SCALE = 0.95
local PHOTO = { 75, 250, 530, 635 } -- the 3D plane on the left page, above its name tape
-- ctx comes from Hangar: state, builder, draft, profile, range, dev, owned(part), choose(pick, ...),
-- placeWeapon(id), statSheet(stats, compare, x, y, w, kind, note), preview(draft, box, diagram), nameTag(...), save(fly),
-- atDesk(), api, mountColours, tryOn(pick) (the build after pick(scratch builder), or nil).
-- The stats paper: a little bigger than the 490 it was (at its own shape), right of the shrunk tabs, its bottom just
-- above Save (Alan 2026-11-10). Save and Fly sit centred under it.
local STATS_W, STATS_Y = 540, 160
local STATS_X = 1900 - STATS_W
local MID = STATS_X + STATS_W / 2
local PAPER_Y, PAPER_H = 24, 130 -- the Paper count's square (its under paper reaches about 13 past it all round), clear of the stats paper's tape
local setPaper = setmetatable({}, { __mode = "k" }) -- its holder -> set(amount)

-- A part's own Robux price, without any skip cost (CommerceRules.partRobux has the rule).
function Customize.unlockRobux(paperPrice) return CommerceRules.partBaseRobux(paperPrice) end
local LOCKED_TINT = Color3.fromRGB(175, 170, 165) -- a locked card: the same paper, greyed

-- A padlock drawn in ink (a shackle ring over a rounded body), `h` tall, its top left at (x, y).
local function padlock(ui, parent, x, y, h)
	local w = h * 0.8
	local shackle = ui.instance(parent, "LockShackle", "Frame")
	shackle.Name, shackle.BackgroundTransparency = "LockShackle", 1
	shackle.Position, shackle.Size = UDim2.fromOffset(x + w * 0.2, y), UDim2.fromOffset(w * 0.6, h * 0.6)
	local corner = shackle:FindFirstChildOfClass("UICorner") or Instance.new("UICorner", shackle)
	corner.CornerRadius = UDim.new(0.5, 0)
	local ring = shackle:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
	ring.Thickness, ring.Color, ring.Parent = math.max(3, h * 0.12), PaperUI.INK, shackle
	shackle.Parent = parent
	local body = ui.instance(parent, "LockBody", "Frame")
	body.Name, body.BackgroundColor3, body.BorderSizePixel = "LockBody", PaperUI.INK, 0
	body.Position, body.Size = UDim2.fromOffset(x, y + h * 0.38), UDim2.fromOffset(w, h * 0.62)
	local corner = body:FindFirstChildOfClass("UICorner") or Instance.new("UICorner", body)
	corner.CornerRadius = UDim.new(0.2, 0)
	body.Parent = parent
end

local function capFor(label)
	return label:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint", label)
end

-- The divider and the cards share a tint. The printed heading also identifies the tier in grayscale.
local TIERS = {
	{ id = "common", label = "Common", tint = Color3.fromRGB(236, 235, 213) },
	{ id = "rare", label = "Rare", tint = Color3.fromRGB(155, 218, 250) },
	{ id = "legendary", label = "Legendary", tint = Color3.fromRGB(255, 195, 105) },
	{ id = "mythical", label = "Mythical", tint = Color3.fromRGB(219, 169, 246) },
	-- Secret (Alan 2026-12-10): never sold, in no chest. Dark paper, the one dark group: it is hidden, not good news.
	{ id = "secret", label = "Secret", tint = Color3.fromRGB(96, 88, 124) },
}
-- A Secret skin you don't own shows nothing of itself: no name, a crayon drawing of its shape in place of the plane
-- photo (Hangar's preview, `mystery`), its line for a price.
local function hidden(ctx, item) return item.tier == "secret" and not (ctx.profile and ctx.profile.looks and ctx.profile.looks.owned[item.id] == true) end
-- A rarity's card tint (FoldCam's box wears the binder's cards).
function Customize.tint(tier)
	for _, each in TIERS do if each.id == tier then return each.tint end end
	return TIERS[1].tint
end
local function collectionLayout(slot, ctx)
	local catalog = slot == "skin" and Looks.config().skins or Looks.config().trails
	local cards, dividers, top = {}, {}, 10
	for _, tier in TIERS do
		local count = 0
		for _, entry in catalog do
			local item = Looks.item(entry.id)
			if item.tier ~= tier.id or (slot == "trail" and hidden(ctx, item)) then continue end -- a Secret's trail is not on the page until it is yours
			if count == 0 then table.insert(dividers, { tier = tier, y = top }); top += 66 end
			table.insert(cards, { item = item, tint = tier.tint, x = 14 + count % 2 * 272, y = top + math.floor(count / 2) * 126 })
			count += 1
		end
		if count > 0 then top += math.ceil(count / 2) * 126 + 10 end
	end
	return cards, dividers, top
end
-- An unowned Secret skin picked (the "???" card): the beta time capsule's goals in the stats paper's place, on the
-- welcome's own sheet (BetaWelcome; docs/decisions/2026-12-12-time-capsule.md), made again only when a goal moves.
local function capsuleSheet(ctx, stacked)
	local state = ctx.profile and ctx.profile.capsule
	local rows, done = Capsule.progress(state)
	local w, h = BetaWelcome.SHEET_W, BetaWelcome.SHEET_H
	-- A phone: the whole sheet's writing came out 7 px tall there, so it gets the short list (the goals only, in big
	-- writing) on a paper as big as the screen has room for (Alan 2026-12-12: "it needs to be legible ... make the
	-- note a lot bigger and move the save loadout button down"): from the top of the screen, from the binder's tabs
	-- (the picked one ends at 1360) to the screen's edge (a wide phone has room right of the 1920 sheet), down to where Save
	-- loadout can still fit under it. stacked: a second button sits under Save (the desk, the Range), so Save stays.
	local phone = PaperUI.isPhone()
	local view = ScreenFit.view()
	local spare = phone and math.max(0, (view.X / math.min(view.X / 1920, view.Y / 1080) - 1920) / 2) or 0
	local top, bottom = phone and 10 or STATS_Y, (phone and not stacked) and 930 or 780
	local s = math.min((phone and 535 + spare or STATS_W) / w, (bottom - top) / h) -- (a PC: as wide as the stats paper)
	local saveY = math.max(790, top + h * s + 10) -- Save loadout's place (790), or under a taller paper
	local key = tostring(Capsule.earned(state)) .. tostring(phone) .. s
	for _, row in rows do key ..= "," .. row.have end
	local holder = ctx.ui.instance(ctx.side, "CapsuleSheet", "Frame") -- (the unshrunk sheet, where the stats paper is)
	if holder:GetAttribute("Key") == key then return saveY end
	holder:SetAttribute("Key", key)
	holder:ClearAllChildren()
	holder.BackgroundTransparency, holder.ZIndex = 1, 2
	-- Against the right edge: this sheet's paper fills its picture, so centred it would touch the binder's tabs.
	holder.Position, holder.Size = UDim2.fromOffset(STATS_X + STATS_W + spare - w * s, top), UDim2.fromOffset(w * s, h * s)
	local sheet = BetaWelcome.capsuleSheet(ctx.profile, Capsule.earned(state) and { phone and "All " .. #rows .. " done!" or "All " .. #rows .. " done! It's sealed in your hangar." }
		or { done .. " of " .. #rows .. " done." }, phone)
	local scale = Instance.new("UIScale")
	scale.Scale, scale.Parent = s, sheet
	sheet.Rotation, sheet.Parent = 1.2, holder
	return saveY
end
-- What you own, and what the open plane (ctx.plane, its key in looks.worn) wears.
local function saved(ctx)
	local looks = ctx.profile and ctx.profile.looks
	local skin, trail = Looks.worn(looks, ctx.plane)
	return { owned = looks and looks.owned or {}, skin = skin, trail = trail }
end
local function ownsLook(ctx, id) return saved(ctx).owned[id] == true end
local function bundledWith(id) -- a matching trail comes with its skin
	for _, entry in Looks.config().skins do if entry.trail == id then return Looks.item(entry.id) end end
	return nil
end
-- The skin the plane photo wears: the card being tried on, else the one this plane wears.
function Customize.shownSkin(ctx)
	local trying = ctx.state.tryLook
	if trying and trying.kind == "skin" then return trying.id end
	local id = Looks.flown(ctx.profile and ctx.profile.looks, ctx.plane)
	if ctx.state.slot ~= "skin" and ctx.state.slot ~= "trail" and PlaneLooks.devSkin ~= nil then id = PlaneLooks.devSkin end
	return id ~= "" and id or nil
end

local function lookCards(content, ctx)
	local state, image, words, button = ctx.state, ctx.ui.image, ctx.ui.words, ctx.ui.button
	local slot = state.slot
	local on = saved(ctx)[slot] or ""
	local list, dividers, height = collectionLayout(slot, ctx)
	-- The cards' own scrolling window (Roblox's ScrollingFrame), 14 wider all round than the cards for the try-on ring.
	-- A redraw (every click) keeps its place: CanvasPosition is in screen pixels (as ShopScreen), stored as read.
	local page = ctx.ui.instance(content, "Looks", "ScrollingFrame")
	local previousSlot = page:GetAttribute("LookSlot")
	state.lookScroll = state.lookScroll or {}
	if previousSlot and previousSlot ~= slot then state.lookScroll[previousSlot] = page.CanvasPosition.Y end
	page.Name, page.BackgroundTransparency, page.BorderSizePixel = "Looks", 1, 0
	local top = 222 -- the cards start where Gear's do (the chests moved to the main menu's board, Alan 2026-12-04)
	page.Position, page.Size = UDim2.fromOffset(686, top), UDim2.fromOffset(580, 874 - top)
	page.CanvasSize = UDim2.fromOffset(0, height + 8)
	page.ScrollingDirection, page.ElasticBehavior = Enum.ScrollingDirection.Y, Enum.ElasticBehavior.Never
	page.ScrollBarThickness, page.ScrollBarImageColor3 = 10, PaperUI.INK
	page.Parent, content = content, page
	page.ZIndex = 2
	local focusY
	for _, row in dividers do
		local strip = image(page, "Divider_" .. row.tier.id, Assets.ingame.tapeLabel, 12, row.y, 542, 57)
		strip.ScaleType, strip.ImageColor3 = Enum.ScaleType.Stretch, row.tier.tint
		local heading = PaperUI.loud(words(strip, "Heading", row.tier.label, 38, 7, 464, 41, 38))
		heading.TextXAlignment = Enum.TextXAlignment.Center
	end
	for _, row in list do
		local item, x, y = row.item, row.x, row.y
		if state.focusLook == item.id then focusY = y end
		local worn = item.id == on
		local card = button(content, item.id, worn and Art.cardSelectedWide or Art.cardWide, "", x, y, 262, 120, 0, function()
			game.Players.LocalPlayer:SetAttribute("MenuMessage", nil)
			state.tryLook = item
			ctx.render()
		end)
		if state.tryLook == item then
			local ring = image(content, "Trying", Binder.outline, x - 14, y - 14, 290, 148)
			ring.ScaleType, ring.SliceCenter, ring.SliceScale, ring.ZIndex = Enum.ScaleType.Slice, Rect.new(48, 48, 432, 432), 0.5, 3
		end
		-- Inside the card picture's paper (9-87% across, 10-88% down), as the other cards.
		local name = PaperUI.loud(words(card, "Name", hidden(ctx, item) and "???" or item.name, 24, 17, 204, 42, 35))
		name.TextScaled = true
		local locked = not ownsLook(ctx, item.id)
		card.ImageColor3 = locked and row.tint:Lerp(LOCKED_TINT, 0.64) or row.tint
		local matching = slot == "trail" and not item.sold and bundledWith(item.id)
		-- The hidden Secret's card carries the time capsule's count, so the page shows progress before the card is picked
		-- (Alan 2026-12-12: after "All goals done" the Secret group looked the same); picking it shows the goals. A phone's earned line is short: the long one shrank to 7 px there.
		local capsule = hidden(ctx, item) and ctx.profile and ctx.profile.capsule
		local _, goalsDone = Capsule.progress(capsule or nil)
		local status = hidden(ctx, item) and (Capsule.earned(capsule or nil) and (PaperUI.isPhone() and "Earned!" or "Earned! Opens at release") or goalsDone .. " of " .. #Capsule.GOALS .. " goals done")
			or worn and "Wearing" or state.tryLook == item and (slot == "trail" and "Preview" or "Trying it on") or ownsLook(ctx, item.id) and "Owned"
			or item.pendingSkin and ("Soon with " .. item.pendingSkin) or matching and "Comes with " .. matching.name
			or item.tier == "secret" and "Secret" or "In chests"
		if locked then padlock(ctx.ui, card, 26, 74, 27) end
		local line = words(card, "Status", status, locked and 53 or 24, 72, locked and 175 or 204, 34, 30)
		line.TextScaled = true
		for _, label in { name, line } do
			local cap = capFor(label)
			cap.MaxTextSize = PaperUI.isPhone() and 40 or 30
		end
	end
	if slot ~= previousSlot then
		page:SetAttribute("LookSlot",slot)
		page.CanvasPosition = Vector2.new(0, state.lookScroll[slot] or 0)
	end
	if not previousSlot then
		page:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			state.lookScroll[page:GetAttribute("LookSlot")] = page.CanvasPosition.Y
		end)
	end
	if focusY then
		state.focusLook = nil
		task.defer(function()
			if page.Parent and page:GetAttribute("LookSlot") == slot then
				local scale = page.AbsoluteSize.Y / page.Size.Y.Offset
				page.CanvasPosition = Vector2.new(0, math.max(0, focusY - 210) * scale)
			end
		end)
	end
end

-- Under the cards: what the look is, then Wear / Buy / Unlock now and Cancel, or Take off. Returns the note line.
local function lookControls(content, ctx, about)
	local state, button, kind, item = ctx.state, ctx.ui.button, ctx.state.slot, ctx.state.tryLook
	local player = game.Players.LocalPlayer
	local function wear(id) -- each plane keeps one skin and one trail; change just this one, on this plane
		ctx.api.action:FireServer("wearLook", { kind = kind, id = id, planes = { ctx.plane } })
		if PlaneLooks.devSkin ~= nil then PlaneLooks.setDevSkin(nil) end
		if player:GetAttribute("DevTrail") ~= nil then player:SetAttribute("DevTrail", nil) end
		-- Keep the selected preview on screen while the server confirms Wear.
		if id == "" then state.tryLook = nil end
		ctx.render()
	end
	if kind == "trail" then
		about(item and item.name or "Choose a trail to see it behind your plane.")
	elseif item and hidden(ctx, item) then
		about("A Secret skin. Not sold, not in any chest.")
	elseif item then
		local trail = item.trail and Looks.item(item.trail)
		about(item.name .. (trail and " comes with " .. trail.name .. "." or " changes the look of this plane."))
	else
		about("Choose a skin to see it on your plane.")
	end
	if not item then
		if saved(ctx)[kind] ~= "" then
			button(content, "TakeOff", Art.buttonRed, "Take off", 840, 980, 260, 70, -1, function() wear("") end, 46)
		end
		return nil
	end
	local function cancel(x, y, w, h, size)
		button(content, "CancelTry", Art.buttonRed, "Cancel", x, y, w, h, -1, function()
			state.tryLook = nil
			ctx.render()
		end, size)
	end
	if item.id == saved(ctx)[kind] and PlaneLooks.devSkin == nil and player:GetAttribute("DevTrail") == nil then
		cancel(995, 980, 240, 70, 40)
		button(content, "TakeOff", Art.buttonRed, "Take off", 735, 980, 240, 70, -1, function() wear("") end, 42)
		return item.name .. " is equipped."
	elseif ownsLook(ctx, item.id) then
		cancel(995, 980, 240, 70, 40)
		button(content, "WearLook", Art.buttonGreen, "Wear", 735, 980, 240, 70, -1, function() wear(item.id) end, 46)
		-- One line at full size, as the line for a look you don't own (below): with the name in front it wrapped and
		-- shrank (Alan 2026-12-07: "cramped"); the ringed card already says which look.
		return "Yours. Wear puts it on this plane."
	end
	if item.pendingSkin then
		cancel(995, 980, 240, 70, 40)
		return "Coming with " .. item.pendingSkin .. "."
	end
	if item.tier == "secret" then -- nothing to buy and no chest to find it in: its line, and Cancel
		cancel(865, 980, 240, 70, 40)
		return "Comes in your beta time capsule." -- (while the beta runs; the skin's own `line` is for after it)
	end
	local skin = kind == "trail" and bundledWith(item.id)
	if skin then
		cancel(995, 980, 240, 70, 40)
		button(content, "SeeSkin", Art.buttonGreen, "See skin", 735, 980, 240, 70, -1, function()
			player:SetAttribute("MenuMessage", nil)
			state.slot, state.tryLook, state.focusLook, state.turn = "skin", skin, skin.id, true
			ctx.render()
		end, 42)
		return "Included with " .. skin.name .. "."
	end
	-- Not yours: two ways to get it (Alan 2026-12-05, docs/decisions/2026-12-05-looks-robux-or-chests-emotes-earned.md):
	-- chests are the Paper route (yellow, like a part's Paper button), Robux picks this exact look now. The row sits
	-- where a part's Paper / Robux / Cancel row does.
	button(content, "FindChest", Assets.mainmenu.strip.yellow, "Find in chests", 695, 978, 252, 76, -1, function()
		Chests.show(ctx, item.tier, kind)
	end, 36) -- lettered like Cancel beside it; the strip is wider than a part's Paper button to hold it
	local price = Deals.price(item.id) -- (a weekly deal costs the same here as in the shop)
	ctx.ui.robuxButton(content, "BuyLook", 955, 978, 136, 76, "", price, 38, function()
		ctx.api.action:FireServer(ctx.profile.mock == true and Prices.buyAction or "buyProduct", Deals.buyKey(item.id))
	end)
	cancel(1099, 978, 136, 76, 36)
	local trail = item.trail and Looks.item(item.trail)
	-- One line that fits the tape at full size (about 37 letters); the buttons under it already say how to get it.
	if Deals.on(item.id) then return "This week's deal: " .. price .. ", usually " .. select(2, Deals.price(item.id)) .. "." end
	return trail and "Comes with the " .. trail.name .. " trail." or "In chests, or pick it now with Robux."
end

function Customize.draw(content, ctx)
	local image, words, button = ctx.ui.image, ctx.ui.words, ctx.ui.button
	local state, builder, draft = ctx.state, ctx.builder, ctx.draft
	Chests.receive(ctx)
	local title = image(content, "TitleTape", Assets.ingame.tapeLabel, 400, 21, 900, 123) -- the tape's own shape
	PaperUI.loud(words(title, "Label", ctx.classes and "Skins & trails" or ctx.range and "Range Customize" or "Customize", 0, 0, 900, 123, ctx.range and 72 or 88)).TextXAlignment = Enum.TextXAlignment.Center

	-- Your Paper, at the top right over the stats paper (Alan 2026-12-14: spot A, the main menu profile card's own square).
	-- Not in the Range: nothing is bought there.
	if not ctx.range then
		local holder, new = ctx.ui.instance(ctx.side, "PaperCount", "Frame")
		if new then
			holder.BackgroundTransparency = 1
			local w = PAPER_H * ProfileCard.PAPER_SHAPE
			holder.Size = UDim2.fromOffset(w, PAPER_H)
			setPaper[holder] = ProfileCard.paperSquare(holder, w)
		end
		-- (a phone's Back has the corner: your Paper stands left of it; its under paper reaches 13 past it)
		local x = MID - holder.Size.X.Offset / 2
		holder.Position = UDim2.fromOffset(ctx.corner and math.min(x, ctx.corner - 62 - holder.Size.X.Offset) or x, PAPER_Y)
		setPaper[holder](Players.LocalPlayer:GetAttribute("Paper") or ctx.profile and ctx.profile.paper or 0)
	end
	-- Index tabs first so they tuck under the right page; the picked one sticks out further.
	for i, tab in Customize.TABS do
		if ctx.classes and tab.slot ~= "skin" and tab.slot ~= "trail" then continue end
		local picked = tab.slot == state.slot
		local t = button(content, "Tab" .. tab.slot, Binder.indexTab, tab.label, BINDER_X + 2 * PAGE_W - 80 + (picked and 30 or 0), 225 + (i - 1) * 100, 200, 88, 0,
			function()
				if tab.slot == state.slot then return end
				state.turn = true
				state.slot, state.trying, state.tryLook = tab.slot, nil, nil
				ctx.render()
			end, PaperUI.isPhone() and 50 or 40)
		t.ImageColor3, t.ZIndex = tab.tint, 0
		t.Label.Position, t.Label.Size = UDim2.fromOffset(80, 0), UDim2.new(1, -80, 1, 0)
	end
	-- The Range's binder is pink (its builds are a separate set).
	local white = Color3.new(1, 1, 1)
	local tints = ctx.range and { Color3.fromRGB(255, 175, 200), Color3.fromRGB(255, 222, 230) } or { white, white }
	local binderTint = tints[2] -- the right page's (the page that turns)
	for i, half in { Binder.binderLeft, Binder.binderRight } do
		local page = image(content, "Binder" .. i, half, BINDER_X + (i - 1) * PAGE_W, BINDER_Y, PAGE_W, PAGE_H)
		page.ScaleType, page.ImageColor3 = Enum.ScaleType.Stretch, tints[i]
	end
	-- The right page takes the clicks that land on it: a picture lets them through, so a click on the page beside the
	-- cards turned the tab tucked under it (Alan 2026-11-13: tabs "click on and off"). Cards drawn after sit on top.
	local catch = ctx.ui.instance(content, "PageCatch", "TextButton")
	catch.Name, catch.Text, catch.BackgroundTransparency, catch.AutoButtonColor = "PageCatch", "", 1, false
	catch.Position, catch.Size, catch.Parent = UDim2.fromOffset(BINDER_X + PAGE_W, BINDER_Y), UDim2.fromOffset(PAGE_W, PAGE_H), content

	-- Right page: the cards, 2 across and 3 down. Gear (ten weapons, Alan 2026-11-08: all on one page) has 5 rows of
	-- shorter cards, with what the weapon does in the box under them.
	local looks = state.slot == "skin" or state.slot == "trail"
	local definitions = looks and {} or ctx.catalog.structuresBySlot[state.slot] or (state.slot == "weapons" and ctx.catalog.weapons) or ctx.catalog.utilities
	local gear = state.slot == "weapons"
	if looks then
		lookCards(content, ctx)
	end
	local cardH, top = gear and 120 or 205, gear and 236 or 245 -- gear cards start where the others do, inside the page
	local player = game.Players.LocalPlayer
	local level = player:GetAttribute("Level") or 1
	for i, part in definitions do
		local owned = ctx.owned(part)
		-- Locked (Alan 2026-11-12: nothing said so at a glance): above your level, so the card is greyed with a padlock
		-- and its level; a part you can buy shows its Paper price instead.
		local locked = not owned and level < part.min_level
		local equipped = draft[state.slot] == part.id or draft.utility == part.id and state.slot == "boost"
			or state.slot == "weapons" and table.find(draft.weapon_mounts, part.id) ~= nil
		local x, y = 700 + (i - 1) % 2 * 272, top + math.floor((i - 1) / 2) * (cardH + (gear and 6 or 10))
		-- Gear that can't go on this plane at all right now: a crayon X and why, so a kid sees what to change (note 21).
		local blocked = state.slot == "weapons" and owned and not equipped and select(2, builder:findPlace(part.id, state.mount))
		-- Clicking a card tries it on (Alan 2026-10-21): the plane and the numbers show it against what you have on now,
		-- and Select puts it on. The card you already have on stops trying. Gear you own skips that (Alan 2026-10-21):
		-- pick a spot number, click the gear, it goes on.
		-- The card at this page's card shape (gear cards are wide and short), so it never stretches.
		local art = gear and (equipped and Art.cardSelectedWide or Art.cardWide) or (equipped and Art.cardSelectedSquare or Art.cardSquare)
		local card = button(content, part.id, art, "", x, y, 262, cardH, 0, function()
			player:SetAttribute("MenuMessage", nil) -- the last buy's reply is about another card (Alan 2026-11-12)
			if blocked or state.slot == "weapons" and owned then -- blocked: says why not
				state.trying = nil
				ctx.choose(function() return ctx.placeWeapon(part.id) end)
				return
			end
			local here = state.slot == "weapons" and draft.weapon_mounts[math.min(state.mount, ctx.catalog:get(draft.body).mount_count)] == part.id
				or state.slot ~= "weapons" and equipped
			state.trying, builder.message = not here and part or nil, ""
			ctx.render()
		end)
		if state.trying == part then
			local ring = image(content, "Trying", Binder.outline, x - 14, y - 14, 290, cardH + 28)
			ring.ScaleType, ring.SliceCenter, ring.SliceScale, ring.ZIndex = Enum.ScaleType.Slice, Rect.new(48, 48, 432, 432), 0.5, 3
		end
		-- Words stay inside every card picture's paper, the yellow picked border included: 9-87% across, 10-88% down
		-- (Alan 2026-11-09: "Paper Pellet Gun" ran off its card). IN = that box on this card.
		local IN = { x = 24, y = math.floor(cardH * 0.1), w = 204, h = math.floor(cardH * 0.78) }
		local name = PaperUI.loud(words(card, "Name", part.name, IN.x, IN.y, IN.w, 80, 34))
		name.TextWrapped, name.TextYAlignment = true, Enum.TextYAlignment.Top
		card.ImageColor3 = locked and LOCKED_TINT or white
		local detail = state.trying == part and "Trying it on" or owned and (equipped and "Equipped" or ctx.range and not ctx.catalog:owns(ctx.profile.ownership, part.id, level) and "Range only" or "Owned")
			or locked and string.format("Level %d", part.min_level) or string.format("%s Paper", PaperUI.commas(part.paper_price))
		-- The status words, with the padlock in front when locked.
		local function status(sx, sy, sw, sh, size)
			if locked and state.trying ~= part then
				padlock(ctx.ui, card, sx, sy + 2, size * 0.9)
				sx, sw = sx + size * 0.9, sw - size * 0.9
			end
			local label = words(card, "Status", detail, sx, sy, sw, sh, size)
			return label
		end
		if state.slot == "weapons" then
			-- Pips for how hard one shot hits (Alan); damage a second and the rest are in the box under the cards.
			name.Size, name.TextWrapped, name.TextScaled = UDim2.fromOffset(IN.w, 32), false, true -- long names shrink to one line
			capFor(name).MaxTextSize = 30
			-- A slimmer Hit row so the size-and-weight line under it can be bigger (Alan 2026-11-12: card words too small).
			words(card, "HitLabel", "Hit", IN.x, IN.y + 31, 40, 22, 20)
			local hit = ctx.catalog.hitRating(part)
			for k = 1, 5 do image(card, "Hit" .. k, k <= hit and Art.bar.red or Art.bar.empty, IN.x + 38 + (k - 1) * 24, IN.y + 33, 20, 18) end
			-- Owned or equipped (the yellow card says which): just its size and weight, big enough to read.
			if owned and state.trying ~= part then
				detail = string.format("%s, weight %d%s", part.class, part.capacity, detail == "Range only" and ". Range only" or "")
			end
			if blocked then
				detail = blocked
				for _, angle in { 37, -37 } do
					local stroke = ctx.ui.instance(card, "CrayonX" .. angle, "Frame")
					stroke.AnchorPoint, stroke.Position = Vector2.new(.5, .5), UDim2.fromScale(.5, .5)
					stroke.Size, stroke.Rotation, stroke.ZIndex = UDim2.fromOffset(290, 12), angle, 5
					stroke.BackgroundColor3, stroke.BackgroundTransparency, stroke.BorderSizePixel = Color3.fromRGB(215, 35, 45), .15, 0
					local corner = stroke:FindFirstChildOfClass("UICorner") or Instance.new("UICorner", stroke)
					corner.CornerRadius = UDim.new(.5, 0)
					stroke.Parent = card
				end
			end
			local line = status(IN.x, IN.y + 54, IN.w, IN.h - 54, 34)
			line.TextWrapped, line.TextScaled = true, true
			capFor(line).MaxTextSize = 34
			line.TextColor3, line.ZIndex = blocked and Color3.fromRGB(190, 20, 30) or PaperUI.INK, blocked and 6 or 1
		elseif state.slot == "boost" then
			-- What each booster does (Alan 2026-10-21: three boosters looked the same).
			name.Size, name.TextWrapped, name.TextScaled = UDim2.fromOffset(IN.w, 40), false, true
			capFor(name).MaxTextSize = 32
			local boost = words(card, "Boost", string.format("+%d%% speed for %d seconds", math.round((part.speed_factor - 1) * 100), part.boost_seconds), IN.x, IN.y + 44, IN.w, 60, 24)
			boost.TextWrapped = true
			local info = status(IN.x, IN.y + 108, IN.w, IN.h - 108, 30)
			info.TextWrapped = true
		else
			local info = status(IN.x, IN.y + 92, IN.w, IN.h - 92, 46)
			info.TextWrapped, info.TextYAlignment = true, Enum.TextYAlignment.Top
		end
		-- Phones: the card's words were 7-12 points; each grows as big as its box allows. (The binder is redrawn on
		-- every change, so this reads the screen size each time instead of PaperUI.phone's watcher.)
		if PaperUI.isPhone() then
			for _, label in card:GetChildren() do
				if label:IsA("TextLabel") then
					local cap = label:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
					cap.MaxTextSize, cap.Parent = label.Name == "Name" and 44 or 32, label
					label.TextScaled = true
				end
			end
		end
	end

	-- Switching tabs turns the page (Alan 2026-10-21): the old right page folds over toward the rings while the new
	-- cards show underneath.
	if state.turn then
		state.turn = nil
		local page = PaperUI.image(content, "PageTurn", Binder.binderRight, 0, 0, PAGE_W, PAGE_H)
		page.ScaleType, page.ZIndex, page.AnchorPoint, page.ImageColor3 = Enum.ScaleType.Stretch, 8, Vector2.new(0, 0.5), binderTint
		page.Position = UDim2.fromOffset(BINDER_X + PAGE_W, BINDER_Y + PAGE_H / 2)
		local fold = TweenService:Create(page, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Size = UDim2.fromOffset(0, PAGE_H), ImageColor3 = Color3.fromRGB(150, 140, 120) })
		fold.Completed:Connect(function() page:Destroy() end)
		fold:Play()
	end

	-- Left page: the build's name, then the plane (the Gear page: a still diagram with a numbered tag on every mount).
	local diagram = state.slot == "weapons" and not state.trying
	if ctx.classes then
		local tape = image(content, "NameTape", Assets.ingame.tapeLabel, 115, 905, 450, 61)
		local name = words(tape, "BuildName", state.builds[state.preset].name, 30, 0, 390, 61, 40)
		tape.ZIndex = 3
		name.TextXAlignment = Enum.TextXAlignment.Center
	else
		ctx.nameTag(content, 115, 905, 450, 61, PaperUI.isPhone() and 50 or 40)
	end
	-- The plane as it would be with the card you're trying on: the same move Select makes, on a scratch copy, also for a
	-- part you don't own yet. (Just swapping a Swift or Racing Fold in kept gear it can't carry, so it had no stats and
	-- the sheet showed your own: a playtester, 2026-12-19.) A gun with no place to go is swapped in for the picture.
	local candidate = nil
	if state.trying then
		local part = state.trying
		candidate = ctx.tryOn(function(scratch)
			if state.slot == "weapons" then return scratch:placeWeapon(part.id, state.mount)
			elseif state.slot == "boost" then return scratch:selectUtility(part.id)
			else return scratch:selectStructure(state.slot, part.id) end
		end, not ctx.owned(part))
		if not candidate then
			candidate = assert(Schema.copy(draft))
			if state.slot == "weapons" then candidate.weapon_mounts[math.min(state.mount, ctx.catalog:get(candidate.body).mount_count)] = part.id
			elseif state.slot == "boost" then candidate.utility = part.id
			else
				candidate[state.slot] = part.id
				if state.slot == "body" then
					local mounts = {}
					for i = 1, part.mount_count do mounts[i] = candidate.weapon_mounts[i] or false end
					candidate.weapon_mounts = mounts
				end
			end
		end
	end
	-- An empty trail ID still opens the held, draggable chase view.
	local trail = state.slot == "trail" and (state.tryLook and state.tryLook.id or saved(ctx).trail or "") or nil
	local mystery = state.tryLook ~= nil and state.tryLook.kind == "skin" and hidden(ctx, state.tryLook) and (state.tryLook.mystery or true)
	ctx.preview(candidate or draft, PHOTO, diagram, true, nil, content, Customize.shownSkin(ctx), trail, mystery or nil)
	local valid, reason = builder:validate(draft)
	local stats = ctx.catalog:deriveStats(draft, ctx.profile.upgrades)
	local saveY = 790 -- Save loadout's top (lower under a phone's taller goals paper)
	local note = builder.message ~= "" and builder.message or (not valid and tostring(reason))
		or state.dropAsk and "You have changes you haven't saved. Click Back again to drop them."
		or game.Players.LocalPlayer:GetAttribute("MenuMessage") or (ctx.range and "Every part works here, only in the Range." or "")
	-- Bottom of the right page: Select / Cancel for a card you're trying on (Buy / Cancel for one you don't own yet), else
	-- the mount line (Gear) and the no-booster card (Boost). Trying on: each number shows its change from what you have on.
	-- Gear: what the weapon does and its numbers (catalog description), in the box under the cards (Alan 2026-11-08).
	local aboutText -- Gear: what the weapon does, drawn on the line's tape with the note (below)
	local function about(text) aboutText = text end
	if state.trying then
		local part = state.trying
		if state.slot == "weapons" then about(part.name .. ": " .. part.description) end
		ctx.statSheet(ctx.catalog:deriveStats(candidate, ctx.profile.upgrades) or stats, stats, STATS_X, STATS_Y, STATS_W, "tall")
		if ctx.owned(part) then
			note = part.name .. ": the numbers show what it changes. Select puts it on."
			button(content, "SelectPart", Art.buttonGreen, "Select", 735, 980, 240, 70, -1, function()
				state.trying = nil
				if state.slot == "weapons" then ctx.choose(function() return ctx.placeWeapon(part.id) end)
				elseif state.slot == "boost" then ctx.choose(builder.selectUtility, part.id)
				else ctx.choose(builder.selectStructure, state.slot, part.id) end
			end, 46)
		else
			local robux, base, skip = Prices.part(part, level)
			if part.paper_price == 0 then -- the free weapons: no product, they come with the level
				note = string.format("%s: free at level %d. The numbers show what it changes.", part.name, part.min_level)
			else
				-- Paper and Robux side by side, the price on each button, as the Emotes page (Alan 2026-12-05, layout A).
				-- Above your level the Paper button is greyed with a padlock and the level; Robux unlocks it now (2026-11-12).
				local locked = level < part.min_level
				-- Robux: the part plus a skip cost that falls as you level (Alan 2026-12-05), shown as its two halves; at your
				-- level the part alone, cheaper than the Paper packs it would take (Commerce.spec checks that stays true).
				note = locked and string.format("Level %d, or skip it: %s part + %s skip.", part.min_level, PaperUI.commas(base), PaperUI.commas(skip))
					or string.format("%s Paper, or Robux: cheaper than Paper packs.", PaperUI.commas(part.paper_price))
				local buyPaper = button(content, "BuyPart", Assets.mainmenu.strip.yellow, locked and "" or PaperUI.commas(part.paper_price) .. " Paper",
					695, 978, 215, 76, -1, function()
					if locked then return end
					local paper = player:GetAttribute("Paper") or 0
					if paper < part.paper_price then -- short of Paper: a pop-up with both ways to get it (Alan 2026-11-12)
						PartBuyNote.short(part, paper, function() if ctx.api.shop then ctx.api.shop() end end,
							function() ctx.api.action:FireServer("buyProduct", "part_" .. part.id) end)
					else
						ctx.api.action:FireServer("purchasePart", part.id); state.trying = nil
					end
					ctx.render()
				end, 34)
				if locked then
					buyPaper.ImageColor3, buyPaper.AutoButtonColor = LOCKED_TINT, false
					padlock(ctx.ui, buyPaper, 30, 22, 32)
					local lv = PaperUI.loud(words(buyPaper, "LockLevel", "Level " .. part.min_level, 68, 0, 140, 76, 34))
					lv.TextXAlignment = Enum.TextXAlignment.Center
				end
				ctx.ui.robuxButton(content, "UnlockNow", 922, 978, 165, 76, "", robux, 38, function()
					PartBuyNote.show(part, function() ctx.api.action:FireServer("buyProduct", "part_" .. part.id) end)
				end)
			end
		end
		button(content, "CancelTry", Art.buttonRed, "Cancel", 1099, 978, 136, 76, -1, function() state.trying = nil; ctx.render() end, 36)
	elseif mystery then
		saveY = capsuleSheet(ctx, ctx.range or ctx.atDesk())
	else
		ctx.statSheet(stats, nil, STATS_X, STATS_Y, STATS_W, "tall")
		if state.slot == "weapons" then
			local body = ctx.catalog:get(draft.body)
			-- (phones with "Faster gun on FIRE": the faster gun is the left click, FIRE; CombatService:fastFirst)
			local groups = assert(CombatRules.triggerGroups(draft, game:GetService("Players").LocalPlayer:GetAttribute("FastFirst") == true and ctx.catalog or nil))
			local m = math.min(state.mount, body.mount_count)
			local part = draft.weapon_mounts[m] and ctx.catalog:get(draft.weapon_mounts[m])
			-- Key: a coloured dot and the size word for each mount size, top-left of the photo.
			for k, size in { "light", "medium", "heavy" } do
				local dot = ctx.ui.instance(content, "MountKey" .. size, "Frame")
				dot.Position, dot.Size, dot.BackgroundColor3 = UDim2.fromOffset(PHOTO[1] + 60 + (k - 1) * 150, PHOTO[2] + 75), UDim2.fromOffset(26, 26), ctx.mountColours[size]
				dot.ZIndex = 3
				local corner = dot:FindFirstChildOfClass("UICorner") or Instance.new("UICorner",dot)
				corner.CornerRadius = UDim.new(0.5, 0)
				local edge = dot:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke",dot)
				edge.Thickness = 2
				dot.Parent = content
				words(content, "Key" .. size, size, PHOTO[1] + 93 + (k - 1) * 150, PHOTO[2] + 67, 110, 40, 34).ZIndex = 3
			end
			about(string.format("Spot %d: %s%s. %s", m, body.mount_types[m], part and (groups[m] == 1 and ", left click" or ", right click") or "",
				part and part.name .. ": " .. part.description or "Empty: pick a gear card."))
			-- In the Buy / Cancel pair's two places (Alan 2026-11-11: a Clear all for every spot, the same taped paper in red).
			button(content, "ClearMount", Art.buttonGreen, "Clear spot", 735, 980, 240, 70, -1, function() ctx.choose(builder.selectMount, state.mount, false) end, 32)
			button(content, "ClearAll", Art.buttonRed, "Clear all", 995, 980, 240, 70, -1, function() ctx.choose(builder.clearMounts) end, 32)
		elseif state.slot == "boost" then
			button(content, "NoBoost", Art.buttonRed, "No booster", 840, 980, 260, 70, -1, function() ctx.choose(builder.selectUtility, nil) end, 40)
		end
	end
	if looks then
		-- One short line on the parts pages' torn tape (Alan 2026-12-05: loose words under the cards, again): how to get
		-- or use the look, else what to do; the server's reply to a buy wins over both.
		local said
		local line = lookControls(content, ctx, function(text) said = text end)
		local reply = builder.message ~= "" and builder.message or player:GetAttribute("MenuMessage")
		note = reply or line or said or ""
	end
	local problem = builder.message ~= "" or not valid or state.dropAsk ~= nil
	local message
	if gear and (aboutText or note ~= "") then
		-- Gear: what the weapon does and the note under it on one taller torn tape in the gap between the last card row
		-- (ends 860) and the buttons (978), lettered like the parts pages' tape (Alan 2026-12-05: no loose lines).
		local tape = image(content, "GearTape", Assets.ingame.tapeLabel, 698, 856, 540, 126)
		tape.ZIndex, tape.ScaleType = 3, Enum.ScaleType.Stretch -- taller than the tape's own shape, as the tier dividers
		-- Plain ink on the light tape (design rule 3.6): the big names' heavy outline smears small words. Its own name,
		-- as nodes are reused by name between redraws and the parts pages' plate is outlined. The words' box sits inside
		-- the paper you can see, not the picture's box (its torn edges and clear margins), and the words scale down to
		-- fit it (Alan 2026-12-05: the last line hung off the tape).
		message = words(content, "GearPlate", (aboutText or "") .. (aboutText and note ~= "" and "\n" or "") .. note,
			728, 876, 480, 86, 22)
		message.ZIndex, message.TextXAlignment, message.TextScaled = 4, Enum.TextXAlignment.Center, true
		capFor(message).MaxTextSize = PaperUI.isPhone() and 40 or 22
		message.TextColor3 = problem and Color3.fromRGB(170, 30, 30) or PaperUI.INK
	elseif note ~= "" then
		-- On the parts pages the line sits on its own torn tape in the gap between the last card row (ends 880) and the
		-- buttons (978), words centred and lettered like the card names (Alan 2026-12-05: "just thrown on there").
		image(content, "MessageTape", Assets.ingame.tapeLabel, 700, 889, 534, 80).ZIndex = 3
		-- Its own name: drawn nodes are reused by name between redraws, and this one has a different look. The words' box is
		-- the paper you can see, so a two-line note gets smaller instead of hanging off it (2026-12-19).
		message = PaperUI.loud(words(content, "MessagePlate", note, 735, 902, 464, 54, 28))
		message.ZIndex, message.TextXAlignment, message.TextScaled = 4, Enum.TextXAlignment.Center, true
		capFor(message).MaxTextSize = PaperUI.isPhone() and 40 or 28
		message.TextColor3 = problem and Color3.fromRGB(170, 30, 30) or PaperUI.INK
	else
		message = words(content, "Message", "", 700, 932, 540, 46, 26)
	end
	message.TextWrapped = true

	-- Save, and a clearly separate second button: Save & fly at the desk (free since the pit stop, Alan 2026-12-17), Test in Range
	-- in the Range (saves and drops you back in flying it, Alan 2026-10-20).
	if state.chestPanel and looks then Chests.draw(ctx) end
	if ctx.classes then return end -- wearing a look saves immediately, even on a fixed preset
	local second = ctx.range and "Test in Range" or ctx.atDesk() and "Save & fly"
	-- The main menu's big Save loadout everywhere; at the desk (or in the Range) the second button sits under it
	-- (Alan 2026-12-05: the desk's two small buttons side by side looked wrong).
	button(ctx.side, "SavePreset", Art.buttonGreen, "Save loadout", MID - 230, saveY, 460, 122, -1, function() ctx.save(false) end, 60)
	if second then
		button(ctx.side, "SaveFly", Art.buttonGreen, second, MID - 200, 925, 400, 90, 1, function() ctx.save(true) end, 38)
	elseif ctx.dev and not ctx.range and saveY == 790 then -- Studio only: fly the draft straight away, nothing saved.
		button(ctx.side, "FlyBuild", Art.buttonGreen, "Fly this build", MID - 165, 945, 330, 88, -2, function() ctx.api.fly() end, 40)
	end
end

return Customize
