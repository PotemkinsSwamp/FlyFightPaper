-- Every plane part is free and starts Crumpled. Three small upgrades take it to its next condition, up to Mint; each costs Paper and
-- a condition opens at a level. A token fills the whole bar and skips both: five come with levels, the rest are Robux
-- (docs/plan/PART-UPGRADES-PLAN.md, Alan 2026-12-26).
-- Saved: upgrades[part id] = {Stronger, Steadier (small ones), Paper spent, tokens used}, tokensBought, unfolds. The free tokens are
-- never saved: they are your level.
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
-- The tokens used, and the Paper spent.
function Upgrades.used(profile)
	local tokens, paper = 0, 0
	for _, ways in profile.upgrades do
		paper += ways[3] or 0
		tokens += ways[4] or 0
	end
	return tokens, paper
end
function Upgrades.earned(level)
	local n = 0
	for _, at in Config.token_levels do n += level >= at and 1 or 0 end
	return n
end
function Upgrades.tokens(profile, level)
	local used = Upgrades.used(profile)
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
-- How this part's next upgrade is paid: "paper", else "token" or "robux" with why not Paper, and
-- whether Paper is all that is missing. paper: whole Paper.
function Upgrades.pay(profile, level, paper, id)
	local to = Upgrades.stage(profile.upgrades, id) + 1
	local locked, price = level < Config.levels[to], Upgrades.price(profile.upgrades, id)
	if not locked and paper >= price then return "paper" end
	local why = locked and string.format("%s opens at level %d.", Upgrades.CONDITIONS[to + 1], Config.levels[to])
		or string.format("You need %d more Paper.", price - paper)
	return Upgrades.tokens(profile, level) > 0 and "token" or "robux", why, not locked
end
-- nil when this upgrade can be made now, else why not. how: "paper" or "token".
function Upgrades.refuses(profile, catalog, level, id, way, how)
	local part = catalog:get(id)
	if not part or not part.slot then return "unknown_part" end
	if (way ~= 1 and way ~= 2) or not part.upgrades[way] then return "invalid_upgrade" end
	if Upgrades.count(profile.upgrades, id) >= Upgrades.PER_PART then return "part_mint" end
	if how == "token" then return Upgrades.tokens(profile, level) < 1 and "no_token" or nil end
	if how ~= "paper" then return "invalid_upgrade" end
	if level < Config.levels[Upgrades.stage(profile.upgrades, id) + 1] then return "level_locked" end
	return profile.paperMilli < Upgrades.price(profile.upgrades, id) * 1000 and "insufficient_paper" or nil
end
-- "paper": one small upgrade. "token": the rest of the bar.
function Upgrades.add(upgrades, id, way, how)
	local ways, _, filled = upgrades[id] or { 0, 0, 0, 0 }, Upgrades.stage(upgrades, id)
	local more = how == "paper" and 1 or BAR - filled
	upgrades[id] = { ways[1] + (way == 1 and more or 0), ways[2] + (way == 2 and more or 0),
		ways[3] + (how == "paper" and Upgrades.price(upgrades, id) or 0), ways[4] + (how == "token" and 1 or 0) }
end
-- What the old shop's plane parts are paid back with, now that they are free (Alan 2026-12-27): the Paper spent on them, and for Robux
-- spent, upgrade tokens worth at least as much. The parts themselves start Crumpled like everybody's. nil when none was bought.
local OLD_PAPER = { body_slim = 1600, body_heavy_mk2 = 3500, body_standard_mk2 = 6000, body_slim_mk2 = 11000, body_heavy = 18500,
	_1 = 700, _2 = 1200, _3 = 2500, _4 = 4900, _5 = 8500 } -- (a nose, wings or tail by its number)
local TOKEN_ROBUX = 49 -- a token's price that day
-- One buy's worth in tokens. record: "product key,Robux paid,unix time" (none on a very old buy: one token).
function Upgrades.worth(record)
	local paid = tonumber(tostring(record):match("^[%w_]+,(%d+)")) or 0
	return math.max(1, math.ceil(paid / TOKEN_ROBUX)), paid
end
function Upgrades.credit(receipts, ownership, catalog)
	local records, credit = {}, { parts = 0, paper = 0, robux = 0, tokens = 0 }
	for _, record in receipts do
		local key = tostring(record):match("^[%w_]+")
		local id = key == "starter_pack" and "wings_1" or key and key:match("^part_(.+)$") -- (the pack held Swept Wings until 2026-12-25)
		if id then records[id:gsub("_skip_%d+$", "")] = key == "starter_pack" and "wings_1," .. TOKEN_ROBUX or record end
	end
	for id in ownership do
		local part = catalog:get(id)
		if part and part.slot and #part.upgrades == 2 then -- (a Classic part is in every save: it was never bought)
			credit.parts += 1
			if records[id] then
				local tokens, paid = Upgrades.worth(records[id])
				credit.tokens += tokens
				credit.robux += paid
			else
				credit.paper += OLD_PAPER[id] or OLD_PAPER[id:match("_%d$")]
			end
		end
	end
	return credit.parts > 0 and credit or nil
end
-- Could one more token be used on anything? (None is sold when every part it could go on would be Mint already.)
function Upgrades.room(profile, catalog, level)
	local room = -Upgrades.tokens(profile, level)
	for _, parts in catalog.structuresBySlot do
		for _, part in parts do
			room += 3 - Upgrades.stage(profile.upgrades, part.id)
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
	return Upgrades.tokens(profile, level) >= 0
end
return table.freeze(Upgrades)
