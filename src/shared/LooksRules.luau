-- Pure cosmetic ownership rules. Callers persist returned copies and journal operation IDs.
local DefaultLooks = require(script.Parent.Parent.Generated.Looks)
local Economy = require(script.Parent.EconomyRules)
local LooksRules = {}
local config, items, skinsByTier, soldTrails
-- Secret (Alan 2026-12-10, docs/plan/BETA-TESTER-REWARD-PLAN.md): above Mythical, only ever granted by the game. It has no
-- price, is in no chest (tierOrder is what chests draw from) and no bot wears it; unowned it shows its `line`, not a price, and its `mystery` picture (a crayon drawing of its shape), not itself.
local skinTiers = { common = true, rare = true, legendary = true, mythical = true, secret = true }
local tierOrder = { "common", "rare", "legendary", "mythical" }
local chests = {}
local trailPools = {}

local function integer(n)
	return type(n) == "number" and n == n and n >= 0 and n <= Economy.MAX_SAFE_INTEGER and n % 1 == 0
end
local function freeze(value)
	if type(value) == "table" and not table.isfrozen(value) then
		for _, child in pairs(value) do freeze(child) end
		table.freeze(value)
	end
	return value
end
-- Match EconomyRules' bounded, detached JSON copies without depending on ProfileSchema.
local function copy(value, state, depth)
	local kind = type(value)
	if kind == "string" then assert(#value <= 512, "profile string exceeds 512 bytes"); return value end
	if kind == "boolean" then return value end
	if kind == "number" then
		assert(value == value and math.abs(value) < math.huge, "profile contains a nonfinite number")
		return value
	end
	assert(kind == "table" and getmetatable(value) == nil, "profile must contain only plain JSON values")
	assert(depth < Economy.MAX_PROFILE_DEPTH and not state.seen[value], "profile exceeds maximum depth or contains a cycle")
	state.seen[value] = true
	local out = {}
	for key, child in pairs(value) do
		state.entries += 1
		assert(state.entries <= Economy.MAX_PROFILE_ENTRIES, "profile exceeds maximum entry count")
		assert(type(key) == "string" or (type(key) == "number" and key == key and math.abs(key) < math.huge), "invalid profile key")
		out[key] = copy(child, state, depth + 1)
	end
	state.seen[value] = nil
	return out
end
local function detached(value) return copy(value, { seen = {}, entries = 0 }, 0) end
local function array(value)
	assert(type(value) == "table" and getmetatable(value) == nil, "looks list must be a plain array")
	local count = 0
	for key in pairs(value) do assert(integer(key) and key >= 1 and key <= #value, "invalid looks array key"); count += 1 end
	assert(count == #value, "sparse looks array")
end
function LooksRules.config()
	if config then return config end
	local raw = detached(DefaultLooks)
	assert(type(raw.tiers) == "table" and type(raw.bot_tiers) == "table", "missing looks tiers")
	for tier, prices in pairs(raw.tiers) do
		assert((skinTiers[tier] and tier ~= "secret") or tier == "trail" or tier == "rare_trail" or tier == "legendary_trail", "unknown look tier: " .. tostring(tier))
		assert(type(prices) == "table" and integer(prices.paper) and integer(prices.robux), "invalid look prices")
		assert(prices.paper <= math.floor(Economy.MAX_SAFE_INTEGER / Economy.MILLI), "look price exceeds safe milliunits")
	end
	for _, tier in ipairs({ "common", "rare", "legendary", "mythical", "trail" }) do assert(raw.tiers[tier], "missing look tier: " .. tier) end
	local byID, byTier, trails = {}, {}, {}
	local function add(list, kind)
		array(list)
		for _, entry in ipairs(list) do
			assert(type(entry) == "table" and type(entry.id) == "string" and #entry.id > 0 and #entry.id <= 160, "invalid look id")
			assert(not byID[entry.id], "duplicate look id: " .. entry.id)
			assert(type(entry.name) == "string" and #entry.name > 0, "missing look name")
			assert(skinTiers[entry.tier], "unknown look tier")
			assert(kind == "skin" or type(entry.sold) == "boolean", "missing trail sold flag")
			assert(entry.price_tier == nil or (kind == "trail" and entry.sold and (entry.price_tier == "rare_trail" or entry.price_tier == "legendary_trail")), "invalid trail price tier")
			local secret = entry.tier == "secret"
			assert(not secret or ((kind == "skin" or entry.sold == false) and type(entry.line) == "string" and #entry.line > 0 and #entry.line <= 60), "a Secret is a skin, or a trail that is not sold, with its line")
			assert(secret or (entry.line == nil and entry.mystery == nil), "only a Secret has a line and a mystery drawing")
			assert(entry.mystery == nil or integer(entry.mystery), "invalid mystery drawing")
			local prices = if secret then {} else raw.tiers[entry.price_tier or (kind == "trail" and "trail") or entry.tier]
			local item = { id = entry.id, name = entry.name, kind = kind, tier = entry.tier,
				paper = prices.paper, robux = prices.robux, trail = entry.trail, sold = entry.sold == true,
				matchingTrail = entry.matching_trail or entry.trail,
				picture = entry.picture, pendingSkin = entry.pending_skin, line = entry.line, mystery = entry.mystery }
			assert(entry.picture == nil or integer(entry.picture), "invalid look picture")
			byID[item.id] = item
			if kind == "skin" then
				byTier[item.tier] = byTier[item.tier] or {}; table.insert(byTier[item.tier], item.id)
			elseif item.sold then
				trailPools[item.tier] = trailPools[item.tier] or {}
				table.insert(trailPools[item.tier], item.id)
				table.insert(trails, item.id)
			end
		end
	end
	add(raw.skins, "skin"); add(raw.trails, "trail")
	for _, item in pairs(byID) do
		if item.matchingTrail then
			local trail = byID[item.matchingTrail]
			assert(item.kind == "skin" and trail and trail.kind == "trail", "unknown matching trail")
			assert((item.tier == "mythical" or item.tier == "secret") == (item.trail ~= nil) and trail.sold == (item.trail == nil) and (trail.tier == "secret") == (item.tier == "secret"),
				"only Mythical and Secret skins bring their trail, and a Secret trail comes with a Secret skin")
			-- Legendary trails drop separately. Bots only use those with the matching skin.
			local index = table.find(trails, item.matchingTrail)
			if index then table.remove(trails, index) end
		end
	end
	assert(integer(raw.duplicate_refund_percent) and raw.duplicate_refund_percent <= 100, "invalid duplicate refund")
	for _, chest in ipairs(raw.chests) do
		assert(type(chest.id) == "string" and type(chest.name) == "string" and not chests[chest.id]
			and integer(chest.cost) and chest.cost > 0 and chest.cost <= math.floor(Economy.MAX_SAFE_INTEGER / Economy.MILLI), "invalid chest")
		assert(chest.family == "skin" or chest.family == "trail", "invalid chest family")
		assert(chest.id == (chest.family == "trail" and "trail_" or "") .. chest.base and integer(chest.robux) and chest.robux>0, "invalid chest mapping")
		local total = 0
		for _, tier in ipairs(tierOrder) do
			local weight = chest.weights[tier]
			assert(type(weight) == "number" and weight >= 0 and weight <= 100, "invalid chest tier weight")
			local units = math.round(weight * 100)
			assert(math.abs(weight * 100 - units) < 1e-8 and (units == 0 or (chest.family == "skin" and byTier or trailPools)[tier]), "missing prize tier")
			total += units
		end
		assert(total == 10000, "chest weights must total 100")
		assert(chest.climb == nil or (table.find(tierOrder, chest.climb.tier) and chest.weights[chest.climb.tier] > 0 and integer(chest.climb.step) and chest.climb.step > 0), "invalid climbing chance")
		chests[chest.id] = chest
	end
	for skill, tier in pairs(raw.bot_tiers) do
		assert(skill == "rookie" or skill == "regular" or skill == "experienced" or skill == "ace", "unknown bot skill")
		assert(skinTiers[tier] and tier ~= "secret" and byTier[tier] and #byTier[tier] > 0, "bot tier has no skins")
	end
	for _, skill in ipairs({ "rookie", "regular", "experienced", "ace" }) do assert(raw.bot_tiers[skill], "missing bot skill") end
	assert(#trails > 0, "bots need a sold trail")
	for class, id in pairs(raw.presets) do assert(byID[id] and byID[id].kind == "skin" and byID[id].tier == "common", "bad preset paint: " .. class) end
	local odds = raw.bot_looks -- chances in 100 (Alan 2026-11-16: one roll for a skin and a trail both)
	assert(type(odds) == "table" and integer(odds.both) and integer(odds.skin) and integer(odds.trail) and integer(odds.neither), "invalid bot look chances")
	assert(odds.both + odds.skin + odds.trail + odds.neither == 100, "bot look chances must add up to 100")
	items, skinsByTier, soldTrails = freeze(byID), freeze(byTier), freeze(trails)
	config = freeze(raw)
	return config
end
function LooksRules.item(id)
	LooksRules.config()
	return type(id) == "string" and items[id] or nil
end
function LooksRules.chest(id)
	LooksRules.config()
	return chests[id]
end
-- The climbing chance (Alan 2026-12-15, docs/decisions/2026-12-15-chest-chance-climbs.md): every opening in a row
-- without the chest's `climb` rarity or better adds `step` points to the chance of it; getting it goes back to the start.
-- `misses` is the saved chests.misses (chest id -> openings in a row without it, missing = 0). Returns that chance in
-- percent and the rarity, or nil for a chest that always gives its best.
local function rank(tier) return table.find(tierOrder, tier) end
local function good(chest) -- the climb rarity and better, in hundredths of a percent
	local sum = 0
	for i = rank(chest.climb.tier), #tierOrder do sum += math.round(chest.weights[tierOrder[i]] * 100) end
	return sum
end
function LooksRules.chestChance(id, misses)
	local chest = assert(LooksRules.chest(id))
	local climb = chest.climb
	if not climb then return nil end
	return math.min(100, good(chest) / 100 + climb.step * (misses and misses[id] or 0)), climb.tier
end
-- That rarity as the player reads it: "Legendary+", or just "Mythical" where nothing is better.
function LooksRules.chanceName(id)
	local chest = assert(LooksRules.chest(id))
	local tier, better = chest.climb.tier, false
	for i = rank(tier) + 1, #tierOrder do better = better or chest.weights[tierOrder[i]] > 0 end
	return tier:sub(1, 1):upper() .. tier:sub(2) .. (better and "+" or "")
end
-- Did `tier` win the chest's climbing chance? (a duplicate of it too: the chance is the rarity's)
function LooksRules.chanceWon(id, tier)
	local climb = assert(LooksRules.chest(id)).climb
	return climb ~= nil and rank(tier) >= rank(climb.tier)
end
-- The counts after an opening gave `tier`.
function LooksRules.countMiss(id, misses, tier)
	local out = misses and table.clone(misses) or {}
	if LooksRules.chest(id).climb then out[id] = if LooksRules.chanceWon(id, tier) then nil else (out[id] or 0) + 1 end
	return out
end
-- Duplicate prizes pay Paper, so owned cosmetics stay in the draw. With the player's `misses` these are the true odds of
-- their next opening, which Roblox asks every screen to show.
function LooksRules.chestOdds(id, misses)
	local chest = assert(LooksRules.chest(id))
	local odds, counts = {}, {}
	local chance = LooksRules.chestChance(id, misses)
	for i, tier in ipairs(tierOrder) do
		local weight = chest.weights[tier]
		if chance and (misses and misses[id] or 0) > 0 then
			local top = good(chest) / 100
			weight = if i >= rank(chest.climb.tier) then weight * chance / top else weight * (100 - chance) / (100 - top)
		end
		odds[tier] = weight
		counts[tier] = weight > 0 and #(chest.family == "skin" and skinsByTier or trailPools)[tier] or 0
	end
	return odds, counts
end
function LooksRules.chestItems(id, misses)
	local chest = assert(LooksRules.chest(id))
	local list = {}
	local pools, odds = chest.family == "skin" and skinsByTier or trailPools, LooksRules.chestOdds(id, misses)
	for _, tier in tierOrder do
		if odds[tier] > 0 then
			for _, itemID in pools[tier] do table.insert(list, items[itemID]) end
		end
	end
	return list
end
-- A chance as the largest "k in n" (n up to 5) not above it, so it never promises more than is true; 100 is "Always".
function LooksRules.chanceWords(percent)
	if percent >= 100 then return "Always" end
	local words, value = nil, 0
	for n = 2, 5 do
		for k = 1, n - 1 do
			if k / n * 100 <= percent + 1e-9 and k / n > value then words, value = k .. " in " .. n, k / n end
		end
	end
	return words
end
-- What a chest's card says it might give (Alan 2026-12-13: "1 in 5 chance to get a rare ... worth 199 Robux", so a chest
-- reads as worth it beside the skin bought outright): its most valuable prize with at least a 1-in-5 chance. Returns the
-- chance's words and one item of that tier (the tier's Robux price is on it), or nil.
function LooksRules.chestPitch(id, misses)
	local odds, best = LooksRules.chestOdds(id, misses), nil
	for _, item in LooksRules.chestItems(id, misses) do
		if odds[item.tier] >= 20 and (not best or item.robux > best.robux) then best = item end
	end
	return best and LooksRules.chanceWords(odds[best.tier]), best
end
function LooksRules.duplicateRefund(id)
	local item = assert(LooksRules.item(id))
	return math.floor(item.paper * config.duplicate_refund_percent / 100)
end
function LooksRules.drawChest(chest, random, misses)
	local pools = chest.family == "skin" and skinsByTier or trailPools
	local from, to, total = 1, #tierOrder, 10000
	local chance = LooksRules.chestChance(chest.id, misses)
	if chance and (misses and misses[chest.id] or 0) > 0 then
		-- A climbed chance: first whether it comes, then which rarity on that side, by the chest's own weights.
		local split, top = rank(chest.climb.tier), good(chest)
		if random(10000) > 10000 - math.round(chance * 100) then from, total = split, top
		else to, total = split - 1, 10000 - top end
	end
	local roll = random(total)
	for i = from, to do
		local tier = tierOrder[i]
		roll -= math.round(chest.weights[tier] * 100)
		if roll <= 0 then
			local pool = pools[tier]
			return pool[random(#pool)]
		end
	end
end
function LooksRules.owns(profile, id)
	return LooksRules.item(id) ~= nil and type(profile) == "table" and type(profile.looks) == "table"
		and type(profile.looks.owned) == "table" and profile.looks.owned[id] == true or false
end
local function failure(code, message) return nil, { type = "LooksRejected", code = code, message = message } end
local function validateOperationID(operationID)
	if type(operationID) ~= "string" or #operationID == 0 or #operationID > 160 then
		return failure("invalid_operation_id", "operationID must be a nonempty string of at most 160 bytes")
	end
	return true
end
local function cloneProfile(profile)
	LooksRules.config()
	local ok, updated = pcall(function()
		assert(type(profile) == "table", "profile must be a plain table")
		local p = detached(profile)
		assert(type(p.ownership) == "table", "profile ownership must be a plain table")
		for _, field in ipairs({ "paperMilli", "earnedPaperMilli", "purchasedPaperMilli", "xpMilli" }) do
			assert(integer(p[field]), field .. " must be a nonnegative safe integer")
		end
		assert(type(p.looks) == "table" and type(p.looks.owned) == "table" and type(p.looks.worn) == "table", "profile looks must be initialized")
		for field in pairs(p.looks) do assert(field == "owned" or field == "worn", "unknown looks field") end
		for id, owned in pairs(p.looks.owned) do assert(items[id] and owned == true, "invalid look ownership") end
		for key, worn in pairs(p.looks.worn) do
			assert(LooksRules.plane(key) and type(worn) == "table", "invalid worn look")
			for _, kind in ipairs({ "skin", "trail" }) do
				local id = worn[kind]
				assert(id == "" or (type(id) == "string" and items[id] and items[id].kind == kind and p.looks.owned[id] == true), "invalid worn look")
			end
		end
		return p
	end)
	if not ok then return failure("invalid_profile", tostring(updated)) end
	return updated
end
function LooksRules.buyWithPaper(_, id, operationID)
	local ok, err = validateOperationID(operationID); if not ok then return nil, err end
	local item = LooksRules.item(id)
	if not item then return failure("unknown_look", "look id is not in the server catalog") end
	if item.kind == "trail" and not item.sold then return failure("not_sold", "this trail comes with its skin") end
	return failure("chest_only", "individual cosmetics come from chests")
end
function LooksRules.grant(profile, id, operationID)
	local ok, err = validateOperationID(operationID); if not ok then return nil, err end
	local item = LooksRules.item(id)
	if not item then return failure("unknown_look", "look id is not in the server catalog") end
	if item.kind == "trail" and not item.sold then return failure("not_sold", "this trail comes with its skin") end
	local updated, rejected = cloneProfile(profile); if not updated then return nil, rejected end
	local alreadyOwned = updated.looks.owned[id] == true
	updated.looks.owned[id] = true
	if item.trail then updated.looks.owned[item.trail] = true end
	return freeze({ profile = updated, operation = { type = "LookGranted", operationID = operationID,
		lookID = id, priceMilli = 0, chargedMilli = 0, alreadyOwned = alreadyOwned } })
end
-- A skin and a trail belong to the plane, like its weapons, not to the account (Alan 2026-12-19: "that goes on the
-- loadout. It doesn't go on the account"). Owning is the account's: one skin can be worn on any number of planes.
-- A plane's key in looks.worn: "loadout3" (a saved loadout), "range2" (a Range build) or "class:<id>" (a preset).
-- Returns its kind and its number or class id; nil for anything else.
function LooksRules.plane(key)
	if type(key) ~= "string" or #key > 80 then return nil end
	for _, kind in ipairs({ "loadout", "range" }) do
		local n = key:match("^" .. kind .. "(%d)$")
		if n and n ~= "0" then return kind, tonumber(n) end
	end
	local class = key:match("^class:(.+)$")
	if class then return "class", class end
	return nil
end
-- The skin and trail a plane wears ("" = none; a plane nothing was ever worn on has no entry).
function LooksRules.worn(looks, key)
	local worn = type(looks) == "table" and type(looks.worn) == "table" and looks.worn[key]
	return worn and worn.skin or "", worn and worn.trail or ""
end
-- What the plane looks like in the air: what it wears, and a preset with no skin on wears its own paint (looks.json `presets`; Alan
-- 2026-12-23). Only the preset does: the player doesn't own that skin, and nothing of it is saved.
function LooksRules.flown(looks, key)
	local skin, trail = LooksRules.worn(looks, key)
	local kind, class = LooksRules.plane(key)
	return skin == "" and kind == "class" and LooksRules.config().presets[class] or skin, trail
end
-- keys: the planes it goes on (a chest prize's Wear can name several). skinID / trailID: nil leaves each plane's own.
function LooksRules.wear(profile, keys, skinID, trailID, operationID)
	local ok, err = validateOperationID(operationID); if not ok then return nil, err end
	local updated, rejected = cloneProfile(profile); if not updated then return nil, rejected end
	if type(keys) ~= "table" or #keys == 0 or #keys > 32 then return failure("invalid_plane", "name the planes to wear it on") end
	for kind, id in pairs({ skin = skinID, trail = trailID }) do
		if type(id) ~= "string" then return failure("not_owned", "a worn look id must be a string") end
		if id ~= "" then
			local item = LooksRules.item(id)
			if not item then return failure("not_owned", "look must be owned before wearing it") end
			if item.kind ~= kind then return failure("wrong_kind", "look is not a " .. kind) end
			if not LooksRules.owns(updated, id) then return failure("not_owned", "look must be owned before wearing it") end
		end
	end
	if skinID == nil and trailID == nil then return failure("not_owned", "nothing to wear") end
	local planes = {}
	for i, key in ipairs(keys) do
		if not LooksRules.plane(key) then return failure("invalid_plane", "unknown plane") end
		local skin, trail = LooksRules.worn(updated.looks, key)
		skin, trail = skinID or skin, trailID or trail
		updated.looks.worn[key] = (skin ~= "" or trail ~= "") and { skin = skin, trail = trail } or nil
		planes[i] = key
	end
	return freeze({ profile = updated, operation = { type = "LooksWorn", operationID = operationID, planes = planes, skinID = skinID, trailID = trailID } })
end
-- One roll for each bot, four results (Alan 2026-11-16: "Not every bot needs skins. Not every bot needs trails. They
-- also need a roll for having both"): a skin and a trail, a skin only, a trail only, or neither. A bot with both wears
-- its skin's matching trail when the skin has one.
function LooksRules.botLooks(skill, random)
	local cfg = LooksRules.config()
	local function choose(list, n)
		local index = random(n or #list)
		assert(integer(index) and index >= 1 and index <= (n or #list), "random must return an integer in 1..n")
		return list and list[index] or index
	end
	local odds, roll = cfg.bot_looks, choose(nil, 100)
	local skin = roll <= odds.both + odds.skin and choose(skinsByTier[cfg.bot_tiers[skill] or cfg.bot_tiers.rookie]) or nil
	local trailed = roll <= odds.both or (roll > odds.both + odds.skin and roll <= 100 - odds.neither)
	return skin, trailed and (skin and items[skin].matchingTrail or choose(soldTrails)) or nil
end
return table.freeze(LooksRules)
