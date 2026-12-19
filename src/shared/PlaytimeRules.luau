local Economy = require(script.Parent.Parent.Generated.Economy)
local Config = Economy.playtime
local MathUtil = require(script.Parent.MathUtil)

-- The map starts over (Alan 2026-12-01, docs/plan/PLAYTIME-REWARDS-PLAN.md). `day` is the map's number: it was the UTC
-- day while there was one chart a day, and a new map is the next number, so saves needed no change. Time played past
-- the treasure counts toward the next map, up to one more map (CARRY).
local BOX_COUNT = 16
local CAP = BOX_COUNT * Config.box_seconds
local Rules = { BOX_COUNT = BOX_COUNT, CAP = CAP, CARRY = 2 * CAP }

local wheelWeight = 0
for _, entry in ipairs(Config.chest.wheel) do
	wheelWeight += entry.weight
end

function Rules.fresh(day)
	return { day = day, seconds = 0, taken = 0 }
end

function Rules.forDay(state, day)
	if state.day == day then return state end
	if state.day < day then return Rules.fresh(day) end
	return nil, "stale_day"
end

function Rules.earned(seconds)
	return math.clamp(math.floor(seconds / Config.box_seconds), 0, BOX_COUNT)
end

function Rules.add(state, seconds)
	if not MathUtil.isInteger(seconds, 1, Config.max_add_seconds) then return nil, "invalid_seconds" end
	local total = math.min(Rules.CARRY, state.seconds + seconds)
	local newlyEarned = {}
	for box = Rules.earned(state.seconds) + 1, Rules.earned(total) do
		table.insert(newlyEarned, box)
	end
	return { day = state.day, seconds = total, taken = state.taken }, newlyEarned
end

function Rules.isTaken(state, box)
	return MathUtil.isInteger(box, 1, BOX_COUNT) and bit32.btest(state.taken, bit32.lshift(1, box - 1))
end

function Rules.canTake(state, box)
	if not MathUtil.isInteger(box, 1, BOX_COUNT) then return false, "invalid_box" end
	if box > Rules.earned(state.seconds) then return false, "not_earned" end
	if Rules.isTaken(state, box) then return false, "taken" end
	-- An earned prize is never lost: the treasure, which starts the next map, waits until the stops before it are taken.
	if box == BOX_COUNT and state.taken ~= bit32.lshift(1, BOX_COUNT - 1) - 1 then return false, "stops_waiting" end
	return true
end

function Rules.take(state, box)
	local ok, reason = Rules.canTake(state, box)
	if not ok then return nil, reason end
	if box == BOX_COUNT then return { day = state.day + 1, seconds = state.seconds - CAP, taken = 0 } end
	return { day = state.day, seconds = state.seconds, taken = bit32.bor(state.taken, bit32.lshift(1, box - 1)) }
end

-- On a join: after more than away_seconds away the map starts over, unless its treasure is waiting (then the next map
-- starts when it's opened). The stops already earned on the old map are taken for the player first (the caller).
function Rules.startsOver(state, awaySeconds)
	return awaySeconds > Economy.away_seconds and Rules.earned(state.seconds) < BOX_COUNT
end

function Rules.ready(state)
	local ready = 0
	for box = 1, Rules.earned(state.seconds) do
		if not Rules.isTaken(state, box) then ready += 1 end
	end
	return ready
end

function Rules.nextBox(state)
	local box = Rules.earned(state.seconds) + 1
	if box > BOX_COUNT then return nil end
	return box, box * Config.box_seconds - state.seconds
end

function Rules.prize(box)
	if MathUtil.isInteger(box, 1, BOX_COUNT) then return Config.boxes[box] end
	return nil
end

function Rules.counts(inMatch, idleSeconds)
	return inMatch == true and idleSeconds < Config.idle_seconds
end

function Rules.wheel()
	local wheel = {}
	for index, entry in ipairs(Config.chest.wheel) do
		wheel[index] = { prize = entry.prize, weight = entry.weight, percent = entry.weight * 100 / wheelWeight }
	end
	return wheel
end

function Rules.wheelIndex(roll)
	if not MathUtil.isFinite(roll) or roll < 0 or roll >= 1 then return nil end
	local cumulative = 0
	for index, entry in ipairs(Config.chest.wheel) do
		cumulative += entry.weight
		if roll < cumulative / wheelWeight then return index end
	end
end

function Rules.chestPrize(choice, roll)
	if choice == "paper" then return Config.chest.paper end
	if choice == "boosts" then return Config.chest.boosts end
	if choice == "spin" then
		local index = Rules.wheelIndex(roll)
		if not index then return nil, "invalid_roll" end
		return Config.chest.wheel[index].prize, index
	end
	return nil, "invalid_choice"
end

-- What boost time is worth to a player whose "2x forever" pass covers it.
function Rules.boostPaper(seconds) return math.floor(Config.boost_covered_paper_per_hour * seconds / 3600) end

function Rules.covered(prize, permanentPaper, permanentXP)
	local covered = table.clone(prize)
	if permanentPaper and covered.paper_seconds then
		covered.paper = (covered.paper or 0) + Rules.boostPaper(covered.paper_seconds)
		covered.paper_seconds = nil
	end
	if permanentXP and covered.xp_seconds then
		covered.paper = (covered.paper or 0) + Rules.boostPaper(covered.xp_seconds)
		covered.xp_seconds = nil
	end
	return covered
end

return Rules
