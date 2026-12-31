-- The Class Schedule: a special mode each day (docs/plan/COME-BACK-TOMORROW-PLAN.md). Pure: the time comes in as unix seconds and the
-- caller says which modes are built, `ready` = { [mode] = true }.
-- ponytail: past days are worked out again from today's `ready`, so a mode mended late counts as played on its old day. Should that
-- matter (it decides what can be bought), the caller has to pass in what was really played.
local Schedule = {}
Schedule.NUMBERS = table.freeze({
	start = 1799355600, -- Thursday 2027-01-07, 4 pm in New York (21:00 UTC)
	hour = 16, -- a day begins at this hour, New York time
	pickNeeds = 3, -- Players' pick needs this many built modes
})
Schedule.ORDER = table.freeze({ "GRAB", "INK", "HOMEWORK", "GOLD", "LAST", "BLIMP", "PICK" }) -- from the first Thursday on
Schedule.NAMES = table.freeze({
	GRAB = "Paper Grab", INK = "Ink Spill", HOMEWORK = "Steal the Homework", GOLD = "Gold Rush",
	LAST = "Last Plane Flying", BLIMP = "Cardboard Blimp", PICK = "Players' Pick",
})
local N = Schedule.NUMBERS
local WEEKDAYS = { "Thursday", "Friday", "Saturday", "Sunday", "Monday", "Tuesday", "Wednesday" } -- (day 0 of 1970 was a Thursday)

-- New York from UTC, in seconds: summer time from the second Sunday of March to the first Sunday of November.
local function offset(unix)
	local year = os.date("!*t", unix).year
	local function sunday(month, which, hour)
		local first = os.time({ year = year, month = month, day = 1, hour = hour })
		return first + ((8 - os.date("!*t", first).wday) % 7 + (which - 1) * 7) * 86400
	end
	return if unix >= sunday(3, 2, 7) and unix < sunday(11, 1, 6) then -4 * 3600 else -5 * 3600
end
local function dayNumber(unix)
	return math.floor((unix + offset(unix) - N.hour * 3600) / 86400)
end
local FIRST = dayNumber(N.start)

-- The mode of every day from the start to day `last` (0 = the first), and the modes that have had a day by each.
local function history(last, ready)
	local modes, had, latest, built = {}, {}, nil, 0
	for i = 1, 6 do
		if ready[Schedule.ORDER[i]] then built += 1 end
	end
	for day = 0, last do
		local slot = day % 7 + 1
		local mode = Schedule.ORDER[slot]
		if mode == "PICK" then
			if built < N.pickNeeds then mode = nil end
		elseif not ready[mode] then
			mode = nil
		end
		if not mode then
			for k = 1, 6 do
				local other = Schedule.ORDER[(slot - 1 + k) % 7 + 1]
				if other ~= "PICK" and ready[other] and not had[other] then mode = other;break end
			end
			mode = mode or latest
		end
		if mode and mode ~= "PICK" then had[mode], latest = true, mode end
		modes[day] = mode
	end
	return modes, had
end

function Schedule.today(unix, ready)
	local day = dayNumber(unix) - FIRST
	if day < 0 then return nil end
	return history(day, ready)[day]
end

-- Today and the six days after it (before the start: the first seven).
-- ponytail: a rolling week, so tomorrow is always on the board and every line is what is really coming.
function Schedule.week(unix, ready)
	local day = dayNumber(unix) - FIRST
	local from = math.max(day, 0)
	local modes, week = history(from + 6, ready), {}
	for d = from, from + 6 do
		table.insert(week, { mode = modes[d], weekday = WEEKDAYS[(FIRST + d) % 7 + 1], isToday = d == day, isTomorrow = d == day + 1 })
	end
	return week
end

function Schedule.released(unix, ready)
	local _, had = history(dayNumber(unix) - FIRST, ready)
	return had
end

function Schedule.nextAt(unix)
	if unix < N.start then return N.start end
	local there = (dayNumber(unix) + 1) * 86400 + N.hour * 3600 -- New York's clock
	return there - offset(there + 5 * 3600)
end

return Schedule
