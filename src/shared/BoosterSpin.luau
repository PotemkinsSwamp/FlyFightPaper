-- How the rebuilt boosters move (Alan 2026-12-06, docs/decisions/2026-12-06-boosters-become-balloon-propeller-bottle-
-- rockets.md). The Propeller spins while the plane boosts, winds down to its resting pose, twirls once backward when the
-- tank is topped up, and its rubber band shows how full the tank is; the Balloon is further down. Pure numbers;
-- BoosterMotion draws them.
local Spin = {}
Spin.TURNS_PER_SECOND = 5 -- while boosting (faster strobes at 60 frames a second)
Spin.WIND_DOWN = 1.2 -- seconds from full speed down to the settling turn
Spin.TWIRL = 0.3 -- seconds for the one backward turn a top-up gives
local FULL = Spin.TURNS_PER_SECOND * 2 * math.pi
local SETTLE = 2 * math.pi -- the last slow turn, one a second, until the blades reach their resting pose
local HALF = math.pi -- two blades: every half turn looks like the resting pose

function Spin.new() return { angle = 0, rate = 0 } end

-- One frame on: the propeller's turn from its resting pose, radians (0 = at rest). `boost`: seconds left in the tank.
function Spin.step(state, dt, boosting, boost)
	local rose = state.boost ~= nil and boost > state.boost + 0.01
	state.boost = boost
	if boosting then
		state.rate += (FULL - state.rate) * (1 - math.exp(-12 * dt))
		state.angle = (state.angle + state.rate * dt) % (2 * math.pi)
		state.twirl = nil
	elseif state.rate > 0 then
		local before = state.angle
		state.rate = math.max(SETTLE, state.rate - FULL / Spin.WIND_DOWN * dt)
		state.angle = (state.angle + state.rate * dt) % (2 * math.pi)
		if state.rate == SETTLE and math.floor(state.angle / HALF) ~= math.floor(before / HALF) then state.angle, state.rate = 0, 0 end
	elseif state.twirl then
		state.twirl += dt
		local t = math.min(1, state.twirl / Spin.TWIRL)
		state.angle = -2 * math.pi * t * t * (3 - 2 * t)
		if t >= 1 then state.angle, state.twirl = 0, nil end
	elseif rose then
		state.twirl = 0
	end
	return state.angle
end

-- Which rubber band shows: tight above two thirds of the tank, medium down to a third, slack below.
function Spin.band(boost, max)
	local share = max > 0 and boost / max or 1
	return share > 2 / 3 and "tight" or share >= 1 / 3 and "medium" or "slack"
end

-- The Balloon Booster (same decision note): its balloon thins faster than it shortens as the tank empties, the limp
-- balloon takes over near empty, and a top-up puffs it up to its new size, bulging on the way.
Spin.LIMP = 0.15 -- the tank's share at and below which the limp balloon shows
Spin.PUFF = 0.25 -- seconds a top-up's puff lasts
Spin.BULGE = 0.1 -- how far past its size the balloon swells mid-puff

-- The balloon at `share` of its tank: how long and how fat it is against full, and whether the limp one shows instead
-- (the sizes then stay at the last full balloon's: its knot and clip stay where they rode up to).
function Spin.balloon(share)
	local air = math.clamp(share, Spin.LIMP, 1)
	return air ^ (1 / 6), air ^ (5 / 12), share <= Spin.LIMP
end

-- One frame on: the share of the tank the balloon shows, and its bulge (1 = none). `share`: the tank's real share.
function Spin.air(state, dt, share)
	if state.share and share > state.share + 0.01 then state.from, state.puff = state.share, 0 end
	state.share = share
	if not state.puff then return share, 1 end
	state.puff += dt
	local t = state.puff / Spin.PUFF
	if t >= 1 then state.puff = nil; return share, 1 end
	return state.from + (share - state.from) * t, 1 + Spin.BULGE * math.sin(math.pi * t)
end

-- The Twin Bottle Rockets (same decision note): the soda in each see-through bottle stands as high as the tank is full,
-- and a top-up sloshes it a tenth of the full height over its new level for the puff's quarter second (never past full).
Spin.DRY = 0.02 -- at and below this level no soda shows

-- The soda's level (0 empty to 1 full) and how wide it is against full, from the tank's real share and Spin.air's
-- bulge. Squashed toward the bottle's bottom the soda sits lower in the round bottle, so it narrows to stay inside the
-- plastic. `soda`: { bottom = its lowest point under the bottle's middle line, radius = the full soda's, inside = the
-- plastic's }.
function Spin.soda(soda, share, bulge)
	local level = math.clamp(share + (bulge - 1), 0, 1)
	return level, math.min(1, math.sqrt(math.max(0, soda.inside ^ 2 - (soda.bottom * (1 - level)) ^ 2)) / soda.radius)
end

-- The Twin Bottle Rockets' gush (Alan 2026-12-07: "a gush in a cone like there's pressure", not a dribble and not a
-- trail): when a boost starts, each cap sprays balls of soda and foam at a steady rate, then the pressure cuts off.
-- Sizes are studs on the Classic Fold (GUSH.body: its factor); BoosterMotion scales them to the plane.
Spin.GUSH = {
	body = 1.1,
	balls = 44, -- a bottle
	foam = 0.45, -- the share that is white foam, more of it toward the cone's edge
	burst = 0.28, -- seconds the pressure lasts
	speed = 36, -- studs a second out of the cap
	drag = 8, -- the air stops them fast: one bottle length out after a tenth of a second, never past two
	cone = 18, -- degrees off straight back, at most
	small = 0.24, big = 0.36, -- a ball's width at the cap and at its widest
	life = { 0.12, 0.22 }, -- seconds a ball lasts: it swells, then shrinks to nothing
	fall = 6, -- studs a second squared: pressure shapes it, not gravity
	stretch = 3.5, stretchFor = 0.12, -- at the cap a ball is this much longer than wide, so they run together into a jet
}
Spin.GUSH_OVER = Spin.GUSH.burst + Spin.GUSH.life[2] -- seconds after which nothing of a gush is left

-- One cap's balls, the same on every screen for a seed: { born, way (unit: z straight back, x and y across), speed,
-- life, foam }.
function Spin.gushBalls(seed)
	local G, rng, balls = Spin.GUSH, Random.new(seed), {}
	for i = 1, G.balls do
		local edge = math.sqrt(rng:NextNumber())
		local tilt, turn = math.rad(G.cone) * edge, rng:NextNumber(0, 2 * math.pi)
		balls[i] = {
			born = G.burst * (i - 1 + rng:NextNumber()) / G.balls,
			way = Vector3.new(math.sin(tilt) * math.cos(turn), math.sin(tilt) * math.sin(turn), math.cos(tilt)),
			speed = G.speed * rng:NextNumber(0.85, 1.1),
			life = rng:NextNumber(G.life[1], G.life[2]),
			foam = rng:NextNumber() < G.foam * (0.5 + edge),
		}
	end
	return balls
end

-- A ball `t` seconds into its gush: how far out along its way, how far it has fallen, its width and its length.
-- Nothing before it is born or after it is gone.
function Spin.gushBall(ball, t)
	local G, age = Spin.GUSH, t - ball.born
	if age < 0 or age >= ball.life then return nil end
	local part = age / ball.life
	local wide = (G.small + (G.big - G.small) * math.min(1, part / 0.5)) * (1 - math.max(0, (part - 0.5) / 0.5) ^ 2)
	return ball.speed / G.drag * (1 - math.exp(-G.drag * age)), 0.5 * G.fall * age * age, wide,
		wide * (1 + (G.stretch - 1) * math.max(0, 1 - age / G.stretchFor))
end

-- One frame on: seconds into the plane's gush, or nil when none is showing. A gush starts the frame a boost starts
-- with soda in the tank (not on a plane first seen mid-boost) and plays out even if the boost is let go.
function Spin.gush(state, dt, boosting, share)
	local started = boosting and state.boosted == false and share > 0
	state.boosted = boosting
	if started then state.gush = 0
	elseif state.gush then
		state.gush += dt
		if state.gush >= Spin.GUSH_OVER then state.gush = nil end
	end
	return state.gush
end

return Spin
