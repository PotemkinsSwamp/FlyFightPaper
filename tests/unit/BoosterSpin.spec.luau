-- The Propeller Booster's motion numbers (BoosterSpin): full speed while boosting, a wind-down that ends on the resting
-- pose, one backward twirl on a top-up, and the band by tank thirds; the Balloon's sizes, puff and air jet; the Propeller's wind streaks; the Bottles' soda level and their gush.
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
	test("a gush is 44 balls a cap inside an 18 degree cone, born across the burst, about half of them foam", function()
		local G, balls = Spin.GUSH, Spin.gushBalls(1)
		local foam = 0
		assert(#balls == 44)
		for i, ball in balls do
			assert(ball.born >= 0 and ball.born <= G.burst, "born at " .. ball.born)
			assert(math.abs(ball.way.Magnitude - 1) < 1e-4 and ball.way.Z >= math.cos(math.rad(G.cone)) - 1e-6, "ball " .. i .. " leaves the cone")
			assert(ball.life >= G.life[1] and ball.life <= G.life[2])
			foam += ball.foam and 1 or 0
		end
		assert(foam >= 11 and foam <= 29, foam .. " foam balls")
		local again = Spin.gushBalls(1)
		assert(again[7].born == balls[7].born and again[7].way == balls[7].way) -- the same gush on every screen
	end)
	test("the gush is a bottle length out in a tenth of a second, never past two, and gone in half a second", function()
		local BOTTLE, balls = 2.44, Spin.gushBalls(2)
		local function furthest(t)
			local far = 0
			for _, ball in balls do
				local out, fell, wide, long = Spin.gushBall(ball, t)
				if out then
					far = math.max(far, out)
					assert(wide > 0 and wide <= Spin.GUSH.big + 1e-6 and long >= wide and fell < 0.2, "at " .. t .. ": " .. wide .. ", " .. long .. ", " .. fell)
				end
			end
			return far
		end
		assert(furthest(0.1) > 0.8 * BOTTLE, "only " .. furthest(0.1) .. " studs out at 0.1 s")
		for t = 0, 0.6, 1 / 120 do assert(furthest(t) < 2 * BOTTLE, furthest(t) .. " studs out at " .. t) end
		assert(furthest(Spin.GUSH_OVER) == 0 and Spin.GUSH_OVER <= 0.5)
		local out, _, wide, long = Spin.gushBall({ born = 0, life = 0.2, speed = 36 }, 0)
		assert(out == 0 and wide == Spin.GUSH.small and math.abs(long / wide - Spin.GUSH.stretch) < 1e-6) -- a jet at the cap
	end)
	test("a gush starts when a boost starts with soda in the tank, plays out, and comes again on the next boost", function()
		local state = Spin.new()
		assert(Spin.gush(state, DT, true, 1) == nil) -- first seen mid-boost: nothing
		assert(Spin.gush(state, DT, false, 1) == nil)
		assert(Spin.gush(state, DT, true, 0) == nil) -- an empty tank: nothing
		assert(Spin.gush(state, DT, false, 0.5) == nil)
		assert(Spin.gush(state, DT, true, 0.5) == 0)
		local frames = 0
		while Spin.gush(state, DT, frames < 5, 0.5) do frames += 1; assert(frames < 60) end -- let go after five frames: it plays out
		assert(math.abs(frames * DT - Spin.GUSH_OVER) < 0.03, "ran " .. frames * DT .. " s")
		assert(Spin.gush(state, DT, true, 0.4) == 0) -- the next boost
		assert(Spin.gush(state, DT, true, 0.4) > 0 and Spin.gush(state, DT, false, 0.4) > 0)
		assert(Spin.gush(state, DT, true, 0.4) == 0) -- let go and pressed again mid-gush: it starts over
	end)
	return result
end
return Spec
