local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Schedule = require(Root.Shared.ClassSchedule)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
local START = Schedule.NUMBERS.start
local function day(n) return START + n * 86400 end
local function all(but)
	local ready = {}
	for i = 1, 6 do ready[Schedule.ORDER[i]] = Schedule.ORDER[i] ~= but end
	return ready
end
function Spec.run()
	local output, test = Suite.new()
	test("schedule: nothing before Thursday January 7 at 4 pm in New York", function()
		assert(START == os.time({ year = 2027, month = 1, day = 7, hour = 21 }))
		assert(Schedule.today(START - 1, all()) == nil and Schedule.today(START, all()) == "GRAB")
		assert(next(Schedule.released(START - 1, all())) == nil and Schedule.nextAt(START - 1000000) == START)
	end)
	test("schedule: the seven days in order, round again every week, each begun at 4 pm", function()
		for n = 0, 13 do
			assert(Schedule.today(day(n), all()) == Schedule.ORDER[n % 7 + 1])
			assert(Schedule.today(day(n + 1) - 1, all()) == Schedule.ORDER[n % 7 + 1])
			assert(Schedule.nextAt(day(n)) == day(n + 1) and Schedule.nextAt(day(n + 1) - 1) == day(n + 1))
		end
	end)
	test("schedule: 4 pm stays 4 pm in New York through summer time", function()
		local before = os.time({ year = 2027, month = 3, day = 13, hour = 21 })
		local after = os.time({ year = 2027, month = 3, day = 14, hour = 20 })
		assert(Schedule.nextAt(before - 1) == before and Schedule.nextAt(before) == after and Schedule.nextAt(after - 1) == after)
		assert(Schedule.today(after - 1, all()) ~= Schedule.today(after, all()))
		local winter = os.time({ year = 2027, month = 11, day = 7, hour = 21 })
		assert(Schedule.nextAt(winter - 86400) == winter)
	end)
	test("schedule: a mode that isn't ready gives its day to the next one not yet played", function()
		assert(Schedule.today(day(1), all("INK")) == "HOMEWORK" and Schedule.today(day(2), all("INK")) == "HOMEWORK")
		assert(Schedule.today(day(1), { GRAB = true, BLIMP = true }) == "BLIMP")
	end)
	test("schedule: with none left unplayed the latest one plays again", function()
		assert(Schedule.today(day(5), all("BLIMP")) == "LAST")
		assert(Schedule.today(day(2), { GRAB = true, BLIMP = true }) == "BLIMP")
		assert(Schedule.today(day(4), { GRAB = true }) == "GRAB" and Schedule.today(day(4), {}) == nil)
	end)
	test("schedule: Players' pick needs three ready modes", function()
		assert(Schedule.today(day(6), { GRAB = true, INK = true, GOLD = true }) == "PICK")
		assert(Schedule.today(day(6), { GRAB = true, BLIMP = true }) == "BLIMP")
	end)
	test("schedule: only modes that have had their first day are released", function()
		local had = Schedule.released(day(1), all())
		assert(had.GRAB and had.INK and not had.HOMEWORK and not had.PICK)
		had = Schedule.released(day(6), all("INK"))
		assert(had.GRAB and had.HOMEWORK and had.BLIMP and not had.INK)
	end)
	test("schedule: the board shows today and six more, with tomorrow marked", function()
		local week = Schedule.week(day(6), all())
		assert(#week == 7 and week[1].mode == "PICK" and week[1].weekday == "Wednesday" and week[1].isToday and not week[1].isTomorrow)
		assert(week[2].mode == "GRAB" and week[2].weekday == "Thursday" and week[2].isTomorrow and not week[2].isToday)
		local early = Schedule.week(START - 1, all())
		assert(early[1].mode == "GRAB" and early[1].weekday == "Thursday" and early[1].isTomorrow and not early[1].isToday)
		assert(not Schedule.week(START - 2 * 86400, all())[1].isTomorrow)
	end)
	return output
end
return Spec
