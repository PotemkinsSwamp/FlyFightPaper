-- How the chalkboard leaderboard writes its numbers and places (Alan 2026-12-20,
-- docs/decisions/2026-12-20-chalkboard-leaderboard-and-live-balance.md). Pure rules, unit-tested
-- (tests/unit/TopPilots.spec.luau); the server (Leaderboards) counts places, the client (ChalkLeaderboard) draws them.
local TopPilots = {}
TopPilots.TOP = 5 -- rows in a column
TopPilots.DEEP = 1000 -- a place is exact while fewer than this many are ahead; then "1000+"

-- In full up to 99,999, then 120K, 1.2M, 3.4B: never more than six characters, and never more than the real number.
function TopPilots.short(n)
	n = math.max(0, math.floor(n or 0))
	if n < 100000 then return (tostring(n):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")) end
	for _, unit in { { 1e9, "B" }, { 1e6, "M" }, { 1e3, "K" } } do
		local v = n / unit[1]
		if v >= 1 then
			if v >= 10 then return math.floor(v) .. unit[2] end
			return (string.format("%.1f", math.floor(v * 10) / 10):gsub("%.0$", "")) .. unit[2]
		end
	end
end

-- `numbers`: the highest numbers, highest first (at most DEEP; the player's own may be among them). The place is one
-- more than how many are higher (equal numbers share a place); DEEP + 1 when all DEEP of them are higher.
function TopPilots.place(numbers, mine)
	local lo, hi = 0, #numbers -- how many are higher than mine: the first `lo` of the list
	while lo < hi do
		local mid = (lo + hi + 1) // 2
		if numbers[mid] > mine then lo = mid else hi = mid - 1 end
	end
	return lo + 1
end

function TopPilots.ordinal(place)
	if place > TopPilots.DEEP then return TopPilots.DEEP .. "+" end
	local last, tens = place % 10, place % 100
	local suffix = (tens >= 11 and tens <= 13) and "th" or ({ "st", "nd", "rd" })[last] or "th"
	return place .. suffix
end

return TopPilots
