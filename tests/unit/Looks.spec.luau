local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Looks = require(Root.Shared.LooksRules)
local Schema = require(Root.Shared.ProfileSchema)
local Economy = require(Root.Shared.EconomyRules)
local Commerce = require(Root.Shared.CommerceRules)
local EconomyConfig = require(Root.Generated.Economy)
local CommerceConfig = require(Root.Generated.Commerce)
local Trails = require(Root.Generated.Trails)
local JSON = require(Root.Generated.JSONTypes)
local Catalog = require(Root.Shared.Catalog)
local Profile = require(game.ServerScriptService.FlyFightPaper.ProfileService)
local Fake = require(script.Parent.Parent.fixtures.FakeProfiles)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
local function configCopy(value)
	if value == JSON.Null or type(value) ~= "table" then return value end
	local out = {}; for key, child in pairs(value) do out[key] = configCopy(child) end; return out
end
local function rejected(result, err, code)
	assert(result == nil and type(err) == "table" and err.type == "LooksRejected", "expected typed rejection")
	assert(err.code == code, tostring(err.code) .. " != " .. code)
end
local function xpAtCap()
	local xp = 0
	for level = 1, EconomyConfig.level_cap - 1 do
		xp += (EconomyConfig.xp_next_level_base + math.floor(EconomyConfig.xp_next_level_step * (level - 1) ^ EconomyConfig.xp_next_level_power)) * Economy.MILLI
	end
	return xp
end
function Spec.run()
	local result, test = Suite.new()
	local catalog = Catalog.new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
	local function fresh(paper)
		local p = Schema.defaults(catalog); p.paperMilli = paper or 0; return p
	end
	local function fixture()
		local data = fresh(1234567); data.extensions = { keep = string.rep("x", 600) }
		local profile = Fake.new(data)
		local service = Profile.new({ catalog = catalog, monotonic = function() return 100 end, unix = function() return 20000 * 86400 end })
		assert(service:attach("user", profile, { connected = true, mapLoaded = true }).status == "ok")
		return service, profile
	end
	test("chest tier roll boundaries and the printed odds agree for a fresh collection", function()
		for _, chest in Looks.config().chests do
			local odds, counts = Looks.chestOdds(chest.id, {})
			local outcomes = {common=0, rare=0, legendary=0, mythical=0}
			for ticket = 1, 10000 do
				local first = true
				local id = Looks.drawChest(chest, function(n)
					if first then first = false; assert(n == 10000); return ticket end
					return n
				end)
				outcomes[Looks.item(id).tier] += 1
			end
			for tier, count in outcomes do
				assert(count == math.round(chest.weights[tier] * 100) and count == math.round(odds[tier] * 100))
				assert((count > 0) == (counts[tier] > 0))
			end
		end
		local paper = Looks.chestOdds("paper", {})
		assert(paper.mythical == .01 and paper.legendary == .24)
		local pool = Looks.chestItems("trail_paper")
		assert(#pool == 27)
		for _, item in pool do assert(item.kind == "trail" and item.tier ~= "mythical") end
	end)
	test("each chest's pitch names its best prize with a 1-in-5 chance, never rounding the chance up", function()
		local want = { paper = "1 in 5 rare 199", sticker = "2 in 5 rare 199", blue_ribbon = "1 in 4 legendary 599",
			golden_star = "1 in 5 mythical 999", trail_paper = "1 in 5 rare 149", trail_sticker = "2 in 5 rare 149",
			trail_blue_ribbon = "1 in 4 legendary 449", trail_golden_star = "Always legendary 449" }
		for id, line in want do
			local words, item = Looks.chestPitch(id)
			assert(words .. " " .. item.tier .. " " .. item.robux == line, id .. ": " .. tostring(words))
		end
		assert(Looks.chanceWords(28) == "1 in 4" and Looks.chanceWords(66) == "3 in 5" and Looks.chanceWords(19.99) == nil)
	end)
	test("a chest's climbing chance: up with every miss, back to the start on a win, and drawn by the odds it shows (Alan 2026-12-15)", function()
		local want = { paper = { "rare", 20.25, 3, "Rare+" }, sticker = { "legendary", 8.1, 3, "Legendary+" }, blue_ribbon = { "legendary", 28, 5, "Legendary+" },
			golden_star = { "mythical", 20, 5, "Mythical" }, trail_paper = { "rare", 20.25, 3, "Rare+" }, trail_sticker = { "legendary", 8.1, 3, "Legendary" },
			trail_blue_ribbon = { "legendary", 28, 5, "Legendary" } }
		local order = { common = 1, rare = 2, legendary = 3, mythical = 4 }
		for _, chest in Looks.config().chests do
			local id, climb = chest.id, want[chest.id]
			if not climb then
				assert(id == "trail_golden_star" and Looks.chestChance(id, {}) == nil and next(Looks.countMiss(id, nil, "legendary")) == nil and not Looks.chanceWon(id, "legendary"))
				continue
			end
			local tier, base, step, name = table.unpack(climb)
			assert(Looks.chanceName(id) == name and Looks.chestChance(id) == base and select(2, Looks.chestChance(id)) == tier)
			-- The worst luck there is: every opening misses for as long as it can.
			local misses, opening, last = nil, 0, 0
			repeat
				local chance = Looks.chestChance(id, misses)
				assert(math.abs(chance - math.min(100, base + step * opening)) < 1e-9 and chance > last, id .. " " .. opening)
				last = chance
				local odds, counts = Looks.chestOdds(id, misses)
				local sum, top = 0, 0
				for each, share in odds do
					sum += share; assert((share > 0) == (counts[each] > 0))
					if order[each] >= order[tier] then top += share end
				end
				assert(math.abs(sum - 100) < 1e-9 and math.abs(top - chance) < 1e-9)
				for _, item in Looks.chestItems(id, misses) do assert(odds[item.tier] > 0) end
				-- The first roll alone decides it: one ticket either side of the line.
				if misses then
					local line = 10000 - math.round(chance * 100)
					for ticket, won in { [line] = false, [line + 1] = true } do
						if ticket >= 1 then
							local first = true
							local prize = Looks.item(Looks.drawChest(chest, function(n) if first then first = false; assert(n == 10000); return ticket end; return 1 end, misses))
							assert(Looks.chanceWon(id, prize.tier) == won, id .. " " .. ticket)
						end
					end
				end
				local prize = Looks.item(Looks.drawChest(chest, function() return 1 end, misses))
				assert(Looks.chanceWon(id, prize.tier) == (chance >= 100))
				misses = Looks.countMiss(id, misses, prize.tier)
				opening += 1
			until chance >= 100
			assert(misses[id] == nil and Looks.chestChance(id, misses) == base, "a win goes back to the start")
			local kept = Looks.countMiss(id, { [id] = 3, other = 2 }, tier)
			assert(kept[id] == nil and kept.other == 2 and Looks.chestChance(id, { [id] = 999 }) == 100)
		end
		-- Real rolls follow the odds shown, rarity by rarity.
		local rng, seen, N = Random.new(7), { common = 0, rare = 0, legendary = 0, mythical = 0 }, 40000
		local odds = Looks.chestOdds("blue_ribbon", { blue_ribbon = 3 })
		for _ = 1, N do seen[Looks.item(Looks.drawChest(Looks.chest("blue_ribbon"), function(n) return rng:NextInteger(1, n) end, { blue_ribbon = 3 })).tier] += 1 end
		for tier, count in seen do assert(math.abs(count / N * 100 - odds[tier]) < 1, tier .. " " .. count / N * 100 .. " / " .. odds[tier]) end
	end)
	test("each skin can occupy its tier slot and copies have the advertised Paper value", function()
		local chest = Looks.chest("golden_star")
		local odds, counts = Looks.chestOdds(chest.id)
		assert(odds.rare == 0 and counts.rare == 0 and odds.legendary == 80 and odds.mythical == 20 and counts.mythical == 6 and counts.legendary == 9)
		local trail = Looks.chestOdds("trail_golden_star")
		assert(trail.rare == 0 and trail.legendary == 100)
		for index, id in {"dragon", "origami_crane", "pixel_invader", "ufo", "crystal_jet", "phantom"} do
			assert(Looks.drawChest(chest, function(n) return n == 6 and index or n end) == id)
		end
		assert(Looks.duplicateRefund("galaxy") == 280 and Looks.duplicateRefund("origami_crane") == 3000)
	end)
	test("looks config and item identities are cached frozen and match the approved prices", function()
		local cfg = Looks.config()
		assert(cfg == Looks.config() and table.isfrozen(cfg) and table.isfrozen(cfg.skins[1]) and table.isfrozen(cfg.tiers.common))
		assert(#cfg.skins == 44 and #cfg.trails == 34)
		for tier, prices in pairs({ common = {2800,49}, rare = {5600,199}, legendary = {30000,599}, mythical = {60000,999}, trail = {900,49}, rare_trail = {1900,149}, legendary_trail = {1900,449} }) do
			assert(cfg.tiers[tier].paper == prices[1] and cfg.tiers[tier].robux == prices[2])
		end
		for _, entry in ipairs(cfg.skins) do
			local item = assert(Looks.item(entry.id))
			assert(item.id == entry.id and item.name == entry.name and item.kind == "skin" and item.tier == entry.tier and not item.sold)
			local prices = cfg.tiers[item.tier] or {} -- a Secret has no price
			assert(item.paper == prices.paper and item.robux == prices.robux and item.trail == entry.trail)
			assert(table.isfrozen(item))
		end
		for _, entry in ipairs(cfg.trails) do
			local item = assert(Looks.item(entry.id))
			local prices = if entry.tier == "secret" then {} else cfg.tiers[entry.price_tier or "trail"] -- a Secret has no price
			assert(item.kind == "trail" and item.sold == entry.sold and item.paper == prices.paper and item.robux == prices.robux)
		end
		assert(Looks.item("missing") == nil and Looks.item(nil) == nil and not Looks.owns(nil, "dragon"))
		assert(not pcall(function() cfg.tiers.common.paper = 1 end))
	end)
	test("printed cells stay unique across skins and trails, including pending bundles", function()
		local seen = {}
		for _,list in {Looks.config().skins,Looks.config().trails} do
			for _,entry in list do
				local slot = entry.card
				assert(slot and slot%1==0 and slot>=0 and slot<90 and not seen[slot],entry.id)
				seen[slot]=entry.id
			end
		end
		assert(seen[52]=="folded_petals" and seen[60]=="rocket_smoke" and seen[74]=="spirit_wake" and seen[75]=="bumblebee" and seen[82]=="phantom")
	end)
	test("cosmetic grants preserve the balance and return detached immutable ownership", function()
		local p = fresh(900123)
		local before = Schema.canonical(p)
		local result = assert(Looks.grant(Schema.freeze(p), "confetti", "earned-trail"))
		assert(result.profile.paperMilli == 900123 and result.profile.looks.owned.confetti)
		assert(Schema.canonical(p) == before and result.profile.looks ~= p.looks)
		assert(table.isfrozen(result.profile.looks.owned) and table.isfrozen(result.operation))
	end)
	test("Only Mythical rewards grant their matching trail and nothing is automatically worn", function()
		for skin, trail in pairs({ shark_jet = "water_spray", ninja = "smoke_bomb", hot_rod = "backfire", stealth = "silver_chaff",
			bumblebee="pollen_bloom", mech="steam_bolts", pirate="coin_spray", rocket="rocket_smoke",
            pixel_invader="pixel_burst", ufo="beam_rings", crystal_jet="shard_dust", phantom="spirit_wake",
            race_car = "photo_finish", dragon = "dragon_embers", origami_crane = "folded_petals" }) do
			local bought = assert(Looks.grant(fresh(60000000), skin, "bundle"))
			local value, err = Looks.buyWithPaper(fresh(60000000), skin, "direct-skin-buy")
			rejected(value, err, "chest_only")
			assert(Looks.owns(bought.profile, skin) and Looks.owns(bought.profile, trail) == (Looks.item(skin).tier == "mythical"))
			assert(next(bought.profile.looks.worn) == nil)
		end
	end)
	test("Mythical trails are never sold or granted alone and unknown looks are rejected", function()
		for _, method in ipairs({ Looks.buyWithPaper, Looks.grant }) do
			for _, id in ipairs({ "dragon_embers", "folded_petals" }) do
				local p = fresh(60000000); local before = Schema.canonical(p)
				local value, err = method(p, id, "not-sold"); rejected(value, err, "not_sold")
				assert(Schema.canonical(p) == before)
			end
			local value, err = method(fresh(), "missing", "unknown"); rejected(value, err, "unknown_look")
		end
	end)
	test("every flight trail can be drawn or unlocked from a skin and worn using its saved ID", function()
		local bundles = {}
		for _, skin in Looks.config().skins do
			if skin.trail then bundles[skin.trail] = skin.id end
		end
		for id, effect in Trails.trails do
			assert(#effect.pieces > 0 or type(effect.effect)=="string", id)
			local item = assert(Looks.item(id), id)
			assert(not item.pendingSkin, id)
			local purchase = if item.sold then id else assert(bundles[id], id)
			local p = assert(Looks.grant(fresh(60000000), purchase, "buy")).profile
			local worn = assert(Looks.wear(p, {"loadout1"}, nil, id, "trail-only")).profile
			local skin, trail = Looks.worn(worn.looks, "loadout1")
			assert(trail == id and skin == "" and Schema.validate(worn, catalog), id)
		end
		for _, item in Looks.config().trails do assert(Trails.trails[item.id], item.id) end
	end)
	test("each preset flies in its own paint, which nobody owns by it; a skin put on it goes over it", function()
		local p, seen = fresh(), {}
		for _, class in catalog:classes() do
			local skin, trail = Looks.flown(p.looks, "class:" .. class.id)
			assert(Looks.item(skin).tier == "common" and trail == "" and not seen[skin], class.id)
			seen[skin] = true
			assert(not Looks.owns(p, skin) and Looks.worn(p.looks, "class:" .. class.id) == "")
			local value, err = Looks.wear(p, {"loadout1"}, skin, nil, "not-yours"); rejected(value, err, "not_owned")
		end
		assert(Looks.flown(p.looks, "loadout1") == "" and Looks.flown(nil, nil) == "" and Looks.flown(nil, "class:nope") == "")
		local own = assert(Looks.wear(assert(Looks.grant(p, "eight_bit", "g")).profile, {"class:fighter"}, "eight_bit", nil, "w")).profile
		assert(Looks.flown(own.looks, "class:fighter") == "eight_bit" and Looks.flown(own.looks, "class:scout") == "jungle_camo")
	end)
	test("direct trail buys stay closed at every balance", function()
		for _, balance in {0, 899999, 900000, 60000000} do
			local p = fresh(balance)
			local before = Schema.canonical(p)
			local value, err = Looks.buyWithPaper(p, "confetti", "direct")
			rejected(value, err, "chest_only")
			assert(Schema.canonical(p) == before)
		end
	end)
	test("receipt grants do not charge money and repeat grants report already owned", function()
		local p = fresh(123)
		local granted = assert(Looks.grant(p, "shark_jet", "grant"))
		assert(granted.profile.paperMilli == 123 and granted.operation.chargedMilli == 0 and not granted.operation.alreadyOwned)
		assert(not Looks.owns(granted.profile, "water_spray") and not Looks.owns(p, "shark_jet"))
		local again = assert(Looks.grant(granted.profile, "shark_jet", "grant-again"))
		assert(again.operation.alreadyOwned and Schema.canonical(again.profile) == Schema.canonical(granted.profile))
		assert(Looks.owns(assert(Looks.grant(p, "confetti", "plain-trail")).profile, "confetti"))
	end)
	test("all mutations require bounded operation ids and reject malformed profiles", function()
		for _, id in ipairs({ "", string.rep("x", 161), false, 7 }) do
			local value, err = Looks.buyWithPaper(fresh(), "dragon", id); rejected(value, err, "invalid_operation_id")
			value, err = Looks.grant(fresh(), "dragon", id); rejected(value, err, "invalid_operation_id")
			value, err = Looks.wear(fresh(), {"loadout1"}, "", "", id); rejected(value, err, "invalid_operation_id")
		end
		for _, damage in ipairs({ function(p) p.paperMilli = -1 end, function(p) p.paperMilli = 0.5 end,
			function(p) p.paperMilli = math.huge end, function(p) p.looks = nil end,
			function(p) p.looks.owned.dragon = false end, function(p) p.loop = p end,
			function(p) p.extra = function() end end, function(p) setmetatable(p.looks, {}) end }) do
			local p = fresh(60000000); damage(p)
			local value, err = Looks.grant(p, "water_spray", "bad-profile"); rejected(value, err, "invalid_profile")
		end
	end)
	test("wear requires owned items of the correct kind and saves both selections atomically", function()
		local L1 = {"loadout1"}
		local p = assert(Looks.grant(fresh(), "shark_jet", "wear-grant")).profile
		p = assert(Looks.grant(p, "water_spray", "own-trail")).profile
		local value, err = Looks.wear(p, L1, "dragon", "water_spray", "not-owned"); rejected(value, err, "not_owned")
		value, err = Looks.wear(p, L1, "shark_jet", "confetti", "trail-not-owned"); rejected(value, err, "not_owned")
		value, err = Looks.wear(p, L1, "water_spray", "", "wrong-skin"); rejected(value, err, "wrong_kind")
		value, err = Looks.wear(p, L1, "", "shark_jet", "wrong-trail"); rejected(value, err, "wrong_kind")
		local worn = assert(Looks.wear(p, L1, "shark_jet", "water_spray", "wear"))
		local skin, trail = Looks.worn(worn.profile.looks, "loadout1")
		assert(skin == "shark_jet" and trail == "water_spray" and Schema.validate(worn.profile, catalog))
		assert(next(p.looks.worn) == nil and table.isfrozen(worn.profile.looks))
		local removed = assert(Looks.wear(worn.profile, L1, "", "", "remove"))
		skin, trail = Looks.worn(removed.profile.looks, "loadout1")
		assert(skin == "" and trail == "" and Looks.owns(removed.profile, "shark_jet"))
		assert(select(1, Looks.worn(assert(Looks.wear(worn.profile, L1, "", "water_spray", "trail-only")).profile.looks, "loadout1")) == "")
	end)
	test("a skin and trail belong to the plane: one loadout wears them, the others do not", function()
		local p = assert(Looks.grant(assert(Looks.grant(fresh(), "shark_jet", "g1")).profile, "confetti", "g2")).profile
		local a = assert(Looks.wear(p, {"loadout2"}, "shark_jet", nil, "w1")).profile
		for _, key in {"loadout1", "range1"} do
			local skin, trail = Looks.worn(a.looks, key); assert(skin == "" and trail == "", key)
		end
		local b = assert(Looks.wear(a, {"loadout2"}, nil, "confetti", "w2")).profile
		local skin, trail = Looks.worn(b.looks, "loadout2")
		assert(skin == "shark_jet" and trail == "confetti" and Schema.validate(b, catalog))
	end)
	test("one wear can name several planes and puts the look on exactly those", function()
		local class = catalog:classes()[1]; class = class.id or class
		local keys = {"loadout1", "loadout3", "class:" .. class}
		local p = assert(Looks.grant(fresh(), "shark_jet", "g1")).profile
		local w = assert(Looks.wear(p, keys, "shark_jet", nil, "w1")).profile
		local count = 0
		for key, entry in w.looks.worn do count += 1; assert(table.find(keys, key) and entry.skin == "shark_jet", key) end
		assert(count == 3 and Schema.validate(w, catalog))
	end)
	test("taking both off a plane removes its entry", function()
		local p = assert(Looks.grant(fresh(), "shark_jet", "g1")).profile
		local w = assert(Looks.wear(p, {"loadout1", "loadout2"}, "shark_jet", "", "w1")).profile
		assert(w.looks.worn.loadout1 and w.looks.worn.loadout2)
		local off = assert(Looks.wear(w, {"loadout1"}, "", "", "w2")).profile
		assert(off.looks.worn.loadout1 == nil and off.looks.worn.loadout2 and Schema.validate(off, catalog))
	end)
	test("wear refuses bad plane lists and the schema refuses bad worn entries", function()
		local p = assert(Looks.grant(fresh(), "shark_jet", "g1")).profile
		for _, keys in {{}, {"loadout0"}, {"loadout9x"}, {"plane1"}, "loadout1", 5} do
			local value, err = Looks.wear(p, keys, "shark_jet", nil, "bad"); rejected(value, err, "invalid_plane")
		end
		for _, damage in {
			function(q) q.looks.worn.loadout9 = {skin = "", trail = ""} end,
			function(q) q.looks.worn["class:nope"] = {skin = "", trail = ""} end,
			function(q) q.looks.worn.loadout1 = {skin = "shark_jet", trail = "", extra = true} end } do
			local q = assert(Schema.copy(p)); damage(q); assert(not Schema.validate(q, catalog))
		end
	end)
	test("fresh profiles have empty valid looks and schema validation rejects invalid ownership or selections", function()
		local p = fresh()
		assert(p.schemaVersion == Schema.VERSION and next(p.looks.owned) == nil and next(p.looks.worn) == nil)
		assert(Schema.validate(p, catalog))
		for _, damage in ipairs({ function(q) q.looks = nil end, function(q) q.looks.extra = true end,
			function(q) q.looks.owned.missing = true end, function(q) q.looks.owned.dragon = false end,
			function(q) q.looks.worn.loadout1 = { skin = "dragon", trail = "" } end, function(q) q.looks.worn.loadout1 = { skin = "", trail = "confetti" } end,
			function(q) q.looks.owned.confetti = true; q.looks.worn.loadout1 = { skin = "confetti", trail = "" } end,
			function(q) q.looks.owned.dragon = true; q.looks.worn.loadout1 = { skin = "", trail = "dragon" } end }) do
			local q = fresh(); damage(q); assert(not Schema.validate(q, catalog))
		end
	end)
	test("old saves gain empty looks without changing the original save or unrelated progress", function()
		local p = fresh(12345); p.schemaVersion = 12; p.looks = nil; p.extensions = { keep = true }
		local before = Schema.canonical(p); local expected = assert(Schema.copy(p))
		expected.schemaVersion = Schema.VERSION; expected.looks = { owned = {}, worn = {} }
		local migrated = assert(Schema.migrate(Schema.freeze(p), catalog))
		assert(Schema.canonical(migrated) == Schema.canonical(expected) and Schema.validate(migrated, catalog))
		assert(Schema.canonical(p) == before)
	end)
	test("migration restores only Mythical bundles and preserves explicitly owned Legendary trails", function()
		local p = fresh(12345)
		p.schemaVersion = 12
		p.looks = { owned = { ninja = true, origami_crane = true, water_spray = true, rainbow_marker = true }, skin = "ninja", trail = "rainbow_marker" }
		local migrated = assert(Schema.migrate(Schema.freeze(p), catalog))
		local skin, trail = Looks.worn(migrated.looks, "loadout1")
		assert(not migrated.looks.owned.smoke_bomb and migrated.looks.owned.water_spray and migrated.looks.owned.folded_petals and skin == "ninja")
		assert(trail == "rainbow_marker" and Looks.item(trail).name == "Holo Rainbow")
		assert(migrated.paperMilli == 12345 and not p.looks.owned.smoke_bomb)
		assert(Schema.canonical(migrated) == Schema.canonical(assert(Schema.migrate(migrated, catalog))))
		assert(not assert(Schema.migrate(fresh(), catalog)).looks.owned.smoke_bomb)
	end)
	test("migration drops retired look ids and worn retired choices while retaining known ownership", function()
		for _, version in ipairs({ 12, Schema.VERSION }) do
			local p = fresh(); p.schemaVersion = version
			p.looks = { owned = { retired_skin = true, retired_trail = true, hazard_stripes = true, confetti = true } }
			if version == Schema.VERSION then p.looks.worn = { loadout1 = { skin = "retired_skin", trail = "retired_trail" } }
			else p.looks.skin, p.looks.trail = "retired_skin", "retired_trail" end
			local migrated = assert(Schema.migrate(p, catalog))
			assert(next(migrated.looks.owned) and migrated.looks.owned.retired_skin == nil and migrated.looks.owned.retired_trail == nil)
			assert(Looks.owns(migrated, "hazard_stripes") and Looks.owns(migrated, "confetti") and select(1, Looks.worn(migrated.looks, "loadout1")) == "" and select(2, Looks.worn(migrated.looks, "loadout1")) == "")
			assert(Schema.validate(migrated, catalog) and p.looks.owned.retired_skin == true)
		end
	end)
	test("a version 23 save moves its worn skin and trail onto all five loadouts; wearing nothing stays empty", function()
		local p = fresh(); p.schemaVersion = 23
		p.looks = { owned = { dragon = true, dragon_embers = true }, skin = "dragon", trail = "dragon_embers" }
		local migrated = assert(Schema.migrate(p, catalog))
		for i = 1, 5 do
			local skin, trail = Looks.worn(migrated.looks, "loadout" .. i)
			assert(skin == "dragon" and trail == "dragon_embers", i)
		end
		assert(migrated.looks.skin == nil and migrated.looks.trail == nil and Schema.validate(migrated, catalog))
		local q = fresh(); q.schemaVersion = 23; q.looks = { owned = { dragon = true }, skin = "", trail = "" }
		local empty = assert(Schema.migrate(q, catalog))
		assert(next(empty.looks.worn) == nil and Schema.validate(empty, catalog))
	end)
	test("economic copies merge looks and prestige retains owned and worn cosmetics", function()
		local p = assert(Schema.copy(assert(Looks.grant(fresh(), "dragon", "prestige-grant")).profile))
		p = assert(Schema.copy(assert(Looks.wear(p, {"loadout1"}, "dragon", "dragon_embers", "prestige-wear")).profile))
		p.xpMilli = xpAtCap()
		local saved = Schema.canonical(p.looks)
		local view = Schema.economicView(p)
		assert(view.looks ~= p.looks and table.isfrozen(view.looks.owned))
		local prestiged = assert(Economy.prestige(p, catalog, "prestige"))
		assert(prestiged.profile.prestige == 1 and Schema.canonical(prestiged.profile.looks) == saved)
		Schema.mergeEconomic(p, view); assert(Schema.canonical(p.looks) == saved and p.looks ~= view.looks)
		assert(Schema.validate(prestiged.profile, catalog))
	end)
	test("bots make one roll: a skin and a trail, a skin only, a trail only or neither, at the config's chances", function()
		local odds = Looks.config().bot_looks
		for _, tier in Looks.config().bot_tiers do assert(tier ~= "secret", "a Secret skin is never a bot's (Alan 2026-12-11)") end
		assert(odds.both == 35 and odds.skin == 35 and odds.trail == 15 and odds.neither == 15)
		local seen = { both = 0, skin = 0, trail = 0, neither = 0 }
		for skill, tier in pairs({ rookie = "common", regular = "rare", experienced = "legendary", ace = "mythical", unknown = "common" }) do
			for roll = 1, 100 do
				for _, last in ipairs({ false, true }) do
					local first = true
					local skin, trail = Looks.botLooks(skill, function(n)
						if first then first = false; assert(n == 100); return roll end
						return last and n or 1
					end)
					assert(skin == nil or Looks.item(skin).tier == tier)
					if skin and trail and Looks.item(skin).matchingTrail then assert(trail == Looks.item(skin).matchingTrail) end
					assert(trail == nil or (Looks.item(trail).kind == "trail" and (Looks.item(trail).sold or Looks.item(skin).trail == trail)))
					local result = skin and (trail and "both" or "skin") or (trail and "trail" or "neither")
					seen[result] += 1
				end
			end
		end
		for result, chance in pairs(odds) do assert(seen[result] == chance * 10, result .. ": " .. seen[result]) end
		assert(not pcall(Looks.botLooks, "rookie", function() return 0 end) and not pcall(Looks.botLooks, "rookie", function() return 101 end))
	end)
	test("every skin and sold trail has an on-sale priced product granting a frozen lookUnlock", function()
		local commerce = assert(Commerce.catalog(CommerceConfig)); local count = 0
		local prices = {}
		for _, list in { Looks.config().skins, Looks.config().trails } do
			for _, entry in list do
				local item = Looks.item(entry.id)
				if (item.kind == "skin" and item.tier ~= "secret") or item.sold then prices[item.id] = item.robux end
			end
		end
		for _, product in ipairs(CommerceConfig.products) do
			if product.benefit == "look_unlock" then
				count += 1
				assert(prices[product.look_id] and product.key == "look_" .. product.look_id and product.kind == "developer_product")
				assert(product.enabled == true and product.roblox_product_id ~= JSON.Null and product.approved_robux_price == prices[product.look_id])
				local offer = assert(commerce.byKey[product.key]); local op = Commerce.operation(offer)
				local fields = 0; for _ in pairs(op) do fields += 1 end
				assert(offer.lookID == product.look_id and offer.approvedPrice == prices[product.look_id] and offer.productID == product.roblox_product_id)
				assert(op.kind == "lookUnlock" and op.lookID == product.look_id and fields == 2 and table.isfrozen(op))
			end
		end
		for id in pairs(prices) do assert(commerce.byKey["look_" .. id]) end
		local priced = 0; for _ in pairs(prices) do priced += 1 end
		assert(count == priced and commerce.byKey.look_shark_jet and commerce.byKey.look_dragon and not commerce.byKey.look_dragon_embers)
		local owned = assert(Looks.grant(fresh(), "water_spray", "preview-grant")).profile
		local practice = table.clone(CommerceConfig); practice.mode = "mock" -- (the preview describes the practice shop; the real one is live)
		local dto = Commerce.preview(assert(Commerce.catalog(practice)), owned.boosts, owned)
		for _, offer in ipairs(dto.offers) do
			if offer.benefit == "look_unlock" then
				assert(offer.available == (offer.lookID ~= "water_spray") and offer.owned == (offer.lookID == "water_spray") and not offer.ownedPermanent)
				if offer.owned then assert(offer.reason == "owned") end
			end
		end
	end)
	test("a Secret skin has no price, is in no chest, on no bot and in no shop: the game grants it", function()
		local item = assert(Looks.item("noob_blade"))
		assert(item.tier == "secret" and item.kind == "skin" and item.paper == nil and item.robux == nil and #item.line > 0)
		assert(Looks.config().tiers.secret == nil)
		for _, chest in Looks.config().chests do
			for _, prize in Looks.chestItems(chest.id) do assert(prize.tier ~= "secret") end
		end
		for _, tier in pairs(Looks.config().bot_tiers) do assert(tier ~= "secret") end
		assert(Commerce.catalog(CommerceConfig).byKey.look_noob_blade == nil)
		local raw = configCopy(CommerceConfig) -- a product for it is refused, whatever its price
		for _, product in ipairs(raw.products) do
			if product.key == "look_confetti" then product.look_id = "noob_blade"; product.key = "look_noob_blade"; break end
		end
		assert(Commerce.catalog(raw) == nil)
		local p = fresh(500)
		local value, err = Looks.wear(Schema.freeze(p), {"loadout1"}, "noob_blade", "", "wear-unowned"); rejected(value, err, "not_owned")
		local granted = assert(Looks.grant(Schema.freeze(p), "noob_blade", "beta-capsule")).profile
		assert(granted.looks.owned.noob_blade and granted.paperMilli == 500)
		-- its trail comes with it, as a Mythical's does: a Secret too, never sold or granted alone
		local trail = assert(Looks.item(item.trail))
		assert(trail.kind == "trail" and trail.tier == "secret" and not trail.sold and trail.paper == nil and trail.robux == nil and #trail.line > 0)
		assert(granted.looks.owned[trail.id] and not p.looks.owned[trail.id])
		value, err = Looks.grant(Schema.freeze(p), trail.id, "trail-alone"); rejected(value, err, "not_sold")
		assert(select(2, Looks.worn(assert(Looks.wear(granted, {"loadout1"}, nil, trail.id, "wear-secret-trail")).profile.looks, "loadout1")) == trail.id)
		assert(select(1, Looks.worn(assert(Looks.wear(granted, {"loadout1"}, "noob_blade", nil, "wear-secret")).profile.looks, "loadout1")) == "noob_blade")
	end)
	test("look offer validation rejects malformed identities fields prices and unmapped enabled sales", function()
		for _, change in ipairs({ function(p) p.look_id = "missing" end, function(p) p.look_id = "folded_petals"; p.key = "look_folded_petals" end,
			function(p) p.key = "look_wrong" end, function(p) p.kind = "pass" end, function(p) p.look_id = nil end,
			function(p) p.amount = 1 end, function(p) p.catalog_id = "dragon" end, function(p) p.extra = true end,
			function(p) p.approved_robux_price = -1 end, function(p) p.approved_robux_price = 1.5 end,
			function(p) p.enabled = true; p.roblox_product_id = JSON.Null end }) do
			local raw = configCopy(CommerceConfig)
			for _, product in ipairs(raw.products) do if product.key == "look_confetti" then change(product); break end end
			assert(Commerce.catalog(raw) == nil)
		end
	end)
	test("server receipts grant matching trails once preserve unrelated data and prestige keeps them", function()
		local service, profile = fixture(); local paper = profile.Data.paperMilli
		local op = assert(service:prepare("user", { kind = "receipt", receiptId = "looks/dragon", grant = { kind = "lookUnlock", lookID = "dragon" } }))
		local granted = service:apply("user", op)
		assert(granted.status == "ok" and granted.value.type == "LookGranted" and not granted.value.alreadyOwned, granted.code)
		assert(Looks.owns(profile.Data, "dragon") and Looks.owns(profile.Data, "dragon_embers") and profile.Data.paperMilli == paper)
		assert(profile.Data.extensions.keep == string.rep("x", 600) and profile.Data.receiptIds[Profile.receiptKey("looks/dragon")])
		local after = Schema.canonical(profile.Data)
		assert(service:apply("user", op).status == "ok" and Schema.canonical(profile.Data) == after)
		local duplicate = service:apply("user", assert(service:prepare("user", { kind="receipt",receiptId="looks/dragon",grant={kind="lookUnlock",lookID="dragon"} })))
		assert(duplicate.status == "ok" and duplicate.value.type == "ReceiptAlreadyGranted" and profile.Data.paperMilli == paper)
		local already = service:apply("user", assert(service:prepare("user", { kind="receipt",receiptId="looks/dragon-again",grant={kind="lookUnlock",lookID="dragon"} })))
		assert(already.status == "ok" and already.value.alreadyOwned)
		profile.Data.looks = assert(Schema.copy(assert(Looks.wear(Schema.economicView(profile.Data), {"loadout1"}, "dragon", "dragon_embers", "server-wear")).profile.looks))
		profile.Data.xpMilli = xpAtCap(); local worn = Schema.canonical(profile.Data.looks)
		local prestige = service:apply("user", assert(service:prepare("user", { kind="prestige" })))
		assert(prestige.status == "ok" and Schema.canonical(profile.Data.looks) == worn and profile.Data.extensions.keep == string.rep("x", 600), prestige.code)
		assert(profile:Save() and Schema.validate(profile.LastSavedData, catalog))
	end)
	test("invalid cosmetic receipt grants leave ownership balances and receipt records unchanged", function()
		for _, example in ipairs({ { {kind="lookUnlock",lookID="missing"}, "unknown_look" },
			{ {kind="lookUnlock",lookID="dragon_embers"}, "not_sold" }, { {kind="lookUnlock"}, "invalid_receipt_grant" },
			{ {kind="lookUnlock",lookID="dragon",wholePaper=1}, "invalid_receipt_grant" } }) do
			local service, profile = fixture(); local before = Schema.canonical(profile.Data)
			local applied = service:apply("user", assert(service:prepare("user", {kind="receipt",receiptId="bad-look",grant=example[1]})))
			assert(applied.status == "error" and applied.code == example[2], applied.code)
			assert(Schema.canonical(profile.Data) == before)
		end
		local service, profile = fixture(); local before = Schema.canonical(profile.Data)
		local applied = service:apply("user", assert(service:prepare("user", {kind="lookUnlock",lookID="dragon"})))
		assert(applied.status == "error" and applied.code == "studio_only" and Schema.canonical(profile.Data) == before) -- only the practice shop grants directly
	end)
	return result
end
return Spec
