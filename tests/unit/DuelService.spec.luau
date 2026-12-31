-- A finished duel (DuelService:finish): who is paid, and whose win counts on the chalkboard.
local Service = require(game:GetService("ServerScriptService"):WaitForChild("FlyFightPaper").DuelService)
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper").Generated.Gameplay).duel
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
function Spec.run()
	local output, test = Suite.new()
	test("duel over: the winner's win counts, at most so often a day against the same person, always against bots", function()
		local wins, paid = {}, {}
		local rounds = { reward = function(_, id, _, input)
			if input.kind == "statistics" then wins[id] = (wins[id] or 0) + input.deltas.duelWins else paid[id] = (paid[id] or 0) + 1 end
		end, sendProfile = function() end }
		local service = setmetatable({ rounds = rounds, paid = {} }, Service)
		local a, b = { UserId = 1 }, { UserId = 2 }
		local function over(people, seats)
			service:finish({ id = 1, size = 1, people = people, seats = seats, rules = { winner = 1, pay = function() return 50 end } }, 0)
		end
		for _ = 1, Config.paid_a_day + 2 do over({ [a] = 1, [b] = 2 }, { { a }, { b } }) end
		assert(wins[1] == Config.paid_a_day and wins[2] == nil and paid[1] == Config.paid_a_day and paid[2] == Config.paid_a_day)
		over({ [a] = 1 }, { { a }, { "bot" } });assert(wins[1] == Config.paid_a_day + 1)
		over({ [b] = 2 }, { { "bot" }, { b } });assert(wins[2] == nil and paid[2] == Config.paid_a_day + 1)
	end)
	return output
end
return Spec
