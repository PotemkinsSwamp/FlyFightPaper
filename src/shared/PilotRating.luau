-- Pilot rating (Alan 2026-12-08, docs/decisions/2026-12-08-bots-at-players-skill.md): a player's skill from every fight
-- they have had, and the bot level it gives. Pure; the numbers are config/gameplay.json bots.rating.
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Config = require(Root.Generated.Gameplay).bots.rating

local Rating = {}
Rating.TIERS = { "rookie", "regular", "experienced", "ace" } -- bot levels 1 to 4

-- How likely a plane rated `mine` was to win a duel with one rated `theirs` (0 to 1).
function Rating.expected(mine, theirs)
	return 1 / (1 + 10 ^ ((theirs - mine) / Config.scale))
end

-- Bot level: 1 (rookie) to 4 (ace), in between for ratings in between, and the two ends of the ladder: 0 and 5.
Rating.TOP = 5
function Rating.level(rating)
	return math.clamp(1 + (rating - Config.start) / Config.points_per_level, 0, Rating.TOP)
end
-- A bot's rating from its level, and the name (builds, badge, looks) that fits it best.
function Rating.of(level) return Config.start + (level - 1) * Config.points_per_level end
function Rating.tier(level) return Rating.TIERS[math.clamp(math.floor(level + .5), 1, #Rating.TIERS)] end

-- The share of its fights a player of this level should win against a bot of the same level (Alan 2027-01-01: new ones mostly win, the best
-- get a fight).
function Rating.wanted(level)
	local low = math.min(math.floor(level), Rating.TOP - 1)
	local a, b = Config.wins[low + 1], Config.wins[low + 2]
	return a + (b - a) * (level - low)
end

-- One counted match's change, rounded to a whole number. `folds` and `deaths` are the other planes' ratings (a crash is
-- in neither); `above` and `below` the ratings of everyone who finished above and below this player. `rated` = counted
-- matches before this one: a new player's fights count for more, easing to settled over settle_matches.
function Rating.matchChange(rating, rated, folds, deaths, above, below)
	local settle = math.clamp(rated / Config.settle_matches, 0, 1)
	local foldK = Config.fold_k_new + (Config.fold_k_settled - Config.fold_k_new) * settle
	local placeK = Config.place_k_new + (Config.place_k_settled - Config.place_k_new) * settle
	local change = 0
	for _, other in ipairs(folds) do change += foldK * (1 - Rating.expected(rating, other)) end
	for _, other in ipairs(deaths) do change -= foldK * Rating.expected(rating, other) end
	for _, other in ipairs(below) do change += placeK * (1 - Rating.expected(rating, other)) end
	for _, other in ipairs(above) do change -= placeK * Rating.expected(rating, other) end
	return math.round(change)
end

-- The same for fights with bots: the rating rests where the player wins the wanted share against bots of their own level. Winning more means
-- better bots in the next match, winning less easier ones.
function Rating.botChange(rating, rated, folds, deaths)
	local wanted = Rating.wanted(Rating.level(rating))
	local mine = rating + Config.scale * math.log10(wanted / (1 - wanted))
	local k = Config.bot_k_new + (Config.bot_k_settled - Config.bot_k_new) * math.clamp(rated / Config.settle_matches, 0, 1)
	local change = 0
	for _, bot in folds do change += k * (1 - Rating.expected(mine, bot)) end
	for _, bot in deaths do change -= k * Rating.expected(mine, bot) end
	return math.round(math.clamp(change, -Config.most_a_match, Config.most_a_match))
end

-- Lists of { rating, person = true or nil }: the ratings of the people in them, or of the bots.
function Rating.only(person, lists)
	local out = {}
	for i, list in lists do
		out[i] = {}
		for _, one in list do if (one.person == true) == person then table.insert(out[i], one[1]) end end
	end
	return out
end
-- A whole match. The finishing place counts against people only: a wall costs places, and is nobody's win.
function Rating.match(rating, rated, folds, deaths, above, below)
	local people, bots = Rating.only(true, { folds, deaths, above, below }), Rating.only(false, { folds, deaths })
	return Rating.matchChange(rating, rated, people[1], people[2], people[3], people[4]) + Rating.botChange(rating, rated, bots[1], bots[2])
end

-- A bot's level as it takes a seat: the room's average, plus or minus spread (`sample` 0 to 1). `beginners`: someone in the room is not out of
-- beginner rooms yet, so nothing over a regular.
function Rating.botLevel(roomLevel, sample, beginners)
	return math.clamp(roomLevel + (sample * 2 - 1) * Config.spread, 0, beginners and 2 or Rating.TOP)
end

return Rating
