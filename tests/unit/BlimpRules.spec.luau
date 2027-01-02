local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.BlimpRules)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local N = Rules.NUMBERS
local Spec = {}
function Spec.run()
	local output, test = Suite.new()
	-- A room expected to do 100 a second: each plate 1200, each gun 1800, each propeller 7500, the balloon 25000.
	local function room(ids) return Rules.new({ now = 0, random = Random.new(1), ids = ids or { "a", "b", "c" }, skill = 100 }) end
	local function offs(r)
		local found = {}
		for _, event in r:take() do
			if event.kind == "off" then found[event.part] = event end
		end
		return found
	end
	test("blimp: everything is there to be shot from the first second, and nothing comes off by itself until the time is up", function()
		local r = room()
		assert(r:damage("a", "plate1", 10, 0).dealt == 10 and r:damage("a", "gun1", 10, 0).dealt == 10 and r:damage("a", "prop1", 10, 0).dealt == 10)
		r:tick(N.endAt - 0.1, {});assert(r.phase == "FIGHT" and next(offs(r)) == nil)
		r:tick(N.endAt, {});assert(r.phase == "WON" and r:result() == nil and next(offs(r)) == nil)
		r:tick(N.endAt + N.won, {});assert(r.phase == "OVER" and r:result().reason == "blimp" and r:result().winner == nil) -- nobody brought it down: nobody wins
	end)
	test("blimp: a part takes no more than it has, falls alone, and the most damage to it gets the bonus", function()
		local r = room()
		r:damage("a", "plate1", 700, 41)
		local last = r:damage("b", "plate1", 700, 42)
		assert(last.off and last.dealt == 500 and r:points().a == 700 + N.bonus and r:points().b == 500)
		assert(offs(r).plate1.id == "a" and not r.offed.plate2 and r.health.plate2 == r.max.plate2 and r.why.b == "torn")
		assert(r:damage("b", "plate1", 10, 43).dealt == 0 and r:damage("x", "plate2", 10, 43).dealt == 0)
	end)
	test("blimp: of two who did the same to a part, the one who got there first gets the bonus", function()
		local r = room()
		r:damage("b", "gun1", 900, 41);r:damage("a", "gun1", 900, 42)
		assert(offs(r).gun1.id == "b" and r:points().b == 1050 and r:points().a == 900)
	end)
	test("blimp: the balloon is shut until the first plate is off, then counts double", function()
		local r = room()
		assert(r:damage("a", "balloon", 10, 41).dealt == 0)
		r:damage("a", "gun1", 1800, 42);assert(r:damage("a", "balloon", 10, 43).dealt == 0) -- a gun is no hole
		r:damage("a", "plate3", 1200, 44)
		local hit = r:damage("b", "balloon", 10, 45)
		assert(hit.dealt == 20 and hit.inner and not hit.off and r:points().b == 20 and r.why.b == "weak")
	end)
	test("blimp: the balloon beaten brings it down at once, and the match ends with it", function()
		local r = room()
		r:damage("a", "plate1", 1200, 50)
		local last = r:damage("b", "balloon", 99999, 120)
		assert(last.off and last.dealt == 25000 and r.phase == "BURST" and offs(r).balloon.id == "b" and r:points().b == 25000 + N.bonus)
		assert(r:snapshot(121).burstAt == 120 and r:damage("a", "gun1", 5, 121).dealt == 0)
		r:tick(120 + N.finale, {});assert(r:result().winner == "b")
	end)
	test("blimp: it sinks with the propellers; both gone, it bursts on the way down", function()
		local r = room()
		assert(r:place(100).y == 450)
		r:damage("a", "prop1", 7500, 141);assert(r:place(141).y == 395)
		r:tick(200, {});assert(r.phase == "FIGHT")
		r:damage("a", "prop2", 99999, 200);assert(r:place(200).y == 340 and r.phase == "FIGHT" and r:snapshot(200).lost == 1)
		r:tick(200 + N.fallSeconds, {});assert(r.phase == "BURST" and offs(r).balloon)
	end)
	test("blimp: a takedown pays 25, crashing alone or oneself pays nothing, nobody loses points", function()
		local r = room()
		r:down("b", "a", 10);r:down("a", nil, 11);r:down("a", "a", 12);r:down("a", "x", 13)
		assert(r:points().a == N.takedown and r:points().b == 0)
		r:tick(N.endAt + N.finale, {});r:down("b", "a", 361);assert(r:points().a == N.takedown)
	end)
	test("blimp: ties go to who got there first; only those with points are in the top three", function()
		local r = room({ "a", "b", "c", "d" })
		r:damage("c", "plate1", 50, 41);r:damage("b", "plate2", 50, 42)
		local standing, top = r:standing(), r:top(3)
		assert(standing[1] == "c" and standing[2] == "b" and #standing == 4 and #top == 2)
	end)
	test("blimp: whoever leaves is out of the standing and the bonus; whoever joins late starts at nothing", function()
		local r = room()
		r:damage("a", "plate1", 1000, 41);r:leave("a", 42)
		r:damage("b", "plate1", 250, 43)
		assert(offs(r).plate1.id == "b" and r:points().a == nil and r:paper("a") == 0 and #r:standing() == 2)
		r:enter("late", nil, 200);r:leave("nobody", 200)
		assert(r:points().late == 0 and r:damage("late", "prop1", 5, 200).dealt == 5)
	end)
	test("blimp: Paper is 240 for the middle player, 1000 at four times as much or more, 0 for no damage", function()
		local r = room({ "a", "b", "c", "d", "e", "f" })
		for id, damage in { a = 50, b = 100, c = 100, d = 400, e = 900 } do r:damage(id, "gun" .. string.byte(id) - 96, damage, 41) end
		r:down("a", "f", 42)
		assert(r:paper("b") == N.paperMiddle and r:paper("a") == 120 and r:paper("d") == 1000 and r:paper("e") == 1000 and r:paper("f") == 0)
		local s = room({ "a", "b", "c" })
		s:damage("a", "gun1", 100, 41);s:damage("b", "gun2", 100, 41);s:damage("c", "gun3", 250, 41)
		assert(s:paper("c") == 620) -- half way from 240 to 1000
	end)
	-- One gun's muzzle on each side of the blimp: left looks along -x, right along +x.
	local muzzles = {}
	for i = 1, N.guns do muzzles["gun" .. i] = { position = Vector3.new(i <= 3 and -60 or 60, 0, 0), facing = Vector3.new(i <= 3 and -1 or 1, 0, 0) } end
	local function plane(x, flying) return { position = Vector3.new(x, 0, 0), last = Vector3.new(x, 0, 0), flying = flying ~= false, health = 1 } end
	test("blimp: each gun takes the nearest flying plane in its distances and on its side; a gun that is off is quiet", function()
		local r = room()
		assert(#r:shots(10, { far = plane(800) }, muzzles) == 0) -- out of reach
		local shots = r:shots(41, { near = plane(160), far = plane(460), down = plane(130, false) }, muzzles)
		local who = {}
		for _, shot in shots do who[shot.gun] = shot.target end
		assert(who.gun4 == "near" and who.gun5 == "near" and who.gun6 == "near" and not (who.gun1 or who.gun2 or who.gun3))
		assert(#shots == 5 and #r:shots(42, { near = plane(160) }, muzzles) == 0) -- a burst is three staples; all still loading
		assert(#r:shots(42.5, { near = plane(160) }, muzzles) == 3)
		r:damage("a", "gun5", 1800, 43);assert(#r:shots(50, { near = plane(230) }, muzzles) == 2)
		r:tick(N.endAt, {});assert(#r:shots(N.endAt + 1, { near = plane(160) }, muzzles) == 0)
	end)
	test("blimp: eight planes close by lose about 4 health a second each if none of them turns away", function()
		local r, planes, lost = room(), {}, 0
		for i = 1, 8 do planes["p" .. i] = plane(i <= 4 and -180 - i or 180 + i) end -- 121 to 124 studs off the muzzles
		for step = 0, 1999 do -- all the time the guns fire
			for _, shot in r:shots(40 + step / 10, planes, muzzles) do
				if shot.hit then lost += shot.damage end
			end
		end
		local each = lost / 8 / 200
		assert(each >= 2.5 and each <= 4.5, "each a second: " .. each)
	end)
	test("blimp: its way is smooth, and nose and tail stay 100 studs from the walls", function()
		local before = Rules.course(0, 0)
		for t = 1, N.endAt do
			local at = Rules.course(t, 0)
			local ahead = Vector3.new(-math.sin(at.yaw), 0, -math.cos(at.yaw))
			assert(math.abs(at.x) + 250 * math.abs(ahead.X) <= 1300 and math.abs(at.z) + 250 * math.abs(ahead.Z) <= 1000)
			local moved = Vector3.new(at.x - before.x, 0, at.z - before.z)
			assert(moved.Magnitude < 20 and moved.Unit:Dot(ahead) > .99)
			before = at
		end
	end)
	return output
end
return Spec
