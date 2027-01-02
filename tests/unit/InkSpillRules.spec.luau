local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.InkSpillRules)
local N = Rules.NUMBERS
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
function Spec.run()
	local output, test = Suite.new()
	test("ink: an inky plane has one Point Popper and nothing else, on every body; it is slower and weaker than itself clean", function()
		local catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog))
		for _, own in require(Root.Shared.GoldRushRules).PLANES do
			local made, guns = Rules.inkLoadout(own), 0
			for _, weapon in made.weapon_mounts do
				if weapon then guns += 1;assert(weapon == "popper") end
			end
			local stats, why = catalog:deriveStats(made)
			assert(stats, why)
			assert(guns == 1 and made.body == own.body)
		end
		assert(N.ink_speed < 1 and N.ink_health < 1)
	end)
	local T = N.round_seconds
	local NEXT = T + N.pause_seconds -- the second round begins
	-- `inky`: how many are inky as it starts (the game begins with one)
	local function new(count, seed, inky)
		local ids = {}
		for i = 1, count do ids[i] = "p" .. i end
		local r = Rules.new({ now = 0, random = Random.new(seed or 1), ids = ids })
		local has = 1
		for _, id in ids do
			if has < (inky or 1) and not r.inky[id] then r.inky[id] = true; has += 1 end
		end
		return r
	end
	local function of(r, side)
		local list = {}
		for _, id in r.ids do
			if r:side(id) == side then table.insert(list, id) end
		end
		return list
	end
	local function events(list, kind)
		local found = {}
		for _, event in list do
			if event.kind == kind then table.insert(found, event) end
		end
		return found
	end
	-- Inks clean planes, one each second from `now`, until `keep` are left.
	local function inkDownTo(r, keep, now)
		local hunter, clean = of(r, "ink")[1], of(r, "clean")
		for i = 1, #clean - keep do r:down(clean[i], hunter, now + i) end
		return hunter, clean
	end
	test("ink spill: one plane starts inky, however many fly", function()
		assert(#of(new(12), "ink") == 1 and #of(new(2), "ink") == 1)
	end)
	test("ink spill: nobody begins inky two rounds running; a pause of eight seconds, two rounds, then over", function()
		for seed = 1, 20 do
			local r = new(12, seed)
			local first = of(r, "ink")
			r:tick(T);assert(r.phase == "PAUSE" and r:result() == nil)
			r:tick(NEXT - .1);assert(r.phase == "PAUSE")
			r:tick(NEXT);assert(r.phase == "ROUND" and r.round == 2 and #of(r, "ink") == 1)
			for _, id in first do assert(r:side(id) == "clean") end
			r:tick(NEXT + T);assert(r.phase == "OVER" and r:result().winner == r:standing()[1])
		end
	end)
	test("ink spill: two planes: the other one begins the second round", function()
		local s = new(2);local first = of(s, "ink")[1];s:tick(T);s:tick(NEXT);assert(#of(s, "ink") == 1 and of(s, "ink")[1] ~= first)
	end)
	test("ink spill: only an inky and a clean plane can hurt each other, and bots hunt by that", function()
		local r = new(12, 1, 3)
		local ink, clean = of(r, "ink"), of(r, "clean")
		assert(r:canHurt(ink[1], clean[1]) and r:canHurt(clean[1], ink[1]))
		assert(not r:canHurt(clean[1], clean[2]) and not r:canHurt(ink[1], ink[2]) and not r:canHurt(ink[1], "nobody"))
		assert(#r:prey(ink[1]) == 9 and #r:prey(clean[1]) == 3 and #r:prey("nobody") == 0)
		r:tick(T);assert(not r:canHurt(ink[1], clean[1]))
	end)
	test("ink spill: a clean plane taken down or crashing turns inky; inking pays 100, stopping an inky one 50", function()
		local r = new(12, 1, 3)
		local ink, clean = of(r, "ink"), of(r, "clean")
		r:down(clean[1], ink[1], 1);r:down(clean[2], nil, 2);r:down(ink[2], clean[3], 3);r:down(ink[2], nil, 4)
		r:down(clean[4], clean[3], 5)
		local p = r:points()
		assert(r:side(clean[1]) == "ink" and r:side(clean[2]) == "ink" and r:side(ink[2]) == "ink" and r:side(clean[4]) == "clean")
		assert(p[ink[1]] == N.ink_points and p[clean[3]] == N.stop_points and p[clean[2]] == 0)
	end)
	test("ink spill: a ram between clean and inky pays both halves, in either order", function()
		for _, flip in { false, true } do
			local r = new(12, 1, 3)
			local ink, clean = of(r, "ink"), of(r, "clean")
			if flip then r:down(ink[1], clean[1], 1, nil, true) end
			r:down(clean[1], ink[1], 1, nil, true)
			if not flip then r:down(ink[1], clean[1], 1, nil, true) end
			assert(r:points()[ink[1]] == N.ink_points and r:points()[clean[1]] == N.stop_points)
		end
	end)
	test("ink spill: 10 for every 10 full seconds clean, 400 for being clean at the bell", function()
		local r = new(12, 1, 3)
		local ink, clean = of(r, "ink"), of(r, "clean")
		r:down(clean[1], ink[1], 29.9);r:down(clean[2], ink[1], 30)
		r:tick(9.9);assert(r:points()[clean[3]] == 0)
		r:tick(10);assert(r:points()[clean[3]] == 10 and r:points()[ink[2]] == 0)
		r:tick(T + 20)
		local p = r:points()
		assert(p[clean[1]] == 20 and p[clean[2]] == 30 and p[clean[3]] == T + 400 and p[ink[2]] == 0)
		r:tick(T + 21);assert(r:points()[clean[3]] == T + 400)
	end)
	test("ink spill: the last one to go inky gets 150 and the round ends early", function()
		local r = new(12, 1, 3)
		local _, clean = inkDownTo(r, 0, 20)
		r:tick(30)
		local last = clean[#clean]
		assert(r.phase == "PAUSE" and r:points()[last] == 20 + N.last_points and r:points()[clean[1]] == 20)
		assert(events(r:take(), "roundEnd")[1].ids[1] == last)
	end)
	test("ink spill: at three clean they are outlined, the last one is called, each once a round", function()
		local r = new(12, 1, 3)
		inkDownTo(r, 4, 0);r:tick(10);assert(#r:snapshot(10).outlined == 0 and #events(r:take(), "few") == 0)
		inkDownTo(r, 3, 10);r:tick(12);r:tick(13)
		local few = events(r:take(), "few")
		assert(#few == 1 and #few[1].ids == 3 and #r:snapshot(13).outlined == 3)
		inkDownTo(r, 1, 14);r:tick(20);r:tick(21)
		local list = r:take()
		assert(#events(list, "few") == 0 and #events(list, "last") == 1 and events(list, "last")[1].id == of(r, "clean")[1])
		r:tick(T);r:tick(NEXT);inkDownTo(r, 1, NEXT + 2);r:tick(NEXT + 20)
		list = r:take();assert(#events(list, "few") == 1 and #events(list, "last") == 1)
	end)
	test("ink spill: a joiner is clean in the first 20 seconds of a round, inky after", function()
		local r = new(12)
		r:enter("early", nil, 19.9);r:enter("late", nil, 20)
		assert(r:side("early") == "clean" and r:side("late") == "ink")
		r:tick(29.8);assert(r:points().early == 0);r:tick(29.9);assert(r:points().early == 10)
		r:tick(T);r:enter("resting", nil, T + 1);r:tick(NEXT);assert(r:points().resting == 0 and r.inky.resting ~= nil)
	end)
	test("ink spill: when the last inky plane leaves, a clean one turns, never the last clean one", function()
		local r = new(12, 1, 3)
		local ink = of(r, "ink")
		r:leave(ink[1], 1);r:leave(ink[2], 1);assert(#of(r, "ink") == 1)
		r:leave(ink[3], 1);assert(#of(r, "ink") == 1 and #of(r, "clean") == 8)
		local s = new(2)
		s:leave(of(s, "ink")[1], 1);assert(#of(s, "clean") == 1)
		s:leave("nobody", 2);s:down("nobody", nil, 2);s:tick(3);assert(s.phase == "ROUND" and s:side("nobody") == "clean")
	end)
	test("ink spill: a tie goes to more planes inked, then to who got the points first", function()
		local r = new(12, 1, 3)
		local ink, clean = of(r, "ink"), of(r, "clean")
		r:down(ink[2], clean[1], 1);r:down(ink[2], clean[1], 2) -- two stops and one inked are worth the same
		r:down(clean[2], ink[1], 4)
		assert(r:standing()[1] == ink[1] and r:standing()[2] == clean[1])
		r:down(clean[3], ink[3], 5) -- level with ink[1], but later
		assert(r:standing()[1] == ink[1] and r:standing()[2] == ink[3])
	end)
	test("ink spill: clean through both rounds is first, whatever the others have", function()
		local r = new(4)
		local ink = of(r, "ink")[1]
		r.score[ink] = 5000
		r:tick(T);r:take()
		local once = of(r, "clean")
		r:tick(NEXT)
		local both
		for _, id in once do both = both or r:side(id) == "clean" and id or nil end
		r:tick(NEXT + T)
		assert(r.survived[both] == 2 and r:result().winner ~= ink and r.survived[r:result().winner] == 2)
	end)
	return output
end
return Spec
