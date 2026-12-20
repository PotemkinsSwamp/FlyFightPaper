local Root = game.ReplicatedStorage.FlyFightPaper
local Rules = require(Root.Shared.DealRules)
local Looks = require(Root.Shared.LooksRules)
local Commerce = require(Root.Generated.Commerce)
local Weekly = require(game.ServerScriptService.FlyFightPaper.WeeklyDeals)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}

local function memory()
	local store = { rows = {} }
	function store:GetAsync(key) if self.down then error("store down") end; return self.rows[key] end
	function store:UpdateAsync(key, change)
		if self.down then error("store down") end
		local new = change(self.rows[key])
		if new ~= nil then self.rows[key] = new end
	end
	return store
end
local MONDAY = os.time({ year = 2026, month = 12, day = 21, hour = 12 }) -- (a Monday, 12:00 UTC)

function Spec.run()
	local result, test = Suite.new()
	test("weeks turn on Monday at noon UTC", function()
		local week = Rules.week(MONDAY)
		assert(Rules.week(MONDAY - 1) == week - 1 and Rules.week(MONDAY + 7 * 86400 - 1) == week and Rules.ends(week) == MONDAY + 7 * 86400)
	end)
	test("a year of weeks: eight real looks for sale, in their places, none back within four weeks", function()
		local sold = {}
		for _, p in Commerce.products do if p.benefit == "look_unlock" then sold[p.look_id] = true end end
		local last = {}
		for week = 3000, 3052 do
			local recent = {}
			for id, at in last do if week - at <= Rules.REST then recent[id] = true end end
			local ids = Rules.pick(week, {}, {}, recent)
			assert(#ids == 8)
			for i, id in ids do
				assert(sold[id] and Rules.slot(id) == Rules.SLOTS[i], id)
				assert(not last[id] or week - last[id] > Rules.REST, id .. " came back early")
				last[id] = week
			end
		end
	end)
	test("the looks fewest players own come first, and the best seller takes its place", function()
		local owners, rare, legendary = {}, nil, nil
		for _, skin in Looks.config().skins do
			owners[skin.id] = 50
			if skin.tier == "rare" then rare = skin.id elseif skin.tier == "legendary" then legendary = skin.id end
		end
		owners[rare] = 2
		assert(table.find(Rules.pick(10, owners, {}, {}), rare))
		owners[legendary] = 5000
		local ids = Rules.pick(10, owners, { [legendary] = 9, [rare] = 3 }, {})
		assert(table.find(ids, legendary) and table.find(ids, rare) and #ids == 8)
		assert(not table.find(Rules.pick(10, owners, { [legendary] = 9 }, { [legendary] = true }), legendary)) -- resting
	end)
	test("every deal has its product, cheaper than the look and in Roblox's books once", function()
		local deals = {}
		for _, p in Commerce.products do if p.benefit == "look_deal" then deals[p.key] = p.approved_robux_price end end
		for _, list in { Looks.config().skins, Looks.config().trails } do
			for _, look in list do
				local key = Rules.key(look.id)
				if key then
					local off = 1 - deals[key] / Looks.item(look.id).robux
					assert(off >= 0.2 and off < 0.28, look.id)
				end
			end
		end
	end)
	test("every server shows the eight the first one saved, and they change with the week", function()
		local store, at = memory(), MONDAY
		local function clock() return at end
		local a, b = Weekly.new(store, clock), Weekly.new(store, clock)
		store.rows["c6:0"] = { totals = {} }
		local first = a:load(Rules.week(at))
		store.rows["c6:0"] = { totals = { [first.ids[1]] = 900 } } -- (counted later: the week's eight stay)
		assert(table.concat(b:load(Rules.week(at)).ids) == table.concat(first.ids) and b:has(first.ids[8]))
		at += 7 * 86400
		assert(not b:current() and not b:has(first.ids[1]))
		local second = b:load(Rules.week(at))
		for _, id in second.ids do assert(not table.find(first.ids, id)) end
	end)
	test("the picked look is remembered across servers, and a lost pick falls to this week's own", function()
		local store = memory()
		local deals = Weekly.new(store, function() return MONDAY end)
		local ids = deals:load(Rules.week(MONDAY)).ids
		local key = "deal_skin_legendary"
		assert(deals:remember(7, key, ids[3]))
		local later = Weekly.new(store, function() return MONDAY end)
		assert(later:picked(7, key, {}) == ids[3])
		assert(later:picked(8, key, {}) == nil) -- nothing known yet: the receipt waits
		later:load(Rules.week(MONDAY))
		assert(later:picked(8, key, { looks = { owned = { [ids[2]] = true } } }) == ids[3])
		store.down = true
		assert(not deals:remember(7, key, ids[2]) and deals:picked(7, key, {}) == ids[3])
	end)
	return result
end

return Spec
