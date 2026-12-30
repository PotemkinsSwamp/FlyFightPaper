-- Beginner rooms (docs/plan/BEGINNER-WINS-PLAN.md, Alan 2026-12-22): new players take planes down there without anything
-- looking handed over. The bots are the same planes for everyone in the room; what changes is how each one meets YOU, by
-- your own lifetime takedowns, so two beginners side by side each get their own. Numbers: config/gameplay.json bots.beginner.
local FlightRules = require(script.Parent.FlightRules)
local Config = require(script.Parent.Parent.Generated.Gameplay).bots.beginner

local Beginner = {}

-- Done with beginner rooms: 3 matches with 15 takedowns, or 5 matches whatever happened. A match finished counts even if
-- it was too quiet for `qualification` (2 minutes in the air and 3 real fights), which a weak beginner may never reach.
function Beginner.graduated(profile)
	local counted, stats = profile and profile.qualification, profile and profile.statistics
	local matches = math.max(counted and counted.count or 0, stats and stats.matches or 0)
	return matches >= Config.most_matches or matches >= Config.matches and (stats and stats.eliminations or 0) >= Config.takedowns
end

-- The Crash Course now, or play now and learn later, at the very first desk: half of the new players are asked, to see which half stays
-- (Alan 2026-12-29; tools/read_matches.py compares them, MatchRecord's `ask`).
function Beginner.asked(userId) return userId % 2 == 0 end

-- How bots meet this pilot: a row of the table, or nil for as they are (a bot, anywhere but a beginner room, a lesson,
-- or enough takedowns). p.takedowns: RoundRuntime:bind, then one more with each (CombatService:death).
function Beginner.row(p)
	if not p.takedowns or p.practice or not FlightRules.forgivingRoom() then return nil end
	for _, row in ipairs(Config.rows) do
		if p.takedowns < row.below then return row end
	end
	return nil
end

return Beginner
