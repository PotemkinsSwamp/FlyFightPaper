local Root = game.ReplicatedStorage.FlyFightPaper
local Playtime = require(Root.Shared.PlaytimeRules)
local Economy = require(Root.Generated.Economy)
local Config = Economy.playtime
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}

function Spec.run()
	local result, test = Suite.new()
	local B, CAP = Config.box_seconds, Playtime.CAP
	test("a box is earned every box_seconds up to the cap", function()
		assert(Playtime.BOX_COUNT == 16 and CAP == 16 * B)
		for seconds, boxes in pairs({[0] = 0, [B - 1] = 0, [B] = 1, [CAP] = 16, [CAP * 10] = 16}) do
			assert(Playtime.earned(seconds) == boxes)
		end
	end)
	test("adding time preserves claimed boxes, reports new boxes and carries one map past the treasure", function()
		local state = table.freeze({day = 12, seconds = CAP - 50, taken = 1})
		local added, earned = Playtime.add(state, 100)
		assert(added.day == 12 and added.seconds == CAP + 50 and added.taken == 1)
		assert(#earned == 1 and earned[1] == 16 and state.seconds == CAP - 50)
		local carried, noBoxes = Playtime.add({day = 12, seconds = Playtime.CARRY - 1, taken = 0}, 10)
		assert(carried.seconds == Playtime.CARRY and Playtime.CARRY == 2 * CAP and #noBoxes == 0)
	end)
	test("one update reports every crossed box threshold in order", function()
		-- Raise the usual limit only for this case, so one add crosses three boxes.
		local limit = Config.max_add_seconds
		Config.max_add_seconds = 3 * B
		local ok, err = pcall(function()
			local added, earned = Playtime.add({day = 12, seconds = B - 1, taken = 0}, 3 * B)
			assert(added.seconds == 4 * B - 1 and #earned == 3)
			assert(earned[1] == 1 and earned[2] == 2 and earned[3] == 3)
		end)
		Config.max_add_seconds = limit
		assert(ok, err)
	end)
	test("only bounded whole seconds can be added", function()
		local state = Playtime.fresh(12)
		for _, seconds in ipairs({0, -1, Config.max_add_seconds + 1, 1.5, "10", false, 0/0, math.huge}) do
			local added, why = Playtime.add(state, seconds)
			assert(added == nil and why == "invalid_seconds")
		end
		local added, why = Playtime.add(state, nil)
		assert(added == nil and why == "invalid_seconds" and state.seconds == 0)
	end)
	test("the same day keeps its chart, a newer day starts fresh, and an older day is stale", function()
		local state = table.freeze({day = 12, seconds = B, taken = 1})
		assert(Playtime.forDay(state, 12) == state)
		local nextDay = Playtime.forDay(state, 13)
		assert(nextDay.day == 13 and nextDay.seconds == 0 and nextDay.taken == 0)
		local older, why = Playtime.forDay(state, 11)
		assert(older == nil and why == "stale_day")
	end)
	test("only earned, valid boxes can be taken and each box has its own bit", function()
		local state = table.freeze({day = 12, seconds = 2 * B, taken = 0})
		assert(Playtime.canTake(state, 2) and not Playtime.isTaken(state, 2))
		local taken = assert(Playtime.take(state, 2))
		assert(taken.taken == 2 and taken.day == 12 and taken.seconds == 2 * B and state.taken == 0)
		assert(Playtime.isTaken(taken, 2) and not Playtime.isTaken(taken, 1))
		for box, expected in pairs({[2] = "taken", [3] = "not_earned", [0] = "invalid_box", [17] = "invalid_box", [1.5] = "invalid_box"}) do
			local canTake, why = Playtime.canTake(taken, box)
			assert(canTake == false and why == expected)
			local claimed, takeError = Playtime.take(taken, box)
			assert(claimed == nil and takeError == expected)
		end
		local waiting, why = Playtime.take({day = 12, seconds = CAP, taken = 0}, 16)
		assert(waiting == nil and why == "stops_waiting")
	end)
	test("the treasure starts the next map, carrying the time played past it", function()
		local next = assert(Playtime.take({day = 12, seconds = CAP + 70, taken = 32767}, 16))
		assert(next.day == 13 and next.seconds == 70 and next.taken == 0)
	end)
	test("a join after more than away_seconds starts a new map unless the treasure waits", function()
		local away = Economy.away_seconds
		assert(away == 900)
		local partway = {day = 12, seconds = 5 * B, taken = 0}
		assert(Playtime.startsOver(partway, away + 1) and not Playtime.startsOver(partway, away))
		assert(not Playtime.startsOver({day = 12, seconds = CAP, taken = 0}, away + 1))
		assert(Playtime.startsOver(Playtime.fresh(-1), math.huge))
	end)
	test("ready counts unclaimed boxes and nextBox points to the next threshold", function()
		local fresh = Playtime.fresh(12)
		local box, seconds = Playtime.nextBox(fresh)
		assert(Playtime.ready(fresh) == 0 and box == 1 and seconds == B)
		local state = {day = 12, seconds = 2 * B + 1, taken = 2}
		box, seconds = Playtime.nextBox(state)
		assert(Playtime.ready(state) == 1 and box == 3 and seconds == B - 1)
		local full = {day = 12, seconds = CAP, taken = 65534}
		assert(Playtime.ready(full) == 1 and Playtime.nextBox(full) == nil)
	end)
	test("the chart uses the configured prizes and counts only active match time", function()
		assert(B == 240 and CAP == 3840) -- 16 stops every 4 minutes, the treasure at 64 (Alan 2026-12-01)
		assert(Playtime.prize(1).paper == 25 and Playtime.prize(2).xp_seconds == 300 and Playtime.prize(4).paper == 100)
		assert(Playtime.prize(8).paper_seconds == 300 and Playtime.prize(12).paper == 150 and Playtime.prize(15).paper == 50)
		assert(Playtime.prize(16).chest == true and Playtime.prize(17) == nil)
		assert(Playtime.counts(true, 0) and Playtime.counts(true, 119.999))
		assert(not Playtime.counts(true, 120) and not Playtime.counts(true, 121))
		assert(not Playtime.counts(false, 0) and not Playtime.counts(1, 0))
	end)
	test("the wheel uses half-open ranges and rejects rolls outside zero to one", function()
		assert(Playtime.wheelIndex(0) == 1 and Playtime.wheelIndex(0.9999) == 6)
		for index, edge in ipairs({0.45, 0.80, 0.875, 0.975, 0.995}) do
			assert(Playtime.wheelIndex(edge - 1e-9) == index)
			assert(Playtime.wheelIndex(edge) == index + 1)
		end
		for _, invalid in ipairs({1, -0.1, 0/0, "0.3", false, math.huge}) do
			assert(Playtime.wheelIndex(invalid) == nil)
		end
		assert(Playtime.wheelIndex(nil) == nil)
	end)
	test("the wheel shows six prizes in order and its odds add up to 100 percent", function()
		local wheel = Playtime.wheel()
		local sum = 0
		for index, percent in ipairs({45, 35, 7.5, 10, 2, 0.5}) do -- Golden Star 1 in 200, Blue Ribbon 2 in 100 (Alan)
			assert(wheel[index].weight == percent * 2 and math.abs(wheel[index].percent - percent) < 1e-9)
			sum += wheel[index].percent
		end
		assert(#wheel == 6 and math.abs(sum - 100) < 1e-9)
		assert(wheel[1].prize.paper == 2000 and wheel[2].prize.xp_seconds == 1800 and wheel[2].prize.paper_seconds == 1800)
		assert(wheel[3].prize.chest == "sticker" and wheel[4].prize.paper == 4000)
		assert(wheel[5].prize.chest == "blue_ribbon" and wheel[6].prize.chest == "golden_star")
	end)
	test("the chest pays the chosen sure prize or wheel slice", function()
		local paper, paperIndex = Playtime.chestPrize("paper")
		assert(paper.paper == 2000 and paperIndex == nil)
		local boosts, boostIndex = Playtime.chestPrize("boosts")
		assert(boosts.paper_seconds == 1800 and boosts.xp_seconds == 1800 and boostIndex == nil)
		local spin, index = Playtime.chestPrize("spin", 0.85)
		assert(spin.chest == "sticker" and index == 3)
		local invalid, why = Playtime.chestPrize("other")
		assert(invalid == nil and why == "invalid_choice")
		local noRoll, rollError = Playtime.chestPrize("spin", 1)
		assert(noRoll == nil and rollError == "invalid_roll")
	end)
	test("permanent passes convert only their own boosts to whole Paper", function()
		local paper = table.freeze({paper = 100})
		local paperCopy = Playtime.covered(paper, true, true)
		assert(paperCopy ~= paper and paperCopy.paper == 100)
		local prize = table.freeze({paper = 100, paper_seconds = 900, xp_seconds = 300})
		local rate = Config.boost_covered_paper_per_hour
		local paperWorth, xpWorth = math.floor(rate * 900 / 3600), math.floor(rate * 300 / 3600)
		local both = Playtime.covered(prize, true, true)
		assert(both.paper == 100 + paperWorth + xpWorth and both.paper_seconds == nil and both.xp_seconds == nil)
		local paperPass = Playtime.covered(prize, true, false)
		assert(paperPass.paper == 100 + paperWorth and paperPass.paper_seconds == nil and paperPass.xp_seconds == 300)
		local xpPass = Playtime.covered(prize, false, true)
		assert(xpPass.paper == 100 + xpWorth and xpPass.paper_seconds == 900 and xpPass.xp_seconds == nil)
		assert(prize.paper == 100 and prize.paper_seconds == 900 and prize.xp_seconds == 300)
	end)
	return result
end

return Spec
