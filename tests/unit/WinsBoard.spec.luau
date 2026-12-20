local Board = require(game.ServerScriptService.FlyFightPaper.WinsBoard)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}

function Spec.run()
	local result, test = Suite.new()
	test("wins are written once per change, keyed by account number, and a refused write is tried again", function()
		local writes, refuse = {}, false
		local store = {}
		function store:SetAsync(key, n)
			if refuse then error("throttled") end
			table.insert(writes, key .. "=" .. n)
		end
		local seen = {}
		local player = { UserId = 42, SetAttribute = function(_, name, n) seen[name] = n end }
		local board = Board.new(store)
		board:set(player, 3); board:set(player, 3)
		refuse = true; board:set(player, 4)
		refuse = false; board:set(player, 4)
		assert(table.concat(writes, " ") == "42=3 42=4" and seen.Wins == 4)
		Board.new(nil):set(player, 9) -- Studio: the attribute only
		assert(seen.Wins == 9)
	end)
	return result
end
return Spec
