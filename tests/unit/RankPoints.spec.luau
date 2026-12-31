local Points = require(game.ReplicatedStorage.FlyFightPaper.Shared.RankPoints)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
function Spec.run()
	local result, test = Suite.new()
	test("everybody starts at 0, never goes below, and a rank once reached stays", function()
		local saved = Points.add(nil, -30);assert(saved.points == 0 and saved.best == 0 and Points.valid(saved))
		saved = Points.add(saved, 250);saved = Points.add(saved, -80)
		assert(saved.points == 170 and saved.best == 250 and Points.rank(saved.points) == 2 and Points.rank(saved.best) == 3)
		saved.season += 1;assert(Points.of(saved) == 0 and Points.add(saved, 5).best == 5) -- another season
		assert(Points.rank(0) == 1 and Points.rank(99) == 1 and Points.rank(900) == 10 and Points.rank(5000) == 10)
		assert(Points.valid(nil) and not Points.valid({ season = 1, points = 3, best = 2 }) and not Points.valid({ season = 1, points = 0.5, best = 2 }))
	end)
	test("a duel: 20 between equals, about 30 against 200 more, 10 against 200 fewer, half two a side", function()
		assert(Points.duel(400, { 1400 }, true, 1, true) == 20 and Points.duel(400, { 1400 }, false, 1, true) == -20)
		assert(Points.duel(400, { 1600 }, true, 1, true) == 30 and Points.duel(400, { 1200 }, true, 1, true) == 10)
		assert(Points.duel(400, { 1400, 1400 }, true, 2, true) == 10)
		assert(Points.duel(5, { 1000 }, false, 1, true) == -5) -- (never below 0)
	end)
	test("bots carry nobody into the two top ranks, people do; losing to a bot always costs", function()
		assert(Points.duel(795, { 1600 }, true, 1, false) == 4 and Points.duel(799, { 1600 }, true, 1, false) == 0 and Points.duel(950, { 1600 }, true, 1, false) == 0)
		assert(Points.duel(799, { 1799 }, true, 1, true) == 20 and Points.duel(950, { 1600 }, false, 1, false) < -30)
		local bots, person = { { 1600 }, { 1600 } }, { { 1800, person = true } }
		assert(Points.match(799, 30, bots, {}, {}, {}) == 0 and Points.match(799, 30, person, {}, {}, {}) == 3)
		assert(Points.match(0, 0, { { 1000 } }, {}, {}, {}) == 8 and Points.match(100, 0, {}, { { 1100 } }, {}, {}) == -8)
	end)
	test("over many duels the stronger player ends higher, whatever the order", function()
		local random, skill, points = Random.new(7), { 0, 150, 300, 450, 600 }, { 0, 0, 0, 0, 0 }
		for _ = 1, 6000 do
			local a, b = random:NextInteger(1, 5), random:NextInteger(1, 5)
			if a ~= b then
				local won = random:NextNumber() < 1 / (1 + 10 ^ ((skill[b] - skill[a]) / 400))
				local mine, theirs = 1000 + points[a], 1000 + points[b]
				points[a] += Points.duel(points[a], { theirs }, won, 1, true);points[b] += Points.duel(points[b], { mine }, not won, 1, true)
			end
		end
		for i = 2, 5 do assert(points[i] > points[i - 1], table.concat(points, " ")) end
	end)
	test("the first rank after the beginner matches is one of the four lowest", function()
		assert(Points.first(11, 3) == 0 and Points.first(12, 3) == 100 and Points.first(29, 3) == 100 and Points.first(30, 3) == 200)
		assert(Points.first(60, 3) == 200 and Points.first(63, 3) == 300 and Points.first(500, 3) == 300)
	end)
	return result
end
return Spec
