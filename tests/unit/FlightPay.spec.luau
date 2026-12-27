-- Small pay for simple flying (FlightPay): the amounts Alan agreed to on 2026-12-26, their limits and the fade.
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
function Spec.run()
	local result, test = Suite.new()
	local Shared = game.ReplicatedStorage.FlyFightPaper.Shared
	local Pay = require(Shared.FlightPay)
	local function sum(pay, what, amount, times)
		local paper = 0
		for _ = 1, times do paper += Pay.earn(pay, what, amount) end
		return paper
	end
	test("a first match pays for everything, up to each thing's limit", function()
		local pay = Pay.new(0)
		assert(sum(pay, "air", 0.1, 600) == 12) -- a minute, in tenths
		assert(sum(pay, "hit", 7, 10) == 7)
		assert(sum(pay, "lift", 1, 5) == 9)
		assert(sum(pay, "land", 1, 5) == 10)
		assert(sum(pay, "bolt", 1, 9) == 10)
		assert(sum(pay, "down", 1, 9) == 15)
	end)
	test("an experienced pilot is paid for time and Lift only, and finishing pays that much less", function()
		local pay = Pay.new(10)
		assert(sum(pay, "air", 0.1, 600) == 6 and sum(pay, "lift", 1, 5) == 9)
		for _, what in { "hit", "land", "bolt", "down" } do assert(sum(pay, what, 10, 5) == 0, what) end
		assert(Pay.completion(1) == 45 and Pay.completion(0) == 30)
	end)
	test("it fades from match 4 to match 10, never up, and never pays part of a Paper", function()
		assert(Pay.share(2) == 1 and Pay.share(3) == 0.85 and Pay.share(9) == 0.1 and Pay.share(10) == 0)
		local last = math.huge
		for matches = 0, 12 do
			local pay = Pay.new(matches)
			local paper = sum(pay, "air", 0.1, 1800) + sum(pay, "hit", 12, 20) + sum(pay, "land", 1, 2) + sum(pay, "down", 1, 3)
			assert(paper <= last and paper % 1 == 0, matches)
			last = paper
		end
	end)
	return result
end
return Spec
