local Root = game.ReplicatedStorage.FlyFightPaper
local Balance = require(Root.Shared.Balance)
local Catalog = require(Root.Generated.Catalog)
local Gameplay = require(Root.Generated.Gameplay)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}

local function weapon(id) for _, w in Catalog.weapons do if w.id == id then return w end end end

function Spec.run()
	local result, test = Suite.new()
	test("listed numbers within half to double change; anything else is ignored; no changes put the game's own back", function()
		local pellet, respawn = weapon("pellet"), Gameplay.combat.respawn_seconds
		local damage, price = pellet.damage, pellet.paper_price
		local made = Balance.apply({
			["weapons.pellet.damage"] = damage * 1.5, ["combat.respawn_seconds"] = respawn * 2,
			["weapons.pellet.paper_price"] = 1, ["weapons.pellet.cooldown_seconds"] = pellet.cooldown_seconds * 3,
			["weapons.nothing.damage"] = 1, ["combat.friendly_fire"] = true, [5] = 5,
		})
		assert(pellet.damage == damage * 1.5 and Gameplay.combat.respawn_seconds == respawn * 2 and pellet.paper_price == price)
		local n = 0; for _ in made do n += 1 end
		assert(n == 2 and made["weapons.pellet.damage"] == damage * 1.5)
		Balance.apply({ ["weapons.pellet.damage"] = damage * 2 }) -- (measured from the game's own number, not the last change)
		assert(pellet.damage == damage * 2 and Gameplay.combat.respawn_seconds == respawn)
		Balance.apply(nil)
		assert(pellet.damage == damage and Gameplay.combat.respawn_seconds == respawn)
	end)
	return result
end
return Spec
