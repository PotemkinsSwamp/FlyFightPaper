-- The beta's telemetry (docs/plan/TELEMETRY-PLAN.md, Alan 2026-12-05): Roblox's AnalyticsService, server only. Roblox
-- shows totals and groups, never one person. Every call is pcall'd: analytics must never stop the game. Roblox sends
-- nothing from Studio, so Studio keeps the last 300 records in Telemetry.recent, mirrored as JSON on ServerStorage's
-- TelemetryRecent attribute (the Studio link's command line runs its own copy of this module).
local Analytics = game:GetService("AnalyticsService")
local Run = game:GetService("RunService")
local Http = game:GetService("HttpService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Economy = require(Root.Shared.EconomyRules)
local Looks = require(Root.Shared.LooksRules)
local Capsule = require(Root.Shared.Capsule)
local Commerce = require(Root.Shared.CommerceRules)
local CatalogData = require(Root.Generated.Catalog)
local WEAPONS, PARTS, PRICED = {}, {}, {} -- (PRICED: parts that cost something; the free ones come with the game) -- (byGear also counts the plane's parts; the weapon records are weapons only)
for _, w in CatalogData.weapons do WEAPONS[w.id] = true end
for _, list in { CatalogData.structures, CatalogData.weapons, CatalogData.utilities } do
	for _, part in list do PARTS[part.id] = true; PRICED[part.id] = (part.paper_price or 0) > 0 or nil end
end

local Telemetry = { recent = {} }
local ZONES = require(Root.Generated.Gameplay).rounds.control_zones -- the town's named areas (Airspace Control's spots)
local KEYS = { Enum.AnalyticsCustomFieldKeys.CustomField01.Name, Enum.AnalyticsCustomFieldKeys.CustomField02.Name,
	Enum.AnalyticsCustomFieldKeys.CustomField03.Name }
local studio = Run:IsStudio()

-- A number's band for the dashboard's split by label: 0, 1, 2-3, 4-7, 8-15 ... (each twice the last), so the spread
-- (average, good, top) shows without guessing each number's range first.
function Telemetry.band(n)
	n = math.max(0, math.floor(n))
	if n <= 1 then return tostring(n) end
	local low = 2 ^ math.floor(math.log(n, 2) + 1e-9)
	return ("%d-%d"):format(low, low * 2 - 1)
end

local function labels(list)
	local t = {}
	for i, text in list do t[KEYS[i]] = (tostring(text):gsub("[,\"']", "")) end -- (Roblox drops an event whose label holds a comma or a quote)
	return t
end
local function keep(record)
	if not studio then return end
	table.insert(Telemetry.recent, record)
	if #Telemetry.recent > 300 then table.remove(Telemetry.recent, 1) end
	game:GetService("ServerStorage"):SetAttribute("TelemetryRecent", Http:JSONEncode(Telemetry.recent))
end
-- (tests pass stand-ins; the owner's test account, ProfileRuntime:testAccount, is never counted)
local function real(player) return typeof(player) == "Instance" and player:IsA("Player") and not player:GetAttribute("TestAccount") end

-- One event: a name, a number and up to three labels ("Mode - ffa").
function Telemetry.event(player, name, value, ...)
	local list = { ... }
	keep({ name, value, table.concat(list, " | ") })
	if real(player) then pcall(Analytics.LogCustomEvent, Analytics, player, name, value, labels(list)) end
end

-- What a room plays next and how it came to it: "Picked" (paid), "Voted" or "Nobody voted" (one player of the room carries it).
function Telemetry.modeChosen(player, mode, how) if player then Telemetry.event(player, "ModeChosen", #game:GetService("Players"):GetPlayers(), "Mode - " .. mode, "How - " .. how) end end

-- One player's numbers at the end of a match (the givens: folds, assists, damage, zone points, targets, place), each
-- with its band; then each weapon's folds, damage and seconds. summary: RoundRuntime:missionSummary's table.
-- extra (step 3): stats = RoundRuntime:tally's counts (shots, hits, deaths, states), loadout, count (places), humans, bestCombo (longest combo chain, 0 if none).
function Telemetry.match(player, summary, place, level, extra)
	local mode, levels = "Mode - " .. tostring(summary.mode), "Level " .. Telemetry.band(level or 1)
	for _, each in { { "MatchFolds", summary.folds }, { "MatchAssists", summary.assists }, { "MatchDamage", summary.damage },
		{ "MatchZonePoints", summary.zone_points }, { "MatchTargets", summary.targets },
		{ "MatchBestCombo", extra and extra.bestCombo } } do
		local n = each[2] or 0
		Telemetry.event(player, each[1], n, mode, levels, Telemetry.band(n))
	end
	if place then Telemetry.event(player, "MatchPlace", place, mode, levels, "Place " .. place) end
	extra = extra or {}
	local s = extra.stats or {}
	Telemetry.gear(player, summary.mode, summary.byGear, s)
	for how, n in s.deaths or {} do Telemetry.event(player, "Deaths", n, "Cause - " .. how, mode) end
	for zone, seconds in s.zones or {} do Telemetry.event(player, "ZoneSeconds", math.floor(seconds), "Zone - " .. zone, mode) end
	-- The pilot rating (PilotRating): the player's bot level and the room's average, in tenths (25 = level 2.5).
	if extra.pilotLevel then
		Telemetry.event(player, "PilotLevel", math.round(extra.pilotLevel * 10), mode, "Room " .. math.round((extra.roomLevel or 1) * 2) / 2)
	end
	if extra.friends then Telemetry.event(player, "Friends", extra.friends, "Step - played with a friend") end
	for state, seconds in s.states or {} do Telemetry.event(player, "StateSeconds", math.floor(seconds), "State - " .. state, mode) end
	for _, l in extra.builds or { extra.loadout } do Telemetry.event(player, "BuildFlown", 1, "Body - " .. tostring(l.body), "Wings - " .. tostring(l.wings), "Tail - " .. tostring(l.tail)) end
	local result = summary.wins == 1 and "Won" or place and extra.count and place <= extra.count / 2 and "Top half" or "Bottom half"
	Telemetry.event(player, "MatchEnd", math.floor((summary.seconds or 0) / 60), mode, result, "Humans " .. Telemetry.band(extra.humans or 1))
end

-- Each weapon a player used: folds, damage, seconds in the air (a gun carried twice counts twice), shots and hits. At a
-- match's end, or when they leave it early (2026-12-20: leavers' numbers used to be lost).
function Telemetry.gear(player, mode, byGear, stats)
	mode = "Mode - " .. tostring(mode)
	for gear, g in byGear or {} do
		if not WEAPONS[gear] then continue end
		Telemetry.event(player, "WeaponFolds", g.folds or 0, "Weapon - " .. gear, mode)
		Telemetry.event(player, "WeaponDamage", math.floor(g.damage or 0), "Weapon - " .. gear, mode)
		Telemetry.event(player, "WeaponSeconds", math.floor(stats.gunSeconds and stats.gunSeconds[gear] or g.seconds or 0), "Weapon - " .. gear, mode)
	end
	for _, each in { { "WeaponShots", stats.shots }, { "WeaponHits", stats.hits } } do
		for gear, n in each[2] or {} do
			if WEAPONS[gear] then Telemetry.event(player, each[1], n, "Weapon - " .. gear, mode) end
		end
	end
end

-- Which named area of the town a flying plane is in (the dashboard's "dead parts of the map"): a tower zone reaches
-- from the floor to its top; the Ceiling is a ball; anywhere else is open air.
function Telemetry.zone(position)
	for _, z in ZONES do
		local c = Vector3.new(z.center[1], z.center[2], z.center[3])
		local flat = Vector2.new(position.X - c.X, position.Z - c.Z).Magnitude
		if z.half_height and flat <= z.radius and math.abs(position.Y - c.Y) <= z.half_height then return z.name end
		if not z.half_height and (position - c).Magnitude <= z.radius then return z.name end
	end
	return "Open air"
end

-- Where Paper and XP come from and go to, in plain words (the dashboard's item), and Roblox's transaction type.
local SOURCES = {
	finalBonus = { "match", "Gameplay" }, contribution = { "match", "Gameplay" }, statistics = { "mission", "Gameplay" },
	missionClaim = { "mission", "Gameplay" }, dailyGift = { "daily gift", "TimedReward" }, streakSave = { "daily gift", "TimedReward" },
	playtimeBox = { "treasure map", "TimedReward" }, openChest = { "chest", "Shop" }, paidChest = { "chest", "Shop" },
	unfold = { "unfold", "Shop" }, upgradePart = { "part upgrade", "Shop" }, equipmentPurchase = { "part", "Shop" }, refoldIntent = { "refold", "ContextualPurchase" },
	refoldRefund = { "refold refund", "ContextualPurchase" }, refoldCancel = { "refold refund", "ContextualPurchase" },
	receipt = { "Robux", "IAP" }, purchasedPaper = { "Robux", "IAP" }, paperJar = { "paper jar", "IAP" },
	starterPack = { "starter pack", "IAP" }, matchDouble = { "match double", "IAP" }, giftReceived = { "gift", "Gift" },
	inviteGift = { "invite", "Onboarding" }, inviteReward = { "invite", "Gift" }, groupReward = { "group", "Gift" },
	firstFoldGift = { "first fold", "Onboarding" }, crashChest = { "crash course", "Onboarding" }, lessonGift = { "lesson", "Onboarding" }, prestige = { "prestige", "Gameplay" },
}
local function economy(player, currency, delta, balance, op)
	local where = SOURCES[op.kind] or { op.kind, "Gameplay" }
	local item = op.chest or op.catalogID or op.packKey or op.part
	local flow = delta > 0 and Enum.AnalyticsEconomyFlowType.Source or Enum.AnalyticsEconomyFlowType.Sink
	keep({ currency, delta, balance, where[1], item })
	if not real(player) then return end
	pcall(Analytics.LogEconomyEvent, Analytics, player, flow, currency, math.abs(delta), balance, where[2], where[1],
		item and labels({ "Item - " .. tostring(item) }) or nil)
end

-- ===== The shop (plan step 2) and time on each menu screen =====
-- A shop visit starts when the shop board, Customize or the chests open, and lasts until another screen; one Shop
-- funnel run per visit. Buys outside a visit (fold cam, report card) aren't in the funnel; their RobuxBox events are.
-- Paper buys never show Roblox's box, so the box is the RobuxBox event, not a funnel step (a skipped step counts as done).
local SHOP = { shop = true, customize = true, chests = true }
local SCREENS = { game = true, home = true, pause = true, queued = true, settings = true, hangar = true, emotes = true,
	missions = true, playtime = true, gift = true, range = true, boosts = true, feedback = true }
for name in SHOP do SCREENS[name] = true end
local VIEWS = { ["report card"] = true, ["fold cam"] = true, standings = true,
	["buy another"] = true } -- shown over the game, timed by the client (buy another: pressed on a chest's prize, seconds after it showed)
-- The fold cam's offers and their steps: the weapon's buy moment; a skin's or trail's card and each of its buttons.
local LOOK_STEPS = { seen = true, ["find in hangar"] = true, ["buy now"] = true, bought = true }
local FOLD = { ["fold weapon"] = { seen = true, tapped = true, bought = true }, ["fold skin"] = LOOK_STEPS, ["fold trail"] = LOOK_STEPS }
-- What pilots do to each other (PilotCard, Scoreboard, Reactions): shown or pressed.
local MEET = { ["pilot card"] = { seen = true }, bounty = { seen = true }, duel = { tapped = true }, reaction = { seen = true }, crowd = { seen = true } }
-- The desk's Invite friends button (shown with the desk, pressed, then its paper's "How it works" and Invite), the
-- hangar's treasure chest, toy mechanic and shop stall (DeskHangar).
local DESK = { ["desk rewards"] = { seen = true, tapped = true }, ["desk invite"] = { seen = true, tapped = true, how = true, invited = true }, mechanic = { tapped = true },
	["unlock card"] = { seen = true, tapped = true }, ["bench gun"] = { seen = true, tapped = true }, ["bench plane"] = { seen = true, tapped = true }, -- (the first match's unlock, and what stands on the workbench)
	["code chest"] = { seen = true, tapped = true, no = true }, -- (a creator's code: its chest opened at once, or kept)
	["first gift"] = { seen = true, tapped = true }, -- (the first match's chest: carried in, opened)
	["crash course"] = { seen = true, tapped = true, no = true }, -- (its offer: shown, Play, Keep fighting)
	["start question"] = { seen = true, play = true, lesson = true }, -- (the first desk: the Crash Course now, or play)
	["build plane"] = { seen = true, shape = true, paper = true, part = true, upgraded = true, done = true, launched = true }, -- (BuildLesson: each step reached; launched: Launch pressed before it could begin)
	["shop stall"] = { tapped = true }, ["escape shop"] = { tapped = true } } -- (the shop's two doors in a match: the stall in the hangar, the escape menu)
local MISSIONS = { ["claim all"] = { seen = true, tapped = true } } -- the Missions screen's Claim all button: shown (once an opening), pressed
local BOOSTS = { ["boost note"] = { seen = true, used = true, kept = true } } -- "You got a boost!": shown, Use now, Keep
local DEALS = { deals = { seen = true, opened = true } } -- the shop's weekly deals: the page shown (once a visit), one opened large
local LESSONS = { flight = true, combat = true, hangar = true, crash = true, quick = true, build = true } -- the Training board's lessons (Tutorial), and Build your plane
local STEPS = { "Opened shop", "Looked at an item", "Pressed Buy", "Bought" }
local LIMIT = 40 -- client reports a minute per player; more are dropped (a stuck or cheating client can't flood the dashboard)
local players = setmetatable({}, { __mode = "k" })
local function state(player)
	players[player] = players[player] or {}
	return players[player]
end
local function item(id) return type(id) == "string" and (PARTS[id] or Looks.item(id) ~= nil) end

function Telemetry.shopStep(player, step)
	local visit = players[player] and players[player].shop
	if not visit or step <= visit.step then return end
	visit.step = step
	keep({ "Shop", step, STEPS[step] })
	if real(player) then pcall(Analytics.LogFunnelStepEvent, Analytics, player, "Shop", visit.id, step, STEPS[step]) end
end

function Telemetry.screen(player, name)
	local s = state(player)
	if s.screen == name then return end
	if s.screen then Telemetry.event(player, "ScreenSeconds", math.floor(os.clock() - s.since), "Screen - " .. s.screen) end
	s.screen, s.since = name, os.clock()
	if not SHOP[name] then s.shop = nil
	elseif not s.shop then
		s.shop = { id = Http:GenerateGUID(false), step = 0 }
		Telemetry.shopStep(player, 1)
	end
end

-- The client's reports (TelemetryReport remote): a menu screen shown, or an item's card closed after `seconds`
-- (an item the player doesn't own, tried on in Customize). Untrusted: names and items checked, rate capped.
function Telemetry.report(player, kind, a, b)
	local s = state(player)
	local minute = os.clock() // 60
	if s.minute ~= minute then s.minute, s.count = minute, 0 end
	s.count += 1
	if s.count > LIMIT then return end
	if kind == "screen" and SCREENS[a] then Telemetry.screen(player, a)
	elseif kind == "look" and item(a) and type(b) == "number" and b == b then
		Telemetry.event(player, "ItemLooked", math.clamp(math.floor(b), 0, 600), "Item - " .. a)
		Telemetry.shopStep(player, 2)
	elseif kind == "view" and VIEWS[a] and type(b) == "number" and b == b then -- the report card, the fold cam
		Telemetry.event(player, "ScreenSeconds", math.clamp(math.floor(b), 0, 600), "Screen - " .. a)
	elseif kind == "offer" and FOLD[a] and FOLD[a][b] then -- the fold cam's cards (FoldCam)
		Telemetry.event(player, a == "fold weapon" and "FoldWeapon" or "FoldLook", 1, "Step - " .. b, a ~= "fold weapon" and "Kind - " .. a:sub(6) or nil)
	elseif kind == "offer" and MEET[a] and MEET[a][b] then
		Telemetry.event(player, "Meet", 1, "What - " .. a, "Step - " .. b)
	elseif kind == "offer" and DESK[a] and DESK[a][b] then
		Telemetry.event(player, "Desk", 1, "What - " .. a, "Step - " .. b)
	elseif kind == "offer" and MISSIONS[a] and MISSIONS[a][b] then
		Telemetry.event(player, "Missions", 1, "What - " .. a, "Step - " .. b)
	elseif kind == "offer" and BOOSTS[a] and BOOSTS[a][b] then
		Telemetry.event(player, "BoostNote", 1, "Step - " .. b)
	elseif kind == "offer" and DEALS[a] and DEALS[a][b] then
		Telemetry.event(player, "Deals", 1, "Step - " .. b)
	elseif kind == "deadtap" and SCREENS[a] then -- three quick taps on one spot that does nothing (Report.taps)
		Telemetry.event(player, "DeadTaps", 1, "Screen - " .. a)
	elseif kind == "lesson" and (a == nil or LESSONS[a] and type(b) == "number" and b % 1 == 0 and b >= 1 and b <= 99) then
		s.lesson = a and { a, b } or nil -- the lesson and step a player is on (Tutorial), nil once it is finished
	elseif kind == "lessonQuit" and s.lesson and (a == "menu" or a == "skipped") then
		Telemetry.event(player, "LessonLeft", s.lesson[2], "Lesson - " .. s.lesson[1], "Step " .. s.lesson[2], "How - " .. a)
		s.lesson = nil
	elseif kind == "invite" then
		Telemetry.event(player, "Friends", 1, "Step - invite prompt")
	elseif kind == "notify" and (a == "shown" or a == "can ask again" or a == "cannot ask again") then
		-- Roblox's notification box (MenuController). After it closes, "can ask again" would mean a no and "cannot" a
		-- yes, if Roblox's check doesn't count its 30-day pause (undocumented): a split here shows a yes can be told.
		Telemetry.event(player, "NotifyBox", 1, "Step - " .. a)
	end
end

-- What a player is doing now, for the idle and leaving records: the menu screen, else the plane's state.
local function doing(s, planeState)
	return string.lower(tostring(s.screen ~= nil and s.screen ~= "game" and s.screen or planeState or s.screen or "joining"))
end
-- No press, move or tap for a minute (RoundRuntime, from the client's "here" notes), once per idle stretch.
function Telemetry.idle(player, planeState)
	Telemetry.event(player, "Idle", 1, "Where - " .. doing(state(player), planeState))
end
-- Leaving the game (FlightService, before the plane goes): what they were doing, and the last screen's seconds.
-- "joining": they left before the first menu showed.
function Telemetry.left(player, planeState)
	local s = state(player)
	Telemetry.event(player, "LeftGame", 1, "Doing - " .. doing(s, planeState))
	if s.lesson then Telemetry.event(player, "LessonLeft", s.lesson[2], "Lesson - " .. s.lesson[1], "Step " .. s.lesson[2], "How - left game") end
	if s.screen then Telemetry.event(player, "ScreenSeconds", math.floor(os.clock() - s.since), "Screen - " .. s.screen) end
	players[player] = nil
end
-- Join times (the client's load report, sent up to twice): seconds to the menu and to Play-ready, by device kind.
local DEVICES = { phone = true, tablet = true, pc = true }
function Telemetry.join(player, report)
	if type(report) ~= "table" or type(report.times) ~= "string" then return end
	local s = state(player)
	local kind = type(report.device) == "string" and report.device:match("^(%a+)")
	kind = DEVICES[kind] and kind or "other"
	for _, step in { { "menus", "Menu" }, { "play screens", "Play-ready" } } do
		local seconds = tonumber(report.times:match(step[1] .. " ([%d%.]+)"))
		if seconds and not s[step[2]] then
			s[step[2]] = true
			Telemetry.event(player, "JoinSeconds", math.floor(seconds * 10) / 10, "Step - " .. step[2], "Device - " .. kind)
		end
	end
end

-- A Range build flown with parts the player doesn't own yet (HangarService); owns(id) answers for this player.
function Telemetry.tried(player, loadout, owns)
	local ids = { loadout.body, loadout.nose, loadout.wings, loadout.tail, loadout.utility }
	for _, weapon in loadout.weapon_mounts or {} do if weapon then table.insert(ids, weapon) end end
	local seen = {}
	for _, id in ids do
		if PARTS[id] and not seen[id] and not owns(id) then
			seen[id] = true
			Telemetry.event(player, "ItemTried", 1, "Item - " .. id, "How - range")
		end
	end
end

-- Roblox's purchase box for an offer: "Shown", then "Bought" or "Cancelled" (CommerceService). Bought ends a shop visit's run.
function Telemetry.robuxBox(player, offerKey, what)
	Telemetry.event(player, "RobuxBox", 1, "Item - " .. tostring(offerKey), what)
	if what == "Bought" then Telemetry.shopStep(player, 4) end
end

-- A Paper buy refused for too little Paper: how short, and for what ("part <id>", "chest <id>", "refold").
function Telemetry.paperShort(player, what, short)
	Telemetry.event(player, "PaperShort", math.max(0, math.floor(short)), "Item - " .. what, Telemetry.band(short))
end

-- After a save change (ProfileRuntime:process): Paper and XP in or out, and a level reached with the matches it took.
-- Reward loops used (step 3), from a save change's result: the gift calendar's day, a missed-days save or drop, the
-- treasure map's boxes, chests opened (which, what came out, new or a duplicate), missions claimed, tally marks held.
local REWARDS = {
	DailyGiftArrived = function(r) return "GiftArrived", 1, "Day - " .. tostring(r.day) end,
	DailyGiftClaimed = function(r) return "GiftClaimed", r.day or 0, "Day " .. tostring(r.day) end,
	PlaytimeBoxTaken = function(r) return "MapBox", 1, "Box " .. tostring(r.box) end,
	ChestOpened = function(r) return "ChestOpened", 1, "Chest - " .. tostring(r.chest), "Got - " .. tostring(r.skin), (r.refund or 0) > 0 and "Duplicate" or "New" end,
	MissionClaimed = function(_, op) return "MissionClaimed", 1, "List - " .. tostring(op.list) end,
	-- Part upgrades (docs/plan/PART-UPGRADES-PLAN.md): which part and way, tokens bought, Unfolds with how many came back.
	PartUpgraded = function(r) return "PartUpgraded", r.count, "Item - " .. r.part, "Way - " .. (r.way == 1 and "Stronger" or "Steadier"), "With - " .. r.how end,
	UpgradeTokenGranted = function() return "TokenBought", 1 end,
	ModePickBought = function() return "ModePickBought", 1 end,
	Unfolded = function(r, op) return "Unfolded", r.back, op.kind == "receipt" and "With - Robux" or r.paper == 0 and "With - free" or "With - Paper" end,
	TallyMarked = function(r) return "TallyMarks", r.marks or 0, Telemetry.band(r.marks or 0) end,
}
-- A first match's stamp (ProfileSchema.firstMatch) as three labels: folds, times folded, device and whether lessons came first.
local function firstLabels(f)
	local folds = f.folds >= 4 and "4+" or f.folds >= 2 and "2-3" or tostring(f.folds)
	local downs = f.deaths >= 8 and "8+" or f.deaths >= 4 and "4-7" or f.deaths >= 2 and "2-3" or "0-1"
	return "Folds " .. folds, "Folded " .. downs, "Device - " .. f.device .. (f.lessons and " + lessons" or " - no lessons") -- (Roblox refuses a comma or quote in a label)
end
-- A visit on a later day than the first match (RoundRuntime:firstJoin): value, the days since. The number to watch: users
-- with CameBack over users with FirstMatch, for each label (Custom events, count unique users, by label).
function Telemetry.cameBack(player, first, today)
	if today > first.day then Telemetry.event(player, "CameBack", today - first.day, firstLabels(first)) end
end
local function bought(ownership)
	local n = 0
	for id in ownership or {} do if PRICED[id] then n += 1 end end
	return n
end
function Telemetry.saved(player, op, before, after, result)
	if after.firstMatch and not before.firstMatch then Telemetry.event(player, "FirstMatch", 1, firstLabels(after.firstMatch)) end
	-- The first part bought (Paper or Robux): how many matches it took. The number to watch: its average value.
	if before.ownership and bought(before.ownership) == 0 and bought(after.ownership) > 0 then
		local id = op.catalogID or type(op.grant) == "table" and op.grant.catalogID or "?"
		local matches = after.statistics and after.statistics.matches or 0
		Telemetry.event(player, "FirstPart", matches, "Item - " .. tostring(id), "Matches " .. Telemetry.band(matches), op.kind == "equipmentPurchase" and "With - Paper" or "With - Robux")
	end
	local reward = type(result) == "table" and REWARDS[result.type]
	if reward then Telemetry.event(player, reward(result, op)) end
	if op.kind == "dailyGift" and (op.choice == "save" or op.choice == "drop") then
		Telemetry.event(player, "GiftStreak", 1, "Choice - " .. op.choice)
	end
	-- Boosts got and boosts started (Alan 2026-12-19). The number to watch: "used" against "kept"; few used = they're forgotten.
	local had, has = before.keptBoosts or {}, after.keptBoosts or {}
	if op.kind == "useBoost" then
		local resource, seconds = Commerce.boostOf(op.boost)
		Telemetry.event(player, "Boosts", 1, "Step - used", (after.boosts and after.boosts[resource == "xp" and "permanentXP" or "permanentPaper"] and "Kind - 3x " or "Kind - 2x ") .. resource, "Length - " .. Commerce.boostLength(seconds))
	elseif had ~= has then
		for key, n in has do
			local more = n - (had[key] or 0)
			local resource, seconds = Commerce.boostOf(key)
			if more > 0 then Telemetry.event(player, "Boosts", more, "Step - kept", "Kind - 2x " .. resource, "Length - " .. Commerce.boostLength(seconds)) end
		end
	end
	if op.kind == "inviteJoin" then Telemetry.event(player, "Friends", 1, "Step - joined by invite") end
	-- The beta time capsule (shared/Capsule): each goal as it is done, the capsule earned, and the player's 3rd match.
	-- The number to watch: users with "Earned" over users with "Reached 3 matches" (Custom events, by label).
	if after.capsule ~= before.capsule then
		local was, now = Capsule.progress(before.capsule), Capsule.progress(after.capsule)
		for i, goal in now do
			if goal.done and not was[i].done then Telemetry.event(player, "Capsule", 1, "Goal - " .. goal.id) end
		end
		if Capsule.earned(after.capsule) and not Capsule.earned(before.capsule) then Telemetry.event(player, "Capsule", 1, "Earned") end
	end
	local played, plays = before.statistics and before.statistics.matches or 0, after.statistics and after.statistics.matches or 0
	if played < 3 and plays >= 3 then Telemetry.event(player, "Capsule", 1, "Reached 3 matches") end
	if op.kind == "equipmentPurchase" or op.kind == "openChest" and op.source == "paper" then Telemetry.shopStep(player, 4) end
	local paper = math.floor((after.paperMilli or 0) / Economy.MILLI) - math.floor((before.paperMilli or 0) / Economy.MILLI)
	if paper ~= 0 then economy(player, "Paper", paper, math.floor(after.paperMilli / Economy.MILLI), op) end
	local xp = math.floor((after.xpMilli or 0) / Economy.MILLI) - math.floor((before.xpMilli or 0) / Economy.MILLI)
	if xp ~= 0 then economy(player, "XP", xp, math.floor(after.xpMilli / Economy.MILLI), op) end
	local was, now = Economy.levelForXP(before.xpMilli or 0), Economy.levelForXP(after.xpMilli or 0)
	if type(was) == "number" and type(now) == "number" and now > was then
		local matches = after.statistics and after.statistics.matches or 0
		for level = was + 1, now do Telemetry.event(player, "LevelReached", matches, "Level " .. level) end
	end
end

return Telemetry
