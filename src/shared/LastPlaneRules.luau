-- Last Plane Flying's rounds, lights and points (docs/plan/COME-BACK-TOMORROW-PLAN.md, "Last Plane Flying"). Everybody for themselves,
-- one life a round, three rounds always. Pure: the server flies it, the clock and the Random come in from outside.
-- Phases: FIGHT -> SHOWN (slow motion) -> BREAK -> FIGHT ... and after the last round's SHOWN, OVER.
local Rules = {}
Rules.__index = Rules
Rules.NUMBERS = table.freeze({
	rounds = 3, -- always all of them
	shown_seconds = 1, -- slow motion on the last plane
	break_seconds = 9, -- points and the 3-2-1
	warning_seconds = 5, -- the chalk circle and arrow, before the light moves
	lights_out_at = 60, -- seconds into the round: the light starts to shrink, everybody is outlined
	overtime_at = 120, -- it has stopped shrinking; any hit takes a plane down, nobody heals
	black_at = 150, -- the last light goes out
	end_across = 450, -- studs across the last lit spot
	dark_free_seconds = 2, -- a wide turn costs nothing
	dark_damage = .05, -- share of full health a second in the dark ("slowly")
	black_damage = .1, -- the same once every light is out
	last_points = 100, -- the last plane flying
	before_points = 1, -- for every plane that went down before you
	takedown_points = 2,
})
local N = Rules.NUMBERS

-- options: { now, random, ids, room = { x, z } (its size, middle at 0,0), spots = { { x, z }, ... } (where a round's light may end) }
function Rules.new(options)
	local self = setmetatable({ random = options.random, spots = options.spots, bag = {}, room = options.room,
		ids = {}, here = {}, score = {}, wins = {}, kills = {}, reached = {}, round = 0, events = {} }, Rules)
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

-- The lit circle on the floor plan, t seconds into a round (nil: between rounds). It covers the whole room, then moves and shrinks evenly
-- onto the end spot. Every screen draws it from this too.
function Rules.lightAt(t, spot, room)
	if t and t >= N.black_at then return { x = spot.x, z = spot.z, radius = 0 } end
	local share = t and math.clamp((t - N.lights_out_at) / (N.overtime_at - N.lights_out_at), 0, 1) or 0
	return { x = spot.x * share, z = spot.z * share, radius = math.sqrt(room.x ^ 2 + room.z ^ 2) / 2 * (1 - share) + N.end_across / 2 * share }
end
function Rules:light(now) return Rules.lightAt(self:_time(now), self.spot, self.room) end

function Rules:lit(position, now)
	local light = self:light(now)
	return light.radius > 0 and (position.X - light.x) ^ 2 + (position.Z - light.z) ^ 2 <= light.radius ^ 2
end

-- The share of full health a second `id` loses now.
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
	return t ~= nil and t >= N.lights_out_at
end

-- true, x, z of where the light goes, just before it starts to move.
function Rules:warning(now)
	local t = self:_time(now)
	if t and t >= N.lights_out_at - N.warning_seconds and t < N.lights_out_at then return true, self.spot.x, self.spot.z end
	return false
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
		for _, at in { N.lights_out_at, N.overtime_at, N.black_at } do
			if t < at then step = at - t;break end
		end
	end
	return { phase = self.phase, round = self.round, left = #flying, step = step, light = self:light(now), flying = flying }
end

return Rules
