-- The clothesline vote of one break, and the queue of paid picks (docs/plan/COME-BACK-TOMORROW-PLAN.md, "The clothesline vote" and
-- "Pick the next mode for Robux"). Pure: the clock and a Random come in from outside.
local MatchRules = require(script.Parent.MatchRules)

local Vote = {}
Vote.__index = Vote
Vote.NUMBERS = table.freeze({ seconds = 15 }) -- how long the cards hang

-- Paid picks, first come first served. One queue lives over the matches.
local Queue = {}
Queue.__index = Queue
Vote.Queue = Queue
function Queue.new() return setmetatable({ picks = {} }, Queue) end
-- Its place: 1 = the next match.
function Queue:add(id, name, mode, now)
	table.insert(self.picks, { id = id, name = name, mode = mode, at = now })
	return #self.picks
end
function Queue:peek() return self.picks[1] end
function Queue:take() return table.remove(self.picks, 1) end
function Queue:list() return table.clone(self.picks) end
-- That person's unplayed picks, out of the queue: still theirs, the caller saves them.
function Queue:leave(id)
	local kept, theirs = {}, {}
	for _, pick in self.picks do table.insert(pick.id == id and theirs or kept, pick) end
	self.picks = kept
	return theirs
end

local function draw(random, from, count)
	local left, drawn = table.clone(from), {}
	for _ = 1, math.min(count, #left) do table.insert(drawn, table.remove(left, random:NextInteger(1, #left))) end
	return drawn
end

-- o: { now, random, day = mode id or nil, days = special modes for a PICK day, last = mode, beginners = bool, waiting = Queue }
function Vote.new(o)
	local day = o.day
	if day == "PICK" and #(o.days or {}) == 0 then day = nil end
	local normal = draw(o.random, MatchRules.MODES, 2)
	local cards, fallback
	if day == "PICK" then
		cards = draw(o.random, o.days, 3)
	elseif day then
		cards = { normal[1], normal[2], day }
	else
		cards = table.clone(MatchRules.MODES)
	end
	-- What it is when nobody voted.
	if day and day ~= "PICK" then
		fallback = if day ~= o.last then { day } else normal
	else
		-- ponytail: no single day's mode (PICK day, or none yet): one of the cards by chance, not the one just played.
		fallback = {}
		for _, mode in cards do
			if mode ~= o.last then table.insert(fallback, mode) end
		end
		if #fallback == 0 then fallback = cards end
	end
	if day then table.insert(cards, "CHOOSE") end
	-- ponytail: beginners have no cards; they get a normal mode all the same, not the one just played.
	if o.beginners then
		cards, fallback = {}, {}
		for _, mode in MatchRules.MODES do
			if mode ~= o.last then table.insert(fallback, mode) end
		end
	end
	local waiting = not o.beginners and o.waiting or Queue.new()
	return setmetatable({ random = o.random, cards = cards, fallback = fallback, votes = {}, waiting = waiting,
		beginners = o.beginners == true, held = waiting:peek() ~= nil, endsAt = o.now + Vote.NUMBERS.seconds }, Vote)
end

function Vote:_open() return not (self.beginners or self.chosen or self.waiting:peek()) end

function Vote:vote(id, card)
	if self:_open() and card ~= "CHOOSE" and table.find(self.cards, card) then self.votes[id] = card end
end

function Vote:leave(id) self.votes[id] = nil end

function Vote:_count()
	local count = {}
	for _, card in self.votes do count[card] = (count[card] or 0) + 1 end
	return count
end

function Vote:_end()
	self.picked = self.waiting:take()
	if self.picked then
		self.chosen = self.picked.mode
	else
		local count, best, tied = self:_count(), 0, {}
		for _, card in self.cards do
			local n = count[card] or 0
			if n > best then best, tied = n, {} end
			if n == best and n > 0 then table.insert(tied, card) end
		end
		if best == 0 then tied = self.fallback end
		self.chosen = tied[self.random:NextInteger(1, #tied)]
	end
	return self.chosen
end

-- Launch pressed. With one real person in the room the match starts at once: returns the mode.
function Vote:launch(id, people)
	if self.chosen or people ~= 1 then return nil end
	return self:_end()
end

-- The chosen mode, once. A pick bought during the vote ends it at once; a break that began with one runs its time.
function Vote:tick(now)
	if self.chosen then return nil end
	if now < self.endsAt and (self.held or not self.waiting:peek()) then return nil end
	return self:_end()
end

function Vote:snapshot(now)
	local pick = self.picked
	if not self.chosen then pick = self.waiting:peek() end
	local count, cards = self:_count(), {}
	if not pick then
		for _, card in self.cards do table.insert(cards, { mode = card, votes = count[card] or 0 }) end
	end
	return { open = self:_open(), seconds = math.max(0, self.endsAt - now), cards = cards, chosen = self.chosen,
		picked = pick and { mode = pick.mode, name = pick.name } or nil }
end

return Vote
