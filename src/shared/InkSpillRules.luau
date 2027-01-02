-- Ink Spill (docs/plan/COME-BACK-TOMORROW-PLAN.md, "Ink Spill, how it plays"): two rounds, one plane starts inky, whoever it takes down
-- turns inky too, most points wins. Pure: the clock and the Random come in from outside.
-- Phases: ROUND -> PAUSE -> ROUND -> OVER.
local Rules = {}
Rules.__index = Rules

Rules.NUMBERS = table.freeze({
	rounds = 2,
	round_seconds = 210,
	pause_seconds = 8, -- ponytail: the plan gives no length
	inky = 1, -- how many begin a round inky (Alan 2027-01-01: one, and it spreads from there)
	clean_seconds = 10, -- each full stretch of this long clean...
	clean_points = 10, -- ...pays this
	survivor_points = 400, -- clean at the bell (Alan 2027-01-01: one round survived is about first place, two are surely first)
	last_points = 150, -- nobody clean at the bell: the last one to go inky
	ink_points = 100,
	stop_points = 50, -- a clean plane takes down an inky one
	desk_seconds = 6, -- in the hangar at most, once repaired: nobody sits the ink out there
	few = 3, -- this many clean or fewer get outlined
	ink_speed = .92, ink_health = .85, -- an inky plane against itself clean (Alan 2027-01-02: "slightly a tiny bit slower", "less health, just a little bit")
	join_clean_seconds = 20, -- ponytail: a joiner this early in a round is still clean, later inky
})
local N = Rules.NUMBERS
-- An inky plane shoots a Point Popper and nothing else: it reaches a clean plane only from close by (Alan 2027-01-02). One each, on the first
-- mount (the one that takes it on every body).
function Rules.inkLoadout(own)
	local made = table.clone(own)
	made.weapon_mounts = {}
	for i in own.weapon_mounts do made.weapon_mounts[i] = i == 1 and "popper" end
	return made
end

function Rules.new(options)
	local self = setmetatable({ random = options.random, ids = {}, inky = {}, score = {}, inked = {}, at = {}, since = {}, turned = {},
		began = {}, events = {}, round = 0, why = {}, survived = {} }, Rules)
	for _, id in options.ids do self:_add(id) end
	self:_start(options.now)
	return self
end

function Rules:_add(id)
	table.insert(self.ids, id)
	self.inky[id], self.score[id], self.inked[id], self.at[id], self.survived[id] = false, 0, 0, 0, 0
end

function Rules:_event(kind, fields)
	fields = fields or {}
	fields.kind = kind
	table.insert(self.events, fields)
end

function Rules:_list(inky)
	local list = {}
	for _, id in self.ids do
		if self.inky[id] == inky then table.insert(list, id) end
	end
	return list
end

function Rules:_give(id, points, now, why)
	self.why[id] = why
	self.score[id] += points
	self.at[id] = now
end

-- Pays a clean plane the full stretches it has flown up to `now`.
function Rules:_settle(id, now)
	while self.since[id] + N.clean_seconds <= now do
		self.since[id] += N.clean_seconds
		self:_give(id, N.clean_points, self.since[id], "clean")
	end
end

function Rules:_start(now)
	self.phase, self.round, self.startedAt, self.untilAt = "ROUND", self.round + 1, now, now + N.round_seconds
	self.few, self.last, self.lastInked, self.turned = false, false, nil, {}
	local need = N.inky
	local pool = {}
	for _, id in self.ids do
		self.inky[id], self.since[id] = false, now
		if not self.began[id] then table.insert(pool, id) end
	end
	if #pool < need then pool = table.clone(self.ids) end
	self.began = {}
	for _ = 1, math.min(need, #pool) do
		local id = table.remove(pool, self.random:NextInteger(1, #pool))
		self.inky[id], self.began[id] = true, true
	end
	self:_event("round", { round = self.round, ids = self:_list(true) })
end

function Rules:enter(id, _, now)
	if self.phase == "OVER" or self.inky[id] ~= nil then return end
	self:_add(id)
	self.since[id] = now
	self.inky[id] = self.phase == "ROUND" and now - self.startedAt >= N.join_clean_seconds
end

function Rules:leave(id, now)
	local was = self.inky[id]
	if was == nil then return end
	table.remove(self.ids, table.find(self.ids, id))
	self.inky[id], self.score[id], self.inked[id], self.at[id], self.since[id], self.began[id], self.survived[id] = nil, nil, nil, nil, nil, nil, nil
	if self.phase ~= "ROUND" or not was or #self:_list(true) > 0 then return end
	local clean = self:_list(false)
	-- ponytail: with one clean plane and no inky one left, the round just runs to the bell
	if #clean > 1 then self:_ink(clean[self.random:NextInteger(1, #clean)], nil, math.min(now, self.untilAt)) end
end

function Rules:_ink(id, by, now)
	self:_settle(id, now)
	self.inky[id], self.turned[id] = true, now
	self:_event("inked", { id = id, by = by })
end

-- The round's end is judged in `tick`, so both halves of a ram count.
function Rules:down(victim, killer, now, _, ram)
	if self.phase ~= "ROUND" or now >= self.untilAt or self.inky[victim] == nil then return end
	if killer == victim or self.inky[killer] == nil then killer = nil end -- ponytail: a killer who has left counts as a crash
	if self.inky[victim] then
		-- (a ram: the killer may have turned inky a moment ago by this same hit)
		if killer and (not self.inky[killer] or ram and self.turned[killer] == now) then self:_give(killer, N.stop_points, now, "wiped") end
	elseif not killer or self.inky[killer] then
		self:_ink(victim, killer, now)
		self.lastInked = victim
		if killer then
			self.inked[killer] += 1
			self:_give(killer, N.ink_points, now, "inked")
		end
	end
end

-- planes: whoever isn't flying (at the desk) earns no clean time meanwhile.
function Rules:tick(now, planes)
	local passed = now - (self.tickedAt or now)
	self.tickedAt = now
	if self.phase == "PAUSE" and now >= self.untilAt then self:_start(now) end
	if self.phase ~= "ROUND" then return end
	local at = math.min(now, self.untilAt)
	local clean = self:_list(false)
	for _, id in clean do
		if planes and not (planes[id] and planes[id].flying) then self.since[id] += passed end
		self:_settle(id, at)
	end
	if now >= self.untilAt or #clean == 0 then
		self:_end(clean, at, now)
		return
	end
	if #clean <= N.few and not self.few then
		self.few = true
		self:_event("few", { ids = table.clone(clean) })
	end
	if #clean == 1 and not self.last then
		self.last = true
		self:_event("last", { id = clean[1] })
	end
end

function Rules:_end(clean, at, now)
	-- ponytail: if the last clean plane leaves, the one inked before it still counts as the last to go inky
	local survivors = #clean > 0 and clean or self.inky[self.lastInked] and { self.lastInked } or {}
	for _, id in survivors do
		if #clean > 0 then
			self.survived[id] += 1
			self:_give(id, N.survivor_points, at, "spotless")
		else
			self:_give(id, N.last_points, at, "clean")
		end
	end
	self:_event("roundEnd", { round = self.round, ids = table.clone(survivors) })
	if self.round < N.rounds then
		self.phase, self.untilAt = "PAUSE", now + N.pause_seconds
	else
		self.phase, self.untilAt, self.winner = "OVER", nil, self:standing()[1]
		self:_event("over", { id = self.winner })
	end
end

function Rules:take()
	local events = self.events
	self.events = {}
	return events
end

function Rules:points()
	return table.clone(self.score)
end

-- Clean to the end of every round first; then most points; then more planes inked; then who got there first (ponytail: still level, who joined first).
function Rules:standing()
	local order, seat = table.clone(self.ids), {}
	for i, id in self.ids do seat[id] = i end
	table.sort(order, function(a, b)
		local all, every = self.survived[a] >= N.rounds, self.survived[b] >= N.rounds
		if all ~= every then return all end
		if self.score[a] ~= self.score[b] then return self.score[a] > self.score[b] end
		if self.inked[a] ~= self.inked[b] then return self.inked[a] > self.inked[b] end
		if self.at[a] ~= self.at[b] then return self.at[a] < self.at[b] end
		return seat[a] < seat[b]
	end)
	return order
end

function Rules:result()
	if self.phase ~= "OVER" then return nil end
	return { reason = "rounds", winner = self.winner }
end

function Rules:side(id)
	return self.inky[id] and "ink" or "clean"
end

function Rules:canHurt(a, b)
	local one, two = self.inky[a], self.inky[b]
	return self.phase == "ROUND" and one ~= nil and two ~= nil and one ~= two
end

function Rules:prey(id)
	local list = {}
	for _, other in self.ids do
		if self:canHurt(id, other) then table.insert(list, other) end
	end
	return list
end

function Rules:snapshot(now)
	local clean = self:_list(false)
	return { phase = self.phase, round = self.round, left = self.untilAt and math.max(0, self.untilAt - now) or 0, inky = self:_list(true),
		clean = #clean, outlined = self.phase == "ROUND" and #clean <= N.few and clean or {}, order = self:standing(), points = self:points() }
end

return Rules
