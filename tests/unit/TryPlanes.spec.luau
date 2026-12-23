local Root = game.ReplicatedStorage.FlyFightPaper
local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
local TryPlanes = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.TryPlanes)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
function Spec.run()
	local result, test = Suite.new()
	test("what the presets pop-up says of each plane is true, and all three are open from the start", function()
		local planes, line = {}, {}
		for _, entry in TryPlanes.LINES do
			local id = entry[1]
			local loadout = assert(Catalog:classLoadout(id, 1), id .. " is not open at level 1")
			local guns = 0
			for _, gun in loadout.weapon_mounts do if gun then guns += 1 end end
			planes[id], line[id] = { stats = Catalog:deriveStats(loadout), guns = guns }, entry[2]
		end
		local starter = Catalog:starterLoadout()
		local starterGuns = 0
		for _, gun in starter.weapon_mounts do if gun then starterGuns += 1 end end
		local plain = Catalog:deriveStats(starter)
		assert(line.fighter == "One more gun,\nhits harder" and planes.fighter.guns == starterGuns + 1, "guns " .. planes.fighter.guns .. " " .. starterGuns)
		local s, c, f = planes.striker.stats, planes.scout.stats, planes.fighter.stats
		assert(line.striker == "Fastest, but\ntears easily" and s.speed > math.max(c.speed, f.speed, plain.speed) and s.health < math.min(c.health, f.health, plain.health))
		assert(line.scout == "Toughest, stays\nup longest" and c.health > math.max(s.health, f.health, plain.health) and c.lift > math.max(s.lift, f.lift, plain.lift),
			string.format("scout %d %d, striker %d, fighter %d, starter %d", c.health, c.lift, s.lift, f.lift, plain.lift))
	end)
	return result
end
return Spec
