-- The card at the start of a special mode (pictures .planning/beta-05/05a to 05f): 4 s in the middle of the screen, dropped in and
-- taken off upwards. Nothing on it is Active, so it never takes a tap. Also the modes' small icons (DayStrip draws them too).
local TweenService = game:GetService("TweenService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local ScreenFit = require(script.Parent.ScreenFit)
local DayArt = require(script.Parent.DayArt)
local dress = require(script.Parent.TornPaper).dress
local ModeCard = {}

local RED, BLUE, GOLD = Color3.fromRGB(214, 48, 48), Color3.fromRGB(40, 80, 208), Color3.fromRGB(255, 196, 30)
local INKBLUE, CREAM, DARK = Color3.fromRGB(24, 50, 150), Color3.fromRGB(250, 236, 214), Color3.fromRGB(34, 38, 66)

local function uploaded(key)
	local picture = Assets.day[key]
	return picture ~= nil and picture[1] ~= ""
end

-- A size x size icon: its picture, or a plain stand-in until that is uploaded. color: a filled dot's.
function ModeCard.icon(parent, key, size, color)
	local holder = Instance.new("Frame")
	holder.Name, holder.BackgroundTransparency, holder.Size, holder.ZIndex, holder.Parent = key, 1, UDim2.fromOffset(size, size), 5, parent
	if uploaded(key) then
		DayArt.put(holder, "Art", key, 0, 0, size, size).ZIndex = 5
		return holder
	end
	local function box(x, y, w, h, fill, round, z)
		local f = Instance.new("Frame")
		f.BorderSizePixel, f.BackgroundColor3, f.Position, f.Size, f.ZIndex = 0, fill, UDim2.fromScale(x, y), UDim2.fromScale(w, h), z or 5
		if round then Instance.new("UICorner", f).CornerRadius = UDim.new(round, 0) end
		f.Parent = holder
		return f
	end
	local function edge(f, c)
		local stroke = Instance.new("UIStroke")
		stroke.Color, stroke.Thickness, stroke.Parent = c or PaperUI.INK, size * 0.05, f
	end
	local function letters(text, c, x, y, w, h)
		local label = PaperUI.ink(holder, "Letters", text, 0, 0, 0, 0, size * h)
		label.Position, label.Size, label.TextColor3, label.ZIndex = UDim2.fromScale(x, y), UDim2.fromScale(w, h), c, 6
		label.UIStroke.Color = c
	end
	local function plane()
		local picture = PaperUI.image(holder, "Plane", Assets.mainmenu.plane, 0, size * 0.07, size, size * 0.87)
		picture.ImageRectSize, picture.ZIndex = Vector2.new(680, 589), 6
	end
	if key == "ballRed" or key == "ballBlue" then
		box(0.05, 0.05, 0.9, 0.9, key == "ballRed" and RED or BLUE, 0.5)
		letters(key == "ballRed" and "X" or "+", Color3.new(1, 1, 1), 0, 0.08, 1, 0.82)
	elseif key == "dotFull" or key == "dotEmpty" then
		local dot = box(0.18, 0.18, 0.64, 0.64, color or INKBLUE, 0.5)
		dot.BackgroundTransparency = key == "dotEmpty" and 1 or 0
		edge(dot)
	elseif key == "flagRed" or key == "flagBlue" then
		box(0.18, 0.06, 0.08, 0.88, Color3.fromRGB(150, 100, 50))
		box(0.26, 0.1, 0.62, 0.42, key == "flagRed" and RED or BLUE)
	elseif key == "aPlus" then
		edge(box(0.04, 0.22, 0.92, 0.56, Color3.new(1, 1, 1), 0.08))
		letters("A+", RED, 0, 0.24, 1, 0.52)
	elseif key == "crown" then
		box(0.15, 0.55, 0.7, 0.25, GOLD)
		for _, x in { 0.15, 0.4, 0.65 } do box(x, x == 0.4 and 0.2 or 0.3, 0.2, x == 0.4 and 0.4 or 0.3, GOLD, 0.3) end
	elseif key == "bulb" then
		edge(box(0.2, 0.06, 0.6, 0.6, Color3.fromRGB(255, 225, 60), 0.5))
		box(0.36, 0.66, 0.28, 0.26, Color3.fromRGB(130, 130, 140), 0.2)
	else
		if key == "inkPlane" then box(0.02, 0.12, 0.76, 0.76, INKBLUE, 0.5) end
		plane()
	end
	return holder
end

local CARDS = {
	GRAB = { "cardGrab", "Paper Grab", "Collect the paper!" }, INK = { "cardInk", "Ink Spill", "Stay clean!" },
	HOMEWORK = { "cardHomework", "Steal the Homework", "Bring it to your desk!" }, GOLD = { "cardGold", "Gold Rush", "Every takedown, a new plane!" },
	LAST = { "cardLast", "Last Plane Flying", "Stay in the light!" }, BLIMP = { "cardBlimp", "Blimp Battle", "Hit it the most!" },
}
local gui

function ModeCard.show(mode)
	local info = CARDS[mode]
	if not info then return end
	if gui then gui:Destroy() end
	local mine = Instance.new("ScreenGui")
	gui = mine
	mine.Name, mine.IgnoreGuiInset, mine.ResetOnSpawn, mine.DisplayOrder = "ModeCard", true, false, 7
	mine.ZIndexBehavior, mine.Parent = Enum.ZIndexBehavior.Sibling, game:GetService("Players").LocalPlayer.PlayerGui
	local card = Instance.new("Frame")
	card.Name, card.BackgroundTransparency, card.AnchorPoint, card.Size, card.Parent = "Card", 1, Vector2.new(0.5, 0.5), UDim2.fromOffset(1000, 500), mine
	Instance.new("UIScale", card).Scale = ScreenFit.scale(0.4)
	if uploaded(info[1]) then
		DayArt.put(card, "Picture", info[1], 0, 0, 1000, 500)
	else -- (until its picture is up: the name and the line on a paper)
		dress(card, "board", 0)
		PaperUI.ink(card, "Title", info[2], 60, 90, 880, 130, 96)
		PaperUI.ink(card, "Line", info[3], 60, 270, 880, 110, 72)
	end

	local above = UDim2.new(0.5, 0, 0, -300)
	card.Position = above
	TweenService:Create(card, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.fromScale(0.5, 0.5) }):Play()
	task.delay(3.7, function()
		if gui ~= mine then return end
		TweenService:Create(card, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = above }):Play()
		task.wait(0.3)
		mine:Destroy()
	end)
end

return ModeCard
