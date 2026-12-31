-- The small pictures of the 0.5 screens (UIAssets.day: many on one sheet), each put down by its name. A name without an upload yet shows nothing.
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Pictures = require(Root.Shared.UIAssets).day
local PaperUI = require(script.Parent.PaperUI)
local DayArt = {}

-- Like PaperUI.image: the picture `key` in a box at x, y, kept in its own shape inside w by h.
function DayArt.put(parent, name, key, x, y, w, h)
	local label = PaperUI.image(parent, name, "", x, y, w, h)
	label.ScaleType = Enum.ScaleType.Fit
	DayArt.set(label, key)
	return label
end
function DayArt.set(label, key)
	local picture = Pictures[key] -- { sheet's id, x, y, w, h }
	label.Image = picture and picture[1] or ""
	if picture then label.ImageRectOffset, label.ImageRectSize = Vector2.new(picture[2], picture[3]), Vector2.new(picture[4], picture[5]) end
end
return DayArt
