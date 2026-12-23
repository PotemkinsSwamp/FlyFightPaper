-- Aim help for phone players (Alan 2026-10-23; docs/research/TOUCH-AIM-RESEARCH-2026-10-23.md). Mouse players keep
-- the plain gun assist (combat.gun_assist_deg, a hard edge: inside it shots go to the lead marker). Touch gets a wider
-- one that fades out towards its edge, and the aim slows down a little while it passes over an enemy's lead.
-- Pure numbers, so the unit tests can check them; the game reads them in CombatEffects, FlightHUD and FlightController.
local AimHelp = {}

-- How near the lead marker the nose must be for the plain gun assist, in degrees.
function AimHelp.degrees(combat, weapon)
	return weapon and weapon.assist_deg or combat.gun_assist_deg
end
-- How much of a shot bends from the nose to the lead marker (0 none, 1 all the way), `angle` degrees off it at
-- `range` studs. Mouse: `touch` is nil. Touch never gets less than the mouse's (the fake-pilot test 2026-10-24 found
-- touch with no help at all past the far limit: 5% hits on the Range's long row against 31% with the mouse's).
-- `weapon` with its own `assist_deg` (the Paperclip: 2.5 degrees, Alan 2026-12-22) shrinks both by the same share.
function AimHelp.bend(combat, angle, range, touch, weapon)
	local own = AimHelp.degrees(combat, weapon)
	-- A mouse gets more the closer the plane (Alan 2026-12-23: "if someone's close to you, it's actually quite difficult ... it should scale"):
	-- the plain degrees from gun_assist_fade_studs out, evenly up to gun_assist_near_deg at gun_assist_near_studs, and no more nearer.
	-- (7 at any distance felt like magnetised bullets to him, 2026-10-19.) The shot still flies straight. Phones have their own, wider and fading.
	local close = touch and 0 or math.clamp((combat.gun_assist_fade_studs - range) / (combat.gun_assist_fade_studs - combat.gun_assist_near_studs), 0, 1)
	local mouse = angle <= own * (1 + (combat.gun_assist_near_deg / combat.gun_assist_deg - 1) * close) and 1 or 0
	local cone = combat.touch_gun_assist_deg * own / combat.gun_assist_deg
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

-- Easier aim for new players (Alan 2026-12-23: on phones "almost doing it for them", on a PC "slight"; docs/plan/EASY-AIM-PLAN.md).
-- How much of it a player gets, 1 to 0, by their own takedowns: it eases off evenly, so nobody notices a step.
function AimHelp.easy(combat, takedowns)
	return math.clamp((combat.easy_aim_none - takedowns) / (combat.easy_aim_none - combat.easy_aim_full), 0, 1)
end
-- The phone guide's numbers for a player with that much of it (`easy`): from the strong guide's down to everybody's.
local EASED = { "cone_deg", "keep_deg", "follow", "pull_per_s", "pull_max_deg_s" }
local eased = {} -- (made once for each strength: this is asked every frame)
function AimHelp.eased(combat, easy)
	if easy <= 0 then return combat end
	local mine = eased[combat] or {}
	eased[combat] = mine
	if not mine[easy] then
		local numbers = table.clone(combat)
		for _, name in EASED do
			numbers["touch_guide_" .. name] += (combat["easy_guide_" .. name] - combat["touch_guide_" .. name]) * easy
		end
		numbers.hold_soft, numbers.hold_wrong = 1 + (combat.easy_hold_soft - 1) * easy, 1 + (combat.easy_hold_wrong - 1) * easy
		numbers.hold_edge_deg = combat.easy_hold_edge_deg * easy
		mine[easy] = numbers
	end
	return mine[easy]
end
-- A mouse, on top of the hand's own move of `moved` radians this frame: how far the aim turns toward the ring, and how far
-- it goes along with the ring's own move of `sweep` radians. Only near a plane or its ring (`near`, radians), only while the
-- hand moves and not away (`cos`), and never more than the hand itself, so a still mouse is never moved. `gap`: aim to ring.
function AimHelp.mouse(combat, easy, near, gap, moved, cos, sweep)
	local cone = math.rad(combat.mouse_guide_cone_deg)
	if cos <= combat.touch_guide_away_cos or near >= cone then return 0, 0 end
	local share = easy * (1 - near / cone)
	return cos > 0 and math.min(gap, moved * combat.mouse_guide_share * share) or 0, math.min(moved, sweep * combat.mouse_guide_follow * share)
end

-- The phone aim guide (Alan 2026-12-14, docs/decisions/2026-12-14-phone-aim-guide-approved.md): while the thumb tries,
-- it pulls the plane's NOSE (where shots go) all the way onto a weapon's marker (the lead ring or diamond, never the
-- plane). It takes skill (Alan 2026-12-17, docs/decisions/2026-12-17-aim-guide-needs-skill.md: a thumb that only rested on
-- the stick folded as many planes as a good one): the pilot finds the plane and keeps steering, the guide helps him stay.
-- Returns how strong it is now (0-1, eased in so it never snaps). `memory`: a table kept between frames. `plane`: whose
-- marker it is, or nil; `gone`: the plane it was on is folded or gone. The nose is `angle` degrees off the marker at `range`
-- studs; `push` is how far the stick is pushed (0-1), `cos` how well it points where the nose has to go (1 straight, 0
-- sideways, -1 away); `away`: the thumb is taking the aim off the marker, so nothing holds it back.
--   It starts within touch_guide_cone_deg and lets go past touch_guide_keep_deg. Only a thumb that steers toward the marker
--   counts, with a short grace; one at rest gets nothing. After a fold it rests a moment, and the next plane is found by hand.
--   New players have AimHelp.hold instead.
function AimHelp.guide(combat, memory, now, plane, gone, angle, range, push, cos, away)
	if plane ~= memory.plane then
		if memory.on and gone then memory.restUntil = now + combat.touch_guide_rest_s end
		memory.plane, memory.on = plane, nil
	end
	if plane == nil or angle > combat.touch_guide_keep_deg or range > combat.touch_assist_max_range_studs then
		memory.on = nil
		return 0
	end
	if away then return 0 end -- (no grace, so leaving is never held back)
	local near = not memory.on and angle <= combat.touch_guide_cone_deg and now >= (memory.restUntil or 0)
	if push >= combat.touch_guide_hold_push and cos >= combat.touch_guide_try_cos then
		memory.tried = now
		if near then memory.on = now end
	end
	if not memory.on or now - memory.tried > combat.touch_guide_grace_s then return 0 end
	return math.clamp((now - memory.on) / combat.touch_guide_ease_in_s, 0, 1)
end

-- A new player's guide (Alan 2026-12-23: the one above fought him: "trying to keep it on there, you end up fighting it, and then it falls
-- off ... it needs to help you stay on it", with "some level of input"; docs/decisions/2026-12-23-easier-aim-that-eases-off.md).
-- The pilot catches the plane by steering at it; then the game keeps up with it through his mistakes, and the thumb only corrects.
-- Returns two shares, 0 to 1: how much of the marker's own move to go along with, and how much of the pull; and how many radians short
-- of the marker the pull stops: by itself just outside where shots land (Alan 2026-12-23: "guide your cursor ... just a little bit
-- outside the target, so that you still kind of have to aim it inside"), all the way in only while the thumb goes there, and not at all against a firm push away. It lets go past touch_guide_keep_deg, when its plane is gone, on a hard push away held a moment (`leaving`), and
-- easy_hold_rest_s after the thumb last moved the aim, so a thumb that rests loses the plane. Arguments as AimHelp.guide's.
function AimHelp.hold(combat, memory, now, plane, gone, angle, range, push, cos, leaving)
	if plane ~= memory.plane then
		if memory.on and gone then memory.restUntil = now + combat.touch_guide_rest_s end
		memory.plane, memory.on = plane, nil
	end
	local moving = push >= combat.touch_guide_hold_push
	if moving then memory.busy = now end
	if plane == nil or leaving or angle > combat.touch_guide_keep_deg or range > combat.touch_assist_max_range_studs or not AimHelp.busy(combat, memory, now) then
		memory.on = nil
		return 0, 0, 0
	end
	local toward = moving and cos >= combat.touch_guide_try_cos
	if toward and not memory.on and angle <= combat.touch_guide_cone_deg and now >= (memory.restUntil or 0) then memory.on = now end
	if not memory.on then return 0, 0, 0 end
	local share = math.clamp((now - memory.on) / combat.touch_guide_ease_in_s, 0, 1)
	local leave = push >= combat.touch_guide_release_push and cos < 0 -- (a firm push away isn't pulled against)
	return share, leave and 0 or share, toward and 0 or math.rad(combat.hold_edge_deg)
end
-- Has the thumb moved the aim lately enough for the hold to go on?
function AimHelp.busy(combat, memory, now) return memory.busy ~= nil and now - memory.busy <= combat.easy_hold_rest_s end
-- The share of the thumb's turn that is kept while the hold is on: less, so it corrects instead of fighting it, and least the wrong way.
function AimHelp.soft(combat, memory, wrong)
	if not memory.on or not combat.hold_soft then return 1 end
	return if wrong then combat.hold_wrong else combat.hold_soft
end

-- Which enemy the marker is on this frame, or nil. `planes`: every enemy in the air, { angle = from the aim to where you'd
-- shoot to hit it, body = from the aim to the plane itself, nose = as angle but from the nose (radians), range (nose: from it to the plane itself if that is nearer), reach = how far off it may be picked (studs; 0 = no gun reaches it), seen =
-- nothing in the way, onScreen }. Plain: the one nearest the aim, by the plane or by its lead, whichever is nearer (Alan
-- 2026-12-23: point at the plane and the game works out the lead), kept until another is STICKY nearer (so a near plane
-- crossing the sight doesn't steal it from a far one led well ahead: Alan 2026-10-19).
-- Phones (`steer`, from FlightController.state: guiding = a thumb on the stick with the aim guide on; push = the last hard
-- push away, { plane, at }, `at` kept fresh while it is held; shoved = when the stick was last pushed firmly away from the
-- marker): the guide hooks the plane it starts on and the marker stays there however many others overlap it, until it is
-- folded, out of the guide's range, out of sight or off screen for a moment, the thumb is up for a moment, the pilot
-- pushes hard away, or steers onto one other plane clearly apart from it and stays there (a hard push away swings past a
-- neighbour). Onto = at that plane or its lead: its ring isn't drawn yet, so nobody can aim at that (Alan 2026-12-15,
-- docs/decisions/2026-12-15-aim-guide-hooks-one-plane.md). `memory`: a table kept between frames.
local WIDE, STICKY = math.rad(35), math.rad(3)
function AimHelp.pick(combat, memory, steer, now, planes)
	-- (off from 2026-12-15 to 2026-12-23: leaving was hard while a push was judged from the nose; now from the aim circle)
	local push, guiding = combat.touch_hook_on and steer.push or nil, combat.touch_hook_on and steer.guiding
	local hook = memory.hook
	local it = hook and planes[hook]
	if it then
		if it.seen and it.onScreen then memory.seenAt = now end
		if guiding then memory.thumbAt = now end
		if it.range > combat.touch_assist_max_range_studs or push and push.plane == hook and push.at >= memory.hookedAt
			or now - math.min(memory.seenAt, memory.thumbAt) >= combat.touch_hook_lost_s then it = nil end
	end
	local dt = math.min(now - (memory.now or now), 0.1)
	memory.now = now
	if it then
		local claims = {}
		local leaving = guiding and steer.shoved and now - steer.shoved < combat.touch_hook_swap_after_s
			and math.min(it.angle, it.body) >= math.rad(combat.touch_hook_swap_off_deg)
		for key, plane in planes do
			local on = leaving and key ~= hook and plane.seen and plane.range <= combat.touch_assist_max_range_studs
				and math.min(plane.angle, plane.body) <= math.rad(combat.touch_hook_swap_on_deg)
			claims[key] = math.max(0, (memory.claims[key] or 0) + (on and dt or -dt / 2)) -- (a shaky thumb slips off for a moment)
			if claims[key] >= combat.touch_hook_swap_s then
				memory.hook, memory.hookedAt, memory.seenAt, memory.thumbAt, memory.claims, memory.picked = key, now, now, now, {}, key
				return key
			end
		end
		memory.claims = claims
		memory.picked = it.seen and hook or nil -- (behind something: no marker through it, but remembered)
		return memory.picked
	end
	memory.hook = nil
	local skipped = push and now - push.at < combat.touch_hook_skip_s and push.plane or nil -- just let go of: only if it's alone
	local target, spare, best = nil, nil, WIDE
	for key, plane in planes do
		local angle = math.min(plane.angle, plane.body) - (key == memory.picked and STICKY or 0)
		if plane.seen and plane.range < plane.reach and angle < WIDE then
			if key == skipped then spare = key elseif angle < best then target, best = key, angle end
		end
	end
	it = target and planes[target]
	if guiding and it and it.range <= combat.touch_assist_max_range_studs and it.nose < math.rad(combat.touch_guide_cone_deg)
		and not (push and now - push.at < combat.touch_guide_release_s) then
		memory.hook, memory.hookedAt, memory.seenAt, memory.thumbAt, memory.claims = target, now, now, now, {}
	end
	memory.picked = target or spare
	return memory.picked
end

-- This frame's pull on the nose (radians) at full strength, `gap` radians off the ring; it has a top speed.
function AimHelp.pull(combat, gap, dt)
	return math.min(gap * combat.touch_guide_pull_per_s * dt, math.rad(combat.touch_guide_pull_max_deg_s) * dt, gap)
end

return AimHelp
