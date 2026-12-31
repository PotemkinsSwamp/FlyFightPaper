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
	test("duel: first to three wins; the ends change every round; pay goes by the minute", function()
		local d = Rules.new({ { "a" }, { "b" } }, 0)
		assert(d:endOf(1) == 1 and d:endOf(2) == 2)
		local now = round(d, 0, "b");assert(d:tick(now, person, full) == "rest" and d:endOf(1) == 2)
		now = round(d, now, "a");assert(d:tick(now, person, full) == "rest" and d.wins[1] == 1 and d.wins[2] == 1)
		now = round(d, now, "b");assert(d:tick(now, person, full) == "rest")
		now = round(d, now, "b");assert(d:tick(now, person, full) == "over" and d.winner == 1 and d.wins[1] == 3)
		assert(d:pay(1) == math.floor(now / 60 * Config.paper_winner + .5) and d:pay(2) < d:pay(1))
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
	test("duel: the pulse comes after 12 quiet seconds, blinks, and stops with a hit", function()
		local d = Rules.new({ { "a" }, { "b" } }, 0)
		d:tick(15, person, full)
		assert(not d:pulse(26) and d:pulse(27.1) and not d:pulse(29) and d:pulse(27.1 + Config.pulse_every_seconds))
		d:hit(30);assert(not d:pulse(32) and d:pulse(42.1))
	end)
	test("duel: a bot's skill slides between two of the four, and follows the player within its reach", function()
		local P = Gameplay.bots.profiles
		assert(Rules.skill(P, 1).turn_factor == P.rookie.turn_factor and Rules.skill(P, 4).turn_factor == P.ace.turn_factor and Rules.skill(P, 9).turn_factor == P.ace.turn_factor)
		local half, tier = Rules.skill(P, 2.5)
		assert(math.abs(half.turn_factor - (P.regular.turn_factor + P.experienced.turn_factor) / 2) < 1e-9 and tier == "experienced")
		assert(#half.reaction_seconds == 2 and half.reaction_seconds[1] < half.reaction_seconds[2] and half.evade_moves == P.experienced.evade_moves)
		local level = 2
		for _ = 1, 50 do level = Rules.adapt(level, 2, 1, 0) end
		assert(level == 2 + Config.adapt_reach)
		for _ = 1, 100 do level = Rules.adapt(level, 2, -1, 60) end
		assert(level == 1)
		assert(Rules.adapt(2, 2, Config.adapt_lead, 0) == 2)
	end)
	return output
end
return Spec
