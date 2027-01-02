local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.DuelRules)
local Gameplay = require(Root.Generated.Gameplay)
local Config = Gameplay.duel
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
local function person(id) return id:sub(1, 3) ~= "bot" end
local function full() return 1 end
function Spec.run()
	local output, test = Suite.new()
	-- From the rest into the next fight, and one plane down.
	local function round(d, now, loser)
		assert(d:tick(now + Config.rest_seconds, person, full) == "fight")
		if loser then d:down(loser) end
		assert(d:tick(now + Config.rest_seconds + 1, person, full) == "shown")
		return now + Config.rest_seconds + 1 + Config.shown_seconds
	end
	test("duel: first to three wins; the ends change every round; pay goes by what you did, never by time", function()
		local d = Rules.new({ { "a" }, { "b" } }, 0)
		assert(d:endOf(1) == 1 and d:endOf(2) == 2)
		local now = round(d, 0, "b");assert(d:tick(now, person, full) == "rest" and d:endOf(1) == 2)
		now = round(d, now, "a");assert(d:tick(now, person, full) == "rest" and d.wins[1] == 1 and d.wins[2] == 1)
		now = round(d, now, "b");assert(d:tick(now, person, full) == "rest")
		now = round(d, now, "b");assert(d:tick(now, person, full) == "over" and d.winner == 1 and d.wins[1] == 3)
		local P = Config.paper
		local parts, sum = d:pay(1, { paid = 100, folds = 3, clean = 1 }, true)
		assert(parts.hits == math.floor(100 * P.health + .5) and sum == P.finished + parts.hits + 3 * P.fold + 3 * P.round + P.clean + P.win)
		assert(select(2, d:pay(1, nil, false)) == P.finished + 3 * P.round + P.win_bot and select(2, d:pay(2)) == P.finished + P.round)
		d.endedAt = now + 9999;assert(select(2, d:pay(2)) == P.finished + P.round)
		assert(Rules.better({ id = "b", folds = 2, damage = 0 }, { id = "a", folds = 1, damage = 50 }) and Rules.better({ id = "a" }, { id = "b" }))
		assert(d:tick(now + 100, person, full) == nil)
	end)
	test("duel: Ready from every person starts the round early; a bot is always ready", function()
		local d = Rules.new({ { "a" }, { "b" } }, 0)
		d:setReady("a");assert(d:tick(1, person, full) == nil);d:setReady("b");assert(d:tick(2, person, full) == "fight")
		local e = Rules.new({ { "a" }, { "bot1" } }, 0)
		assert(e:tick(1, person, full) == nil);e:setReady("a");assert(e:tick(2, person, full) == "fight")
	end)
	test("duel: both down in one step counts for nobody", function()
		local d = Rules.new({ { "a" }, { "b" } }, 0)
		d:tick(15, person, full);d:down("a");d:down("b")
		assert(d:tick(16, person, full) == "shown" and d.won == nil and d.wins[1] + d.wins[2] == 0)
	end)
	test("duel: two a side, the round goes on with one left; time up goes to more health", function()
		local d = Rules.new({ { "a", "bot1" }, { "b", "bot2" } }, 0)
		d:tick(15, person, full);d:down("a");assert(d:tick(16, person, full) == nil)
		assert(d:tick(15 + Config.round_seconds, person, function(id) return id == "bot1" and .9 or .4 end) == "shown" and d.won == 1)
		local e = Rules.new({ { "a" }, { "b" } }, 0)
		e:tick(15, person, full);assert(e:tick(15 + Config.round_seconds, person, full) == "shown" and e.won == nil)
	end)
	test("duel: leaving loses it, a partner plays on; going down at the desk is nothing", function()
		local d = Rules.new({ { "a" }, { "b" } }, 0)
		d:down("a");assert(not d.out.a);d:leave("a", 30);assert(d.phase == "OVER" and d.winner == 2 and d.left)
		local e = Rules.new({ { "a", "c" }, { "b", "bot2" } }, 0)
		e:leave("a", 5);assert(e.phase == "REST");e:leave("c", 6);assert(e.winner == 2)
	end)
	test("duel: a bot takes an empty place between rounds only; how strong the bots start", function()
		local d = Rules.new({ { "a", "c" }, { "b", "bot2" } }, 0)
		d:leave("a", 5);d:enter("bot3", 1);assert(#d.sides[1] == 2 and d.side.bot3 == 1)
		d:tick(100, person, full);d:enter("bot4", 1);assert(#d.sides[1] == 2 and d.phase == "FIGHT")
		d:down("c");assert(d:tick(101, person, full) == nil);d:down("bot3");assert(d:tick(102, person, full) == "shown" and d.won == 2)
		assert(Rules.botLevel({ { 1 }, { 3 } }, 1, 2) == 2 and Rules.botLevel({ { 1 }, { 3 } }, 2, 2) == 2) -- two strangers: equal bots
		assert(Rules.botLevel({ { 1, 3 }, {} }, 2, 1) == 1 and Rules.botLevel({ { 1, 3 }, {} }, 2, 2) == 3) -- two friends: a bot for each
		assert(Rules.botLevel({ { 2.5 }, {} }, 2, 2) == 2.5 and Rules.botLevel({ { 2.5 }, {} }, 1, 2) == 2.5)
	end)
	test("duel: once only bots fly the round ends soon, by health", function()
		local d = Rules.new({ { "a", "bot1" }, { "bot2", "bot3" } }, 0)
		d:tick(15, person, full);d:down("a");d:botsAlone(20);d:botsAlone(40)
		assert(d:tick(20 + Config.bots_alone_seconds - 1, person, full) == nil)
		assert(d:tick(20 + Config.bots_alone_seconds, person, function(id) return id == "bot1" and .9 or .4 end) == "shown" and d.won == 1)
	end)
	test("duel: the pulse comes after 12 quiet seconds, blinks, and stops with a hit", function()
		local d = Rules.new({ { "a" }, { "b" } }, 0)
		d:tick(15, person, full)
		assert(not d:pulse(26) and d:pulse(27.1) and not d:pulse(29) and d:pulse(27.1 + Config.pulse_every_seconds))
		d:hit(30);assert(not d:pulse(32) and d:pulse(42.1))
	end)
	test("duel: a bot's skill slides along one ladder, and follows the player within its reach", function()
		local P = Gameplay.bots.profiles
		assert(Rules.skill(P, 1).turn_factor == P.rookie.turn_factor and Rules.skill(P, 4).turn_factor == P.ace.turn_factor and Rules.skill(P, 9).yo_yo == 0 and Rules.skill(P, 0).turn_factor < P.rookie.turn_factor)
		local half, tier = Rules.skill(P, 2.5)
		assert(math.abs(half.turn_factor - (P.regular.turn_factor + P.experienced.turn_factor) / 2) < 1e-9 and tier == "experienced")
		assert(#half.reaction_seconds == 2 and half.reaction_seconds[1] < half.reaction_seconds[2] and half.yo_yo == .5)
		for name, weight in P.experienced.evade_moves do assert(math.abs(half.evade_moves[name] - (weight + (P.regular.evade_moves[name] or 0)) / 2) < 1e-9) end
		local level = 2
		for _ = 1, 50 do level = Rules.adapt(level, 2, 1, 0) end
		local reach, down = Config.adapt_reach, Config.adapt_down -- { a beginner's, an ace's }
		assert(math.abs(level - (2 + reach[1] + (reach[2] - reach[1]) / 3)) < 1e-9)
		for _ = 1, 100 do level = Rules.adapt(level, 2, -1, 60) end
		assert(math.abs(level - (2 - down[1] - (down[2] - down[1]) / 3)) < 1e-9)
		level = 1 -- (Alan 2027-01-01: a beginner who is winning keeps a beginner's bot)
		for _ = 1, 50 do level = Rules.adapt(level, 1, 1, 0) end
		assert(level <= 1.2)
		local hands = math.huge -- (the better bot is never the slower one)
		for at = 0, 5, .5 do local now = Rules.skill(P, at, true).hand_delay_seconds[2];assert(now <= hands);hands = now end
		assert(Rules.adapt(2, 2, Config.adapt_lead, 0) == 2)
	end)
	test("duel: who meets whom: strangers against each other, friends together, a no is remembered", function()
		local function party(level, count) return { people = count == 2 and { "p", "q" } or { "p" }, level = level, refused = {} } end
		local a, b, c, d, pair = party(1), party(2), party(3), party(4), party(2, 2)
		assert(Rules.match({ a }, 1) == nil and Rules.match({}, 2) == nil)
		local one = Rules.match({ a, b, c }, 1);assert(one[1][1] == b and one[2][1] == a and #one[1] + #one[2] == 2)
		local two = Rules.match({ a, b }, 2);assert(#two[1] == 1 and #two[2] == 1)
		local four = Rules.match({ a, b, c, d }, 2);assert(four[1][1] == d and four[1][2] == a and four[2][1] == c and four[2][2] == b)
		local three = Rules.match({ a, pair, b }, 2);assert(three[1][1] == pair and #three[1] == 1 and #three[2] == 2)
		local lone = Rules.match({ a, b, c }, 2);assert(#lone[1] == 1 and #lone[2] == 2)
		b.refused[a] = true
		assert(Rules.match({ a, b }, 1) == nil and Rules.match({ a, b, c }, 1)[2][1] == a)
	end)
	return output
end
return Spec
