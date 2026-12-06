local Telemetry = require(game.ServerScriptService.FlyFightPaper.Telemetry)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
function Spec.run()
	local output, test = Suite.new()
	test("bands double: 0, 1, 2-3, 4-7 ... so the dashboard shows the spread", function()
		local want = { [0] = "0", [1] = "1", [2] = "2-3", [3] = "2-3", [4] = "4-7", [7] = "4-7", [8] = "8-15", [1000] = "512-1023" }
		for n, band in want do assert(Telemetry.band(n) == band, n .. " -> " .. Telemetry.band(n)) end
		assert(Telemetry.band(-3) == "0" and Telemetry.band(2.9) == "2-3")
	end)
	test("a save change records Paper in, XP in and each level reached with its matches", function()
		table.clear(Telemetry.recent)
		local before = { paperMilli = 100500, xpMilli = 0, statistics = { matches = 4 } }
		local after = { paperMilli = 430900, xpMilli = 2000000, statistics = { matches = 5 } }
		Telemetry.saved(nil, { kind = "finalBonus" }, before, after)
		local paper, xp, levels = nil, nil, 0
		for _, r in Telemetry.recent do
			if r[1] == "Paper" then paper = r elseif r[1] == "XP" then xp = r elseif r[1] == "LevelReached" then levels += 1 end
		end
		assert(paper and paper[2] == 330 and paper[3] == 430 and paper[4] == "match", "paper record")
		assert(xp and xp[2] == 2000, "xp record")
		assert(levels >= 1, "a level reached")
	end)
	test("spending is a negative change with where it went", function()
		table.clear(Telemetry.recent)
		Telemetry.saved(nil, { kind = "equipmentPurchase", catalogID = "wings_swift" }, { paperMilli = 5000000, xpMilli = 0 }, { paperMilli = 3400000, xpMilli = 0 })
		local r = Telemetry.recent[1]
		assert(r[1] == "Paper" and r[2] == -1600 and r[4] == "part" and r[5] == "wings_swift", "spend record")
		assert(#Telemetry.recent == 1, "no XP or level record without a change")
	end)
	test("a match sends the six givens with bands, and weapon records for weapons only", function()
		table.clear(Telemetry.recent)
		Telemetry.match(nil, { mode = "FFA", folds = 5, assists = 2, damage = 640, zone_points = 0, targets = 1,
			byGear = { pellet = { folds = 5, damage = 640, seconds = 300 }, wings_0 = { folds = 0, damage = 0, seconds = 300 } } }, 3, 12)
		local names, weapons = {}, {}
		for _, r in Telemetry.recent do
			names[r[1]] = r
			if r[1]:find("^Weapon") then weapons[r[3]:match("Weapon %- ([^ |]+)")] = true end
		end
		assert(names.MatchFolds[2] == 5 and names.MatchFolds[3] == "Mode - FFA | Level 8-15 | 4-7", names.MatchFolds[3])
		assert(names.MatchDamage[3]:find("512%-1023$") and names.MatchPlace[2] == 3, "damage band, place")
		assert(weapons.pellet and not weapons.wings_0, "weapons only")
	end)
	return output
end
return Spec
