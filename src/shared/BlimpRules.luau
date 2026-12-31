-- The cardboard blimp (docs/plan/COME-BACK-TOMORROW-PLAN.md, "The cardboard blimp"): everybody for themselves, the most points from
-- damage to the blimp wins. Its phases, parts, points, guns and course. Pure: the server flies it, the clock and the Random come from outside.
-- Phases: ENTER -> ARMOR (plates and guns) -> MOTOR (propellers) -> BALLOON -> BURST -> over.
local Rules = {}
Rules.__index = Rules

Rules.NUMBERS = table.freeze({
	armorAt = 40, motorAt = 140, balloonAt = 240, burstAt = 340, overAt = 360, -- seconds from the start
	plates = 8, guns = 6, -- guns 1 to 3 on the left, 4 to 6 on the right
	healthSeconds = 100, -- all plates, both propellers and the balloon each hold this many seconds of the room's damage
	floorShare = .25, -- an idle room is never measured below this share of the expected rate
	gunSeconds = 12, -- ponytail: the plan gives no gun health
	double = 2, -- what a hit on the balloon counts
	bonus = 150, -- most damage to a part that comes off (ponytail: the plan gives no number)
	takedown = 25, -- taking a rival down
	paperMiddle = 240, paperMost = 1000, paperMostAt = 4, -- the middle player; four times their points gets the most
	high = 450, low = 340, -- studs up: before the propellers break, and with both broken
	-- ponytail: the plan gives no oval; half widths in x and z, one lap a match, round the room's middle at 0, 0
	ovalX = 800, ovalZ = 550, lapSeconds = 360,
	-- A side's guns in order: how far they reach, what a hit takes, how often, how many at once, how often one hits.
	weapons = table.freeze({
		table.freeze({ id = "pencil", from = 0, to = 150, damage = 40, every = 5, burst = 1, chance = .35 }), -- ponytail: chance
		table.freeze({ id = "staple", from = 100, to = 300, damage = 3, every = 1.5, burst = 3, chance = .3 }), -- ponytail: chance
		table.freeze({ id = "paperclip", from = 250, to = 600, damage = 12, every = 2, burst = 1, chance = 1 / 7 }),
	}),
})
local N = Rules.NUMBERS
local PHASES = { { "ARMOR", N.armorAt }, { "MOTOR", N.motorAt }, { "BALLOON", N.balloonAt }, { "BURST", N.burstAt }, { "OVER", N.overAt } }

-- options: { now, random, ids, skill = the damage a second this room is expected to do }
function Rules.new(options)
	local skill = math.max(options.skill or 0, 1)
	local self = setmetatable({ startedAt = options.now, random = options.random, skill = skill, phase = "ENTER", nextPhase = 1,
		health = {}, max = {}, by = {}, at = {}, offed = {}, players = {}, score = {}, dealt = {}, reached = {}, seq = 0,
		armorDamage = 0, rate = 0, holed = false, readyAt = {}, events = {} }, Rules)
	for i = 1, N.plates do self:_part("plate" .. i, skill * N.healthSeconds / N.plates) end
	for i = 1, N.guns do self:_part("gun" .. i, skill * N.gunSeconds) end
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

-- A part comes off. `fell`: by itself, so no bonus.
function Rules:_off(part, fell)
	if self.offed[part] then return end
	self.offed[part] = true
	if part ~= "balloon" then self.health[part] = 0 end
	local best, most = nil, 0
	for id, damage in self.by[part] or {} do
		if self.score[id] and (damage > most or damage == most and self.at[part][id] < self.at[part][best]) then best, most = id, damage end
	end
	if best and not fell then self:_score(best, N.bonus) end
	self:_event({ kind = "off", part = part, id = best, fell = fell })
end

function Rules:_advance(now)
	while PHASES[self.nextPhase] and now - self.startedAt >= PHASES[self.nextPhase][2] do
		local phase = PHASES[self.nextPhase][1]
		self.nextPhase += 1
		self.phase = phase
		self:_event({ kind = "phase", phase = phase })
		if phase == "MOTOR" then
			self.rate = math.max(self.armorDamage / (N.motorAt - N.armorAt), self.skill * N.floorShare)
			for i = 1, 2 do self:_part("prop" .. i, self.rate * N.healthSeconds / 2) end
		elseif phase == "BALLOON" then
			self:_part("balloon", self.rate * N.healthSeconds * N.double) -- ponytail: hits through a hole before this don't wear it down
			for i = 1, N.plates do self:_off("plate" .. i, true) end
			for i = 1, N.guns do self:_off("gun" .. i, true) end
		elseif phase == "BURST" then
			self:_off("balloon", false) -- ponytail: bursting by itself still pays whoever did the most to it
			self.health.balloon = 0
		end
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
	if not self.score[id] or not (amount > 0) or self.phase == "ENTER" or self.phase == "BURST" or self.phase == "OVER" then return result end
	local health, taken, dealt = self.health[part], 0, 0
	if inner then
		if not (self.holed or self.phase == "BALLOON") then return result end
		taken, dealt = amount, amount * N.double -- still counts when it is beaten early
		if health then self.health.balloon = math.max(health - dealt, 0) end
	else
		if not health or health <= 0 then return result end
		taken = math.min(amount, health)
		dealt, self.health[part] = taken, health - taken
	end
	if self.phase == "ARMOR" then self.armorDamage += taken end
	self.by[part], self.at[part] = self.by[part] or {}, self.at[part] or {}
	self.seq += 1
	self.by[part][id], self.at[part][id] = (self.by[part][id] or 0) + taken, self.seq
	self.dealt[id] += dealt
	self:_score(id, dealt)
	result.dealt = dealt
	if self.health[part] and self.health[part] <= 0 and not self.offed[part] then
		result.off = true
		if string.sub(part, 1, 5) == "plate" then self.holed = true end
		self:_off(part, false)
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
	return { reason = "burst", winner = self:top(1)[1] }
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
	if self.phase ~= "ARMOR" and self.phase ~= "MOTOR" then return shots end
	for i = 1, N.guns do
		local gun = "gun" .. i
		local weapon, muzzle = N.weapons[(i - 1) % #N.weapons + 1], muzzles[gun]
		if muzzle and self.health[gun] > 0 and now >= (self.readyAt[gun] or 0) - 1e-6 then
			local target, nearest = nil, math.huge
			for id, plane in planes do
				local way = plane.position - muzzle.position
				local far = way.Magnitude
				if plane.flying and far >= weapon.from and far <= weapon.to and far < nearest and way:Dot(muzzle.facing) > 0 then target, nearest = id, far end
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
	if not self.max.prop1 then return 0 end
	return 1 - (self.health.prop1 + self.health.prop2) / (self.max.prop1 + self.max.prop2)
end

function Rules:place(now) return Rules.course(now - self.startedAt, self:_lost()) end

-- health: each part's share left, 0 to 1 (a part not open yet isn't listed).
function Rules:snapshot(now)
	local health, top = {}, {}
	for part, left in self.health do health[part] = left / self.max[part] end
	for i, id in self:top(3) do top[i] = { id = id, points = math.floor(self.score[id]) } end
	return { phase = self.phase, startedAt = self.startedAt, left = math.max(self.startedAt + N.overAt - now, 0), lost = self:_lost(), health = health, top = top }
end

return Rules
