-- A duel's rounds (docs/systems/duels.md; Alan 2026-12-29 and 30): first to `wins` rounds, one plane or two a side. A round is over when
-- one side is all down; nobody comes back within it. Pure: the server's DuelService flies it, the clock comes in from outside.
-- Phases: REST (at the desk: change plane, Ready) -> FIGHT -> SHOWN (a moment to see how it ended) -> REST ... -> OVER.
local Gameplay = require(script.Parent.Parent.Generated.Gameplay)
local Rating = require(script.Parent.PilotRating)
local Config, Bots, TIERS = Gameplay.duel, Gameplay.bots, Rating.TIERS

local Rules = {}
Rules.__index = Rules

-- sides: { {id, ...}, {id, ...} }
function Rules.new(sides, now)
	local self = setmetatable({ sides = sides, side = {}, wins = { 0, 0 }, round = 0, out = {}, ready = {}, startedAt = now }, Rules)
	for i, ids in sides do
		for _, id in ids do self.side[id] = i end
	end
	self:_rest(now)
	return self
end

function Rules:_rest(now)
	self.phase, self.untilAt, self.ready, self.out, self.won = "REST", now + Config.rest_seconds, {}, {}, nil
end

function Rules:setReady(id)
	if self.phase == "REST" and self.side[id] then self.ready[id] = true end
end

-- `id`'s plane went down, by a shot, a ram or a wall. Judged in `tick`, so a ram that takes both down in one step counts for nobody.
function Rules:down(id)
	if self.phase == "FIGHT" and self.side[id] then self.out[id] = true end
end

function Rules:hit(now) self.hitAt = now end

-- Every person is down and only bots still fly: nobody watches that for long.
function Rules:botsAlone(now)
	if self.phase == "FIGHT" then self.untilAt = math.min(self.untilAt, now + Config.bots_alone_seconds) end
end

-- Somebody left for good: with nobody left on their side the duel goes to the other one.
function Rules:leave(id, now)
	local side = self.side[id]
	if not side or self.phase == "OVER" then return end
	self.side[id] = nil
	table.remove(self.sides[side], table.find(self.sides[side], id))
	if #self.sides[side] == 0 then self:_over(3 - side, now, true) end
end

-- A bot takes an empty place, between rounds only.
function Rules:enter(id, side)
	if self.phase == "REST" then self.side[id] = side;table.insert(self.sides[side], id) end
end

function Rules:_over(side, now, left)
	self.phase, self.winner, self.endedAt, self.left, self.untilAt = "OVER", side, now, left, nil
end

function Rules:_beaten(side)
	for _, id in self.sides[side] do
		if not self.out[id] then return false end
	end
	return true
end

-- isPerson(id): bots are always ready. health(id): 0 to 1. Returns "fight", "shown", "rest" or "over" in the step it begins, else nil.
function Rules:tick(now, isPerson, health)
	if self.phase == "REST" then
		local waiting = false
		for id in self.side do waiting = waiting or isPerson(id) and not self.ready[id] end
		if waiting and now < self.untilAt then return nil end
		self.phase, self.round, self.untilAt, self.hitAt = "FIGHT", self.round + 1, now + Config.round_seconds, now
		return "fight"
	elseif self.phase == "FIGHT" then
		local one, two = self:_beaten(1), self:_beaten(2)
		if not (one or two) then
			if now < self.untilAt then return nil end
			local left = { 0, 0 } -- time is up: the side with more health left
			for id, side in self.side do left[side] += self.out[id] and 0 or health(id) end
			one, two = left[1] <= left[2], left[2] <= left[1]
		end
		self.won = one ~= two and (one and 2 or 1) or nil -- (nil: a draw, the round counts for nobody)
		if self.won then self.wins[self.won] += 1 end
		self.phase, self.untilAt = "SHOWN", now + Config.shown_seconds
		return "shown"
	elseif self.phase == "SHOWN" and now >= self.untilAt then
		for side, wins in self.wins do
			if wins >= Config.wins then self:_over(side, now);return "over" end
		end
		self:_rest(now)
		return "rest"
	end
	return nil
end

-- Which end a side starts from: they change every round.
function Rules:endOf(side)
	local coming = self.phase == "REST" and self.round + 1 or self.round
	return coming % 2 == 1 and side or 3 - side
end

-- Nobody hit for a while: everybody sees where the others are for a moment, again and again until somebody is hit.
function Rules:pulse(now)
	if self.phase ~= "FIGHT" then return false end
	local quiet = now - self.hitAt - Config.pulse_after_seconds
	return quiet >= 0 and quiet % Config.pulse_every_seconds < Config.pulse_seconds
end

-- What one player's duel pays, in whole Paper: by what they did, never by time (Alan 2027-01-01: "they're just gonna make them last longer").
-- row: their line of the duel's scoreboard, { paid, folds, clean }, or nil. person: somebody on the other side was one.
-- Returns { finished, hits, folds, rounds, clean, win }, and their sum.
function Rules:pay(side, row, person)
	local Paper, sum = Config.paper, 0
	row = row or {}
	local parts = { finished = Paper.finished, hits = math.floor((row.paid or 0) * Paper.health + .5), folds = (row.folds or 0) * Paper.fold,
		rounds = self.wins[side] * Paper.round, clean = (row.clean or 0) * Paper.clean, win = side ~= self.winner and 0 or person and Paper.win or Paper.win_bot }
	for _, paper in parts do sum += paper end
	return parts, sum
end
-- Who did more, first: the winners' scene puts that one in front.
function Rules.better(a, b)
	local function did(row) return (row.folds or 0) * Config.paper.fold + (row.damage or 0) * Config.paper.health end
	local one, two = did(a), did(b)
	if one ~= two then return one > two end
	return a.id < b.id
end

-- Who fights whom among the people looking for a duel of `size` a side (docs/plan/REAL-OPPONENTS-PLAN.md, "Who sits where"). parties: the
-- longest waiting first, { people = {..1 or 2..}, level = 1 to 4, refused = {[party] = true} }; friends stay together, two strangers meet
-- each other. Returns { side 1's parties, side 2's } or nil: nobody to meet yet. Empty places are bots.
function Rules.match(parties, size)
	for i, first in parties do
		local taken, count = { first }, #first.people
		for j = i + 1, #parties do
			local party, fits = parties[j], true
			for _, other in taken do fits = fits and not (party.refused[other] or other.refused[party]) end
			if fits and count + #party.people <= size * 2 then table.insert(taken, party);count += #party.people end
		end
		if #taken > 1 then
			table.sort(taken, function(a, b)
				if #a.people ~= #b.people then return #a.people > #b.people end
				return a.level > b.level
			end)
			local sides, seats = { {}, {} }, { 0, 0 }
			for k, party in taken do
				local side = (k == 1 or k == 4) and 1 or 2 -- (the strongest with the weakest)
				if seats[side] + #party.people > size then side = 3 - side end
				table.insert(sides[side], party);seats[side] += #party.people
			end
			return sides
		end
	end
	return nil
end

-- A bot's flying at any level of one ladder: 1 rookie, 2 regular, 3 veteran, 4 ace, 2.5 halfway; 0 and 5 are its ends (bots.beyond). Every
-- skill is a number that slides: how well it aims and turns, how often it does a thing, how much it likes each move (Alan 2027-01-01).
local function between(a, b, share)
	if type(a) == "number" then return a + (b - a) * share end
	local mixed = {}
	for key, value in a do mixed[key] = between(value, b[key] or 0, share) end
	for key, value in b do if a[key] == nil then mixed[key] = value * share end end -- (a move only the other one knows)
	return mixed
end
local function rung(profiles, n)
	local own = profiles[TIERS[math.clamp(n, 1, #TIERS)]]
	if TIERS[n] then return own end
	own = table.clone(own)
	for key, value in Bots.beyond[n < 1 and "lowest" or "highest"] do own[key] = value end
	return own
end
-- alone: in a duel, not among a whole match's bots.
function Rules.skill(profiles, level, alone)
	level = math.clamp(level, 0, Rating.TOP)
	local low = math.min(math.floor(level), Rating.TOP - 1)
	local mixed = between(rung(profiles, low), rung(profiles, low + 1), level - low)
	-- A match's veterans have slower hands than its regulars (they were too much for a whole room). Alone against you a better bot is never slower.
	if alone and level > 2 then mixed.hand_delay_seconds = between(profiles.regular.hand_delay_seconds, profiles.ace.hand_delay_seconds, math.min(1, (level - 2) / 2)) end
	return mixed, Rating.tier(level)
end

-- How strong the bot in place `i` of `side` starts. levels: each side's people's. People on both sides: the bots beside them are equally strong
-- (and stay so). A side of bots: each is as strong as one of the people it meets. A bot beside a player: as strong as those, never stronger.
function Rules.botLevel(levels, side, i)
	local own, other = levels[side], levels[3 - side]
	if #own > 0 and #other > 0 then
		local sum = 0
		for _, list in levels do for _, level in list do sum += level end end
		return sum / (#own + #other)
	end
	if #own > 0 then return math.min(table.unpack(own)) end
	return other[i] or other[1] or 2
end

-- The bot follows the player while they fly (Alan: "if not, I can see it being easy for them"), staying about even; far up, only a little down, so a bot in a rare skin stays a good one (2027-01-01: it slid down by itself). `lead`: how far
-- the player is ahead, -1 to 1 (rounds and health together); `quiet`: seconds since the player last hit it. Called every adapt_seconds.
function Rules.adapt(level, start, lead, quiet)
	local change = (lead - Config.adapt_lead) * Config.adapt_step
	if quiet > Config.adapt_quiet_seconds then change -= Config.adapt_quiet_step end
	local skilled = (math.clamp(start, 1, #TIERS) - 1) / (#TIERS - 1) -- 0 a beginner's bot, 1 an ace's (Alan 2027-01-01: who is new should win, who is good wants a fight)
	local down, reach = between(Config.adapt_down[1], Config.adapt_down[2], skilled), between(Config.adapt_reach[1], Config.adapt_reach[2], skilled)
	return math.clamp(level + math.clamp(change, -Config.adapt_step, Config.adapt_step), math.max(0, start - down), math.min(Rating.TOP, start + reach))
end
function Rules:lead(side, mine, theirs)
	return math.clamp((self.wins[side] - self.wins[3 - side]) / Config.wins * .5 + (mine - theirs) * .5, -1, 1)
end

return Rules
