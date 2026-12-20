local Board = require(game.ServerScriptService.FlyFightPaper.Leaderboards)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}

function Spec.run()
	local result, test = Suite.new()
	test("each number is written once per change, keyed by account number, never lowered, and a refused write is tried again", function()
		local rows, writes, refuse = {}, 0, false
		local store = {}
		function store:UpdateAsync(key, apply)
			if refuse then error("throttled") end
			local new = apply(rows[key])
			if new ~= nil then rows[key] = new; writes += 1 end
		end
		local seen = {}
		local player = { UserId = 42, SetAttribute = function(_, name, n) seen[name] = n end }
		local board = Board.new({ Wins = store })
		board:set(player, { Wins = 3, Folds = 7 }); board:set(player, { Wins = 3, Folds = 7 })
		refuse = true; board:set(player, { Wins = 4 })
		refuse = false; board:set(player, { Wins = 4 })
		assert(rows["42"] == 4 and writes == 2 and seen.Wins == 4)
		rows["42"] = 9; board:set(player, { Wins = 5 }) -- (a higher number already there stays)
		assert(rows["42"] == 9)
		Board.new():set(player, { Wins = 1, HighestLevel = 12 }) -- Studio: the attributes only
		assert(seen.Wins == 1 and seen.HighestLevel == 12)
	end)
	return result
end
return Spec
