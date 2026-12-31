-- Pure mission rules. The caller supplies owned gear IDs and settles each eligible match once.
local Config = require(script.Parent.Parent.Generated.Missions)
local MatchRules = require(script.Parent.MatchRules)
local Missions = {}

local TIME = Config.time
local STAR_DAILIES = 2 -- of the day's 3 dailies, for its gold star on the week calendar (Alan 2026-12-04)
local MAX_DAY = TIME.max_timestamp // TIME.seconds_per_day
local MAX_INTEGER = 2 ^ 53 - 1
local EMPTY_CALENDAR = string.rep("0", TIME.days_per_week)
local TIERS = {daily = {"easy", "medium", "hard"}, weekly = {"two_day", "three_day", "five_day"}}
local MODES = {"FFA", "TDM", "CONTROL"}
local GEAR_ACTIONS = {folds = true, assists = true, damage = true, minutes = true}
local MODE_ACTIONS = {
	folds = true, assists = true, damage = true, minutes = true, matches = true,
	paper = true, targets = true, boosts = true,
}
local ZONE_ACTIONS = {zone_points = true, zone_folds = true}
local ONE_MATCH_ACTIONS = {folds = true, assists = true, damage = true, paper = true, boosts = true, targets = true}
local CONDITIONS = {"gear", "mode", "one_match"}
local STATE_KEYS = {
	day = true, week = true, daily = true, weekly = true, dailySwaps = true, weeklySwaps = true,
	dailiesDone = true, fixedClaimed = true, calendar = true,
}
local MISSION_KEYS = {
	tier = true, kind = true, action = true, gear = true, mode = true, feat = true,
	threshold = true, count = true, progress = true, claimed = true,
}
local SUMMARY_KEYS = {
	eligible = true, completedAt = true, mode = true, folds = true, assists = true, damage = true,
	paper = true, seconds = true, wins = true, top3 = true, targets = true, boosts = true,
	zone_points = true, zone_folds = true, deaths = true, best_life = true, byGear = true,
	top_half = true, -- the time capsule's goal (shared/Capsule); missing on summaries queued before it existed
}
local GEAR_KEYS = {folds = true, assists = true, damage = true, seconds = true}

local function friendly(value)
	for _, band in Config.rounding.bands do
		if band.under == nil or value < band.under then
			return math.max(Config.rounding.minimum, math.round(value / band.step) * band.step)
		end
	end
end

local function poolsFor(tier, list)
	local pools = {plain = {}, gear = {}, mode = {}, one_match = {}}
	local tuning = Config.tiers[tier]
	local isDaily = list == "daily"
	local modeMultiplier = if isDaily then Config.multipliers.daily_mode else Config.multipliers.weekly_mode
	local featTier = if isDaily then tier else "easy"
	local featCount = tuning.feat_matches or Config.feats.daily_count

	local function addTotal(pool, action, multiplier, mode)
		local raw = Config.average[action] * tuning.matches * multiplier
		if raw >= Config.offer_cutoff then
			table.insert(pool, {kind = "total", action = action, mode = mode, count = friendly(raw)})
		end
	end

	local function addFeat(pool, action, feat, threshold)
		if threshold ~= nil then
			table.insert(pool, {kind = "feat", action = action, feat = feat, threshold = threshold, count = featCount})
		end
	end

	local actions = {}
	for action in Config.average do
		table.insert(actions, action)
	end
	table.sort(actions)
	for _, action in actions do
		if ZONE_ACTIONS[action] then
			if tuning.allow_mode then addTotal(pools.mode, action, modeMultiplier, "CONTROL") end
		else
			addTotal(pools.plain, action, 1)
			if GEAR_ACTIONS[action] then addTotal(pools.gear, action, Config.multipliers.gear) end
			if tuning.allow_mode and MODE_ACTIONS[action] then
				for _, mode in MODES do
					addTotal(pools.mode, action, modeMultiplier, mode)
				end
			end
			if ONE_MATCH_ACTIONS[action] then
				addFeat(pools.one_match, action, "one_match", friendly(Config.average[action] * Config.feats.one_match[featTier]))
			end
		end
	end
	addFeat(pools.plain, "best_life", "best_life", Config.feats.best_life[featTier])
	addFeat(pools.plain, "deaths", "deaths", Config.feats.max_deaths[featTier])
	return pools
end

local POOLS = {}
for list, tiers in TIERS do
	for _, tier in tiers do
		POOLS[tier] = poolsFor(tier, list)
	end
end

local function weekOf(day)
	return (day + TIME.monday_offset) // TIME.days_per_week
end

local function plainTable(value)
	return type(value) == "table" and getmetatable(value) == nil
end

local function onlyKeys(value, keys)
	if not plainTable(value) then return false end
	for key in value do
		if not keys[key] then return false end
	end
	return true
end

local function numberInRange(value, maximum)
	return type(value) == "number" and value >= 0 and value <= maximum
end

local function wholeInRange(value, maximum)
	return numberInRange(value, maximum) and value % 1 == 0
end

local function gearId(value)
	return type(value) == "string" and value ~= ""
end

-- Owned is a dense array of eligible gear IDs. Sort unique IDs for stable seeded picks.
local function ownedGear(owned)
	if not plainTable(owned) then return nil end
	local ids, set = {}, {}
	local size, entries = #owned, 0
	for index, id in owned do
		if not wholeInRange(index, size) or index < 1 or not gearId(id) then return nil end
		entries += 1
		if not set[id] then
			set[id] = true
			table.insert(ids, id)
		end
	end
	if entries ~= size then return nil end
	table.sort(ids)
	return ids, set
end

local function validSeed(seed)
	return type(seed) == "number" and math.abs(seed) <= MAX_INTEGER and seed % 1 == 0
end

local function periodRandom(seed, period)
	-- Keep seed + period representable even at the upper edge of Random's seed range.
	if seed > MAX_INTEGER - period then
		return Random.new(-MAX_INTEGER + (period - (MAX_INTEGER - seed) - 1))
	end
	return Random.new(seed + period)
end

local function goal(mission)
	return if mission.kind == "total" and mission.action == "minutes" then mission.count * TIME.seconds_per_minute else mission.count
end

Missions.goal = goal

local function isFinished(mission)
	return mission.progress >= goal(mission)
end

local function validMission(mission, tier)
	if not onlyKeys(mission, MISSION_KEYS) or mission.tier ~= tier or type(mission.claimed) ~= "boolean"
		or type(mission.action) ~= "string" or not wholeInRange(mission.count, MAX_INTEGER) or mission.count < 1
		or (mission.mode ~= nil and not table.find(MODES, mission.mode)) then
		return false
	end
	if mission.gear ~= nil and (not gearId(mission.gear) or mission.mode ~= nil
		or mission.kind ~= "total" or not GEAR_ACTIONS[mission.action]) then
		return false
	end

	local progressValid
	if mission.kind == "total" then
		if not Config.average[mission.action] or mission.feat ~= nil or mission.threshold ~= nil then return false end
		-- The goal for minutes is stored in minutes, while progress is stored in seconds.
		if goal(mission) > MAX_INTEGER then return false end
		if mission.action == "damage" or mission.action == "minutes" then
			progressValid = numberInRange(mission.progress, MAX_INTEGER)
		else
			progressValid = wholeInRange(mission.progress, MAX_INTEGER)
		end
	elseif mission.kind == "feat" then
		if not numberInRange(mission.threshold, MAX_INTEGER) then return false end
		if mission.feat == "one_match" then
			if mission.mode ~= nil or not Config.average[mission.action] then return false end
		elseif (mission.feat ~= "best_life" and mission.feat ~= "deaths") or mission.action ~= mission.feat then
			return false
		end
		progressValid = wholeInRange(mission.progress, mission.count)
	else
		return false
	end
	return progressValid and (not mission.claimed or isFinished(mission))
end

local function validList(list, tiers)
	for index in list do
		if not wholeInRange(index, #tiers) or index < 1 then return false end
	end
	local actions, hasMode = {}, false
	for index, tier in tiers do
		local mission = list[index]
		if not validMission(mission, tier) or actions[mission.action] then return false end
		if mission.mode then
			if hasMode then return false end
			hasMode = true
		end
		actions[mission.action] = true
	end
	return true
end

function Missions.defaults()
	return {
		day = 0, week = 0, daily = {}, weekly = {}, dailySwaps = 0, weeklySwaps = 0,
		dailiesDone = 0, fixedClaimed = false, calendar = EMPTY_CALENDAR,
	}
end

function Missions.valid(state)
	if not onlyKeys(state, STATE_KEYS) or not wholeInRange(state.day, MAX_DAY) or state.week ~= weekOf(state.day)
		or not wholeInRange(state.dailySwaps, #Config.swaps.daily_prices)
		or not wholeInRange(state.weeklySwaps, Config.swaps.weekly_limit)
		or not wholeInRange(state.dailiesDone, Config.fixed.target)
		or type(state.fixedClaimed) ~= "boolean" or (state.fixedClaimed and state.dailiesDone < Config.fixed.target)
		or type(state.calendar) ~= "string" or #state.calendar ~= TIME.days_per_week or state.calendar:find("[^01]")
		or not plainTable(state.daily) or not plainTable(state.weekly) then
		return false
	end
	if next(state.daily) == nil and next(state.weekly) == nil then
		return state.day == 0 and state.dailySwaps == 0 and state.weeklySwaps == 0 and state.dailiesDone == 0
			and state.calendar == EMPTY_CALENDAR
	end
	return validList(state.daily, TIERS.daily) and validList(state.weekly, TIERS.weekly)
end

local function copyState(state)
	local result = table.clone(state)
	for list in TIERS do
		result[list] = {}
		for index, mission in state[list] do
			result[list][index] = table.clone(mission)
		end
	end
	return result
end

local function chooseMission(tier, list, index, ids, random)
	local blocked, hasMode = {}, false
	for slot, mission in list do
		-- A replacement must also differ from the action already in its own slot.
		blocked[mission.action] = true
		hasMode = hasMode or (slot ~= index and mission.mode ~= nil)
	end

	local pools = POOLS[tier]
	local condition, candidates = "plain", nil
	if random:NextNumber() < Config.condition_chance then
		local available = {}
		for _, name in CONDITIONS do
			if (name ~= "gear" or #ids > 0) and (name ~= "mode" or not hasMode) then
				local shapes = {}
				for _, shape in pools[name] do
					if not blocked[shape.action] then table.insert(shapes, shape) end
				end
				if #shapes > 0 then table.insert(available, {name = name, shapes = shapes}) end
			end
		end
		if #available > 0 then
			local picked = available[random:NextInteger(1, #available)]
			condition, candidates = picked.name, picked.shapes
		end
	end
	if not candidates then
		candidates = {}
		for _, shape in pools.plain do
			if not blocked[shape.action] then table.insert(candidates, shape) end
		end
	end

	local mission = table.clone(candidates[random:NextInteger(1, #candidates)])
	mission.tier, mission.progress, mission.claimed = tier, 0, false
	if condition == "gear" then mission.gear = ids[random:NextInteger(1, #ids)] end
	return mission
end

local function refreshList(state, list, reset, ids, owned, random, paid)
	local changed = reset
	if reset then
		for _, mission in state[list] do
			if not mission.claimed and isFinished(mission) then
				table.insert(paid, table.clone(Config.tiers[mission.tier].reward))
			end
		end
		state[list] = {}
	end
	for index, tier in TIERS[list] do
		local mission = state[list][index]
		if not mission or (mission.gear and not owned[mission.gear] and not isFinished(mission)) then
			state[list][index] = chooseMission(tier, state[list], index, ids, random)
			changed = true
		end
	end
	return changed
end

-- Returns the refreshed state, flat rewards and whether any saved field changed.
function Missions.refresh(state, now, owned, seed)
	if not Missions.valid(state) then return nil, "invalid_mission_state" end
	if not wholeInRange(now, TIME.max_timestamp) then return nil, "invalid_time" end
	if not validSeed(seed) then return nil, "invalid_seed" end
	local ids, ownedSet = ownedGear(owned)
	if not ids then return nil, "invalid_owned_gear" end

	local day = now // TIME.seconds_per_day
	local week = weekOf(day)
	if day < state.day then return nil, "stale_period" end
	local empty = next(state.daily) == nil
	local newDay, newWeek = empty or day ~= state.day, empty or week ~= state.week
	local result, paid = copyState(state), {}
	local changedDaily = refreshList(result, "daily", newDay, ids, ownedSet, periodRandom(seed, day), paid)
	local changedWeekly = refreshList(result, "weekly", newWeek, ids, ownedSet, periodRandom(seed, week), paid)
	if newDay then result.dailySwaps = 0 end
	if newWeek then
		if not result.fixedClaimed and result.dailiesDone >= Config.fixed.target then
			table.insert(paid, table.clone(Config.fixed.reward))
		end
		result.weeklySwaps, result.dailiesDone = 0, 0
		result.fixedClaimed, result.calendar = false, EMPTY_CALENDAR
	end
	result.day, result.week = day, week
	return result, paid, changedDaily or changedWeekly
end

local function validGearStats(stats)
	return onlyKeys(stats, GEAR_KEYS) and wholeInRange(stats.folds, MAX_INTEGER)
		and wholeInRange(stats.assists, MAX_INTEGER) and numberInRange(stats.damage, MAX_INTEGER)
		and numberInRange(stats.seconds, MAX_INTEGER)
end

local function validSummary(summary)
	if not onlyKeys(summary, SUMMARY_KEYS) or type(summary.eligible) ~= "boolean"
		or not wholeInRange(summary.completedAt, TIME.max_timestamp) or not MatchRules.mode(summary.mode)
		or not numberInRange(summary.damage, MAX_INTEGER) or not numberInRange(summary.seconds, MAX_INTEGER)
		or not wholeInRange(summary.wins, 1) or not wholeInRange(summary.top3, 1)
		or (summary.top_half ~= nil and not wholeInRange(summary.top_half, 1))
		or not plainTable(summary.byGear) then
		return false
	end
	for _, field in {"folds", "assists", "paper", "targets", "boosts", "zone_points", "zone_folds", "deaths", "best_life"} do
		if not wholeInRange(summary[field], MAX_INTEGER) then return false end
	end
	for id, stats in summary.byGear do
		if not gearId(id) or not validGearStats(stats) then return false end
	end
	return true
end

-- Counted only when the match ends, never in the live view: playing the match, winning, the top 3, and
-- "folded N times or fewer" (Alan 2026-11-18).
local END_ONLY = {matches = true, wins = true, top3 = true, deaths = true}

local function featValue(action, summary)
	return if action == "matches" then 1 elseif action == "minutes" then summary.seconds / TIME.seconds_per_minute else summary[action]
end

local function earnedProgress(mission, summary, live)
	if live and END_ONLY[mission.action] then return 0 end
	-- A "Team matches" mission counts in the day's red-against-blue modes too (Airspace has its own missions).
	if mission.mode and mission.mode ~= summary.mode
		and not (mission.mode == "TDM" and summary.mode ~= "CONTROL" and MatchRules.teams(summary.mode)) then return 0 end
	if mission.kind == "feat" then
		local value = featValue(mission.action, summary)
		local met = if mission.feat == "deaths" then value <= mission.threshold else value >= mission.threshold
		return if met then 1 else 0
	end
	if mission.action == "matches" then return 1 end
	local stats = summary
	if mission.gear then stats = summary.byGear[mission.gear] end
	local field = if mission.action == "minutes" then "seconds" else mission.action
	return if stats then stats[field] else 0
end

-- live: the view sent while a match is played (never saved): the match's running counts on top of the saved progress,
-- END_ONLY actions left for the end, and each open feat given `match`, the running number it's chasing ("5 / 9").
function Missions.applyMatch(state, summary, live)
	if not Missions.valid(state) then return nil, "invalid_mission_state" end
	if not validSummary(summary) then return nil, "invalid_match_summary" end
	local result, finished = copyState(state), {}
	if not summary.eligible then return result, finished end
	if next(state.daily) == nil or summary.completedAt // TIME.seconds_per_day ~= state.day then
		return nil, "refresh_required"
	end

	for _, list in {"daily", "weekly"} do
		for _, mission in result[list] do
			if not isFinished(mission) then
				if live and mission.kind == "feat" and not END_ONLY[mission.action] then
					mission.match = featValue(mission.action, summary)
				end
				mission.progress = math.min(MAX_INTEGER, mission.progress + earnedProgress(mission, summary, live))
				if isFinished(mission) then
					table.insert(finished, table.clone(mission))
					if list == "daily" then
						result.dailiesDone = math.min(Config.fixed.target, result.dailiesDone + 1)
					end
				end
			end
		end
	end
	Missions.starDay(result)
	return result, finished
end

-- A goal the running match has just reached is kept at once (Alan 2026-12-23: the hangar said Claim!, the save knew nothing
-- of it until the match ended). Only finished goals: the match's end adds the rest, and passes over finished ones.
function Missions.bank(state, summary)
	local shown, finished = Missions.applyMatch(state, summary, true)
	if not shown then return nil, finished end
	local result = copyState(state)
	for list in TIERS do
		for index, mission in result[list] do
			if isFinished(shown[list][index]) then mission.progress = shown[list][index].progress end
		end
	end
	result.dailiesDone, result.calendar = shown.dailiesDone, shown.calendar
	return result, finished
end

-- The week's calendar gets the day's gold star once STAR_DAILIES of today's dailies are done (Alan 2026-12-04).
function Missions.starDay(state)
	local done = 0
	for _, mission in state.daily do if isFinished(mission) then done += 1 end end
	if done >= STAR_DAILIES then
		local weekday = (state.day + TIME.monday_offset) % TIME.days_per_week + 1
		state.calendar = state.calendar:sub(1, weekday - 1) .. "1" .. state.calendar:sub(weekday + 1)
	end
end

function Missions.validSlot(list, index)
	if type(list) ~= "string" then return false end
	local size = if list == "fixed" then 1 elseif TIERS[list] then #TIERS[list] else 0
	return wholeInRange(index, size) and index > 0
end

local function atIndex(state, list, index)
	if list ~= "fixed" and Missions.validSlot(list, index) then
		return state[list][index]
	end
	return nil
end

-- The fixed card is a singleton, so its index can be omitted.
function Missions.claim(state, list, index)
	if not Missions.valid(state) then return nil, "invalid_mission_state" end
	if list == "fixed" then
		if index ~= nil and index ~= 1 then return nil, "invalid_mission" end
		if state.fixedClaimed or state.dailiesDone < Config.fixed.target then return nil, "not_claimable" end
		local result = copyState(state)
		result.fixedClaimed = true
		return result, table.clone(Config.fixed.reward)
	end
	local mission = atIndex(state, list, index)
	if not mission then return nil, "invalid_mission" end
	if mission.claimed or not isFinished(mission) then return nil, "not_claimable" end
	local result = copyState(state)
	result[list][index].claimed = true
	return result, table.clone(Config.tiers[mission.tier].reward)
end

-- Claim all (Alan 2026-12-18): the finished goals that pay at once, as { list, index } slots. A goal whose reward
-- holds a chest is left out: its own Claim! asks "Skin chest or Trail chest?".
function Missions.payNow(state)
	local slots = {}
	local function try(list, index)
		local claimed, reward = Missions.claim(state, list, index)
		if not claimed then return end
		for key in reward do if key ~= "paper" and key ~= "xp" then return end end
		table.insert(slots, { list, index })
	end
	for _, list in { "daily", "weekly" } do
		for index in type(state) == "table" and type(state[list]) == "table" and state[list] or {} do try(list, index) end
	end
	try("fixed", 1)
	return slots
end

function Missions.swapPrice(state, list, index)
	if not Missions.valid(state) then return nil, "invalid_mission_state" end
	local mission = atIndex(state, list, index)
	if not mission then return nil, "invalid_mission" end
	if isFinished(mission) then return nil, "not_swappable" end
	if list == "daily" then
		local price = Config.swaps.daily_prices[state.dailySwaps + 1]
		if price == nil then return nil, "swap_limit" end
		return price
	end
	if state.weeklySwaps >= Config.swaps.weekly_limit then return nil, "swap_limit" end
	return Config.swaps.weekly_rate * Config.tiers[mission.tier].paper_value * (state.weeklySwaps + 1)
end

function Missions.swap(state, list, index, owned, seed)
	local price, reason = Missions.swapPrice(state, list, index)
	if price == nil then return nil, reason end
	if not validSeed(seed) then return nil, "invalid_seed" end
	local ids = ownedGear(owned)
	if not ids then return nil, "invalid_owned_gear" end
	local result = copyState(state)
	local counter = list .. "Swaps"
	local tier = result[list][index].tier
	result[list][index] = chooseMission(tier, result[list], index, ids, periodRandom(seed, state[counter]))
	result[counter] += 1
	return result, price
end

return Missions
