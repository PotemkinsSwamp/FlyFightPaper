-- Paper Grab (docs/plan/COME-BACK-TOMORROW-PLAN.md, "Paper Grab, how it plays"): two teams; a plane that is taken down leaves its ball
-- in the air, an enemy who flies through it scores a team point, a teammate saves it. Most team points at the bell. Pure: the server
-- flies it, the clock and the Random come in from outside.
local Rules = {}
Rules.__index = Rules

Rules.NUMBERS = table.freeze({
	match_seconds = 360,
	ball_seconds = 15, -- untouched this long, it drops
	catch_studs = 30, -- from the path flown to the middle of the ball
	string_most = 5, -- balls shown, and dropped, behind one plane
	burst_studs = 75, -- how far from the fallen plane a string's balls scatter
	takedown_points = 50,
	grab_points = 100,
	save_points = 75,
	chasers = 2, -- bots: this many of each team go for every ball
})
local N = Rules.NUMBERS

function Rules.new(options)
	local self = setmetatable({ random = options.random, endsAt = options.now + N.match_seconds, ids = {}, team = {}, own = {}, reached = {},
		strung = {}, downed = {}, balls = {}, score = { red = 0, blue = 0 }, events = {}, made = 0, gains = 0, why = {} }, Rules)
	for _, id in options.ids do self:enter(id, options.teams and options.teams[id], options.now) end
	return self
end

function Rules:_event(event) table.insert(self.events, event) end

-- No team given: the smaller one.
function Rules:enter(id, team, _now)
	if self.team[id] then return end
	if not team then
		local more = 0
		for _, other in self.team do more += other == "red" and 1 or -1 end
		team = more > 0 and "blue" or "red"
	end
	table.insert(self.ids, id)
	self.team[id], self.own[id], self.reached[id], self.strung[id] = team, 0, 0, 0
end

-- ponytail: a leaver's string just vanishes; balls already in the air stay, and so do the team's points.
function Rules:leave(id, _now)
	if not self.team[id] then return end
	table.remove(self.ids, table.find(self.ids, id))
	self.team[id], self.own[id], self.reached[id], self.strung[id], self.downed[id] = nil, nil, nil, nil, nil
end

-- why: what the points were for, read by the screens' pop-up (DayModes takes it).
function Rules:_gain(id, points, why)
	self.why[id] = why
	self.gains += 1
	self.own[id] += points
	self.reached[id] = self.gains
end

function Rules:_ball(team, fell, position, now)
	self.made += 1
	local ball = { id = "ball" .. self.made, team = team, fell = fell, position = position, drops = now + N.ball_seconds }
	table.insert(self.balls, ball)
	self:_event({ kind = "ball", id = fell, ball = ball.id, team = team, position = position })
end

function Rules:down(victim, killer, now, position, _ram)
	local team = self.team[victim]
	if not team or self.over or now >= self.endsAt then return end
	local strung = self.strung[victim]
	self.strung[victim], self.downed[victim] = 0, true
	if not killer or killer == victim then return end -- crashed alone: no ball, and the string's balls vanish (ponytail)
	if self.team[killer] then self:_gain(killer, N.takedown_points, "loose") end
	self:_ball(team, victim, position, now)
	if strung == 0 then return end
	self:_event({ kind = "burst", id = victim, count = strung })
	for _ = 1, strung do
		-- ponytail: scattered flat, at the height the plane fell
		local angle, far = self.random:NextNumber(0, 2 * math.pi), N.burst_studs * math.sqrt(self.random:NextNumber())
		self:_ball(team, victim, position + Vector3.new(math.cos(angle) * far, 0, math.sin(angle) * far), now)
	end
end

-- Did the path from a to b pass within reach of p?
local function passed(a, b, p)
	local way = b - a
	local length = way:Dot(way)
	local share = length > 0 and math.clamp((p - a):Dot(way) / length, 0, 1) or 0
	return (a + way * share - p).Magnitude <= N.catch_studs
end

function Rules:_caught(ball, id)
	if self.team[id] == ball.team then
		self:_gain(id, N.save_points, "saved")
		self:_event({ kind = "saved", id = id, whose = ball.fell, ball = ball.id })
	else
		local team = self.team[id]
		self.score[team] += 1
		self.strung[id] = math.min(self.strung[id] + 1, N.string_most)
		self:_gain(id, N.grab_points, "grabbed")
		self:_event({ kind = "grabbed", id = id, whose = ball.fell, ball = ball.id, team = team, points = self.score[team] })
	end
end

function Rules:tick(now, planes)
	if self.over then return end
	if now >= self.endsAt then
		self.over = true
		return
	end
	-- Whoever went down can't catch until seen out of the air and then flying again.
	for id in self.downed do
		if not (planes[id] and planes[id].flying) then self.downed[id] = nil end
	end
	for i = #self.balls, 1, -1 do
		local ball = self.balls[i]
		if now >= ball.drops then
			table.remove(self.balls, i)
			self:_event({ kind = "dropped", id = ball.fell, ball = ball.id })
		end
	end
	local i = 1
	while i <= #self.balls do
		local ball, by = self.balls[i], nil
		for _, id in self.ids do -- two at once: the first found
			local plane = planes[id]
			if plane and plane.flying and not self.downed[id] and passed(plane.last, plane.position, ball.position) then
				by = id
				break
			end
		end
		if by then
			table.remove(self.balls, i)
			self:_caught(ball, by)
		else
			i += 1
		end
	end
end

-- The server moves a ball out of a wall.
function Rules:place(ballId, position)
	for _, ball in self.balls do
		if ball.id == ballId then ball.position = position end
	end
end

function Rules:nearest(id, position)
	if not self.team[id] then return nil end
	local best, far = nil, math.huge
	for _, ball in self.balls do
		local d = (ball.position - position).Magnitude
		if d < far then best, far = ball, d end
	end
	return best
end

-- The nearest flying planes of each team to every ball, both teams' balls alike: [ball] = list of ids. ponytail: one plane can be named for
-- several balls; the server picks.
function Rules:chasers(planes)
	local out = {}
	for _, ball in self.balls do
		local near = { red = {}, blue = {} }
		for _, id in self.ids do
			local plane = planes[id]
			if plane and plane.flying and not self.downed[id] then
				table.insert(near[self.team[id]], { id = id, far = (ball.position - plane.position).Magnitude })
			end
		end
		local who = {}
		for _, list in near do
			table.sort(list, function(a, b) return a.far < b.far end)
			for i = 1, math.min(N.chasers, #list) do table.insert(who, list[i].id) end
		end
		out[ball.id] = who
	end
	return out
end

function Rules:take()
	local events = self.events
	self.events = {}
	return events
end

function Rules:points()
	return table.clone(self.own)
end

function Rules:standing()
	local ids = table.clone(self.ids)
	table.sort(ids, function(a, b)
		if self.own[a] ~= self.own[b] then return self.own[a] > self.own[b] end
		if self.reached[a] ~= self.reached[b] then return self.reached[a] < self.reached[b] end
		return table.find(self.ids, a) < table.find(self.ids, b)
	end)
	return ids
end

function Rules:result()
	if not self.over then return nil end
	local red, blue = self.score.red, self.score.blue
	return { reason = "time", team = if red > blue then "red" elseif blue > red then "blue" else nil }
end

function Rules:snapshot(now)
	local balls = {}
	for _, ball in self.balls do
		local p = ball.position
		table.insert(balls, { id = ball.id, team = ball.team, fell = ball.fell, x = p.X, y = p.Y, z = p.Z, left = math.max(0, ball.drops - now) })
	end
	return { left = math.max(0, self.endsAt - now), red = self.score.red, blue = self.score.blue, balls = balls,
		teams = table.clone(self.team), strings = table.clone(self.strung), points = self:points() }
end

return Rules
