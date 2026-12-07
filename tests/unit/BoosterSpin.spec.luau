-- The Propeller Booster's motion numbers (BoosterSpin): full speed while boosting, a wind-down that ends on the resting
-- pose, one backward twirl on a top-up, and the band by tank thirds; the Balloon's sizes, puff and air jet; the Propeller's wind streaks; the Bottles' soda level and their spray.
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
	test("the wind streaks show only at speed: there 0.15 s after a boost starts, gone 0.4 s after it stops, none on a twirl", function()
		local state = Spin.new()
		assert(Spin.streaks(state) == 0)
		for _ = 1, 9 do Spin.step(state, DT, true, 5) end
		assert(Spin.streaks(state) > 0, "none 0.15 s into a boost")
		for _ = 1, 60 do Spin.step(state, DT, true, 5) end
		assert(Spin.streaks(state) > 0.99, "not full at full speed: " .. Spin.streaks(state))
		for _ = 1, 12 do Spin.step(state, DT, false, 5) end
		assert(Spin.streaks(state) > 0 and Spin.streaks(state) < 1, "0.2 s after: " .. Spin.streaks(state))
		for _ = 1, 12 do Spin.step(state, DT, false, 5) end
		assert(Spin.streaks(state) == 0, "still showing 0.4 s after the boost stopped")
		repeat until Spin.step(state, DT, false, 5) == 0 and state.rate == 0
		Spin.step(state, DT, false, 5.5); Spin.step(state, DT, false, 5.5) -- a top-up: the backward twirl
		assert(state.twirl and Spin.streaks(state) == 0)
	end)
	test("a streak tapers from its blade tip over 70 degrees and curls a quarter stud back", function()
		local S = Spin.STREAKS
		local lastThick, lastSolid = math.huge, math.huge
		for i = 1, S.pieces do
			local behind, back, thick, solid = Spin.streakPiece(i)
			assert(behind > 0 and behind < math.rad(S.arc) and back > 0 and back < S.curl)
			assert(thick < lastThick and thick > S.small and thick < S.big and solid < lastSolid and solid > 0 and solid < S.solid)
			lastThick, lastSolid = thick, solid
		end
	end)
	test("the jet is about ten puffs at once while it blows, all gone 0.16 s after it stops", function()
		local J, state = Spin.JET, Spin.new()
		assert(#Spin.jet(state, DT, false) == 0)
		local puffs
		for _ = 1, 60 do puffs = Spin.jet(state, DT, true) end
		assert(#puffs >= 9 and #puffs <= 10, #puffs .. " puffs")
		for _, puff in puffs do assert(puff.age >= 0 and puff.age < J.life and puff.n >= 1 and puff.n <= J.patterns) end
		for _ = 1, 30 do puffs = Spin.jet(state, 1 / 30, true) end -- half the frame rate: still as many
		assert(#puffs >= 8 and #puffs <= 10, #puffs .. " puffs at 30 frames a second")
		for _ = 1, 9 do puffs = Spin.jet(state, DT, false) end
		assert(#puffs > 0, "cut off at once")
		for _ = 1, 2 do puffs = Spin.jet(state, DT, false) end
		assert(#puffs == 0, #puffs .. " puffs left")
	end)
	test("a puff reaches the jet's length within its wobble, widens and fades, and all of it shrinks with the balloon", function()
		local J, patterns = Spin.JET, Spin.jetPatterns()
		assert(#patterns == J.patterns)
		for _, pattern in patterns do
			assert(math.abs(pattern.reach - 1) <= J.wobble and pattern.way.Z >= math.cos(math.rad(J.cone)) - 1e-6)
			assert(math.abs(pattern.way.Magnitude - 1) < 1e-4)
		end
		local straight = { reach = 1, way = Vector3.zAxis }
		local out, wide, long, solid = Spin.jetPuff(straight, 0, 1)
		assert(out == 0 and wide == J.small and math.abs(long / wide - J.stretch) < 1e-6 and solid == J.solid)
		out, wide, long, solid = Spin.jetPuff(straight, J.life * 0.999, 1)
		assert(math.abs(out - J.length) < 0.01 and math.abs(wide - J.big) < 0.01 and long < wide * 1.01 and solid < 0.01)
		local _, fat = Spin.balloon(0.5)
		local half, thin = Spin.jetPuff(straight, J.life * 0.999, fat)
		assert(math.abs(half - J.length * fat) < 0.01 and math.abs(half - 1.65) < 0.05 and math.abs(thin - J.big * fat) < 0.01, half .. " studs at half a tank")
	end)
	test("a cap has 44 balls inside an 18 degree cone, about half of them foam, the same on every screen", function()
		local G, balls = Spin.GUSH, Spin.gushBalls(1)
		local foam = 0
		assert(#balls == 44)
		for i, ball in balls do
			assert(math.abs(ball.way.Magnitude - 1) < 1e-4 and ball.way.Z >= math.cos(math.rad(G.cone)) - 1e-6, "ball " .. i .. " leaves the cone")
			assert(ball.life >= G.life[1] and ball.life <= G.life[2])
			foam += ball.foam and 1 or 0
		end
		assert(foam >= 11 and foam <= 29, foam .. " foam balls")
		local again = Spin.gushBalls(1)
		assert(again[7].life == balls[7].life and again[7].way == balls[7].way)
	end)
	test("a ball is a bottle length out in a tenth of a second, never past two, and gone within its life", function()
		local BOTTLE, G = 2.44, Spin.GUSH
		for _, ball in Spin.gushBalls(2) do
			for age = 0, 0.3, 1 / 120 do
				local out, fell, wide, long = Spin.gushBall(ball, age)
				assert((out ~= nil) == (age < ball.life), "life " .. ball.life .. ", at " .. age)
				if out then assert(out < 2 * BOTTLE and wide > 0 and wide <= G.big + 1e-6 and long >= wide and fell < 0.2, age .. ": " .. out .. ", " .. wide .. ", " .. long .. ", " .. fell) end
			end
		end
		local out, _, wide, long = Spin.gushBall({ life = 0.2, speed = 36 }, 0)
		assert(out == 0 and wide == G.small and math.abs(long / wide - G.stretch) < 1e-6) -- a jet at the cap
		assert(Spin.gushBall({ life = 0.2, speed = 36 }, 0.1) > 0.8 * BOTTLE)
	end)
	test("the spray lasts as long as the boost with soda in the tank: a burst, then half as thick, gone a fifth of a second after", function()
		local G, state = Spin.GUSH, Spin.new()
		local function out(ages)
			local n = 0
			for _, age in ages or {} do if age then n += 1 end end
			return n
		end
		assert(Spin.gush(state, DT, false, 1) == nil)
		assert(Spin.gush(state, DT, true, 0) == nil and Spin.gush(state, DT, false, 0) == nil) -- an empty tank: nothing
		local most, ages = 0, nil
		for _ = 1, 15 do ages = Spin.gush(state, DT, true, 1); most = math.max(most, out(ages)) end -- the burst's quarter second
		assert(most >= 30 and most <= 36, most .. " balls a cap in the burst")
		for frame = 1, 270 do -- held 4.5 s more: never a gap
			ages = Spin.gush(state, DT, true, 1 - frame / 300)
			if frame > 30 then assert(out(ages) >= 14 and out(ages) <= 19, out(ages) .. " balls a cap, " .. frame .. " frames into the hold") end
		end
		for _, age in ages do assert(age == false or age >= 0 and age < G.life[2]) end
		for _ = 1, 30 do ages = Spin.gush(state, 1 / 30, true, 0.5) end -- half the frame rate: still as thick
		assert(out(ages) >= 13 and out(ages) <= 19, out(ages) .. " balls a cap at 30 frames a second")
		for _ = 1, 12 do ages = Spin.gush(state, DT, false, 0.5) end -- let go
		assert(out(ages) > 0, "cut off at once")
		for _ = 1, 2 do ages = Spin.gush(state, DT, false, 0.5) end
		assert(ages == nil, "balls left 0.23 s after the boost stopped")
		for _ = 1, 15 do ages = Spin.gush(state, DT, true, 0.5) end -- the next boost bursts again
		assert(out(ages) >= 30, out(ages) .. " balls in the next burst")
		for _ = 1, 60 do ages = Spin.gush(state, DT, true, 0.5) end
		local before = out(ages)
		assert(out(Spin.gush(state, DT, true, 0)) < before, "kept spraying on an empty tank") -- held past empty: it stops
		for _ = 1, 14 do ages = Spin.gush(state, DT, true, 0) end
		assert(ages == nil)
		local seen = Spin.new() -- a plane first seen mid-boost: the held spray, no burst
		most = 0
		for _ = 1, 30 do most = math.max(most, out(Spin.gush(seen, DT, true, 0.6))) end
		assert(most >= 14 and most <= 19, most .. " balls a cap on a plane first seen mid-boost")
	end)
	return result
end
return Spec
