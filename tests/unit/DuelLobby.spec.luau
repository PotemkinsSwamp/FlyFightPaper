-- The way into a duel with pretend people (DuelLobby): found, no, friends together, somebody leaving.
local Lobby = require(game:GetService("ServerScriptService"):WaitForChild("FlyFightPaper").DuelLobby)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
local function person(id)
	return { UserId = id, DisplayName = "P" .. id, Parent = true, at = { ClassroomLoaded = true, PilotRating = 1000 }, GetAttribute = function(self, name) return self.at[name] end }
end
local function room()
	local started, seen = {}, {}
	local rounds = { flight = { pilots = {} }, joined = {}, matchmaking = { transfers = {} }, profiles = { view = function() return {} end } }
	rounds.withdraw = function(self, player) self.joined[player], self.flight.pilots[player] = nil, nil end
	local duels = { of = {}, start = function(_, seats) table.insert(started, seats);return {} end }
	local lobby = setmetatable({ rounds = rounds, duels = duels, of = {}, asks = {}, noes = {}, parties = {},
		view = { FireClient = function(_, player, view, ask) seen[player] = { view = view, ask = ask } end } }, Lobby)
	return lobby, started, seen, rounds
end
local function phase(lobby, player) return lobby.of[player] and lobby.of[player].phase end
function Spec.run()
	local output, test = Suite.new()
	local now = workspace:GetServerTimeNow()
	test("lobby: two who look meet; a no sends one back and they never meet again; both yes starts it", function()
		local lobby, started, seen = room()
		local a, b, c = person(1), person(2), person(3)
		lobby:act(a, { act = "look", size = 1 });lobby:step(now);assert(phase(lobby, a) == "LOOK")
		lobby:act(b, { act = "look", size = 1 });lobby:step(now)
		assert(phase(lobby, a) == "FOUND" and seen[a].view.foes[1].id == 2 and seen[b].view.foes[1].id == 1 and seen[b].view.people[1].id == 2)
		lobby:act(a, { act = "found", yes = false })
		assert(phase(lobby, a) == "SET" and phase(lobby, b) == "LOOK")
		lobby:act(a, { act = "look", size = 1 });lobby:step(now);assert(phase(lobby, a) == "LOOK" and phase(lobby, b) == "LOOK")
		lobby:act(c, { act = "look", size = 1 });lobby:step(now);assert(phase(lobby, c) == "FOUND")
		local with = lobby.of[a].phase == "FOUND" and a or b
		lobby:act(c, { act = "found", yes = true });assert(#started == 0)
		lobby:act(with, { act = "found", yes = true })
		assert(#started == 1 and #started[1][1] == 1 and #started[1][2] == 1 and not lobby.of[c] and not lobby.of[with])
	end)
	test("lobby: nobody answers: both stop looking; one answers: that one looks on", function()
		local lobby = room()
		local a, b = person(1), person(2)
		for _, p in { a, b } do lobby:act(p, { act = "look", size = 1 }) end
		lobby:step(now - 100) -- (found long ago: the answer is overdue at once)
		lobby:step(now);assert(phase(lobby, a) == "SET" and phase(lobby, b) == "SET")
		for _, p in { a, b } do lobby:act(p, { act = "stop" });lobby:act(p, { act = "look", size = 1 }) end
		lobby:step(now - 100);lobby:act(b, { act = "found", yes = true })
		lobby:step(now);assert(phase(lobby, a) == "SET" and phase(lobby, b) == "LOOK")
	end)
	test("lobby: one Roblox party looking one by one are partners; new rivals keeps the partners and never brings the old ones back", function()
		local lobby = room()
		local a, b, c, d = person(1), person(2), person(3), person(4)
		a.PartyId, b.PartyId, c.PartyId, d.PartyId = "x", "x", "", ""
		for _, p in { a, b } do lobby:act(p, { act = "look", size = 2 }) end
		lobby:step(now);assert(phase(lobby, a) == "LOOK" and lobby.of[a] == lobby.of[b] and #lobby.of[a].people == 2)
		lobby:act(c, { act = "look", size = 2 });lobby:step(now);assert(phase(lobby, c) == "FOUND" and phase(lobby, b) == "FOUND")
		for _, p in { a, b, c } do lobby:act(p, { act = "found", yes = true }) end
		local one, two = lobby:rivals({ a, b }), lobby:rivals({ c, d });one.refused[two] = true
		assert(lobby:rivals({}) == nil)
		lobby:step(now);assert(phase(lobby, a) == "LOOK" and phase(lobby, d) == "LOOK" and lobby.of[c] == lobby.of[d])
	end)
	test("lobby: a friend out of a match comes along, fights beside or against; whoever leaves lets the other stay", function()
		local lobby, started, seen, rounds = room()
		local a, b = person(1), person(2)
		rounds.joined[b] = true
		lobby:act(a, { act = "set", size = 2 })
		lobby.asks[b] = { from = a, size = 2, untilAt = now + 15 }
		lobby:act(b, { act = "reply", yes = true })
		assert(#lobby.of[a].people == 2 and lobby.of[b] == lobby.of[a] and not rounds.joined[b] and #seen[b].view.people == 2)
		lobby:act(b, { act = "stop" });assert(not lobby.of[b] and phase(lobby, a) == "SET" and #lobby.of[a].people == 1)
		lobby.asks[b] = { from = a, size = 2, untilAt = now + 15 };lobby:act(b, { act = "reply", yes = true })
		lobby:act(a, { act = "look", size = 2 });lobby:act(b, { act = "bots" })
		assert(started[1][1][1] == a and started[1][1][2] == b and started[1][2][1] == "bot" and started[1][2][2] == "bot")
		lobby:act(a, { act = "set", size = 1 })
		lobby.asks[b] = { from = a, size = 1, untilAt = now + 15 };lobby:act(b, { act = "reply", yes = true })
		lobby:act(a, { act = "look", size = 1 });assert(started[2][1][1] == a and started[2][2][1] == b)
	end)
	test("lobby: two strangers looking for 2 v 2 get a bot each; not from inside a match; rubbish is ignored", function()
		local lobby, started, _, rounds = room()
		local a, b, c = person(1), person(2), person(3)
		rounds.joined[c] = true
		lobby:act(c, { act = "look", size = 2 });assert(not lobby.of[c])
		lobby:act(a, "look");lobby:act(a, { act = "found", yes = true });lobby:act(a, { act = "reply", yes = true });assert(not lobby.of[a])
		for _, p in { a, b } do lobby:act(p, { act = "look", size = 2 }) end
		lobby:step(now)
		for _, p in { a, b } do lobby:act(p, { act = "found", yes = true }) end
		assert(#started == 1 and started[1][1][2] == "bot" and started[1][2][2] == "bot" and started[1][1][1] ~= started[1][2][1])
	end)
	return output
end
return Spec
