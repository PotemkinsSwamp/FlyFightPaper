-- The way into a duel (docs/systems/duels.md; the windows are client/DuelMenu): friends asked to come along, looking for somebody in
-- this server, the yes of everybody found, and the bot when nobody is there. Then DuelService flies it.
-- A party: { size, people = {who opened it, their friend}, phase = SET | LOOK | FOUND | GO, since, level, refused = {[party]=true}, found }.
-- The screen is sent (DuelLobby): the party as that player sees it, or nil; and the question somebody asks them, or nil.
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.DuelRules)
local Rating = require(Root.Shared.PilotRating)
local Config = require(Root.Generated.Gameplay).duel
local Telemetry = require(script.Parent.Telemetry)
local Lobby = {}
Lobby.__index = Lobby
local ANSWER = Config.rest_seconds -- to say yes, to a friend or to whoever was found

function Lobby.new(rounds)
	local self = setmetatable({ rounds = rounds, duels = rounds.duels, of = {}, asks = {}, noes = {}, parties = {} }, Lobby)
	self.view = Instance.new("RemoteEvent");self.view.Name = "DuelLobby";self.view.Parent = Root
	Players.PlayerRemoving:Connect(function(player)
		self:stop(player);self.asks[player], self.noes[player] = nil, nil
	end)
	task.spawn(function() while true do task.wait(0.5);self:step(workspace:GetServerTimeNow()) end end)
	return self
end

local function count(player, step, size) pcall(Telemetry.event, player, "Duel", 1, "Step - " .. step, "With - ", "Size - " .. size) end

-- Whether they can be put into a duel now: in the game, their classroom here, not in a lesson, a duel or on the way to another server.
function Lobby:free(player)
	local p = self.rounds.flight.pilots[player]
	return player.Parent ~= nil and player:GetAttribute("ClassroomLoaded") == true and self.rounds.profiles:view(player) ~= nil and not self.duels.of[player]
		and not (p and p.practice) and not player:GetAttribute("NewPilot") and not self.rounds.matchmaking.transfers[player]
end

local function person(player)
	return { id = player.UserId, name = player.DisplayName, level = player:GetAttribute("Level") or 1, prestige = player:GetAttribute("Prestige") or 0, rank = player:GetAttribute("Rank") or 1 }
end
function Lobby:send(player)
	local party, ask, view = self.of[player], self.asks[player], nil
	if party then
		view = { size = party.size, phase = party.phase, since = party.since, people = {}, asked = party.asked }
		for _, each in party.people do table.insert(view.people, person(each)) end
		local found = party.phase == "FOUND" and party.found
		if found then
			view.untilAt, view.said, view.people, view.foes = found.untilAt, found.said[player] == true, {}, {}
			local mine = table.find(found.sides[1], party) and 1 or 2
			for side, list in found.sides do
				for _, each in list do
					for _, who in each.people do table.insert(side == mine and view.people or view.foes, person(who)) end
				end
			end
		end
	end
	self.view:FireClient(player, view, ask and { name = ask.from.DisplayName, id = ask.from.UserId, size = ask.size, untilAt = ask.untilAt } or nil)
end
function Lobby:tell(party) for _, player in party.people do self:send(player) end end

function Lobby:party(player, size)
	local party = self.of[player]
	if not party then
		party = { people = { player }, phase = "SET", refused = {}, level = Rating.level(player:GetAttribute("PilotRating") or 0) }
		self.of[player] = party
		table.insert(self.parties, party)
	end
	if party.phase == "SET" then party.size = size end
	return party
end
function Lobby:drop(party)
	local at = table.find(self.parties, party)
	if at then table.remove(self.parties, at) end
	for _, player in party.people do self.of[player] = nil end
end

-- The window closed, Play pressed, or gone: the friend stays with the window.
function Lobby:stop(player)
	local party = self.of[player]
	if not party or party.phase == "GO" then return end
	if party.phase == "FOUND" then self:refuse(party) end
	self:drop(party)
	if player.Parent then self:send(player) end
	for _, friend in party.people do
		if friend ~= player then self:party(friend, party.size);self:send(friend) end
	end
end

function Lobby:agreed(party)
	for _, player in party.people do if not party.found.said[player] then return false end end
	return true
end
-- One party says no to who was found (or says nothing): back to its window; the others look on, and never meet it again this time.
function Lobby:refuse(party)
	local found = party.found
	local late = workspace:GetServerTimeNow() >= found.untilAt
	for _, list in found.sides do
		for _, other in list do
			other.phase = (other == party or late and not self:agreed(other)) and "SET" or "LOOK"
			other.found = nil
			if other ~= party then other.refused[party] = true;self:tell(other) end
		end
	end
	self:tell(party)
end

function Lobby:step(now)
	for player, ask in table.clone(self.asks) do if now >= ask.untilAt then self:reply(player, false) end end
	for size = 1, 2 do
		local looking = {}
		for _, party in table.clone(self.parties) do
			if party.found and now >= party.found.untilAt then
				if not self:agreed(party) then self:refuse(party) end
			end
			if party.phase == "LOOK" and party.size == size then table.insert(looking, party) end
		end
		table.sort(looking, function(a, b) return a.since < b.since end)
		if size == 2 then self:together(looking) end
		local sides = Rules.match(looking, size)
		if sides then
			local found = { sides = sides, untilAt = now + ANSWER, said = {}, size = size }
			for _, list in sides do for _, party in list do party.found, party.phase = found, "FOUND" end end
			for _, list in sides do for _, party in list do
				self:tell(party)
				for _, player in party.people do count(player, "found", size) end
			end end
		end
	end
end

-- "New rivals" after two against two: the partners look on together. Nil without anybody.
function Lobby:rivals(people)
	local party = people[1] and self:party(people[1], 2)
	if not party then return nil end
	if people[2] then table.insert(party.people, people[2]);self.of[people[2]] = party end
	party.phase, party.since = "LOOK", workspace:GetServerTimeNow()
	self:tell(party)
	return party
end
-- Two looking alone who are in one Roblox party are partners by themselves.
function Lobby:together(looking)
	for i = #looking, 2, -1 do
		local last, id = looking[i], looking[i].people[1].PartyId
		if #last.people == 2 or not id or id == "" then continue end
		for j = 1, i - 1 do
			local first = looking[j]
			if #first.people == 1 and first.people[1].PartyId == id then
				self:drop(last);table.insert(first.people, last.people[1]);self.of[last.people[1]] = first
				table.remove(looking, i);self:tell(first)
				break
			end
		end
	end
end

-- Into the duel: sides of parties, a bot in every empty place.
function Lobby:go(sides, size)
	local seats = { {}, {} }
	for side = 1, 2 do
		for _, party in sides[side] or {} do
			party.phase = "GO";self:tell(party)
			for _, player in party.people do table.insert(seats[side], player) end
		end
		while #seats[side] < size do table.insert(seats[side], "bot") end
	end
	local duel = self.duels:start(seats)
	for _, list in sides do for _, party in list do
		self:drop(party)
		for _, player in party.people do if player.Parent then self:send(player) end end
	end end
	return duel
end

-- A question from inside the match is on their screen (RoundRuntime:askDuel): one at a time.
function Lobby:asked(player)
	local pair = self.rounds.pairs and self.rounds.pairs[tostring(player.UserId)]
	return pair ~= nil and not pair.on
end
function Lobby:ask(player, id)
	local party, target = self.of[player], type(id) == "number" and Players:GetPlayerByUserId(id) or nil
	if not party or #party.people > 1 or party.phase ~= "SET" or not target or target == player then return end
	local noes = self.noes[target] and self.noes[target][player] or 0
	local ok, friends = pcall(player.IsFriendsWithAsync, player, target.UserId)
	if self.of[player] ~= party or #party.people > 1 then return end -- (that took a moment)
	-- Twice a no is a no; one question at a time; not in the middle of a lesson or a duel.
	if not (ok and friends) or noes >= 2 or self.asks[target] or self:asked(target) or not self:free(target) then party.asked = { id = id, state = "busy" };self:send(player);return end
	party.asked = { id = id, state = "asked" }
	self.asks[target] = { from = player, size = party.size, untilAt = workspace:GetServerTimeNow() + ANSWER }
	self:send(player);self:send(target)
end
function Lobby:reply(player, yes)
	local ask = self.asks[player]
	if not ask then return end
	self.asks[player] = nil
	local party = self.of[ask.from]
	local open = party and party.phase == "SET" and #party.people == 1
	if yes and open and self:free(player) then
		self:stop(player)
		if self.rounds.flight.pilots[player] or self.rounds.joined[player] then self.rounds:withdraw(player) end
		table.insert(party.people, player);self.of[player], party.asked = party, nil
		self:tell(party);count(player, "friend came", party.size)
	else
		if not yes then
			self.noes[player] = self.noes[player] or setmetatable({}, { __mode = "k" })
			self.noes[player][ask.from] = (self.noes[player][ask.from] or 0) + 1
		end
		if open then party.asked = { id = player.UserId, state = "no" };self:send(ask.from) end
		self:send(player)
	end
end

-- From the windows (RoundAction "duel"): { act = "set" | "look" | "bots" | "stop" | "ask" | "reply" | "found", size, id, yes }.
function Lobby:act(player, value)
	if type(value) ~= "table" then return end
	local act = value.act
	if act == "stop" then self:stop(player);return
	elseif act == "reply" then self:reply(player, value.yes == true);return end
	if not self:free(player) then return end
	if act ~= "found" and (self.rounds.flight.pilots[player] or self.rounds.joined[player]) then return end -- (from the menu only)
	if act == "set" then self:party(player, value.size == 2 and 2 or 1);self:send(player)
	elseif act == "ask" then self:ask(player, value.id)
	elseif act == "look" then
		local party = self:party(player, value.size == 2 and 2 or 1)
		if party.phase ~= "SET" then return end
		if party.size == 1 and #party.people == 2 then self:versus(party);return end
		party.phase, party.since, party.refused, party.asked = "LOOK", workspace:GetServerTimeNow(), {}, nil
		for _, each in party.people do count(each, "looked", party.size) end
		self:tell(party)
	elseif act == "bots" then
		local party = self:party(player, value.size == 2 and 2 or 1)
		if party.phase == "LOOK" or party.phase == "SET" and not (party.size == 1 and #party.people == 2) then self:go({ { party }, {} }, party.size) end
	elseif act == "found" then
		local party = self.of[player]
		if not party or party.phase ~= "FOUND" then return end
		if value.yes ~= true then self:refuse(party);return end
		local found = party.found
		found.said[player] = true
		local all = true
		for _, list in found.sides do for _, each in list do for _, who in each.people do all = all and found.said[who] == true end end end
		if all then self:go(found.sides, found.size) else self:tell(party) end
	end
end
-- One against one with the friend who came: they are each other's rival, there is nobody left to look for.
function Lobby:versus(party)
	local one, two = party.people[1], party.people[2]
	party.phase = "GO";self:tell(party)
	self.duels:start({ { one }, { two } })
	self:drop(party)
	for _, player in { one, two } do if player.Parent then self:send(player) end end
end

return Lobby
