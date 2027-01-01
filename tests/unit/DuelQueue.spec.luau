-- The queue of all servers (DuelQueue), and pretend servers with one pretend store: who meets whom, the yes of both, one room, the way there
-- and the start in the duel's own server (DuelLobby).
local Server = game:GetService("ServerScriptService"):WaitForChild("FlyFightPaper")
local Http = game:GetService("HttpService")
local Queue = require(Server.DuelQueue)
local Lobby = require(Server.DuelLobby)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
local function person(id)
	return { UserId = id, DisplayName = "P" .. id, Parent = true, at = { ClassroomLoaded = true, PilotRating = 1000 }, GetAttribute = function(self, name) return self.at[name] end }
end
local function newStore()
	local store = { calls = 0 }
	function store:UpdateAsync(key, change)
		self.calls += 1
		if self.down then error("the store is down") end
		local item = change(self[key] and Http:JSONDecode(self[key]) or nil)
		self[key] = Http:JSONEncode(item)
		assert(#self[key] < 32000)
		return item, 0
	end
	return store
end
-- One pretend server. sent: who it sends where; started: the duels it flies.
local function server(job, store, class, duel)
	local s = { started = {}, sent = {}, seen = {} }
	local making = { transfers = {}, class = class or "regular", platform = { row = { duel = duel } } }
	function making.toDuel(_, player, id, what) making.transfers[player] = true;table.insert(s.sent, { player = player, id = id, duel = what });return true end
	local rounds = { flight = { pilots = {} }, joined = {}, matchmaking = making, profiles = { view = function() return {} end } }
	rounds.withdraw = function(self, player) self.joined[player], self.flight.pilots[player] = nil, nil end
	local duels = { of = {}, start = function(_, seats) table.insert(s.started, seats);return {} end }
	s.rounds, s.duels = rounds, duels
	s.lobby = setmetatable({ rounds = rounds, duels = duels, of = {}, asks = {}, noes = {}, parties = {}, crowd = 1, queue = Queue.new(store, job),
		view = { FireClient = function(_, player, view) s.seen[player] = view or false end } }, Lobby)
	function s.look(player, size) s.lobby:act(player, { act = "look", size = size or 1 }) end
	function s.say(player, yes) s.lobby:act(player, { act = "found", yes = yes }) end
	function s.phase(player) return s.lobby.of[player] and s.lobby.of[player].phase end
	return s
end
local function ids(duel)
	local text = ""
	for _, side in duel.sides do for _, who in side do text ..= who.id .. "," end;text ..= "/" end
	return text
end
function Spec.run()
	local output, test = Suite.new()
	local now = workspace:GetServerTimeNow()
	test("queue: two servers meet, both say yes: exactly one room, both sent there with the same sides", function()
		local store = newStore();local one, two = server("one", store), server("two", store)
		local a, b = person(1), person(2)
		one.look(a);one.lobby:step(now);two.look(b);two.lobby:step(now + 1)
		assert(two.phase(b) == "FOUND" and one.phase(a) == "LOOK")
		one.lobby:step(now + 3.1)
		assert(one.phase(a) == "FOUND" and one.seen[a].foes[1].id == 2 and one.seen[a].people[1].id == 1 and two.seen[b].foes[1].name == "P1")
		one.say(a, true);assert(one.seen[a].said == true);one.lobby:step(now + 3.5);two.lobby:step(now + 4)
		assert(#one.sent == 0 and #two.sent == 0, "one yes is not enough")
		two.say(b, true);two.lobby:step(now + 4.5);assert(#two.sent == 1 and #one.sent == 0)
		one.lobby:step(now + 5);assert(#one.sent == 1)
		for i = 6, 12 do one.lobby:step(now + i);two.lobby:step(now + i) end
		assert(#one.sent == 1 and #two.sent == 1 and one.sent[1].id == two.sent[1].id and ids(one.sent[1].duel) == ids(two.sent[1].duel))
		assert(one.sent[1].id == one.sent[1].id:lower() and #one.sent[1].id == 36 and one.sent[1].duel.size == 1)
		assert(not one.lobby.of[a] and one.seen[a] == false and #one.started + #two.started == 0)
	end)
	test("queue: a no, Play bots, leaving and silence: the other one looks on and never meets them again this time", function()
		for _, how in { "no", "close", "bots", "silent" } do
			local store = newStore();local one, two = server("one", store), server("two", store)
			local a, b = person(1), person(2)
			one.look(a);one.lobby:step(now);two.look(b);two.lobby:step(now + 1)
			if how == "bots" then one.lobby:act(a, { act = "bots" });assert(#one.started == 1);one.lobby:step(now + 1.5);two.lobby:step(now + 2.5)
			else
				one.lobby:step(now + 3.1);two.say(b, true);two.lobby:step(now + 3.5)
				if how == "no" then one.say(a, false);assert(one.phase(a) == "SET");one.lobby:step(now + 4)
				elseif how == "close" then one.lobby:act(a, { act = "stop" });assert(not one.lobby.of[a]);one.lobby:step(now + 4)
				else one.lobby:step(now + 20);assert(one.phase(a) == "SET") end
			end
			two.lobby:step(now + 21);assert(two.phase(b) == "LOOK" and #two.sent == 0, how)
			if how == "bots" then continue end
			task.wait(0.03);one.look(a) -- (the clock moves on: a new search)
			for i = 22, 40, 3 do one.lobby:step(now + i);two.lobby:step(now + i) end
			assert(one.phase(a) == "LOOK" and two.phase(b) == "LOOK" and #one.sent + #two.sent == 0, how)
		end
	end)
	test("queue: whoever has not been heard of for 12 seconds is gone; a server that dies with a yes owed holds nobody up", function()
		local store = newStore();local one, two = server("one", store), server("two", store)
		local a, b = person(1), person(2)
		one.look(a);one.lobby:step(now);two.look(b);two.lobby:step(now + 13)
		assert(two.phase(b) == "LOOK")
		local three, c = server("three", store), person(3)
		three.look(c);three.lobby:step(now + 14);assert(three.phase(c) == "FOUND")
		three.say(c, true);three.lobby:step(now + 15) -- (and two is never heard of again)
		for i = 16, 50, 1.5 do three.lobby:step(now + i) end
		assert(three.phase(c) == "LOOK" and #three.sent == 0)
	end)
	test("queue: the store down: two in one server still meet and fly at once, Play bots too, it is asked less often, and comes back by itself", function()
		local store = newStore();store.down = true
		local one = server("one", store);local a, b, c = person(1), person(2), person(3)
		one.look(c);for i = 0, 60, 0.5 do one.lobby:step(now + i) end
		assert(one.phase(c) == "LOOK" and store.calls < 7, "asked " .. store.calls)
		one.lobby:act(c, { act = "bots" });assert(#one.started == 1)
		one.look(a);one.look(b);one.lobby:step(now + 61);assert(one.phase(a) == "FOUND")
		one.say(a, true);one.say(b, true);assert(#one.started == 2 and #one.sent == 0)
		store.down = false;local two, d = server("two", store), person(4)
		one.look(c);two.look(d);for i = 62, 130, 1 do one.lobby:step(now + i);two.lobby:step(now + i);if two.phase(d) == "FOUND" then break end end
		assert(two.phase(d) == "FOUND")
	end)
	test("queue: nobody looks, nothing is asked; people of one server meet without it", function()
		local store = newStore();local one = server("one", store);local a, b = person(1), person(2)
		for i = 0, 20 do one.lobby:step(now + i) end
		assert(store.calls == 0)
		one.look(a);one.look(b);one.lobby:step(now + 21);assert(one.phase(a) == "FOUND" and store.calls == 0)
	end)
	test("queue: a friend and you from one server against two strangers of two others: three servers, one room", function()
		local store = newStore();local one, two = server("one", store), server("two", store)
		local a, b, c, d = person(1), person(2), person(3), person(4)
		one.lobby:act(a, { act = "set", size = 2 })
		one.lobby.asks[b] = { from = a, size = 2, untilAt = now + 15 };one.lobby:act(b, { act = "reply", yes = true })
		two.lobby:act(c, { act = "set", size = 2 })
		two.lobby.asks[d] = { from = c, size = 2, untilAt = now + 15 };two.lobby:act(d, { act = "reply", yes = true })
		one.look(a, 2);two.look(c, 2);one.lobby:step(now);two.lobby:step(now + 1);one.lobby:step(now + 3.1)
		assert(one.phase(b) == "FOUND" and #one.seen[b].foes == 2 and #one.seen[b].people == 2)
		one.say(a, true);two.say(c, true);two.say(d, true)
		one.lobby:step(now + 4.2);two.lobby:step(now + 4.3);one.lobby:step(now + 5.3);assert(#one.sent + #two.sent == 0, "b has not said yes")
		one.say(b, true);one.lobby:step(now + 5.5);two.lobby:step(now + 6)
		assert(#one.sent == 2 and #two.sent == 2 and one.sent[2].id == two.sent[1].id and #one.sent[1].duel.sides[1] == 2)
	end)
	test("queue: a hundred and fifty parties fit in one item", function()
		local mine, n = {}, 0
		for i = 1, 150 do
			table.insert(mine, { id = tostring(1000000000 + i), people = { { id = 1000000000 + i, name = string.rep("w", 20), level = 50, prestige = 3, rank = 9 } }, level = 2.123456, since = now + i, refused = {} })
			for j = 1, i - 1 do if i <= 12 then table.insert(mine[i].refused, tostring(1000000000 + j)) end end
		end
		local item = Queue.step(nil, Http:GenerateGUID(false), mine, now, 1, function() n += 1;return Http:GenerateGUID(false) end)
		assert(#item.parties + #item.groups * 2 == 80 and #Http:JSONEncode(item) < 32000, "bytes " .. #Http:JSONEncode(item))
	end)
	test("where it is flown: here up to 4 duelling and half the places; asked inside a match only the 4 count; else a server of its own", function()
		assert(not Lobby.full(0, 2, 6, 12) and Lobby.full(0, 2, 7, 12) and not Lobby.full(2, 2, 6, 12) and Lobby.full(3, 2, 2, 12) and Lobby.full(4, 1, 1, 12))
		local one = server("one", newStore());local a, b = person(1), person(2)
		one.lobby.crowd = 12
		one.rounds.joined[a], one.rounds.joined[b] = true, true
		one.lobby:fly({ { a }, { b } }, true);assert(#one.started == 1 and #one.sent == 0, "from the match: they have their seats")
		one.duels.of = { x = 1, y = 1, z = 1 }
		one.lobby:fly({ { a }, { b } }, true)
		assert(#one.started == 1 and #one.sent == 2 and one.sent[1].id == one.sent[2].id and ids(one.sent[1].duel) == "1,/2,/" and not one.rounds.joined[a])
		one.duels.of = {};local c = person(3)
		one.lobby:act(c, { act = "bots", size = 2 })
		assert(#one.started == 1 and #one.sent == 3 and ids(one.sent[3].duel) == "3,//" and one.sent[3].duel.size == 2 and not one.lobby.of[c])
		one.rounds.matchmaking.platform = nil;one.lobby:fly({ { person(4) }, { "bot" } });assert(#one.started == 2, "Studio: always here")
	end)
	local function facts(...) local list = {};for _, id in { ... } do table.insert(list, { id = id, name = "P" .. id, level = 1, prestige = 0, rank = 1 }) end;return list end
	local function room(duel)
		local s = server("duel", newStore(), "duel", duel);local here = {}
		s.lobby.playerOf = function(id) return here[id] end
		return s, here
	end
	test("arriving: once everybody is here and loaded it starts, once, in the right places", function()
		local s, here = room({ size = 2, sides = { facts(1, 2), facts(3) } });local a, b, c = person(1), person(2), person(3)
		here[1] = a;s.lobby:step(now)
		assert(#s.started == 0 and s.phase(a) == "WAIT" and s.seen[a].phase == "FOUND" and s.seen[a].said == true and s.seen[a].arriving and #s.seen[a].people == 2 and s.seen[a].foes[1].id == 3)
		here[2], here[3] = b, c;c.at.ClassroomLoaded = nil;s.lobby:step(now + 20);assert(#s.started == 0, "one is still loading")
		assert(s.seen[b].untilAt == now + 40)
		c.at.ClassroomLoaded = true;s.lobby:step(now + 21);s.lobby:step(now + 50)
		assert(#s.started == 1 and s.started[1][1][1] == a and s.started[1][1][2] == b and s.started[1][2][1] == c and s.started[1][2][2] == "bot")
		assert(not s.lobby.of[a] and s.seen[a] == false)
	end)
	test("arriving: 40 seconds after the first a bot takes the missing one's place; who comes later is in the menu", function()
		local s, here = room({ size = 1, sides = { facts(1), facts(2) } });local a, b = person(1), person(2)
		s.lobby:step(now);here[1] = a;s.lobby:step(now + 5);s.lobby:step(now + 44.9);assert(#s.started == 0)
		s.lobby:step(now + 45);assert(#s.started == 1 and s.started[1][1][1] == a and s.started[1][2][1] == "bot")
		here[2] = b;s.lobby:step(now + 46);assert(#s.started == 1 and not s.lobby.of[b])
		s.look(b);assert(s.phase(b) == "LOOK")
	end)
	test("arriving: who presses Play while waiting is out, the other one flies; strangers and rooms without a duel's row start nothing", function()
		local s, here = room({ size = 1, sides = { facts(1), facts(2) } });local a, b = person(1), person(2)
		here[1] = a;s.lobby:step(now);s.lobby:stop(a);s.lobby:step(now + 1);assert(#s.started == 0 and not s.lobby.of[a])
		here[2] = b;s.lobby:step(now + 2);assert(#s.started == 1 and s.started[1][1][1] == "bot" and s.started[1][2][1] == b)
		local t, there = room({ size = 1, sides = { facts(1), facts(2) } });there[9] = person(9);t.lobby:step(now);t.lobby:step(now + 60)
		assert(#t.started == 0 and not next(t.lobby.of))
		local u, where = room(nil);where[1] = a;u.lobby:step(now);assert(#u.started == 0)
		local v = server("x", newStore(), "regular", { size = 1, sides = { facts(1), {} } });v.lobby.playerOf = function() return a end
		v.lobby:step(now);assert(#v.started == 0, "only a duel's own server")
	end)
	return output
end
return Spec
