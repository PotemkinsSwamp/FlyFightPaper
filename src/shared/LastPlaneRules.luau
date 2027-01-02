-- Last Plane Flying's rounds, lights and points (docs/plan/COME-BACK-TOMORROW-PLAN.md, "Last Plane Flying"). Everybody for themselves,
-- one life a round, two rounds always. Pure: the server flies it, the clock and the Random come in from outside.
-- Phases: FIGHT -> SHOWN (slow motion) -> BREAK -> FIGHT ... and after the last round's SHOWN, OVER.
local Rules = {}
Rules.__index = Rules
Rules.NUMBERS = table.freeze({
	rounds = 2, -- always all of them (Alan 2027-01-01: two, a little longer)
	shown_seconds = 6, -- the last plane is celebrated
	break_seconds = 9, -- points and the 3-2-1
	warning_seconds = 6, -- the chalk circle where the light will stand, before it moves
	outline_at = 70, -- seconds into the round: everybody is outlined
	overtime_at = 135, -- it has stopped shrinking; any hit takes a plane down, nobody heals
	black_at = 175, -- the last light goes out
	end_across = 450, -- studs across the last lit spot
	dark_free_seconds = 2, -- a wide turn costs nothing
	dark_damage = .05, -- share of full health a second in the dark ("slowly")
	black_damage = .1, -- the same once every light is out
	desks_shut_at = 10, -- the desks close as the light first moves; repairs are patches in the light from then on (Alan 2027-01-02)
	patches = 4, patch_every = 8, patch_heal = .35, patch_near = 20, -- how many hang there, seconds until a taken one is back elsewhere, share of full health, studs
	last_points = 100, -- the last plane flying
	before_points = 1, -- for every plane that went down before you
	takedown_points = 2,
})
local N = Rules.NUMBERS
-- The light closes in from the start, in steps with a rest between (Alan 2027-01-01: "grace periods to allow people to adjust and fight"):
-- it moves from `from` to `to` (seconds into the round), and then stands `share` of the way to its end.
Rules.STEPS = table.freeze({
	{ from = 10, to = 25, share = 0.45 },
	{ from = 40, to = 55, share = 0.68 },
	{ from = 70, to = 85, share = 0.86 },
	{ from = 100, to = 115, share = 1 },
})

-- options: { now, random, ids, room = { x, z } (its size, middle at 0,0), spots = { { x, z }, ... } (where a round's light may end) }
function Rules.new(options)
	local self = setmetatable({ random = options.random, spots = options.spots, bag = {}, room = options.room,
		ids = {}, here = {}, score = {}, wins = {}, kills = {}, reached = {}, round = 0, events = {}, patches = {} }, Rules)
	for _, id in options.ids do self:enter(id, nil, options.now) end
	self:_fight(options.now)
	return self
end

function Rules:_event(kind, fields)
	fields = fields or {}
	fields.kind = kind
	table.insert(self.events, fields)
end

function Rules:_fight(now)
	if #self.bag == 0 then self.bag = table.clone(self.spots) end
	self.spot = table.remove(self.bag, self.random:NextInteger(1, #self.bag))
	self.phase, self.round, self.startedAt, self.untilAt = "FIGHT", self.round + 1, now, nil
	self.flying, self.inRound, self.gone, self.falling, self.roundKills, self.darkSince = {}, {}, 0, {}, {}, {}
	for id in self.here do self.flying[id], self.inRound[id] = true, true end
	self.patches = {}
	self:_event("fight", { round = self.round })
end

-- Also a rejoin: points from before are kept. In the middle of a round they wait for the next one.
function Rules:enter(id, _team, _now)
	if self.phase == "OVER" or self.here[id] then return end
	if not self.score[id] then
		table.insert(self.ids, id)
		self.score[id], self.wins[id], self.kills[id], self.reached[id] = 0, 0, 0, 0
	end
	self.here[id] = true
end

-- Gone for good; if they were flying, it counts as going down.
function Rules:leave(id, now)
	if not self.here[id] then return end
	self:down(id, nil, now)
	self.here[id] = nil
	self.inRound[id] = nil
end

-- Who was last among those who went down in one step is judged in `tick`.
function Rules:down(victim, killer, now, _position, ram)
	if self.phase ~= "FIGHT" or not self.flying[victim] then return end
	self.flying[victim] = nil
	table.insert(self.falling, victim)
	if killer ~= victim and self.here[killer] and self.inRound[killer] then
		self.roundKills[killer] = (self.roundKills[killer] or 0) + 1
		self.kills[killer] += 1
		self.score[killer] += N.takedown_points
		self.reached[killer] = now
	end
	self:_event("down", { id = victim, by = killer, ram = ram == true })
end

function Rules:_add(id, points, now)
	if points == 0 then return end
	self.score[id] += points
	self.reached[id] = now
end

-- Seconds into the round, nil between rounds (the lights are all on then).
function Rules:_time(now)
	return if self.phase == "FIGHT" then now - self.startedAt else nil
end

-- The lit circle on the floor plan, t seconds into a round (nil: between rounds). It covers the whole room, then moves and shrinks step by
-- step onto the end spot. Every screen draws it from this too.
function Rules.lightAt(t, spot, room)
	if t and t >= N.black_at then return { x = spot.x, z = spot.z, radius = 0 } end
	local share = 0
	for _, step in Rules.STEPS do
		if t and t > step.from then share += (step.share - share) * math.min(1, (t - step.from) / (step.to - step.from)) end
	end
	return { x = spot.x * share, z = spot.z * share, radius = math.sqrt(room.x ^ 2 + room.z ^ 2) / 2 * (1 - share) + N.end_across / 2 * share }
end
-- Where it will stand after the step that is coming or under way, from the warning on; nil while it rests. And is it moving already?
function Rules.comingAt(t, spot, room)
	for _, step in Rules.STEPS do
		if t and t >= step.from - N.warning_seconds and t < step.to then return Rules.lightAt(step.to, spot, room), t >= step.from end
	end
	return nil
end
function Rules:light(now) return Rules.lightAt(self:_time(now), self.spot, self.room) end

function Rules:lit(position, now)
	local light = self:light(now)
	return light.radius > 0 and (position.X - light.x) ^ 2 + (position.Z - light.z) ^ 2 <= light.radius ^ 2
end

-- The share of full health a second `id` loses now.
-- Are the desks shut (a round under way, and the light has begun to close in)?
function Rules:shut(now) return (self:_time(now) or 0) >= N.desks_shut_at end

-- THE PATCHES: a plaster each, hanging in the light. `open(x, z)` gives the open air over a spot. One the light has left moves in again.
function Rules:_hang(patch, now, open)
	local t = self:_time(now)
	local light = Rules.comingAt(t, self.spot, self.room) or Rules.lightAt(t, self.spot, self.room)
	-- (not on the very edge, and inside the room, a cable's length off the walls)
	local angle, far = self.random:NextNumber() * 2 * math.pi, math.sqrt(self.random:NextNumber()) * light.radius * .8
	local x = math.clamp(light.x + math.cos(angle) * far, 80 - self.room.x / 2, self.room.x / 2 - 80)
	local z = math.clamp(light.z + math.sin(angle) * far, 80 - self.room.z / 2, self.room.z / 2 - 80)
	patch.at, patch.back = open(x, z), nil
end
-- healed: who flew through one, { [id] = true }; only the hurt take one (`hurt[id]`).
function Rules:mend(now, planes, hurt, open)
	local healed = {}
	if not self:shut(now) or self:overtime(now) then self.patches = {} return healed end
	for i = 1, N.patches do
		local patch = self.patches[i]
		if not patch then patch = {};self.patches[i] = patch;self:_hang(patch, now, open) end
		if patch.back then
			if now >= patch.back then self:_hang(patch, now, open) end
		elseif not self:lit(patch.at, now) then self:_hang(patch, now, open)
		else
			for id, plane in planes do
				if plane.flying and self.flying[id] and hurt[id] and not healed[id] and (plane.position - patch.at).Magnitude <= N.patch_near then
					healed[id], patch.back = true, now + N.patch_every
					break
				end
			end
		end
	end
	return healed
end
-- The nearest one from here, for bots.
function Rules:patch(position)
	local near, at = math.huge, nil
	for _, patch in self.patches do
		local far = not patch.back and (patch.at - position).Magnitude or math.huge
		if far < near then near, at = far, patch.at end
	end
	return at
end

function Rules:dark(id, planes, now)
	local t, plane = self:_time(now), planes[id]
	if not t or not self.flying[id] then return 0 end
	if t >= N.black_at then return N.black_damage end
	local since = self.darkSince[id]
	if since and now - since >= N.dark_free_seconds and plane and not self:lit(plane.position, now) then return N.dark_damage end
	return 0
end

function Rules:overtime(now)
	local t = self:_time(now)
	return t ~= nil and t >= N.overtime_at
end

function Rules:outlined(now)
	local t = self:_time(now)
	return t ~= nil and t >= N.outline_at
end

function Rules:waiting(id)
	return self.here[id] == true and not self.inRound[id]
end

function Rules:tick(now, planes)
	if self.phase == "SHOWN" and now >= self.untilAt then
		if self.round >= N.rounds then
			self.phase, self.untilAt = "OVER", nil
			self:_event("over", { id = self:standing()[1] })
		else
			self.phase, self.untilAt = "BREAK", now + N.break_seconds
			self:_event("break", { round = self.round })
		end
	elseif self.phase == "BREAK" and now >= self.untilAt then
		self:_fight(now)
	elseif self.phase == "FIGHT" then
		for id in self.flying do
			local plane = planes[id]
			self.darkSince[id] = if plane and not self:lit(plane.position, now) then self.darkSince[id] or now else nil
		end
		-- Those who went down since the last tick, the earliest place first: whoever left, then fewer takedowns this round, then by luck.
		local falling, luck = self.falling, {}
		for _, id in falling do luck[id] = self.random:NextNumber() end
		table.sort(falling, function(a, b)
			if self.here[a] ~= self.here[b] then return self.here[b] == true end
			local one, two = self.roundKills[a] or 0, self.roundKills[b] or 0
			if one ~= two then return one < two end
			return luck[a] < luck[b]
		end)
		local last
		for _, id in falling do
			self:_add(id, self.gone * N.before_points, now)
			self.gone += 1
			last = id
		end
		self.falling = {}
		local survivor, more = next(self.flying), nil
		if survivor then more = next(self.flying, survivor) end
		if more then return end
		if survivor then
			self:_add(survivor, self.gone * N.before_points, now)
			last = survivor
		end
		if last and self.here[last] then
			self:_add(last, N.last_points, now)
			self.wins[last] += 1
		else
			last = nil
		end
		self.phase, self.untilAt = "SHOWN", now + N.shown_seconds
		self:_event("shown", { id = last, round = self.round })
	end
end

function Rules:take()
	local events = self.events
	self.events = {}
	return events
end

function Rules:points()
	local points = {}
	for id in self.here do points[id] = self.score[id] end
	return points
end

-- Points, then rounds won, then takedowns, then who got there first.
function Rules:standing()
	local list, joined = {}, {}
	for i, id in self.ids do
		joined[id] = i
		if self.here[id] then table.insert(list, id) end
	end
	table.sort(list, function(a, b)
		for _, by in { self.score, self.wins, self.kills } do
			if by[a] ~= by[b] then return by[a] > by[b] end
		end
		if self.reached[a] ~= self.reached[b] then return self.reached[a] < self.reached[b] end
		return joined[a] < joined[b]
	end)
	return list
end

function Rules:result()
	if self.phase ~= "OVER" then return nil end
	return { reason = "rounds", winner = self:standing()[1] }
end

function Rules:snapshot(now)
	local flying = {}
	for _, id in self.ids do
		if self.flying[id] then table.insert(flying, id) end
	end
	local step, t = 0, self:_time(now)
	if t then
		-- (the clock: until the light moves, then until it stands still)
		local times = {}
		for _, move in Rules.STEPS do table.insert(times, move.from);table.insert(times, move.to) end
		table.insert(times, N.overtime_at);table.insert(times, N.black_at)
		for _, at in times do
			if t < at then step = at - t;break end
		end
	end
	local patches = {}
	for _, patch in self.patches do
		if not patch.back then table.insert(patches, { math.round(patch.at.X), math.round(patch.at.Y), math.round(patch.at.Z) }) end
	end
	return { phase = self.phase, round = self.round, left = #flying, step = step, light = self:light(now), flying = flying, patches = patches }
end

return Rules
