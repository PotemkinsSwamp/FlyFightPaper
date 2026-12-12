-- The beta time capsule's goals (docs/decisions/2026-12-12-time-capsule.md, docs/plan/BETA-TESTER-REWARD-PLAN.md):
-- eight goals earned in the beta; all done = the capsule is the player's. Kept in the save as `capsule` (missing = none
-- started). Counted from matches that counted (the missions' rule: RoundRuntime's summary, `eligible`), a chest
-- opening, and a saved build that isn't the starter plane (ProfileService). Its numbers: config/economy.json
-- `time_capsule`.
local Config = require(script.Parent.Parent.Generated.Economy).time_capsule
local Capsule = {}

local SECONDS_PER_DAY = 86400
-- In the order players read them. `need`: a counted goal's number; without it the goal is one tick.
Capsule.GOALS = table.freeze({
	table.freeze({ id = "chest", text = "Open a chest" }),
	table.freeze({ id = "matches", text = "Finish " .. Config.matches .. " matches", need = Config.matches }),
	table.freeze({ id = "folds", text = "Fold " .. Config.folds .. " planes", need = Config.folds }),
	table.freeze({ id = "days", text = "Play on " .. Config.days .. " different days", need = Config.days }),
	table.freeze({ id = "weapons", text = "Fold a plane with " .. Config.weapons .. " different weapons", need = Config.weapons }),
	table.freeze({ id = "half", text = "Finish in the top half once" }),
	table.freeze({ id = "target", text = "Find a hidden paper target" }),
	table.freeze({ id = "build", text = "Save your own plane build" }),
})
local TICKS = { chest = true, half = true, target = true, build = true }

local function whole(n, max) return type(n) == "number" and n % 1 == 0 and n >= 0 and n <= max end

function Capsule.fresh()
	return { matches = 0, folds = 0, days = {}, weapons = {}, chest = false, half = false, target = false, build = false, earned = false }
end

local function copy(state)
	local s = table.clone(state or Capsule.fresh())
	s.days, s.weapons = table.clone(s.days), table.clone(s.weapons)
	return s
end

-- How far a goal is: its count (never past its number), or 0 / 1 for a tick.
function Capsule.have(state, id)
	state = state or Capsule.fresh()
	local v = state[id]
	if type(v) == "table" then return #v end
	if type(v) == "boolean" then return v and 1 or 0 end
	return v
end

-- Every goal in order as { id, text, have, need, done }, and how many are done.
function Capsule.progress(state)
	local rows, done = {}, 0
	for i, goal in Capsule.GOALS do
		local need = goal.need or 1
		local have = Capsule.have(state, goal.id)
		rows[i] = { id = goal.id, text = goal.text, have = have, need = need, done = have >= need, counted = goal.need ~= nil }
		if have >= need then done += 1 end
	end
	return rows, done
end

-- Earned once, kept for good: a later change to the goals never takes a capsule back.
function Capsule.earned(state)
	return state ~= nil and state.earned == true
end

local function settle(s)
	local _, done = Capsule.progress(s)
	if done == #Capsule.GOALS then s.earned = true end
	return s
end

-- A one-tick goal done outside a match: "chest" (any chest opened) or "build" (a saved build that isn't the starter).
function Capsule.tick(state, id)
	assert(TICKS[id], "not a tick goal")
	if state and state[id] then return state end
	local s = copy(state)
	s[id] = true
	return settle(s)
end

-- Studio's dev buttons (ProfileService devCapsule): the first goal not yet done is done. Returns the state unchanged
-- when none is left.
function Capsule.finishNext(state)
	for _, row in Capsule.progress(state) do
		if not row.done then
			local s = copy(state)
			if row.id == "days" then s.days = {}; for day = 1, Config.days do s.days[day] = day end
			elseif row.id == "weapons" then s.weapons = {}; for n = 1, Config.weapons do s.weapons[n] = "dev" .. n end
			elseif row.counted then s[row.id] = row.need
			else s[row.id] = true end
			return settle(s)
		end
	end
	return state
end

-- A match that counted. summary: RoundRuntime:missionSummary's table; isWeapon(id): its byGear also holds the plane's
-- parts. Returns the state unchanged for a match that didn't count or a summary it can't read.
function Capsule.match(state, summary, isWeapon)
	if type(summary) ~= "table" or summary.eligible ~= true or not whole(summary.completedAt, 2 ^ 40)
		or not whole(summary.folds, 2 ^ 40) or type(summary.byGear) ~= "table" then return state end
	local s = copy(state)
	s.matches = math.min(s.matches + 1, Config.matches)
	s.folds = math.min(s.folds + summary.folds, Config.folds)
	local day = summary.completedAt // SECONDS_PER_DAY -- the game's day (UTC), as the missions count it
	if #s.days < Config.days and not table.find(s.days, day) then table.insert(s.days, day) end
	local ids = {}
	for id, stats in summary.byGear do
		if type(id) == "string" and type(stats) == "table" and whole(stats.folds, 2 ^ 40) and stats.folds > 0 and isWeapon(id) then table.insert(ids, id) end
	end
	table.sort(ids)
	for _, id in ids do
		if #s.weapons < Config.weapons and not table.find(s.weapons, id) then table.insert(s.weapons, id) end
	end
	if summary.top_half == 1 then s.half = true end
	if whole(summary.targets, 2 ^ 40) and summary.targets > 0 then s.target = true end
	return settle(s)
end

-- A saved capsule is well formed (ProfileSchema). Missing is fine: nothing started.
function Capsule.valid(state)
	if state == nil then return true end
	if type(state) ~= "table" then return false end
	local fresh = Capsule.fresh()
	for key in state do if fresh[key] == nil then return false end end
	for key, value in fresh do if type(state[key]) ~= type(value) then return false end end
	if not whole(state.matches, Config.matches) or not whole(state.folds, Config.folds)
		or #state.days > Config.days or #state.weapons > Config.weapons then return false end
	local seen = {}
	for key, day in state.days do
		if not whole(key, Config.days) or not whole(day, 2 ^ 40) or seen[day] then return false end
		seen[day] = true
	end
	for key, id in state.weapons do
		if not whole(key, Config.weapons) or type(id) ~= "string" or #id == 0 or #id > 64 or seen[id] then return false end
		seen[id] = true
	end
	return true
end

return table.freeze(Capsule)
