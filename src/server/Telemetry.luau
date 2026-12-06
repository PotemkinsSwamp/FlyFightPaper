-- The beta's telemetry (docs/plan/TELEMETRY-PLAN.md, Alan 2026-12-05): Roblox's AnalyticsService, server only. Roblox
-- shows totals and groups, never one person. Every call is pcall'd: analytics must never stop the game. Roblox sends
-- nothing from Studio, so Studio keeps the last 300 records in Telemetry.recent, mirrored as JSON on ServerStorage's
-- TelemetryRecent attribute (the Studio link's command line runs its own copy of this module).
local Analytics = game:GetService("AnalyticsService")
local Run = game:GetService("RunService")
local Http = game:GetService("HttpService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Economy = require(Root.Shared.EconomyRules)
local WEAPONS = {} -- (byGear also counts the plane's parts; the weapon records are weapons only)
for _, w in require(Root.Generated.Catalog).weapons do WEAPONS[w.id] = true end

local Telemetry = { recent = {} }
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
	for i, text in list do t[KEYS[i]] = text end
	return t
end
local function keep(record)
	if not studio then return end
	table.insert(Telemetry.recent, record)
	if #Telemetry.recent > 300 then table.remove(Telemetry.recent, 1) end
	game:GetService("ServerStorage"):SetAttribute("TelemetryRecent", Http:JSONEncode(Telemetry.recent))
end
local function real(player) return typeof(player) == "Instance" and player:IsA("Player") end -- (tests pass stand-ins)

-- One event: a name, a number and up to three labels ("Mode - ffa").
function Telemetry.event(player, name, value, ...)
	local list = { ... }
	keep({ name, value, table.concat(list, " | ") })
	if real(player) then pcall(Analytics.LogCustomEvent, Analytics, player, name, value, labels(list)) end
end

-- One player's numbers at the end of a match (the givens: folds, assists, damage, zone points, targets, place), each
-- with its band; then each weapon's folds, damage and seconds. summary: RoundRuntime:missionSummary's table.
function Telemetry.match(player, summary, place, level)
	local mode, levels = "Mode - " .. tostring(summary.mode), "Level " .. Telemetry.band(level or 1)
	for _, each in { { "MatchFolds", summary.folds }, { "MatchAssists", summary.assists }, { "MatchDamage", summary.damage },
		{ "MatchZonePoints", summary.zone_points }, { "MatchTargets", summary.targets } } do
		local n = each[2] or 0
		Telemetry.event(player, each[1], n, mode, levels, Telemetry.band(n))
	end
	if place then Telemetry.event(player, "MatchPlace", place, mode, levels, "Place " .. place) end
	for gear, g in summary.byGear or {} do
		if not WEAPONS[gear] then continue end
		Telemetry.event(player, "WeaponFolds", g.folds or 0, "Weapon - " .. gear, mode)
		Telemetry.event(player, "WeaponDamage", g.damage or 0, "Weapon - " .. gear, mode)
		Telemetry.event(player, "WeaponSeconds", g.seconds or 0, "Weapon - " .. gear, mode)
	end
end

-- Where Paper and XP come from and go to, in plain words (the dashboard's item), and Roblox's transaction type.
local SOURCES = {
	finalBonus = { "match", "Gameplay" }, contribution = { "match", "Gameplay" }, statistics = { "mission", "Gameplay" },
	missionClaim = { "mission", "Gameplay" }, dailyGift = { "daily gift", "TimedReward" },
	playtimeBox = { "treasure map", "TimedReward" }, openChest = { "chest", "Shop" }, paidChest = { "chest", "Shop" },
	equipmentPurchase = { "part", "Shop" }, refoldIntent = { "refold", "ContextualPurchase" },
	refoldRefund = { "refold refund", "ContextualPurchase" }, refoldCancel = { "refold refund", "ContextualPurchase" },
	receipt = { "Robux", "IAP" }, purchasedPaper = { "Robux", "IAP" }, paperJar = { "paper jar", "IAP" },
	starterPack = { "starter pack", "IAP" }, matchDouble = { "match double", "IAP" }, giftReceived = { "gift", "Gift" },
	inviteGift = { "invite", "Onboarding" }, inviteReward = { "invite", "Gift" }, groupReward = { "group", "Gift" },
	firstFoldGift = { "first fold", "Onboarding" }, prestige = { "prestige", "Gameplay" },
}
local function economy(player, currency, delta, balance, op)
	local where = SOURCES[op.kind] or { op.kind, "Gameplay" }
	local item = op.chest or op.catalogID or op.packKey
	local flow = delta > 0 and Enum.AnalyticsEconomyFlowType.Source or Enum.AnalyticsEconomyFlowType.Sink
	keep({ currency, delta, balance, where[1], item })
	if not real(player) then return end
	pcall(Analytics.LogEconomyEvent, Analytics, player, flow, currency, math.abs(delta), balance, where[2], where[1],
		item and labels({ "Item - " .. tostring(item) }) or nil)
end

-- After a save change (ProfileRuntime:process): Paper and XP in or out, and a level reached with the matches it took.
function Telemetry.saved(player, op, before, after)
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
