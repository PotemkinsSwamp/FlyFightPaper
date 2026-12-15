-- Aim help for phone players (Alan 2026-10-23; docs/research/TOUCH-AIM-RESEARCH-2026-10-23.md). Mouse players keep
-- the plain gun assist (combat.gun_assist_deg, a hard edge: inside it shots go to the lead marker). Touch gets a wider
-- one that fades out towards its edge, and the aim slows down a little while it passes over an enemy's lead.
-- Pure numbers, so the unit tests can check them; the game reads them in CombatEffects, FlightHUD and FlightController.
local AimHelp = {}

-- How much of a shot bends from the nose to the lead marker (0 none, 1 all the way), `angle` degrees off it at
-- `range` studs. Mouse: `touch` is nil. Touch never gets less than the mouse's (the fake-pilot test 2026-10-24 found
-- touch with no help at all past the far limit: 5% hits on the Range's long row against 31% with the mouse's).
function AimHelp.bend(combat, angle, range, touch)
	local mouse = angle <= combat.gun_assist_deg and 1 or 0
	local cone = combat.touch_gun_assist_deg
	if not touch or mouse == 1 or range > combat.touch_assist_max_range_studs or angle >= cone then return mouse end
	local inner = cone * combat.touch_assist_inner_fraction
	if angle <= inner then return 1 end
	return 1 - (angle - inner) / (cone - inner)
end

-- The share of the stick's turn that is kept (1 = full speed) with the aim `angle` degrees off an enemy's lead,
-- `inside` seconds after it came within the slowdown cone. `away`: the stick is taking the aim further off it, so past
-- the middle of the cone the pilot is choosing to leave and nothing holds them back.
function AimHelp.slowdown(combat, angle, inside, away)
	local cone = combat.touch_slowdown_cone_deg
	if angle >= cone or (away and angle > cone * 0.5) then return 1 end
	local ease = math.clamp(inside / combat.touch_slowdown_ease_in_s, 0, 1)
	return 1 - (1 - combat.touch_slowdown_scale) * ease
end

-- The phone aim guide (Alan 2026-12-14, docs/decisions/2026-12-14-phone-aim-guide-approved.md): while the thumb tries,
-- it pulls the plane's NOSE (where shots go) all the way onto a weapon's marker (the lead ring or diamond, never the
-- plane). How strong it is (0-1) with the nose `angle` degrees off the marker at `range` studs, `inside` seconds after
-- the marker came in reach: full within the reach, none past it, eased in so it never snaps.
function AimHelp.guide(combat, angle, range, inside)
	if angle >= combat.touch_guide_cone_deg or range > combat.touch_assist_max_range_studs then return 0 end
	return math.clamp(inside / combat.touch_guide_ease_in_s, 0, 1)
end

-- Which marker the guide pulls onto (1 the primary's orange ring, 2 the secondary's blue diamond), the nose `a1` and
-- `a2` degrees off them (`a2` nil: no secondary): it stays on the one it has until the other is clearly nearer.
function AimHelp.marker(combat, current, a1, a2)
	if not a2 then return 1 end
	if current == 2 then return a1 < a2 - combat.touch_guide_switch_deg and 1 or 2 end
	return a2 < a1 - combat.touch_guide_switch_deg and 2 or 1
end

-- Is the thumb trying (1) or not (0): `push` is how far the stick is pushed (0-1), `cos` how well it points at the marker
-- (1 straight at it, 0 sideways, -1 away). Only pushing away stops the guide; a thumb at rest is holding on: trying.
function AimHelp.trying(combat, push, cos)
	if push < combat.touch_guide_hold_push or cos > combat.touch_guide_away_cos then return 1 end
	return 0
end

-- This frame's pull on the nose (radians) at full strength, `gap` radians off the ring; it has a top speed.
function AimHelp.pull(combat, gap, dt)
	return math.min(gap * combat.touch_guide_pull_per_s * dt, math.rad(combat.touch_guide_pull_max_deg_s) * dt, gap)
end

return AimHelp
