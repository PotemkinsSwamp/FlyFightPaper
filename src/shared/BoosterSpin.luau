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

return Spin
