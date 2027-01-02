-- Steal the Homework (docs/plan/COME-BACK-TOMORROW-PLAN.md): one homework in the middle, each team flies it to its own desk; more
-- hand-ins after 6 minutes wins. Pure: the server flies it, the clock comes in from outside.
-- The homework is "MIDDLE", "CARRIED" or "DROPPED".
local Rules = {}
Rules.__index = Rules

Rules.NUMBERS = table.freeze({
	match_seconds = 360,
	overtime_seconds = 120, -- level at the bell: the next hand-in wins, this long at most
	grab_studs = 30, -- the path flown passes this close to the homework
	desk_studs = 60, -- and this close to the own team's desk
	near_studs = 150, -- a guard is this close to the carrier
	just_hit_seconds = 5,
	back_after_handin_seconds = 3,
	dropped_seconds = 15, -- untouched this long, it goes back to the middle
	way_speed = 98.6, -- studs of the way home that count as one second of it
	speed_factor = .93, -- the banner slows its plane to this share of its own speed (Alan 2027-01-01: .85 and a cap felt "like it's dragging me")
	boost = false, -- no Boost while carrying
	guards = 2, hunters = 4, grabbers = 3, -- bots: guards and hunters while carried, grabbers a team when nobody has it
	handin_points = 300,
	carry_points = 10, -- for every second of the way (by distance: flying slowly pays no more)
	near_points = 4, -- the same way, for a guard
	guard_points = 150, -- a takedown while near the carrier, or of somebody who just hit them
	stop_points = 150, -- taking down the enemy's carrier
	takedown_points = 40, -- any other
})
local N = Rules.NUMBERS
local OTHER = { red = "blue", blue = "red" }
local TEAMS = { "red", "blue" }

-- How close the straight path from a to b comes to point.
local function passes(a, b, point)
	local path = b - a
	local length = path:Dot(path)
	local share = length > 0 and math.clamp((point - a):Dot(path) / length, 0, 1) or 0
	return (a + path * share - point).Magnitude
end

-- options: { now, ids, teams = {[id] = "red" | "blue"}, middle = Vector3, desks = { red = Vector3, blue = Vector3 } }
function Rules.new(options)
	local self = setmetatable({ middle = options.middle, desks = options.desks, state = "MIDDLE", endsAt = options.now + N.match_seconds,
		tickedAt = options.now, ids = {}, team = {}, score = {}, reached = {}, seen = {}, hurt = {}, events = {},
		handed = { red = 0, blue = 0 }, sum = { red = 0, blue = 0 }, best = {}, why = {} }, Rules)
	self:_resetBest()
	for _, id in options.ids do self:enter(id, options.teams[id], options.now) end
	return self
end

function Rules:enter(id, team, now)
	if self.over or self.team[id] or not OTHER[team] then return end
	self.team[id], self.score[id], self.reached[id] = team, 0, now
	table.insert(self.ids, id)
end

-- Their points stay in the team's total.
function Rules:leave(id, now)
	if not self.team[id] then return end
	if self.holder == id and not self.over then self:_drop(self.seen[id] or self.middle, now) end
	table.remove(self.ids, table.find(self.ids, id))
	self.team[id], self.score[id], self.reached[id], self.seen[id], self.hurt[id] = nil, nil, nil, nil, nil
end

function Rules:_emit(kind, fields)
	local event = fields or {}
	event.kind = kind
	table.insert(self.events, event)
end

-- why: what the points were for, read by the screens' pop-up (DayModes takes it); the trickle for the way never covers a real one.
function Rules:_give(id, points, now, why)
	if why ~= "carried" and why ~= "escort" or not self.why[id] then self.why[id] = why end
	self.score[id] += points
	self.sum[self.team[id]] += points
	self.reached[id] = now
end

function Rules:_resetBest()
	for _, team in TEAMS do self.best[team] = (self.desks[team] - self.middle).Magnitude end
end

function Rules:_middle()
	self.state, self.holder, self.at = "MIDDLE", nil, nil
	self:_resetBest()
end

function Rules:_drop(position, now)
	local id = self.holder
	self.state, self.holder, self.at, self.droppedAt = "DROPPED", nil, position, now
	self:_emit("dropped", { id = id, team = self.team[id], position = position })
end

-- The server moves a dropped homework out of a wall.
function Rules:place(position)
	if self.state == "DROPPED" then self.at = position end
end

function Rules:carrier() return self.holder end

-- The carrier's top speed.
function Rules:speed(ownSpeed) return ownSpeed * N.speed_factor end

-- Where the homework is.
function Rules:spot()
	if self.state == "CARRIED" then return self.seen[self.holder] or self.middle end
	return self.at or self.middle
end

function Rules:hit(attacker, victim, now)
	if victim == self.holder and self.team[attacker] and self.team[attacker] ~= self.team[victim] then self.hurt[attacker] = now end
end

function Rules:down(victim, killer, now, position)
	if self.over or not self.team[victim] then return end
	local team = self.team[killer]
	if team and team ~= self.team[victim] then
		local carrier, points, why = self.holder, N.takedown_points, "cleared"
		if victim == carrier then
			points, why = N.stop_points, "stopped"
			self:_emit("stopped", { id = killer, victim = victim })
		elseif killer ~= carrier then -- ponytail: the carrier is not its own guard; its takedowns are ordinary ones
			local hurt, at = self.hurt[victim], self.seen[killer]
			local near = carrier and self.team[carrier] == team and at and self.seen[carrier]
				and (at - self.seen[carrier]).Magnitude <= N.near_studs
			if near or hurt and now - hurt <= N.just_hit_seconds then
				points, why = N.guard_points, "guarded"
				self:_emit("guarded", { id = killer, victim = victim })
			end
		end
		self:_give(killer, points, now, why)
	end
	self.hurt[victim] = nil
	if victim == self.holder then self:_drop(position, now) end
end

function Rules:_over(reason, team)
	self.over = { reason = reason, team = team }
end

function Rules:tick(now, planes)
	if self.over then return end
	self.tickedAt = now
	for _, id in self.ids do
		if planes[id] then self.seen[id] = planes[id].position end
	end
	if self.backAt and now >= self.backAt then
		self.backAt = nil
		self:_emit("back")
	elseif self.state == "DROPPED" and now - self.droppedAt >= N.dropped_seconds then
		self:_middle()
		self:_emit("back")
	end
	if self.state == "CARRIED" then
		local id = self.holder
		local team, plane = self.team[id], planes[id]
		if plane and not plane.flying then -- at a desk with it: it stays outside (Alan 2027-01-01: nobody hides with it in their hangar)
			self:_drop(plane.last or plane.position, now)
		elseif plane then
			-- Pays only while closer to the desk than it has been since the middle, or friends would fly circles with it.
			local closer, way = {}, 0
			for _, side in TEAMS do
				local distance = (self.desks[side] - plane.position).Magnitude
				closer[side] = distance < self.best[side]
				if side == team and closer[side] then way = (self.best[side] - distance) / N.way_speed end
				if closer[side] then self.best[side] = distance end
			end
			if closer[team] then
				self:_give(id, N.carry_points * way, now, "carried")
				for _, other in self.ids do
					local guard = planes[other]
					if other ~= id and self.team[other] == team and guard and guard.flying
						and (guard.position - plane.position).Magnitude <= N.near_studs then
						self:_give(other, N.near_points * way, now, "escort")
					end
				end
			end
			if passes(plane.last, plane.position, self.desks[team]) <= N.desk_studs then
				self.handed[team] += 1
				self:_give(id, N.handin_points, now, "handed")
				self:_middle()
				self.backAt = now + N.back_after_handin_seconds
				self:_emit("handed", { id = id, team = team, score = self.handed[team] })
				if self.overtimeEnds then self:_over("overtime", team) end
			end
		end
	elseif not self.backAt then
		local spot = self:spot()
		for _, id in self.ids do
			local plane = planes[id]
			if plane and plane.flying and passes(plane.last, plane.position, spot) <= N.grab_studs then
				self.state, self.holder, self.at = "CARRIED", id, nil
				self:_emit("grabbed", { id = id, team = self.team[id] })
				break
			end
		end
	end
	if self.over then return end
	local red, blue = self.handed.red, self.handed.blue
	if self.overtimeEnds then
		if now >= self.overtimeEnds then
			local more = self:_points(self.sum.red) - self:_points(self.sum.blue)
			if more == 0 then self:_over("draw") else self:_over("points", more > 0 and "red" or "blue") end
		end
	elseif now >= self.endsAt then
		if red ~= blue then
			self:_over("time", red > blue and "red" or "blue")
		else
			self.overtimeEnds = self.endsAt + N.overtime_seconds
			self:_emit("overtime")
		end
	end
end

function Rules:take()
	local events = self.events
	self.events = {}
	return events
end

-- Whole numbers; the fractions are kept in `score` (the small add is for tenths that don't sum exactly).
function Rules:_points(value) return math.floor(value + 1e-6) end

function Rules:points()
	local points = {}
	for _, id in self.ids do points[id] = self:_points(self.score[id]) end
	return points
end

function Rules:standing()
	local points, ids = self:points(), table.clone(self.ids)
	table.sort(ids, function(a, b)
		if points[a] ~= points[b] then return points[a] > points[b] end
		if self.reached[a] ~= self.reached[b] then return self.reached[a] < self.reached[b] end
		return a < b
	end)
	return ids
end

function Rules:result() return self.over end

-- What a bot does: its role and where to (a position) or after whom (an id).
function Rules:role(id, planes)
	local team, carrier = self.team[id], self.holder
	if not team then return "fight" end
	if id == carrier then return "carry", self.desks[team] end
	local spot = carrier and planes[carrier] and planes[carrier].position or self:spot()
	local function among(side, count)
		local found = {}
		for _, other in self.ids do
			local plane = planes[other]
			if other ~= carrier and self.team[other] == side and plane and plane.flying then
				table.insert(found, { id = other, distance = (plane.position - spot).Magnitude })
			end
		end
		table.sort(found, function(a, b) return a.distance < b.distance end)
		for i = 1, math.min(count, #found) do
			if found[i].id == id then return true end
		end
		return false
	end
	if not carrier then
		if among(team, N.grabbers) then return "grab", spot end
	elseif team == self.team[carrier] then
		if among(team, N.guards) then return "guard", carrier end
	elseif among(team, N.hunters) then
		return "hunt", carrier
	end
	return "fight"
end

function Rules:snapshot(now)
	local spot, ends = self:spot(), self.overtimeEnds or self.endsAt
	return { state = self.state, carrier = self.holder, team = self.holder and self.team[self.holder], at = { spot.X, spot.Y, spot.Z },
		red = self.handed.red, blue = self.handed.blue, left = math.max(0, ends - now), overtime = self.overtimeEnds ~= nil,
		back = self.backAt and math.max(0, self.backAt - now) }
end

return Rules
