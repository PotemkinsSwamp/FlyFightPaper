local Shared = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper").Shared
local Ranks = require(Shared.Ranks)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
function Spec.run()
	local output, test = Suite.new()
	test("ranks 1 to 10, Creased to Phoenix, clamped", function()
		assert(Ranks.name(1) == "Creased" and Ranks.name(2) == "Folded" and Ranks.name(9) == "Thunderbird" and Ranks.name(10) == "Phoenix")
		assert(Ranks.name(nil) == "Creased" and Ranks.name(0) == "Creased" and Ranks.name(45) == "Phoenix")
		local level, prestige, rank = Ranks.pilot({ level = 20, prestige = 1, rank = 4 })
		assert(level == 20 and prestige == 1 and rank == 4 and select(3, Ranks.pilot(nil)) == 1)
	end)
	test("bot levels and ranks stay in their skill's span and repeat for the same seed", function()
		for seed = 1, 400 do
			for tier, span in { rookie = { 1, 14 }, experienced = { 10, 34 }, ace = { 30, 50 } } do
				local level, prestige = Ranks.botLevel(tier, seed)
				assert(level >= span[1] and level <= span[2], tier .. " " .. level)
				assert(prestige == 0, tier .. " prestige " .. prestige) -- (no prestige until Update 1, Alan 2026-12-04)
				assert(select(1, Ranks.botLevel(tier, seed)) == level)
			end
			for tier, span in { rookie = { 1, 2 }, regular = { 2, 4 }, experienced = { 4, 6 }, ace = { 6, 8 } } do
				local rank = Ranks.botRank(tier, seed)
				assert(rank >= span[1] and rank <= span[2], tier .. " rank " .. rank)
				assert(Ranks.botRank(tier, seed) == rank)
			end
		end
	end)
	test("a badge carries one gold star per prestige", function()
		local badge = Ranks.badge(6, 2)
		local stars = 0
		for _, child in badge:GetChildren() do if child.Name == "PrestigeStar" then stars += 1 end end
		assert(stars == 2 and badge.Image ~= "")
		Ranks.set(badge, 10, 0)
		assert(#badge:GetChildren() == 0)
		badge:Destroy()
	end)
	return output
end
return Spec
