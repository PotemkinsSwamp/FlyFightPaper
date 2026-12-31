local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.BlimpRules)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local N = Rules.NUMBERS
local Spec = {}
function Spec.run()
	local output, test = Suite.new()
	-- A room expected to do 100 a second: each plate 1250, each gun 1200.
	local function room(ids) return Rules.new({ now = 0, random = Random.new(1), ids = ids or { "a", "b", "c" }, skill = 100 }) end
	local function offs(r)
		local found = {}
		for _, event in r:take() do
			if event.kind == "off" then found[event.part] = event end
		end
		return found
	end
	test("blimp: the phases come at the plan's times and it is over at 6:00", function()
		local r = room()
		for _, at in { { 0, "ENTER" }, { 39.9, "ENTER" }, { 40, "ARMOR" }, { 140, "MOTOR" }, { 240, "BALLOON" }, { 340, "BURST" } } do
			r:tick(at[1], {});assert(r.phase == at[2] and r:result() == nil, at[2])
		end
		r:tick(360, {});assert(r.phase == "OVER" and r:result().reason == "burst" and r:result().winner == nil)
	end)
	test("blimp: nothing is hurt before it comes; a plate takes no more than it has and the most damage to it gets the bonus", function()
		local r = room()
		assert(r:damage("a", "plate1", 10, 39).dealt == 0 and r.max.plate1 == 1250 and r.max.gun1 == 1200)
		r:damage("a", "plate1", 700, 41)
		local last = r:damage("b", "plate1", 700, 42)
		assert(last.off and last.dealt == 550 and r:points().a == 700 + N.bonus and r:points().b == 550)
		assert(offs(r).plate1.id == "a" and r:damage("b", "plate1", 10, 43).dealt == 0 and r:damage("x", "plate2", 10, 43).dealt == 0)
	end)
	test("blimp: of two who did the same to a part, the one who got there first gets the bonus", function()
		local r = room()
		r:damage("b", "gun1", 600, 41);r:damage("a", "gun1", 600, 42)
		assert(offs(r).gun1.id == "b" and r:points().b == 750 and r:points().a == 600)
	end)
	test("blimp: the balloon is shut until the first plate is off, then counts double", function()
		local r = room()
		assert(r:damage("a", "balloon", 10, 41).dealt == 0)
		r:damage("a", "gun1", 1200, 42);assert(r:damage("a", "balloon", 10, 43).dealt == 0) -- a gun is no hole
		r:damage("a", "plate3", 1250, 44)
		local hit = r:damage("b", "balloon", 10, 45)
		assert(hit.dealt == 20 and hit.inner and not hit.off and r:points().b == 20)
	end)
	test("blimp: propellers and balloon hold 100 s of the measured rate, never under a quarter of the expected one", function()
		local r = room()
		assert(r:damage("a", "prop1", 10, 100).dealt == 0)
		for i = 1, 4 do r:damage("a", "plate" .. i, 1250, 100) end -- 5000 in 100 s: 50 a second
		r:tick(140, {});assert(r.max.prop1 == 2500 and r.max.prop2 == 2500)
		r:tick(240, {});assert(r.max.balloon == 10000)
		local idle = room()
		idle:tick(240, {});assert(idle.max.prop1 == 1250 and idle.max.balloon == 5000)
	end)
	test("blimp: it sinks with the propellers' health, to 340 and no lower, and nothing ends early", function()
		local r = room()
		assert(r:place(100).y == 450)
		r:damage("a", "prop1", 1250, 141);assert(r:place(141).y == 395 and r.phase == "MOTOR")
		r:damage("a", "prop2", 9999, 142);assert(r:place(142).y == 340 and r.phase == "MOTOR" and r:snapshot(142).lost == 1)
	end)
	test("blimp: at 4:00 plates and guns fall off with no bonus, and the balloon is open", function()
		local r = room()
		r:damage("a", "plate1", 10, 41);r:take()
		r:tick(240, {})
		local fell = offs(r)
		assert(fell.plate1.fell and fell.plate8 and fell.gun6 and r:points().a == 10)
		assert(r:damage("a", "plate1", 10, 241).dealt == 0 and r:damage("a", "balloon", 10, 241).dealt == 20)
	end)
	test("blimp: a balloon beaten early pays its bonus once and still gives points", function()
		local r = room()
		assert(r:damage("a", "balloon", 2500, 250).off and r:points().a == 5000 + N.bonus)
		assert(r:damage("b", "balloon", 100, 251).dealt == 200 and r.phase == "BALLOON")
		r:tick(340, {});assert(r:points().a == 5150 and r:damage("b", "balloon", 100, 341).dealt == 0)
	end)
	test("blimp: a balloon that lasts bursts at 5:40 and pays whoever did the most to it; the double can win late", function()
		local r = room()
		r:damage("a", "plate1", 300, 41)
		r:damage("b", "balloon", 200, 300)
		r:tick(360, {})
		assert(offs(r).balloon.id == "b" and r:points().b == 400 + N.bonus and r:result().winner == "b")
	end)
	test("blimp: a takedown pays 25, crashing alone or oneself pays nothing, nobody loses points", function()
		local r = room()
		r:down("b", "a", 10);r:down("a", nil, 11);r:down("a", "a", 12);r:down("a", "x", 13)
		assert(r:points().a == N.takedown and r:points().b == 0)
		r:down("b", "a", 361);assert(r:points().a == N.takedown)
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
		assert(#r:shots(10, { near = plane(160) }, muzzles) == 0) -- not here yet
		local shots = r:shots(41, { near = plane(160), far = plane(460), down = plane(130, false) }, muzzles)
		local who = {}
		for _, shot in shots do who[shot.gun] = shot.target end
		assert(who.gun4 == "near" and who.gun5 == "near" and who.gun6 == "far" and not (who.gun1 or who.gun2 or who.gun3))
		assert(#shots == 5 and #r:shots(42, { near = plane(160) }, muzzles) == 0) -- a burst is three staples; all still loading
		assert(#r:shots(42.5, { near = plane(160) }, muzzles) == 3)
		r:damage("a", "gun5", 1200, 43);assert(#r:shots(50, { near = plane(230) }, muzzles) == 0)
		assert(#r:shots(241, { near = plane(160) }, muzzles) == 0)
	end)
	test("blimp: eight planes close by lose about 1 health a second each", function()
		local r, planes, lost = room(), {}, 0
		for i = 1, 8 do planes["p" .. i] = plane(i <= 4 and -180 - i or 180 + i) end -- 121 to 124 studs off the muzzles
		for step = 0, 1999 do -- all the time the guns fire
			for _, shot in r:shots(40 + step / 10, planes, muzzles) do
				if shot.hit then lost += shot.damage end
			end
		end
		local each = lost / 8 / 200
		assert(each >= .6 and each <= 1.5, "each a second: " .. each)
	end)
	test("blimp: its way is smooth, and nose and tail stay 100 studs from the walls", function()
		local before = Rules.course(0, 0)
		for t = 1, N.overAt do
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
