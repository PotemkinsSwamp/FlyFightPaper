-- The daily gift's 28 days and missed days (docs/plan/DAILY-GIFT-PLAN.md) and tally marks
-- (docs/plan/TALLY-MARKS-PLAN.md), Alan 2026-12-01.
local Root = game.ReplicatedStorage.FlyFightPaper
local Rules = require(Root.Shared.CommerceRules)
local EconomyRules = require(Root.Shared.EconomyRules)
local Gift = require(Root.Generated.Economy).daily_gift
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
local TODAY = 20000

local function gift(next, lastDay, playedDay, freeSaveDay)
	return table.freeze({ next = next, lastDay = lastDay, playedDay = playedDay or -1, freeSaveDay = freeSaveDay or 0 })
end

function Spec.run()
	local result, test = Suite.new()
	test("the 28 days climb: every kind of gift pays more each week, chests on days 7, 14, 21 and 28", function()
		assert(#Gift.rewards == 28)
		local paper, lastPaper, lastXP, lastBoost = 0, 0, 0, 0
		for day, reward in ipairs(Gift.rewards) do
			if reward.paper then assert(reward.paper > lastPaper); lastPaper = reward.paper; paper += reward.paper end
			if reward.xp_seconds then assert(reward.xp_seconds > lastXP); lastXP = reward.xp_seconds end
			if reward.paper_seconds then assert(reward.paper_seconds > lastBoost); lastBoost = reward.paper_seconds end
			assert((reward.chest ~= nil) == (day % 7 == 0))
		end
		assert(paper == 4600 and Gift.rewards[1].paper == 100 and Gift.rewards[27].paper_seconds == 3600)
		for week, chest in ipairs({ "paper", "sticker", "blue_ribbon", "golden_star" }) do assert(Gift.rewards[week * 7].chest == chest) end
	end)
	test("the come-back note: only after today's arrival, next UTC day, its real gift in words", function()
		local left = TODAY * 86400 + 18 * 3600 -- 18:00 UTC
		assert(Rules.comebackNote(gift(2, TODAY - 1), left) == nil) -- no arrival today: nothing promised
		local note = Rules.comebackNote(gift(2, TODAY), left)
		assert(note.day == 2 and note.prize == "125 Paper" and note.due == left + 23 * 3600 and note.expires == (TODAY + 2) * 86400)
		local early = Rules.comebackNote(gift(2, TODAY), TODAY * 86400 + 600) -- left just after midnight
		assert(early.due == (TODAY + 1) * 86400 + 60) -- never on the same UTC day
		assert(Rules.comebackNote(gift(7, TODAY), left).prize == "a Paper chest")
		assert(Rules.comebackNote(gift(21, TODAY), left).prize == "a Blue Ribbon chest")
		assert(Rules.comebackNote(gift(3, TODAY), left).prize == "15 minutes of 2x XP")
		assert(Rules.comebackNote(gift(6, TODAY), left).prize == "15 minutes of 2x Paper")
		local looped = Rules.comebackNote(gift(29, TODAY), left) -- after day 28 the row goes round from day 15
		assert(looped.day == Gift.loop_from_day and looped.prize == Rules.giftWords(Gift.rewards[Gift.loop_from_day]))
	end)
	test("a day is the player's own calendar day, and moving to it never costs a streak", function()
		local HOUR, east, tokyo = 3600, -5 * 3600, 9 * 3600
		local function at(day, hour, offset) return day * 86400 + hour * HOUR - offset end
		local function visit(state, now, offset) return Rules.giftAfter(state, Rules.giftToday(state, now, offset), true, 0) end
		-- 3 p.m., back at 8 p.m. the next day: a day later, nothing missed. 1 a.m. after 11 p.m. is the next day too.
		local state = visit(gift(5, TODAY - 1), at(TODAY, 15, east), east)
		state = visit(state, at(TODAY + 1, 20, east), east)
		assert(state.next == 7 and state.lastDay == TODAY + 1)
		assert(visit(state, at(TODAY + 1, 23, east), east) == state and visit(state, at(TODAY + 2, 1, east), east).next == 8)
		assert(Rules.giftMissedOnVisit(state, Rules.giftToday(state, at(TODAY + 3, 9, east), east)) == 0) -- one day missed is forgiven
		assert(Rules.giftMissedOnVisit(state, Rules.giftToday(state, at(TODAY + 4, 0, east), east)) == 1) -- the second is not
		-- Saved by UTC the evening before (already tomorrow there): never a miss, never "older than the save".
		local evening = gift(5, TODAY + 1, TODAY + 1)
		assert(Rules.giftToday(evening, at(TODAY + 1, 15, east), east) == TODAY + 1)
		assert(visit(evening, at(TODAY + 2, 15, east), east).next == 6)
		-- Saved by UTC in a Tokyo morning (still yesterday there): the next morning is no miss.
		local morning = visit(gift(5, TODAY), at(TODAY + 2, 8, tokyo), tokyo)
		assert(morning.next == 6 and morning.lastDay == TODAY + 2)
		-- No clock told: UTC, as before.
		assert(Rules.giftToday(gift(2, TODAY - 1), TODAY * 86400 + 5) == TODAY)
		-- The come-back note waits for their midnight.
		local note = Rules.comebackNote(gift(2, TODAY), at(TODAY, 0.5, east), east)
		assert(note.due == at(TODAY + 1, 0, east) + 60 and note.expires == at(TODAY + 2, 0, east))
	end)
	test("arriving records one unpaid row a day", function()
		local fresh = gift(1, -1)
		assert(Rules.giftWaiting(fresh) == 0 and Rules.giftAfter(fresh, TODAY, false, 0) == fresh)
		local arrived, reward = Rules.giftAfter(fresh, TODAY, true, 0)
		assert(reward == nil and arrived.next == 2 and arrived.lastDay == TODAY and arrived.playedDay == TODAY)
		assert(Rules.giftWaiting(arrived) == 1 and arrived.waiting[1] == 1)
		assert(Rules.dailyGiftDay(arrived, TODAY) == 1 and Rules.dailyGiftDay(arrived, TODAY + 1) == 2)
		assert(Rules.giftAfter(arrived, TODAY, true, 0) == arrived)
		local tomorrow = Rules.giftAfter(arrived, TODAY + 1, true, 0)
		assert(tomorrow.next == 3 and table.concat(tomorrow.waiting, ",") == "1,2" and #arrived.waiting == 1)
	end)
	test("after day 28 the row goes round from day 15", function()
		local arrived = Rules.giftAfter(gift(28, TODAY - 1), TODAY, true, 0)
		assert(arrived.waiting[1] == 28 and arrived.next == 29 and Rules.dailyGiftDay(arrived, TODAY) == 28)
		assert(Rules.dailyGiftDay(arrived, TODAY + 1) == 15)
		local looped = Rules.giftAfter(arrived, TODAY + 1, true, 0)
		assert(looped.waiting[2] == 15 and looped.next == 16)
	end)
	test("a full waiting pile keeps every old row while arrivals still advance", function()
		local full = {next=3, lastDay=TODAY-1, playedDay=TODAY-1, freeSaveDay=0, waiting=table.create(400, 2)}
		full.waiting[1] = 1
		local arrived = Rules.giftAfter(full, TODAY, true, 0)
		assert(arrived.next == 4 and arrived.lastDay == TODAY and Rules.giftWaiting(arrived) == 400)
		assert(table.concat(arrived.waiting,",") == table.concat(full.waiting,","))
		assert(Rules.comebackNote(arrived, TODAY*86400) == nil)
	end)
	test("an open question charges for actual absences, including the first gap and later skipped visits", function()
		for _, misses in {1, 2, Gift.max_saved_days} do
			local state = gift(10, TODAY - misses - 2, TODAY - misses - 2) -- (and the forgiven day)
			for today = TODAY, TODAY + 3 do
				local paid, free = Rules.giftSaveCost(state, today)
				assert(paid + free == misses)
				state = Rules.giftAfter(state, today, true, 0)
				assert(state.lastDay == today - misses - 2 and state.playedDay == today and state.next == 10)
				assert(Rules.giftMissed(state, today) == misses and Rules.giftWaiting(state) == 0)
				assert(Rules.giftAfter(state, today, true, 0) == state)
			end
			local later = Rules.giftAfter(state, TODAY + 5, true, 0)
			if misses < Gift.max_saved_days then assert(Rules.giftMissed(later, TODAY + 5) == misses + 1)
			else assert(later.lastDay == TODAY + 5 and later.waiting[1] == 1) end
		end
	end)
	test("missed days wait on an answer: the free save covers one, the rest need Robux", function()
		local missedTwo = gift(10, TODAY - 4) -- (three days away: one forgiven)
		assert(Rules.giftMissed(missedTwo, TODAY) == 2)
		local waits, none = Rules.giftAfter(missedTwo, TODAY, true, 0)
		assert(none == nil and waits.playedDay == TODAY and waits.next == 10)
		local paid, free = Rules.giftSaveCost(missedTwo, TODAY)
		assert(paid == 1 and free == 1)
		local noFree = gift(10, TODAY - 4, -1, TODAY + 1)
		paid, free = Rules.giftSaveCost(noFree, TODAY)
		assert(paid == 2 and free == 0)
		assert(Rules.giftSaveCost(gift(10, TODAY - 10), TODAY) == nil) -- 8 missed after the forgiven one: too many to save
		assert(Rules.giftMissed(gift(1, TODAY - 5), TODAY) == 0) -- on day 1 there's nothing to lose
		assert(Rules.giftMissed(gift(10, -1), TODAY) == 0)
	end)
	test("one missed day costs nothing: the streak goes on, also over a question the old rule left open", function()
		for _, before in { gift(10, TODAY - 2, TODAY - 2), -- away one whole day
			gift(10, TODAY - 2, TODAY), -- the old rule's question from today, and from yesterday
			gift(10, TODAY - 3, TODAY - 1) } do
			assert(Rules.giftSaveCost(before, TODAY) == nil and Rules.giftMissedOnVisit(before, TODAY) == 0)
			local arrived = Rules.giftAfter(before, TODAY, true, 0)
			assert(arrived.next == 11 and arrived.waiting[1] == 10 and arrived.lastDay == TODAY and arrived.freeSaveDay == 0)
		end
		local state = gift(1, -1) -- every other day: one gift a visit, never back to the start
		for visit = 1, 10 do state = Rules.giftAfter(state, TODAY + 2 * visit, true, 0) end
		assert(state.next == 11 and Rules.giftWaiting(state) == 10)
	end)
	test("a saved day keeps the row and starts the free save's wait, shorter with prestige", function()
		local missedOne = gift(10, TODAY - 3, TODAY)
		local saved = Rules.giftSaved(missedOne, TODAY, 0)
		assert(saved.next == 10 and saved.lastDay == TODAY - 1 and saved.freeSaveDay == TODAY + 14)
		local arrived = Rules.giftAfter(saved, TODAY, true, 0)
		assert(arrived.waiting[1] == 10 and arrived.lastDay == TODAY)
		for prestige, wait in pairs({ [4] = 14, [5] = 10, [9] = 10, [10] = 7 }) do
			assert(Rules.giftSaved(missedOne, TODAY, prestige).freeSaveDay == TODAY + wait)
		end
		assert(Rules.giftSaved(gift(10, TODAY - 1), TODAY, 0) == nil) -- nothing missed
	end)
	test("a miss not saved moves the row back by the prestige ladder, never below day 1", function()
		for prestige, day in pairs({ [0] = 1, [1] = 1, [2] = 6, [3] = 13, [7] = 13 }) do
			local dropped = Rules.giftDropped(gift(20, TODAY - 3), TODAY, prestige)
			assert(dropped.next == day and dropped.lastDay == TODAY - 1)
		end
		assert(Rules.giftDropped(gift(29, TODAY - 3), TODAY, 3).next == 8) -- round again: day 15 back 7
		-- 8 missed can't be saved: arrival drops the row and queues that day's gift.
		local opened, reward = Rules.giftAfter(gift(20, TODAY - 10), TODAY, true, 3)
		assert(opened.next == 14 and opened.lastDay == TODAY and reward == nil and opened.waiting[1] == 13)
	end)
	test("tally marks add 1% of the match's Paper each, up to 20", function()
		assert(EconomyRules.tallyBonusPaper(400, 7) == 28 and EconomyRules.tallyBonusPaper(400, 25) == 80)
		assert(EconomyRules.tallyBonusPaper(400, 0) == 0 and EconomyRules.tallyBonusPaper(0, 5) == 0)
		assert(EconomyRules.tallyBonusPaper(0 / 0, 5) == 0 and EconomyRules.tallyBonusPaper(400, nil) == 0)
	end)
	test("a properly played match draws a mark, two in the top half of the scoreboard", function()
		assert(EconomyRules.tallyAdd(1, 12, true) == 2 and EconomyRules.tallyAdd(6, 12, true) == 2)
		assert(EconomyRules.tallyAdd(7, 12, true) == 1 and EconomyRules.tallyAdd(12, 12, true) == 1)
		assert(EconomyRules.tallyAdd(5, 11, true) == 2 and EconomyRules.tallyAdd(6, 11, true) == 1)
		assert(EconomyRules.tallyAdd(1, 12, false) == 0 and EconomyRules.tallyAdd(nil, 12, true) == 1)
	end)
	test("bots sit down with tally marks like players who have been on a while", function()
		assert(EconomyRules.botTallyStart(0, 0.9) == 0 and EconomyRules.botTallyStart(0.32, 0.9) == 0) -- a third have none
		assert(EconomyRules.botTallyStart(0.5, 0) == 1 and EconomyRules.botTallyStart(0.5, 0.999999) == 19) -- the rest 1 to 19
		assert(EconomyRules.botTallyStart(0.5, 0.5) == 5) -- half of them 5 or fewer
		assert(EconomyRules.botTallyStart(0.5, 0.86) == 15 and EconomyRules.botTallyStart(0.5, 0.85) == 14) -- 1 in 7 at 15 or more
	end)
	return result
end

return Spec
