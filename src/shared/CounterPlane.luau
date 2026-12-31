-- The bot's plane after a round it lost (docs/plan/REAL-OPPONENTS-PLAN.md, "Its plane"): from a few good ones, the one that
-- fits best against the player's, by the catalog's own numbers. Pure.
local BotBuilds = require(script.Parent.BotBuilds)

local Counter = {}

local function plane(body, nose, wings, tail, mounts, utility)
	return { body = body, nose = nose, wings = wings, tail = tail, weapon_mounts = mounts, utility = utility }
end
local function veteran(name)
	for _, build in BotBuilds.TIERS.experienced do
		if build.name == name then return build.loadout end
	end
	error("no bot build " .. name)
end
-- No Paperclip, Eraser or Pencil, as with every bot (BotBuilds). The three Pellet planes are what level 1 has.
local PLANES = {
	veteran("Pellet Tank"),
	plane("body_slim", "nose_1", "wings_1", "tail_2", { "pellet", "pellet", false }),
	plane("body_standard_mk2", "nose_4", "wings_3", "tail_1", { "pellet", "pellet", "pellet", false }),
	plane("body_standard", "nose_0", "wings_0", "tail_2", { "staple", "staple", "staple", false }),
	veteran("Popper Dart"),
	veteran("Tack Skirmisher"),
	veteran("Spitball Hunter"),
	veteran("Spitball Popper"),
	plane("body_standard_mk2", "nose_0", "wings_2", "tail_2", { "rubber", "rubber", "rubber", false }, "boost_band"),
	veteran("Cardboard Tank"),
}

local function unit(value, low, high) return math.clamp((value - low) / (high - low), 0, 1) end

-- A plane as a few numbers, 0 to 1. nil for one that doesn't fit the catalog.
local function read(catalog, loadout)
	local stats = loadout and catalog:deriveStats(loadout)
	if not stats then return nil end
	local dps, reach, spray, sniper, guided = 0, 0, 0, 0, 0
	for _, id in loadout.weapon_mounts do
		if id then
			local gun = catalog:get(id)
			local own, far = catalog.weaponDPS(gun), gun.projectile_speed * gun.lifetime
			if gun.spread_deg > 0 then far *= .3 end -- (scatters: poor far out)
			dps += own
			reach += own * math.min(far, 1000)
			if gun.fire_mode == "automatic" or gun.leads then spray += own end -- easy to keep on a plane that jinks
			if gun.homing then guided = 1 elseif far > 1500 then sniper = 1 end
		end
	end
	dps = math.max(dps, 1)
	return {
		speed = unit(stats.speed, 75, 145), turn = unit(stats.turn, 70, 200), health = unit(stats.health, 80, 240),
		reach = reach / dps / 1000, spray = spray / dps, sniper = sniper, guided = guided,
	}
end

local function fit(mine, theirs)
	local slow = math.max(0, theirs.health - theirs.speed) -- slow and heavy: keep away and turn round it
	local fast = math.max(0, theirs.speed - theirs.health) -- fast and light: keep a stream on it close in
	return slow * (2 * mine.reach + mine.turn)
		+ fast * (2 * mine.spray + mine.turn)
		+ theirs.sniper * (2 * mine.speed)
		+ theirs.guided * (mine.turn + 1 - mine.health) -- small and nimble dodges
		+ (1 - theirs.reach) * mine.reach -- short guns: stay outside them
		+ (mine.health + mine.speed + mine.turn) * .2 -- all else equal, the better plane
end

local function same(a, b)
	if a.body ~= b.body or a.nose ~= b.nose or a.wings ~= b.wings or a.tail ~= b.tail or a.utility ~= b.utility then return false end
	for i = 1, math.max(#a.weapon_mounts, #b.weapon_mounts) do
		if (a.weapon_mounts[i] or false) ~= (b.weapon_mounts[i] or false) then return false end
	end
	return true
end

-- theirs: the player's loadout. level: whose parts may be used (catalog min_level). last: the plane just lost with.
function Counter.choose(theirs, level, catalog, random, last)
	local them = read(catalog, theirs) or read(catalog, catalog:starterLoadout())
	local scored, top = {}, -math.huge
	for _, loadout in PLANES do
		if not (last and same(loadout, last)) and catalog:validateLoadout(loadout, nil, level) then
			local score = fit(read(catalog, loadout), them)
			table.insert(scored, { loadout, score })
			top = math.max(top, score)
		end
	end
	local best = {} -- nearly as good counts as good, or it is the same answer every round
	for _, entry in scored do
		if entry[2] >= top - .1 then table.insert(best, entry[1]) end
	end
	local chosen = table.clone(best[random:NextInteger(1, #best)])
	chosen.weapon_mounts = table.clone(chosen.weapon_mounts)
	return chosen
end

return Counter
