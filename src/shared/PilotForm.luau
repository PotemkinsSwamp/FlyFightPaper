-- How well somebody has been flying (docs/plan/REAL-OPPONENTS-PLAN.md, "The bot"): their last ten matches as a bot level,
-- 1 (rookie) to 4 (ace). Pure; the matches go in the save.
-- Weights: how well each sign told the next match's takedowns (that plan's table). Anchors, a minute:
--   takedowns: rookie bot 0.33, regular 0.81, veteran and ace 1.7 (COME-BACK-TOMORROW-PLAN), so 1.7 sits between 3 and 4.
--   damage: the takedown anchors x 150, what a takedown takes. TO BE CHECKED against match records.
--   share of shots that hit: new players' middle is 0.024 to 0.047 (EASY-AIM-PLAN), the rest guessed. TO BE CHECKED.
--   crashes: people with few matches 1.01, with ten or more 0.48; 1.5 and 0 guessed. TO BE CHECKED.
-- ponytail: hits are counted over all guns together, so a spraying gun reads low; per gun when the records have the anchors.
local Rating = require(script.Parent.PilotRating)

local Form = {}
Form.NUMBERS = table.freeze({
	keep = 10, -- matches remembered
	fade = 0.8, -- each older match counts this much of the one after it
	shortest = 60, -- seconds flown before a match says anything
	full = 3, -- matches before the form alone decides
	trust = 10, -- rated matches before the rating alone does (since 2027-01-01 it follows the fights won against bots, which these signs only guess at)
	crashy = 1, -- crashes a minute
	weight = { damage = 0.66, takedowns = 0.65, hits = 0.48, crashes = 0.3 },
	anchors = { -- { a value, its level }, rising levels
		takedowns = { { 0.33, 1 }, { 0.81, 2 }, { 1.7, 3.5 }, { 2, 4 } },
		damage = { { 50, 1 }, { 120, 2 }, { 255, 3.5 }, { 300, 4 } },
		hits = { { 0.03, 1 }, { 0.06, 2 }, { 0.1, 3 }, { 0.15, 4 } },
		crashes = { { 1.5, 1 }, { 1, 2 }, { 0.5, 3 }, { 0, 4 } },
	},
	tops = { seconds = 3600, damage = 100000, takedowns = 500, downs = 500, crashes = 500, shots = 100000, hits = 100000 },
})
local N = Form.NUMBERS

-- match: { seconds (flown), damage (dealt), takedowns, downs, crashes, shots, hits }; a missing one is 0.
function Form.row(match)
	local row = {}
	for field, top in N.tops do
		local n = match[field]
		row[field] = math.clamp(math.floor((type(n) == "number" and n == n and n or 0) + .5), 0, top)
	end
	return row
end

-- A pilot's flight record (FlightService:newRecord) as a row's fields; the seconds flown come from elsewhere.
function Form.read(record)
	return { damage = record.damage, takedowns = record.kills, downs = record.deaths, crashes = record.collisionDeaths, shots = record.shots, hits = record.hits }
end

-- A saved list with whatever is odd in it repaired or dropped.
function Form.clean(list)
	local good = {}
	if type(list) ~= "table" then return good end
	for i = 1, N.keep do
		if type(list[i]) ~= "table" then continue end
		local row = Form.row(list[i])
		if row.seconds >= N.shortest then table.insert(good, row) end
	end
	return good
end

function Form.add(list, row)
	local new = Form.clean(list)
	if row.seconds >= N.shortest then
		table.insert(new, 1, row)
		new[N.keep + 1] = nil
	end
	return new
end

function Form.valid(list)
	if list == nil then return true end
	if type(list) ~= "table" then return false end
	local count = 0
	for _ in list do count += 1 end
	if count > N.keep then return false end
	for i = 1, count do
		local row = list[i]
		if type(row) ~= "table" then return false end
		for field in row do
			if not N.tops[field] then return false end
		end
		for field, top in N.tops do
			local n = row[field]
			if type(n) ~= "number" or n % 1 ~= 0 or n < 0 or n > top then return false end
		end
	end
	return true
end

local function read(anchors, value)
	local way = anchors[1][1] < anchors[2][1] and 1 or -1 -- (crashes: less is better)
	for i, high in anchors do
		if value * way <= high[1] * way then
			local low = anchors[i - 1]
			if not low then return high[2] end
			return low[2] + (high[2] - low[2]) * (value - low[1]) / (high[1] - low[1])
		end
	end
	return anchors[#anchors][2]
end

local function totals(list, fade)
	local sum, weight = {}, 1
	for field in N.tops do sum[field] = 0 end
	for _, row in list do
		for field in N.tops do sum[field] += row[field] * weight end
		weight *= fade
	end
	return sum
end

-- rated: the matches that have moved the rating so far.
function Form.level(list, rating, rated)
	local trust = math.min((rated or 0) / N.trust, 1)
	local own = Rating.level(rating)
	list = Form.clean(list)
	local count = #list
	if count == 0 then return own end
	local sum = totals(list, N.fade)
	local minutes = math.max(sum.seconds, 1) / 60
	local signs = {
		damage = sum.damage / minutes, takedowns = sum.takedowns / minutes,
		hits = sum.hits / math.max(sum.shots, 1), crashes = sum.crashes / minutes,
	}
	local level, weights = 0, 0
	for sign, weight in N.weight do
		level += read(N.anchors[sign], signs[sign]) * weight
		weights += weight
	end
	return math.clamp(own + (level / weights - own) * math.min(count / N.full, 1) * (1 - trust), 0, Rating.TOP)
end

-- A lot of walls: the bot then fights up in the open.
function Form.crashy(list)
	local sum = totals(Form.clean(list), 1)
	return sum.seconds > 0 and sum.crashes / (sum.seconds / 60) >= N.crashy
end

return Form
