local Scripts = game.StarterPlayer.StarterPlayerScripts.FlyFightPaper
local InView = require(game.ReplicatedStorage.FlyFightPaper.Shared.InView)
local BoardDetail = require(Scripts.BoardDetail)
local Suite = require(script.Parent.Parent.fixtures.Suite)
local Spec = {}

function Spec.run()
	local result, test = Suite.new()
	test("a thing rests only when no part of it is in the picture", function()
		InView.look(CFrame.identity, 90, Vector2.new(2000, 1000)) -- half as tall as it is far, twice as wide
		assert(InView.sees(Vector3.new(0, 0, -100), 1) and InView.sees(Vector3.new(199, 99, -100), 1), "ahead, and in the corner")
		assert(not InView.sees(Vector3.new(230, 0, -100), 5) and not InView.sees(Vector3.new(0, 130, -100), 5), "off to the side, above")
		assert(InView.sees(Vector3.new(205, 0, -100), 5), "its edge still shows")
		assert(not InView.sees(Vector3.new(0, 0, 50), 20) and InView.sees(Vector3.new(0, 0, 15), 20), "behind you, and round you")
	end)
	test("a board is as sharp as its size on screen needs, always written, and never flickers at the edge", function()
		local sharp = { 28, 18, 0 }
		assert(BoardDetail.pick(sharp, 40) == 1 and BoardDetail.pick(sharp, 20) == 2 and BoardDetail.pick(sharp, 0.1) == 3)
		assert(BoardDetail.pick(sharp, 27, 1) == 1 and BoardDetail.pick(sharp, 27, 2) == 2, "it keeps what it shows near the edge")
		assert(BoardDetail.pick(sharp, 24, 1) == 2 and BoardDetail.pick(sharp, 28, 3) == 1)
	end)
	return result
end
return Spec
