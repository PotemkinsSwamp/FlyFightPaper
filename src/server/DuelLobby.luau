-- The way into a duel (docs/systems/duels.md; the windows are client/DuelMenu): friends asked to come along, looking for somebody in
-- this server and in all others (DuelQueue), the yes of everybody found, and the bot when nobody is there. Then DuelService flies it, here
-- or in a server of its own (`fly`, `heard`; the people arriving there: `arrivals`).
-- A party: { id, size, people = {who opened it, their friend}, phase = SET | LOOK | FOUND | GO, or WAIT in the duel's own server, since, level,
-- refused = {[party, or its id in another server]=true}, found }. found: { sides, untilAt, said, size }, its sides' parties from this server;
-- found in the queue of all servers also id (the group's), mine (our side) and facts: its people are what `person` gives.
-- The screen is sent (DuelLobby): the party as that player sees it, or nil; and the question somebody asks them, or nil.
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.DuelRules)
local Rating = require(Root.Shared.PilotRating)
local Config = require(Root.Generated.Gameplay).duel
local Telemetry = require(script.Parent.Telemetry)
local Queue = require(script.Parent.DuelQueue)
local Lobby = {}
Lobby.__index = Lobby
local ANSWER = Config.rest_seconds -- to say yes, to a friend or to whoever was found
local DUELERS_MOST = 4 -- people duelling beside one match
local POLL, ASKING = 3, 1 -- seconds between two looks at the queue of all servers: looking, and waiting for a yes
local LOST = 10 -- seconds after the time to answer with no word of the others' answer: look on
local ARRIVE = 40 -- seconds the first one in a duel's own server waits for the rest (a move takes 15 to 28; docs/playtests/2026-12-30-what-loading-and-room-moves-cost.md)

function Lobby.new(rounds)
	local self = setmetatable({ rounds = rounds, duels = rounds.duels, of = {}, asks = {}, noes = {}, parties = {} }, Lobby)
	self.queue = rounds.matchmaking.platform and Queue.new() or nil -- (Studio has no other servers)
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
		local waits = party.phase == "WAIT" -- (on the screen: found, and said yes)
		view = { size = party.size, phase = waits and "FOUND" or party.phase, arriving = waits or nil, since = party.since, people = {}, asked = party.asked }
		for _, each in party.people do table.insert(view.people, person(each)) end
		local found = (waits or party.phase == "FOUND") and party.found
		if found then
			view.untilAt, view.said, view.people, view.foes = found.untilAt, found.said[player] == true, {}, {}
			local mine = found.mine or table.find(found.sides[1], party) and 1 or 2
			for side, list in found.sides do
				for _, each in list do
					for _, who in each.people do table.insert(side == mine and view.people or view.foes, found.facts and who or person(who)) end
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
		party = { id = tostring(player.UserId), people = { player }, phase = "SET", refused = {}, level = Rating.level(player:GetAttribute("PilotRating") or 0) }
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
	if party.phase == "FOUND" then self:refuse(party) elseif party.phase == "WAIT" then self.due.out[player.UserId] = true end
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
	if found.id then party.phase, party.found = "SET", nil;self:tell(party);return end -- (the others hear it through the queue: this party is missing there now)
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
				if not self:agreed(party) then self:refuse(party)
				elseif party.phase == "FOUND" and party.found.id and now >= party.found.untilAt + LOST then party.phase, party.found = "LOOK", nil;self:tell(party) end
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
	self:askQueue(now)
	self:arrivals(now)
end

-- The queue of all servers: this server's parties that nobody here could meet go in every few seconds, only while there are any. A change (somebody
-- began, stopped or said yes) goes at once. A store that fails is asked less and less often; everything in this server goes on without it.
function Lobby:askQueue(now)
	if not self.queue then return end
	self.lines = self.lines or { { text = "", nextAt = 0, fails = 0 }, { text = "", nextAt = 0, fails = 0 } }
	for size, line in self.lines do
		local mine, text = {}, ""
		for _, party in self.parties do
			local found = party.found
			if party.size ~= size or not (party.phase == "LOOK" or party.phase == "FOUND" and found.id) then continue end
			local people, refused, yes = {}, {}, found and self:agreed(party) and found.id or nil
			for _, player in party.people do table.insert(people, person(player)) end
			for other in party.refused do table.insert(refused, type(other) == "table" and other.id or other) end
			table.insert(mine, { id = party.id, people = people, level = party.level, since = party.since, refused = refused, yes = yes })
			text ..= ("%s,%s,%d,%s;"):format(party.id, tostring(party.since), #people, tostring(yes))
		end
		if line.busy or text == "" and line.text == "" or now < line.nextAt and (text == line.text or line.fails > 0) then continue end
		line.busy, line.text = true, text
		task.spawn(function()
			local item = self.queue:sync(size, mine, now)
			line.busy, line.fails = false, item and 0 or math.min(line.fails + 1, 4)
			line.nextAt = now + POLL * 2 ^ line.fails
			if not item then return end
			self:heard(item, size)
			for _, party in self.parties do if party.size == size and party.found and party.found.id then line.nextAt = now + ASKING end end
		end)
	end
end
-- What the queue says about our parties: somebody was found, somebody said no, or everybody said yes and this party goes.
-- ponytail: two in one Roblox party but in two servers may meet as rivals; `together` only joins those who are here.
function Lobby:heard(item, size)
	for _, group in item.groups do
		for side, list in group.sides do
			for _, each in list do
				local party
				for _, one in self.parties do
					if each.job == self.queue.job and one.id == each.id and one.size == size and (one.phase == "LOOK" or one.phase == "FOUND" and one.found.id) then party = one end
				end
				if not party or party.since > group.at then continue end -- (since: they look afresh, that group is an old one)
				local same = party.found and party.found.id == group.id
				if group.off then
					if group.off ~= party.id then party.refused[group.off] = true end
					if same then party.phase, party.found = "LOOK", nil;self:tell(party) end
				elseif group.go then
					if same or party.phase == "LOOK" then self:away(party, group, size) end
				elseif party.phase == "LOOK" then
					party.phase, party.found = "FOUND", { id = group.id, mine = side, facts = true, sides = group.sides, untilAt = group.untilAt, said = {}, size = size }
					self:tell(party)
					for _, player in party.people do count(player, "found", size) end
				end
			end
		end
	end
end
-- ponytail: rivals of two servers always meet in a third, also when one of them stands alone in a duel's own server already (new rivals after
-- two a side): that one's people could wait there, if new rivals turn out to be picked often.
function Lobby:away(party, group, size)
	party.phase = "GO";self:tell(party)
	local duel = { size = size, sides = { {}, {} } }
	for side, list in group.sides do
		for _, each in list do for _, who in each.people do table.insert(duel.sides[side], who) end end
	end
	self:drop(party)
	for _, player in party.people do self:move(player, group.id, duel);if player.Parent then self:send(player) end end
end
-- To the duel's own server. A move that fails leaves them in the menu (Matchmaking:failed), and a bot flies in their place there.
function Lobby:move(player, id, duel)
	local rounds = self.rounds
	if not player.Parent then return end
	if rounds.flight.pilots[player] or rounds.joined[player] then rounds:withdraw(player) end
	if rounds.matchmaking:toDuel(player, id, duel) then count(player, "moved", duel.size) end
end

-- Too many here already to fly it beside the match? A move costs 15 to 28 seconds and loses 7 to 9 in 100, so only then.
function Lobby.full(duelling, more, crowd, places) return duelling + more > DUELERS_MOST or crowd > places / 2 end
-- A duel of people who are all here: in this server, or, when that is full, all of them to one of their own. asked: inside the match, so they have
-- their seats here already and only the other duels count.
function Lobby:fly(seats, asked)
	local people, duelling = {}, 0
	for side, list in seats do for _, who in list do if who ~= "bot" then people[who] = side end end end
	for _ in self.duels.of do duelling += 1 end
	local more = 0
	for _ in people do more += 1 end
	local crowd = asked and 0 or self.crowd or #Players:GetPlayers()
	if not self.rounds.matchmaking.platform or not Lobby.full(duelling, more, crowd, Players.MaxPlayers) then return self.duels:start(seats) end
	local id, duel = Queue.newId(), { size = #seats[1], sides = { {}, {} } }
	for side, list in seats do for _, who in list do if who ~= "bot" then table.insert(duel.sides[side], person(who)) end end end
	for player in people do self:move(player, id, duel) end
	return nil
end

-- In a duel's own server (Matchmaking: room class "duel"): who it is for stands in the room's row, which only our servers write (what a
-- player brings along is never believed). Everybody here and loaded, or ARRIVE seconds after the first: off it goes, bots in the empty
-- places, once. Whoever comes later is in the menu, like anywhere.
function Lobby:arrivals(now)
	if not self.due then
		local making = self.rounds.matchmaking
		local duel = making.class == "duel" and making.platform and making.platform.row and making.platform.row.duel
		if not duel then return end
		self.due = { duel = duel, out = {} } -- (out: who pressed Play or closed the window instead)
	end
	local due = self.due
	if due.done then return end
	local seats, ready, all = { {}, {} }, {}, true
	for side, list in due.duel.sides do
		for _, who in list do
			local player = (self.playerOf or function(id) return Players:GetPlayerByUserId(id) end)(who.id)
			local here = player and not due.out[who.id] and self:free(player) and player:GetAttribute("PilotRating") ~= nil -- (RoundRuntime:firstJoin has read the save)
			table.insert(seats[side], here and player or "bot")
			if here then table.insert(ready, player) end
			all = all and (here or due.out[who.id]) and true
		end
		while #seats[side] < due.duel.size do table.insert(seats[side], "bot") end
	end
	due.firstAt = ready[1] and (due.firstAt or now) or nil
	if not due.firstAt then return end
	if not all and now < due.firstAt + ARRIVE then
		for _, player in ready do
			if self.of[player] then continue end
			local party, mine = self:party(player, due.duel.size), 2
			for _, who in due.duel.sides[1] do if who.id == player.UserId then mine = 1 end end
			party.phase = "WAIT"
			party.found = { mine = mine, facts = true, sides = { { { people = due.duel.sides[1] } }, { { people = due.duel.sides[2] } } }, untilAt = due.firstAt + ARRIVE, said = { [player] = true }, size = party.size }
			self:tell(party)
		end
		return
	end
	due.done = true
	local parties = {}
	for _, player in ready do
		local party = self.of[player]
		if party then party.phase = "GO";self:tell(party);table.insert(parties, party) end
		count(player, "moved in", due.duel.size)
	end
	task.spawn(function()
		self.duels:start(seats)
		for _, party in parties do self:drop(party) end
		for _, player in ready do if player.Parent then self:send(player) end end
	end)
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
	local duel = self:fly(seats)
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
		if found.id then self:tell(party);return end -- (its server takes it to the queue: askQueue)
		local all = true
		for _, list in found.sides do for _, each in list do for _, who in each.people do all = all and found.said[who] == true end end end
		if all then self:go(found.sides, found.size) else self:tell(party) end
	end
end
-- One against one with the friend who came: they are each other's rival, there is nobody left to look for.
function Lobby:versus(party)
	local one, two = party.people[1], party.people[2]
	party.phase = "GO";self:tell(party)
	self:fly({ { one }, { two } })
	self:drop(party)
	for _, player in { one, two } do if player.Parent then self:send(player) end end
end

return Lobby
