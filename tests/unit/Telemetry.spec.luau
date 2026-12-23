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
	test("a shop visit is one funnel run: opened, looked, pressed Buy, bought; nothing outside a visit", function()
		table.clear(Telemetry.recent)
		local me = {} -- a stand-in player
		local function steps()
			local list = {}
			for _, r in Telemetry.recent do if r[1] == "Shop" then table.insert(list, r[2]) end end
			return table.concat(list, ",")
		end
		Telemetry.shopStep(me, 3) -- a fold cam Buy, no visit
		assert(steps() == "", "no visit, no funnel")
		Telemetry.report(me, "screen", "shop")
		Telemetry.report(me, "screen", "customize") -- the same visit
		Telemetry.report(me, "look", "wings_3", 12.7)
		Telemetry.shopStep(me, 3)
		Telemetry.shopStep(me, 3) -- a second press counts once
		Telemetry.saved(me, { kind = "equipmentPurchase", catalogID = "wings_3" }, { paperMilli = 5000000, xpMilli = 0 }, { paperMilli = 3400000, xpMilli = 0 })
		assert(steps() == "1,2,3,4", steps())
		local looked
		for _, r in Telemetry.recent do if r[1] == "ItemLooked" then looked = r end end
		assert(looked and looked[2] == 12 and looked[3] == "Item - wings_3", "item looked")
		Telemetry.report(me, "screen", "home") -- the visit ends, with the screens' seconds
		Telemetry.report(me, "screen", "shop") -- a new visit starts at 1
		assert(steps() == "1,2,3,4,1", steps())
		local screens = 0
		for _, r in Telemetry.recent do if r[1] == "ScreenSeconds" then screens += 1 end end
		assert(screens == 3, "seconds for shop, customize and home")
	end)
	test("client reports are checked: unknown screens and items dropped, at most 40 a minute", function()
		table.clear(Telemetry.recent)
		local me = {}
		Telemetry.report(me, "screen", "not a screen")
		Telemetry.report(me, "look", "made_up_item", 5)
		Telemetry.report(me, "look", "wings_3", 0 / 0)
		Telemetry.report(me, "spend", "wings_3", 5)
		assert(#Telemetry.recent == 0, "nothing kept")
		for _ = 1, 60 do Telemetry.report(me, "look", "wings_3", 1) end
		local looks = 0
		for _, r in Telemetry.recent do if r[1] == "ItemLooked" then looks += 1 end end
		assert(looks <= 40, looks .. " looks")
	end)
	test("a Range flight records each part not owned once; Paper short records how short", function()
		table.clear(Telemetry.recent)
		Telemetry.tried({}, { body = "body_standard", wings = "wings_3", weapon_mounts = { "pellet", "pellet", false } },
			function(id) return id == "body_standard" end)
		local tried = {}
		for _, r in Telemetry.recent do if r[1] == "ItemTried" then table.insert(tried, r[3]) end end
		table.sort(tried)
		assert(table.concat(tried, ";") == "Item - pellet | How - range;Item - wings_3 | How - range", table.concat(tried, ";"))
		table.clear(Telemetry.recent)
		Telemetry.paperShort({}, "chest sticker", 37.4)
		local r = Telemetry.recent[1]
		assert(r[1] == "PaperShort" and r[2] == 37 and r[3] == "Item - chest sticker | 32-63", r[3])
	end)
	test("a match end adds shots and hits (weapons only), deaths by how, seconds per state, the build and the result", function()
		table.clear(Telemetry.recent)
		Telemetry.match(nil, { mode = "FFA", folds = 1, assists = 0, damage = 10, zone_points = 0, targets = 0, wins = 0, seconds = 250, byGear = {} }, 2, 5,
			{ stats = { shots = { pellet = 40, body_standard = 40 }, hits = { pellet = 9 }, deaths = { ram = 2 }, states = { FLYING = 200.4 } },
			loadout = { body = "body_slim", wings = "wings_2", tail = "tail_1" }, count = 12, humans = 3 })
		local got = {}
		for _, r in Telemetry.recent do got[r[1] .. " " .. r[3]] = r[2] end
		assert(got["WeaponShots Weapon - pellet | Mode - FFA"] == 40 and got["WeaponShots Weapon - body_standard | Mode - FFA"] == nil, "shots")
		assert(got["WeaponHits Weapon - pellet | Mode - FFA"] == 9, "hits")
		assert(got["Deaths Cause - ram | Mode - FFA"] == 2 and got["StateSeconds State - FLYING | Mode - FFA"] == 200, "deaths, states")
		assert(got["BuildFlown Body - body_slim | Wings - wings_2 | Tail - tail_1"] == 1, "build")
		assert(got["MatchEnd Mode - FFA | Top half | Humans 2-3"] == 4, "result")
	end)
	test("join times by device, once each; leaving says what the player was doing", function()
		table.clear(Telemetry.recent)
		local me = {}
		Telemetry.join(me, { times = "game in 0.5, loading screen 2.4, menus 3.1, play screens 3.6, done 8.7", device = "phone touch 750x381" })
		Telemetry.join(me, { times = "menus 9.9, play screens 9.9", device = "phone" }) -- the second report repeats nothing
		Telemetry.join({}, { times = "menus 1", device = "toaster" })
		local lines = {}
		for _, r in Telemetry.recent do table.insert(lines, r[2] .. " " .. r[3]) end
		assert(table.concat(lines, ";") == "3.1 Step - Menu | Device - phone;3.6 Step - Play-ready | Device - phone;1 Step - Menu | Device - other", table.concat(lines, ";"))
		table.clear(Telemetry.recent)
		Telemetry.left({}, nil)
		Telemetry.report(me, "screen", "game")
		Telemetry.left(me, "DESTROYED")
		assert(Telemetry.recent[1][3] == "Doing - joining" and Telemetry.recent[2][3] == "Doing - destroyed", Telemetry.recent[2][3])
	end)
	test("town zones by the game's named areas; the Ceiling is a ball; elsewhere open air", function()
		assert(Telemetry.zone(Vector3.new(-50, 20, -100)) == "Centre towers", "centre")
		assert(Telemetry.zone(Vector3.new(-50, 400, -100)) ~= "Centre towers", "above the centre's top")
		assert(Telemetry.zone(Vector3.new(425, 470, 0)) == "Ceiling", "ceiling")
		assert(Telemetry.zone(Vector3.new(5000, 20, 5000)) == "Open air", "far away")
	end)
	test("rewards from save results: gift day, map box, chest and what came out, missions, tally marks, streak saves", function()
		table.clear(Telemetry.recent)
		local same = { paperMilli = 0, xpMilli = 0 }
		Telemetry.saved(nil, { kind = "dailyGift", choice = "save" }, same, same, { type = "DailyGiftArrived", day = 6 })
		Telemetry.saved(nil, { kind = "dailyGift", played = true }, same, same, { type = "DailyGiftWaiting", day = 6 })
		Telemetry.saved(nil, { kind = "dailyGift", claim = true }, same, same, { type = "DailyGiftClaimed", day = 4 })
		Telemetry.saved(nil, { kind = "playtimeBox" }, same, same, { type = "PlaytimeBoxTaken", box = 3 })
		Telemetry.saved(nil, { kind = "openChest" }, same, same, { type = "ChestOpened", chest = "sticker", skin = "skin_x", refund = 40 })
		Telemetry.saved(nil, { kind = "missionClaim", list = "daily", index = 1 }, same, same, { type = "MissionClaimed" })
		Telemetry.saved(nil, { kind = "tally" }, same, same, { type = "TallyMarked", marks = 5 })
		Telemetry.saved(nil, { kind = "inviteJoin" }, same, same, { type = "Whatever" })
		local lines = {}
		for _, r in Telemetry.recent do table.insert(lines, r[1] .. " " .. r[2] .. " " .. r[3]) end
		assert(table.concat(lines, ";") == "GiftArrived 1 Day - 6;GiftStreak 1 Choice - save;GiftClaimed 4 Day 4;MapBox 1 Box 3;"
			.. "ChestOpened 1 Chest - sticker | Got - skin_x | Duplicate;MissionClaimed 1 List - daily;TallyMarks 5 4-7;"
			.. "Friends 1 Step - joined by invite", table.concat(lines, ";"))
	end)
	test("a paid daily Paper claim keeps its daily gift economy source", function()
		table.clear(Telemetry.recent)
		Telemetry.saved(nil, {kind="dailyGift",claim=true}, {paperMilli=0}, {paperMilli=100000}, {type="DailyGiftClaimed",day=1})
		local paper=Telemetry.recent[2]
		assert(#Telemetry.recent==2 and paper[1]=="Paper" and paper[2]==100 and paper[4]=="daily gift")
	end)
	test("client views, the fold cam's offers and invites are checked", function()
		table.clear(Telemetry.recent)
		local me = {}
		Telemetry.report(me, "view", "report card", 11.6)
		Telemetry.report(me, "view", "secret screen", 3)
		Telemetry.report(me, "offer", "fold weapon", "seen")
		Telemetry.report(me, "offer", "fold card", "seen") -- (the old desk card's name: gone)
		Telemetry.report(me, "offer", "fold weapon", "find in hangar") -- (a look card's button, not the weapon's)
		Telemetry.report(me, "offer", "fold trail", "buy now")
		Telemetry.report(me, "offer", "fold skin", "tapped") -- (the weapon's step, not a look card's)
		Telemetry.report(me, "offer", "fold hat", "seen")
		Telemetry.report(me, "offer", "desk rewards", "tapped")
		Telemetry.report(me, "offer", "desk invite", "invited")
		Telemetry.report(me, "offer", "shop stall", "tapped")
		Telemetry.report(me, "offer", "escape shop", "tapped")
		Telemetry.report(me, "offer", "mechanic", "seen") -- (the mechanic is a toy in the hangar: only its taps count)
		Telemetry.report(me, "offer", "claim all", "tapped")
		Telemetry.report(me, "offer", "claim all", "bought") -- (not one of its steps)
		Telemetry.report(me, "invite")
		local lines = {}
		for _, r in Telemetry.recent do table.insert(lines, r[1] .. " " .. r[2] .. " " .. r[3]) end
		assert(table.concat(lines, ";") == "ScreenSeconds 11 Screen - report card;FoldWeapon 1 Step - seen;FoldLook 1 Step - buy now | Kind - trail;"
			.. "Desk 1 What - desk rewards | Step - tapped;Desk 1 What - desk invite | Step - invited;Desk 1 What - shop stall | Step - tapped;Desk 1 What - escape shop | Step - tapped;Missions 1 What - claim all | Step - tapped;Friends 1 Step - invite prompt", table.concat(lines, ";"))
	end)
	test("a first match's stamp: FirstMatch when it is made, CameBack on a later day only, with the same three labels", function()
		table.clear(Telemetry.recent)
		local first = { day = 100, folds = 2, deaths = 9, device = "phone", lessons = false }
		Telemetry.saved(nil, { kind = "statistics" }, { paperMilli = 0, xpMilli = 0 }, { paperMilli = 0, xpMilli = 0, firstMatch = first })
		Telemetry.saved(nil, { kind = "statistics" }, { paperMilli = 0, xpMilli = 0, firstMatch = first }, { paperMilli = 0, xpMilli = 0, firstMatch = first })
		Telemetry.cameBack(nil, first, 100)
		Telemetry.cameBack(nil, first, 103)
		local lines = {}
		for _, r in Telemetry.recent do table.insert(lines, r[1] .. " " .. r[2] .. " " .. r[3]) end
		assert(table.concat(lines, ";") == "FirstMatch 1 Folds 2-3 | Folded 8+ | Device - phone - no lessons;CameBack 3 Folds 2-3 | Folded 8+ | Device - phone - no lessons", table.concat(lines, ";"))
	end)
	test("the first part bought says how many matches it took; free parts and later buys don't count", function()
		table.clear(Telemetry.recent)
		local starter = { body_standard = true, wings_0 = true }
		local function buy(before, after, op) Telemetry.saved(nil, op, { paperMilli = 0, xpMilli = 0, ownership = before, statistics = { matches = 6 } }, { paperMilli = 0, xpMilli = 0, ownership = after, statistics = { matches = 6 } }) end
		buy(starter, { body_standard = true, wings_0 = true, pellet = true }, { kind = "equipmentPurchase", catalogID = "pellet" }) -- free
		buy(starter, { body_standard = true, wings_0 = true, wings_3 = true }, { kind = "equipmentPurchase", catalogID = "wings_3" })
		buy({ wings_3 = true }, { wings_3 = true, nose_1 = true }, { kind = "receipt", grant = { catalogID = "nose_1" } })
		assert(#Telemetry.recent == 1 and Telemetry.recent[1][1] == "FirstPart" and Telemetry.recent[1][2] == 6
			and Telemetry.recent[1][3] == "Item - wings_3 | Matches 4-7 | With - Paper", Telemetry.recent[1][3])
	end)
	test("a lesson left by the menu, a skip or leaving the game says where; a finished one says nothing; dead taps by screen", function()
		table.clear(Telemetry.recent)
		local me = {}
		Telemetry.report(me, "lesson", "flight", 3); Telemetry.report(me, "lessonQuit", "menu")
		Telemetry.report(me, "lessonQuit", "menu") -- no lesson on: nothing
		Telemetry.report(me, "lesson", "combat", 7); Telemetry.report(me, "lesson", nil); Telemetry.report(me, "lessonQuit", "skipped")
		Telemetry.report(me, "lesson", "made_up", 2); Telemetry.report(me, "lesson", "combat", 2.5); Telemetry.report(me, "lessonQuit", "menu")
		Telemetry.report(me, "lesson", "hangar", 2); Telemetry.left(me, nil)
		local you = {}
		Telemetry.report(you, "deadtap", "shop"); Telemetry.report(you, "deadtap", "nowhere")
		local lines = {}
		for _, r in Telemetry.recent do if r[1] ~= "LeftGame" then table.insert(lines, r[1] .. " " .. r[2] .. " " .. r[3]) end end
		assert(table.concat(lines, ";") == "LessonLeft 3 Lesson - flight | Step 3 | How - menu;LessonLeft 2 Lesson - hangar | Step 2 | How - left game;DeadTaps 1 Screen - shop", table.concat(lines, ";"))
	end)
	return output
end
return Spec
