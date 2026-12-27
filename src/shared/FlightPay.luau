-- Small pay for simple flying, fading out over a pilot's first ten matches (docs/plan/GOING-DOWN-PAYOUT-PLAN.md, Alan
-- 2026-12-26): time in the air, damage, Lift refills, landings, lightning bolts, and going down itself. The server counts
-- (RoundRuntime:flightEarn); amounts and limits are config/economy.json's flight_pay. Paper in whole units; XP is xp_per_paper x it.
local Economy = require(script.Parent.Parent.Generated.Economy)
local Config = Economy.flight_pay

local FlightPay = { XP = Config.xp_per_paper }

-- How much of the beginner's pay this match still gives, 1 to 0. matches: finished ones before it.
function FlightPay.share(matches)
	local n = (matches or 0) + 1
	if n <= Config.full_matches then return 1 end
	return Config.fade[n - Config.full_matches] or 0
end
-- The bonus for finishing a match: what experienced pilots now get for time in the air comes out of it.
function FlightPay.completion(share)
	return math.round(Config.experienced_completion_paper + (Economy.completion_paper - Config.experienced_completion_paper) * share)
end

-- One pilot's match. matches: as for `share`.
function FlightPay.new(matches)
	return { share = FlightPay.share(matches), units = {}, paid = {} }
end
-- `amount` more of `what` (seconds, damage, or 1 each time): the whole Paper it is now worth, usually 0.
function FlightPay.earn(pay, what, amount)
	local kind = Config.kinds[what]
	local units = (pay.units[what] or 0) + amount
	if kind.most then units = math.min(units, kind.most) end
	pay.units[what] = units
	local rate = kind.later + (kind.new - kind.later) * pay.share
	local total = math.floor(math.floor(units / (kind.per or 1) + 1e-6) * rate + 1e-6)
	local more = total - (pay.paid[what] or 0)
	pay.paid[what] = total
	return more
end

return FlightPay
