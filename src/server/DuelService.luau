-- Duels (docs/systems/duels.md): two pilots, or two and two, on a small map of their own beside the running match. The rounds are
-- shared/DuelRules; this flies them: the map, the planes, the bot that follows its player, what the screens are told and the Paper.
-- A duel: { id, rules, area, pilots = {[id]=plane}, people = {[player]=side}, bots = {[id]={level,start}}, sides, map,
-- empty = {places somebody left in the middle: a bot takes them before the next round} }.
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.DuelRules)
local Rating = require(Root.Shared.PilotRating)
local RankPoints = require(Root.Shared.RankPoints)
local Form = require(Root.Shared.PilotForm)
local Counter = require(Root.Shared.CounterPlane)
local Beginner = require(Root.Shared.BeginnerRules)
local Config = require(Root.Generated.Gameplay).duel
local Maps = require(Root.Shared.SmallMaps)
local Telemetry = require(script.Parent.Telemetry)
local Service = {}
Service.__index = Service
local MAPS = { [1] = { "townSquare", "fanCircle" }, [2] = { "riverRun", "theGates" } } -- by planes a side, taking turns
local SLOW = 0.35 -- the speed of who is left flying as the last round ends, until they are home
local HIGH = 140 -- studs: how low a bot goes against somebody who crashes a lot (BotService)
local function mean(list) local sum = 0;for _, n in list do sum += n end return #list > 0 and sum / #list or 0 end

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
	local duel = { id = self.serial, people = people, match = {}, pilots = {}, bots = {}, sides = { {}, {} }, size = size, empty = {}, fights = {}, serial = 0, seats = { table.clone(sides[1]), table.clone(sides[2]) }, map = test and test.map or maps[self.serial % #maps + 1], test = test }
	local list = {}
	for player in people do self.of[player] = duel;table.insert(list, player) end
	duel.area = self.flight:openArea(duel.map, list)
	duel.area.kept = true
	local roof = Maps[duel.map].roof
	duel.roof = { at = duel.area.turn * Vector3.new(roof[1], roof[3], roof[2]), side = roof[4], swing = roof[5] } -- (where its winners stand: client/DuelRoof)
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
	duel.rules, duel.empty, duel.fights = Rules.new(duel.sides, workspace:GetServerTimeNow()), {}, {}
	duel.tally, duel.toldAt, duel.touched = {}, 0, {} -- the duel's own scoreboard: [id] = { folds, crashes, damage, paid (damage that pays), clean }; what each plane took this round
	duel.met = { {}, {} } -- the people of each side and how strong they came, also once they have left
	duel.fought = {} -- [player] = { folds, deaths }: the levels of the bots they took down and were taken down by, for their rating
	duel.form, duel.flown, duel.from, duel.lost = {}, {}, {}, nil -- each player's last ten matches; this duel's row for them
	for side, list in duel.seats do
		for _, who in list do if who ~= "bot" then
			local profile = rounds.profiles:view(who)
			local last = profile and type(profile.extensions) == "table" and profile.extensions.form or nil
			duel.form[who] = { level = Form.level(last, who:GetAttribute("PilotRating") or 0, profile and profile.statistics and profile.statistics.rated), crashy = Form.crashy(last) }
			table.insert(duel.met[side], { id = who.UserId, strength = RankPoints.strength((RankPoints.of(profile and profile.rank)), who:GetAttribute("PilotRating")) })
		end end
	end
	for side, list in duel.seats do
		for i, who in list do
			local id, seat, p = duel.sides[side][i], self:seat(duel, side, i), nil
			if who == "bot" then self:bot(duel, id, side, i)
			else
				if flight.pilots[who] then rounds:withdraw(who) end
				flight:giveBack(who);rounds.joined[who] = nil
				duel.match[who] = duel.match[who] or { flight.records, flight.records[id] };flight.records[id] = nil -- (their takedowns here are not the match's; a rematch keeps what the first one put aside)
				who:SetAttribute("Duel", duel.id);who:SetAttribute("BreakReady", nil)
				rounds.view:FireClient(who, { phase = "READY", mode = "FFA", pilots = {}, serverTime = os.clock() }) -- (the match goes off their screen)
				local key, skin, trail = flight.selectedLooks(who)
				if rounds.day then rounds.day.view:FireClient(who, nil) end
				p = flight:add(who, { loadout = flight.selectedLoadout(who), skin = skin, trail = trail, lookKey = key, area = duel.area, seat = seat, duel = duel })
				who:SetAttribute("InMatch", true)
				pcall(Telemetry.event, who, "Duel", 1, "Step - started", "With - " .. self:against(duel, side), "Size - " .. duel.size)
				self:place(duel, p, side, i)
			end
		end
	end
	self:tell(duel)
end
function Service:place(duel, p, side, i)
	p.side, p.place, p.team = side, i, duel.size > 1 and "team:" .. side or nil
	p.model:SetAttribute("Team", p.team or "")
	duel.pilots[p.id] = p
end
-- A bot with nobody beside it starts at the level of the people it meets (their average); else as DuelRules says.
function Service:startLevel(duel, side, i)
	local levels = self:levels(duel)
	if #levels[side] == 0 and #levels[3 - side] > 0 then return mean(levels[3 - side]) end
	return Rules.botLevel(levels, side, i)
end
function Service:bot(duel, id, side, i, level)
	local start = level or duel.test and duel.test.levels and duel.test.levels[side] or self:startLevel(duel, side, i)
	local _, tier = Rules.skill(require(Root.Generated.Gameplay).bots.profiles, start)
	local loadout, name = self.bots.deal(tier, math.random(1, 1000))
	duel.bots[id] = { start = start, level = start, quietSince = workspace:GetServerTimeNow(), nextAt = 0 }
	local p = self.flight:add(nil, { id = id, name = "Bot", tier = tier, loadout = loadout, loadoutName = name, area = duel.area, seat = self:seat(duel, side, i), duel = duel })
	p.skill = start
	self:place(duel, p, side, i)
	local levels, crashy = self:levels(duel), false
	if #levels[side] == 0 then
		for _, who in duel.seats[3 - side] do crashy = crashy or who ~= "bot" and duel.form[who] ~= nil and duel.form[who].crashy end
	end
	p.flyHigh = crashy and HIGH or nil
end
-- After a round they lost, the bots that are nobody's partner take a plane that does well against their player's (shared/CounterPlane).
function Service:counter(duel)
	local side = duel.lost
	duel.lost = nil
	if not side or #self:levels(duel)[side] > 0 then return end
	local foe
	for _, p in duel.pilots do if p.side ~= side and p.player then foe = p;break end end -- ponytail: two a side, against one of them
	if not foe then return end
	for id in duel.bots do
		local p = duel.pilots[id]
		if p.side == side then p.loadout = Counter.choose(foe.loadout, foe.player:GetAttribute("Level") or 1, self.flight.catalog, Random.new(), p.loadout) end
	end
end
-- What each player's flight record gained since the round began, added to their row for this duel (shared/PilotForm).
function Service:count(duel, now)
	for player, from in duel.from or {} do
		local record = duel.people[player] and self.flight.records[tostring(player.UserId)]
		if not record then continue end
		local row, gained = duel.flown[player] or { seconds = 0 }, Form.read(record)
		row.seconds += (from.downAt or now) - from.at
		for field, n in gained do row[field] = (row[field] or 0) + n - (record == from.record and from.was[field] or 0) end -- (a new match wipes the records)
		duel.flown[player] = row
	end
	duel.from = {}
end
-- Between rounds: a bot of their strength takes the place of whoever left in the middle.
function Service:fill(duel)
	for _, gone in duel.empty do
		duel.serial += 1
		local id = ("duel-bot:%d:%d:%d:%d"):format(duel.id, gone.side, gone.place, duel.serial)
		duel.rules:enter(id, gone.side)
		self:bot(duel, id, gone.side, gone.place, gone.level)
	end
	duel.empty = {}
end

function Service:against(duel, side)
	for _, who in duel.seats[3 - side] do if who ~= "bot" then return "player" end end
	return "bot"
end
-- The desk numbers of a side: the map's left desks come first in `area.seats`, its right ones after them.
function Service:seat(duel, side, i)
	return duel.area.seats[(duel.rules:endOf(side) - 1) * duel.size + i]
end
-- How strong each side's people are, in the order of their places (a new pilot's rating is the start's: a rookie).
function Service:levels(duel)
	local levels = { {}, {} }
	for side, list in duel.seats do
		for _, who in list do if who ~= "bot" and duel.people[who] then table.insert(levels[side], duel.form[who].level) end end
	end
	return levels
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
		p.slow = nil;p.model:SetAttribute("SlowMo", nil)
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
		duel.touched = {}
		for _, p in duel.pilots do
			if p.finishService then p.finishService() end
			p.serviceBusy = false;self.flight:launch(p)
		end
		for _, bot in duel.bots do bot.quietSince, bot.nextAt = now, now + Config.adapt_seconds end
		table.insert(duel.fights, os.clock())
		for player in duel.people do
			local record = self.flight.records[tostring(player.UserId)]
			if record then duel.from[player] = { at = now, record = record, was = Form.read(record) } end
		end
	elseif did == "shown" then
		self:count(duel, now)
		duel.lost = rules.won and 3 - rules.won
		for id, p in duel.pilots do
			if p.side == rules.won and not duel.touched[id] and not rules.out[id] then self:row(duel, id).clean += 1 end
			if rules.won and rules.wins[rules.won] >= Config.wins and p.model:GetAttribute("State") == "FLYING" then p.slow = SLOW;p.model:SetAttribute("SlowMo", SLOW) end -- (the last one, slow)
		end
	elseif did == "rest" or did == "over" then
		if did == "rest" then self:counter(duel) end
		self:home(duel)
		if did == "over" then self:finish(duel, now) else self:asleep(duel) end
	end
	if not self.all[duel.id] then return end -- (nobody left)
	if rules.phase == "REST" and duel.empty[1] then self:fill(duel);did = "rest" end
	if rules.phase == "FIGHT" then
		local flying = duel.test and not next(duel.people)
		for player in duel.people do flying = flying or health(duel.pilots[tostring(player.UserId)]) > 0 end
		if flying then self:follow(duel, now) else rules:botsAlone(now) end
	end
	local pulse = rules:pulse(now)
	if did or pulse ~= duel.pulse or duel.news and rules.phase == "FIGHT" and now - duel.toldAt > 1 then duel.pulse = pulse;self:tell(duel) end
	if rules.phase == "OVER" and now >= duel.answerBy then self:settle(duel) end
end

-- Somebody who touched nothing for two rounds in a row goes back to the match, where the usual rule for the idle waits for them.
function Service:asleep(duel)
	local since = duel.fights[#duel.fights - 1]
	for player in table.clone(duel.people) do
		if since and (self.rounds.playtimeTouch[player] or 0) + 20 < since then -- (the note of a touch comes every 20 seconds at most; none at all: never touched)
			self:leave(player);self.rounds:join(player)
		end
	end
end

-- The bots follow the people they fight, every few seconds while they fly (DuelRules.adapt); never with people on both sides. A bot beside a
-- player is as good as the weaker of those it meets.
function Service:follow(duel, now)
	local levels = self:levels(duel)
	if #levels[1] > 0 and #levels[2] > 0 or duel.test and duel.test.levels then return end
	local weakest
	for id, bot in duel.bots do
		if #levels[duel.pilots[id].side] == 0 then weakest = math.min(weakest or bot.level, bot.level) end
	end
	for id, bot in duel.bots do
		if now < bot.nextAt then continue end
		bot.nextAt = now + Config.adapt_seconds
		local mine, theirs, side = {}, {}, duel.pilots[id].side
		if #levels[side] > 0 then bot.level = weakest or bot.level;self.bots:setSkill(duel.pilots[id], bot.level);continue end
		for _, p in duel.pilots do table.insert(p.side == side and theirs or mine, health(p)) end
		bot.level = Rules.adapt(bot.level, bot.start, duel.rules:lead(3 - side, mean(mine), mean(theirs)), now - bot.quietSince)
		self.bots:setSkill(duel.pilots[id], bot.level)
	end
end

-- What the flight and combat services report about planes in a duel (RoundRuntime passes them on).
function Service:note(duel, id, what, n)
	if not id or duel.rules.phase ~= "FIGHT" then return end
	local row = self:row(duel, id)
	row[what] += n;duel.news = true
end
function Service:row(duel, id)
	duel.tally[id] = duel.tally[id] or { folds = 0, crashes = 0, damage = 0, paid = 0, clean = 0 }
	return duel.tally[id]
end
function Service:hit(attacker, victim, amount)
	local duel = victim.duel
	if not duel or not duel.rules then return end
	local now = workspace:GetServerTimeNow()
	duel.rules:hit(now)
	local bot = duel.bots[victim.id]
	if bot and attacker.side ~= victim.side then bot.quietSince = now end
	if attacker.side ~= victim.side then
		self:note(duel, attacker.id, "damage", amount or 0)
		local taken = duel.touched[victim.id] or 0 -- (health comes back: a plane pays its health once a round, or hitting and waiting would pay for ever)
		if duel.rules.phase == "FIGHT" then self:row(duel, attacker.id).paid += math.clamp(victim.stats.health - taken, 0, amount or 0);duel.touched[victim.id] = taken + (amount or 0) end
	end
end
function Service:down(p, killer)
	if not (p.duel and p.duel.rules) then return end
	self:note(p.duel, p.id, "crashes", 1)
	if killer and killer ~= p.id then
		self:note(p.duel, killer, "folds", 1)
		local other = p.duel.pilots[killer]
		local player, bot = p.player or other and other.player, p.duel.bots[p.id] or p.duel.bots[killer]
		if player and bot and other.side ~= p.side and p.duel.rules.phase == "FIGHT" then
			local fought = p.duel.fought[player] or { {}, {} }
			p.duel.fought[player] = fought
			table.insert(fought[p.player and 2 or 1], Rating.of(bot.level))
		end
	end
	p.duel.rules:down(p.id)
	local from = p.player and p.duel.from[p.player]
	if from then from.downAt = from.downAt or workspace:GetServerTimeNow() end
end
function Service:ready(p)
	if p.duel.rules.phase == "REST" then p.duel.rules:setReady(p.id);self:tell(p.duel) end
end

-- The duel is decided: the Paper, then both are asked: again, or back to the match.
function Service:finish(duel, now)
	duel.scene = duel.rules.winner ~= nil and not duel.rules.left and now + Config.scene_seconds or nil -- (the winners on the roof first: client/WinnersCutscene)
	duel.answers, duel.answerBy, duel.earned = {}, (duel.scene or now) + Config.rest_seconds, {}
	self:count(duel, now) -- (a round cut short by somebody leaving)
	for player, side in duel.people do
		local counts = self:mayPay(player, duel, side)
		local parts, sum = duel.rules:pay(side, duel.tally[tostring(player.UserId)], self:against(duel, side) == "player" or #duel.met[3 - side] > 0)
		local paper, id = counts and sum or 0, ("duel:%s:%d:%d"):format(game.JobId ~= "" and game.JobId or "studio", duel.id, math.floor(now))
		duel.earned[player] = { paper = paper, parts = counts and parts or nil, times = 1 }
		if counts then self:rank(player, duel, side, side == duel.rules.winner, id) end
		local row = duel.flown and duel.flown[player]
		self:learn(player, duel, id)
		if row then self.rounds:reward(player.UserId, id .. ":form", { kind = "statistics", deltas = {}, form = row }) end
		if paper > 0 then
			self.rounds:reward(player.UserId, id, { kind = "finalBonus", finalPaper = paper, finalXP = 0 }, nil, function(input)
				self.rounds:sendProfile(player)
				local earned = duel.earned and duel.earned[player]
				if earned and input.multipliers.paper ~= 1 then earned.times = input.multipliers.paper;self:tell(duel) end -- (2x Paper: the card shows what really came)
			end)
		end
		pcall(Telemetry.event, player, "Duel", 1, side == duel.rules.winner and "Step - won" or "Step - lost", "With - " .. self:against(duel, side), "Size - " .. duel.size)
	end
end
-- The rounds against bots move the player's rating, like a match's fights, so the next bot fits them better (PilotRating.botChange).
function Service:learn(player, duel, id)
	local fought, profile = duel.fought and duel.fought[player], self.rounds.profiles:view(player)
	if not fought or duel.test or not profile or not profile.statistics or not Beginner.graduated(profile) then return end
	local change = Rating.botChange(profile.statistics.rating, profile.statistics.rated, fought[1], fought[2])
	self.rounds:reward(player.UserId, id .. ":rating", { kind = "statistics", deltas = {}, rating = change }, nil, function()
		local now = self.rounds.profiles:view(player)
		if now and player.Parent then self.rounds:pilotRating(player, now) end
	end)
end
-- The duel in the save: a win for the chalkboard's Duels column, and the Rank Points it moves (beginners have none yet).
function Service:rank(player, duel, side, won, id)
	local profile, change = self.rounds.profiles:view(player), nil
	if profile and profile.statistics and Beginner.graduated(profile) then
		local foes, person = {}, false
		for _, who in duel.met[3 - side] do table.insert(foes, who.strength);person = true end
		for pilot, bot in duel.bots do
			if duel.pilots[pilot] and duel.pilots[pilot].side ~= side then table.insert(foes, Rating.of(bot.level)) end
		end
		change = RankPoints.duel((RankPoints.of(profile.rank)), foes, won, duel.size, person)
	end
	if won or change and change ~= 0 then self.rounds:reward(player.UserId, id .. ":rank", { kind = "statistics", deltas = won and { duelWins = 1 } or {}, rankChange = change }) end
end
-- The same two people pay each other at most paid_a_day times a day, whichever server it is in (the save's extensions.met; `paid`: here, while
-- the save is on its way).
function Service:mayPay(player, duel, side)
	local ok, day, ids, profile = true, os.time() // 86400, {}, self.rounds.profiles:view(player)
	local met = profile and type(profile.extensions) == "table" and profile.extensions.met
	for _, other in duel.met[3 - side] do -- (somebody who left counts as well)
		local key = day .. ":" .. player.UserId .. ":" .. other.id
		self.paid[key] = math.max(self.paid[key] or 0, met and met.day == day and met.times[tostring(other.id)] or 0) + 1
		ok = ok and self.paid[key] <= Config.paid_a_day
		table.insert(ids, other.id)
	end
	if ids[1] then
		self.rounds:reward(player.UserId, ("duel:%s:%d:%d:met"):format(game.JobId ~= "" and game.JobId or "studio", duel.id, math.floor(workspace:GetServerTimeNow())), { kind = "statistics", deltas = {}, met = { day = day, ids = ids } })
	end
	return ok
end

-- The Dev menu: this round decides the duel, and is won now (to see its end).
function Service:devWin(player)
	local duel = self.of[player]
	local rules, side = duel and duel.rules, duel and duel.people[player]
	if not rules or rules.phase ~= "FIGHT" then return end
	rules.wins[side] = Config.wins - 1
	for id, theirs in rules.side do if theirs ~= side then rules:down(id) end end
end

-- again: true, false or (two a side) "rivals": with my partner, against somebody else.
function Service:answer(player, again)
	local duel = self.of[player]
	if not duel or not duel.answers or duel.answers[player] ~= nil then return end
	duel.answers[player] = again == true or duel.size > 1 and again == "rivals" and "rivals"
	if duel.size > 1 and not duel.answers[player] then self:free(duel, player);self.rounds:join(player) end
	if self:answered(duel) or duel.size == 1 and not again then self:settle(duel) else self:tell(duel) end
end
function Service:answered(duel)
	for each in duel.people do if duel.answers[each] == nil then return false end end
	return true
end
-- Two a side: whoever wants new rivals takes their partner along to look for them; the rest play again, bots in the empty places.
function Service:settleTwo(duel)
	local going = { {}, {} }
	for side, list in duel.seats do
		local rivals = false
		for _, who in list do rivals = rivals or duel.answers[who] == "rivals" end
		for i, who in list do
			if who == "bot" then continue end
			local here = duel.people[who]
			local answer = here and duel.answers[who]
			if answer and not rivals then continue end
			list[i] = "bot"
			if here then
				self:free(duel, who)
				if answer then table.insert(going[side], who) else self.rounds:join(who) end
			end
		end
	end
	local one, two = self.rounds.lobby:rivals(going[1]), self.rounds.lobby:rivals(going[2])
	if one and two then one.refused[two] = true end
end
-- Everybody said again: the same people, a new duel on the same map. One no, or no answer: all go back.
function Service:settle(duel)
	local again = true
	if duel.size > 1 then self:settleTwo(duel) end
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
	local side = duel.people[player]
	if duel.rules and duel.rules.phase ~= "OVER" and duel.fights[1] and self:mayPay(player, duel, side) then -- leaving loses it
		self:rank(player, duel, side, false, ("duel:%s:%d:left"):format(game.JobId ~= "" and game.JobId or "studio", duel.id))
	end
	self:free(duel, player)
	if not duel.rules then return end -- (its map is still going up: `start` looks again)
	local over = duel.rules.phase == "OVER"
	for at, list in duel.seats do
		local i = table.find(list, player)
		if i and not over then list[i] = "bot";table.insert(duel.empty, { side = at, place = i, level = duel.form[player].level }) end
	end
	duel.rules:leave(tostring(player.UserId), workspace:GetServerTimeNow())
	if not next(duel.people) then self:close(duel)
	elseif over then if duel.size == 1 or self:answered(duel) then self:settle(duel) else self:tell(duel) end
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
	if self.rounds.day then self.rounds.day.text = nil end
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
	duel.news, duel.toldAt = nil, workspace:GetServerTimeNow()
	for id, p in duel.pilots do
		local row = duel.tally[id] or {}
		table.insert(planes, { id = id, name = p.name, side = p.side, bot = duel.bots[id] ~= nil, ready = rules.ready[id] == true, down = rules.out[id] == true, loadout = p.loadout, skin = p.skin, userId = p.player and p.player.UserId,
			level = p.player and p.player:GetAttribute("Level") or p.level or 1, rank = p.player and p.player:GetAttribute("Rank") or p.rank or 1, prestige = p.player and p.player:GetAttribute("Prestige") or p.prestige or 0,
			folds = row.folds or 0, crashes = row.crashes or 0, damage = math.floor((row.damage or 0) + .5) })
	end
	for player, side in duel.people do
		self.view:FireClient(player, { phase = rules.phase, untilAt = rules.phase == "OVER" and duel.answerBy or rules.untilAt, wins = rules.wins, round = rules.round, won = rules.won, side = side,
			planes = planes, pulse = duel.pulse, winner = rules.winner, left = rules.left, size = duel.size, map = duel.map,
			paper = duel.earned and duel.earned[player], scene = rules.phase == "OVER" and duel.scene or nil, roof = duel.roof, again = duel.answers and duel.answers[player] })
	end
end
return Service
