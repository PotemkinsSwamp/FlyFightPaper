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
	test("last plane: three rounds always; slow motion for a second, then nine of break", function()
		local r = new({ "a", "b" })
		assert(r.phase == "FIGHT" and r.round == 1)
		r:down("b", "a", 5);r:tick(5, {})
		assert(r.phase == "SHOWN" and r:result() == nil)
		r:tick(5.9, {});assert(r.phase == "SHOWN")
		r:tick(6, {});assert(r.phase == "BREAK")
		r:tick(14.9, {});assert(r.phase == "BREAK")
		r:tick(15, {});assert(r.phase == "FIGHT" and r.round == 2)
		local now = round(r, 15, { "b" });assert(r.phase == "FIGHT" and r.round == 3)
		round(r, now, { "b" })
		assert(r.phase == "OVER" and r:result().winner == "a")
		local kinds = {}
		for _, event in r:take() do kinds[event.kind] = (kinds[event.kind] or 0) + 1 end
		assert(kinds.fight == 3 and kinds.down == 3 and kinds.shown == 3 and kinds["break"] == 2 and kinds.over == 1 and #r:take() == 0)
	end)
	test("last plane: the last one gets 100, everybody 1 for each plane down before them, a takedown 2", function()
		local r = new({ "a", "b", "c" })
		r:down("c", "b", 1);r:tick(1, {});r:down("b", "a", 2);r:tick(2, {})
		local p = r:points()
		assert(p.c == 0 and p.b == 1 + 2 and p.a == 100 + 2 + 2)
	end)
	test("last plane: three rounds won without a takedown (333) beat second place with ten takedowns a round (90)", function()
		local r, now = new(twelve()), 0
		for _ = 1, 3 do now = round(r, now, all("p1", "p2"), function(id) return id ~= "p2" and "p2" or nil end) end
		local p = r:points()
		assert(p.p1 == 333 and p.p2 == 90 and r:result().winner == "p1")
	end)
	test("last plane: two rounds won and nothing in the other (222) beat one round with all eleven and two second places (193)", function()
		local r, now = new(twelve()), 0
		now = round(r, now, all("p2"), function() return "p2" end)
		for _ = 1, 2 do
			local order = { "p3", "p4", "p5", "p6", "p7", "p8", "p9", "p10", "p11", "p12", "p2" }
			now = round(r, now, order, function(id) return id ~= "p2" and "p2" or nil end)
		end
		assert(r:points().p2 == 193 and r:points().p1 == 222 and r:standing()[1] == "p1")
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
		r:tick(6, {});assert(r:waiting("late") and not r:waiting("b"))
		r:tick(15, {});assert(not r:waiting("late") and r:snapshot(15).left == 3 and r:points().late == 0)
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
	test("last plane: lit all over until 1:00, then shrinking evenly to 450 across at the end spot, dark from 2:30", function()
		local r = new({ "a", "b" })
		local corner = Vector3.new(1399, 0, 1099)
		local start = r:light(0)
		assert(r:lit(corner, 0) and r:lit(-corner, 59) and start.x == 0 and r:light(60).radius == start.radius)
		local half, last = r:light(90), r:light(120)
		assert(math.abs(half.radius - (start.radius + 225) / 2) < 1e-6 and half.x == last.x / 2 and half.z == last.z / 2)
		assert(last.radius == 225 and r:light(149).radius == 225)
		assert(r:lit(Vector3.new(last.x + 224, 300, last.z), 149) and not r:lit(Vector3.new(last.x + 226, 0, last.z), 149))
		assert(not r:lit(Vector3.new(last.x, 0, last.z), 150) and r:light(150).radius == 0)
	end)
	test("last plane: warned 5 seconds before, outlined from 1:00, overtime from 2:00", function()
		local r = new({ "a", "b" })
		assert(not r:warning(54) and r:warning(55) and not r:warning(60))
		local _, x, z = r:warning(55)
		assert(x == r:light(120).x and z == r:light(120).z)
		assert(not r:outlined(59) and r:outlined(60) and not r:overtime(119) and r:overtime(120))
		assert(r:snapshot(0).step == 60 and r:snapshot(100).step == 20 and r:snapshot(130).step == 20 and r:snapshot(160).step == 0)
	end)
	test("last plane: 2 seconds in the dark are free, then 0.05 a second; after 2:30 everybody loses 0.1", function()
		local r = new({ "a", "b" })
		local spot = r:light(120)
		local out = { a = { position = Vector3.new(spot.x + 500, 0, spot.z) }, b = { position = Vector3.new(spot.x, 0, spot.z) } }
		r:tick(130, out)
		assert(r:dark("a", out, 131.9) == 0 and r:dark("a", out, 132) == N.dark_damage and r:dark("b", out, 132) == 0)
		r:tick(133, { a = out.b });r:tick(134, out) -- back into the light: the 2 seconds start again
		assert(r:dark("a", out, 135) == 0)
		assert(r:dark("a", out, 150) == N.black_damage and r:dark("b", out, 150) == N.black_damage)
	end)
	test("last plane: each round ends somewhere else", function()
		local r, now, seen = new({ "a", "b" }), 0, {}
		for _ = 1, 3 do
			local spot = r:light(now + 120)
			assert(not seen[spot.x]);seen[spot.x] = true
			now = round(r, now, { "b" })
		end
	end)
	return output
end
return Spec
