local Root = game.ReplicatedStorage.FlyFightPaper
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}

function Spec.run()
	local result, test = Suite.new()
	test("the menu switch stays on until every screen using it has closed (a cursor vanished with the menu open)", function()
		local was, said = Root:GetAttribute("OverlayOpen"), {}
		local Overlay = require(game.StarterPlayer.StarterPlayerScripts.FlyFightPaper.Overlay)
		local tell = Overlay.tell
		Overlay.tell = function(open) table.insert(said, open) end
		local function open() return Root:GetAttribute("OverlayOpen") end
		Overlay.set("tally", true); Overlay.set("menu", true); assert(open() == true)
		Overlay.set("tally", false); assert(open() == true and said[3] == true, "one closing must not close the menu's")
		Overlay.set("menu", false); assert(open() == false and said[4] == false)
		Overlay.set("menu", true); Overlay.clear(); assert(open() == false)
		Overlay.set("chest", false); assert(open() == false)
		Overlay.tell = tell
		Root:SetAttribute("OverlayOpen", was)
	end)
	return result
end

return Spec
