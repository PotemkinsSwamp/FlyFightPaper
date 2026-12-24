local Cut = require(game.ReplicatedStorage.FlyFightPaper.Shared.PaperCut)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}

local function corner(a, b)
	return { p = Vector3.new(a, 0, b), uv = Vector2.new(a / 10, b / 10), n = Vector3.yAxis, a = a, b = b }
end
local function sheet(a1, b1, a2, b2) -- a square of paper, turned both ways round
	local p, q, r, s = corner(a1, b1), corner(a2, b1), corner(a2, b2), corner(a1, b2)
	return { { p, q, r }, { r, s, p } }
end
local function near(x, y) return math.abs(x - y) < 1e-3 end

function Spec.run()
	local result, test = Suite.new()
	test("a bite takes paper out and nothing gets lost", function()
		local whole = sheet(0, 0, 10, 10)
		for seed = 1, 20 do
			local stays, off, rim = Cut.tear(whole, Cut.bite(5, 5, 2, Random.new(seed)))
			assert(near(Cut.area(stays) + Cut.area(off), 100), "what stays and what goes make the sheet")
			assert(Cut.area(off) > 6 and Cut.area(off) < 18, "about the size asked for: " .. Cut.area(off))
			assert(Cut.area(rim) > 0.5 and Cut.area(rim) < Cut.area(off) / 1.8, "a white rim, and a hole in it")
		end
	end)
	test("a bite at an edge only takes what is there, and one beside the paper takes nothing", function()
		local whole = sheet(0, 0, 10, 10)
		local stays, off = Cut.tear(whole, Cut.bite(0, 5, 2, Random.new(3)))
		assert(near(Cut.area(stays) + Cut.area(off), 100) and Cut.area(off) > 2 and Cut.area(off) < 9)
		stays, off = Cut.tear(whole, Cut.bite(-9, 5, 2, Random.new(3)))
		assert(#stays == 2 and #off == 0)
	end)
	test("a sliver torn loose goes with the bite, a whole piece stays", function()
		local whole = sheet(0, 0, 10, 2)
		local stays, _, rim = Cut.tear(whole, Cut.bite(8.4, 1, 1.5, Random.new(4))) -- (right through a strip: its end hangs on to nothing)
		local kept, edge = Cut.tidy(stays, rim)
		for _, t in kept do for _, c in t do assert(c.a < 8.5, "the loose end is gone") end end
		assert(Cut.area(kept) > 12 and Cut.area(edge) > 0 and Cut.area(edge) <= Cut.area(rim))
		assert(#(Cut.tidy(whole, {})) == 2)
	end)
	test("the skin's picture stays where it was", function()
		local stays, off, rim = Cut.tear(sheet(0, 0, 10, 10), Cut.bite(4, 6, 2, Random.new(5)))
		for _, list in { stays, off, rim } do for _, t in list do for _, c in t do
			assert(near(c.uv.X, c.a / 10) and near(c.uv.Y, c.b / 10) and near(c.p.X, c.a) and near(c.p.Z, c.b))
		end end end
	end)
	test("where the paper starts and ends", function()
		local low, high = Cut.reach(sheet(1, 2, 5, 9), 3)
		assert(near(low, 2) and near(high, 9) and Cut.reach(sheet(1, 2, 5, 9), 6) == nil)
		low, high = Cut.reach(sheet(1, 2, 5, 9), 3, true)
		assert(near(low, 1) and near(high, 5))
	end)
	test("one bite for every tenth of health, nine at most", function()
		assert(Cut.count(1) == 0 and Cut.count(0.95) == 0 and Cut.count(0.9) == 1 and Cut.count(0.5) == 5 and Cut.count(0.01) == 9 and Cut.count(0) == 9)
	end)
	test("the same life tears the same on every screen, another life another way", function()
		local spots = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13 }
		local function say(seed) return table.concat(Cut.order(spots, seed), ",") end
		assert(say(7) == say(7) and say(7) ~= say(8) and spots[1] == 1)
	end)
	return result
end
return Spec
