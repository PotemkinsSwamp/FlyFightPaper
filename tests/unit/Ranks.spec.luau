local Shared = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper").Shared
local Ranks = require(Shared.Ranks)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
function Spec.run()
	local output, test = Suite.new()
	test("one rank per five levels, Creased to Phoenix", function()
		assert(Ranks.name(1) == "Creased" and Ranks.name(4) == "Creased" and Ranks.name(5) == "Folded")
		assert(Ranks.name(12) == "Dart" and Ranks.name(44) == "Thunderbird" and Ranks.name(45) == "Phoenix" and Ranks.name(50) == "Phoenix")
		assert(Ranks.isRankUp(5) and Ranks.isRankUp(45) and not Ranks.isRankUp(4) and not Ranks.isRankUp(50) and not Ranks.isRankUp(1))
		local name, gap = Ranks.next(12)
		assert(name == "Glider" and gap == 3, tostring(name) .. " " .. tostring(gap))
		assert(Ranks.next(45) == nil and select(2, Ranks.next(44)) == 1)
	end)
	test("bot ranks stay in their skill's span and repeat for the same seed", function()
		local starred = 0
		for seed = 1, 400 do
			for tier, span in { rookie = { 1, 14 }, experienced = { 10, 34 }, ace = { 30, 50 } } do
				local level, prestige = Ranks.botLevel(tier, seed)
				assert(level >= span[1] and level <= span[2], tier .. " " .. level)
				assert(prestige == 0 or tier == "ace" and prestige <= 2, tier .. " prestige " .. prestige)
				if prestige > 0 then starred += 1 end
				assert(select(1, Ranks.botLevel(tier, seed)) == level)
			end
		end
		assert(starred > 60 and starred < 140, "about one ace in four starred: " .. starred)
	end)
	test("a badge carries one gold star per prestige", function()
		local badge = Ranks.badge(27, 2)
		local stars = 0
		for _, child in badge:GetChildren() do if child.Name == "PrestigeStar" then stars += 1 end end
		assert(stars == 2 and badge.Image ~= "")
		Ranks.set(badge, 50, 0)
		assert(#badge:GetChildren() == 0)
		badge:Destroy()
	end)
	return output
end
return Spec
