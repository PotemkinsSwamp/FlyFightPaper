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

function Rating.tierRating(tier)
	return Config.tier_ratings[tier] or Config.start
end

-- Bot level 1 (rookie) to 4 (ace), in between for ratings in between.
function Rating.level(rating)
	return math.clamp(1 + (rating - Config.start) / Config.points_per_level, 1, #Rating.TIERS)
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

-- A save from before ratings: a first guess from its lifetime folds per death (5 folds and 10 deaths added, so a few
-- lucky matches don't make an ace): 0.5 or less = level 1, each 0.5 more a level, 2.0 or more = level 4.
function Rating.seed(eliminations, deaths)
	local level = math.clamp(1 + 2 * ((eliminations + 5) / (deaths + 10) - 0.5), 1, #Rating.TIERS)
	return math.round(Config.start + (level - 1) * Config.points_per_level)
end

-- A bot's skill as it takes a seat: the room's average bot level minus below_average, plus or minus spread
-- (`sample` 0 to 1), rounded to a tier. `beginners`: someone in the room has fewer than 5 counted matches, so no
-- veterans or aces.
function Rating.botTier(roomLevel, sample, beginners)
	local level = roomLevel - Config.below_average + (sample * 2 - 1) * Config.spread
	local top = beginners and 2 or #Rating.TIERS
	return Rating.TIERS[math.clamp(math.round(level), 1, top)]
end

return Rating
