local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.LastPlaneRules)
local N = Rules.NUMBERS
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
local ROOM = { x = 2800, z = 2200 }
local SPOTS = { { x = 700, z = 500 }, { x = -700, z = -500 }, { x = 0, z = 0 } }
local function new(ids) return Rules.new({ now = 0, random = Random.new(1), ids = ids, room = ROOM, spots = SPOTS }) end
local function twelve()
	local ids = {}
	for i = 1, 12 do ids[i] = "p" .. i end
	return ids
end
-- One round flown from `now`: `order` goes down one a tick, `killer(victim)` says by whom. Ends in the next fight, or OVER.
local function round(r, now, order, killer)
	for _, id in order do
		now += 1
		r:down(id, killer and killer(id), now)
		r:tick(now, {})
	end
	assert(r.phase == "SHOWN")
	r:tick(now + N.shown_seconds, {})
	if r.phase == "BREAK" then r:tick(now + N.shown_seconds + N.break_seconds, {}) end
	return now + N.shown_seconds + N.break_seconds
end
-- p2..p12 (or the given ids) in order, leaving `keep` out.
local function all(keep, last)
	local order = {}
	for _, id in twelve() do
		if id ~= keep and id ~= last then table.insert(order, id) end
	end
	if last then table.insert(order, last) end
	return order
end
function Spec.run()
	local output, test = Suite.new()
	test("last plane: two rounds always; the last plane is celebrated, then nine seconds of break", function()
		local r = new({ "a", "b" })
		assert(r.phase == "FIGHT" and r.round == 1)
		r:down("b", "a", 5);r:tick(5, {})
		assert(r.phase == "SHOWN" and r:result() == nil)
		r:tick(4.9 + N.shown_seconds, {});assert(r.phase == "SHOWN")
		r:tick(5 + N.shown_seconds, {});assert(r.phase == "BREAK")
		r:tick(13.9 + N.shown_seconds, {});assert(r.phase == "BREAK")
		r:tick(14 + N.shown_seconds, {});assert(r.phase == "FIGHT" and r.round == 2)
		round(r, 14 + N.shown_seconds, { "b" })
		assert(r.phase == "OVER" and r:result().winner == "a")
		local kinds = {}
		for _, event in r:take() do kinds[event.kind] = (kinds[event.kind] or 0) + 1 end
		assert(kinds.fight == 2 and kinds.down == 2 and kinds.shown == 2 and kinds["break"] == 1 and kinds.over == 1 and #r:take() == 0)
	end)
	test("last plane: the last one gets 100, everybody 1 for each plane down before them, a takedown 2", function()
		local r = new({ "a", "b", "c" })
		r:down("c", "b", 1);r:tick(1, {});r:down("b", "a", 2);r:tick(2, {})
		local p = r:points()
		assert(p.c == 0 and p.b == 1 + 2 and p.a == 100 + 2 + 2)
	end)
	test("last plane: two rounds won without a takedown (222) beat second place with ten takedowns a round (60)", function()
		local r, now = new(twelve()), 0
		for _ = 1, 2 do now = round(r, now, all("p1", "p2"), function(id) return id ~= "p2" and "p2" or nil end) end
		local p = r:points()
		assert(p.p1 == 222 and p.p2 == 60 and r:result().winner == "p1")
	end)
	test("last plane: two down in one step with nobody left: more takedowns this round is last", function()
		for _, order in { { "a", "b" }, { "b", "a" } } do
			local r = new({ "a", "b", "c" })
			r:down("c", "b", 1);r:tick(1, {})
			for _, id in order do r:down(id, nil, 2) end
			r:tick(2, {})
			assert(r:points().b == 100 + 2 + 2 and r:points().a == 1)
			assert(r.wins.b == 1 and r.wins.a == 0)
		end
		local r = new({ "a", "b" })
		r:down("a", "b", 1);r:down("b", "a", 1);r:tick(1, {}) -- equal: by luck, one of them
		assert(r.wins.a + r.wins.b == 1 and r:points().a + r:points().b == 2 + 2 + 1 + 100)
	end)
	test("last plane: equal points go to more rounds won, then more takedowns, then who got there first", function()
		local r = new({ "a", "b", "c" })
		r.score.a, r.score.b, r.score.c = 5, 5, 5
		r.wins.c = 1;r.kills.b = 1
		assert(table.concat(r:standing()) == "cba")
		r.wins.c, r.kills.b, r.reached.a = 0, 0, 9
		assert(table.concat(r:standing()) == "bca")
	end)
	test("last plane: joining late waits and flies from the next round", function()
		local r = new({ "a", "b" })
		r:enter("late", nil, 3)
		assert(r:waiting("late") and not r:waiting("a") and r:snapshot(3).left == 2)
		r:down("late", "a", 4);assert(r:points().a == 0)
		r:down("b", "a", 5);r:tick(5, {});assert(r.phase == "SHOWN")
		local after = 5 + N.shown_seconds
		r:tick(after, {});assert(r:waiting("late") and not r:waiting("b"))
		r:tick(after + 9, {});assert(not r:waiting("late") and r:snapshot(after + 9).left == 3 and r:points().late == 0)
	end)
	test("last plane: leaving counts as going down, and a leaver is never the last plane", function()
		local r = new({ "a", "b", "c" })
		r:leave("c", 1);r:tick(1, {});r:down("b", nil, 2);r:tick(2, {})
		assert(r:points().a == 100 + 2 and r:points().b == 1 and r:points().c == nil and #r:standing() == 2)
		local e = new({ "a", "b" })
		e:down("a", "b", 1);e:leave("b", 1);e:tick(1, {})
		assert(e.wins.a == 1 and e.wins.b == 0)
		e:leave("nobody", 2);e:down("nobody", "a", 2);assert(not e:waiting("nobody") and e:dark("nobody", {}, 2) == 0)
	end)
	test("last plane: the light closes in step by step with rests between, 450 across at the end spot, then out", function()
		local r = new({ "a", "b" })
		local corner = Vector3.new(1399, 0, 1099)
		local start, steps = r:light(0), Rules.STEPS
		assert(r:lit(corner, 0) and r:lit(-corner, steps[1].from) and start.x == 0)
		local before = start.radius
		for i, step in steps do
			assert(r:light(step.from).radius == before) -- it stood still until then
			local now = r:light(step.to)
			assert(now.radius < before and now.radius < r:light((step.from + step.to) / 2).radius)
			local rest = (steps[i + 1] and steps[i + 1].from or N.overtime_at) - step.to
			assert(rest >= 15)
			before = now.radius
		end
		local last = r:light(N.overtime_at)
		assert(last.radius == 225 and last.x == r.spot.x and last.z == r.spot.z)
		assert(r:lit(Vector3.new(last.x + 224, 300, last.z), N.black_at - 1) and not r:lit(Vector3.new(last.x + 226, 0, last.z), N.black_at - 1))
		assert(not r:lit(Vector3.new(last.x, 0, last.z), N.black_at) and r:light(N.black_at).radius == 0)
	end)
	test("last plane: told where the light will stand from 6 seconds before each step until it stands there", function()
		local r = new({ "a", "b" })
		for _, step in Rules.STEPS do
			assert(not Rules.comingAt(step.from - 6.1, r.spot, ROOM) and not Rules.comingAt(step.to, r.spot, ROOM))
			local there, moving = Rules.comingAt(step.from - 6, r.spot, ROOM)
			assert(not moving and there.radius == r:light(step.to).radius and there.x == r:light(step.to).x)
			assert(select(2, Rules.comingAt(step.from, r.spot, ROOM)))
		end
		assert(not r:outlined(N.outline_at - 1) and r:outlined(N.outline_at) and not r:overtime(N.overtime_at - 1) and r:overtime(N.overtime_at))
		assert(r:snapshot(0).step == Rules.STEPS[1].from and r:snapshot(N.overtime_at).step == N.black_at - N.overtime_at and r:snapshot(N.black_at).step == 0)
	end)
	test("last plane: 2 seconds in the dark are free, then 0.05 a second; with the last light out everybody loses 0.1", function()
		local r = new({ "a", "b" })
		local spot = r:light(N.overtime_at)
		local out = { a = { position = Vector3.new(spot.x + 500, 0, spot.z) }, b = { position = Vector3.new(spot.x, 0, spot.z) } }
		r:tick(130, out)
		assert(r:dark("a", out, 131.9) == 0 and r:dark("a", out, 132) == N.dark_damage and r:dark("b", out, 132) == 0)
		r:tick(133, { a = out.b });r:tick(134, out) -- back into the light: the 2 seconds start again
		assert(r:dark("a", out, 135) == 0)
		assert(r:dark("a", out, N.black_at) == N.black_damage and r:dark("b", out, N.black_at) == N.black_damage)
	end)
	test("last plane: each round ends somewhere else", function()
		local r, now, seen = new({ "a", "b" }), 0, {}
		for _ = 1, 2 do
			local spot = r:light(now + N.overtime_at)
			assert(not seen[spot.x]);seen[spot.x] = true
			now = round(r, now, { "b" })
		end
	end)
	test("last plane: once the desks shut, plasters hang in the light; the hurt take one, it comes back elsewhere, and none in overtime", function()
		local r = new({ "a", "b" })
		local open = function(x, z) return Vector3.new(x, 140, z) end
		local none = { a = { position = Vector3.new(0, 900, 0), flying = true } }
		assert(next(r:mend(5, none, {}, open)) == nil and #r.patches == 0 and not r:shut(5) and r:shut(N.desks_shut_at))
		for t = N.desks_shut_at, N.overtime_at - 1 do
			r:mend(t, none, {}, open)
			assert(#r.patches == N.patches)
			for _, patch in r.patches do assert(r:lit(patch.at, t)) end
		end
		local t = N.overtime_at - 1
		local at = r.patches[1].at
		local there = { a = { position = at, flying = true } }
		assert(not r:mend(t, there, { a = false }, open).a) -- (whole: it stays for somebody else)
		assert(r:mend(t, there, { a = true }, open).a and r.patches[1].back == t + N.patch_every and #r:snapshot(t).patches == N.patches - 1)
		assert(r:patch(at) ~= at)
		r:mend(N.overtime_at, none, {}, open);assert(#r.patches == 0)
	end)
	return output
end
return Spec
