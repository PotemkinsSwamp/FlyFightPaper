-- Roblox's leaderboard (docs/decisions/2026-12-20-leaderboards-matchmaking-and-live-tools.md): each player's wins in the
-- ordered data store Wins, key = account number, written by the server when the number changes. Creator Hub shows it in
-- the player list's Friends and Global views once registered; a deletion request reaches it through the Data Stores
-- Manager's Ordered Key template {UserId}. Studio (pretend saves) writes nothing: the player's Wins attribute shows it.
local Board = {}
Board.__index = Board

-- store: the ordered data store, nil in Studio.
function Board.new(store)
	return setmetatable({ store = store, sent = setmetatable({}, { __mode = "k" }) }, Board)
end

function Board:set(player, wins)
	player:SetAttribute("Wins", wins)
	if not self.store or self.sent[player] == wins then return end
	self.sent[player] = wins
	task.spawn(function() -- a refused write is tried again at the next change of the save
		if not pcall(self.store.SetAsync, self.store, tostring(player.UserId), wins) then self.sent[player] = nil end
	end)
end

return Board
