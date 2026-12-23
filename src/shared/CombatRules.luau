local Rules = {}
local Config = require(script.Parent.Parent.Generated.Gameplay).combat
-- How many shots a second a weapon fires (a burst's shots over the burst's whole time).
function Rules.shotsPerSecond(weapon)
	if weapon.fire_mode=="burst" then return weapon.burst_count/weapon.burst_period end
	return 1/weapon.shot_interval
end
-- The first filled mount's type goes on left click (group 1); every mount of the other type goes on right click.
-- `catalog` given (phones, Settings "Faster gun on FIRE", Alan 2026-12-14): the type with more shots a second goes on
-- group 1, the big FIRE button; equal rates keep the mount order.
function Rules.triggerGroups(loadout,catalog)
	local groups,types,count={},{},0
	for slot,id in ipairs(loadout.weapon_mounts) do
		groups[slot]=false
		if id and id~="" then
			if not types[id] then
				count+=1;if count>2 then return nil,"two weapon types per plane" end
				types[id]=count
			end
			groups[slot]=types[id]
		end
	end
	if catalog and count==2 then
		local first,second
		for id,group in types do if group==1 then first=id else second=id end end
		if Rules.shotsPerSecond(catalog:get(second))>Rules.shotsPerSecond(catalog:get(first)) then
			for slot,group in groups do if group then groups[slot]=3-group end end
		end
	end
	return groups
end
-- Fold credit (Alan 2026-10-17): only damage in the last assist_window_seconds, and none from before the victim's last
-- repair (`since`), counts. The last hit gets the fold, unless another pilot did at least fold_majority_fraction of
-- the plane's health and more than the last hitter: then that pilot gets it, and the last hitter is the `finisher`
-- (always an assist, plus a finishing bonus). No stealing a fold with one shot; finishing still pays.
-- `weight` (optional, Alan 2026-11-07): attacker -> credit for their spitballs still stuck on the plane, counted like
-- damage toward assists and payout shares (never the last hit).
function Rules.credit(history, now, maximum, victim, since, weight)
	local damage, total, last, latest = {}, 0, nil, -math.huge
	for _, hit in ipairs(history) do
		if hit.attacker ~= victim and hit.at <= now and now-hit.at <= Config.assist_window_seconds and hit.at >= (since or -math.huge) then
			damage[hit.attacker] = (damage[hit.attacker] or 0)+hit.damage
			total += hit.damage
			if hit.at >= latest then last, latest = hit.attacker, hit.at end
		end
	end
	for attacker, amount in pairs(weight or {}) do
		if attacker ~= victim then damage[attacker] = (damage[attacker] or 0)+amount; total += amount end
	end
	local killer, finisher = last, nil
	if not killer then -- no hit in the window, only spitballs: the most weight
		for attacker, amount in pairs(damage) do if amount > (damage[killer] or 0) then killer = attacker end end
		last = killer
	end
	for attacker, amount in pairs(damage) do
		if attacker ~= last and amount >= maximum*Config.fold_majority_fraction and amount > (damage[killer] or 0) then killer = attacker end
	end
	if killer ~= last then finisher = last end
	local assists = {}
	for attacker, amount in pairs(damage) do
		if attacker ~= killer and (attacker == finisher or amount >= maximum*Config.assist_min_fraction_original_health) then table.insert(assists,attacker) end
	end
	table.sort(assists)
	return killer, assists, damage, total, finisher
end
function Rules.readyMount(mounts, group, now, after, fireMode)
	for offset=1,#mounts do
		local index = ((after or 0)+offset-1)%#mounts+1
		local mount = mounts[index]
		if mount.group == group and mount.readyAt <= now and (not fireMode or mount.weapon.fire_mode==fireMode) then return index end
	end
	return nil
end
-- Guns that take turns: the next ready mount of this group, and when the one after it may fire (a reload shared out
-- across the mounts, so two paperclips never hit at once; Alan 2026-11-06). nil while the last shot's turn lasts.
function Rules.alternateMount(mounts, group, now, after, notBefore)
	if now < notBefore then return nil end
	local index = Rules.readyMount(mounts, group, now, after, "alternate")
	if not index then return nil end
	local count = 0
	for _, mount in ipairs(mounts) do if mount.group == group and mount.weapon.fire_mode == "alternate" then count += 1 end end
	return index, now + mounts[index].weapon.shot_interval / count
end
-- What a hit does after flying `distance` studs. `damage_by_range` = {{studs, share of the labelled damage}, ...}, nearest
-- first, straight lines between them and flat past each end: a marksman's long shot pays more (Alan 2026-11-06).
function Rules.shotDamage(weapon, distance)
	local points = weapon.damage_by_range
	if not points then return weapon.damage end
	local share = points[#points][2]
	if distance <= points[1][1] then share = points[1][2]
	else
		for i = 2, #points do
			local a, b = points[i - 1], points[i]
			if distance <= b[1] then share = a[2] + (b[2] - a[2]) * (distance - a[1]) / (b[1] - a[1]); break end
		end
	end
	return math.round(weapon.damage * share)
end
-- Recoil (Alan 2026-12-22, the Staple): each shot of a burst kicks the nose up `kick_deg`, and pulling it down again is the
-- skill. The aim help still puts a shot on the ring, but it never hides the kick: shot `fired`+1 of the burst leaves as far
-- above the ring as the nose still is, up to the kicks so far. `above`: how far the nose is over the ring and which way is up
-- (a vector, radians long); nil or nothing once the pilot has pulled down, and then the burst flies straight.
function Rules.recoil(weapon, direction, fired, above)
	local most = math.rad((weapon.kick_deg or 0) * fired)
	if not above or most <= 0 or above.Magnitude < 1e-6 then return direction end
	return (direction + above.Unit * math.tan(math.min(above.Magnitude, most))).Unit
end
-- How many shots of its burst a mount has already fired.
function Rules.burstFired(mount)
	return mount.burstLeft > 0 and mount.weapon.burst_count - mount.burstLeft or 0
end
-- Like a real seeker: a target that gets too far off the eraser's nose is lost (nil) for good.
-- A hard break turn timed as the eraser closes in is how you dodge.
function Rules.eraserSteer(direction, toTarget, dt)
	if direction:Dot(toTarget) < math.cos(math.rad(Config.eraser_seeker_deg)) then return nil end
	return Rules.turnDirection(direction, toTarget, math.rad(Config.eraser_turn_deg_s)*dt)
end
function Rules.canEraser(active)
	return active < Config.eraser_max_active_per_pilot
end
function Rules.eraserSpeed(baseSpeed, flownStuds, config)
	config = config or Config
	local slow = math.clamp((flownStuds-config.eraser_slow_after_studs)/(config.eraser_slow_full_studs-config.eraser_slow_after_studs),0,1)
	return baseSpeed*(1-slow*(1-config.eraser_min_speed_factor))
end
-- Unguided shots start fast, lose speed to drag (k, 1/s) and fall (g, studs/s^2). Never used for homing weapons.
function Rules.shotDistance(weapon, t)
	local v,k=weapon.projectile_speed,weapon.drag or 0
	return k>0 and v/k*(1-math.exp(-k*t)) or v*t
end
function Rules.shotSpeed(weapon, t)
	return weapon.projectile_speed*math.exp(-(weapon.drag or 0)*t)
end
-- Seconds to cover d studs along the aim line; math.huge when out of range.
function Rules.travelTime(weapon, d)
	local v,k=weapon.projectile_speed,weapon.drag or 0
	local t=d/v
	if k>0 then
		local x=k*d/v
		if x>=1 then return math.huge end
		t=-math.log(1-x)/k
	end
	return t>weapon.lifetime+1e-9 and math.huge or t
end
-- The same with the fall past its range counted: seconds until the shot is d studs along the aim line, wherever it has fallen to
-- by then (shotFall); math.huge when it never gets that far. A seeker's own flight has no arc to count.
function Rules.flightTime(weapon, d)
	local reach=Rules.shotRange(weapon)
	if weapon.homing or d<=reach then return Rules.travelTime(weapon,d) end
	local k=weapon.fall_drag or Config.shot_fall_drag
	local x=(d-reach)*k/Rules.shotSpeed(weapon,weapon.lifetime)
	if x>=1 then return math.huge end
	local u=-math.log(1-x)/k
	return u>Config.shot_fall_seconds and math.huge or weapon.lifetime+u
end
-- How far under the aim line a shot is after t seconds, and how fast it falls then: its own drop, then past its range the rest.
function Rules.shotFall(weapon, t)
	local drop,u=weapon.drop or 0,math.max(0,t-weapon.lifetime)
	local g=weapon.fall_gravity or Config.shot_fall_gravity
	return 0.5*drop*t*t+0.5*g*u*u,drop*t+g*u
end
-- Does the aim mark show on a target whose lead (the point to aim at) is `studs` away (FlightHUD)? Wherever a shot aimed at the
-- mark gets there while it still flies forward faster than it falls; past that it is dropping out of the air and there is no mark
-- (Alan 2026-12-22: "if it's just completely out of range ... there shouldn't be a targeting circle", and "even at 500 studs, you
-- should be able to hit a plane"). A gun with more reach than MARK_STUDS shows it that far, one that pays for long shots all the
-- way (Alan 2026-11-06). Bots fire by the same rule (BotService:gunAim).
Rules.MARK_STUDS = 1000
function Rules.marked(weapon, studs)
	if not weapon.damage_by_range and studs>Rules.MARK_STUDS then return false end
	local t=Rules.flightTime(weapon,studs)
	if t<=weapon.lifetime or weapon.homing then return t<math.huge end
	if t==math.huge then return false end
	local _,falling=Rules.shotFall(weapon,t)
	return falling<=Rules.shotSpeed(weapon,weapon.lifetime)*math.exp(-(weapon.fall_drag or Config.shot_fall_drag)*(t-weapon.lifetime))
end
-- Where to aim a shot of `weapon` fired from `from` now, at a target that will be at `ahead(t)` t seconds from now
-- (the lead ring, FlightHUD): the flight time is found by a few rounds of guessing, and the aim rises by all the shot will have
-- fallen when it arrives, so the ring climbs as the target gets further off. Also whether it can get there and be marked: past the
-- furthest a shot can go the guesses never settle, and the point means nothing.
function Rules.lead(weapon, from, ahead)
	local lead,off=ahead(0),math.huge
	for _=1,14 do
		local t=Rules.flightTime(weapon,(lead-from).Magnitude)
		if t==math.huge then t=weapon.lifetime end
		local was=lead
		lead=ahead(t)+Vector3.yAxis*(weapon.homing and 0 or (Rules.shotFall(weapon,t)))
		off=(lead-was).Magnitude
		if off<.01 then break end
	end
	return lead,off<.5 and Rules.marked(weapon,(lead-from).Magnitude)
end
-- Is a plane at `from` with its nose on `nose` aimed well enough to hit a target at `target` flying at `velocity`?
-- Within `coneDeg` of the lead, the same test as the gun assist (the paperclip glint, ClipGlint).
function Rules.aimedAt(weapon, from, nose, target, velocity, coneDeg)
	local lead = Rules.lead(weapon, from, function(t) return target + velocity * t end)
	return nose:Dot((lead - from).Unit) >= math.cos(math.rad(coneDeg))
end
-- What a ram costs a plane with `mine` health against one with `theirs`: the weaker folds, the stronger loses the
-- weaker's health plus `extra` but always keeps 1 (Alan 2026-11-06); equal health folds both.
function Rules.ramLoss(mine, theirs, extra)
	if mine <= theirs then return mine end
	return math.min(theirs + extra, mine - 1)
end
-- Past its range (`lifetime`, Alan 2026-11-07) a shot stops flying true: it slows hard (shot_fall_drag) and arcs down
-- (shot_fall_gravity) until it hits something or shot_fall_seconds pass. Still a real shot, with its usual damage. A weapon with
-- its own `fall_drag` and `fall_gravity` keeps its own curve (the Pellet, Alan 2026-12-22: "like they're hitting a wall").
-- `fan` (a weapon with `leads`, the Point Popper): which way this lead drifts off the aim (Rules.leadFans).
function Rules.shotOffset(weapon, direction, t, fan)
	local u=t-weapon.lifetime
	local along
	if u<=0 then along=Rules.shotDistance(weapon,t)
	else
		local k=weapon.fall_drag or Config.shot_fall_drag
		along=Rules.shotRange(weapon)+Rules.shotSpeed(weapon,weapon.lifetime)/k*(1-math.exp(-k*u))
	end
	local spread=fan and fan*Rules.fanRadius(weapon,along) or Vector3.zero
	return direction*along+spread-Vector3.yAxis*(Rules.shotFall(weapon,t))
end
-- How far the spray's ring has opened after `along` studs (Alan 2026-11-07): one tight bundle to fan_after_studs, then
-- opening at one steady rate, fan_studs (the ring's radius) more by fan_full_studs, and on at that rate as it falls.
function Rules.fanRadius(weapon, along)
	return weapon.fan_studs*math.max(0,along-weapon.fan_after_studs)/(weapon.fan_full_studs-weapon.fan_after_studs)
end
-- The leads of one shot spray out in a circle: one straight down the aim, two in five of the rest evenly round an inner
-- ring at half the spread, the others round the outer ring (Alan 2026-12-22: more leads, the same damage in all), each
-- ring starting straight up so none sits level with the wings. A plane seen from behind is a thin T, so as the ring opens the leads
-- above and below miss first. One drift direction per lead for shotOffset; nil for a one-shot weapon.
function Rules.leadFans(weapon, direction, up)
	local leads=weapon.leads or 1
	if leads<2 then return nil end
	local right=direction:Cross(up)
	right=right.Magnitude>1e-6 and right.Unit or direction:Cross(Vector3.zAxis).Unit
	local above=right:Cross(direction).Unit
	local fans={Vector3.zero}
	local inner=math.floor((leads-1)*.4)
	for i=0,leads-2 do
		local near=i<inner
		local angle=math.pi/2+2*math.pi*(near and i/inner or (i-inner)/(leads-1-inner))
		fans[i+2]=(right*math.cos(angle)+above*math.sin(angle))*(near and .5 or 1)
	end
	return fans
end
function Rules.shotLife(weapon)
	return weapon.lifetime+Config.shot_fall_seconds
end
-- The eraser has no fixed path: once its time is up it stops seeking and falls the same way, step by step.
function Rules.eraserFall(velocity, dt)
	local flat=Vector3.new(velocity.X,0,velocity.Z)*math.exp(-Config.shot_fall_drag*dt)
	return flat+Vector3.yAxis*(velocity.Y-Config.shot_fall_gravity*dt)
end
-- Spitballs (Alan 2026-11-07): `stuck` were on the plane at the last hit. None fall off for spitball_hold_seconds,
-- then one every spitball_drop_seconds, oldest first. Each is weight: it burns Lift faster, slows the plane and pulls it
-- down (spitball_sink_each studs/s, through Updraft). A fan or the desk clears them all.
function Rules.spitballsLeft(stuck, since)
	if since < Config.spitball_hold_seconds then return stuck end
	return math.max(0, stuck - 1 - math.floor((since - Config.spitball_hold_seconds) / Config.spitball_drop_seconds))
end
function Rules.spitballLiftBurn(count) return 1 + count * Config.spitball_lift_burn_each end
function Rules.spitballSpeed(count) return 1 - count * Config.spitball_slow_each end
-- Wet paper tears (Alan 2026-12-22): every hit on the plane, whoever fires, is this much harder.
function Rules.spitballTear(count) return 1 + count * Config.spitball_wet_each end
function Rules.spitballSink(count) return count * Config.spitball_sink_each end
-- Whose spitballs are on a plane: `owners` oldest first, of which the newest `left` are still stuck. A hit on a full
-- plane knocks the oldest off (Alan 2026-11-07: a plane holds spitball_max in all, whoever shot them).
function Rules.stickSpitball(owners, left, shooter)
	local kept = table.move(owners, #owners-left+1, #owners, 1, {})
	table.insert(kept, shooter)
	if #kept > Config.spitball_max then table.remove(kept, 1) end
	return kept
end
-- Fold credit for the stuck ones: spitball_credit_each per spitball, per owner.
function Rules.spitballCredit(owners, left)
	local credit = {}
	for i = #owners-left+1, #owners do credit[owners[i]] = (credit[owners[i]] or 0)+Config.spitball_credit_each end
	return credit
end
function Rules.shotRange(weapon)
	return Rules.shotDistance(weapon,weapon.lifetime)
end
-- A held trigger keeps its heat between shots. Cooling drains even while held, and stays latched until empty.
function Rules.heatStep(heat, cooling, firing, dt, weapon)
	if not weapon.shots_before_cooldown then return 0,false end
	if cooling or not firing then heat=math.max(0,heat-weapon.shots_before_cooldown/weapon.cooldown_seconds*math.max(0,dt)) end
	if heat<1e-9 then return 0,false end
	return heat,cooling
end
-- The shot reaching the limit still fires; subsequent shots wait for a complete cooldown.
function Rules.heatShot(heat, cooling, weapon)
	local limit=weapon.shots_before_cooldown
	if not limit then return 0,false,true end
	if cooling or heat>=limit then return heat,true,false end
	heat=math.min(limit,heat+1)
	return heat,heat>=limit,true
end
function Rules.consume(mount, now)
	if mount.weapon.fire_mode~="burst" then mount.readyAt=now+mount.weapon.shot_interval end
end
Rules.turnDirection = require(script.Parent.FlightRules).turnDirection
-- Lag compensation: where a plane was at time `at`, from its recent {at, cf} samples (oldest first).
function Rules.sample(track, at)
	local count = #track
	if count == 0 then return nil end
	if at >= track[count].at then return track[count].cf end
	for i = count-1, 1, -1 do
		local a = track[i]
		if a.at <= at then
			local b = track[i+1]
			return a.cf:Lerp(b.cf, (at-a.at)/(b.at-a.at))
		end
	end
	return track[1].cf
end
-- Could a player's word that they touched another plane be true? The nearest that plane came, anywhere in its `track`
-- since `window` seconds ago (their screen draws it late), to where their own plane can be on their screen: from where
-- the server has it (`position`, late too) to `window` seconds further on at `velocity`.
function Rules.nearestClaim(track, now, position, velocity, window)
	local way = velocity * window
	local best = math.huge
	for _, seen in track do
		if now - seen.at <= window then
			local offset = seen.cf.Position - position
			local along = math.clamp(offset:Dot(way) / math.max(way:Dot(way), 1e-6), 0, 1)
			best = math.min(best, (offset - way * along).Magnitude)
		end
	end
	return best
end
-- Earliest fraction (0 to 1) of a shot's path that enters a plane's box, or nil if it misses.
function Rules.segmentBox(origin, delta, cf, half)
	local start, step = cf:PointToObjectSpace(origin), cf:VectorToObjectSpace(delta)
	local enter, exit = 0, 1
	for _, axis in ipairs({"X", "Y", "Z"}) do
		local p, v, h = start[axis], step[axis], half[axis]
		if math.abs(v) < 1e-9 then
			if math.abs(p) > h then return nil end
		else
			local a, b = (-h-p)/v, (h-p)/v
			if a > b then a, b = b, a end
			enter, exit = math.max(enter, a), math.min(exit, b)
			if enter > exit then return nil end
		end
	end
	return enter
end

-- Hidden paper targets (Alan 2026-10-13): a kid-drawn sign standing on a rooftop. `row` = world.paper_targets entry
-- ({ at = roof point, yaw = degrees }); the pose is the sign's centre, facing along its look vector.
Rules.PAPER_TARGET_HALF = Vector3.new(7.2, 8.4, 0.6) -- 20% larger (Alan 2026-10-14)
function Rules.paperTargetPose(row)
	return CFrame.new(row.at[1], row.at[2] + Rules.PAPER_TARGET_HALF.Y, row.at[3]) * CFrame.Angles(0, math.rad(row.yaw or 0), 0)
end
-- Chalk eraser cloud (MILESTONES D14): the server stamps CloudAt/CloudUntil on workspace.Arena.ChalkEraser when it is
-- shot. A live cloud blocks sight like a building (Alan 2026-10-15): no lock-on, aim assist, bot sighting, screen
-- marker, outline or name tag on a line that passes through it, into it or out of it.
-- `chalk` = world.chalk_eraser. The cloud keeps its full radius for the first half of its life, then shrinks as it
-- thins out (Alan 2026-10-15) down to 15%, and is gone at the end.
function Rules.chalkRadius(chalk, untilAt, now)
	local left = untilAt and untilAt - now or 0
	return left > 0 and chalk.radius * math.clamp(left / (chalk.seconds * 0.5), 0.15, 1) or 0
end
function Rules.chalkBlocks(eraser, from, to, now, chalk)
	local center = eraser and eraser:GetAttribute("CloudAt")
	if not center then return false end
	local line = to - from
	local along = line:Dot(line) > 1e-6 and math.clamp((center - from):Dot(line) / line:Dot(line), 0, 1) or 0
	return (from + line * along - center).Magnitude < Rules.chalkRadius(chalk, eraser:GetAttribute("CloudUntil"), now)
end
return table.freeze(Rules)
