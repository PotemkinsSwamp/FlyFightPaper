-- The weekly deals (Alan 2026-12-19, docs/decisions/2026-12-19-roblox-shop-follows-the-steam-look.md): eight skins and
-- trails a week at a quarter off, mostly the ones fewest players own, plus the one that sells best. Pure rules: the
-- server asks them once a week and saves the answer (server/WeeklyDeals), so every server shows the same eight.
local Looks = require(script.Parent.LooksRules)
local Deals = {}
local DAY = 86400

-- The week's eight, dearest first (the shop shows them in this order; Featured takes the first three).
Deals.SLOTS = table.freeze({ "skin_mythical", "skin_legendary", "skin_legendary", "trail_legendary", "skin_rare", "trail_rare", "skin_common", "trail_common" })
Deals.REST = 3 -- weeks a look stays out after its week, so it spends most of its time at its usual price

-- Weeks turn on Monday at 12:00 UTC, when it is Monday everywhere (1970 began on a Thursday), as on Steam.
local WEEK, MONDAY = 7 * DAY, 4.5 * DAY
function Deals.week(unix) return (unix - MONDAY) // WEEK end
function Deals.ends(week) return (week + 1) * WEEK + MONDAY end

-- "skin_legendary" for a look sold on its own; nil for one that can't be a deal (Secret, a Mythical's trail, not out yet).
function Deals.slot(id)
	local item = Looks.item(id)
	if not item or not item.robux or item.tier == "secret" or item.pendingSkin or (item.kind == "trail" and not item.sold) then return nil end
	return item.kind .. "_" .. item.tier
end
-- The Roblox product a deal on this look is bought with: one for each kind and rarity, used again every week.
function Deals.key(id)
	local slot = Deals.slot(id)
	return slot and "deal_" .. slot or nil
end

-- owners, sales: look id -> how many (missing = 0). recent: look id -> true for the looks of the last REST weeks.
-- Ties (a new game: nobody owns anything yet) are drawn by the week, the same on every server.
function Deals.pick(week, owners, sales, recent)
	local pools, chosen = {}, {}
	local ids = {}
	for _, list in { Looks.config().skins, Looks.config().trails } do
		for _, look in list do if Deals.slot(look.id) then table.insert(ids, look.id) end end
	end
	table.sort(ids)
	local rng, best = Random.new(week), nil
	for i, id in ids do
		local slot = Deals.slot(id)
		local entry = { id = id, rest = recent[id] and 1 or 0, owners = owners[id] or 0, sales = sales[id] or 0, draw = rng:NextInteger(1, 1000000) * 1000 + i }
		pools[slot] = pools[slot] or {}
		table.insert(pools[slot], entry)
		if entry.rest == 0 and entry.sales > 0 and (not best or entry.sales > best.sales or (entry.sales == best.sales and entry.draw < best.draw)) then best = entry end
	end
	for _, pool in pools do
		table.sort(pool, function(a, b)
			if a.rest ~= b.rest then return a.rest < b.rest end
			if a.owners ~= b.owners then return a.owners < b.owners end
			return a.draw < b.draw
		end)
	end
	local bestSlot = best and Deals.slot(best.id)
	for i, slot in Deals.SLOTS do
		if slot == bestSlot then
			chosen[i], bestSlot = best.id, nil
			table.remove(pools[slot], table.find(pools[slot], best))
		else
			chosen[i] = table.remove(pools[slot], 1).id
		end
	end
	return chosen
end

return table.freeze(Deals)
