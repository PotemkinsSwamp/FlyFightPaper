-- Rank Points (Alan 2026-12-31, docs/decisions/2026-12-31-board-rank-and-duels.md): the number that says who is best. Everybody starts a season
-- at 0 and it never goes below; the best player has the most. Scored like PilotRating (who you beat counts), and every per_rank points is a rank.
-- The saved part: { season, points, best }, best = the season's highest, so a rank once reached stays. Pure; numbers: config/gameplay.json ranks.
local Generated = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper").Generated.Gameplay
local Config, Start = require(Generated).ranks, require(Generated).bots.rating.start
local Rating = require(script.Parent.PilotRating)
local Points = { SEASON = Config.season }

-- This season's points and the season's highest; an older season's are gone.
function Points.of(saved)
	if type(saved) ~= "table" or saved.season ~= Config.season then return 0, 0 end
	return saved.points, saved.best
end
function Points.valid(saved)
	if saved == nil then return true end
	if type(saved) ~= "table" then return false end
	for key in saved do if key ~= "season" and key ~= "points" and key ~= "best" then return false end end
	for _, key in { "season", "points", "best" } do
		local n = saved[key]
		if type(n) ~= "number" or n % 1 ~= 0 or n < 0 or n > 1e6 then return false end
	end
	return saved.points <= saved.best
end
-- The save's part after a change (whole points, signed), or after the first rank a beginner gets (never lower than what they have).
function Points.add(saved, change, first)
	local points, best = Points.of(saved)
	points = math.max(0, points + (change or 0), first or 0)
	return { season = Config.season, points = points, best = math.max(best, points) }
end
-- 1 to 10, for Ranks.NAMES and the badges.
function Points.rank(points) return math.clamp(points // Config.per_rank + 1, 1, 10) end
-- The best rank ever, over all seasons: what is stored (extensions.topRank), or the best of the saved season, old or not.
function Points.top(saved, stored)
	local top = type(stored) == "number" and math.clamp(stored // 1, 1, 10) or 1
	return math.max(top, type(saved) == "table" and type(saved.best) == "number" and Points.rank(saved.best) or 1)
end

-- How strong somebody is as an opponent, on PilotRating's scale: what their points or their hidden rating say, whichever is more (a strong
-- player's points start the season at 0).
function Points.strength(points, rating) return math.max(Start + points, rating or 0) end

-- What `points` gain or lose: `people` and `bots` are changes already scored. Bots alone never carry anybody past people_only_from.
function Points.change(points, people, bots)
	if bots > 0 then bots = math.max(0, math.min(bots, Config.people_only_from - 1 - points)) end
	return math.max(-points, math.round(people + bots))
end
-- A counted match. Lists of { strength, person = true or nil }, as PilotRating.matchChange takes them.
function Points.match(points, rated, folds, deaths, above, below)
	local function only(person)
		local out = {}
		for i, list in { folds, deaths, above, below } do
			out[i] = {}
			for _, one in list do if (one.person == true) == person then table.insert(out[i], one[1]) end end
		end
		return Rating.matchChange(Start + points, rated, out[1], out[2], out[3], out[4])
	end
	return Points.change(points, only(true), only(false))
end
-- A duel of `size` a side against enemies of these strengths; person: one of them is.
function Points.duel(points, foes, won, size, person)
	local total = 0
	for _, one in foes do total += one end
	local change = Config.duel_k / size * ((won and 1 or 0) - Rating.expected(Start + points, total / #foes))
	return Points.change(points, person and change or 0, person and 0 or change)
end
-- The first rank, from the takedowns a match over all beginner matches (Alan 2026-12-30: only the four lowest).
function Points.first(takedowns, matches)
	local average, at = takedowns / math.max(1, matches), 0
	for i, line in Config.first_takedowns do if average >= line then at = i end end
	return at * Config.per_rank
end

return Points
