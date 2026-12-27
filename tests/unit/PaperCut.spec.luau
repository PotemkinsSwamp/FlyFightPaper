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
	test("a crumpled piece keeps its painted creases when it tears", function()
		local whole = sheet(0, 0, 10, 10)
		for _, t in whole do t.shade = 0.8 end
		local stays, off, rim = Cut.tear(whole, Cut.bite(5, 5, 2, Random.new(4)))
		for _, t in stays do assert(t.shade == 0.8) end
		for _, t in off do assert(t.shade == 0.8) end
		for _, t in rim do assert(t.shade == nil, "the white edge is plain") end
	end)
	test("a wall seen edge-on tears like the rest and gets no white rim", function()
		assert(Cut.steep(Vector3.zero, Vector3.yAxis, Vector3.zAxis, Vector3.yAxis) and not Cut.steep(Vector3.zero, Vector3.xAxis, Vector3.zAxis, Vector3.yAxis), "which is a wall")
		local flat, wall = sheet(0, 0, 10, 10), sheet(0, 0, 10, 10)
		for _, t in wall do t.steep = true end
		local bite = Cut.bite(5, 5, 2, Random.new(4))
		local stays, off, rim = Cut.tear(flat, bite)
		local wallStays, wallOff, wallRim = Cut.tear(wall, bite)
		assert(#rim > 0 and #wallRim == 0 and #wallStays == #stays and #wallOff == #off and near(Cut.area(wallStays), Cut.area(stays)), #wallStays .. " " .. #wallRim)
		local again = Cut.tear(wallStays, Cut.bite(3, 5, 2, Random.new(5)))
		assert(Cut.area(again) < Cut.area(wallStays), "a torn wall tears again")
	end)
	test("bites that would cut a wing off get smaller until it hangs on; others keep their size", function()
		local cubes = Cut.cubes(0.1)
		for _, t in sheet(-5, 0, 5, 2) do Cut.fill(cubes, t[1].p, t[2].p, t[3].p) end -- (a strip, 2 deep)
		local front, back, tip = Cut.bite(2, 0, 1.3, Random.new(1)), Cut.bite(2, 2, 1.3, Random.new(2)), Cut.bite(-5, 1, 0.6, Random.new(3))
		local size = tip.radius
		Cut.hold(cubes, { front, back, tip })
		assert(front.radius < 1.2 and back.radius < 1.2 and front.radius > 0.6 and tip.radius == size, front.radius .. " " .. back.radius)
		local stays = sheet(-5, 0, 5, 2)
		for _, bite in { front, back, tip } do stays = Cut.tear(stays, bite) end
		local kept = Cut.tidy(stays, {})
		assert(near(Cut.area(kept), Cut.area(stays)), "nothing came loose")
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
