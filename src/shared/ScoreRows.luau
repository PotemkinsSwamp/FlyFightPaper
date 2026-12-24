-- What the match scoreboard says (client/Scoreboard draws it; the match strip takes your place from it): who stands in which column, and what you may do to a pilot.
-- Pure rules, unit-tested (tests/unit/ScoreRows.spec.luau). The server decides every action again (RoundRuntime).
local ScoreRows = {}
ScoreRows.ROWS = 6 -- in a column

local function better(a, b)
	for _, key in { "contribution", "kills", "assists" } do
		if (a[key] or 0) ~= (b[key] or 0) then return (a[key] or 0) > (b[key] or 0) end
	end
	if (a.deaths or 0) ~= (b.deaths or 0) then return (a.deaths or 0) < (b.deaths or 0) end
	return a.actorId < b.actorId
end

-- Everyone best first. Equal points: more folds, more assists, fewer crashes, so every pilot has a place of their own.
function ScoreRows.sorted(pilots)
	local list = table.clone(pilots)
	table.sort(list, better)
	return list
end

-- The two columns, best first: each a list of { pilot, place }. A team round: red left, blue right, places inside the
-- team. Else the whole room runs down the left column and on into the right one. A column too full to show you gives you
-- its last line.
function ScoreRows.columns(pilots, teamRound, me)
	local columns, places = { {}, {} }, {}
	for i, pilot in ScoreRows.sorted(pilots) do
		local team = teamRound and pilot.teamId or ""
		places[team] = (places[team] or 0) + 1
		local place = places[team]
		local column = columns[teamRound and (pilot.teamId == "team:2" and 2 or 1) or (i > ScoreRows.ROWS and 2 or 1)]
		if #column < ScoreRows.ROWS then table.insert(column, { pilot = pilot, place = place })
		elseif pilot.actorId == me then column[ScoreRows.ROWS] = { pilot = pilot, place = place } end
	end
	return columns
end

-- The buttons under a picked pilot, in order: { kind, words, off }; off: greyed, its words say why. Empty for yourself,
-- and for a teammate without voice chat. is: { mine, teammate, voice, muted, mutedAll, challengeOk (you may ask somebody),
-- challengedBy (your challenge is with them), asked (they haven't answered yet), saidNo (twice: not again this round), bountyOk (the account may), bountySet (yours
-- is out), theirBounty, paper, least (the smallest bounty), over (between two matches: only Mute) }
function ScoreRows.actions(is)
	local list = {}
	if is.mine then return list end
	if not is.teammate and not is.over then
		local why = is.challengedBy and "It's on!" or is.asked and "Asked" or is.saidNo and "Said no" or not is.challengeOk and "1 at a time"
		table.insert(list, { kind = "challenge", words = why or "Challenge", off = why and true or nil })
		if is.bountyOk then
			why = is.theirBounty and "Has one" or is.bountySet and "1 per match" or is.paper < is.least and "Need " .. is.least
			table.insert(list, { kind = "bounty", words = why or "Bounty", off = why and true or nil })
		end
	end
	if is.voice then
		table.insert(list, { kind = "mute", words = is.mutedAll and "All muted" or is.muted and "Unmute" or "Mute", off = is.mutedAll or nil })
	end
	return list
end

return ScoreRows
