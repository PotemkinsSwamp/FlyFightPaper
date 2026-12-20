local PaperUI = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.PaperUI)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}
local V = Vector2.new
-- The main menu's small buttons on a Samsung A06 (points, read in Play 2026-12-19): { low, high }.
local MENU = { Shop = { V(508, 173), V(575, 195) }, Emotes = { V(578, 173), V(645, 195) }, Missions = { V(508, 195), V(575, 217) }, Rewards = { V(578, 195), V(645, 217) } }
local function area(name, all)
	local low, high = all[name][1], all[name][2]
	local others = {}
	for other, rect in all do if other ~= name then table.insert(others, rect) end end
	local left, right, up, down = PaperUI.tapRoom(low, high, others)
	left, right = PaperUI.tapSplit(math.max(0, PaperUI.TAP - (high.X - low.X)), left, right)
	up, down = PaperUI.tapSplit(math.max(0, PaperUI.TAP - (high.Y - low.Y)), up, down)
	return low - V(left, up), high + V(right, down)
end
function Spec.run()
	local result, test = Suite.new()
	test("a phone's tap area never lies over the next button", function()
		for name in MENU do
			local low, high = area(name, MENU)
			for other, rect in MENU do
				if other == name then continue end
				local across, along = math.min(high.X, rect[2].X) - math.max(low.X, rect[1].X), math.min(high.Y, rect[2].Y) - math.max(low.Y, rect[1].Y)
				assert(across <= 0 or along <= 0, name .. " covers " .. other)
			end
			assert(high.Y - low.Y >= PaperUI.TAP, name .. " takes what is missing on its free side")
		end
	end)
	test("alone it grows evenly, between two it keeps half of each gap", function()
		local low, high = area("One", { One = { V(0, 100), V(100, 120) } })
		assert(low.Y == 87 and high.Y == 133)
		low, high = area("Mid", { Mid = { V(0, 100), V(100, 120) }, Top = { V(0, 70), V(100, 90) }, Low = { V(0, 124), V(100, 144) } })
		assert(low.Y == 95 and high.Y == 122)
	end)
	test("a button lying on another keeps its full tap area", function()
		local low, high = area("Invite", { Invite = { V(103, 227), V(240, 250) }, Flap = { V(95, 120), V(310, 342) } })
		assert(high.Y - low.Y == PaperUI.TAP)
	end)
	return result
end
return Spec
