-- What is played next (docs/systems/day-modes.md): the day's mode, the clothesline vote between two matches and the paid picks. The rules are
-- shared/ModeVote and shared/ClassSchedule; this runs them in the room and tells the screens (VoteView; attributes Today, DaysReady, NextDayAt).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Http = game:GetService("HttpService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Vote = require(Root.Shared.ModeVote)
local Schedule = require(Root.Shared.ClassSchedule)
local DayModes = require(script.Parent.DayModes)
local Telemetry = require(script.Parent.Telemetry)
local PRODUCT = "pick_mode"
local DECIDED = 5 -- seconds: a mode chosen by the Dev menu is up this long, then the match begins
local testing = require(Root.Shared.ServiceRules).testing(RunService:IsStudio(), game.GameId)
-- Studio and FFP Test play as if the week had begun: on a Friday Friday's mode is up, whatever the date (Alan 2027-01-01).
local function today()
	local unix = os.time()
	while testing and unix < Schedule.NUMBERS.start do unix += 7 * 86400 end
	return unix
end

local Ballot = {}
Ballot.__index = Ballot
-- Modes switched off without a publish: the live setting "daysOff" (Creator Hub > Configs), "INK,GOLD". Read by server/Testers.
local off = ""
function Ballot.takeOff(value) off = type(value) == "string" and value or "" end

function Ballot.new(rounds, hangar)
	local self = setmetatable({ rounds = rounds, hangar = hangar, queue = Vote.Queue.new(), random = Random.new(), wanted = {}, told = {}, looked = 0 }, Ballot)
	self.view = Instance.new("RemoteEvent")
	self.view.Name, self.view.Parent = "VoteView", Root
	if hangar and hangar.commerce then hangar.commerce.onPick = function(player) self:bought(player) end end
	Players.PlayerRemoving:Connect(function(player)
		self.wanted[player], self.told[player] = nil, nil
		self.queue:leave(tostring(player.UserId)) -- (still theirs: the save counts what isn't played yet)
		if self.vote then self.vote:leave(tostring(player.UserId)) end
	end)
	return self
end

-- The built modes. Studio and FFP Test: DevDay ("GRAB" ...) makes any of them today's.
function Ballot:ready()
	local ready = {}
	for mode in DayModes.RULES do ready[mode] = not string.find(off, mode, 1, true) or nil end
	return ready
end
function Ballot:day()
	local dev = Root:GetAttribute("DevDay")
	if dev then return dev end
	return Schedule.today(today(), self:ready())
end
function Ballot:released() return if Root:GetAttribute("DevDay") then self:ready() else Schedule.released(today(), self:ready()) end
local function list(set)
	local names = {}
	for _, mode in Schedule.ORDER do if set[mode] then table.insert(names, mode) end end
	return names
end
function Ballot:beginners() return Root:GetAttribute("RoomClass") == "rookie" end

-- The break begins: the cards go up.
function Ballot:open()
	local engine = self.rounds.engine
	local days = list(self:released())
	self.vote = Vote.new({ now = engine.now, random = self.random, day = self:day(), days = days, last = engine.round and engine.round.mode,
		beginners = self:beginners(), waiting = self.queue })
	engine.nextMode = nil
	if self.forced then self:force(self.forced.mode, self.forced.name) end
end
-- The Dev menu's "Next: ...": that mode counts as chosen, in this break or the one that comes, and the match begins by itself.
function Ballot:force(mode, name)
	local vote, engine = self.vote, self.rounds.engine
	if not vote then self.forced = { mode = mode, name = name }; return end
	self.forced, vote.chosen, vote.picked, vote.waiting = nil, mode, { mode = mode, name = name }, Vote.Queue.new()
	engine.nextMode, self.startsAt = mode, engine.now + DECIDED
end
function Ballot:step()
	local vote, engine = self.vote, self.rounds.engine
	if not vote then return end
	engine.nextMode = vote:tick(engine.now) or engine.nextMode
	self:tell()
end
-- The match begins: what is played. A picked one is used up now.
function Ballot:take()
	local vote = self.vote
	self.vote, self.startsAt = nil, nil
	if self.forced then -- (pressed before anybody had played)
		local mode = self.forced.mode
		self.forced = nil
		return mode
	end
	if not vote then -- a fresh server: the day's mode right away ("Play it" on the menu)
		local day = self:day()
		return not self:beginners() and day and day ~= "PICK" and day or "FFA"
	end
	local mode = vote.chosen or vote:_end()
	local pick = vote.picked
	local player = pick and pick.id and Players:GetPlayerByUserId(tonumber(pick.id)) -- (no id: the Dev menu chose it)
	if player then
		self.hangar:enqueue(player, { kind = "modePickUsed" }, function() end)
	end
	pcall(Telemetry.modeChosen, Players:GetPlayers()[1], mode, pick and "Picked" or next(vote.votes) and "Voted" or "Nobody voted")
	self:clear()
	return mode
end
function Ballot:clear()
	self.vote = nil
	for player in self.told do self.view:FireClient(player, nil) end
	table.clear(self.told)
end

function Ballot:act(player, action, mode)
	local vote = self.vote
	if not vote or type(mode) ~= "string" or not self.rounds.joined[player] then return end
	if action == "vote" then vote:vote(tostring(player.UserId), mode)
	elseif not self:beginners() and self:ready()[mode] then -- (paid: anything of the week, its day come or not; Alan 2027-01-02)
		if self:own(player) > 0 then self:queueUp(player, mode)
		else
			self.wanted[player] = mode
			local ok, why = false, "disabled"
			if self.hangar.commerce then ok, why = self.hangar.commerce:prompt(player, PRODUCT) end
			if ok then return end
			if (why == "disabled" or why == "unmapped") and RunService:IsStudio() and self.rounds.profiles.mock == true then -- (a practice buy)
				self.hangar:enqueue(player, { kind = "modePick" }, function(done) if done then self:bought(player) end end)
			else self.hangar:message(player, "That can't be bought right now. Try again soon.") end
		end
	end
end
-- Paid or kept, and not in this room's line yet.
function Ballot:own(player)
	local profile = self.rounds.profiles:view(player)
	local kept = profile and type(profile.extensions) == "table" and profile.extensions.modePicks or 0
	for _, pick in self.queue:list() do if pick.id == tostring(player.UserId) then kept -= 1 end end
	return math.max(0, kept)
end
function Ballot:queueUp(player, mode)
	local place = self.queue:add(tostring(player.UserId), player.DisplayName, mode, os.time())
	local name = Schedule.NAMES[mode]
	if not self.vote then self.hangar:message(player, place == 1 and name .. " is the next match." or name .. " is in line: match " .. place .. " from now.") end
	self:tell()
end
-- The receipt is in the save. Without a mode (it came in another room, or a day later) it waits: the page gives it for free then.
function Ballot:bought(player)
	local mode = self.wanted[player]
	self.wanted[player] = nil
	if not mode or self:beginners() or self:own(player) < 1 then self.hangar:message(player, "Your mode pick is kept: use it at the next vote.");return end
	self:queueUp(player, mode)
end

function Ballot:tell()
	local vote = self.vote
	if not vote or vote.beginners then return end
	local now = self.rounds.engine.now
	local view = vote:snapshot(now)
	for _, card in view.cards do
		card.votes = {}
		for id, mode in vote.votes do if mode == card.mode then table.insert(card.votes, id) end end
		table.sort(card.votes)
	end
	view.seconds = nil
	view.endsAt = math.round((workspace:GetServerTimeNow() + vote.endsAt - now) * 2) / 2
	view.day, view.sell, view.queue = self:day(), list(self:ready()), {}
	local behind = vote.chosen and 1 or 0 -- (chosen already: the first in line is the match after)
	local waiting = self.queue:list()
	for _, pick in waiting do table.insert(view.queue, { mode = pick.mode, name = pick.name }) end
	for player in self.rounds.joined do
		view.mine = {}
		for place, pick in waiting do
			if pick.id == tostring(player.UserId) then table.insert(view.mine, { mode = pick.mode, place = place + behind }) end
		end
		view.own = self:own(player)
		local text = Http:JSONEncode(view)
		if self.told[player] ~= text then self.told[player] = text;self.view:FireClient(player, view) end
	end
end

-- For the menu, every few seconds.
function Ballot:look()
	if os.clock() - self.looked < 5 then return end
	self.looked = os.clock()
	Root:SetAttribute("Today", self:day())
	Root:SetAttribute("DaysReady", table.concat(list(self:ready()), ","))
	Root:SetAttribute("NextDayAt", Schedule.nextAt(today()) - (today() - os.time()))
end
return Ballot
