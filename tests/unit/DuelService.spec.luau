-- A finished duel (DuelService:finish): who is paid, and whose win counts on the chalkboard.
local Service = require(game:GetService("ServerScriptService"):WaitForChild("FlyFightPaper").DuelService)
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper").Generated.Gameplay).duel
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
function Spec.run()
	local output, test = Suite.new()
	test("duel over: the winner's win counts, at most so often a day against the same person, always against bots", function()
		local wins, paid = {}, {}
		local moved = {}
		local seasoned = { statistics = { matches = 9, eliminations = 40 }, qualification = { count = 3 } }
		local rounds = { reward = function(_, id, _, input)
			if input.kind == "statistics" then wins[id] = (wins[id] or 0) + (input.deltas.duelWins or 0);moved[id] = input.rankChange else paid[id] = (paid[id] or 0) + 1 end
		end, sendProfile = function() end, profiles = { view = function() return seasoned end } }
		local service = setmetatable({ rounds = rounds, paid = {} }, Service)
		local a, b = { UserId = 1 }, { UserId = 2 }
		local function over(people, seats)
			local met = { {}, {} } -- (both lists, also of whoever has left)
			for side, list in seats do for _, who in list do if who ~= "bot" then table.insert(met[side], { id = who.UserId, strength = 1000 }) end end end
			service:finish({ id = 1, size = 1, people = people, seats = seats, met = met, bots = seats[1][1] == "bot" and { x = { level = 1 } } or seats[2][1] == "bot" and { x = { level = 1 } } or {},
				pilots = { x = { side = seats[1][1] == "bot" and 1 or 2 } }, rules = { winner = 1, phase = "OVER", pay = function() return 50 end } }, 0)
		end
		for _ = 1, Config.paid_a_day + 2 do over({ [a] = 1, [b] = 2 }, { { a }, { b } }) end
		assert(wins[1] == Config.paid_a_day and (wins[2] or 0) == 0 and moved[1] == 20 and paid[1] == Config.paid_a_day and paid[2] == Config.paid_a_day)
		over({ [a] = 1 }, { { a }, { "bot" } });assert(wins[1] == Config.paid_a_day + 1)
		over({ [b] = 2 }, { { "bot" }, { b } });assert((wins[2] or 0) == 0 and paid[2] == Config.paid_a_day + 1)
	end)
	test("whoever left still counts for the three a day, so two friends can't trade wins by leaving", function()
		local service = setmetatable({ paid = {} }, Service)
		local a = { UserId = 1 }
		local duel = { people = { [a] = 1 }, met = { { { id = 1 } }, { { id = 2 } } } }
		for i = 1, Config.paid_a_day + 1 do assert(service:mayPay(a, duel, 1) == (i <= Config.paid_a_day)) end
	end)
	return output
end
return Spec
