-- The leaderboards' numbers (docs/decisions/2026-12-20-leaderboards-matchmaking-and-live-tools.md): each player's wins,
-- folds, Paper earned in matches and highest level, one ordered data store each (Leaderboards.NAMES), key = account
-- number, written by the server when a number changes; a store only ever takes a higher number. The chalkboard reads
-- the top of each; a deletion request reaches them through the Data Stores Manager's Ordered Key templates {UserId}.
-- Studio (pretend saves) writes nothing: the player's attributes of the same names show the numbers.
local Board = {}
Board.__index = Board
Board.NAMES = { "Wins", "Folds", "PaperEarned", "HighestLevel" }

-- stores: name -> ordered data store; none in Studio.
function Board.new(stores)
	return setmetatable({ stores = stores or {}, sent = setmetatable({}, { __mode = "k" }) }, Board)
end

-- numbers: name -> whole number.
function Board:set(player, numbers)
	local sent = self.sent[player] or {}
	self.sent[player] = sent
	for _, name in Board.NAMES do
		local n, store = numbers[name], self.stores[name]
		player:SetAttribute(name, n)
		if not store or sent[name] == n then continue end
		sent[name] = n
		task.spawn(function() -- a refused write is tried again at the next change of the save
			local ok = pcall(store.UpdateAsync, store, tostring(player.UserId), function(old)
				if type(old) == "number" and old >= n then return nil end
				return n
			end)
			if not ok then sent[name] = nil end
		end)
	end
end

return Board
