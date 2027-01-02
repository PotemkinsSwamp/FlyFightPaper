-- One record per match, kept in the data store MatchRecords so tools/read_matches.py can answer balance questions
-- (docs/plan/TELEMETRY-PLAN.md "The match record", Alan 2026-12-20): who flew what, how it did, who folded whom and with
-- which mechanics in play, and who got away. RoundRuntime feeds it; nothing here changes the game, and every call there is pcall'd.
-- It holds no name and no account number: a person is `who`, a throwaway code that lasts one visit to one server.
-- Short keys (a row is written often):
--   pilots[i]: who | bot (tier), skill (a bot's, 0 to 5), level, matches (played before), ask (a new player whose first desk asked: lesson or play), rating, help (aim help at the end, 1 to 0: AimTuner), team, place, won, done (a counted match), points, paper (earned, as the report card shows it),
--     by (points by source), folds, deaths, assists, st (seconds per plane state), quiet (flying, no fight for 15 s),
--     ms = {frame, cpu, gpu, physics, ours (our drawing scripts bound to the frame), all (and those on RenderStepped, from 2026-12-30)} = {middle, slowest 5%} of a frame on that device,
--     lands, repairs, pickups, bounces (walls hit and survived in a beginner's room), wallAt (when, the first 20), healed (health that came back in the air, in whole planes), again (quick launches after going down), brake (seconds), device, input, fps, low (worst second), light {off, on (frames a second flying before and after the device was found slow, this visit), long (longest frame after, ms), cpu (ms this device takes over LightMode's sum: a fast PC 0.75)}, ping, left {t, how, state, later (by way of the menu)}, test
--   pilots[i].planes[j]: body, nose, wings, tail, guns, booster, skin, test, s (seconds flying), boost (seconds), shots,
--     hits, dmg (each by weapon), took, folds, deaths, assists
--   folds: t, b + bp (folder and plane), v + vp (victim and plane), how, w (last weapon), by (damage by weapon), secs
--     (first hit to fold), dist, hits, hp (folder's health left, 0 to 1), vhp (victim's at the first hit), boost, lock, far,
--     spit (stuck on the victim), help (assists), air (the victim's seconds in the air), zone, run (what the victim tried),
--     into (a crash: what was hit), empty (it had no Lift left)
--   steps: how smoothly the server ran in this match: steps a second (60 is whole), its worst second, its longest step in ms, slow = {t, steps, longest step in ms, the most of
--     {bots', combat's and flight's step in ms, hit shapes being built, the bots' town map being made}} of each second under 45
--   pilots[i].still: other planes standing still on that player's screen (client Report.stills): n times over 0.2 s, one = the longest, all = all of them at once (ms),
--     list = each time all of them stopped: t (when it ended), ms, and the KB a second then arriving (data, physics)
--   away: a chased plane not hit again for 15 s: t, v + vp, b + bp (last to hit it), hp, n (hits), run
--   run: boost, pickup, brake, desk, cloud, duct
local Run = game:GetService("RunService")
local Http = game:GetService("HttpService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Config = require(Root.Generated.Gameplay)
local Rules = require(Root.Shared.CombatRules)
local Telemetry = require(script.Parent.Telemetry)

local CALM = Config.combat.assist_window_seconds -- this long without a hit and a fight is over
local MOST = 1500 -- rows of each kind a match keeps (a full match has a few hundred)
local NOT_A_DEATH = { fresh = true, vacancy = true, round_end = true }
local studio = Run:IsStudio()
local ok, store = pcall(function() return not studio and game:GetService("DataStoreService"):GetDataStore("MatchRecords") or nil end)
if not ok then store = nil end

local Record = {}
Record.__index = Record
local steps = { total = 0, seconds = 0, low = 999, long = 0, slow = {} } -- since the match began (one match at a time on a server)
do
	local count, clock, long, busy = 0, 0, 0, {}
	Run.Heartbeat:Connect(function(dt)
		count += 1; clock += dt; steps.long = math.max(steps.long, dt * 1000); long = math.max(long, dt * 1000)
		if Record.work then for i, n in { Record.work() } do busy[i] = math.max(busy[i] or 0, n) end end -- (Bootstrap: what the server is busy with)
		if clock < 1 then return end
		local rate = math.round(count / clock)
		steps.total += rate; steps.seconds += 1; steps.low = math.min(steps.low, rate)
		if rate < 45 and #steps.slow < 60 then 
			for i, n in busy do busy[i] = math.round(n) end
			table.insert(steps.slow, { workspace:GetServerTimeNow(), rate, math.round(long), busy })
		end
		count, clock, long, busy = 0, 0, 0, {}
	end)
end
local visitors = setmetatable({}, { __mode = "k" }) -- player -> who, device, input

local function visitor(player)
	local v = visitors[player]
	if not v then v = { who = Http:GenerateGUID(false):sub(1, 8) }; visitors[player] = v end
	return v
end
local function add(list, key, n) list[key] = (list[key] or 0) + n end
local function short(n) return type(n) == "number" and n == n and math.abs(n) < 1e9 and math.round(n * 10) / 10 or nil end
local function share(n) return type(n) == "number" and n == n and math.round(math.clamp(n, 0, 1) * 100) / 100 or nil end
local function tidy(list) -- a counter table with its numbers shortened, nil when empty
	if not list or next(list) == nil then return nil end
	local t = {}
	for key, n in list do t[key] = short(n) end
	return t
end
local function health(p)
	local now, most = p.model:GetAttribute("Health"), p.model:GetAttribute("OriginalHealth") or p.model:GetAttribute("MaxHealth")
	return now and most and most > 0 and share(now / most) or nil
end
local function boosted(p, now) return now - (p.boostedAt or -math.huge) < 3 end

function Record.new(now, facts)
	steps.total, steps.seconds, steps.low, steps.long, steps.slow = 0, 0, 999, 0, {}
	return setmetatable({ t0 = now, facts = facts, pilots = {}, order = {}, folds = {}, away = {}, chases = {}, fights = {} }, Record)
end

-- What the client knows: how it is played and how smoothly (Report.perf, every 30 s in a match). Untrusted.
local INPUTS = { Touch = "touch", Gamepad = "gamepad", KeyboardAndMouse = "mouse" }
function Record:perf(player, input, rates, now)
	local v = visitor(player)
	v.input = INPUTS[input] or v.input
	local me = self.pilots[tostring(player.UserId)]
	if not me or type(rates) ~= "table" or now - (me.perfAt or -math.huge) < 20 then return end
	me.perfAt = now
	local average, low = rates[1], rates[2]
	if type(average) ~= "number" or type(low) ~= "number" or average ~= average or low ~= low then return end
	local off, on, long = rates[3], rates[4], rates[5]
	if type(off) == "number" and type(on) == "number" and type(long) == "number" and off == off and long == long and (on > 0 or off > 0) then
		me.light = { off = math.round(math.clamp(off, 0, 999)), on = math.round(math.clamp(on, 0, 999)), long = math.round(math.clamp(long, 0, 99999)), cpu = type(rates[6]) == "number" and rates[6] == rates[6] and math.round(math.clamp(rates[6], 0, 999) * 10) / 10 or nil }
	end
	local count, one, all = rates[7], rates[8], rates[9]
	if type(count) == "number" and type(one) == "number" and type(all) == "number" and count == count and one == one and all == all then
		local s = me.still or { n = 0, one = 0, all = 0 }
		me.still = { n = s.n + math.round(math.clamp(count, 0, 9999)), one = math.max(s.one, math.round(math.clamp(one, 0, 99999))), all = math.max(s.all, math.round(math.clamp(all, 0, 99999))), list = s.list or {} }
		for i = 1, 20 do
			local each = type(rates[10]) == "table" and rates[10][i]
			if type(each) ~= "table" or #me.still.list >= 60 then break end
			table.insert(me.still.list, { t = short((tonumber(each.at) or 0) - self.t0), ms = short(each.ms), data = short(each.data), physics = short(each.physics) })
		end
	end
	-- Where the time of a frame goes on this device: {middle, slowest 5%} in ms, the last half minute's.
	if type(rates[11]) == "table" then
		me.ms = {}
		for _, name in { "frame", "cpu", "gpu", "physics", "ours", "all" } do
			local each = rates[11][name]
			local middle, slow = type(each) == "table" and tonumber(each[1]), type(each) == "table" and tonumber(each[2])
			if middle and slow and middle == middle and slow == slow then me.ms[name] = { short(math.clamp(middle, 0, 9999)), short(math.clamp(slow, 0, 9999)) } end
		end
	end
	me.frames = (me.frames or 0) + math.clamp(average, 0, 999)
	me.reports = (me.reports or 0) + 1
	me.low = math.min(me.low or 999, math.clamp(low, 0, 999))
	me.ping = (me.ping or 0) + player:GetNetworkPing() * 1000
end
function Record.deviceOf(player) return visitors[player] and visitors[player].device or "other" end
function Record.device(player, text)
	local kind = type(text) == "string" and text:match("^(%a+)")
	visitor(player).device = (kind == "phone" or kind == "tablet" or kind == "pc") and kind or "other"
end

-- The plane a pilot flies now; a new row only when the build or the skin is a new one.
function Record:plane(p, me)
	if me.plane and me.loadout == p.loadout and me.skin == p.skin and me.up == p.conditions then return me.plane end
	me.loadout, me.skin, me.up = p.loadout, p.skin, p.conditions
	local l, guns = p.loadout, {}
	for _, gun in ipairs(l.weapon_mounts or {}) do if gun then table.insert(guns, gun) end end
	table.sort(guns)
	local row = { body = l.body, nose = l.nose, wings = l.wings, tail = l.tail, guns = guns, booster = l.utility or nil, skin = p.skin or nil,
		up = p.player and p.conditions or nil, -- its parts' upgrades, body nose wings tail (PartUpgrades.plane); a bot's has none
		test = p.testLoadout ~= nil or nil }
	local key = Http:JSONEncode({ l.body, l.nose, l.wings, l.tail, guns, l.utility or "", p.skin or "", row.test or false, row.up or "" })
	local index = me.builds[key]
	if not index then
		table.insert(me.row.planes, row)
		index = #me.row.planes
		me.builds[key] = index
		for _, count in { "s", "boost", "took", "folds", "deaths", "assists" } do row[count] = 0 end
		row.shots, row.hits, row.dmg = {}, {}, {}
	end
	me.plane, me.at = me.row.planes[index], index
	return me.plane
end

-- A new plane in the match (RoundRuntime:bind). about: level, matches, test (the owner's test account).
function Record:life(p, about, now)
	local me = self.pilots[p.id]
	if not me then
		local person = p.player and visitor(p.player)
		me = { id = p.id, index = #self.order + 1, builds = {}, from = now, repairedAt = p.repairedAt or 0, pickupUntil = p.pickupUntil or 0,
			row = { who = person and person.who, bot = not person and (p.tier or "bot") or nil, skill = not person and p.skill and math.floor(p.skill * 10 + .5) / 10 or nil, planes = {}, st = {}, quiet = 0, lands = 0, repairs = 0, pickups = 0, bounces = 0, wallAt = {}, healed = 0, again = 0, brake = 0, refills = 0, pay = {} }, bouncedAt = p.bouncedAt or 0, healedAll = p.healedAll or 0, healed = 0, again = p.quickLaunches or 0 }
		for key, value in about or {} do me.row[key] = value end
		me.player = person and p.player
		table.insert(self.order, me)
		self.pilots[p.id] = me
	end
	me.row.left, me.air, me.fightAt = nil, 0, nil
	self.chases[p.id], self.fights[p.id] = nil, {}
	self:plane(p, me)
end

function Record:shot(p, weapon)
	local me = self.pilots[p.id]
	if me and weapon then add(self:plane(p, me).shots, weapon, 1) end
end

-- Before the health goes down. soak: a stuck spitball soaking through (damage, not a hit). locked: an eraser that was homing.
function Record:hit(attacker, victim, amount, weapon, soak, locked, now)
	local a, v = self.pilots[attacker.id], self.pilots[victim.id]
	if not a or not v then return end
	weapon = weapon or "?"
	local mine, theirs = self:plane(attacker, a), self:plane(victim, v)
	if not soak then add(mine.hits, weapon, 1) end
	add(mine.dmg, weapon, amount)
	theirs.took += amount
	a.fightAt, v.fightAt = now, now
	local list = self.fights[victim.id]
	local fight = list[attacker.id]
	if not fight or now - fight.last > CALM then
		fight = { at = now, hp = health(victim), hits = 0, by = {} }
		list[attacker.id] = fight
	end
	fight.last = now
	add(fight.by, weapon, amount)
	local chase = self.chases[victim.id]
	if not chase then chase = { hits = 0, run = {} }; self.chases[victim.id] = chase end
	chase.last, chase.from, chase.plane = now, attacker, a.at
	if soak then return end
	fight.hits += 1; chase.hits += 1
	fight.dist = (attacker.body.Position - victim.body.Position).Magnitude
	fight.boost, fight.lock = boosted(attacker, now) or nil, locked or nil
	fight.spit = victim.model:GetAttribute("Spitballs")
end

local function where(position)
	return position.Y > Config.world.height_studs and "Ducts" or Telemetry.zone(position)
end
local function run(chase) return chase and next(chase.run) and chase.run or nil end

-- A plane is down. killer: the pilot who gets the fold, or nil (a crash). facts: RoundRuntime:combatDeath's.
function Record:fold(victim, killer, how, weapon, assists, far, facts, now)
	local v = self.pilots[victim.id]
	if not v or NOT_A_DEATH[how] or how == "left" then return end
	local theirs = self:plane(victim, v)
	theirs.deaths += 1
	local chase = self.chases[victim.id]
	self.chases[victim.id] = nil
	for _, helper in assists do
		local h = self.pilots[helper.id]
		if h then self:plane(helper, h).assists += 1 end
	end
	local row = { t = short(now - self.t0), v = v.index, vp = v.at, how = how, help = #assists > 0 and #assists or nil, air = short(v.air),
		zone = where(victim.body.Position), run = run(chase) }
	if how == "crash" and victim.how then row.into, row.empty = victim.how.thing, victim.how.outOfLift or nil end
	local k = killer and killer ~= victim and self.pilots[killer.id]
	if k then
		self:plane(killer, k).folds += 1
		row.b, row.bp, row.w, row.far, row.hp = k.index, k.at, weapon, far or nil, share(facts and facts.folderHealth)
		local fight = self.fights[victim.id][killer.id]
		if fight then
			row.by, row.secs, row.hits, row.vhp, row.boost, row.lock, row.spit = tidy(fight.by), short(now - fight.at), fight.hits, fight.hp, fight.boost, fight.lock, fight.spit
			row.dist = fight.dist and math.round(fight.dist)
		end
	end
	if #self.folds < MOST then table.insert(self.folds, row) end
end

function Record:refill(p)
	local me = self.pilots[p.id]
	if me then me.row.refills += 1 end
end
-- Paper from FlightPay, by what it was for.
function Record:pay(id, what, paper)
	local me = self.pilots[id]
	if me then add(me.row.pay, what, paper) end
end

-- Every RoundRuntime step, for each plane in the match. eraser: the chalk eraser (its cloud hides planes).
function Record:tick(p, dt, now, eraser)
	local me = self.pilots[p.id]
	if not me then return end
	local row, state = me.row, p.model:GetAttribute("State")
	add(row.st, state, dt)
	if state ~= me.state then
		if state == "DESK" and me.state == "LANDING" then row.lands += 1 end
		if state == "FLYING" then me.from = now end
		me.state = state
	end
	if (p.repairedAt or 0) > me.repairedAt then me.repairedAt = p.repairedAt; row.repairs += 1 end
	if (p.pickupUntil or 0) > me.pickupUntil then me.pickupUntil = p.pickupUntil; row.pickups += 1 end
	if (p.quickLaunches or 0) > me.again then row.again += p.quickLaunches - me.again; me.again = p.quickLaunches end
	if (p.bouncedAt or 0) > me.bouncedAt then me.bouncedAt = p.bouncedAt; row.bounces += 1; if #row.wallAt < 20 then table.insert(row.wallAt, short(now - self.t0)) end end
	local healed = p.healedAll or 0
	if healed > me.healedAll then me.healed += healed - me.healedAll; row.healed = math.round(me.healed * 100) / 100 end
	me.healedAll = healed -- (a new plane from the menu starts at none)
	local boosting, braking = false, false
	if state == "FLYING" then
		local plane = self:plane(p, me)
		boosting, braking = p.model:GetAttribute("Boosting") == true, p.model:GetAttribute("Braking") == true
		plane.s += dt; me.air += dt
		if boosting then plane.boost += dt end
		if braking then row.brake += dt end
		if now - math.max(me.fightAt or 0, me.from) > CALM then row.quiet += dt end
	end
	local chase = self.chases[p.id]
	if not chase or state == "DESTROYED" then return end
	local tried, position = chase.run, p.body.Position
	if boosting then tried.boost = true end
	if braking then tried.brake = true end
	if now < (p.pickupUntil or 0) then tried.pickup = true end
	if state == "LANDING" or state == "DESK" then tried.desk = true end
	if position.Y > Config.world.height_studs then tried.duct = true end
	if not tried.cloud and eraser and Rules.chalkBlocks(eraser, chase.from.body.Position, position, now, Config.world.chalk_eraser) then tried.cloud = true end
	if now - chase.last < CALM then return end
	self.chases[p.id] = nil
	local from = self.pilots[chase.from.id]
	if #self.away < MOST then
		table.insert(self.away, { t = short(now - self.t0), v = me.index, vp = me.at, b = from and from.index, bp = chase.plane, hp = health(p), n = chase.hits, run = run(chase) })
	end
end

-- Out of the match before its end. how: "game" (left the game), "menu", or "room" (a bot giving up its seat).
function Record:leave(p, how, now)
	local me = self.pilots[p.id]
	if not me then return end
	me.row.left = { t = short(now - self.t0), how = how, state = me.state or p.model:GetAttribute("State") } -- (the last step's: leaving destroys the plane first)
	self.chases[p.id] = nil
end

-- Left the game from the menu, after leaving the match: that is leaving the game. True when it was so.
function Record:gone(player)
	local me = self.pilots[tostring(player.UserId)]
	local left = me and not self.saved and me.row.left
	if not left or left.how ~= "menu" then return false end
	left.how, left.later = "game", true
	return true
end

-- The whole match as one plain table. result and earnings: the match engine's (nil when the server closes mid-match).
function Record:table(now, result, earnings, paid)
	local out = { v = 1, secs = short(now - self.t0), pilots = {}, folds = self.folds, away = self.away }
	for key, value in self.facts or {} do out[key] = value end
	if steps.seconds > 0 then
		out.steps = { avg = math.round(steps.total / steps.seconds), low = steps.low, long = math.round(steps.long), slow = {} }
		for i, each in steps.slow do out.steps.slow[i] = { short(each[1] - self.t0), each[2], each[3], each[4] } end
	end
	if result then out.why, out.teams, out.draw, out.team = result.reason, result.teams, result.draw or nil, result.winningTeam end
	for _, me in self.order do
		local id, row = me.id, table.clone(me.row)
		row.st, row.quiet, row.brake, row.planes = tidy(row.st), short(row.quiet), short(row.brake), {}
		row.pay = next(row.pay) and row.pay or nil
		for i, plane in me.row.planes do
			local copy = table.clone(plane)
			copy.s, copy.boost, copy.took, copy.shots, copy.hits, copy.dmg = short(plane.s), short(plane.boost), short(plane.took), tidy(plane.shots), tidy(plane.hits), tidy(plane.dmg)
			row.planes[i] = copy
		end
		local v = me.player and visitors[me.player]
		if v then row.device, row.input = v.device, v.input end
		if me.reports then row.fps, row.low, row.ping = math.round(me.frames / me.reports), math.round(me.low), math.round(me.ping / me.reports) end
		row.light, row.still, row.ms = me.light, me.still, me.ms
		if typeof(me.player) == "Instance" then row.help = share(me.player:GetAttribute("EasyAim")) end
		out.pilots[me.index] = row
		for place, each in result and result.participants or {} do
			if each.key ~= id then continue end
			row.place, row.team, row.won, row.done = each.present and place or nil, each.teamId, each.victory or nil, each.completion or nil
			row.points, row.rating, row.folds, row.deaths, row.assists = each.contribution, short(each.rating), each.kills, each.deaths, each.assists
			row.paper = paid and paid[id]
		end
		for _, earned in earnings or {} do
			if earned.participantKey == id then
				row.by = row.by or {}
				add(row.by, earned.kind, earned.points)
			end
		end
	end
	return out
end

-- Every build a pilot flew this match (Telemetry's BuildFlown: it used to count only the last).
function Record:builds(id) return self.pilots[id] and self.pilots[id].row.planes or {} end

-- Kept once. Studio never touches the live store: its last record waits on ServerStorage's MatchRecord attribute (JSON).
function Record:save(now, result, earnings, paid)
	if self.saved then return end
	self.saved = true
	local people = false
	for _, me in self.order do people = people or me.player ~= nil end
	if not people then return end
	local out = self:table(now, result, earnings, paid)
	if studio then
		Record.last = out
		game:GetService("ServerStorage"):SetAttribute("MatchRecord", Http:JSONEncode(out))
	elseif store then
		local key = os.date("!%Y-%m-%d_%H%M%S", os.time()) .. "_" .. Http:GenerateGUID(false):sub(1, 8)
		for try = 1, 3 do
			if pcall(store.SetAsync, store, key, out) then return end
			task.wait(5 * try)
		end
	end
end

return Record
