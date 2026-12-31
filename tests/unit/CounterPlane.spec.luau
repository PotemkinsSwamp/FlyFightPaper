local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Counter = require(Root.Shared.CounterPlane)
local Catalog = require(Root.Shared.Catalog)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}

function Spec.run()
	local output, test = Suite.new()
	local catalog = Catalog.new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
	local function plane(body, part, mounts)
		return { body = body, nose = "nose_" .. part, wings = "wings_" .. part, tail = "tail_" .. part, weapon_mounts = mounts }
	end
	local sniper = plane("body_standard", 0, { "paperclip", "paperclip", "pellet", false })
	local heavy = plane("body_heavy", 4, { "crayon", "crayon", "pellet" })
	local light = plane("body_slim_mk2", 1, { "pellet", "pellet", false })
	local players = { catalog:starterLoadout(), sniper, heavy, light, plane("body_standard", 0, { "eraser", false, false, false }) }
	local function chosen(theirs, level, seed, last) return Counter.choose(theirs, level, catalog, Random.new(seed or 1), last) end
	local function each(callback)
		for _, level in { 1, 2, 4, 6, 10, 18, 50 } do
			for _, theirs in players do
				for seed = 1, 8 do callback(theirs, level, seed) end
			end
		end
	end
	test("always a legal plane of parts the level has, never a Paperclip, Eraser or Pencil", function()
		each(function(theirs, level, seed)
			local mine = chosen(theirs, level, seed)
			assert(catalog:validateLoadout(mine, nil, level))
			for _, id in mine.weapon_mounts do assert(id ~= "paperclip" and id ~= "eraser" and id ~= "pencil") end
		end)
	end)
	test("never the plane it just lost with", function()
		each(function(theirs, level, seed)
			local lost = chosen(theirs, level, seed)
			local next = chosen(theirs, level, seed, lost)
			local same = next.body == lost.body and next.wings == lost.wings and next.tail == lost.tail
			for i, id in next.weapon_mounts do same = same and id == lost.weapon_mounts[i] end
			assert(not same)
		end)
	end)
	test("a sniper is met by a faster plane than a slow heavy one is", function()
		assert(catalog:deriveStats(chosen(sniper, 50)).speed > catalog:deriveStats(chosen(heavy, 50)).speed)
	end)
	test("the plane handed out is a copy", function()
		local first = chosen(sniper, 1)
		first.weapon_mounts[1] = false
		assert(chosen(sniper, 1).weapon_mounts[1] == "pellet")
	end)
	test("a player's plane that doesn't fit the catalog still gets an answer", function()
		assert(catalog:validateLoadout(chosen({ body = "gone" }, 1), nil, 1))
		assert(catalog:validateLoadout(chosen(nil, 1), nil, 1))
	end)
	return output
end

return Spec
