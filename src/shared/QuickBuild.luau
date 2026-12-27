-- Quick build (Alan 2026-12-25): Speed, Health, Handling or All-round picks the best body, nose, wings and tail in the
-- condition they are in now. Your guns and booster stay, all but a gun the new body has no room for. Spends no tokens.
-- Test: tests/unit/QuickBuild.spec.luau.
local Builder = require(script.Parent.BuilderModel)
local QuickBuild = { KINDS = table.freeze({ "Speed", "Health", "Handling", "All-round" }) }

local MAIN = { Speed = "speed", Health = "health", Handling = "turn" }
local RANGE = { health = { 45, 200 }, speed = { 60, 150 }, turn = { 70, 187 } } -- a poor plane's number and a very good one's
local OTHERS, WEAK, WEAK_COST, GUN_LOST = 0.2, 0.35, 1.5, 0.15 -- (weak anywhere costs more than the best number is worth: else "Speed" folds in one hit)

local function guns(loadout)
	local n = 0
	for _, gun in loadout.weapon_mounts do if gun then n += 1 end end
	return n
end
local function score(stats, kind)
	local parts, sum, weak, least = {}, 0, 0, math.huge
	local values = { health = stats.health, speed = stats.speed, turn = (stats.pitch + stats.yaw) / 2 }
	for name, range in RANGE do
		local x = (values[name] - range[1]) / (range[2] - range[1])
		parts[name], sum, weak, least = x, sum + x, weak + math.max(0, WEAK - x), math.min(least, x)
	end
	return OTHERS * sum + (if MAIN[kind] then parts[MAIN[kind]] - WEAK_COST * weak else least)
end
-- ponytail: tries all 1,296 mixes on the tap (about 15 ms on a PC); add the numbers up by hand if a slow phone hitches.
function QuickBuild.best(builder, kind)
	local catalog, slots, had = builder.catalog, builder.catalog.structuresBySlot, guns(builder.candidate)
	local best, top
	for _, body in slots.body do
		local scratch = Builder.new(catalog, builder.candidate, builder.ownership, builder.level)
		if not scratch:selectStructure("body", body.id) then continue end
		local plane = scratch.candidate
		local cost = GUN_LOST * (had - guns(plane))
		for _, nose in slots.nose do
			for _, wings in slots.wings do
				for _, tail in slots.tail do
					plane.nose, plane.wings, plane.tail = nose.id, wings.id, tail.id
					local n = score(catalog:deriveStats(plane, builder.upgrades), kind) - cost
					if not top or n > top then best, top = Builder.clone(plane), n end
				end
			end
		end
	end
	return best
end

return QuickBuild
