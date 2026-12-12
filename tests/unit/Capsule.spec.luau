-- The beta time capsule's goals (shared/Capsule), their save (ProfileService) and their counting (Telemetry).
local Root = game.ReplicatedStorage.FlyFightPaper
local Capsule = require(Root.Shared.Capsule)
local Schema = require(Root.Shared.ProfileSchema)
local Catalog = require(Root.Shared.Catalog)
local Config = require(Root.Generated.Economy).time_capsule
local Service = require(game.ServerScriptService.FlyFightPaper.ProfileService)
local Telemetry = require(game.ServerScriptService.FlyFightPaper.Telemetry)
local Fake = require(script.Parent.Parent.fixtures.FakeProfiles)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}

local DAY = 86400
local WEAPONS = { pellet = true, popper = true, staple = true, thumbtack = true }
local function isWeapon(id) return WEAPONS[id] == true end
local function summary(at, folds, gear, extra)
	local byGear = {}
	for id, n in gear or {} do byGear[id] = { folds = n, assists = 0, damage = 0, seconds = 0 } end
	local s = { eligible = true, completedAt = at, mode = "FFA", folds = folds or 0, assists = 0, damage = 0, paper = 0, seconds = 0,
		wins = 0, top3 = 0, targets = 0, boosts = 0, zone_points = 0, zone_folds = 0, deaths = 0, best_life = 0, byGear = byGear, top_half = 0 }
	for k, v in extra or {} do s[k] = v end
	return s
end
local function done(state)
	local out = {}
	for _, row in Capsule.progress(state) do if row.done then table.insert(out, row.id) end end
	return table.concat(out, ",")
end

function Spec.run()
	local result, test = Suite.new()
	test("eight goals, none done on a new save, and a missing capsule is valid", function()
		local rows, count = Capsule.progress(nil)
		assert(#rows == 8 and count == 0 and not Capsule.earned(nil) and Capsule.valid(nil))
		assert(rows[2].text == "Finish " .. Config.matches .. " matches" and rows[2].need == Config.matches and rows[1].need == 1)
		assert(Capsule.valid(Capsule.fresh()) and Schema.copy(Capsule.fresh()))
	end)
	test("a counted match adds the match, its folds, its day and the weapons that folded; parts are not weapons", function()
		local before = table.freeze(Capsule.fresh())
		local s = Capsule.match(before, summary(10 * DAY + 5, 4, { pellet = 3, popper = 1, staple = 0, wings_0 = 4 }), isWeapon)
		assert(before.matches == 0 and s.matches == 1 and s.folds == 4 and #s.days == 1 and s.days[1] == 10)
		assert(table.concat(s.weapons, ",") == "pellet,popper", table.concat(s.weapons, ","))
		s = Capsule.match(s, summary(10 * DAY + 900, 2, { pellet = 2 }), isWeapon) -- the same day, the same weapon
		assert(s.matches == 2 and s.folds == 6 and #s.days == 1 and #s.weapons == 2)
		assert(Capsule.valid(s) and done(s) == "", done(s))
	end)
	test("a match that didn't count, or a summary that can't be read, changes nothing", function()
		local s = Capsule.match(nil, summary(DAY, 3, { pellet = 3 }), isWeapon)
		for _, bad in { false, summary(DAY, 3, {}, { eligible = false }), summary(DAY, -1), summary(-1, 1), summary(DAY, 1.5) } do
			assert(Capsule.match(s, bad, isWeapon) == s)
		end
		assert(Capsule.match(nil, false, isWeapon) == nil)
	end)
	test("the top half and a paper target tick from the match; a chest and a build tick on their own", function()
		local s = Capsule.match(nil, summary(DAY, 0, {}, { top_half = 1 }), isWeapon)
		assert(done(s) == "half", done(s))
		s = Capsule.match(s, summary(DAY, 0, {}, { targets = 2 }), isWeapon)
		assert(done(s) == "half,target", done(s))
		s = Capsule.tick(Capsule.tick(s, "chest"), "build")
		assert(done(s) == "chest,half,target,build" and Capsule.tick(s, "chest") == s)
		assert(not pcall(Capsule.tick, s, "matches"))
	end)
	test("counts stop at their numbers, and all eight done earns the capsule for good", function()
		local s = Capsule.tick(Capsule.tick(nil, "chest"), "build")
		for match = 1, Config.matches + 3 do
			assert(not Capsule.earned(s) or match > Config.matches)
			s = Capsule.match(s, summary(match * DAY, 40, { pellet = 1, popper = 1, staple = 1, thumbtack = 1 }, { top_half = 1, targets = 1 }), isWeapon)
		end
		assert(s.matches == Config.matches and s.folds == Config.folds and #s.days == Config.days and #s.weapons == Config.weapons)
		local _, count = Capsule.progress(s)
		assert(count == 8 and Capsule.earned(s) and Capsule.valid(s))
	end)
	test("a malformed capsule is refused", function()
		local function bad(change)
			local s = Capsule.fresh()
			change(s)
			return not Capsule.valid(s)
		end
		assert(bad(function(s) s.matches = Config.matches + 1 end) and bad(function(s) s.folds = -1 end))
		assert(bad(function(s) s.days = { 3, 3 } end) and bad(function(s) s.weapons = { "a", "b", "c", "d" } end))
		assert(bad(function(s) s.extra = true end) and bad(function(s) s.chest = nil end) and bad(function(s) s.half = 1 end))
		assert(not Capsule.valid(true))
	end)
	test("the save counts a match, an opened chest and a saved build that isn't the starter plane", function()
		local catalog = Catalog.new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
		local data = Schema.defaults(catalog)
		data.chests.stock.paper = 1
		local profile = Fake.new(data)
		local service = Service.new({ catalog = catalog, monotonic = function() return 100 end })
		assert(service:attach("user", profile, { connected = true, mapLoaded = true }).status == "ok")
		service.unix = function() return 1704067200 end
		local function apply(input)
			local outcome = service:apply("user", assert(service:prepare("user", input)))
			assert(outcome.status == "ok", tostring(outcome.code))
		end
		assert(profile.Data.capsule == nil)
		apply({ kind = "statistics", deltas = { matches = 1 }, missions = summary(1704067200, 2, { pellet = 2, wings_0 = 2 }, { top_half = 1 }) })
		local c = profile.Data.capsule
		assert(c.matches == 1 and c.folds == 2 and c.half and #c.weapons == 1 and c.weapons[1] == "pellet")
		apply({ kind = "statistics", deltas = { matches = 1 }, missions = false }) -- (a summary lost on the way: the match's statistics still save)
		assert(profile.Data.capsule.matches == 1)
		apply({ kind = "openChest", chest = "paper", opened = 0, source = "earned" })
		assert(profile.Data.capsule.chest)
		apply({ kind = "preset", slot = 1, name = "Renamed", loadout = catalog:starterLoadout() })
		assert(not profile.Data.capsule.build, "the starter plane is not the player's own build")
		local own = catalog:starterLoadout()
		own.weapon_mounts[1] = false
		apply({ kind = "preset", slot = 1, name = "Mine", loadout = own })
		assert(profile.Data.capsule.build and service:view("user", true).value.capsule.build)
	end)
	test("telemetry: each goal as it is done, the capsule earned, and the third match", function()
		table.clear(Telemetry.recent)
		local function labels()
			local out = {}
			for _, r in Telemetry.recent do if r[1] == "Capsule" then table.insert(out, r[3]) end end
			return table.concat(out, ";")
		end
		local before = { paperMilli = 0, xpMilli = 0, statistics = { matches = 2 } }
		local after = { paperMilli = 0, xpMilli = 0, statistics = { matches = 3 }, capsule = Capsule.tick(nil, "chest") }
		Telemetry.saved(nil, { kind = "statistics" }, before, after)
		assert(labels() == "Goal - chest;Reached 3 matches", labels())
		table.clear(Telemetry.recent)
		local nearly = Capsule.tick(nil, "build")
		for match = 1, Config.matches do
			nearly = Capsule.match(nearly, summary(match * DAY, 40, { pellet = 1, popper = 1, staple = 1 }, { top_half = 1, targets = 1 }), isWeapon)
		end
		local last = { paperMilli = 0, xpMilli = 0, statistics = { matches = 12 }, capsule = Capsule.tick(nearly, "chest") }
		Telemetry.saved(nil, { kind = "openChest" }, { paperMilli = 0, xpMilli = 0, statistics = { matches = 12 }, capsule = nearly }, last)
		assert(labels() == "Goal - chest;Earned", labels())
	end)
	return result
end
return Spec
