-- The Propeller Booster's motion numbers (BoosterSpin): full speed while boosting, a wind-down that ends on the resting
-- pose, one backward twirl on a top-up, and the band by tank thirds; the Balloon's sizes and puff; the Bottles' soda level.
local Spin = require(game.ReplicatedStorage.FlyFightPaper.Shared.BoosterSpin)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
local DT = 1 / 60

function Spec.run()
	local result, test = Suite.new()
	test("the propeller turns five times a second while boosting", function()
		local state, turned, last = Spin.new(), 0, 0
		for _ = 1, 60 do Spin.step(state, DT, true, 5) end -- up to speed
		last = state.angle
		for _ = 1, 60 do
			local angle = Spin.step(state, DT, true, 5)
			turned += (angle - last) % (2 * math.pi)
			last = angle
		end
		assert(math.abs(turned / (2 * math.pi) - 5) < 0.05, turned / (2 * math.pi) .. " turns in a second")
	end)
	test("it winds down in about 1.2 seconds and stops on its resting pose", function()
		local state = Spin.new()
		for _ = 1, 60 do Spin.step(state, DT, true, 5) end
		local frames = 0
		repeat frames += 1 until Spin.step(state, DT, false, 5) == 0 and state.rate == 0 or frames > 600
		assert(frames * DT > 0.9 and frames * DT < 1.5, "stopped after " .. frames * DT .. " s")
		for _ = 1, 30 do assert(Spin.step(state, DT, false, 5) == 0, "moved after stopping") end
	end)
	test("a top-up gives one backward turn in 0.3 seconds, only when the propeller is still", function()
		local state = Spin.new()
		assert(Spin.step(state, DT, false, 3) == 0)
		assert(Spin.step(state, DT, false, 3.5) == 0) -- the frame the tank rises
		local lowest, frames = 0, 0
		repeat
			local angle = Spin.step(state, DT, false, 3.5)
			lowest, frames = math.min(lowest, angle), frames + 1
		until angle == 0 or frames > 60
		assert(math.abs(frames * DT - Spin.TWIRL) < 0.03, "twirled for " .. frames * DT .. " s")
		assert(lowest < -1.9 * math.pi and lowest >= -2 * math.pi, "turned back " .. -lowest / (2 * math.pi) .. " turns")
		local busy = Spin.new()
		for _ = 1, 30 do Spin.step(busy, DT, true, 3) end
		local before = Spin.step(busy, DT, true, 3)
		assert(Spin.step(busy, DT, true, 3.5) ~= before and busy.twirl == nil, "twirled while boosting")
	end)
	test("the band is tight above two thirds of the tank, medium down to a third, slack below", function()
		assert(Spin.band(7, 7) == "tight" and Spin.band(4.7, 7) == "tight")
		assert(Spin.band(4.6, 7) == "medium" and Spin.band(7 / 3, 7) == "medium")
		assert(Spin.band(2.3, 7) == "slack" and Spin.band(0, 7) == "slack")
		assert(Spin.band(0, 0) == "tight") -- no tank: the resting look
	end)
	test("the balloon thins faster than it shortens, and the limp one takes over at 15%", function()
		local function near(share, long, fat, limp)
			local l, f, sack = Spin.balloon(share)
			assert(math.abs(l - long) < 0.006 and math.abs(f - fat) < 0.006 and sack == limp, share .. ": " .. l .. ", " .. f .. ", " .. tostring(sack))
		end
		near(1, 1, 1, false)
		near(0.5, 0.89, 0.75, false)
		near(0.25, 0.79, 0.56, false)
		near(0.16, 0.74, 0.47, false)
		near(0.15, 0.73, 0.45, true)
		near(0, 0.73, 0.45, true) -- limp: the sizes stay, so the knot and clip stay up
	end)
	test("a top-up puffs the balloon to its new size in 0.25 seconds, bulging 10% on the way", function()
		local state = Spin.new()
		local air, bulge = Spin.air(state, DT, 0.5)
		assert(air == 0.5 and bulge == 1)
		air, bulge = Spin.air(state, DT, 0.49) -- draining: no puff
		assert(air == 0.49 and bulge == 1)
		local most, frames = 1, 0
		repeat
			air, bulge = Spin.air(state, DT, 0.615)
			most, frames = math.max(most, bulge), frames + 1
			assert(air >= 0.49 and air <= 0.615, "showed " .. air)
		until bulge == 1 and air == 0.615 or frames > 60
		assert(math.abs(frames * DT - Spin.PUFF) < 0.03, "puffed for " .. frames * DT .. " s")
		assert(math.abs(most - 1.1) < 0.005, "bulged to " .. most)
	end)
	test("the bottles' soda stands as high as the tank is full and narrows to stay inside the plastic", function()
		local soda = { bottom = -0.2397, radius = 0.2397, inside = 0.2721 }
		local level, wide = Spin.soda(soda, 1, 1)
		assert(level == 1 and wide == 1)
		for _, share in { 0.75, 0.5, 0.25, 0.05, 0 } do
			level, wide = Spin.soda(soda, share, 1)
			assert(level == share and wide <= 1, share .. ": " .. level .. ", " .. wide)
			-- its widest line sits (1 - level) of its radius under the bottle's middle: still inside the plastic there
			local low, half = soda.bottom * (1 - level), soda.radius * wide
			assert(low * low + half * half <= soda.inside ^ 2 + 1e-9, share .. " comes out through the bottle")
		end
		assert(math.abs(select(2, Spin.soda(soda, 0, 1)) - 0.537) < 0.005) -- a puddle about half as wide
	end)
	test("a top-up sloshes the soda a tenth over its new level for a quarter second, never past full", function()
		local soda = { bottom = -0.2397, radius = 0.2397, inside = 0.2721 }
		local state = Spin.new()
		Spin.air(state, DT, 0.4)
		local most, last = 0, nil
		for _ = 1, 20 do
			local _, bulge = Spin.air(state, DT, 0.6)
			last = Spin.soda(soda, 0.6, bulge)
			most = math.max(most, last)
		end
		assert(math.abs(most - 0.7) < 0.005, "sloshed to " .. most)
		assert(last == 0.6, "settled at " .. last)
		assert(Spin.soda(soda, 0.98, 1.1) == 1)
	end)
	return result
end
return Spec
