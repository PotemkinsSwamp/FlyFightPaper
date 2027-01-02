-- Gold Rush, Gun Game with whole planes (docs/plan/COME-BACK-TOMORROW-PLAN.md). Everybody for themselves: a takedown moves you one
-- plane on, being rammed one back, and the golden 15th plane wins with a ram. Pure: the server flies it, the clock comes in from outside.
local Rules = {}
Rules.__index = Rules

Rules.NUMBERS = table.freeze({
	bell_seconds = 900, -- the school bell: there is no other timer
	bell_ram_steps = 3, -- what the ram that ends a match after the bell is worth
	ram_back = 1, -- planes lost by being rammed
	dash_speed = 2.7, dash_seconds = .9, dash_every = 4, -- the golden ram's gold boost: times its speed, how long, and from one press to the next (the best booster is 1.5 times for 5 seconds)
	both_seconds = .5, -- two planes going down this close together went down in the same ram
})

local function plane(body, nose, wings, tail, mounts, booster)
	return table.freeze({ body = body, nose = nose, wings = wings, tail = tail, weapon_mounts = table.freeze(mounts), utility = booster })
end
-- The fifteen, in order.
Rules.PLANES = table.freeze({
	plane("body_standard", "nose_0", "wings_0", "tail_0", { "pellet", "pellet", false, false }), -- All-rounder
	plane("body_slim", "nose_1", "wings_1", "tail_0", { "popper", "pellet", false }, "boost_band"), -- Hit and run
	plane("body_heavy", "nose_2", "wings_0", "tail_5", { "paperclip", "popper", false }), -- Fortress
	plane("body_standard", "nose_4", "wings_5", "tail_4", { "rubber", "rubber", false, false }), -- Dancer
	plane("body_slim_mk2", "nose_3", "wings_1", "tail_2", { "staple", "staple", false }, "boost_spool"), -- Chaser
	plane("body_heavy_mk2", "nose_2", "wings_4", "tail_0", { "crayon", "thumbtack", false }), -- Bomber
	plane("body_slim", "nose_1", "wings_3", "tail_1", { "popper", "spitball", false }, "boost_band"), -- Trickster
	plane("body_standard_mk2", "nose_4", "wings_3", "tail_3", { "thumbtack", "thumbtack", false, false }), -- Duelist
	plane("body_heavy", "nose_3", "wings_3", "tail_3", { "rubber", "rubber", "rubber" }), -- Shredder
	plane("body_standard", "nose_0", "wings_0", "tail_2", { "paperclip", "paperclip", false, false }), -- Sniper
	plane("body_standard_mk2", "nose_5", "wings_2", "tail_5", { "eraser", "rubber", false, false }), -- Hunter
	plane("body_slim_mk2", "nose_3", "wings_1", "tail_1", { "thumbtack", false, false }, "boost_twin"), -- Rocket
	plane("body_heavy_mk2", "nose_2", "wings_2", "tail_0", { "crayon", "crayon", false }), -- Double crayon
	plane("body_standard", "nose_4", "wings_1", "tail_2", { "pencil", false, false, false }), -- One shot
	plane("body_heavy", "nose_4", "wings_5", "tail_2", { false, false, false }, "boost_twin"), -- The golden ram: strong and still quick to turn; the rocket is only its look, it has the gold boost
})
-- What they are called on the screen ("Next: Bomber"), in the same order.
Rules.NAMES = table.freeze({ "All-rounder", "Hit and run", "Fortress", "Dancer", "Chaser", "Bomber", "Trickster", "Duelist", "Shredder", "Sniper", "Hunter", "Rocket", "Double crayon", "One shot", "The golden ram" })
local GOLD = #Rules.PLANES

-- A ram's two noses, which of them hit: `looks` are the planes' noses, `to` the way from the first plane to the second, `closing` the second's
-- speed seen from the first. A ram is often told a moment late, after the two have crossed (they fly on through each other): then `to` is put
-- back to just before they met, or in a head-on each would count as hit from behind.
function Rules.noses(look, otherLook, to, closing)
	local past = to:Dot(closing)
	if past > 0 then to -= closing * (past / closing:Dot(closing)) + closing.Unit * 20 end
	if to.Magnitude < .01 then return false, false end
	return look:Dot(to.Unit) > .6, otherLook:Dot(-to.Unit) > .6
end

function Rules.new(options)
	local self = setmetatable({ bellAt = options.now + Rules.NUMBERS.bell_seconds, step = {}, reached = {}, rammed = {}, rams = {}, fell = {}, events = {}, count = 0 }, Rules)
	for _, id in options.ids or {} do self:_set(id, 1) end
	return self
end

-- `reached` counts up, so at the same step whoever got there first stays ahead.
function Rules:_set(id, step)
	self.count += 1
	self.step[id], self.reached[id] = step, self.count
end

function Rules:_move(id, by)
	local step = math.max(1, self.step[id] + by)
	if step ~= self.step[id] then self:_set(id, step) end
end

function Rules:_fold(id)
	if self.step[id] >= GOLD then return end
	self:_move(id, 1)
	table.insert(self.events, { kind = "fold", id = id, step = self.step[id] })
end

-- Joins late: as far as whoever is furthest back.
function Rules:enter(id, _, _)
	if self.over or self.step[id] then return end
	local last
	for _, step in self.step do last = math.min(last or step, step) end
	self:_set(id, last or 1)
end

function Rules:leave(id)
	if self.over then return end
	self.step[id], self.reached[id] = nil, nil
end

function Rules:down(victim, killer, now, _, ram)
	if self.over or not self.step[victim] then return end
	if killer == victim or not self.step[killer] then killer = nil end
	self.fell[victim] = now
	if ram then -- judged in `tick`: head-on, both planes are reported one after the other
		table.insert(self.rams, { victim = victim, killer = killer, now = now, golden = killer and self.step[killer] == GOLD })
	elseif killer and now < self.bellAt then -- (after the bell nobody has weapons)
		self:_fold(killer)
	end
end

function Rules:tick(now, _)
	if self.over then return end
	if not self.bell and now >= self.bellAt then
		self.bell = true
		table.insert(self.events, { kind = "bell" })
	end
	local early, last, golden, lastAt = {}, {}, {}, nil
	for _, ram in self.rams do
		if ram.now < self.bellAt then
			table.insert(early, ram)
			if ram.golden and self.step[ram.killer] then table.insert(golden, ram.killer) end
		elseif ram.killer and self.step[ram.killer] and ram.now <= (lastAt or ram.now) then -- the first ram after the bell
			lastAt = ram.now
			table.insert(last, ram)
		end
	end
	self.rams = {}
	-- Whoever rams and goes down with it keeps the plane they had: no step on, no step back (Alan 2027-01-01).
	local both = {}
	for _, ram in early do
		if ram.killer and self.fell[ram.killer] and math.abs(ram.now - self.fell[ram.killer]) <= Rules.NUMBERS.both_seconds then both[ram.killer] = true end
	end
	-- All the steps back before all the steps on, so the order of two reports changes nothing.
	for _, ram in early do
		if self.step[ram.victim] and not both[ram.victim] and not table.find(golden, ram.victim) then self:_move(ram.victim, -Rules.NUMBERS.ram_back) end
	end
	for _, ram in early do
		if self.step[ram.killer] and not both[ram.killer] then self:_fold(ram.killer) end
	end
	-- ponytail: two golden planes ramming each other head-on: whoever got to gold first wins
	if #golden > 0 then
		for _, id in golden do self.rammed[id] = true end
		self:_over("ram")
	elseif #last > 0 then
		-- ponytail: the rammed plane still goes back one, and a score can pass 15 here
		for _, ram in last do
			if self.step[ram.victim] then self:_move(ram.victim, -Rules.NUMBERS.ram_back) end
		end
		for _, ram in last do
			self:_move(ram.killer, Rules.NUMBERS.bell_ram_steps)
			self.rammed[ram.killer] = true
		end
		self:_over("bell") -- ponytail: both rammers level on top: whoever got to that step first
	end
end

function Rules:_over(reason)
	self.over = { reason = reason, winner = self:standing()[1] }
end

function Rules:take()
	local events = self.events
	self.events = {}
	return events
end

function Rules:points()
	return table.clone(self.step)
end

function Rules:standing()
	local ids = {}
	for id in self.step do table.insert(ids, id) end
	table.sort(ids, function(a, b)
		if self.step[a] ~= self.step[b] then return self.step[a] > self.step[b] end
		if self.rammed[a] ~= self.rammed[b] then return self.rammed[a] == true end
		return self.reached[a] < self.reached[b]
	end)
	return ids
end

function Rules:result()
	return self.over
end

function Rules:golden(id)
	return self.step[id] ~= nil and (self.bell == true or self.step[id] >= GOLD)
end

-- A fresh copy of the plane this pilot flies now.
function Rules:plane(id)
	if not self.step[id] then return nil end
	local loadout = table.clone(Rules.PLANES[if self.bell then GOLD else self.step[id]])
	loadout.weapon_mounts = table.clone(loadout.weapon_mounts)
	return loadout
end

function Rules:snapshot(now)
	local order, gold = self:standing(), {}
	for _, id in order do
		if self:golden(id) then table.insert(gold, id) end
	end
	return { leader = order[1], score = order[1] and self.step[order[1]], gold = gold, bell_seconds = math.max(0, self.bellAt - now) }
end

return Rules
