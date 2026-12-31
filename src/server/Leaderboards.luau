-- The leaderboards' numbers (docs/decisions/2026-12-20-leaderboards-matchmaking-and-live-tools.md): each player's wins,
-- folds, Rank Points (shared/RankPoints) and duels won, one ordered data store each (Leaderboards.NAMES), key = account
-- number, written by the server when a number changes; a store only ever takes a higher number (Board.FALLS: any). The chalkboard reads
-- the top of each; a deletion request reaches them through the Data Stores Manager's Ordered Key templates {UserId}.
-- Studio (pretend saves) writes nothing (readOnly): the player's attributes of the same names show the numbers.
-- The chalkboard (docs/decisions/2026-12-20-chalkboard-leaderboard-and-live-balance.md, client/ChalkLeaderboard):
-- every EVERY seconds the server reads each store's highest TopPilots.DEEP numbers; the top TopPilots.TOP of each,
-- with names, go to every client as workspace attribute TopPilots (JSON {Wins = {{account, number, name}, ...}, ...}),
-- and each player's own place in each column is their attribute <name>Place, drawn on their own screen only.
-- Studio reads the live stores too (so it shows what the live board shows), or pretend rows (PRETEND, with a 20-letter
-- name and a 1.2M number to check that they fit) while workspace attribute DevPretendBoard is set.
local TopPilots = require(game.ReplicatedStorage.FlyFightPaper.Shared.TopPilots)
local Board = {}
Board.__index = Board
Board.NAMES = { "Wins", "Folds", "RankPoints", "DuelWins" }
Board.FALLS = { RankPoints = true } -- goes down too; every other number only up
-- ponytail: one shared read of the top 1000 per store (at most 40 page reads every 5 minutes, whatever the player
-- count) instead of a count per player; raise EVERY if the GetSortedAsync budget (5 + 2 a player a minute) runs short.
Board.EVERY = 300

-- stores: name -> ordered data store. readOnly: read them, never write (Studio).
function Board.new(stores, readOnly)
	return setmetatable({ stores = stores or {}, readOnly = readOnly, sent = setmetatable({}, { __mode = "k" }), lists = {}, names = {} }, Board)
end

local function keep(self, player, sent, name, n)
	local store = self.stores[name]
	if not store or self.readOnly or n == nil or sent[name] == n then return end
	if Board.FALLS[name] and n == 0 and not sent[name] then return end -- (nothing won yet: not on the board)
	sent[name] = n
	task.spawn(function() -- a refused write is tried again at the next change of the save
		local ok = pcall(store.UpdateAsync, store, tostring(player.UserId), function(old)
			if type(old) == "number" and (old == n or old > n and not Board.FALLS[name]) then return nil end
			return n
		end)
		if not ok then sent[name] = nil end
	end)
end
-- numbers: name -> whole number.
function Board:set(player, numbers)
	local sent = self.sent[player] or {}
	self.sent[player] = sent
	for _, name in Board.NAMES do
		local n = numbers[name]
		player:SetAttribute(name, n)
		if self.lists[name] then player:SetAttribute(name .. "Place", TopPilots.place(self.lists[name], n or 0)) end
		keep(self, player, sent, name, n)
	end
	-- The level once more, in stores.MatchLevel: a plain data store, the kind Roblox's custom matchmaking reads (its
	-- Experience signal, key {UserId}; docs/decisions/2026-12-20-matchmaking-mix.md). Deleted on request by its own
	-- Standard Key template {UserId}.
	keep(self, player, sent, "MatchLevel", numbers.HighestLevel)
end

-- Pretend rows for Studio: name, then each column's number (Board.NAMES), highest first.
local PRETEND = {
	{ "Supercalifragilistic", 1234567, 187, 1085, 1240 }, { "Finn", 290, 174, 870, 95 }, { "Nova", 271, 160, 655, 88 },
	{ "Max", 253, 152, 430, 76 }, { "Luna", 236, 145, 215, 65 }, { "Pip", 120, 60, 40, 12 },
}

-- One read of every store (or the pretend rows), then the board for everyone and each player's places.
-- displayNames(accounts) -> UserService's infos (Id, DisplayName), so a test can stand in for it. Pretend rows
-- have account numbers below 1 (the client shows the viewer's own photo on them).
function Board:refresh(players, displayNames)
	local tops = {}
	for column, name in Board.NAMES do
		local list, top, store = {}, {}, self.stores[name]
		if store and not workspace:GetAttribute("DevPretendBoard") then
			local ok, pages = pcall(store.GetSortedAsync, store, false, 100)
			while ok do
				for _, row in pages:GetCurrentPage() do
					table.insert(list, row.value)
					if #top < TopPilots.TOP then table.insert(top, { tonumber(row.key), row.value }) end
				end
				if pages.IsFinished or #list >= TopPilots.DEEP then break end
				ok = pcall(pages.AdvanceToNextPageAsync, pages)
			end
			if not ok then list, top = self.lists[name], self.tops and self.tops[name] end -- a refused read keeps the last
		else
			for i, row in PRETEND do
				list[i] = row[column + 1]
				if i <= TopPilots.TOP then top[i] = { -i, row[column + 1], row[1] } end
			end
		end
		self.lists[name], tops[name] = list, top
	end
	local missing = {}
	for _, top in tops do
		for _, row in top or {} do
			if row[1] > 0 and not self.names[row[1]] then table.insert(missing, row[1]) end
		end
	end
	if #missing > 0 then
		local ok, infos = pcall(displayNames, missing)
		for _, info in ok and infos or {} do self.names[info.Id] = info.DisplayName end
	end
	for _, top in tops do
		for _, row in top or {} do row[3] = row[3] or self.names[row[1]] or "?" end
	end
	self.tops = tops
	for _, player in players do
		for _, name in Board.NAMES do
			local n = player:GetAttribute(name)
			if n and self.lists[name] then player:SetAttribute(name .. "Place", TopPilots.place(self.lists[name], n)) end
		end
	end
	return tops
end

function Board:start()
	local Players, UserService = game:GetService("Players"), game:GetService("UserService")
	local Http = game:GetService("HttpService")
	task.spawn(function()
		while true do
			local tops = self:refresh(Players:GetPlayers(), function(ids) return UserService:GetUserInfosByUserIdsAsync(ids) end)
			workspace:SetAttribute("TopPilots", Http:JSONEncode(tops))
			task.wait(Board.EVERY)
		end
	end)
end

return Board
