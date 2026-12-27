-- Your place in a free-for-all without reading it (Alan 2026-12-26, docs/decisions/2026-12-26-learnable-with-the-words-covered.md):
-- a small crayon ladder at the match strip's left end. Your plane climbs it as you pass others; the star waits at its top.
-- Nobody else is on it: no mark on the leader. Ladder.new(strip) gives back set(place, count, points), or set() to put it away.
local TweenService = game:GetService("TweenService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Art = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local Guide = require(script.Parent.Guide)

local TALL, STAR, PLANE = 104, 42, 50 -- at 1080p: the ladder (it ends above the notes under the strip), the star on it, the plane
local TOP, BOTTOM = STAR * 0.62, STAR * 0.5 + TALL - PLANE * 0.45 -- where the plane's middle is in first place, and last

local Ladder = {}

function Ladder.new(strip)
	local box = Instance.new("Frame")
	box.Name, box.BackgroundTransparency, box.AnchorPoint = "Ladder", 1, Vector2.new(1, 0)
	box.Position, box.Size, box.Visible, box.Parent = UDim2.fromOffset(-6, 4), UDim2.fromOffset(64, STAR / 2 + TALL), false, strip
	Guide.picture(box, "ladder", 32 - TALL / 2, STAR * 0.45, TALL)
	local star = PaperUI.image(box, "Star", Art.results.goldStar, 32 - STAR / 2, 0, STAR, STAR)
	star.ZIndex = 2
	local plane = Guide.picture(box, "plane", 0, 0, PLANE, -14) -- (nose up: it climbs)
	plane.AnchorPoint, plane.ZIndex = Vector2.new(0.5, 0.5), 3
	local at
	return function(place, count, points)
		box.Visible = place ~= nil
		if not place then at = nil; return end
		-- (no points yet: at the bottom, whatever order the list has everybody in)
		local up = points > 0 and count > 1 and (count - place) / (count - 1) or 0
		if up == at then return end
		local goal = { Position = UDim2.fromOffset(32, BOTTOM + (TOP - BOTTOM) * up) }
		if at then TweenService:Create(plane, TweenInfo.new(0.6, up > at and Enum.EasingStyle.Back or Enum.EasingStyle.Quad), goal):Play()
		else plane.Position = goal.Position end
		at = up
	end
end

return Ladder
