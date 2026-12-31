-- Duels (docs/systems/duels.md): two pilots, or two and two, on a small map of their own beside the running match. The rounds are
-- shared/DuelRules; this flies them: the map, the planes, the bot that follows its player, what the screens are told and the Paper.
-- A duel: { id, rules, area, pilots = {[id]=plane}, people = {[player]=side}, bots = {[id]={level,start}}, sides, map }.
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.DuelRules)
local Rating = require(Root.Shared.PilotRating)
local Config = require(Root.Generated.Gameplay).duel
local Telemetry = require(script.Parent.Telemetry)
local Service = {}
Service.__index = Service
local MAPS = { [1] = { "townSquare", "fanCircle" }, [2] = { "riverRun", "theGates" } } -- by planes a side, taking turns

function Service.new(rounds)
	local self = setmetatable({ rounds = rounds, flight = rounds.flight, bots = rounds.bots, of = {}, all = {}, serial = 0, paid = {} }, Service)
	self.view = Instance.new("RemoteEvent");self.view.Name = "DuelView";self.view.Parent = Root
	Players.PlayerRemoving:Connect(function(player) self:leave(player) end)
	game:GetService("RunService").Heartbeat:Connect(function() self:step(workspace:GetServerTimeNow()) end)
	return self
end

-- sides: { {player or "bot", ...}, {...} }. Yields while the map is put up. test (the Dev menu): { map, levels = {side 1's bots, side 2's} }: bots alone may duel.
function Service:start(sides, test)
	local people = {}
	for side, list in sides do
		for _, who in list do if who ~= "bot" then
			if self.of[who] or not who.Parent or not self.rounds.profiles:view(who) then return nil end
			people[who] = side
		end end
	end
	self.serial += 1
	local size = #sides[1]
	local maps = MAPS[size]
	local duel = { id = self.serial, people = people, match = {}, pilots = {}, bots = {}, sides = { {}, {} }, size = size, seats = sides, map = test and test.map or maps[self.serial % #maps + 1], test = test }
	local list = {}
	for player in people do self.of[player] = duel;table.insert(list, player) end
	duel.area = self.flight:openArea(duel.map, list)
	duel.area.kept = true
	duel.area.air = self.bots:areaAir(duel.area) -- the bots' ways through it
	for player in people do if not player.Parent then people[player] = nil end end
	if not next(people) and not test then self:close(duel);return nil end
	self.all[duel.id] = duel
	self:board(duel)
	return duel
end

-- Everybody to their desks in the small map, and the first round's rest begins.
function Service:board(duel)
	local flight, rounds = self.flight, self.rounds
	flight.active = true -- (nobody has started a match in this room yet)
	for side, list in duel.seats do
		for i, who in list do
			local id = who == "bot" and ("duel-bot:%d:%d:%d"):format(duel.id, side, i) or tostring(who.UserId)
			table.insert(duel.sides[side], id)
		end
	end
	duel.rules = Rules.new(duel.sides, workspace:GetServerTimeNow())
	for side, list in duel.seats do
		for i, who in list do
			local id, seat, p = duel.sides[side][i], self:seat(duel, side, i), nil
			if who == "bot" then
				local start = duel.test and duel.test.levels and duel.test.levels[side] or self:level(duel, 3 - side)
				local _, tier = Rules.skill(require(Root.Generated.Gameplay).bots.profiles, start)
				local loadout, name = self.bots.deal(tier, math.random(1, 1000))
				duel.bots[id] = { start = start, level = start, quietSince = workspace:GetServerTimeNow() }
				p = flight:add(nil, { id = id, name = "Rival bot", tier = tier, loadout = loadout, loadoutName = name, area = duel.area, seat = seat, duel = duel })
				p.duelLevel = start
			else
				if flight.pilots[who] then rounds:withdraw(who) end
				flight:giveBack(who);rounds.joined[who] = nil
				duel.match[who] = { flight.records, flight.records[id] };flight.records[id] = nil -- (their takedowns here are not the match's)
				who:SetAttribute("Duel", duel.id);who:SetAttribute("BreakReady", nil)
				rounds.view:FireClient(who, { phase = "READY", mode = "FFA", pilots = {}, serverTime = os.clock() }) -- (the match goes off their screen)
				local key, skin, trail = flight.selectedLooks(who)
				p = flight:add(who, { loadout = flight.selectedLoadout(who), skin = skin, trail = trail, lookKey = key, area = duel.area, seat = seat, duel = duel })
				who:SetAttribute("InMatch", true)
				pcall(Telemetry.event, who, "Duel", 1, "Step - started", "With - " .. self:against(duel, side), "Size - " .. duel.size)
			end
			p.side, p.place, p.team = side, i, duel.size > 1 and "team:" .. side or nil
			p.model:SetAttribute("Team", p.team or "")
			duel.pilots[id] = p
		end
	end
	self:tell(duel)
end

function Service:against(duel, side)
	for _, who in duel.seats[3 - side] do if who ~= "bot" then return "player" end end
	return "bot"
end
-- The desk numbers of a side: the map's left desks come first in `area.seats`, its right ones after them.
function Service:seat(duel, side, i)
	return duel.area.seats[(duel.rules:endOf(side) - 1) * duel.size + i]
end
-- How strong a bot starts: the average of the people it meets (a new pilot's rating is the start's: a rookie).
function Service:level(duel, side)
	local total, count = 0, 0
	for player, theirs in duel.people do
		if theirs == side then total += Rating.level(player:GetAttribute("PilotRating") or 0);count += 1 end
	end
	return count > 0 and total / count or 2
end

local function health(p) return p.model:GetAttribute("State") ~= "DESTROYED" and p.model:GetAttribute("Health") / p.stats.health or 0 end

-- Everybody back to a desk, with a whole plane; a player's is the one picked in their hangar by now.
function Service:home(duel)
	for _, p in duel.pilots do
		local seat = self:seat(duel, p.side, p.place)
		if p.padKey then self.flight.padReservations[p.padKey] = nil;p.padKey = nil end
		self.flight.seats[p.seat] = nil;p.seat = seat
	end
	for _, p in duel.pilots do
		self.flight.seats[p.seat] = true
		p.home = self.flight:deskHome(p.seat);p.held = nil
		self.flight:clearSpit(p);self.flight:replace(p)
		p.model:SetAttribute("Team", p.team or "")
	end
end

function Service:step(now)
	for _, duel in table.clone(self.all) do
		if duel.rules then self:run(duel, now) end
	end
end

function Service:run(duel, now)
	local rules = duel.rules
	local did = rules:tick(now, function(id) return duel.bots[id] == nil end, function(id) return health(duel.pilots[id]) end)
	if did == "fight" then
		for _, p in duel.pilots do
			if p.finishService then p.finishService() end
			p.serviceBusy = false;self.flight:launch(p)
		end
		for _, bot in duel.bots do bot.quietSince, bot.nextAt = now, now + Config.adapt_seconds end
	elseif did == "rest" or did == "over" then
		self:home(duel)
		if did == "over" then self:finish(duel, now) end
	end
	if rules.phase == "FIGHT" then self:follow(duel, now) end
	local pulse = rules:pulse(now)
	if did or pulse ~= duel.pulse then duel.pulse = pulse;self:tell(duel) end
	if rules.phase == "OVER" and now >= duel.answerBy then self:settle(duel) end
end

-- The bots follow the people they fight, every few seconds while they fly (DuelRules.adapt).
function Service:follow(duel, now)
	for id, bot in duel.bots do
		if now < bot.nextAt or duel.test and duel.test.levels then continue end
		bot.nextAt = now + Config.adapt_seconds
		local mine, theirs, side = {}, {}, duel.pilots[id].side
		for _, p in duel.pilots do table.insert(p.side == side and theirs or mine, health(p)) end
		local function mean(list) local sum = 0;for _, n in list do sum += n end return #list > 0 and sum / #list or 0 end
		bot.level = Rules.adapt(bot.level, bot.start, duel.rules:lead(3 - side, mean(mine), mean(theirs)), now - bot.quietSince)
		self.bots:setSkill(duel.pilots[id], bot.level)
	end
end

-- What the flight and combat services report about planes in a duel (RoundRuntime passes them on).
function Service:hit(attacker, victim)
	local duel = victim.duel
	if not duel or not duel.rules then return end
	local now = workspace:GetServerTimeNow()
	duel.rules:hit(now)
	local bot = duel.bots[victim.id]
	if bot and attacker.side ~= victim.side then bot.quietSince = now end
end
function Service:down(p) if p.duel and p.duel.rules then p.duel.rules:down(p.id) end end
function Service:ready(p)
	if p.duel.rules.phase == "REST" then p.duel.rules:setReady(p.id);self:tell(p.duel) end
end

-- The duel is decided: the Paper, then both are asked: again, or back to the match.
function Service:finish(duel, now)
	duel.answers, duel.answerBy, duel.earned = {}, now + Config.rest_seconds, {}
	for player, side in duel.people do
		local paper = self:mayPay(player, duel, side) and duel.rules:pay(side) or 0
		duel.earned[player] = paper
		if paper > 0 then
			self.rounds:reward(player.UserId, ("duel:%s:%d:%d"):format(game.JobId ~= "" and game.JobId or "studio", duel.id, math.floor(now)), { kind = "finalBonus", finalPaper = paper, finalXP = 0 }, nil, function() self.rounds:sendProfile(player) end)
		end
		pcall(Telemetry.event, player, "Duel", 1, side == duel.rules.winner and "Step - won" or "Step - lost", "With - " .. self:against(duel, side), "Size - " .. duel.size)
	end
end
-- The same two people pay each other at most paid_a_day times a day. ponytail: remembered by this server only; saved when somebody farms it.
function Service:mayPay(player, duel, side)
	local ok = true
	for other, theirs in duel.people do
		if theirs ~= side then
			local key = os.date("!%j") .. ":" .. player.UserId .. ":" .. other.UserId
			self.paid[key] = (self.paid[key] or 0) + 1
			ok = ok and self.paid[key] <= Config.paid_a_day
		end
	end
	return ok
end

function Service:answer(player, again)
	local duel = self.of[player]
	if not duel or not duel.answers or duel.answers[player] ~= nil then return end
	duel.answers[player] = again == true
	local all = true
	for each in duel.people do all = all and duel.answers[each] ~= nil end
	if all or not again then self:settle(duel) else self:tell(duel) end
end
-- Everybody said again: the same people, a new duel on the same map. One no, or no answer: all go back.
function Service:settle(duel)
	local again = true
	for player in duel.people do again = again and duel.answers[player] == true end
	if again and next(duel.people) and not duel.rules.left then
		for _, p in table.clone(duel.pilots) do self.flight:remove(p, "vacancy") end
		duel.answers, duel.pilots, duel.bots, duel.sides = nil, {}, {}, { {}, {} }
		self:board(duel)
	else self:close(duel, true) end
end

-- One person leaves (the menu, or the game). Their side loses, or its other plane flies on alone.
function Service:leave(player)
	local duel = self.of[player]
	if not duel then return end
	self:free(duel, player)
	if not duel.rules then return end -- (its map is still going up: `start` looks again)
	local over = duel.rules.phase == "OVER"
	duel.rules:leave(tostring(player.UserId), workspace:GetServerTimeNow())
	if not next(duel.people) then self:close(duel)
	elseif over then self:settle(duel)
	elseif duel.rules.phase == "OVER" then self:home(duel);self:finish(duel, workspace:GetServerTimeNow());self:tell(duel)
	else self:tell(duel) end
end
function Service:free(duel, player)
	self.of[player], duel.people[player] = nil, nil
	local p = self.flight.pilots[player]
	if p and p.duel == duel then duel.pilots[p.id] = nil;self.flight:remove(p, "withdrawal") end
	local match = duel.match[player]
	if match then self.flight.records[tostring(player.UserId)] = match[1] == self.flight.records and match[2] or nil end
	player:SetAttribute("Duel", nil);player:SetAttribute("InMatch", false)
	self.rounds.viewText = nil -- (the round's news again, changed or not)
	self.view:FireClient(player, nil)
end
function Service:close(duel, back)
	self.all[duel.id] = nil
	for player in table.clone(duel.people) do
		self:free(duel, player)
		if back then self.rounds:join(player) end
	end
	for _, p in table.clone(duel.pilots) do self.flight:remove(p, "vacancy") end
	duel.area.kept = nil;self.flight:leaveArea(duel.area)
end

-- What each screen shows. Times are the server's clock.
function Service:tell(duel)
	local rules = duel.rules
	local planes = {}
	for id, p in duel.pilots do
		table.insert(planes, { id = id, name = p.name, side = p.side, bot = duel.bots[id] ~= nil, ready = rules.ready[id] == true, down = rules.out[id] == true, loadout = p.loadout, skin = p.skin, userId = p.player and p.player.UserId })
	end
	for player, side in duel.people do
		self.view:FireClient(player, { phase = rules.phase, untilAt = rules.phase == "OVER" and duel.answerBy or rules.untilAt, wins = rules.wins, round = rules.round, won = rules.won, side = side,
			planes = planes, pulse = duel.pulse, winner = rules.winner, left = rules.left, size = duel.size, map = duel.map,
			paper = duel.earned and duel.earned[player], again = duel.answers and duel.answers[player] })
	end
end
return Service
