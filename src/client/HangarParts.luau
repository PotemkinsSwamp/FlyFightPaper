-- HangarParts: what the Hangar's Customize board shows, and what a tap on it does (Alan 2026-12-24,
-- docs/decisions/2026-12-24-customize-in-the-showroom.md; plan docs/plan/HANGAR-REBUILD-PLAN.md). One board for all eight
-- kinds: guns, body, nose, wings, tail, boosters, skins and trails, six to a page (four on a phone). A part or look of
-- yours goes on with one tap and is saved by itself; one that isn't yours is tried on, its prices at the bottom of the
-- board; Undo takes the last change back. HangarPartsBoard draws it (Astra's), HangarStage holds the plane and the taps.
local Players = game:GetService("Players")
local Root = game.ReplicatedStorage.FlyFightPaper
local CombatRules = require(Root.Shared.CombatRules)
local Looks = require(Root.Shared.LooksRules)
local Prices = require(Root.Shared.RobuxPrices) -- Roblox's price for this player
local Capsule = require(Root.Shared.Capsule)
local Upgrades = require(Root.Shared.PartUpgrades)
local QuickBuild = require(Root.Shared.QuickBuild)
local Deals = require(script.Parent.Deals)
local PaperUI = require(script.Parent.PaperUI)
local PlaneLooks = require(script.Parent.PlaneLooks)
local PartBuyNote = require(script.Parent.PartBuyNote)
local Audio = require(script.Parent.Audio)
local Chests = require(script.Parent.HangarChests)
local Opening = require(script.Parent.ChestOpening)
local Parts = {}

Parts.TABS = {
	{ key = "weapons", label = "Guns" }, { key = "body", label = "Body" }, { key = "nose", label = "Nose" }, { key = "wings", label = "Wings" },
	{ key = "tail", label = "Tail" }, { key = "boost", label = "Boost" }, { key = "skin", label = "Skins" }, { key = "trail", label = "Trails" },
}
local TIERS = { "common", "rare", "legendary", "mythical", "secret" }
local TIER_NAMES = { common = "Common", rare = "Rare", legendary = "Legendary", mythical = "Mythical", secret = "Secret" }
local UNDO_MAX = 30
local player = Players.LocalPlayer

local function isLook(tab) return tab == "skin" or tab == "trail" end
local function owned(ctx, id) return ctx.profile.looks ~= nil and ctx.profile.looks.owned[id] == true end
-- A Secret skin you don't own shows nothing of itself: no name, a crayon drawing for its picture, its goals to do.
local function hidden(ctx, item) return item.tier == "secret" and not owned(ctx, item.id) end
local function bundledWith(id) -- a matching trail comes with its skin
	for _, entry in Looks.config().skins do if entry.trail == id then return Looks.item(entry.id) end end
	return nil
end
-- The look this plane wears; one just put on counts at once (its save takes a moment).
function Parts.worn(ctx, kind)
	local sent = ctx.state.wearing and ctx.state.wearing[ctx.plane .. kind]
	if sent and os.clock() - sent.at < 8 then return sent.id end
	local skin, trail = Looks.worn(ctx.profile.looks, ctx.plane)
	return (if kind == "skin" then skin else trail) or ""
end
-- What the floating plane wears: the look being tried on, else its own.
function Parts.shown(ctx, kind)
	local try = ctx.state.tryLook
	if try and try.kind == kind and not hidden(ctx, try) then return try.id end
	if kind == "skin" and PlaneLooks.devSkin ~= nil then return PlaneLooks.devSkin ~= "" and PlaneLooks.devSkin or nil end
	local id = Parts.worn(ctx, kind)
	if id == "" and kind == "skin" and ctx.classes then id = Looks.flown(nil, ctx.plane) end -- (a preset's own paint)
	return id ~= "" and id or nil
end

-- Everything on a tab, in its lasting order: parts as the catalog lists them, looks common first.
local function items(ctx, tab)
	if not isLook(tab) then return ctx.catalog.structuresBySlot[tab] or (tab == "weapons" and ctx.catalog.weapons) or ctx.catalog.utilities end
	local list = {}
	for _, tier in TIERS do
		for _, entry in tab == "skin" and Looks.config().skins or Looks.config().trails do
			local item = Looks.item(entry.id)
			if item.tier == tier and not (tab == "trail" and hidden(ctx, item)) then table.insert(list, item) end
		end
	end
	return list
end
local function isOn(ctx, tab, id)
	local draft = ctx.draft
	if isLook(tab) then return Parts.worn(ctx, tab) == id end
	if tab == "weapons" then return table.find(draft.weapon_mounts, id) ~= nil end
	return (if tab == "boost" then draft.utility else draft[tab]) == id
end
-- The page open on a tab: where you left it, else the one with what is on the plane.
local function pageOf(ctx, tab, list)
	local state = ctx.state
	state.pages = state.pages or {}
	local of = math.max(1, math.ceil(#list / ctx.per))
	if state.pagesPer ~= ctx.per then table.clear(state.pages); state.pagesPer = ctx.per end
	if state.focus or not state.pages[tab] then
		for i, item in list do
			if item.id == state.focus or not state.focus and isOn(ctx, tab, item.id) then state.pages[tab] = math.ceil(i / ctx.per); break end
		end
		state.focus = nil
	end
	state.pages[tab] = math.clamp(state.pages[tab] or 1, 1, of)
	return state.pages[tab], of
end

-- A change to the plane or its looks: remembered for Undo, shown against how it was, and saved by itself.
local function remember(ctx)
	local list = ctx.state.undo
	table.insert(list, { loadout = ctx.clone(ctx.builder.candidate), skin = Parts.worn(ctx, "skin"), trail = Parts.worn(ctx, "trail") })
	if #list > UNDO_MAX then table.remove(list, 1) end
end
local function change(ctx, act)
	local before = ctx.clone(ctx.builder.candidate)
	remember(ctx)
	local ok, reason = act(ctx.builder)
	if not ok or ctx.same(before, ctx.builder.candidate) then
		table.remove(ctx.state.undo)
		return ok, reason
	end
	ctx.state.before = before
	ctx.commit()
	return true, reason
end
local function wear(ctx, kind, id)
	local state = ctx.state
	state.wearing = state.wearing or {}
	state.wearing[ctx.plane .. kind] = { id = id, at = os.clock() }
	ctx.api.action:FireServer("wearLook", { kind = kind, id = id, planes = { ctx.plane } })
	if kind == "skin" and PlaneLooks.devSkin ~= nil then PlaneLooks.setDevSkin(nil) end
	if kind == "trail" and player:GetAttribute("DevTrail") ~= nil then player:SetAttribute("DevTrail", nil) end
end
local function drop(ctx) -- whatever was being tried on or asked about
	local state = ctx.state
	state.trying, state.tryLook, state.swap, state.said, state.calm, state.wanted, state.upgradesBefore, state.quick, state.byToken = nil, nil, nil, nil, nil, nil, nil, nil, nil
	player:SetAttribute("MenuMessage", nil)
end
local function put(ctx, tab, id)
	local state = ctx.state
	if tab == "weapons" then
		local ok, result = change(ctx, function(builder) return builder:placeWeapon(id, state.mount) end)
		if ok then state.mount = result or state.mount
		elseif #ctx.builder:swaps(id) > 0 then state.swap = id
		else state.said = "No spot on this body is big enough for it. Try another body." end
	elseif tab == "boost" then change(ctx, function(builder) return builder:selectUtility(id) end)
	else
		local had = 0
		for _, gun in ctx.builder.candidate.weapon_mounts do if gun then had += 1 end end
		local ok, reason = change(ctx, function(builder) return builder:selectStructure(tab, id) end)
		if not ok then state.said = tostring(reason) end
		for _, gun in ctx.builder.candidate.weapon_mounts do if gun then had -= 1 end end
		if ok and had > 0 then state.said = (had == 1 and "One gun" or had .. " guns") .. " came off: this body can't carry " .. (had == 1 and "it" or "them") .. "." end
	end
end

function Parts.undo(ctx)
	local was = table.remove(ctx.state.undo)
	if not was then return end
	drop(ctx)
	ctx.state.before = nil
	if not ctx.same(was.loadout, ctx.builder.candidate) and ctx.builder:setCandidate(was.loadout) then ctx.commit() end
	for _, kind in { "skin", "trail" } do if was[kind] ~= Parts.worn(ctx, kind) then wear(ctx, kind, was[kind]) end end
	ctx.render()
end
-- Speed, Health, Handling or All-round: the best plane of that kind from your parts as they are now, guns kept. Undo works.
function Parts.quick(ctx, kind)
	drop(ctx)
	if change(ctx, function(builder) return builder:setCandidate(QuickBuild.best(builder, kind)) end) and ctx.state.before
		and not ctx.same(ctx.state.before, ctx.builder.candidate) then
		ctx.state.said = "Quick build: " .. kind .. ". Undo takes it back."
	else ctx.state.said = "This is your best " .. kind .. " plane already." end
	ctx.state.calm = true
	ctx.render()
end
-- The token plate, tapped: to the part that is open, or the first on the plane that can still be upgraded, with the token picked to pay.
function Parts.toUpgrade(ctx)
	local open = ctx.draft[ctx.state.slot]
	if not Upgrades.SLOTS[ctx.state.slot] or Upgrades.count(ctx.profile.upgrades, open) >= Upgrades.PER_PART then
		Parts.turnTo(ctx, Upgrades.first(ctx.builder.candidate, ctx.profile.upgrades))
	end
	ctx.state.byToken = true
	ctx.render()
end
-- Your tokens, then the upgrades tokens made and the ones Paper made. Your real level counts (the Dev menu's "every part" opens
-- guns, not tokens): the server counts the same.
function Parts.tokens(ctx) return Upgrades.tokens(ctx.profile, player:GetAttribute("Level") or 1), Upgrades.used(ctx.profile) end
-- Every upgrade back: asked first, with what it costs and what comes back.
function Parts.unfold(ctx)
	if ctx.state.practice then return end
	local _, used, sheets = Parts.tokens(ctx) -- (sheets: the Paper spent)
	PartBuyNote.unfold(used, sheets, Upgrades.unfoldPaper(ctx.profile.unfolds), Upgrades.unfoldPaper(ctx.profile.unfolds + 1), player:GetAttribute("Paper") or 0, Prices.robux("unfold"), function(how)
		drop(ctx)
		ctx.api.action:FireServer("unfold", how)
	end, function() if ctx.api.shop then ctx.api.shop() end end)
end
function Parts.turnTo(ctx, tab)
	if tab == ctx.state.slot then return end
	drop(ctx)
	ctx.state.slot, ctx.state.before = tab, nil
	ctx.render()
end
function Parts.page(ctx, by)
	local tab = ctx.state.slot
	local n, of = pageOf(ctx, tab, items(ctx, tab))
	ctx.state.pages[tab] = (n - 1 + by) % of + 1 -- (past the last page: the first again)
	ctx.render()
end
-- A spot on the plane: choose it; the chosen one's gun comes off with a second tap.
function Parts.mount(ctx, i)
	local state = ctx.state
	local again = state.slot == "weapons" and state.mount == i and not state.trying and not state.swap
	drop(ctx)
	if state.slot ~= "weapons" then state.slot, state.before = "weapons", nil end
	state.mount = i
	if again and ctx.builder.candidate.weapon_mounts[i] then change(ctx, function(builder) return builder:selectMount(i, false) end) end
	ctx.render()
end
function Parts.card(ctx, i)
	local state, tab = ctx.state, ctx.state.slot
	local list = items(ctx, tab)
	local item = list[(pageOf(ctx, tab, list) - 1) * ctx.per + i]
	if not item then return end
	local same = state.trying == item or state.tryLook and state.tryLook.id == item.id or state.swap == item.id
	drop(ctx)
	if same then ctx.render(); return end -- tapped again: back to your own
	if isLook(tab) then
		if not owned(ctx, item.id) then state.tryLook = item
		elseif Parts.worn(ctx, tab) ~= item.id then remember(ctx); wear(ctx, tab, item.id) end
	elseif not ctx.owned(item) then state.trying = item
	else put(ctx, tab, item.id) end
	ctx.render()
end
-- Something you pressed Buy on is yours now: it goes on by itself.
local function arrived(ctx)
	local state = ctx.state
	local id = state.wanted
	if not id then return end
	local tab, part = state.slot, ctx.catalog:get(id)
	if part and ctx.owned(part) then drop(ctx); put(ctx, tab, id)
	elseif not part and owned(ctx, id) then drop(ctx); remember(ctx); wear(ctx, tab, id) end
end

-- How the plane would be with the part being tried on, on a scratch copy.
local function candidate(ctx)
	local part, tab = ctx.state.trying, ctx.state.slot
	if not part then return nil end
	local got = ctx.tryOn(function(scratch)
		if tab == "weapons" then
			if scratch:placeWeapon(part.id, ctx.state.mount) then return true end
			local swap = scratch:swaps(part.id)[1]
			return swap ~= nil and scratch:setCandidate(swap.build)
		elseif tab == "boost" then return scratch:selectUtility(part.id) end
		return scratch:selectStructure(tab, part.id)
	end)
	return got
end

local function commas(n) return PaperUI.commas(n) end
local function sentences(text) -- the first sentence, then the rest
	local first, rest = text:match("^(.-[%.!])%s+(.+)$")
	return first or text, rest
end
local function spotWords(part)
	local count, words = {}, {}
	for _, kind in part.mount_types do count[kind] = (count[kind] or 0) + 1 end
	for _, kind in { "heavy", "medium", "light" } do if count[kind] then table.insert(words, count[kind] .. " " .. kind) end end
	return "Gun spots: " .. table.concat(words, ", ") .. "."
end

local function partCards(ctx, tab, list, from, marks)
	local state, draft, cards, hang = ctx.state, ctx.draft, {}, {}
	for i = 1, ctx.per do
		local part = list[from + i]
		if not part then break end
		local mine = ctx.owned(part)
		local locked = not mine and ctx.level < part.min_level
		local card = { name = part.name, tick = isOn(ctx, tab, part.id), trying = state.trying == part or state.swap == part.id, grey = locked,
			lock = locked and "Level " .. part.min_level or nil }
		if tab == "weapons" then
			card.hit, card.weight = ctx.catalog.hitRating(part), part.capacity
			card.mark = (mine or not ctx.phone) and marks[part.id] or nil -- (a phone's small paper holds the lock or the price instead)
			if mine and not card.tick then
				local place = ctx.builder:findPlace(part.id, state.mount)
				local spots = ctx.catalog:get(draft.body).mount_types
				if place and not ctx.catalog.mountFits(spots[math.min(state.mount, #spots)], part.class) then card.slip = { text = "Bigger spot", tone = "blue" }
				elseif not place then
					local kinds, fits = {}, false
					for _, gun in draft.weapon_mounts do if gun then kinds[gun] = true end end
					for _, spot in spots do fits = fits or ctx.catalog.mountFits(spot, part.class) end
					card.slip = if not fits then { text = "Too big", tone = "red" }
						elseif next(kinds) and next(kinds, next(kinds)) then { text = "Swap", tone = "gold" }
						else { text = "Too heavy", tone = "red" }
				end
			end
		elseif tab == "boost" then card.line = string.format("+%d%% speed, %d seconds", math.round((part.speed_factor - 1) * 100), part.boost_seconds)
		else
			local stage, filled = Upgrades.stage(ctx.profile.upgrades, part.id)
			card.condition, card.upgrades = Upgrades.CONDITIONS[stage + 1], stage == 3 and Upgrades.BAR or filled -- (Mint: the bar stays full)
		end
		if not mine and not locked and tab ~= "boost" then card.line = commas(part.paper_price) .. " Paper" end
		cards[i], hang[i] = card, { kind = tab, id = part.id }
	end
	return cards, hang
end
local function lookCards(ctx, tab, list, from)
	local state, cards, hang = ctx.state, {}, {}
	for i = 1, ctx.per do
		local item = list[from + i]
		if not item then break end
		local secret = hidden(ctx, item)
		local card = { name = secret and "???" or item.name, slip = { text = TIER_NAMES[item.tier], tone = item.tier }, tick = isOn(ctx, tab, item.id),
			trying = state.tryLook ~= nil and state.tryLook.id == item.id, lock = not owned(ctx, item.id) and "" or nil }
		if secret then
			local rows, done = Capsule.progress(ctx.profile.capsule)
			card.line = Capsule.earned(ctx.profile.capsule) and "Earned!" or done .. " of " .. #rows .. " goals done"
			if item.mystery then card.print = { image = "rbxassetid://" .. item.mystery } end
		elseif tab == "trail" then
			local image, size, offset = Opening.print(item.id)
			if image then card.print = { image = image, size = size, offset = offset } end
		else hang[i] = { kind = "skin", id = item.id } end
		cards[i] = card
	end
	return cards, hang
end
-- The part on the plane: what it is, what it becomes next, and its upgrades to pick from.
local function upgradeFoot(ctx, tab)
	local state, mine = ctx.state, ctx.profile
	local part = ctx.catalog:get(ctx.draft[tab])
	local small = tab == "body" and spotWords(part) .. " Carries " .. part.capacity .. "." or part.description
	local n = Upgrades.count(mine.upgrades, part.id)
	if n >= Upgrades.PER_PART then return { text = part.name, small = small }, { { text = "Mint", gain = "Fully upgraded", tone = "grey" } }, {} end -- (a plate where the buttons were: the cards stay put)
	local stage, filled = Upgrades.stage(mine.upgrades, part.id)
	local to, cost = Upgrades.CONDITIONS[stage + 2], Upgrades.price(mine.upgrades, part.id)
	local how, why, short
	if state.practice then how = state.practice.paper >= cost and "paper" or nil -- (a lesson: its own Paper, and nothing is for sale)
	else how, why, short = Upgrades.pay(mine, player:GetAttribute("Level") or 1, player:GetAttribute("Paper") or 0, part.id) end
	-- Enough Paper and a token too: Paper unless you pick the token (Alan 2026-12-26: "i see no way to use a token").
	local other
	if how == "paper" and not state.practice and Parts.tokens(ctx) > 0 then
		local boxes = filled == 0 and "all 3 boxes" or filled == 1 and "2 boxes" or "1 box"
		if state.byToken then
			how, why, small = "token", string.format("It saves you %s Paper.", commas(cost * (Upgrades.BAR - filled))), "A token fills " .. boxes .. " at once."
			other = { text = "Use Paper instead", short = "Paper" }
		else other = { text = "Use a token: fill " .. boxes, short = "Token", token = true } end
	end
	if other then -- (its words are set)
	elseif why then small = why .. " A token skips that."
	elseif not how then small = "You earn Paper in every match." end
	local actions, acts = {}, {}
	for way, name in Upgrades.ways(part) do
		local adds = Upgrades.gain(ctx.catalog, ctx.draft, mine.upgrades, part.id, way, how or "paper")
		if not adds then actions[way] = { text = name, gain = "Top speed reached", tone = "grey" }; continue end
		if not how then actions[way] = { text = name, gain = adds, tone = "grey" }; continue end
		local price = Prices.robux("upgrade_token")
		actions[way] = { text = name, gain = adds, tone = "green", paper = how == "paper" and commas(cost) or nil, token = how == "token", robux = how == "robux" and price or nil }
		local function send(action)
			drop(ctx)
			state.before, state.upgradesBefore = ctx.clone(ctx.draft), table.clone(mine.upgrades)
			if state.practice then
				Upgrades.add(mine.upgrades, part.id, way, "paper")
				state.practice.paper -= cost
				ctx.render()
				return
			end
			ctx.api.action:FireServer(action, { part = part.id, way = way, how = how })
		end
		acts[way] = function()
			-- One press, one upgrade: the next waits for the server's answer to this one, and a fast second tap does nothing
			-- (it opened the Robux note the moment the last token was used, seen in Play 2026-12-25).
			local sent = state.upgrading
			if sent and os.clock() - sent.at < (sent.part == part.id and sent.n == n and 3 or 0.3) then return end
			-- Paper goes at once; a token, rare, is asked about first.
			local function go()
				if how ~= "robux" then state.upgrading = { part = part.id, n = n, at = os.clock() } end
				send(how == "robux" and "buyUpgrade" or "upgradePart")
			end
			if not why then go(); return end
			PartBuyNote.token(part.name, name, adds, to, Upgrades.BAR - filled, why, how == "robux" and price or nil, short and ctx.api.shop or nil, go)
		end
	end
	if other then
		actions.other = other
		acts[3] = function()
			local pick = other.token
			drop(ctx)
			state.byToken = pick
			ctx.render()
		end
	end
	return { text = string.format("%s: %d of %d to %s", part.name, filled, Upgrades.BAR, to), small = small }, actions, acts
end
-- What the slip at the bottom says and the buttons under it. do_ = what each button does, in order.
local function partFoot(ctx, tab)
	local state = ctx.state
	local part = state.trying
	if state.swap then
		local gun = ctx.catalog:get(state.swap)
		local actions, acts = {}, {}
		for _, swap in ctx.builder:swaps(state.swap) do
			table.insert(actions, { text = ctx.catalog:get(swap.out).name, tone = "yellow" })
			table.insert(acts, function()
				drop(ctx)
				if change(ctx, function(builder) return builder:setCandidate(swap.build) end) then state.mount = swap.index end
				ctx.render()
			end)
		end
		return { text = "Swap which gun for the " .. gun.name .. "?", small = "A plane flies two kinds of gun and has a weight limit." }, actions, acts
	end
	if part then
		local locked = ctx.level < part.min_level
		local text, small
		if part.description then text, small = sentences(part.description) end
		if tab == "body" then text, small = text or spotWords(part), text and spotWords(part) or nil end
		if part.paper_price == 0 then return { text = text, small = "Free at level " .. part.min_level .. "." }, { { text = "Level " .. part.min_level, tone = "grey", lock = true } }, {} end
		local robux, base, skip = Prices.part(part, ctx.level)
		if locked and text and tab == "weapons" then text = (text:match("^(.-):") or text:match("^(.-)%.?$")) .. "." end -- (short: the way to get it goes under it)
		if locked then small = string.format("Level %d, or skip it: %s part + %s skip.", part.min_level, commas(base), commas(skip)) end
		local function buy() state.wanted = part.id; ctx.api.action:FireServer("buyProduct", "part_" .. part.id) end
		return { text = text or small, small = text and small or nil }, {
			locked and { text = "Level " .. part.min_level, tone = "grey", lock = true } or { text = commas(part.paper_price) .. " Paper", tone = "yellow" },
			{ robux = robux, tone = "green" },
		}, {
			[1] = not locked and function()
				local paper = player:GetAttribute("Paper") or 0
				if paper < part.paper_price then PartBuyNote.short(part, paper, function() if ctx.api.shop then ctx.api.shop() end end, buy)
				else state.wanted = part.id; ctx.api.action:FireServer("purchasePart", part.id) end
			end or nil,
			[2] = function() PartBuyNote.show(part, buy) end,
		}
	end
	if tab == "weapons" then
		local mounts = ctx.draft.weapon_mounts
		local gun, on = mounts[state.mount], 0
		for _, each in mounts do if each then on += 1 end end
		local function off(act) return function() drop(ctx); change(ctx, act); ctx.render() end end
		local actions, acts = {}, {}
		if gun then
			table.insert(actions, { text = "Take off", tone = "red" })
			table.insert(acts, off(function(builder) return builder:selectMount(state.mount, false) end))
		end
		if on > 0 then -- (always there with any gun on, an empty spot chosen too: Alan 2026-12-24, "you have to click on one to get all off")
			table.insert(actions, { text = "All off", tone = "red" })
			table.insert(acts, off(function(builder) return builder:clearMounts() end))
		end
		if not gun then return { text = "This spot is empty. Tap a gun to put it on.", small = "It's a " .. ctx.catalog:get(ctx.draft.body).mount_types[state.mount] .. " spot." }, actions, acts end
		local text, small = sentences(ctx.catalog:get(gun).description)
		return { text = text, small = small }, actions, acts
	elseif tab == "boost" then
		local boost = ctx.draft.utility and ctx.catalog:get(ctx.draft.utility)
		if not boost then return { text = "No booster on. Tap one to put it on." }, {}, {} end
		return { text = boost.description }, { { text = "Take off", tone = "red" } }, { function()
			drop(ctx); change(ctx, function(builder) return builder:selectUtility(nil) end); ctx.render()
		end }
	end
	return upgradeFoot(ctx, tab)
end
local function lookFoot(ctx, tab)
	local state = ctx.state
	local item = state.tryLook
	if not item then
		if Parts.worn(ctx, tab) == "" then return { text = tab == "skin" and "Tap a skin to see it on your plane." or "Tap a trail to see it behind your plane." }, {}, {} end
		return nil, { { text = "Take off", tone = "red" } }, { function() drop(ctx); remember(ctx); wear(ctx, tab, ""); ctx.render() end }
	elseif item.pendingSkin then return { text = "Coming with " .. item.pendingSkin .. "." }, {}, {}
	elseif item.tier == "secret" then return { text = "A Secret skin. Not sold, not in any chest.", small = "Comes in your beta time capsule." }, {}, {} end
	local skin = tab == "trail" and bundledWith(item.id)
	if skin then
		return { text = "Comes with the " .. skin.name .. " skin." }, { { text = "See skin", tone = "green" } }, { function()
			drop(ctx); state.slot, state.tryLook, state.focus = "skin", skin, skin.id; ctx.render()
		end }
	end
	local trail = item.trail and Looks.item(item.trail)
	local price, usual = Deals.price(item.id)
	return { text = Deals.on(item.id) and "This week's deal: " .. price .. ", usually " .. usual .. "." or trail and "Comes with the " .. trail.name .. " trail." or "In chests, or pick it now with Robux." },
		{ { text = "Find in chests", tone = "yellow" }, { robux = price, tone = "green" } }, {
			function() Chests.show(ctx, item.tier, tab) end,
			function()
				state.wanted = item.id
				ctx.api.action:FireServer(ctx.profile.mock == true and Prices.buyAction or "buyProduct", Deals.buyKey(item.id))
			end,
		}
end

-- The whole view: `board` for HangarPartsBoard, `hang` (what hangs on each hook), the plane (`draft`, `skin`, `trail`) and,
-- for the taps, `acts` (what each button does).
function Parts.describe(ctx)
	arrived(ctx)
	local state = ctx.state
	local made = 0
	for id in ctx.profile.upgrades do made += Upgrades.count(ctx.profile.upgrades, id) end
	if state.made and made ~= state.made then Audio.play(made > state.made and "reactFold" or "rustle") end -- (a sheet folded; every sheet opened)
	state.made = made
	if state.trying and ctx.owned(state.trying) then state.trying = nil end -- (yours by now: tap it to put it on)
	if state.tryLook and owned(ctx, state.tryLook.id) then state.tryLook = nil end
	local tab = state.slot
	ctx.draft = ctx.builder.candidate
	local body = ctx.catalog:get(ctx.draft.body)
	if not state.mount then
		state.mount = table.find(ctx.draft.weapon_mounts, false) or 1 -- the first empty spot, else the first
	end
	state.mount = math.clamp(state.mount, 1, body.mount_count)
	local list = items(ctx, tab)
	local n, of = pageOf(ctx, tab, list)
	local shown = candidate(ctx) or ctx.draft
	-- The button that fires each gun of the plane shown, for its card and the tag on it.
	local marks, groups = {}, CombatRules.triggerGroups(shown, player:GetAttribute("FastFirst") == true and ctx.catalog or nil) or {}
	for m, gun in shown.weapon_mounts do if gun then marks[gun] = groups[m] == 1 and (ctx.phone and "fire" or "left") or (ctx.phone and "two" or "right") end end
	local cards, hang = (isLook(tab) and lookCards or partCards)(ctx, tab, list, (n - 1) * ctx.per, marks)
	local about, actions, acts = (isLook(tab) and lookFoot or partFoot)(ctx, tab)
	-- The server's own words (a buy refused, a save refused) come first; its "Saved." is what tapping already showed.
	local reply = player:GetAttribute("MenuMessage")
	if reply and (reply:find("^Saved") or reply:find(" picked") or reply:find(" is %a+ now%.$") or reply:find(": %d of %d to %a+%.$") or reply == "") then reply = nil end
	local good = reply and (reply:find("^Every part is Crumpled") or reply:find("^Your upgrade token")) ~= nil
	-- (on an upgrade page the part's own line stays under it, so the cards above don't move)
	if reply or state.said then about = { text = reply or state.said, small = actions[1] and actions[1].gain and about and about.text or nil, warn = not good and not (state.calm and not reply) } end
	local armed = false
	for _, gun in ctx.draft.weapon_mounts do armed = armed or gun ~= false end
	if not armed and not about and tab ~= "weapons" then about = { text = "No guns on this plane.", small = "Tap Guns to put one on.", warn = true } end
	local clip = { title = ctx.name, pencil = not ctx.classes }
	if isLook(tab) then
		local item = state.tryLook or Looks.item(Parts.shown(ctx, tab))
		if item and hidden(ctx, item) then
			local rows, done = Capsule.progress(ctx.profile.capsule)
			clip.goals = { title = done .. " of " .. #rows .. " done", rows = {} }
			for i, row in rows do clip.goals.rows[i] = { text = row.text, done = row.done } end
		else
			clip.look = item and { tier = TIER_NAMES[item.tier], tone = item.tier, name = item.name,
				line = not state.tryLook and Parts.worn(ctx, tab) == "" and "This plane's own paint." or "Looks only. Your stats stay the same." }
				or { tier = tab == "skin" and "No skin" or "No trail", tone = "common", name = tab == "skin" and "Plain paper" or "Clear sky", line = "Looks only. Your stats stay the same." }
		end
	else
		clip.rows = ctx.rows(shown, state.trying and ctx.draft or state.before, state.upgradesBefore)
	end
	local tabs = Parts.TABS
	if ctx.classes then tabs = { Parts.TABS[7], Parts.TABS[8] }
	elseif Root:GetAttribute("TutorialOpen") and Root:GetAttribute("TutorialLesson") == "build" then tabs = { table.unpack(Parts.TABS, 2, 5) } end -- (BuildLesson: only what an upgrade goes on)
	return {
		board = { phone = ctx.phone, tabs = tabs, tab = tab, cards = cards, page = { n = n, of = of }, about = about, actions = actions, clip = clip },
		hang = hang, acts = acts, draft = shown, skin = Parts.shown(ctx, "skin"), trail = tab == "trail" and Parts.shown(ctx, "trail") or nil,
		mount = state.mount, marks = marks, canUndo = #state.undo > 0,
	}
end

return Parts
