local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Rules = require(Root.Shared.GoldRushRules)
local Catalog = require(Root.Shared.Catalog)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
local BELL = Rules.NUMBERS.bell_seconds
-- speed, health from the plan's table
local TABLE = {
	{ 102, 120 }, { 132, 84 }, { 46, 250 }, { 120, 52 }, { 150, 77 }, { 53, 214 }, { 129, 45 }, { 102, 112 },
	{ 70, 176 }, { 108, 130 }, { 75, 163 }, { 143, 47 }, { 53, 190 }, { 119, 136 }, { 87, 219 },
}
function Spec.run()
	local output, test = Suite.new()
	local function game(...)
		return Rules.new({ now = 0, ids = { ... } })
	end
	-- `id` takes down `victim` until it is on `step`.
	local function climb(g, id, victim, step)
		while g:points()[id] < step do g:down(victim, id, 1) end
	end
	test("gold rush: all fifteen planes are real loadouts with the table's speed and health", function()
		local catalog = Catalog.new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
		local all = {}
		for _, parts in catalog.structuresBySlot do
			for _, part in parts do all[part.id] = true end
		end
		for _, list in { catalog.weapons, catalog.utilities } do
			for _, item in list do all[item.id] = true end
		end
		assert(#Rules.PLANES == #TABLE)
		for i, loadout in Rules.PLANES do
			local ok, why = catalog:validateLoadout(loadout, all, 1000)
			assert(ok, i .. ": " .. tostring(why)) -- (the weight rule is part of this)
			local stats = catalog:deriveStats(loadout)
			assert(math.abs(stats.speed - TABLE[i][1]) <= 2 and math.abs(stats.health - TABLE[i][2]) <= 2,
				i .. ": " .. stats.speed .. " speed, " .. stats.health .. " health")
		end
	end)
	test("gold rush: every takedown moves the killer one plane on, two with one shot move two", function()
		local g = game("a", "b", "c")
		g:down("b", "a", 1);g:down("c", "a", 1)
		assert(g:points().a == 3 and g:points().b == 1)
		local events = g:take()
		assert(#events == 2 and events[1].kind == "fold" and events[1].id == "a" and events[1].step == 2 and events[2].step == 3)
		assert(#g:take() == 0 and g:plane("a").body == Rules.PLANES[3].body)
	end)
	test("gold rush: being rammed goes back one plane and never below the first; other ways keep the plane", function()
		local g = game("a", "b")
		climb(g, "a", "b", 4)
		g:down("a", "b", 2);g:down("a", nil, 2)
		assert(g:points().a == 4 and g:points().b == 2)
		g:down("a", "b", 3, nil, true);g:tick(3)
		assert(g:points().a == 3 and g:points().b == 3)
		local h = game("a", "b")
		h:down("b", "a", 1, nil, true);h:tick(1)
		assert(h:points().b == 1 and h:points().a == 2)
	end)
	test("gold rush: whoever rams and goes down too keeps the plane they had, whichever is told first", function()
		for _, order in { { "a", "b" }, { "b", "a" } } do
			local g = game("a", "b", "c")
			climb(g, "a", "c", 5)
			g:down(order[1], order[2], 2, nil, true);g:down(order[2], order[1], 2, nil, true);g:tick(2)
			assert(g:points().a == 5 and g:points().b == 1)
			g:down("b", "a", 3, nil, true);g:down("a", nil, 3.1);g:tick(3.1) -- (the rammer's own fall came without a name)
			assert(g:points().a == 5)
		end
	end)
	test("gold rush: the golden plane wins only by ramming", function()
		local g = game("a", "b")
		climb(g, "a", "b", 15)
		assert(g:golden("a") and not g:golden("b"))
		g:down("b", "a", 2);g:tick(2)
		assert(g:points().a == 15 and g:result() == nil)
		g:down("b", "a", 3, nil, true);assert(g:result() == nil);g:tick(3)
		assert(g:result().winner == "a" and g:result().reason == "ram")
		g:down("a", "b", 4);assert(g:points().b == 1)
	end)
	test("gold rush: two golden planes head-on, the first to turn gold wins", function()
		local g = game("a", "b", "c")
		climb(g, "b", "c", 15);climb(g, "a", "c", 15)
		g:down("b", "a", 2, nil, true);g:down("a", "b", 2, nil, true);g:tick(2)
		assert(g:result().winner == "b" and g:standing()[1] == "b" and g:points().a == 15)
	end)
	test("gold rush: a golden plane that is rammed goes back and is gold no more", function()
		local g = game("a", "b", "c")
		climb(g, "a", "c", 15)
		g:down("a", "b", 2, nil, true);g:tick(2)
		assert(g:points().a == 14 and g:points().b == 2 and not g:golden("a") and g:result() == nil)
	end)
	test("gold rush: at the bell everybody turns gold and keeps the score; only a ram ends it", function()
		local g = game("a", "b")
		climb(g, "a", "b", 5)
		g:tick(BELL - 1);assert(not g:golden("b") and #g:take() == 4)
		g:tick(BELL)
		assert(g:golden("a") and g:golden("b") and g:points().a == 5 and g:plane("b").body == Rules.PLANES[15].body)
		assert(g:take()[1].kind == "bell")
		g:down("a", "b", BELL + 1);g:down("a", nil, BELL + 1);g:tick(BELL + 100)
		assert(g:points().b == 1 and g:result() == nil and #g:take() == 0)
	end)
	test("gold rush: the ram after the bell is worth three planes, then the furthest wins", function()
		local g = game("a", "b", "c")
		climb(g, "a", "c", 9);climb(g, "b", "c", 5)
		g:tick(BELL);g:down("c", "b", BELL + 1, nil, true);g:tick(BELL + 1)
		assert(g:points().b == 8 and g:result().winner == "a" and g:result().reason == "bell")
	end)
	test("gold rush: level after the ram, the one who rammed wins", function()
		local g = game("a", "b", "c")
		climb(g, "a", "c", 8);climb(g, "b", "c", 5)
		g:down("c", "b", BELL + 1, nil, true);g:tick(BELL + 1)
		assert(g:points().b == 8 and g:result().winner == "b" and g:standing()[1] == "b")
	end)
	test("gold rush: head-on after the bell both get the three; a later ram counts for nothing", function()
		local g = game("a", "b", "c")
		climb(g, "a", "c", 6);climb(g, "b", "c", 7)
		g:down("a", "b", BELL + 1, nil, true);g:down("b", "a", BELL + 1, nil, true);g:down("a", "c", BELL + 1.05, nil, true)
		g:tick(BELL + 1.1)
		assert(g:points().a == 8 and g:points().b == 9 and g:points().c == 1 and g:result().winner == "b")
	end)
	test("gold rush: standing goes by plane, then by who got there first", function()
		local g = game("a", "b", "c")
		g:down("a", "c", 1);g:down("a", "b", 2)
		local order = g:standing()
		assert(order[1] == "c" and order[2] == "b" and order[3] == "a")
	end)
	test("gold rush: joining late starts with whoever is furthest back", function()
		local g = game("a", "b")
		climb(g, "a", "b", 6);climb(g, "b", "a", 3)
		g:enter("c", nil, 5)
		assert(g:points().c == 3 and g:standing()[3] == "c")
		g:enter("a", nil, 6);assert(g:points().a == 6)
	end)
	test("gold rush: somebody who left can't be taken down or win, and nothing errors", function()
		local g = game("a", "b")
		climb(g, "a", "b", 15)
		g:down("b", "a", 2, nil, true);g:leave("a");g:tick(2)
		assert(g:result() == nil and g:points().a == nil and g:plane("a") == nil and not g:golden("a"))
		g:down("b", "a", 3);g:down("zz", "b", 3);g:leave("zz")
		assert(g:points().b == 1)
	end)
	test("gold rush: the snapshot has the top score, who is gold and the time to the bell", function()
		local g = game("a", "b")
		climb(g, "b", "a", 15)
		local shot = g:snapshot(100)
		assert(shot.leader == "b" and shot.score == 15 and #shot.gold == 1 and shot.gold[1] == "b" and shot.bell_seconds == BELL - 100)
		assert(g:snapshot(BELL + 5).bell_seconds == 0)
	end)
	test("gold rush: a ram told late, after the two have crossed, still knows whose nose hit", function()
		local x, z = Vector3.xAxis, Vector3.zAxis
		-- looks, the way to the second plane, the second's speed seen from the first; who hit
		for i, row in {
			{ x, -x, x * 20, x * -200, true, true }, -- head-on, as they touch
			{ x, -x, x * -15, x * -200, true, true }, -- the same, 15 studs past each other
			{ x, x, x * 20, x * -50, true, false }, -- from behind
			{ x, x, x * -8, x * -50, true, false }, -- from behind, already flown through
			{ x, z, x * 15, (z - x) * 100, true, false }, -- into the other's side
		} do
			local mine, theirs = Rules.noses(row[1], row[2], row[3], row[4])
			assert(mine == row[5] and theirs == row[6], "row " .. i)
		end
	end)
	return output
end
return Spec
