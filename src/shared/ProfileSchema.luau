-- Bounded JSON persistence contract. No load failure is interpreted as a new account.
local Economy = require(script.Parent.EconomyRules)
local Commerce = require(script.Parent.CommerceRules)
local Playtime = require(script.Parent.PlaytimeRules)
local Missions = require(script.Parent.Missions)
local Looks = require(script.Parent.LooksRules)
local Emotes = require(script.Parent.EmoteRules)
local Capsule = require(script.Parent.Capsule)
local EconomyConfig = require(script.Parent.Parent.Generated.Economy)
local Config = require(script.Parent.Parent.Generated.Server)
local Gameplay = require(script.Parent.Parent.Generated.Gameplay)
local RankPoints = require(script.Parent.RankPoints)
local TouchLayout = require(script.Parent.TouchLayout)
local KeyBinds = require(script.Parent.KeyBinds)
local Upgrades = require(script.Parent.PartUpgrades)
local Schema = { VERSION = 27,MAX_BYTES = Config.schema.max_bytes, MAX_ENTRIES = Config.schema.max_entries,
	MAX_DEPTH = Config.schema.max_depth, MAX_OPERATION_ID = Config.schema.max_id_bytes,
	-- ponytail: the thanked-friends list keeps every id so each friend pays once; 200 (40 rounds of chests, Roblox's
	-- old friend limit) keeps it ~10 KB and 200 entries of the save's caps. Past it no more inviter chests; a count +
	-- recent ids if anyone ever gets there.
	MAX_INVITED_FRIENDS = 200, MAX_BOUNTIES_PAID = 50 }
local function integer(n) return type(n) == "number" and n == n and n >= 0 and n <= Economy.MAX_SAFE_INTEGER and n % 1 == 0 end
Schema.integer = integer
function Schema.bountyAmount(n)
	local b = EconomyConfig.bounty
	return integer(n) and n >= b.min and n <= b.max and n % b.step == 0
end
-- Lessons a save can tick (the Training board). Adding one later only widens this list: no migration.
-- Match Tips (MatchTips.luau) save the same way, one tick per tip shown; they can be saved from any room.
Schema.TIPS = table.freeze({ tipFfa = true, tipTeam = true, tipControl = true, tipDesk = true, tipFold = true, tipFolded = true,
	tipWall = true, tipEdge = true, tipLift = true, tipVote = true, whatsNew05 = true, tipHomework = true, tipGold = true, tipLast = true, tipTally = true, tipFirstVisit = true,
	tipEnemy = true, tipFan = true, tipRefill = true, tipThumb = true, tipThumb1 = true, tipThumb2 = true, tipThumb3 = true, tipLock1 = true, tipLock2 = true, tipLock3 = true, tipStandings = true, tipSecond = true, tipAuto = true, tipMechanic = true, tipCrash = true, tipQuick = true, tipCredit = true, betaWelcome = true }) -- tipQuick: not used any more, but some FFP Test saves have it -- betaWelcome: the beta's welcome papers were read (client BetaWelcome; here because it saves from the main menu) -- tipTally: the report card's tally help (TallyHelp) -- tipFirstVisit: the first visit's arrows were followed to LAUNCH (FirstVisit) -- tipEnemy/tipFan/tipRefill: the in-flight hints, saved once done (MatchTips) -- tipThumb1..3: the aim guide's thumb tip, shown and then used in three matches (tipThumb: its first version, ticked off unseen; kept so saves that have it stay valid) -- tipLock1..3: the aim guide's switch, told in three matches -- tipStandings: phones, the score opens the standings -- tipLift: replaced by them 2026-12-03 -- tipVote: retired 2026-10-23 (the vote card says it), kept so saves that have it stay valid
Schema.PAID_LESSONS = table.freeze({ flight = true, combat = true, hangar = true, build = true }) -- each pays lesson_gift once (ProfileService lessonGift); build: the first break's Build your plane, paid midway for its upgrade
Schema.LESSONS = (function()
	local all = { flight = true, combat = true, hangar = true, build = true, crash = true, quick = true, rangeNotes = true, firstFold = true, welcomeChest = true } -- quick: the first desk's quick lesson was flown (the Crash Course's first half) -- rangeNotes: the Range's first-visit notes were seen -- firstFold: the first fold's Paper gift was paid (ProfileService firstFoldGift) -- welcomeChest: the welcome chest was given, or the save was past its first match when it came in (ProfileService welcomeChest)
	for tip in Schema.TIPS do all[tip] = true end
	return table.freeze(all)
end)()
-- A player's first finished match (telemetry, Alan 2026-12-20): what it was like, so a later visit can say who came back
-- after which kind of first match. day: UTC days since 1970. Set once, never changed.
local DEVICES = { phone = true, tablet = true, pc = true, other = true }
function Schema.firstMatch(t)
	if type(t) ~= "table" then return nil end
	for k in pairs(t) do if k ~= "day" and k ~= "folds" and k ~= "deaths" and k ~= "device" and k ~= "lessons" then return nil end end
	if not (integer(t.day) and integer(t.folds) and t.folds <= 999 and integer(t.deaths) and t.deaths <= 999 and DEVICES[t.device] and type(t.lessons) == "boolean") then return nil end
	return { day = t.day, folds = t.folds, deaths = t.deaths, device = t.device, lessons = t.lessons }
end
function Schema.id(s) return type(s) == "string" and #s > 0 and #s <= Schema.MAX_OPERATION_ID and s:match("^[%w_%-:]+$") ~= nil end
-- A Robux buy's record, kept as its receipt's value: "product key,Robux paid,unix time" (one short string: the save's
-- entry cap counts table fields).
function Schema.purchase(s) return type(s) == "string" and #s <= 128 and s:match("^[%w_]+,%d+,%d+$") ~= nil end
function Schema.nonce(s) return type(s)=="string" and #s>0 and #s<=64 and s:match("^[%w_%-:]+$")~=nil end
function Schema.giftID(s) return type(s)=="string" and #s>0 and #s<=Schema.MAX_OPERATION_ID and utf8.len(s)~=nil end
function Schema.validGift(gift)
	return type(gift)=="table" and Schema.giftID(gift.giftId) and Commerce.positiveInteger(gift.from)
		and type(gift.fromName)=="string" and #gift.fromName>0 and #gift.fromName<=128 and utf8.len(gift.fromName)~=nil
		and Commerce.giftable(gift.key)
end
local function freeze(v)
	if type(v) == "table" and not table.isfrozen(v) then for _, c in pairs(v) do freeze(c) end; table.freeze(v) end
	return v
end
Schema.freeze = freeze
-- A string's JSON size: plain ids and records exactly (quotes included), anything else at the worst case (every
-- character escaped as \uXXXX), so the estimate never falls below the real size.
local function jsonBytes(s) return s:match("^[%w_%-:,]*$") and #s + 2 or #s * 6 + 8 end
-- Canonical identity encoding includes types, lengths, and every key/value, not a hash.
function Schema.copy(value)
	local seen, entries, bytes = {}, 0, 0
	local function visit(v, depth)
		local t = type(v)
		if t == "number" then assert(v == v and math.abs(v) <= Economy.MAX_SAFE_INTEGER, "invalid_number"); bytes += 24; return v
		elseif t == "string" then assert(#v <= 4096 and utf8.len(v)~=nil, "string_cap_or_utf8"); bytes += jsonBytes(v); return v
		elseif t == "boolean" then bytes += 5; return v
		end
		assert(t == "table" and getmetatable(v) == nil, "invalid_value")
		assert(depth < Schema.MAX_DEPTH and not seen[v], "depth_or_cycle")
		bytes += 2
		seen[v] = true
		local out, numeric, strings, count, maximum = {}, false, false, 0, 0
		for k, c in pairs(v) do
			entries += 1; assert(entries <= Schema.MAX_ENTRIES, "entry_cap")
			assert(type(k) == "string" or (integer(k) and k >= 1), "invalid_key")
			if type(k) == "number" then numeric = true; maximum = math.max(maximum, k); bytes += 24 else strings = true; assert(#k <= 128 and utf8.len(k)~=nil, "key_cap_or_utf8"); bytes += jsonBytes(k) + 8 end
			count += 1; out[k] = visit(c, depth + 1); assert(bytes <= Schema.MAX_BYTES, "byte_cap")
		end
		assert(not (numeric and strings) and (not numeric or maximum == count), "mixed_or_sparse_keys")
		seen[v] = nil; return out
	end
	local ok, out = pcall(visit, value, 0)
	if not ok then return nil, tostring(out) end
	return out
end
-- Mission summaries are optional on statistics rewards. Preserve the base reward
-- if a summary cannot cross the save queue's serialization boundary.
function Schema.copyOperation(input)
	local copy, err = Schema.copy(input)
	if copy or type(input) ~= "table" or getmetatable(input) ~= nil or input.kind ~= "statistics" or input.missions == nil then
		return copy, err
	end
	local statistics = table.clone(input)
	statistics.missions = false
	return Schema.copy(statistics)
end
function Schema.canonical(value)
	local copy, err = Schema.copy(value); if not copy then return nil, err end
	local function encode(v)
		local kind = type(v)
		if kind == "string" then return "s" .. #v .. ":" .. v end
		if kind == "number" then return "n" .. string.format("%.17g", v) .. ";" end
		if kind == "boolean" then return v and "t" or "f" end
		local keys = {}; for k in pairs(v) do table.insert(keys, k) end
		table.sort(keys, function(a,b) return a < b end)
		local result = { "{" }; for _, k in ipairs(keys) do table.insert(result, encode(k)); table.insert(result, encode(v[k])) end
		table.insert(result, "}"); return table.concat(result)
	end
	return encode(copy)
end
local function exact(t, fields)
	assert(type(t) == "table", "missing_table")
	for k in pairs(t) do assert(fields[k], "unknown_field:" .. tostring(k)) end
	for k, required in pairs(fields) do if required == 1 then assert(t[k] ~= nil, "missing_field:" .. k) end end
end
function Schema.validDoubleLock(key, lock)
	if not Commerce.isMatchDoubleKey(key) or type(lock)~="table" then return false end
	for field in pairs(lock) do if field~="matchId" and field~="paper" and field~="xp" then return false end end
	return type(lock.matchId)=="string" and #lock.matchId>=1 and #lock.matchId<=120
		and integer(lock.paper) and lock.paper>=1 and integer(lock.xp)
end
local moneyFields = { "paperMilli", "earnedPaperMilli", "purchasedPaperMilli", "xpMilli" }
local function emptyPaidStock()
	local stock = {}
	for _, chest in Looks.config().chests do stock[chest.id]=0 end
	return stock
end
local function emptyChests()
	return { paidStock = emptyPaidStock(), stock = {paper=0, sticker=0, blue_ribbon=0, golden_star=0},
		opened = 0, lastSkin = "", lastChest = "", lastRefund = 0 }
end
-- Bring friends (Alan 2026-11-30): who invited this player (0 = nobody), their invite chest given and opened, the
-- friends this player invited who were thanked (ordered, at most MAX_INVITED_FRIENDS), the group's chest taken.
local function emptyFriends()
	return { invitedBy = 0, gifted = false, thanked = false, rewarded = {}, group = false }
end
local function emptyEmotes()
	return { owned = {}, leader = Emotes.free("leader"), runnerUp = Emotes.free("runner_up") }
end
function Schema.economicView(p)
	local v = { ownership = assert(Schema.copy(p.ownership)), looks = assert(Schema.copy(p.looks)) }
	for _, k in ipairs(moneyFields) do v[k] = p[k] end
	return freeze(v)
end
function Schema.mergeEconomic(p, v)
	for _, k in ipairs(moneyFields) do p[k] = v[k] end
	p.ownership = assert(Schema.copy(v.ownership))
	p.looks = assert(Schema.copy(v.looks))
end
function Schema.defaults(catalog)
	local paper, xp = EconomyConfig.initial_paper*1000, EconomyConfig.initial_total_xp*1000
	assert(integer(paper) and integer(xp),"invalid_initial_economy")
	local level = assert(Economy.levelForXP(xp))
	local p = { schemaVersion = Schema.VERSION, version = 0, generation = 0, paperMilli = paper, earnedPaperMilli = 0, paperJarMilli = 0,
		purchasedPaperMilli = 0, xpMilli = xp, prestige = 0, unlocksSeen = level, ownership = assert(Schema.copy(assert(Economy.starterOwnership(catalog)))),
		upgrades = {}, tokensBought = 0, unfolds = 0,
		looks = { owned = {}, worn = {} }, emotes = emptyEmotes(), chests = emptyChests(), missions = Missions.defaults(),
		presets = {}, rangePresets = {}, rangeSlot = 1, settings = { music = 1, sound = 1, sensitivity = 1, reducedShake = false, quality = "High", crosshairColor = "blue", crosshairSize = "Medium", matchTips = true, autoFire = true, fasterOnFire = true, speedMatch = true, aimGuide = true, launchThrow = true, reactMenu = true },
		qualification = { count = 0, history = {} }, boosts = { paperSeconds = 0, xpSeconds = 0, permanentPaper = false, permanentXP = false }, keptBoosts = {},
		dailyGift = { next = 1, lastDay = -1, playedDay = -1, freeSaveDay = 0, waiting = {} }, playtime = Playtime.fresh(-1), seenAt = 0, tallyMarks = 0, starterPack = { offeredAt = 0, bought = false }, firstBuys = {}, buysToday = { day = -1, count = 0 }, doubleLocks = {},
		statistics = { matches = 0, wins = 0, eliminations = 0, deaths = 0, rating = Gameplay.bots.rating.start, rated = 0 }, operationIds = {}, operationSessions = {}, receiptIds = {}, giftIds = {}, lessons = {}, friends = emptyFriends() }
	for i = 1, Gameplay.menus.saved_loadouts do
		p.presets[i] = { name = "Loadout " .. i, loadout = catalog:starterLoadout() }
		p.rangePresets[i] = { name = "Range " .. i, loadout = catalog:starterLoadout() }
	end
	return p
end
function Schema.validate(record, catalog)
	local p, err = Schema.copy(record); if not p then return nil, err end
	local ok, message = pcall(function()
		exact(p, { schemaVersion=1, version=1, generation=1, lease=0, paperMilli=1, earnedPaperMilli=1, purchasedPaperMilli=1, paperJarMilli=1,
			xpMilli=1, prestige=1, unlocksSeen=1, ownership=1, upgrades=1, tokensBought=1, unfolds=1, looks=1, emotes=1, chests=1, missions=1, presets=1, rangePresets=1, rangeSlot=1, settings=1, qualification=1, boosts=1, keptBoosts=1, rank=0, dailyGift=1, playtime=1, seenAt=1, tallyMarks=1, starterPack=1, firstBuys=1, buysToday=1, doubleLocks=1, statistics=1, operationIds=1, operationSessions=1, receiptIds=1, giftIds=1, lessons=1, friends=1, firstMatch=0, extensions=0, refolds=0, bounty=0, bountyPayout=0, bountyPaid=0, capsule=0, credit=0 }) -- capsule: the beta time capsule's goals (shared/Capsule); missing = none started
		assert(p.schemaVersion == Schema.VERSION, "unsupported_schema")
		if p.bounty ~= nil then
			exact(p.bounty, {id=1,amount=1})
			assert(Schema.id(p.bounty.id) and Schema.bountyAmount(p.bounty.amount), "invalid_bounty")
		end
		if p.bountyPayout ~= nil then
			local pay = p.bountyPayout
			exact(pay, {id=1,amount=1,to=1})
			assert(not p.bounty and Schema.id(pay.id) and Schema.bountyAmount(pay.amount)
				and type(pay.to)=="number" and integer(math.abs(pay.to)), "invalid_bounty_payout")
		end
		if p.bountyPaid ~= nil then
			assert(type(p.bountyPaid)=="table" and #p.bountyPaid<=Schema.MAX_BOUNTIES_PAID,"invalid_bounty_receipts")
			for i,id in pairs(p.bountyPaid) do
				assert(integer(i) and i>=1 and i<=#p.bountyPaid and Schema.id(id),"invalid_bounty_receipt")
			end
		end
		assert(integer(p.version) and integer(p.generation), "invalid_version")
		assert(integer(p.prestige) and p.prestige<=EconomyConfig.prestige_max, "invalid_prestige")
		assert(integer(p.unlocksSeen) and p.unlocksSeen>=1 and p.unlocksSeen<=EconomyConfig.level_cap, "invalid_unlocks_seen")
		for _, k in ipairs(moneyFields) do assert(integer(p[k]), "invalid_money") end
		assert(integer(p.paperJarMilli) and p.paperJarMilli<=EconomyConfig.paper_jar.cap_paper*Economy.MILLI, "invalid_paper_jar")
		for id, owned in pairs(p.ownership) do assert(type(id)=="string" and catalog:get(id) and owned==true, "invalid_ownership") end
		assert(type(p.upgrades)=="table" and integer(p.tokensBought) and integer(p.unfolds)
			and Upgrades.valid(p, catalog, assert(Economy.levelForXP(p.xpMilli))), "invalid_upgrades")
		if p.credit ~= nil then
			exact(p.credit, {parts=1,paper=1,robux=1,tokens=1})
			for _,n in pairs(p.credit) do assert(integer(n), "invalid_credit") end
		end
		exact(p.looks, {owned=1,worn=1})
		assert(type(p.looks.owned)=="table", "invalid_look_ownership")
		for id, owned in pairs(p.looks.owned) do assert(Looks.item(id) and owned==true, "invalid_look_ownership") end
		exact(p.emotes, {owned=1,leader=1,runnerUp=1})
		assert(type(p.emotes.owned)=="table", "invalid_emote_ownership")
		for id, owned in pairs(p.emotes.owned) do assert(Emotes.price(id) and owned==true, "invalid_emote_ownership") end
		assert(p.emotes.leader==Emotes.worn(p.emotes,"leader") and p.emotes.runnerUp==Emotes.worn(p.emotes,"runner_up"), "invalid_worn_emote")
		assert(Missions.valid(p.missions), "invalid_mission_state")
		assert(Capsule.valid(p.capsule), "invalid_capsule")
		local chests = p.chests
		exact(chests, {paidStock=1, stock=1, opened=1, lastSkin=1, lastChest=1, lastRefund=1, misses=0}) -- misses: openings in a row without a chest's good rarity (LooksRules.chestChance); missing = none
		exact(chests.stock, {paper=1, sticker=1, blue_ribbon=1, golden_star=1})
		for _, count in pairs(chests.stock) do assert(integer(count), "invalid_chest_stock") end
		local paidKeys = emptyPaidStock()
		for id in paidKeys do assert(integer(chests.paidStock[id]), "invalid_paid_chest_stock") end
		for id in chests.paidStock do assert(paidKeys[id]~=nil, "unknown_paid_chest") end
		assert(chests.misses == nil or type(chests.misses) == "table", "invalid_chest_misses")
		for id, count in pairs(chests.misses or {}) do assert(paidKeys[id]~=nil and integer(count), "invalid_chest_misses") end
		assert(integer(chests.opened) and integer(chests.lastRefund), "invalid_chest_result")
		if chests.opened == 0 then
			assert(chests.lastSkin == "" and chests.lastChest == "", "invalid_chest_result")
		else
			assert(type(chests.lastSkin) == "string" and type(chests.lastChest) == "string" and #chests.lastSkin > 0 and #chests.lastChest > 0, "invalid_chest_result")
		end
		-- What each plane wears (LooksRules.plane: a loadout, a Range build or a preset).
		assert(type(p.looks.worn)=="table", "invalid_worn_look")
		for key, worn in pairs(p.looks.worn) do
			local plane, which=Looks.plane(key)
			assert(plane=="class" and catalog:classById(which)~=nil or plane~=nil and plane~="class" and which<=Gameplay.menus.saved_loadouts, "invalid_worn_look")
			exact(worn, {skin=1,trail=1})
			for _, kind in ipairs({"skin","trail"}) do
				local id=worn[kind];local item=Looks.item(id)
				assert(id=="" or (item and item.kind==kind and p.looks.owned[id]==true), "invalid_worn_look")
			end
		end
		local level = assert(Economy.levelForXP(p.xpMilli))
		assert(#p.presets == Gameplay.menus.saved_loadouts, "five_presets_required")
		for _, preset in ipairs(p.presets) do
			exact(preset, {name=1,loadout=1}); assert(type(preset.name)=="string" and #preset.name<=48 and #preset.name>0 and utf8.len(preset.name)~=nil and not preset.name:find("%c"), "invalid_preset_name")
			assert(catalog:validateLoadout(preset.loadout, p.ownership, level))
		end
		assert(#p.rangePresets == Gameplay.menus.saved_loadouts, "five_range_presets_required")
		for _, preset in ipairs(p.rangePresets) do
			exact(preset, {name=1,loadout=1}); assert(type(preset.name)=="string" and #preset.name<=48 and #preset.name>0 and utf8.len(preset.name)~=nil and not preset.name:find("%c"), "invalid_preset_name")
			assert(catalog:validateLoadout(preset.loadout, nil, 1000000000))
		end
		assert(integer(p.rangeSlot) and p.rangeSlot>=1 and p.rangeSlot<=Gameplay.menus.saved_loadouts, "invalid_range_slot")
		exact(p.settings, {music=1,sound=1,sensitivity=1,reducedShake=1,quality=1,crosshairColor=1,crosshairSize=1,matchTips=0,autoFire=0,fasterOnFire=0,speedMatch=0,aimGuide=0,launchThrow=0,reactMenu=0,stayUpright=0,autoShoot=0,calmCamera=0,legacyCamera=0,graphics=0,vibration=0,enemyVoice=0,testAccount=0,touchLayout=0,keys=0}) -- matchTips, autoFire, fasterOnFire, speedMatch, aimGuide, launchThrow, reactMenu, stayUpright: missing = on; calmCamera: missing = off; graphics: missing = Auto, and quality is its old setting, read no more (Alan 2026-12-24: everybody on Auto; a server of the version before still wants it); autoShoot (auto-fire): missing = off, and autoFire is its old switch, on by default, read no more (older saves); touchLayout: missing = the game's buttons
		assert(p.settings.matchTips==nil or type(p.settings.matchTips)=="boolean", "invalid_settings")
		assert(p.settings.aimGuide==nil or type(p.settings.aimGuide)=="boolean", "invalid_settings")
		assert(p.settings.autoFire==nil or type(p.settings.autoFire)=="boolean", "invalid_settings")
		assert(p.settings.fasterOnFire==nil or type(p.settings.fasterOnFire)=="boolean", "invalid_settings")
		assert(p.settings.autoShoot==nil or type(p.settings.autoShoot)=="boolean", "invalid_settings")
		assert(p.settings.stayUpright==nil or type(p.settings.stayUpright)=="boolean", "invalid_settings")
		assert(p.settings.calmCamera==nil or type(p.settings.calmCamera)=="boolean", "invalid_settings")
		assert(p.settings.legacyCamera==nil or type(p.settings.legacyCamera)=="boolean", "invalid_settings")
		assert(p.settings.graphics==nil or p.settings.graphics=="Low" or p.settings.graphics=="Medium" or p.settings.graphics=="High", "invalid_quality")
		assert(p.settings.vibration==nil or type(p.settings.vibration)=="boolean", "invalid_settings") -- (missing: on)
		assert(p.settings.speedMatch==nil or type(p.settings.speedMatch)=="boolean", "invalid_settings")
		assert(p.settings.launchThrow==nil or type(p.settings.launchThrow)=="boolean", "invalid_settings")
		assert(p.settings.reactMenu==nil or type(p.settings.reactMenu)=="boolean", "invalid_settings")
		assert(p.settings.enemyVoice==nil or type(p.settings.enemyVoice)=="boolean", "invalid_settings") -- (missing: on)
		assert(p.settings.testAccount==nil or p.settings.testAccount=="all" or p.settings.testAccount=="paper", "invalid_settings") -- (a tester left on the test account: ProfileRuntime:resumeTest)
		assert(TouchLayout.valid(p.settings.touchLayout), "invalid_touch_layout")
		assert(KeyBinds.valid(p.settings.keys), "invalid_keys")
		for _, k in ipairs({"music","sound"}) do assert(type(p.settings[k])=="number" and p.settings[k]>=0 and p.settings[k]<=1, "invalid_volume") end
		assert(type(p.settings.sensitivity)=="number" and p.settings.sensitivity>=0.2 and p.settings.sensitivity<=3 and type(p.settings.reducedShake)=="boolean", "invalid_settings")
		assert(p.settings.quality=="Low" or p.settings.quality=="Medium" or p.settings.quality=="High", "invalid_quality")
		assert(p.settings.crosshairColor=="green" or p.settings.crosshairColor=="red" or p.settings.crosshairColor=="blue" or p.settings.crosshairColor=="yellow" or p.settings.crosshairColor=="purple" or p.settings.crosshairColor=="white", "invalid_crosshair_color")
		assert(p.settings.crosshairSize=="Small" or p.settings.crosshairSize=="Medium" or p.settings.crosshairSize=="Large", "invalid_crosshair_size")
		exact(p.boosts, {paperSeconds=1,xpSeconds=1,permanentPaper=1,permanentXP=1})
		for _, k in ipairs({"paperSeconds","xpSeconds"}) do assert(type(p.boosts[k])=="number" and p.boosts[k]>=0, "invalid_seconds") end
		assert(type(p.boosts.permanentPaper)=="boolean" and type(p.boosts.permanentXP)=="boolean", "invalid_flags")
		-- Boosts not started yet (Alan 2026-12-19): how many of each kind and length ("xp_900" = 15 minutes of 2x XP).
		assert(type(p.keptBoosts)=="table", "invalid_kept_boosts")
		for key, n in pairs(p.keptBoosts) do assert(Commerce.boostOf(key) and integer(n) and n>=1, "invalid_kept_boosts") end
		exact(p.dailyGift, {next=1,lastDay=1,playedDay=1,freeSaveDay=1,waiting=1})
		local waiting=p.dailyGift.waiting
		assert(type(waiting)=="table" and #waiting<=Commerce.MAX_WAITING_GIFTS, "invalid_daily_gift_waiting")
		for i,day in pairs(waiting) do
			assert(integer(i) and i>=1 and i<=#waiting and integer(day) and day>=1 and day<=#EconomyConfig.daily_gift.rewards, "invalid_daily_gift_waiting")
		end
		assert(integer(p.dailyGift.next) and p.dailyGift.next>=1 and p.dailyGift.next<=#EconomyConfig.daily_gift.rewards+1, "invalid_daily_gift_next")
		for _, k in ipairs({"lastDay","playedDay"}) do assert(p.dailyGift[k]==-1 or integer(p.dailyGift[k]), "invalid_daily_gift_day") end
		assert(integer(p.dailyGift.freeSaveDay) and p.dailyGift.freeSaveDay>=0, "invalid_daily_gift_day")
		-- Away more than away_seconds rubs the tally marks out and starts the playtime map over (Alan 2026-12-01).
		assert(integer(p.seenAt) and p.seenAt>=0, "invalid_seen_at")
		assert(integer(p.tallyMarks) and p.tallyMarks>=0 and p.tallyMarks<=EconomyConfig.tally.max_marks, "invalid_tally_marks")
		exact(p.friends, {invitedBy=1,gifted=1,thanked=1,rewarded=1,group=1})
		assert(integer(p.friends.invitedBy) and p.friends.invitedBy>=0 and type(p.friends.gifted)=="boolean" and type(p.friends.thanked)=="boolean" and type(p.friends.group)=="boolean","invalid_friends")
		assert(type(p.friends.rewarded)=="table" and #p.friends.rewarded<=Schema.MAX_INVITED_FRIENDS,"invalid_friends_rewarded")
		local thanked={}
		for i,id in pairs(p.friends.rewarded) do
			assert(integer(i) and i>=1 and i<=#p.friends.rewarded and integer(id) and id>0 and not thanked[id],"invalid_friends_rewarded")
			thanked[id]=true
		end
		exact(p.playtime, {day=1,seconds=1,taken=1})
		assert(p.playtime.day==-1 or integer(p.playtime.day), "invalid_playtime_day")
		assert(integer(p.playtime.seconds) and p.playtime.seconds<=Playtime.CARRY, "invalid_playtime_seconds")
		assert(integer(p.playtime.taken) and p.playtime.taken<=bit32.lshift(1,Playtime.BOX_COUNT)-1, "invalid_playtime_taken")
		exact(p.starterPack, {offeredAt=1,bought=1})
		assert(integer(p.starterPack.offeredAt) and type(p.starterPack.bought)=="boolean", "invalid_starter_pack")
		assert(type(p.firstBuys)=="table", "missing_first_buys")
		for key, used in pairs(p.firstBuys) do assert(Commerce.paperPackAmount(key) and used==true, "invalid_first_buy") end
		exact(p.buysToday, {day=1,count=1})
		assert((p.buysToday.day==-1 or integer(p.buysToday.day)) and integer(p.buysToday.count)
			and (p.buysToday.day~=-1 or p.buysToday.count==0), "invalid_buys_today")
		assert(type(p.doubleLocks)=="table", "missing_double_locks")
		local lockCount=0
		for key, lock in pairs(p.doubleLocks) do
			assert(Schema.validDoubleLock(key,lock), "invalid_double_lock");lockCount+=1
		end
		assert(lockCount<=#Commerce.MATCH_DOUBLE_STEPS, "double_lock_cap")
		exact(p.qualification, {count=1,history=1}); assert(integer(p.qualification.count) and p.qualification.count<=Gameplay.bots.beginner.most_matches, "qualification_cap")
		local historyCount=0; for id, yes in pairs(p.qualification.history) do assert(Schema.id(id) and yes==true, "invalid_history"); historyCount+=1 end
		assert(historyCount==p.qualification.count, "qualification_count_mismatch")
		for lesson, done in pairs(p.lessons) do assert(Schema.LESSONS[lesson] and done==true, "invalid_lesson") end
		assert(p.firstMatch==nil or Schema.firstMatch(p.firstMatch)~=nil, "invalid_first_match")
		assert(RankPoints.valid(p.rank), "invalid_rank")
		exact(p.statistics, {matches=1,wins=1,eliminations=1,deaths=1,rating=1,rated=1,duelWins=0}); for _, n in pairs(p.statistics) do assert(integer(n), "invalid_statistic") end
		if p.lease then exact(p.lease,{nonce=1,generation=1,expires=1}); assert(Schema.nonce(p.lease.nonce) and integer(p.lease.generation) and p.lease.generation>0 and p.lease.generation==p.generation and type(p.lease.expires)=="number" and p.lease.expires>=0, "invalid_lease") end
		assert(#p.operationSessions<=Config.profiles.session_id_history,"operation_session_cap")
		local sessions={}
		for _, token in ipairs(p.operationSessions) do
			assert(Schema.nonce(token) and not sessions[token],"invalid_operation_session")
			sessions[token]=true
			assert(integer(p.operationIds[token]),"invalid_operation_sequence")
		end
		for token in pairs(p.operationIds) do assert(sessions[token],"unknown_operation_session") end
		local count=0
		for receipt, granted in pairs(p.receiptIds) do
			count+=1;assert(Schema.id(receipt) and (granted==true or Schema.purchase(granted)),"invalid_receipt")
		end
		assert(count<=Config.schema.max_receipts,"receipt_cap")
		assert(type(p.giftIds)=="table" and #p.giftIds<=200,"gift_id_cap")
		local gifts={}
		for i,id in pairs(p.giftIds) do
			assert(integer(i) and i>=1 and i<=#p.giftIds and Schema.giftID(id) and not gifts[id],"invalid_gift_id")
			gifts[id]=true
		end
		count=0
		for id,intent in pairs(p.refolds or {}) do
			count+=1; assert(Schema.id(id),"invalid_refold_id")
			exact(intent,{state=1,costMilli=1,fence=1,loadout=1})
			assert(intent.state=="reserved" or intent.state=="delivered" or intent.state=="applied" or intent.state=="cancelled","invalid_refold_state")
			assert(integer(intent.costMilli) and intent.costMilli==require(script.Parent.Parent.Generated.Gameplay).service.full_refold_paper*1000,"invalid_refold_cost")
			exact(intent.fence,{nonce=1,generation=1,actorId=1,lifeId=1,matchId=1,participationId=1,padId=1,sessionGeneration=1})
			assert(Schema.nonce(intent.fence.nonce) and integer(intent.fence.generation) and integer(intent.fence.sessionGeneration),"invalid_refold_fence")
			for _,key in ipairs({"actorId","lifeId","matchId","participationId","padId"}) do assert(type(intent.fence[key])=="string" and #intent.fence[key]>0 and #intent.fence[key]<=256,"invalid_refold_fence") end
			assert(catalog:validateLoadout(intent.loadout,p.ownership,level))
		end
		assert(count<=Config.profiles.max_refolds,"refold_cap")
	end)
	if not ok then return nil, tostring(message) end
	return p
end
-- Older profiles retain their balances, owned parts and interrupted refolds.
function Schema.migrate(record, catalog)
	local p, err = Schema.copy(record); if not p then return nil, err end
	if p.schemaVersion==1 or p.schemaVersion==2 then
		if p.schemaVersion==1 and p.streams~=nil then return nil,"ambiguous_v1_streams" end
		-- Never discard an unresolved legacy write. This store has a separate namespace.
		if type(p.journal)~="table" or next(p.journal)~=nil then return nil,"legacy_operations_need_recovery" end
		p.journal=nil;p.streams=nil;p.lease=nil
		p.schemaVersion=3;p.operationIds={};p.operationSessions={};p.receiptIds={}
	end
	if p.schemaVersion==3 then
		if type(p.settings)~="table" then return nil,"missing_table" end
		p.settings.crosshairColor="blue";p.settings.crosshairSize="Medium"
		p.schemaVersion=4
	end
	if p.schemaVersion==4 then
		p.prestige=0
		p.schemaVersion=5
	end
	if p.schemaVersion==5 then
		p.lessons={}
		p.schemaVersion=6
	end
	if p.schemaVersion==6 then
		p.rangePresets={};p.rangeSlot=1
		for i=1,Gameplay.menus.saved_loadouts do p.rangePresets[i]={name="Range "..i,loadout=catalog:starterLoadout()} end
		p.schemaVersion=7
	end
	if p.schemaVersion==7 then
		p.unlocksSeen=Economy.levelForXP(p.xpMilli) or 1
		p.schemaVersion=8
	end
	if p.schemaVersion==8 then
		if p.dailyGift==nil then p.dailyGift={next=1,lastDay=-1} end
		if p.starterPack==nil then p.starterPack={offeredAt=0,bought=false} end
		if p.firstBuys==nil then p.firstBuys={} end
		if p.buysToday==nil then p.buysToday={day=-1,count=0} end
		p.schemaVersion=9
	end
	if p.schemaVersion==9 then
		if p.paperJarMilli==nil then p.paperJarMilli=0 end
		p.schemaVersion=10
	end
	if p.schemaVersion==10 then
		if p.doubleLocks==nil then p.doubleLocks={} end
		p.schemaVersion=11
	end
	if p.schemaVersion==11 then
		if p.giftIds==nil then p.giftIds={} end
		p.schemaVersion=12
	end
	if p.schemaVersion==12 then
		if p.looks==nil then p.looks={owned={},skin="",trail=""} end
		p.schemaVersion=13
	end
	if p.schemaVersion==13 then
		p.chests=emptyChests()
		p.schemaVersion=14
	end
	if p.schemaVersion==14 then
		if type(p.chests)~="table" then return nil,"invalid_chests" end
		p.chests.paidStock=emptyPaidStock()
		p.schemaVersion=15
	end
	if p.schemaVersion==15 then
		if type(p.chests)~="table" then return nil,"invalid_chests" end
		p.chests.progress=nil
		p.missions=Missions.defaults()
		p.schemaVersion=16
	end
	if p.schemaVersion==16 then
		p.emotes=emptyEmotes()
		p.schemaVersion=17
	end
	if p.schemaVersion==17 then
		p.playtime=Playtime.fresh(-1)
		p.schemaVersion=18
	end
	if p.schemaVersion==18 then
		p.friends=emptyFriends()
		p.schemaVersion=19
	end
	if p.schemaVersion==19 then
		if type(p.dailyGift)~="table" then return nil,"missing_table" end
		p.dailyGift.playedDay=-1;p.dailyGift.freeSaveDay=0;p.seenAt=0;p.tallyMarks=0
		p.schemaVersion=20
	end
	if p.schemaVersion==20 then
		-- The pilot rating (Alan 2026-12-08; every account starts at the start rating since 2026-12-14).
		local st=p.statistics
		if type(st)~="table" then return nil,"missing_table" end
		st.rating=Gameplay.bots.rating.start;st.rated=0
		p.schemaVersion=21
	end
	if p.schemaVersion==21 then
		-- Alan 2026-12-14: an old save's first rating came from its lifetime folds per death, which a record against
		-- rookie bots made an ace's (his own account: 1600). A rating no match has moved yet goes back to the start.
		local st=p.statistics
		if type(st)~="table" or type(st.rated)~="number" then return nil,"missing_table" end
		if st.rated==0 then st.rating=Gameplay.bots.rating.start end
		p.schemaVersion=22
	end
	if p.schemaVersion==22 then
		if type(p.dailyGift)~="table" then return nil,"missing_table" end
		p.dailyGift.waiting={}
		p.schemaVersion=23
	end
	if p.schemaVersion==23 then
		-- A skin and trail belong to the plane now, not the account (Alan 2026-12-19): what was worn goes on each loadout.
		if type(p.looks)~="table" then return nil,"missing_table" end
		local skin,trail=p.looks.skin,p.looks.trail
		skin,trail=type(skin)=="string" and skin or "",type(trail)=="string" and trail or ""
		p.looks.skin,p.looks.trail,p.looks.worn=nil,nil,{}
		if skin~="" or trail~="" then
			for i=1,Gameplay.menus.saved_loadouts do p.looks.worn["loadout"..i]={skin=skin,trail=trail} end
		end
		p.schemaVersion=24
	end
	if p.schemaVersion==24 then
		-- Boosts wait until they're used (Alan 2026-12-19): time nobody chose to start goes back to the player as one kept
		-- boost, rounded up to a whole minute. A "2x forever" owner's stays as it was: it never ran.
		if type(p.boosts)~="table" then return nil,"missing_table" end
		p.keptBoosts={}
		for _,kind in ipairs({{"xp","xpSeconds","permanentXP"},{"paper","paperSeconds","permanentPaper"}}) do
			local seconds=p.boosts[kind[2]]
			if type(seconds)=="number" and seconds>0 and not p.boosts[kind[3]] then
				p.keptBoosts[Commerce.boostKey(kind[1],math.min(math.ceil(seconds/60)*60,Economy.MAX_SAFE_INTEGER))]=1
				p.boosts[kind[2]]=0
			end
		end
		p.schemaVersion=25
	end
	if p.schemaVersion==25 then p.schemaVersion=26 end -- (26 may hold firstMatch: a save an older server can't read)
	if p.schemaVersion==26 then
		-- Every part is free and upgraded with tokens (Alan 2026-12-25): what one cost is paid back (2026-12-27).
		if type(p.ownership)~="table" then return nil,"missing_table" end
		p.upgrades,p.unfolds={},0
		p.credit=Upgrades.credit(type(p.receiptIds)=="table" and p.receiptIds or {},p.ownership,catalog)
		p.tokensBought=p.credit and p.credit.tokens or 0
		if p.credit and integer(p.paperMilli) then p.paperMilli+=p.credit.paper*Economy.MILLI end
		p.schemaVersion=27
	end
	if p.schemaVersion==Schema.VERSION and type(p.emotes)=="table" then
		p.emotes.leader=Emotes.worn(p.emotes,"leader")
		p.emotes.runnerUp=Emotes.worn(p.emotes,"runner_up")
	end
	-- Catalog entries can retire without another schema change. Keep the account and known looks readable.
	if p.schemaVersion==Schema.VERSION and type(p.looks)=="table" then
		if type(p.looks.owned)=="table" then
			for id in pairs(p.looks.owned) do if not Looks.item(id) then p.looks.owned[id]=nil end end
			-- A matching trail can arrive after its skin. Keep both worn selections.
			for _, skin in ipairs(Looks.config().skins) do
				if skin.trail and p.looks.owned[skin.id] == true and p.looks.owned[skin.trail] == nil then
					p.looks.owned[skin.trail] = true
				end
			end
		end
		if type(p.looks.worn)=="table" then
			for key, worn in pairs(p.looks.worn) do
				local plane, which=Looks.plane(key)
				if type(worn)~="table" or (plane=="class" and not catalog:classById(which)) then p.looks.worn[key]=nil;continue end
				for _, kind in ipairs({"skin","trail"}) do
					local id=worn[kind]
					if type(id)=="string" and id~="" and not Looks.item(id) then worn[kind]="" end
				end
			end
		end
	end
	-- Loadout tuning can invalidate an otherwise readable save. Keep its account and preset names intact.
	local level=Economy.levelForXP(p.xpMilli)
	local function recover(entry, ownership, entryLevel)
		if type(entry)~="table" then return end
		entry.loadout=catalog:fitMounts(entry.loadout) or entry.loadout -- (fewer mounts than when it was saved)
		local _,reason=catalog:validateLoadout(entry.loadout,ownership,entryLevel)
		if reason=="weapon capacity exceeds body capacity" or reason=="two weapon types per plane" then entry.loadout=catalog:starterLoadout() end
	end
	if type(p.presets)=="table" then
		for i,preset in ipairs(p.presets) do
			recover(preset,p.ownership,level)
			if type(preset)=="table" and preset.name=="Preset "..i then preset.name="Loadout "..i end -- "presets" now means the fixed planes (Alan 2026-11-06)
		end
	end
	if type(p.rangePresets)=="table" then for _,preset in ipairs(p.rangePresets) do recover(preset,nil,1000000000) end end
	-- A change to the parts or the levels can leave more used than there is: every token and all the Paper come back, never a save that won't load.
	if type(p.upgrades)=="table" and type(p.ownership)=="table" and integer(p.tokensBought) then
		local ok,fits=pcall(Upgrades.valid,p,catalog,level)
		if not (ok and fits) then
			local read,_,spent=pcall(Upgrades.used,p)
			if read and integer(spent) and integer(p.paperMilli) then p.paperMilli+=spent*Economy.MILLI end
			p.upgrades={}
		end
	end
	-- Pending refolds still pass validation so the normal join recovery can refund reserved Paper.
	if type(p.refolds)=="table" then for _,intent in pairs(p.refolds) do recover(intent,p.ownership,level) end end
	return Schema.validate(p, catalog)
end
return table.freeze(Schema)
