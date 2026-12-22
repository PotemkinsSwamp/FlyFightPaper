-- Director's stage (Studio only, a marketing tool): writes a take from a script instead of recording a match, for
-- choreographed shorts (docs/plan/MARKETING-DIRECTED-SHORTS.md). Each actor is flown along its ordered waypoints by
-- the game's own FlightRules.autopilot (real turn rates and banking), 60 samples a second; its shots, hits and fold
-- are written as the same combat messages a match sends, so the replay draws the game's real effects.
-- A staged take is not a recorded match: say so wherever a clip made from one is described.
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local FlightRules = require(Root.Shared.FlightRules)
local CombatRules = require(Root.Shared.CombatRules)

local Stage = {}
local DT = 1 / 60
local SETTLE = require(Root.Generated.Gameplay).flight.autopilot_settle_per_s
-- Maneuvers are flown, not aimed at, the way the game's bots fly theirs (the first five are BotService's own):
-- each segment holds a turn for `t` seconds; `roll` says which way the lift pulls around the nose (0 right, 90 up,
-- -90 down, 180 left), `pull` how hard (1 = full turn rate), `spin` rolls the pull around the nose (a barrel
-- roll). A staged plane's wings follow the pull, as a player's do (the sky is where the pilot aims), so it rolls
-- right over in a barrel roll and flies inverted over the top of a loop.
local MOVES = {
	break_turn = { { t = 2.2, roll = 10, pull = 1.1 } },
	snake = { { t = 0.9, roll = 0, pull = 1 }, { t = 0.9, roll = 180, pull = 1 }, { t = 0.9, roll = 0, pull = 1 } },
	barrel_roll = { { t = 2.4, roll = 0, pull = 0.75, spin = 160 } },
	split_s = { { t = 0.8, roll = -75, pull = 1.1 }, { t = 1.4, roll = -10, pull = 1.1 }, { t = 0.8, roll = 90, pull = 0.8 } },
	wingover = { { t = 1, roll = 75, pull = 1 }, { t = 1.4, roll = 15, pull = 1.1 } },
	pull_up = { { t = 0.8, roll = 90, pull = 1.2 } }, -- nose to the sky
	half_loop = { { t = 1.55, roll = 90, pull = 1.2 } }, -- up and over, ends upside down going back (rolls upright after)
	loop = { { t = 3.1, roll = 90, pull = 1.2 } },
}
local function segment(step, mt)
	for _, g in (step.segs or MOVES[step.move]) do
		if mt < g.t then return g, mt end
		mt -= g.t
	end
	return nil
end
-- How fast each weapon's shot flies (studs a second) and how long it lives (seconds), as a match sends them.
local SHOT = { pellet = { 1500, 3.336 }, thumbtack = { 900, 3.92 }, crayon = { 600, 3.94 }, rubber = { 1400, 4 }, popper = { 660, 3.276 }, spitball = { 600, 3.88 }, pencil = { 650, 6.2 },
	staple = { 1450, 0.705 }, eraser = { 200, 8 } }

local function flat(v)
	local f = Vector3.new(v.X, 0, v.Z)
	return f.Magnitude > 1e-3 and f.Unit or Vector3.zAxis
end

-- script = { length, actors = { { name, cast (a recorded plane's attributes), skin, trail, team, start (Vector3),
--   heading (Vector3), speed, turn (1 = the build's own turn rates), leave = seconds (gone from then on: a plane
--   that belongs to one part of a short only), path = { step, ... } } }, fire = { ... }, fold = { ... } }
-- A path step: { to = Vector3, near = 30, at = seconds (speed is trimmed to arrive then), speed = factor }
--   or { ahead = studs, rise = studs } (straight on from where it is)
--   or { follow = "name", gap = 45, side = 0, up = 0, till = seconds } (sits behind another actor until `till`).
--   or { move = "barrel_roll" (a MOVES name) or segs = { ... }, side = 1 | -1 (mirrored), scale = 1 (slower > 1), speed = factor }
--   A `to` / `ahead` step may add spin = degrees a second, rolls = turns (an aileron roll on the way).
-- fire: { who, at (target name), from, to, every = .12, weapon, miss = Vector3 (aim this far off the target), hit = true }
--   A guided eraser (weapon = "eraser") chases its target by the game's own homing rules, as a track (named by `track`,
--   or by itself) the Director places every frame. `loses` = the second its target goes out of sight by something the
--   stage can't see (the chalk cloud). Without `hit` it passes by; its report line says how it ended.
-- fold: { who, t, by, cause = "weapon" | "collision" }
-- Returns the take and a report (waypoint arrival times, anything flown through, gaps between named pairs).
function Stage.build(script, solid)
	local start = workspace:GetServerTimeNow()
	local take = { start = start, length = script.length, planes = {}, tracks = {}, events = {}, staged = true }
	local frames = math.floor(script.length / DT)
	local actors, report = {}, {}
	for _, a in script.actors do
		local attrs = table.clone(a.cast)
		attrs.State, attrs.Protected, attrs.ProtectionRemaining, attrs.Health = "FLYING", false, 0, attrs.MaxHealth
		-- (skin = "" or trail = "": bare paper, whatever the cast wore)
		local function worn(asked, had) if asked == "" then return nil end return asked or had end
		attrs.Skin, attrs.Trail, attrs.Team, attrs.Message, attrs.Rebuild = worn(a.skin, attrs.Skin), worn(a.trail, attrs.Trail), a.team or "", nil, true
		local size = typeof(a.size) == "Vector3" and a.size or Vector3.new(15.4, 2.2, 16.5)
		local p = { times = table.create(frames), frames = table.create(frames), sets = { { t = 0, all = attrs } }, size = size }
		take.planes[a.name] = p
		actors[a.name] = { def = a, plane = p, pos = a.start, heading = (a.heading or Vector3.zAxis).Unit, bank = 0, step = 1,
			sky = Vector3.yAxis, right = Vector3.xAxis, stepAt = 0, speed = a.speed or attrs.Speed or 105, yaw = (attrs.YawRate or 130) * (a.turn or 1), pitch = (attrs.PitchRate or 120) * (a.turn or 1), arrived = {} }
	end
	local folds = {}
	for _, f in script.fold or {} do folds[f.who] = f end
	-- Fly everyone, one sample at a time, in the order written (a follower reads its leader's newest spot).
	for i = 0, frames do
		local t = i * DT
		for _, a in script.actors do
			local s = actors[a.name]
			local fold = folds[a.name]
			if not (fold and t >= fold.t) then -- (a folded plane stays where it was hit: its paper falls from there)
				local step = a.path[s.step]
				-- { ahead = studs, rise = studs }: straight on from wherever it is when this step starts.
				if step and step.ahead and not step.to then step.to = s.pos + flat(s.heading) * step.ahead + Vector3.yAxis * (step.rise or 0) end
				local function isMove(st) return st and (st.move or st.segs) end
				while step and ((step.to and (step.to - s.pos).Magnitude < (step.near or 30)) or (step.follow and t >= (step.till or math.huge))
					or (isMove(step) and s.moveStep == s.step and not segment(step, (t - s.stepAt) / (step.scale or 1)))) do
					table.insert(s.arrived, string.format("%d@%.1f(%d,%d,%d)", s.step, t, s.pos.X, s.pos.Y, s.pos.Z))
					s.step += 1
					s.stepAt = t
					step = a.path[s.step]
					if step and step.ahead and not step.to then step.to = s.pos + flat(s.heading) * step.ahead + Vector3.yAxis * (step.rise or 0) end
				end
				local aim, speed = s.heading, s.speed
				local turn = step and step.turn or 1 -- (a step may turn lazier or harder than the build)
				-- Which way the plane's own sky points: straight up in level flight, along the pull in a move.
				local level = Vector3.yAxis - s.heading * s.heading.Y
				local wantSky = level.Magnitude > 0.05 and level.Unit or s.sky
				if isMove(step) then
					local flatRight = s.heading:Cross(Vector3.yAxis)
					if s.moveStep ~= s.step then
						s.moveStep, s.stepAt = s.step, t
						s.right = flatRight.Magnitude > 0.05 and flatRight.Unit or s.right
					end
					local g, mt = segment(step, (t - s.stepAt) / (step.scale or 1))
					local roll = g.roll + (g.spin or 0) * mt
					if (step.side or 1) < 0 then roll = 180 - roll end
					-- (the same wing all the way round a loop: over the top the flat "right" would swap sides)
					local right = flatRight.Magnitude > 0.05 and flatRight.Unit or s.right
					if right:Dot(s.right) < 0 then right = -right end
					s.right = right
					local up = right:Cross(s.heading).Unit
					local lift = right * math.cos(math.rad(roll)) + up * math.sin(math.rad(roll))
					local angle = math.min(math.rad(60), g.pull * math.rad(s.yaw * turn) / SETTLE * 1.15)
					aim = (s.heading * math.cos(angle) + lift * math.sin(angle)).Unit
					speed *= step.speed or 1
					wantSky = lift
				elseif step and step.to then
					local gap = step.to - s.pos
					aim = gap.Unit
					if step.at and step.at > t then speed = math.clamp(gap.Magnitude / (step.at - t), s.speed * 0.6, s.speed * 1.6) end
					speed *= step.speed or 1
					local turned = (step.spin or 0) * (t - s.stepAt)
					if step.spin and math.abs(turned) < (step.rolls or 1) * 360 then wantSky = CFrame.fromAxisAngle(s.heading, math.rad(turned)) * wantSky end
				elseif step and step.follow then
					local lead = actors[step.follow]
					local behind = lead.pos - lead.heading * (step.gap or 45) + flat(lead.heading):Cross(Vector3.yAxis) * (step.side or 0) + Vector3.yAxis * (step.up or 0)
					local gap = behind - s.pos
					-- Steer for a point 60 studs ahead of that spot, the way the leader is heading: far off it closes on
					-- the spot, on it it flies as the leader flies. (It used to aim at the spot, and at the leader itself
					-- within 12 studs: the aim jumped each time it crossed that line and the plane's roll twitched, one
					-- frame in six through a long follow. Alan 2026-12-14: "the plane is a little jittery".)
					aim = (behind + lead.heading * 60 - s.pos).Unit
					speed = (lead.speedNow or lead.speed) * math.clamp(1 + gap:Dot(s.heading) / 60, 0.7, 1.5)
				end
				-- Roll the plane's sky round its nose towards where it should be, no faster than a plane rolls.
				local sky = s.sky - s.heading * s.heading:Dot(s.sky)
				sky = sky.Magnitude > 1e-3 and sky.Unit or wantSky
				local off = math.atan2(sky:Cross(wantSky):Dot(s.heading), sky:Dot(wantSky))
				local most = math.rad(step and step.rollRate or 420) * DT
				s.sky = CFrame.fromAxisAngle(s.heading, math.clamp(off, -most, most)) * sky
				-- (level and upright, it flies by the game's plain rules: its own banking, the pitch limit)
				local free = isMove(step) or (step and step.spin) or math.abs(off) > 0.02 or math.abs(s.heading.Y) > 0.97
				local frame
				s.heading, s.bank, frame = FlightRules.autopilot(s.heading, s.bank, aim, s.yaw * turn, s.pitch * turn, DT, free and s.sky or nil)
				s.pos += s.heading * speed * DT
				s.speedNow = speed
				s.cf = frame + s.pos
			end
			if not (a.leave and t > a.leave) then -- (the replay takes a plane away where its samples end)
				table.insert(s.plane.times, t)
				table.insert(s.plane.frames, s.cf)
			end
		end
	end
	local function where(name, t) local f = take.planes[name].frames return f[math.clamp(math.floor(t / DT) + 1, 1, #f)] end
	-- Anything an actor flies through (rays between samples a tenth of a second apart).
	local blocked = {}
	for _, a in script.actors do
		local fold = folds[a.name]
		for t = 0, (fold and fold.t or a.leave or script.length) - 0.1, 0.1 do
			local from, to = where(a.name, t).Position, where(a.name, t + 0.1).Position
			local hit = (to - from).Magnitude > 0.01 and workspace:Raycast(from, to - from, solid)
			if hit then table.insert(blocked, string.format("%s through %s @%.1f", a.name, hit.Instance.Name, t)); break end
		end
	end
	-- Planes too close to each other (Alan 2026-12-14: planes stuck together or clipping look unnatural): the nearest any
	-- two come while both fly, for every pair that comes within `apart` studs (40: a plane is 15 wide and 16 long).
	local close = {}
	for i, a in script.actors do
		for j = i + 1, #script.actors do
			local b = script.actors[j]
			local fa, fb = take.planes[a.name].frames, take.planes[b.name].frames
			local fold = math.min(folds[a.name] and folds[a.name].t or math.huge, folds[b.name] and folds[b.name].t or math.huge)
			local least, when = math.huge, 0
			for k = 1, math.min(#fa, #fb, math.floor(math.min(fold, script.length) / DT)), 6 do
				local d = (fa[k].Position - fb[k].Position).Magnitude
				if d < least then least, when = d, (k - 1) * DT end
			end
			if least < (script.apart or 40) then table.insert(close, string.format("%s-%s %d @%.1f", a.name, b.name, least, when)) end
		end
	end
	-- Shots, hits and folds, as the messages a match sends.
	local events, id = {}, 0
	local function emit(t, e) table.insert(events, { t = t, e = e }) end
	for _, f in script.fire or {} do
		local s = actors[f.who]
		local mounts = string.split(s.def.cast.Mounts or "pellet", ",")
		local weapon = f.weapon or mounts[1]
		local slots = {}
		for i, m in mounts do if m == weapon then table.insert(slots, i) end end
		if #slots == 0 then slots = { 1 } end
		local speed, life = table.unpack(SHOT[weapon] or SHOT.pellet)
		local n = 0
		for t = f.from, f.to, f.every or 0.12 do
			n += 1
			local cf = where(f.who, t)
			local slot = slots[(n - 1) % #slots + 1]
			local from = cf:PointToWorldSpace(Vector3.new((slot % 2 == 0 and 1 or -1) * 3, -0.4, -5))
			local lead = 0
			for _ = 1, 3 do lead = (where(f.at, t + lead).Position - from).Magnitude / speed end -- (a slow shot at a fleeing target)
			local aimAt = where(f.at, t + lead).Position + (f.miss or Vector3.zero)
			local dir = (aimAt - from).Unit
			if dir:Dot(cf.LookVector) < 0.9 then dir = cf.LookVector end -- (a gun only fires near its nose)
			id += 1
			emit(t, { kind = "shot", id = 90000 + id, owner = f.who, slot = slot, weapon = weapon, position = from, direction = dir,
				speed = speed, time = start + t, expires = start + t + life }) -- (no `fan`: a zero one stops the shot being drawn in flight)
			local reach = (aimAt - from).Magnitude
			local wall = workspace:Raycast(from, dir * speed * life, solid)
			if weapon == "eraser" then
				local tr = { times = { t }, frames = { CFrame.lookAt(from, from + dir) }, id = 90000 + id }
				local pos, tt, flown, blind, nearest, nearAt, ended, lost = from, t, 0, 0, math.huge, t, "ran out", nil
				while tt < math.min(t + life, script.length) do
					tt += DT
					local gap = where(f.at, tt).Position - pos
					if not lost then
						-- (out of sight for 0.4 s, or too far off its nose: it flies straight on, for good)
						local hidden = (f.loses and tt >= f.loses) or workspace:Raycast(pos, gap * 0.95, solid) ~= nil
						blind = hidden and blind + DT or 0
						local steer = blind < 0.4 and CombatRules.eraserSteer(dir, gap.Unit, DT) or nil
						if steer then dir = steer else lost = tt end
					end
					local step = dir * CombatRules.eraserSpeed(speed, flown) * DT
					local bump = workspace:Raycast(pos, step, solid)
					pos += step
					flown += step.Magnitude
					table.insert(tr.times, tt)
					table.insert(tr.frames, CFrame.lookAt(pos, pos + dir))
					if gap.Magnitude < nearest then nearest, nearAt = gap.Magnitude, tt end
					if bump then ended = "hits " .. bump.Instance.Name; break end
					if f.hit and gap.Magnitude < 9 then
						ended = "hits its target"
						emit(tt, { kind = "hit", owner = f.who, target = f.at, weapon = weapon, position = pos, damage = f.damage or 30 })
						break
					end
				end
				emit(tt, { kind = "end", id = 90000 + id, position = pos, wall = ended ~= "ran out" })
				take.tracks[f.track or "eraser" .. id] = tr
				table.insert(report, string.format("eraser %s: fired %.2f, nearest %d studs at %.2f, %s, %s at %.2f (%d,%d,%d)", f.track or id, t,
					nearest, nearAt, lost and string.format("loses its target at %.2f", lost) or "never loses its target", ended, tt, pos.X, pos.Y, pos.Z))
			elseif f.track and not f.hit then -- a miss the camera can watch slowed down: flies on until something stops it
				local far = wall and wall.Distance or speed * life
				local tr = { times = {}, frames = {}, id = 90000 + id }
				for k = 0, math.ceil(far / speed / DT) do
					table.insert(tr.times, t + k * DT)
					table.insert(tr.frames, CFrame.lookAt(from, from + dir) + dir * math.min(k * DT * speed, far))
				end
				take.tracks[f.track] = tr
				emit(t + far / speed, { kind = "end", id = 90000 + id, position = from + dir * far, wall = wall ~= nil })
			elseif f.hit and dir:Dot((aimAt - from).Unit) > 0.999 and not (wall and wall.Distance < reach) then
				local at = t + reach / speed
				if f.track then -- a shot the camera can ride (and the Director can slow): where it is, launch to hit
					local tr = { times = {}, frames = {}, id = 90000 + id }
					local steps = math.max(1, math.ceil((at - t) / DT))
					for k = 0, steps do
						table.insert(tr.times, t + (at - t) * k / steps)
						table.insert(tr.frames, CFrame.lookAt(from, from + dir) + dir * reach * k / steps)
					end
					take.tracks[f.track] = tr
					table.insert(report, string.format("%s: fired %.3f, hits %.3f, flies %d studs", f.track, t, at, reach))
				end
				emit(at, { kind = "end", id = 90000 + id, position = aimAt })
				emit(at, { kind = "hit", owner = f.who, target = f.at, weapon = weapon, position = aimAt, damage = f.damage or 6 })
			elseif wall then
				emit(t + wall.Distance / speed, { kind = "end", id = 90000 + id, position = wall.Position, wall = true })
			end
		end
	end
	for _, f in script.fold or {} do
		local p = take.planes[f.who]
		local cause = f.cause or "weapon"
		table.insert(p.sets, { t = f.t, key = "Health", value = 0 })
		table.insert(p.sets, { t = f.t, key = "DeathCause", value = cause })
		table.insert(p.sets, { t = f.t, key = "State", value = "DESTROYED" })
		emit(f.t, { kind = "death", victim = f.who, victimId = f.who, killer = f.by, killerId = f.by, cause = cause, practice = true,
			position = where(f.who, f.t).Position, how = { kind = cause } })
	end
	table.sort(events, function(a, b) return a.t < b.t end)
	for _, e in events do
		local last = take.events[#take.events]
		if last and math.abs(last.t - e.t) < 1e-4 then table.insert(last.list, e.e) else table.insert(take.events, { t = e.t, list = { e.e } }) end
	end
	for _, a in script.actors do table.insert(report, a.name .. " waypoints " .. table.concat(actors[a.name].arrived, " ")) end
	for _, pair in script.gaps or {} do
		local line = {}
		for t = 0, script.length, 1 do table.insert(line, string.format("%d", (where(pair[1], t).Position - where(pair[2], t).Position).Magnitude)) end
		table.insert(report, pair[1] .. "-" .. pair[2] .. " gap each second: " .. table.concat(line, " "))
	end
	table.insert(report, #blocked > 0 and "BLOCKED: " .. table.concat(blocked, "; ") or "paths clear")
	table.insert(report, #close > 0 and "TOO CLOSE: " .. table.concat(close, "; ") or "nobody too close")
	table.insert(report, string.format("%d shots and hits", #events))
	return take, table.concat(report, "\n")
end

return Stage
