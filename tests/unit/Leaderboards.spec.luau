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
		Board.new():set(player, { Wins = 1, RankPoints = 12 }) -- no stores: the attributes only
		assert(seen.Wins == 1 and seen.RankPoints == 12)
		Board.new({ Wins = store }, true):set(player, { Wins = 50 }) -- Studio (read only): never written
		assert(rows["42"] == 9 and seen.Wins == 50)
	end)
	test("the board has wins, folds, rank and duels won; a pretend row fills every column", function()
		assert(table.concat(Board.NAMES, " ") == "Wins Folds RankPoints DuelWins")
		local tops = Board.new():refresh({}, function() return {} end)
		for _, name in Board.NAMES do assert(#tops[name] == 5 and tops[name][1][2] >= tops[name][5][2]) end
	end)
	test("Rank Points go down on the board too, and a 0 is not put on it", function()
		local rows = {}
		local store = {}
		function store:UpdateAsync(key, apply) local new = apply(rows[key]); if new ~= nil then rows[key] = new end end
		local player = { UserId = 42, SetAttribute = function() end }
		local board = Board.new({ RankPoints = store })
		board:set(player, { RankPoints = 0 });assert(rows["42"] == nil)
		board:set(player, { RankPoints = 120 });board:set(player, { RankPoints = 90 });assert(rows["42"] == 90)
		board:set(player, { RankPoints = 0 });assert(rows["42"] == 0)
	end)
	test("the level also goes to the plain MatchLevel store Roblox's matchmaking reads, once per change", function()
		local rows, writes = {}, 0
		local plain = {}
		function plain:UpdateAsync(key, apply) local new = apply(rows[key]); if new ~= nil then rows[key] = new; writes += 1 end end
		local player = { UserId = 42, SetAttribute = function() end }
		local board = Board.new({ MatchLevel = plain })
		board:set(player, { Wins = 3, HighestLevel = 7 }); board:set(player, { Wins = 4, HighestLevel = 7 })
		assert(rows["42"] == 7 and writes == 1)
		board:set(player, { HighestLevel = 8 }); assert(rows["42"] == 8 and writes == 2)
		Board.new({ MatchLevel = plain }, true):set(player, { HighestLevel = 30 }); assert(rows["42"] == 8) -- (Studio: never)
	end)
	test("the board reads each store's top rows with names, keeps the last read when one is refused, and sets places", function()
		local function store(values) -- an ordered store, highest first
			local s = { refuse = false }
			function s:GetSortedAsync(_, size)
				if s.refuse then error("throttled") end
				local page, pages = 1, {}
				function pages:GetCurrentPage()
					local rows = {}
					for i = (page - 1) * size + 1, math.min(page * size, #values) do table.insert(rows, { key = tostring(100 + i), value = values[i] }) end
					return rows
				end
				function pages:AdvanceToNextPageAsync() page += 1; pages.IsFinished = page * size >= #values end
				pages.IsFinished = size >= #values
				return pages
			end
			return s
		end
		local wins = store({ 50, 40, 30, 20, 10, 5, 1 })
		local board, asked = Board.new({ Wins = wins }), 0
		local attrs = { Wins = 25 }
		local player = { GetAttribute = function(_, k) return attrs[k] end, SetAttribute = function(_, k, v) attrs[k] = v end }
		local function names(ids) asked += 1; local out = {} for _, id in ids do table.insert(out, { Id = id, DisplayName = "P" .. id }) end return out end
		local tops = board:refresh({ player }, names)
		assert(#tops.Wins == 5 and tops.Wins[1][1] == 101 and tops.Wins[1][2] == 50 and tops.Wins[1][3] == "P101")
		assert(attrs.WinsPlace == 4) -- 50, 40, 30 are higher than 25
		assert(#tops.Folds == 5 and tops.Folds[1][1] < 1) -- no store: the pretend rows
		wins.refuse = true
		tops = board:refresh({ player }, names)
		assert(tops.Wins[5][2] == 10 and asked == 1) -- the last read stays; names are asked once
		board:set(player, { Wins = 45 })
		assert(attrs.WinsPlace == 2)
	end)
	return result
end
return Spec
