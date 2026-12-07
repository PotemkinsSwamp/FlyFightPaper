-- How the Propeller Booster moves (Alan 2026-12-06, docs/decisions/2026-12-06-boosters-become-balloon-propeller-bottle-
-- rockets.md): it spins while the plane boosts, winds down to its resting pose, twirls once backward when the tank is
-- topped up, and its rubber band shows how full the tank is. Pure numbers; BoosterMotion draws them.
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

return Spin
