-- A finished duel (DuelService:finish): who is paid, and whose win counts on the chalkboard.
local Service = require(game:GetService("ServerScriptService"):WaitForChild("FlyFightPaper").DuelService)
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper").Generated.Gameplay).duel
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
function Spec.run()
	local output, test = Suite.new()
	test("duel over: the winner's win counts, at most so often a day against the same person, always against bots", function()
		local wins, paid = {}, {}
		local moved = {}
		local seasoned = { statistics = { matches = 9, eliminations = 40 }, qualification = { count = 3 } }
		local rounds = { reward = function(_, id, _, input)
			if input.met then return end
			if input.kind == "statistics" then wins[id] = (wins[id] or 0) + (input.deltas.duelWins or 0);moved[id] = input.rankChange else paid[id] = (paid[id] or 0) + 1 end
		end, sendProfile = function() end, profiles = { view = function() return seasoned end } }
		local service = setmetatable({ rounds = rounds, paid = {} }, Service)
		local a, b = { UserId = 1 }, { UserId = 2 }
		local function over(people, seats)
			local met = { {}, {} } -- (both lists, also of whoever has left)
			for side, list in seats do for _, who in list do if who ~= "bot" then table.insert(met[side], { id = who.UserId, strength = 1000 }) end end end
			service:finish({ id = 1, size = 1, people = people, seats = seats, met = met, bots = seats[1][1] == "bot" and { x = { level = 1 } } or seats[2][1] == "bot" and { x = { level = 1 } } or {},
				pilots = { x = { side = seats[1][1] == "bot" and 1 or 2 } }, rules = { winner = 1, phase = "OVER", wins = { 3, 0 }, pay = function() return {}, 50 end }, tally = {} }, 0)
		end
		for _ = 1, Config.paid_a_day + 2 do over({ [a] = 1, [b] = 2 }, { { a }, { b } }) end
		assert(wins[1] == Config.paid_a_day and (wins[2] or 0) == 0 and moved[1] == 20 and paid[1] == Config.paid_a_day and paid[2] == Config.paid_a_day)
		over({ [a] = 1 }, { { a }, { "bot" } });assert(wins[1] == Config.paid_a_day + 1)
		over({ [b] = 2 }, { { "bot" }, { b } });assert((wins[2] or 0) == 0 and paid[2] == Config.paid_a_day + 1)
	end)
	test("rounds against a bot move the player's rating, a wall moves nothing", function()
		local sent, save = {}, { statistics = { matches = 9, eliminations = 40, rating = 1000, rated = 30 }, qualification = { count = 3 } }
		local service = setmetatable({ rounds = { profiles = { view = function() return save end }, reward = function(_, _, id, input) sent[id] = input.rating end } }, Service)
		local a = { UserId = 1, Parent = true }
		local duel = { rules = { phase = "FIGHT", down = function() end }, tally = {}, from = {}, fought = {}, bots = { x = { level = 1 } } }
		local me, bot = { id = "1", player = a, side = 1, duel = duel }, { id = "x", side = 2, duel = duel }
		duel.pilots = { ["1"] = me, x = bot }
		service:down(me);service:down(bot);service:learn(a, duel, "none");assert(sent["none:rating"] == nil)
		service:down(bot, "1");service:down(bot, "1");service:learn(a, duel, "won");assert(sent["won:rating"] == 17) -- 2 x 24 x .35
		duel.fought = {};service:down(me, "x");service:learn(a, duel, "lost");assert(sent["lost:rating"] == -16) -- 24 x .65
	end)
	test("whoever left still counts for the three a day, so two friends can't trade wins by leaving", function()
		local save = { extensions = {} }
		local rounds = { profiles = { view = function() return save end }, reward = function() end }
		local service = setmetatable({ rounds = rounds, paid = {} }, Service)
		local a = { UserId = 1 }
		local duel = { id = 1, people = { [a] = 1 }, met = { { { id = 1 } }, { { id = 2 } } } }
		for i = 1, Config.paid_a_day + 1 do assert(service:mayPay(a, duel, 1) == (i <= Config.paid_a_day)) end
		save.extensions.met = { day = os.time() // 86400, times = { ["2"] = Config.paid_a_day } }
		assert(not setmetatable({ rounds = rounds, paid = {} }, Service):mayPay(a, duel, 1), "the count goes along to another server")
	end)
	test("a bot with nobody beside it starts at the average of the people it meets", function()
		local service = setmetatable({}, Service)
		local a, b = { UserId = 1 }, { UserId = 2 }
		local duel = { people = { [a] = 1, [b] = 1 }, seats = { { a, b }, { "bot", "bot" } }, form = { [a] = { level = 2 }, [b] = { level = 4 } } }
		assert(service:startLevel(duel, 2, 1) == 3 and service:startLevel(duel, 2, 2) == 3)
	end)
	test("a player's row is what each round added, also when a new match wiped the records", function()
		local record = { damage = 10, kills = 1, deaths = 0, collisionDeaths = 0, shots = 5, hits = 1 }
		local service = setmetatable({ flight = { records = { ["1"] = record } } }, Service)
		local a = { UserId = 1 }
		local duel = { people = { [a] = 1 }, flown = {}, from = { [a] = { at = 0, record = record, was = { damage = 4, takedowns = 0, downs = 0, crashes = 0, shots = 2, hits = 0 } } } }
		service:count(duel, 30)
		duel.from = { [a] = { at = 50, downAt = 60, record = {}, was = {} } }
		service:count(duel, 90)
		local row = duel.flown[a]
		assert(row.seconds == 40 and row.damage == 16 and row.takedowns == 2 and row.shots == 8 and row.hits == 2)
	end)
	test("after a lost round only a bot that is nobody's partner changes its plane", function()
		local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
		local catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
		local service = setmetatable({ flight = { catalog = catalog } }, Service)
		local a = { UserId = 1, GetAttribute = function() return 1 end }
		local start = catalog:starterLoadout()
		local own, foe = { side = 1, loadout = start }, { side = 2, loadout = start }
		local duel = { people = { [a] = 1 }, seats = { { a, "bot" }, { "bot" } }, form = { [a] = { level = 1 } }, bots = { own = {}, foe = {} },
			pilots = { a = { side = 1, player = a, loadout = start }, own = own, foe = foe } }
		duel.lost = 1;service:counter(duel);assert(own.loadout == start and foe.loadout == start)
		duel.lost = 2;service:counter(duel);assert(own.loadout == start and foe.loadout ~= start and duel.lost == nil)
	end)
	return output
end
return Spec
