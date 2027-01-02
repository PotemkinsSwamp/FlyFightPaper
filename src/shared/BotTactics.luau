-- Bot tactics (Alan 2026-11-08): each build's trick, where a bot brakes or holds off, and when it leaves its target
-- for a damaged one. Pure rules; BotService flies them. Skill numbers: config/gameplay.json bots.profiles
-- (trick_reliability, trick_error, switch_judgment; see bots.tricks_comment).
local Tactics = {}

Tactics.BRAKE_STUDS = 80 -- where a perfect pilot starts braking behind its target
Tactics.REAPPROACH_STUDS = 450 -- once the target is this far off, the next approach rolls its trick afresh
Tactics.DAMAGED = 0.5 -- health share at which a plane is worth stealing
Tactics.DART_BLAST = 1.5 -- seconds a Popper dart fires before it boosts out
Tactics.SPIT_WANT = 2 -- spitballs stuck on the target before the other gun takes over
Tactics.SPIT_SECONDS = 3 -- after this long trying for spitballs, both guns fire
Tactics.STEAL_STUDS = 500 -- a damaged plane further off than this isn't worth leaving your target for

-- The trick comes from the build's guns: a Popper darts in and out, a Spitball goes first; anything else (the Crayon
-- Tank too: its stand-off made it easy prey, Alan 2026-11-08) turn-fights with the brake.
function Tactics.trick(weaponIds)
	local has = {}
	for _, id in ipairs(weaponIds) do
		if id then has[id] = true end
	end
	return has.popper and "dart" or has.spitball and "spitball" or "turnfight"
end

-- One approach on a target. roll(a, b) gives a number between a and b. Returns where this approach brakes (0: the
-- pilot fumbles the trick this time). A sloppy pilot mostly brakes too early, sometimes late.
function Tactics.approach(profile, roll)
	if roll(0, 1) >= profile.trick_reliability then return 0 end
	local spread = Tactics.BRAKE_STUDS * profile.trick_error
	return Tactics.BRAKE_STUDS + roll(-0.3 * spread, spread)
end

-- How much health a plane seems to have left (0 to 1): what anybody can see of it, never the number (Alan 2027-01-01: "they know exactly how
-- much health you have"). CombatEffects: whole above half, scraps flying off it below, more of them and smoke under a quarter.
function Tactics.looks(share)
	return share < .25 and .125 or share < .5 and .375 or 1
end

-- About how much health a plane that looks like this has left: what its kind of body usually has (slim, standard, heavy), by how damaged it looks. off: how wrong this pilot is.
Tactics.USUAL = { slim = 92, standard = 140, heavy = 210 }
function Tactics.guess(archetype, look, off)
	return (Tactics.USUAL[archetype] or Tactics.USUAL.standard) * look * (1 + off)
end

-- Leave the current target (health share, nil = none in sight) for a damaged one in view? Judged well (smart): finish
-- the plane you're about to fold, and never hop from one damaged plane to another (Alan: fewer points over time).
-- Judged badly: go for whichever looks weaker.
function Tactics.shouldSteal(current, candidate, smart)
	if candidate > Tactics.DAMAGED then return false end
	if current == nil then return true end
	if smart then return current > Tactics.DAMAGED end
	return candidate < current
end

-- A player's plane on a course to hit this bot: how many seconds before they touch does it swerve (0: it holds its line)?
-- The plane with less health folds in a ram, so it decides by that (Alan 2026-12-25): the weaker one always breaks off,
-- early; about even, its character decides (`nerve`, the chance to hold); the stronger one mostly holds. roll: 0 to 1,
-- one an approach. bots: config bots.
function Tactics.breakOff(bots, profile, nerve, mine, theirs, roll)
	if mine < theirs * (1 - bots.ram_even_share) then return bots.break_off_seconds end
	local hold = theirs < mine * (1 - bots.ram_even_share) and (1 + nerve) / 2 or nerve
	return roll < hold and 0 or profile.dodge_ahead_seconds
end

-- Shot at: what a bot does about it (Alan 2026-12-12: good bots fight back; "run only when losing"). healthShare =
-- its health left (0-1); runs and fights = this attacker's rolls (town_dive_chance, fight_back). "run": a street run
-- away, only when hurt; "fight": turn on the attacker; "dodge": a dodge, then back to what it was doing.
function Tactics.onShot(healthShare, runBelow, runs, fights)
	if runs and healthShare < runBelow then return "run" end
	return fights and "fight" or "dodge"
end

return Tactics
