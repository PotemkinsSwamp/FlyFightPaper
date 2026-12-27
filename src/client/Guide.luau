-- The crayon pictures that say things without words (docs/decisions/2026-12-26-learnable-with-the-words-covered.md): one
-- sheet of sixteen (assets/ui/guide, UIAssets.guide), the same picture for the same thing everywhere it is shown: the bars,
-- the buttons, the small pay in the air and the slips when you go down.
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)

local CELL = 256
local PLACE = {}
for i, name in { "fan", "heart", "bolt", "gun", "brake", "plane", "desk", "burst", "hand", "press", "rings", "mouse", "ladder", "scrap1", "scrap2", "mousePlain" } do
	PLACE[name] = Vector2.new((i - 1) % 4 * CELL, (i - 1) // 4 * CELL)
end

local Guide = {}

-- Shows picture `name` in a label. "ball" is the winners' crowd's paper ball: a crumpled plane.
function Guide.set(label, name)
	label.Image, label.ImageRectSize = name == "ball" and Assets.ingame.crowd or Assets.guide, Vector2.new(CELL, CELL)
	label.ImageRectOffset = name == "ball" and Vector2.new(CELL, 0) or PLACE[name]
end
function Guide.picture(parent, name, x, y, size, turn)
	local label = PaperUI.image(parent, name, "", x, y, size, size, turn)
	Guide.set(label, name)
	return label
end

return Guide
