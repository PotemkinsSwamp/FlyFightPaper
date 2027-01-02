-- The cardboard blimp (docs/plan/COME-BACK-TOMORROW-PLAN.md, "The cardboard blimp"): everybody for themselves, the most points from
-- damage to the blimp wins. Its phases, parts, points, guns and course. Pure: the server flies it, the clock and the Random come from outside.
-- Everything on it can be shot from the first second, and comes off only when its own damage is done (Alan 2027-01-02). It comes down when the
-- balloon is beaten (through the holes the plates leave), or when both propellers are (it sinks, then bursts). Neither by the end: the blimp has won, and
-- nobody else has (Alan 2027-01-02). Phases: FIGHT -> BURST or WON -> OVER.
local Rules = {}
Rules.__index = Rules

Rules.NUMBERS = table.freeze({
	inside = 40, -- seconds it takes to come in and join its way
	endAt = 340, -- still up by then: it has won
	won = 14, -- seconds from then to the end of the match
	fallSeconds = 25, -- from the last propeller to the burst: the way down
	finale = 20, -- seconds from the burst to the end of the match
	plates = 8, guns = 6, -- guns 1 to 3 on the left, 4 to 6 on the right
	plateSeconds = 12, gunSeconds = 18, propSeconds = 75, balloonSeconds = 250, -- what each holds: seconds of the room's damage, all on it
	double = 2, -- what a hit on the balloon counts
	bonus = 150, -- most damage to a part that comes off (ponytail: the plan gives no number)
	takedown = 25, -- taking a rival down
	paperMiddle = 240, paperMost = 1000, paperMostAt = 4, -- the middle player; four times their points gets the most
	high = 450, low = 340, -- studs up: before the propellers break, and with both broken
	-- ponytail: the plan gives no oval; half widths in x and z, one lap a match, round the room's middle at 0, 0
	ovalX = 800, ovalZ = 550, lapSeconds = 360,
	-- A side's guns in order: how far they reach, what a hit takes, how often, how many at once, and how often one is aimed right (a plane that
	-- turns away in time isn't hit either: BlimpFlight).
	weapons = table.freeze({
		table.freeze({ id = "pencil", to = 300, damage = 40, every = 4, burst = 1, chance = .6 }),
		table.freeze({ id = "staple", to = 420, damage = 4, every = 1.5, burst = 3, chance = .55 }),
		table.freeze({ id = "paperclip", to = 650, damage = 12, every = 2, burst = 1, chance = .5 }),
	}),
})
local N = Rules.NUMBERS

-- options: { now, random, ids, skill = the damage a second this room is expected to do }
function Rules.new(options)
	local skill = math.max(options.skill or 0, 1)
	local self = setmetatable({ startedAt = options.now, random = options.random, skill = skill, phase = "FIGHT",
		health = {}, max = {}, by = {}, at = {}, offed = {}, why = {}, players = {}, score = {}, dealt = {}, reached = {}, seq = 0,
		holed = false, readyAt = {}, events = {} }, Rules)
	for i = 1, N.plates do self:_part("plate" .. i, skill * N.plateSeconds) end
	for i = 1, N.guns do self:_part("gun" .. i, skill * N.gunSeconds) end
	for i = 1, 2 do self:_part("prop" .. i, skill * N.propSeconds) end
	self:_part("balloon", skill * N.balloonSeconds)
	for _, id in options.ids or {} do self:enter(id, nil, options.now) end
	return self
end

function Rules:_part(part, health) self.health[part], self.max[part] = health, health end

function Rules:_event(event) table.insert(self.events, event) end

function Rules:_score(id, points)
	local before = math.floor(self.score[id])
	self.score[id] += points
	if math.floor(self.score[id]) > before then self.seq += 1;self.reached[id] = self.seq end
end

-- A part comes off.
function Rules:_off(part)
	if self.offed[part] then return end
	self.offed[part] = true
	self.health[part] = 0
	local best, most = nil, 0
	for id, damage in self.by[part] or {} do
		if self.score[id] and (damage > most or damage == most and self.at[part][id] < self.at[part][best]) then best, most = id, damage end
	end
	if best then self:_score(best, N.bonus) end
	self:_event({ kind = "off", part = part, id = best })
end

function Rules:_burst(at) self.burstAt = math.min(self.burstAt or math.huge, at - self.startedAt) end -- (seconds from the start)
function Rules:_advance(now)
	local seconds = now - self.startedAt
	if self.phase == "FIGHT" and not self.burstAt and seconds >= N.endAt then
		self.phase = "WON"
		self:_event({ kind = "phase", phase = "WON" })
	end
	if self.phase == "FIGHT" and self.burstAt and seconds >= self.burstAt then
		self.phase = "BURST"
		self:_event({ kind = "phase", phase = "BURST" })
		self:_off("balloon") -- (brought down by its propellers: whoever did the most to it is still paid)
	end
	if self.phase == "BURST" and seconds >= self.burstAt + N.finale or self.phase == "WON" and seconds >= N.endAt + N.won then
		self.phase = "OVER"
		self:_event({ kind = "phase", phase = "OVER" })
	end
end

function Rules:enter(id, _, _)
	if self.score[id] then return end
	self.seq += 1
	self.players[id], self.score[id], self.dealt[id], self.reached[id] = true, 0, 0, self.seq
end

function Rules:leave(id, _)
	self.players[id], self.score[id], self.dealt[id], self.reached[id] = nil, nil, nil, nil
	for _, by in self.by do by[id] = nil end
end

function Rules:down(victim, killer, now)
	self:_advance(now)
	if self.phase ~= "OVER" and killer ~= victim and self.score[killer] then self:_score(killer, N.takedown) end
end

-- { dealt = the points' worth of the hit, off = it took the part off, inner = it was the balloon }
function Rules:damage(id, part, amount, now)
	self:_advance(now)
	local inner = part == "balloon"
	local result = { dealt = 0, off = false, inner = inner }
	local health = self.health[part]
	if not self.score[id] or not (amount > 0) or self.phase ~= "FIGHT" or not health or health <= 0 or inner and not self.holed then return result end
	local times = inner and N.double or 1
	local dealt = math.min(amount * times, health)
	self.health[part] = health - dealt
	self.by[part], self.at[part] = self.by[part] or {}, self.at[part] or {}
	self.seq += 1
	self.by[part][id], self.at[part][id] = (self.by[part][id] or 0) + dealt, self.seq
	self.dealt[id] += dealt
	self:_score(id, dealt)
	result.dealt = dealt
	if self.why[id] ~= "torn" then self.why[id] = inner and "weak" or self.why[id] or "dent" end -- (what the points are for, on the screen)
	if self.health[part] <= 0 then
		result.off, self.why[id] = true, "torn"
		if string.sub(part, 1, 5) == "plate" then self.holed = true end
		if inner then self:_burst(now);self:_advance(now)
		else
			self:_off(part)
			if self.offed.prop1 and self.offed.prop2 then self:_burst(now + N.fallSeconds) end
		end
	end
	return result
end

function Rules:tick(now, _) self:_advance(now) end

function Rules:take()
	local events = self.events
	self.events = {}
	return events
end

function Rules:points()
	local points = {}
	for id, score in self.score do points[id] = math.floor(score) end
	return points
end

function Rules:standing()
	local ids = {}
	for id in self.players do table.insert(ids, id) end
	table.sort(ids, function(a, b)
		local x, y = math.floor(self.score[a]), math.floor(self.score[b])
		if x ~= y then return x > y end
		return self.reached[a] < self.reached[b]
	end)
	return ids
end

-- The first `n` with any points, for the names on the blimp's side.
function Rules:top(n)
	local top = {}
	for _, id in self:standing() do
		if #top >= n or self.score[id] < 1 then break end
		table.insert(top, id)
	end
	return top
end

function Rules:result()
	if self.phase ~= "OVER" then return nil end
	return { reason = self.burstAt and "burst" or "blimp", winner = self.burstAt and self:top(1)[1] or nil }
end

-- Paper for one player. "The middle player" is the middle one of those who damaged the blimp at all (bots too).
function Rules:paper(id)
	if (self.dealt[id] or 0) <= 0 then return 0 end
	local scores = {}
	for other, dealt in self.dealt do
		if dealt > 0 then table.insert(scores, self.score[other]) end
	end
	table.sort(scores)
	local middle = (scores[math.floor((#scores + 1) / 2)] + scores[math.ceil((#scores + 1) / 2)]) / 2
	local times = self.score[id] / middle
	local paper = times <= 1 and N.paperMiddle * times or N.paperMiddle + (N.paperMost - N.paperMiddle) * (times - 1) / (N.paperMostAt - 1)
	return math.floor(math.min(paper, N.paperMost) + .5)
end

-- The guns that fire now. muzzles[gun] = { position, facing }: a gun only sees what is in front of it. The server applies the hits.
function Rules:shots(now, planes, muzzles)
	self:_advance(now)
	local shots = {}
	if self.phase ~= "FIGHT" then return shots end
	for i = 1, N.guns do
		local gun = "gun" .. i
		local weapon, muzzle = N.weapons[(i - 1) % #N.weapons + 1], muzzles[gun]
		if muzzle and self.health[gun] > 0 and now >= (self.readyAt[gun] or 0) - 1e-6 then
			local target, nearest = nil, math.huge
			for id, plane in planes do
				local way = plane.position - muzzle.position
				local far = way.Magnitude
				if plane.flying and far <= weapon.to and far < nearest and way:Dot(muzzle.facing) > 0 then target, nearest = id, far end
			end
			if target then
				self.readyAt[gun] = now + weapon.every
				for _ = 1, weapon.burst do
					table.insert(shots, { gun = gun, weapon = weapon.id, target = target, hit = self.random:NextNumber() < weapon.chance, damage = weapon.damage })
				end
			end
		end
	end
	return shots
end

-- Where it is `seconds` after the start with `lost` (0 to 1) of the propellers gone, so every screen can draw it by the clock.
-- yaw: for CFrame.Angles(0, yaw, 0), nose along the way it flies.
function Rules.course(seconds, lost)
	local turn = seconds / N.lapSeconds * 2 * math.pi
	local x, z = N.ovalX * math.cos(turn), N.ovalZ * math.sin(turn)
	local yaw = math.atan2(N.ovalX * math.sin(turn), -N.ovalZ * math.cos(turn))
	return { x = x, y = N.high - (N.high - N.low) * lost, z = z, yaw = yaw }
end

function Rules:_lost()
	return 1 - (self.health.prop1 + self.health.prop2) / (self.max.prop1 + self.max.prop2)
end

function Rules:place(now) return Rules.course(now - self.startedAt, self:_lost()) end

-- health: each part's share left, 0 to 1. burstAt: seconds from the start, once it is coming down.
function Rules:snapshot(now)
	local health, top = {}, {}
	for part, left in self.health do health[part] = left / self.max[part] end
	for i, id in self:top(3) do top[i] = { id = id, points = math.floor(self.score[id]) } end
	return { phase = self.phase, startedAt = self.startedAt, left = math.max(self.startedAt + (self.burstAt or N.endAt) - now, 0), burstAt = self.burstAt, lost = self:_lost(), health = health, top = top }
end

return Rules
