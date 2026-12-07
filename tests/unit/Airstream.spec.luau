-- The airstream's numbers (Airstream): lines only while faster than the build, more and faster with speed, never
-- starting over the plane, only moving outward on the screen, and gone a third of a second after the speed drops or
-- the boost is let go.
local Air = require(game.ReplicatedStorage.FlyFightPaper.Shared.Airstream)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
local DT = 1 / 60

function Spec.run()
	local result, test = Suite.new()
	local L, patterns = Air.LINES, Air.patterns()
	test("no line starts where the plane and its booster are, and each start is the same every time", function()
		assert(#patterns == L.patterns)
		for i, p in patterns do
			assert(math.abs(p.x) <= L.wide and math.abs(p.y) <= L.tall, "start " .. i .. " is off the ring")
			-- the plane's box measured in Play (x within 0.34, y -0.33 to 0), and the clear box round it
			assert(math.abs(p.x) > 0.34 or p.y < -0.33 or p.y > 0, "start " .. i .. " is over the plane")
			assert(math.abs(p.x) > L.clear.x or p.y < -L.clear.down or p.y > L.clear.up, "start " .. i .. " is in the clear box")
		end
		assert(Air.patterns()[9].x == patterns[9].x)
	end)
	test("a line comes straight at the lens, so on the screen it only moves outward from its start", function()
		for _, speed in L.speed do
			local line, lastSlope = { age = 0, speed = speed }, 0
			local x0, y0, ahead0, solid0 = Air.line(patterns[5], line)
			assert(ahead0 == L.ahead and solid0 == 0)
			local most = 0
			while line.age < L.life and L.ahead - speed * line.age > L.near do
				local x, y, ahead, solid = Air.line(patterns[5], line)
				assert(x == x0 and y == y0, "it drifted across the view")
				local slope = math.sqrt(x * x + y * y) / ahead
				assert(slope > lastSlope, "it moved inward")
				assert(solid >= 0 and solid <= L.solid + 1e-9)
				lastSlope, most = slope, math.max(most, solid)
				line.age += DT
			end
			assert(math.abs(most - L.solid) < 0.05, "strongest " .. most)
			assert(lastSlope > 2 * math.sqrt(patterns[5].x ^ 2 + patterns[5].y ^ 2), "it ended only " .. lastSlope .. " out")
		end
	end)
	test("lines show only while faster than the build, more and faster the faster it goes, and are gone a third of a second after", function()
		local state = {}
		for _ = 1, 60 do assert(#Air.step(state, DT, 0) == 0 and #Air.step(state, DT, L.from) == 0) end
		local function steady(scale)
			local lines
			for _ = 1, 60 do lines = Air.step(state, DT, scale) end
			return #lines, lines[#lines].speed
		end
		local few, slow = steady(0.5)
		local many, fast = steady(1)
		local top = L.rate * math.min(L.life, (L.ahead - L.near) / L.speed[2]) -- as many as start in the time one lasts
		assert(few >= 5 and few < many and math.abs(many - top) <= 2, few .. " lines at half, " .. many .. " at the top")
		assert(slow < fast and slow >= L.speed[1] and fast == L.speed[2])
		local lines
		for _, line in Air.step(state, DT, 1) do assert(line.age >= 0 and line.age < L.life and line.n >= 1 and line.n <= L.patterns) end
		for _ = 1, 30 do lines = Air.step(state, 1 / 30, 1) end -- half the frame rate: still as many
		assert(math.abs(#lines - top) <= 4, #lines .. " lines at 30 frames a second")
		for _ = 1, 6 do lines = Air.step(state, DT, 0) end
		assert(#lines > 0, "cut off at once")
		for _ = 1, 14 do lines = Air.step(state, DT, 0) end
		assert(#lines == 0, #lines .. " lines a third of a second after the speed dropped")
	end)
	test("letting go of the boost ends the airstream at once though the plane coasts fast; a dive or a bolt blows by speed alone", function()
		local state = {}
		assert(Air.scale(state, 0, false) == 0 and Air.scale(state, 1, true) == 1 and Air.scale(state, 0.9, true) == 0.9)
		assert(Air.scale(state, 0.6, false) == 0 and Air.scale(state, 0.4, false) == 0, "blew on after the boost was let go")
		assert(Air.scale(state, 0.5, true) == 0.5, "none on a boost pressed again mid-coast")
		assert(Air.scale(state, 0.5, false) == 0 and Air.scale(state, L.from, false) == L.from) -- back at the build's speed: the coast is over
		assert(Air.scale(state, 0.5, false) == 0.5 and Air.scale(state, 0.3, false) == 0.3, "none in a dive")
	end)
	return result
end
return Spec
