local Record = require(game.ServerScriptService.FlyFightPaper.MatchRecord)
local Http = game:GetService("HttpService")
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
local function pilot(id, tier, guns, booster)
	local a = { State = "FLYING", Health = 120, MaxHealth = 120 }
	return { id = id, kind = tier and "bot" or "human", tier = tier, body = { Position = Vector3.new(5000, 20, 5000) },
		player = not tier and { UserId = tonumber(id), GetNetworkPing = function() return 0.05 end } or nil,
		loadout = { body = "body_slim", nose = "nose_0", wings = "wings_1", tail = "tail_0", weapon_mounts = guns, utility = booster },
		model = { GetAttribute = function(_, k) return a[k] end, SetAttribute = function(_, k, v) a[k] = v end } }
end
local function match()
	local r = Record.new(100, { mode = "FFA", n = 1 })
	local me, bot = pilot("987654321", nil, { "pellet", "staple", "pellet", false }, "boost_band"), pilot("bot:1", "ace", { "pencil" })
	r:life(me, { level = 7, matches = 2 }, 100)
	r:life(bot, nil, 100)
	return r, me, bot
end
function Spec.run()
	local output, test = Suite.new()
	test("a fold keeps who, both planes, how long, how far, the health left and the weapons' shares", function()
		local r, me, bot = match()
		bot.body = { Position = Vector3.new(5000, 20, 5300) }
		me.boostedAt = 101
		r:tick(bot, 4, 102)
		r:shot(me, "pellet"); r:shot(me, "staple")
		r:hit(me, bot, 30, "pellet", false, false, 102)
		r:hit(me, bot, 90, "staple", false, false, 103)
		r:fold(bot, me, "weapon", "staple", {}, false, { folderHealth = 0.5 }, 103)
		local out = r:table(110)
		local f, plane = out.folds[1], out.pilots[1].planes[1]
		assert(f.b == 1 and f.bp == 1 and f.v == 2 and f.vp == 1 and f.how == "weapon" and f.w == "staple")
		assert(f.by.pellet == 30 and f.by.staple == 90 and f.secs == 1 and f.dist == 300 and f.hits == 2)
		assert(f.hp == 0.5 and f.vhp == 1 and f.boost == true and f.air == 4 and f.zone == "Open air" and f.t == 3)
		assert(table.concat(plane.guns, "+") == "pellet+pellet+staple" and plane.booster == "boost_band")
		assert(plane.folds == 1 and plane.shots.pellet == 1 and plane.hits.staple == 1 and plane.dmg.staple == 90)
		assert(out.pilots[2].planes[1].deaths == 1 and out.pilots[2].planes[1].took == 120 and out.pilots[2].bot == "ace")
	end)
	test("soaking is damage but never a hit", function()
		local r, me, bot = match()
		r:hit(me, bot, 1, "spitball", true, false, 101)
		local plane = r:table(102).pilots[1].planes[1]
		assert(plane.hits == nil and plane.dmg.spitball == 1)
	end)
	test("a chased plane not hit for 15 s got away, with what it tried; a folded one didn't", function()
		local r, me, bot = match()
		r:hit(bot, me, 60, "pencil", false, false, 101)
		me.model:SetAttribute("Health", 60); me.model:SetAttribute("Boosting", true)
		r:tick(me, 0.1, 102)
		me.model:SetAttribute("Boosting", false)
		r:tick(me, 0.1, 115)
		assert(#r.away == 0, "too soon")
		r:tick(me, 0.1, 116)
		r:tick(me, 0.1, 140)
		local row = r:table(140).away[1]
		assert(#r.away == 1 and row.v == 1 and row.b == 2 and row.hp == 0.5 and row.n == 1 and row.run.boost and not row.run.duct)
		r:hit(bot, me, 60, "pencil", false, false, 150)
		me.body = { Position = Vector3.new(0, 700, 0) }
		r:tick(me, 0.1, 151)
		r:fold(me, bot, "weapon", "pencil", {}, false, nil, 152)
		r:tick(me, 0.1, 170)
		assert(#r.away == 1 and r.folds[1].run.duct and r.folds[1].zone == "Ducts" and r.folds[1].secs == 2, "a new fight starts its own clock")
	end)
	test("changing planes mid-match keeps each plane apart; the first one again is the same row", function()
		local r, me = match()
		local first = me.loadout
		r:tick(me, 10, 101)
		me.loadout = { body = "body_heavy", nose = "nose_0", wings = "wings_1", tail = "tail_0", weapon_mounts = { "pencil" } }
		r:life(me, nil, 120); r:tick(me, 5, 121)
		me.loadout = table.clone(first)
		r:life(me, nil, 130); r:tick(me, 1, 131)
		local planes = r:table(140).pilots[1].planes
		assert(#planes == 2 and planes[1].s == 11 and planes[2].s == 5 and planes[2].guns[1] == "pencil" and #r:builds("987654321") == 2)
	end)
	test("a leaver stays in the record; a crash has no folder; a fresh plane is no death", function()
		local r, me, bot = match()
		r:fold(me, nil, "crash", nil, {}, false, {}, 105)
		r:fold(bot, nil, "fresh", nil, {}, false, {}, 105)
		me.model:SetAttribute("State", "DESK"); r:tick(me, 0.1, 108.9)
		me.model:SetAttribute("State", "DESTROYED") -- (the game does this as they leave: not where they were)
		r:leave(me, "game", 109)
		local out = r:table(200)
		assert(#out.folds == 1 and out.folds[1].b == nil and out.pilots[1].left.t == 9 and out.pilots[1].left.state == "DESK" and out.pilots[1].planes[1].deaths == 1)
	end)
	test("a crash keeps what was hit; walls survived are counted", function()
		local r, me = match()
		me.bouncedAt = 101; r:tick(me, 0.1, 101); r:tick(me, 0.1, 102)
		me.bouncedAt = 103; r:tick(me, 0.1, 103)
		me.how = { kind = "crash", thing = "tube-tower", outOfLift = false }
		r:fold(me, nil, "crash", nil, {}, false, {}, 105)
		local out = r:table(200)
		assert(out.pilots[1].bounces == 2 and out.folds[1].into == "tube-tower" and out.folds[1].empty == nil)
	end)
	test("out of the game by way of the menu counts as leaving the game, once", function()
		local r, me = match()
		assert(r:gone(me.player) == false, "still flying: leave says it")
		r:leave(me, "menu", 105)
		assert(r:gone(me.player) == true and r:gone(me.player) == false)
		assert(r:table(200).pilots[1].left.how == "game" and r:table(200).pilots[1].left.later)
	end)
	test("the result, the points by source, the frame rate and the way it is played", function()
		local r, me = match()
		r:perf(me.player, "Touch", { 58, 31, 27.4, 44.6, 180, 6.44, 4, 812.4, 390.2, { { at = 120, ms = 390.2, data = 12.34, physics = 8 }, { at = 0 / 0, ms = "x" }, 7 }, { frame = { 16.7, 24.2 }, gpu = { 0 / 0, 1 }, odd = { 1, 2 } } }, 130)
		r:perf(me.player, "Touch", { 900, 1 }, 131) -- too soon: dropped
		r:perf(me.player, "Touch", { 0 / 0, 1 }, 170); r:perf(me.player, "Touch", "junk", 200)
		Record.device(me.player, "phone touch 750x381")
		local out = r:table(400, { reason = "timer", teams = {}, participants = {
			{ key = "bot:1", present = true, victory = true, completion = true, contribution = 900, rating = 1600, kills = 8, deaths = 1, assists = 0 },
			{ key = "987654321", present = true, completion = true, contribution = 300, rating = 1000, kills = 2, deaths = 5, assists = 1 } } },
			{ { participantKey = "987654321", kind = "fold", points = 200 }, { participantKey = "987654321", kind = "zone", points = 60 }, { participantKey = "987654321", kind = "zone", points = 40 } })
		local row = out.pilots[1]
		assert(row.place == 2 and not row.won and row.folds == 2 and row.rating == 1000 and row.level == 7 and row.matches == 2)
		assert(row.by.fold == 200 and row.by.zone == 100 and row.fps == 58 and row.low == 31 and row.ping == 50)
		assert(row.ms.frame[1] == 16.7 and row.ms.frame[2] == 24.2 and not row.ms.gpu and not row.ms.odd)
		assert(row.light.off == 27 and row.light.on == 45 and row.light.long == 180 and row.light.cpu == 6.4, "light mode's own numbers")
		assert(row.still.n == 4 and row.still.one == 812 and row.still.all == 390 and #row.still.list == 2 and row.still.list[1].ms == 390.2 and row.still.list[1].data == 12.3 and row.still.list[2].ms == nil, "other planes standing still")
		assert(type(row.still.list[1].t) == "number" and out.steps == nil or type(out.steps.slow) == "table")
		assert(row.input == "touch" and row.device == "phone" and out.pilots[2].won and out.why == "timer")
	end)
	test("no account number and no name in what is kept, and it is small", function()
		local r, me, bot = match()
		me.name, bot.name = "SomePlayer", "Bot"
		for i = 1, 300 do
			r:hit(me, bot, 40, "pellet", false, false, 100 + i)
			r:fold(bot, me, "weapon", "pellet", {}, false, { folderHealth = 1 }, 100 + i)
		end
		local text = Http:JSONEncode(r:table(500))
		assert(not text:find("987654321") and not text:find("SomePlayer"))
		assert(#text < 100000, #text .. " letters")
	end)
	return output
end
return Spec
