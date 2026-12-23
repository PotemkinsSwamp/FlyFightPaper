-- Report.stills: do the other planes stop on this screen, one of them or all together?
local Report = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.Report)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}

function Spec.run()
	local result, test = Suite.new()
	local DT = 1 / 60
	-- a and b fly for two seconds; each stands still while its test says so
	local function fly(aStops, bStops, dt)
		local memory, a, b = {}, 0, 0
		for step = 1, 120 do
			local t = step * DT
			if not aStops(t) then a += 1 end
			if not bStops(t) then b += 1 end
			Report.stills(memory, { a = Vector3.new(a, 0, 0), b = Vector3.new(b, 0, 0) }, t, dt or DT)
		end
		return memory
	end
	local function never() return false end
	local function half(t) return t > 0.5 and t < 1 end
	test("planes that fly are never still", function()
		local m = fly(never, never)
		assert((m.count or 0) == 0 and m.one < 20 and m.all < 20)
	end)
	test("one plane that stops counts once, and not as all of them", function()
		local m = fly(half, never)
		assert(m.count == 1 and m.one > 400 and m.one < 600 and m.all < 20 and m.list == nil)
	end)
	test("all of them together", function()
		local m = fly(half, half)
		assert(m.count == 2 and m.all > 400 and #m.list == 1 and m.list[1].ms > 400 and m.list[1].ms < 600)
	end)
	test("a slow frame of our own is not theirs", function()
		assert((fly(half, half, 0.2).count or 0) == 0)
	end)
	return result
end
return Spec
