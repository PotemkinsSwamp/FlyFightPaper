local Shared = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper").Shared
local ScoreRows = require(Shared.ScoreRows)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
local function pilot(id, points, team, kills) return { actorId = id, contribution = points, teamId = team, kills = kills or 0, assists = 0, deaths = 0 } end
local function ids(column) local out = {} for _, row in column do table.insert(out, row.pilot.actorId .. row.place) end return table.concat(out, " ") end
function Spec.run()
	local output, test = Suite.new()
	test("free-for-all: best first, six on the left, the rest on the right, a place each", function()
		local room = {}
		for i = 1, 8 do room[i] = pilot("p" .. i, i == 7 and 80 or i * 10) end -- p7 and p8 both have 80
		local columns = ScoreRows.columns(room, false, "p1")
		assert(ids(columns[1]) == "p71 p82 p63 p54 p45 p36", ids(columns[1]))
		assert(ids(columns[2]) == "p27 p18", ids(columns[2]))
		assert(room[1].actorId == "p1") -- the round news itself is left as it was
		room[8].kills = 2 -- the same points, more folds
		assert(ids(ScoreRows.columns(room, false, "p1")[1]):sub(1, 7) == "p81 p72")
	end)
	test("a team round: red left, blue right, places inside the team", function()
		local columns = ScoreRows.columns({ pilot("a", 10, "team:1"), pilot("b", 90, "team:2"), pilot("c", 50, "team:1"), pilot("d", 20, "team:2") }, true, "a")
		assert(ids(columns[1]) == "c1 a2" and ids(columns[2]) == "b1 d2", ids(columns[1]) .. " | " .. ids(columns[2]))
	end)
	test("you are always on the board", function()
		local room = {}
		for i = 1, 8 do room[i] = pilot("p" .. i, 100 - i, "team:1") end
		local columns = ScoreRows.columns(room, true, "p8")
		assert(#columns[1] == 6 and columns[1][6].pilot.actorId == "p8" and columns[1][6].place == 8)
	end)
	test("what you may do to a pilot, and the reason when you may not", function()
		local function said(is)
			is.paper, is.least = is.paper or 500, 100
			local out = {}
			for _, action in ScoreRows.actions(is) do table.insert(out, action.words .. (action.off and "-" or "")) end
			return table.concat(out, ",")
		end
		assert(said({ mine = true, voice = true, duelOk = true, bountyOk = true }) == "")
		assert(said({ duelOk = true, bountyOk = true, voice = true }) == "Duel,Bounty,Mute")
		assert(said({ teammate = true, duelOk = true, bountyOk = true, voice = true }) == "Duel,Mute") -- (a duel comes after the match: teammates too)
		assert(said({ teammate = true, over = true }) == "")
		assert(said({ asked = true, bountyOk = true, bountySet = true, voice = true, muted = true }) == "Asked-,1 per match-,Unmute")
		assert(said({ saidNo = true, duelOk = true }) == "Said no-" and said({ asked = true, saidNo = true }) == "Asked-")
		assert(said({ duelWith = true, asked = true, bountyOk = true, theirBounty = true, bountySet = true }) == "It's on!-,Has one-")
		assert(said({ bountyOk = true, paper = 60, voice = true, mutedAll = true }) == "1 at a time-,Need 100-,All muted-")
		assert(said({ over = true, duelOk = true, bountyOk = true, voice = true }) == "Mute") -- between matches
		assert(said({ over = true, duelOk = true, bountyOk = true }) == "")
		assert(said({ duelOk = true }) == "Duel") -- (an account that may not trade has no Bounty button at all)
	end)
	return output
end
return Spec
