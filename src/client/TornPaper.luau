-- Torn paper laid over a box at the paper's own scale, never stretched (the scoreboard first, Alan 2026-12-16; the desk's
-- Pit stop sheet too). Every paper is one the game already had, recoloured. They are cut straight from the packed sheets
-- they were loaded on (first/UISheets): the packer (first/LoadingFirst) would undo a cut of the picture itself. The small
-- label is taken at its full size (the address in its long form is not packed).
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Sheets = require(game.ReplicatedFirst:WaitForChild("FlyFightPaper"):WaitForChild("UISheets"))
local TornPaper = {}

-- The papers: a picture, the size of the paper on it, and the colour it is tinted. "label" is the Hangar's white label.
local DESK, LABEL = Assets.deskMenu, "http://www.roblox.com/asset/?id=" .. Assets.hangarShelf.statLabel:match("%d+")
local function label(red, green, blue) return { LABEL, 313, 83, Color3.fromRGB(red, green, blue) } end
local PAPERS = {
	board = { Assets.shop.itemSquare, 760, 760, Color3.fromRGB(246, 238, 230) },
	blueBoard = { Assets.shop.itemSquare, 760, 760, Color3.fromRGB(44, 128, 255) }, redBoard = { Assets.shop.itemSquare, 760, 760, Color3.fromRGB(240, 62, 62) },
	greenBoard = { Assets.shop.itemSquare, 760, 760, Color3.fromRGB(96, 214, 40) },
	goldBoard = { Assets.shop.itemSquare, 760, 760, Color3.fromRGB(255, 208, 30) }, lilac = label(214, 176, 255), -- (the duels': DuelScreens)
	blue = { DESK.stripBlue, 1000, 236 }, green = { DESK.stripGreen, 1000, 236 }, red = { DESK.stripRed, 1000, 236 }, yellow = { DESK.stripYellow, 999, 236 },
	orange = { Assets.hangarShelf.buttonOrange, 612, 172 }, tape = { Assets.ingame.tapeLabel, 984, 134 },
	cork = { DESK.corkStrip, 327, 1024, Color3.fromRGB(240, 225, 210) }, -- (upright: its long side runs down the picture)
	row = label(255, 240, 222), cream = label(250, 236, 218), grey = label(170, 170, 174), paleBlue = label(198, 224, 252),
	tagRed = label(232, 52, 52), tagPurple = label(170, 95, 225), tagGold = label(255, 190, 40), tagGreen = label(90, 205, 120), tagGrey = label(205, 205, 210),
}

-- Lays a paper over the whole of `holder` at the paper's own scale, never stretched. A holder longer than the paper: its two
-- ends with a mirrored middle between them (a mirrored piece starts with the very column the last one ended on, so no seam
-- shows). A shorter one: the two ends, one fading into the other. turn (0-3) flips it, so neighbours' tears differ.
-- upright: the paper is laid along the holder's height (a cork strip standing up; turn the holder to lay it down).
local FADE = 20
function TornPaper.dress(holder, name, turn, upright)
	turn = turn or 0
	local key = name .. turn .. (upright and "u" or "")
	if holder:GetAttribute("Paper") == key then return end
	holder:SetAttribute("Paper", key)
	local old = holder:FindFirstChild("Paper")
	if old then old:Destroy() end
	local id, w, h, tint = table.unpack(PAPERS[name])
	local origin, sheet = Vector2.zero, Sheets[id]
	if sheet then id, origin, w, h = sheet[1], Vector2.new(sheet[2], sheet[3]), sheet[4], sheet[5] end
	local size = holder.Size
	local length, thick = upright and h or w, upright and w or h -- the paper along and across the way it is laid
	local long = (upright and size.Y.Offset / size.X.Offset or size.X.Offset / size.Y.Offset) * thick -- the holder's length in the picture's pixels
	local flipAlong, flipAcross = turn % 2 == 1, turn >= 2
	local pieces, half = {}, long / 2 -- { first, last, where it starts, mirrored, fades out }
	if long > length * 1.1 then
		local a, b = length / 2 + (long - length) / 4, length / 2 - (long - length) / 4
		pieces = { { b, a, a, true }, { 0, a + 1, 0 }, { b - 1, length, 2 * a - b - 1 } }
	elseif long > length * 0.85 then pieces = { { 0, length, 0 } }; long = length
	else pieces = { { length - half - FADE, length, half - FADE }, { 0, half + FADE, 0, false, true } } end
	local paper = Instance.new("Frame")
	paper.Name, paper.BackgroundTransparency, paper.Size, paper.ZIndex = "Paper", 1, UDim2.fromScale(1, 1), 0
	for _, shade in { true, false } do
		for _, piece in pieces do
			local from, to, at, mirrored, fades = table.unpack(piece)
			local wide = to - from
			if flipAlong then at, mirrored = long - at - wide, not mirrored end
			local part = Instance.new("ImageLabel")
			part.Name, part.BackgroundTransparency, part.Image, part.ZIndex = shade and "Shadow" or "Part", 1, id, shade and 0 or 1
			local first, span = mirrored and to or from, mirrored and -wide or wide
			if upright then
				part.ImageRectOffset, part.ImageRectSize = origin + Vector2.new(flipAcross and w or 0, first), Vector2.new(flipAcross and -w or w, span)
				part.Position, part.Size = UDim2.new(0, shade and 3 or 0, at / long, shade and 5 or 0), UDim2.fromScale(1, wide / long)
			else
				part.ImageRectOffset, part.ImageRectSize = origin + Vector2.new(first, flipAcross and h or 0), Vector2.new(span, flipAcross and -h or h)
				part.Position, part.Size = UDim2.new(at / long, shade and 3 or 0, 0, shade and 5 or 0), UDim2.fromScale(wide / long, 1)
			end
			if shade then part.ImageColor3, part.ImageTransparency = Color3.new(0, 0, 0), 0.8 elseif tint then part.ImageColor3 = tint end
			if fades then
				local gone = Instance.new("UIGradient")
				gone.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1 - 2 * FADE / wide, 0), NumberSequenceKeypoint.new(1, 1) })
				gone.Rotation, gone.Parent = (upright and 90 or 0) + (flipAlong and 180 or 0), part
			end
			part.Parent = paper
		end
	end
	paper.Parent = holder
end

return TornPaper
