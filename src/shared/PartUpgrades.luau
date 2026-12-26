-- Every plane part is free and starts Crumpled; tokens upgrade it to Mint (docs/plan/PART-UPGRADES-PLAN.md, Alan 2026-12-25).
-- Saved: upgrades[part id] = {Stronger, Steadier} (how many of each), tokensBought, unfolds. The free tokens are never saved:
-- they are your level. A part bought in the old shop (its id in `ownership`) keeps three upgrades of its own that cost none.
local Config = require(script.Parent.Parent.Generated.Economy).part_upgrades
local Upgrades = { PER_PART = Config.per_part, CONDITIONS = table.freeze({ "Crumpled", "Creased", "Crisp", "Mint" }) }
local STATS = { "health", "speed", "turn", "lift" }

-- The names of a part's choices: "Better" alone on a Classic part, which has no weakness.
function Upgrades.ways(part)
	return #part.upgrades == 1 and { "Better" } or { "Stronger", "Steadier" }
end
function Upgrades.count(upgrades, id)
	local ways = upgrades and upgrades[id]
	return ways and ways[1] + ways[2] or 0
end
function Upgrades.condition(upgrades, id)
	return Upgrades.CONDITIONS[Upgrades.count(upgrades, id) + 1]
end
-- A plane's four conditions as digits, body nose wings tail ("0312"): on the plane's model (Conditions) and in the match record.
function Upgrades.plane(loadout, upgrades)
	local digits = {}
	for i, slot in { "body", "nose", "wings", "tail" } do digits[i] = Upgrades.count(upgrades, loadout[slot]) end
	return table.concat(digits)
end
-- What a part's upgrades add: health, speed, turn, lift.
function Upgrades.bonus(part, upgrades)
	local ways, sum = upgrades and upgrades[part.id], { health = 0, speed = 0, turn = 0, lift = 0 }
	for way, gives in part.upgrades do
		for _, stat in STATS do sum[stat] += (gives[stat] or 0) * (ways and ways[way] or 0) end
	end
	return sum
end
-- What one more upgrade adds to this plane, counted as its stat rows are ("+3 Health, +2 Lift"); nil = nothing (its top speed is reached).
function Upgrades.gain(catalog, loadout, upgrades, id, way)
	local more = table.clone(upgrades)
	Upgrades.add(more, id, way)
	local now, new, by, words = catalog:deriveStats(loadout, upgrades), catalog:deriveStats(loadout, more), {}, {}
	for name, stat in { Health = "health", Speed = "speed", Climb = "pitch", Swerve = "yaw", Lift = "lift" } do
		local add = math.round(new[stat]) - math.round(now[stat])
		by[name] = add ~= 0 and add or nil
	end
	if by.Climb and by.Swerve then by.Turning, by.Climb, by.Swerve = math.min(by.Climb, by.Swerve), nil, nil end
	for _, name in { "Health", "Speed", "Turning", "Climb", "Swerve", "Lift" } do
		if by[name] then table.insert(words, string.format("%+d %s", by[name], name)) end
	end
	return #words > 0 and table.concat(words, ", ") or nil
end
-- The first slot of a plane whose part can still be upgraded (the token plate, the backpack's Use it).
function Upgrades.first(loadout, upgrades)
	for _, slot in { "body", "nose", "wings", "tail" } do
		if Upgrades.count(upgrades, loadout[slot]) < Upgrades.PER_PART then return slot end
	end
	return "body"
end
-- Bought in the old shop, with Paper or Robux (a Classic part is in every save's ownership: it was never bought).
function Upgrades.bought(ownership, part)
	return part.slot ~= nil and #part.upgrades == 2 and ownership[part.id] == true
end
function Upgrades.used(profile, catalog)
	local n = 0
	for id in profile.upgrades do
		if not Upgrades.bought(profile.ownership, catalog:get(id)) then n += Upgrades.count(profile.upgrades, id) end
	end
	return n
end
function Upgrades.tokens(profile, catalog, level)
	return level + profile.tokensBought - Upgrades.used(profile, catalog)
end
-- nil when this upgrade can be made now, else why not.
function Upgrades.refuses(profile, catalog, level, id, way)
	local part = catalog:get(id)
	if not part or not part.slot then return "unknown_part" end
	if (way ~= 1 and way ~= 2) or not part.upgrades[way] then return "invalid_upgrade" end
	if Upgrades.count(profile.upgrades, id) >= Upgrades.PER_PART then return "part_mint" end
	if not Upgrades.bought(profile.ownership, part) and Upgrades.tokens(profile, catalog, level) < 1 then return "no_token" end
	return nil
end
function Upgrades.add(upgrades, id, way)
	local ways = upgrades[id] or { 0, 0 }
	upgrades[id] = { ways[1] + (way == 1 and 1 or 0), ways[2] + (way == 2 and 1 or 0) }
end
-- A part bought in the old shop arrives Mint (two Stronger, one Steadier; an Unfold lets its owner choose again).
function Upgrades.arrive(upgrades, id)
	upgrades[id] = { 2, 1 }
end
-- Nothing used yet, but every part bought in the old shop is Mint: an old save brought forward, or after a prestige.
function Upgrades.fresh(ownership, catalog)
	local upgrades = {}
	for id in ownership do
		local part = catalog:get(id)
		if part and Upgrades.bought(ownership, part) then Upgrades.arrive(upgrades, id) end
	end
	return upgrades
end
-- The plane parts among a save's Robux buys that it still owns: a prestige never takes those (we said "yours forever").
-- receipts: receipt -> "product key,Robux paid,unix time". The starter pack held Swept Wings until 2026-12-25.
function Upgrades.forever(receipts, ownership, catalog)
	local ids = {}
	for _, record in receipts do
		local key = type(record) == "string" and record:match("^[%w_]+")
		local id = key == "starter_pack" and "wings_1" or key and key:match("^part_(.+)$")
		id = id and id:gsub("_skip_%d+$", "")
		local part = id and catalog:get(id)
		if part and Upgrades.bought(ownership, part) then ids[id] = true end
	end
	return ids
end
-- Could one more token be used on anything? (None is sold when every part it could go on would be Mint already.)
function Upgrades.room(profile, catalog, level)
	local room = -Upgrades.tokens(profile, catalog, level)
	for _, parts in catalog.structuresBySlot do
		for _, part in parts do
			if not Upgrades.bought(profile.ownership, part) then room += Upgrades.PER_PART - Upgrades.count(profile.upgrades, part.id) end
		end
	end
	return room > 0
end
-- The next Unfold's Paper price: the first is free, then it climbs.
function Upgrades.unfoldPaper(unfolds)
	return math.min(unfolds * Config.unfold_paper_step, Config.unfold_paper_max)
end
function Upgrades.valid(profile, catalog, level)
	for id, ways in profile.upgrades do
		local part = catalog:get(id)
		if not (part and part.slot and type(ways) == "table" and #ways == 2) then return false end
		for i, n in ways do
			if type(i) ~= "number" or type(n) ~= "number" or n % 1 ~= 0 or n < 0 or (n > 0 and not part.upgrades[i]) then return false end
		end
		local n = ways[1] + ways[2]
		if n < 1 or n > Upgrades.PER_PART then return false end
	end
	return Upgrades.tokens(profile, catalog, level) >= 0
end
return table.freeze(Upgrades)
