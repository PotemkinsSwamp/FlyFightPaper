local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Form = require(Root.Shared.PilotForm)
local Rating = require(Root.Shared.PilotRating)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
-- A five minute match; a minute's numbers.
local function match(takedowns, damage, share, crashes)
	return Form.row({ seconds = 300, takedowns = takedowns * 5, damage = damage * 5, shots = 1000, hits = share * 1000, crashes = crashes * 5 })
end
local function rookie() return match(.2, 30, .02, 2) end
local function ace() return match(2.4, 360, .2, 0) end
local function many(n, make)
	local list = {}
	for _ = 1, n do list = Form.add(list, make()) end
	return list
end

function Spec.run()
	local output, test = Suite.new()
	test("a match is kept as whole numbers, a missing one as 0, and no silly ones", function()
		local row = Form.row({ seconds = 100.6, damage = -5, shots = 1e12 })
		assert(row.seconds == 101 and row.damage == 0 and row.takedowns == 0 and row.shots == Form.NUMBERS.tops.shots)
		assert(Form.valid({ row }))
	end)
	test("the newest match goes first, ten are kept and the old list is left alone", function()
		local ten = many(10, rookie)
		local new = Form.add(ten, ace())
		assert(#new == 10 and new[1].takedowns == 12 and #ten == 10 and ten[1].takedowns == 1)
		assert(#Form.add(nil, ace()) == 1)
	end)
	test("a match under a minute flown is not added", function()
		assert(#Form.add({}, Form.row({ seconds = 59 })) == 0 and #Form.add({}, Form.row({ seconds = 60 })) == 1)
	end)
	test("the save check takes nil and good rows and nothing else", function()
		assert(Form.valid(nil) and Form.valid({}) and Form.valid(many(10, ace)))
		local function broken(field, value)
			local row = rookie();row[field] = value;return Form.valid({ row })
		end
		assert(not broken("hits", -1) and not broken("hits", 1.5) and not broken("hits", "1") and not broken("hits", nil))
		assert(not broken("hits", 0 / 0) and not broken("hits", math.huge) and not broken("name", 1))
		assert(not Form.valid(5) and not Form.valid({ 5 }) and not Form.valid({ best = rookie() }))
		local eleven = many(10, ace);table.insert(eleven, ace());assert(not Form.valid(eleven))
	end)
	test("poor flying is a rookie and the best is an ace, whatever the rating says", function()
		assert(Form.level(many(3, rookie), 1600) == 1 and Form.level(many(3, ace), 1000) == 4)
	end)
	test("the anchors give their levels", function()
		assert(math.abs(Form.level(many(3, function() return match(.81, 120, .06, 1) end), 1000) - 2) < .01)
		local veteran = Form.level(many(3, function() return match(1.7, 255, .1, .5) end), 1000)
		assert(veteran > 3 and veteran < 3.5)
	end)
	test("the newest match counts most", function()
		local rising = Form.add(Form.add(Form.add({}, rookie()), rookie()), ace())
		local falling = Form.add(Form.add(Form.add({}, ace()), ace()), rookie())
		local early = Form.add(Form.add(Form.add({}, ace()), rookie()), rookie())
		assert(Form.level(rising, 1000) > Form.level(early, 1000))
		assert(Form.level(falling, 1000) < Form.level(Form.add(Form.add(Form.add({}, rookie()), ace()), ace()), 1000))
	end)
	test("with fewer than three matches the rating still has a say", function()
		assert(Form.level(nil, 1200) == Rating.level(1200) and Form.level({}, 1600) == 4)
		assert(math.abs(Form.level(many(1, ace), 1000) - 2) < .01)
		assert(math.abs(Form.level(many(2, ace), 1000) - 3) < .01)
		assert(Form.level(many(3, ace), 1000) == 4)
	end)
	test("once ten matches have moved the rating it decides alone: it follows the fights themselves", function()
		assert(Form.level(many(10, ace), 1200, 10) == 2 and Form.level(many(10, ace), 1200, 0) == 4 and Form.level(many(10, ace), 1800, 30) == 5)
	end)
	test("a crash a minute or more over the list is crashy", function()
		local function crashes(n) return Form.row({ seconds = 300, crashes = n }) end
		assert(Form.crashy({ crashes(5) }) and not Form.crashy({ crashes(4) }))
		assert(Form.crashy({ crashes(10), crashes(0) }) and not Form.crashy(nil) and not Form.crashy({}))
	end)
	test("odd or missing data in a saved list is repaired or dropped", function()
		local list = { { seconds = 300, takedowns = 5 }, 7, { seconds = "x" }, { seconds = 90, hits = -4, extra = 1 } }
		local good = Form.clean(list)
		assert(#good == 2 and Form.valid(good) and good[1].hits == 0 and good[2].hits == 0)
		assert(#Form.clean(5) == 0 and #Form.clean(nil) == 0 and #Form.add("junk", ace()) == 1)
		assert(Form.level({ 5 }, 1000) == Form.level(nil, 1000) and not Form.crashy({ 5 }))
	end)
	test("a flight record is read as a row, its crashes being the walls it hit", function()
		local row = Form.row(Form.read({ damage = 9, kills = 2, deaths = 3, collisionDeaths = 1, shots = 20, hits = 4 }))
		assert(row.damage == 9 and row.takedowns == 2 and row.downs == 3 and row.crashes == 1 and row.shots == 20 and row.hits == 4 and row.seconds == 0)
	end)
	return output
end

return Spec
