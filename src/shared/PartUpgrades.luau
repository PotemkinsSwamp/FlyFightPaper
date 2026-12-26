-- Every plane part is free and starts Crumpled. Three small upgrades take it to its next condition, up to Mint; each costs Paper and
-- a condition opens at a level. A token fills the whole bar and skips both: five come with levels, the rest are Robux
-- (docs/plan/PART-UPGRADES-PLAN.md, Alan 2026-12-26).
-- Saved: upgrades[part id] = {Stronger, Steadier (small ones), Paper spent, tokens used}, tokensBought, unfolds. The free tokens are
-- never saved: they are your level. A part bought in the old shop (its id in `ownership`) keeps nine small upgrades that cost none.
local Config = require(script.Parent.Parent.Generated.Economy).part_upgrades
local TURN_SHOWN = require(script.Parent.Parent.Generated.Gameplay).flight.turn_rate_scale
local BAR = Config.per_condition
local Upgrades = { BAR = BAR, PER_PART = 3 * BAR, CONDITIONS = table.freeze({ "Crumpled", "Creased", "Crisp", "Mint" }),
	SLOTS = table.freeze({ body = true, nose = true, wings = true, tail = true }) }
local STATS = { "health", "speed", "turn", "lift" }

-- The names of a part's choices: "Better" alone on a Classic part, which has no weakness.
function Upgrades.ways(part)
	return #part.upgrades == 1 and { "Better" } or { "Stronger", "Steadier" }
end
function Upgrades.count(upgrades, id)
	local ways = upgrades and upgrades[id]
	return ways and ways[1] + ways[2] or 0
end
-- Which condition (0 Crumpled to 3 Mint), and how full the bar to the next one is.
function Upgrades.stage(upgrades, id)
	local n = Upgrades.count(upgrades, id)
	return n // BAR, n % BAR
end
function Upgrades.condition(upgrades, id)
	return Upgrades.CONDITIONS[Upgrades.stage(upgrades, id) + 1]
end
-- A plane's four conditions as digits, body nose wings tail ("0312"): on the plane's model (Conditions) and in the match record.
function Upgrades.plane(loadout, upgrades)
	local digits = {}
	for i, slot in { "body", "nose", "wings", "tail" } do digits[i] = Upgrades.stage(upgrades, loadout[slot]) end
	return table.concat(digits)
end
-- A bar of upgrades one way, dealt into its small ones a shown point at a time, so each shows something: +2 Health, +1 Speed and
-- +1 turning are +1 Health and Speed, +1 Health, +1 turning. Speed last: a plane at its top speed still gets the rest.
local dealt = setmetatable({}, { __mode = "k" })
local function pieces(gives)
	if dealt[gives] then return dealt[gives] end
	local list, at = {}, 0
	for i = 1, BAR do list[i] = {} end
	for _, stat in { "health", "lift", "turn", "speed" } do
		local points = math.round((gives[stat] or 0) * (stat == "turn" and TURN_SHOWN or 1))
		for _ = 1, points do
			local piece = list[at % BAR + 1]
			piece[stat] = (piece[stat] or 0) + gives[stat] / points
			at += 1
		end
	end
	dealt[gives] = list
	return list
end
-- What a part's upgrades add: health, speed, turn, lift.
function Upgrades.bonus(part, upgrades)
	local ways, sum = upgrades and upgrades[part.id], { health = 0, speed = 0, turn = 0, lift = 0 }
	for way, gives in part.upgrades do
		local n = ways and ways[way] or 0
		for _, stat in STATS do
			sum[stat] += (gives[stat] or 0) * (n // BAR)
			for i = 1, n % BAR do sum[stat] += pieces(gives)[i][stat] or 0 end
		end
	end
	return sum
end
-- What one more upgrade (how "paper"), or the rest of the bar (any other how), adds to this plane, counted as its stat rows are ("+3 Health, +2 Lift"); nil = nothing (its top speed is reached).
function Upgrades.gain(catalog, loadout, upgrades, id, way, how)
	local more = table.clone(upgrades)
	Upgrades.add(more, id, way, how)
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
-- The tokens used, and the Paper spent.
function Upgrades.used(profile, catalog)
	local tokens, paper = 0, 0
	for id, ways in profile.upgrades do
		if not Upgrades.bought(profile.ownership, catalog:get(id)) then
			paper += ways[3] or 0
			tokens += ways[4] or 0
		end
	end
	return tokens, paper
end
function Upgrades.earned(level)
	local n = 0
	for _, at in Config.token_levels do n += level >= at and 1 or 0 end
	return n
end
function Upgrades.tokens(profile, catalog, level)
	local used = Upgrades.used(profile, catalog)
	return Upgrades.earned(level) + profile.tokensBought - used
end
-- The next thing a level brings to upgrades: its words, its level, and the condition it opens (nil: a token). nil when none is left.
function Upgrades.nextAt(level)
	local words, best, opens
	for i, at in Config.levels do
		if at > level and at < (best or math.huge) then words, best, opens = Upgrades.CONDITIONS[i + 1] .. " upgrades", at, i end
	end
	for _, at in Config.token_levels do
		if at > level and at < (best or math.huge) then words, best, opens = "1 upgrade token", at, nil end
	end
	return words, best, opens
end
-- What one small upgrade of this part costs in Paper now.
function Upgrades.price(upgrades, id) return Config.paper[Upgrades.stage(upgrades, id) + 1] end
-- How this part's next upgrade is paid: "free" (bought in the old shop), "paper", else "token" or "robux" with why not Paper, and
-- whether Paper is all that is missing. paper: whole Paper.
function Upgrades.pay(profile, catalog, level, paper, id)
	if Upgrades.bought(profile.ownership, catalog:get(id)) then return "free" end
	local to = Upgrades.stage(profile.upgrades, id) + 1
	local locked, price = level < Config.levels[to], Upgrades.price(profile.upgrades, id)
	if not locked and paper >= price then return "paper" end
	local why = locked and string.format("%s opens at level %d.", Upgrades.CONDITIONS[to + 1], Config.levels[to])
		or string.format("You need %d more Paper.", price - paper)
	return Upgrades.tokens(profile, catalog, level) > 0 and "token" or "robux", why, not locked
end
-- nil when this upgrade can be made now, else why not. how: "paper" or "token".
function Upgrades.refuses(profile, catalog, level, id, way, how)
	local part = catalog:get(id)
	if not part or not part.slot then return "unknown_part" end
	if (way ~= 1 and way ~= 2) or not part.upgrades[way] then return "invalid_upgrade" end
	if Upgrades.count(profile.upgrades, id) >= Upgrades.PER_PART then return "part_mint" end
	if Upgrades.bought(profile.ownership, part) then return nil end
	if how == "token" then return Upgrades.tokens(profile, catalog, level) < 1 and "no_token" or nil end
	if how ~= "paper" then return "invalid_upgrade" end
	if level < Config.levels[Upgrades.stage(profile.upgrades, id) + 1] then return "level_locked" end
	return profile.paperMilli < Upgrades.price(profile.upgrades, id) * 1000 and "insufficient_paper" or nil
end
-- "paper": one small upgrade. "token" and "free" (a part from the old shop): the rest of the bar.
function Upgrades.add(upgrades, id, way, how)
	local ways, _, filled = upgrades[id] or { 0, 0, 0, 0 }, Upgrades.stage(upgrades, id)
	local more = how == "paper" and 1 or BAR - filled
	upgrades[id] = { ways[1] + (way == 1 and more or 0), ways[2] + (way == 2 and more or 0),
		ways[3] + (how == "paper" and Upgrades.price(upgrades, id) or 0), ways[4] + (how == "token" and 1 or 0) }
end
-- A part bought in the old shop arrives Mint (two bars Stronger, one Steadier; an Unfold lets its owner choose again).
function Upgrades.arrive(upgrades, id)
	upgrades[id] = { 2 * BAR, BAR, 0, 0 }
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
			if not Upgrades.bought(profile.ownership, part) then room += 3 - Upgrades.stage(profile.upgrades, part.id) end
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
		if not (part and part.slot and type(ways) == "table" and #ways == 4) then return false end
		for i, n in ways do
			if type(i) ~= "number" or type(n) ~= "number" or n % 1 ~= 0 or n < 0 or (i < 3 and n > 0 and not part.upgrades[i]) then return false end
		end
		local n = ways[1] + ways[2]
		if n < 1 or n > Upgrades.PER_PART or ways[4] > 3 then return false end
	end
	return Upgrades.tokens(profile, catalog, level) >= 0
end
return table.freeze(Upgrades)
