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

-- The Propeller's wind streaks (Alan 2026-12-07): once the propeller is up to speed a short white streak trails each
-- blade tip round the blades' circle, its tail curling back behind the propeller; they fade with the wind-down. Sizes
-- are studs on the Classic Fold (STREAKS.body: its factor); BoosterMotion scales them to the plane.
Spin.STREAKS = {
	body = 1.1,
	arc = 70, -- degrees of the blades' circle a streak covers behind its tip
	big = 0.07, small = 0.02, -- studs thick at the tip and at its tail
	solid = 0.45, -- how solid the white is at the tip; nothing at the tail
	curl = 0.25, -- studs the tail sits behind the propeller
	pieces = 10, -- plain stretched balls a streak, overlapping into one tapering line
	overlap = 2.6, -- each is this many times its share of the arc long
	from = 0.72, -- they fade in above this share of full speed: there 0.1 s after a boost starts, gone 0.34 s after it stops
	at = 0.97, -- of the blade tips' radius
}

-- How strongly the streaks show, 0 (none) to 1, at the propeller's turning rate. None on the last slow turn or a twirl.
function Spin.streaks(state)
	return math.clamp((state.rate / FULL - Spin.STREAKS.from) / (1 - Spin.STREAKS.from), 0, 1)
end

-- Piece `i` of a streak (1 at the tip): how far round behind the tip (radians), how far behind the propeller, how
-- thick, and how solid at full strength.
function Spin.streakPiece(i)
	local S = Spin.STREAKS
	local along = (i - 0.5) / S.pieces
	return math.rad(S.arc) * along, S.curl * along, S.big + (S.small - S.big) * along, S.solid * (1 - along)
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

-- The Balloon's air jet (Alan 2026-12-07): while it boosts, a thin straight jet of pale air streams out of the
-- balloon's neck, flickering, and gets shorter and thinner as the balloon shrinks; the limp balloon keeps its smallest
-- jet until the tank is empty (his rule the same day: an effect lasts as long as the boost works). It is a
-- stream of puffs that ride with the plane. Sizes are studs on the Classic Fold at a full balloon (JET.body: its factor).
Spin.JET = {
	body = 1.1,
	length = 2.2, -- studs it reaches behind the neck (the balloon is 2.25 long)
	small = 0.2, big = 0.5, -- a puff's width at the neck and at the far end
	solid = 0.5, -- how solid the white is at the neck; nothing at the far end
	rate = 60, life = 0.16, -- puffs a second, and seconds each lasts (about ten showing at once)
	stretch = 2.5, -- at the neck a puff is this much longer than wide, so they run together
	wobble = 0.12, -- each reaches this much further or less: the flicker
	cone = 2, -- degrees off straight back, at most
	patterns = 64, -- different puffs before they come round again
}

-- The puffs' patterns, the same on every screen: { reach (1 = the jet's length), way (unit: z straight back) }.
function Spin.jetPatterns()
	local J, rng, patterns = Spin.JET, Random.new(7), {}
	for i = 1, J.patterns do
		local tilt, turn = math.rad(J.cone) * math.sqrt(rng:NextNumber()), rng:NextNumber(0, 2 * math.pi)
		patterns[i] = {
			reach = 1 + rng:NextNumber(-J.wobble, J.wobble),
			way = Vector3.new(math.sin(tilt) * math.cos(turn), math.sin(tilt) * math.sin(turn), math.cos(tilt)),
		}
	end
	return patterns
end

-- One frame on: the jet's live puffs, { age, n = its pattern }. `on`: the plane is boosting (limp balloon or not). Puffs
-- already out play out after it stops (gone in JET.life).
function Spin.jet(state, dt, on)
	local J, puffs = Spin.JET, state.puffs
	if not puffs then
		puffs = {}
		state.puffs, state.puffDue, state.puffN = puffs, 0, 0
	end
	for i = #puffs, 1, -1 do
		puffs[i].age += dt
		if puffs[i].age >= J.life then table.remove(puffs, i) end
	end
	if on then
		state.puffDue += dt * J.rate
		while state.puffDue >= 1 do
			state.puffDue -= 1
			state.puffN = state.puffN % J.patterns + 1
			table.insert(puffs, { age = state.puffDue / J.rate, n = state.puffN })
		end
	else
		state.puffDue = 0
	end
	return puffs
end

-- A puff `age` seconds old on a balloon `fat` as wide as full (Spin.balloon): how far out along its way, its width, its
-- length, and how solid it is.
function Spin.jetPuff(pattern, age, fat)
	local J = Spin.JET
	local part = age / J.life
	local wide = (J.small + (J.big - J.small) * part) * fat
	return J.length * fat * pattern.reach * (1 - (1 - part) ^ 2), wide, wide * (1 + (J.stretch - 1) * (1 - part)), J.solid * (1 - part)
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

-- The Twin Bottle Rockets' spray (Alan 2026-12-07: "a gush in a cone like there's pressure", and after playing it: it
-- "needs to keep going as long as the boost is held"): each cap sprays balls of soda and foam for as long as its plane
-- boosts with soda in the tank, a full-pressure burst as the boost starts, then about half as thick. Sizes are studs on
-- the Classic Fold (GUSH.body: its factor); BoosterMotion scales them to the plane.
Spin.GUSH = {
	body = 1.1,
	balls = 44, -- a bottle's own; one comes round again only after it is gone
	foam = 0.45, -- the share that is white foam, more of it toward the cone's edge
	burst = 0.28, -- seconds of full pressure as a boost starts: all 44 go out in it
	held = 0.5, -- after the burst it sprays on at this share of the burst's thickness
	speed = 36, -- studs a second out of the cap
	drag = 8, -- the air stops them fast: one bottle length out after a tenth of a second, never past two
	cone = 18, -- degrees off straight back, at most
	small = 0.24, big = 0.36, -- a ball's width at the cap and at its widest
	life = { 0.12, 0.22 }, -- seconds a ball lasts: it swells, then shrinks to nothing
	fall = 6, -- studs a second squared: pressure shapes it, not gravity
	stretch = 3.5, stretchFor = 0.12, -- at the cap a ball is this much longer than wide, so they run together into a jet
}

-- One cap's balls, the same on every screen for a seed: { way (unit: z straight back, x and y across), speed, life, foam }.
function Spin.gushBalls(seed)
	local G, rng, balls = Spin.GUSH, Random.new(seed), {}
	for i = 1, G.balls do
		local edge = math.sqrt(rng:NextNumber())
		local tilt, turn = math.rad(G.cone) * edge, rng:NextNumber(0, 2 * math.pi)
		balls[i] = {
			way = Vector3.new(math.sin(tilt) * math.cos(turn), math.sin(tilt) * math.sin(turn), math.cos(tilt)),
			speed = G.speed * rng:NextNumber(0.85, 1.1),
			life = rng:NextNumber(G.life[1], G.life[2]),
			foam = rng:NextNumber() < G.foam * (0.5 + edge),
		}
	end
	return balls
end

-- A ball `age` seconds after it left the cap: how far out along its way, how far it has fallen, its width and its
-- length. Nothing once it is gone.
function Spin.gushBall(ball, age)
	local G = Spin.GUSH
	if age >= ball.life then return nil end
	local part = age / ball.life
	local wide = (G.small + (G.big - G.small) * math.min(1, part / 0.5)) * (1 - math.max(0, (part - 0.5) / 0.5) ^ 2)
	return ball.speed / G.drag * (1 - math.exp(-G.drag * age)), 0.5 * G.fall * age * age, wide,
		wide * (1 + (G.stretch - 1) * math.max(0, 1 - age / G.stretchFor))
end

-- One frame on: the plane's spray, { [ball's number] = its age, or false while it is not out } (the same at both caps),
-- or nil when no ball is out. It sprays while `boosting` with soda in the tank: the burst for the first GUSH.burst
-- seconds of a boost (none on a plane first seen mid-boost), then the held spray. Balls already out play out when it
-- stops: the last is gone in GUSH.life[2], about a fifth of a second.
function Spin.gush(state, dt, boosting, share)
	local G, on, ages = Spin.GUSH, boosting and share > 0, state.gush
	if not on then state.gushFor, state.gushDue = 0, 0 end
	if not ages then
		if not on then return nil end
		ages = table.create(G.balls, false)
		state.gush, state.gushN, state.gushDue = ages, 0, 0
		state.gushFor = state.gushFor or G.burst
	end
	local out = false
	for n = 1, G.balls do
		local age = ages[n] and ages[n] + dt
		ages[n] = age and age < G.life[2] and age
		out = out or ages[n] ~= false
	end
	if on then
		local rate = G.balls / G.burst * (state.gushFor < G.burst and 1 or G.held)
		state.gushFor += dt
		state.gushDue += dt * rate
		while state.gushDue >= 1 do
			state.gushDue -= 1
			state.gushN = state.gushN % G.balls + 1
			ages[state.gushN], out = state.gushDue / rate, true
		end
	end
	if not out then state.gush = nil end
	return state.gush
end

return Spin
