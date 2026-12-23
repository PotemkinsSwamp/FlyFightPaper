-- A chest's climbing chance as a crayon bar (Alan 2026-12-15: "they need to see their percentage ... a visually
-- distinctive, well-designed bar that continuously goes up"): the profile card's cream bar and ink outline, coloured in
-- with the prize's rarity, its name and the percentage written on it, and the Gift Calendar's star waiting at the far
-- end. On the Shop's chest cards, the chest pages and under a chest's prize (there ChestOpening moves it).
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Looks = require(Root.Shared.LooksRules)
local PaperUI = require(script.Parent.PaperUI)
local Gift = require(script.Parent.GiftCalendarLayout)

local ChanceBar = {}
-- x, y, w, h in the profile's second sheet: the cream inside and the ink outline, each drawn as two ends and a middle.
local EMPTY, OUTLINE, END = { 18, 18, 640, 62 }, { 0, 104, 640, 62 }, 68
local CRAYON = { Vector2.new(86, 238), Vector2.new(340, 36) } -- streaks from the middle of the phone buttons' white crayon disc
local TINT = { rare = Color3.fromRGB(58, 168, 255), legendary = Color3.fromRGB(255, 158, 30), mythical = Color3.fromRGB(198, 96, 250) }

local function image(parent, name, id, at, size, x, y, w, h, z)
	local label = Instance.new("ImageLabel")
	label.Name, label.BackgroundTransparency, label.Image, label.ScaleType, label.ZIndex = name, 1, id, Enum.ScaleType.Stretch, z
	label.ImageRectOffset, label.ImageRectSize = at, size
	label.Position, label.Size, label.Parent = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), parent
	return label
end
local function rounded(parent, name, r, x, y, w, h, z)
	local e, list = END * h / r[4], {}
	-- (the middle runs 1.5 under each end: a hairline showed at the joins)
	for i, cut in { { END, r[3] - 2 * END, e - 1.5, w - 2 * e + 3 }, { 0, END, 0, e }, { r[3] - END, END, w - e, e } } do
		list[i] = image(parent, name .. i, Assets.profile.pieces2, Vector2.new(r[1] + cut[1], r[2]), Vector2.new(cut[2], r[4]), x + cut[3], y, cut[4], h, z)
	end
	return list
end

local function build(holder, w, h)
	local barW = w - h * 0.4 -- (the star hangs over the end)
	holder.BackgroundTransparency, holder.Size = 1, UDim2.fromOffset(w, h)
	holder:SetAttribute("Room", barW - h * 0.2)
	for _, shade in rounded(holder, "Shade", EMPTY, h * 0.05, h * 0.09, barW, h, 1) do
		shade.ImageColor3, shade.ImageTransparency = Color3.new(0, 0, 0), 0.75
	end
	rounded(holder, "Empty", EMPTY, 0, 0, barW, h, 2)
	local fill = image(holder, "Fill", Assets.touch.crayon, CRAYON[1], CRAYON[2], h * 0.1, h * 0.1, h, h * 0.8, 3)
	local corner = Instance.new("UICorner")
	corner.CornerRadius, corner.Parent = UDim.new(0, h * 0.3), fill
	rounded(holder, "Outline", OUTLINE, 0, 0, barW, h, 4)
	local words = PaperUI.loud(PaperUI.words(holder, "Words", "", h * 0.42, 0, barW * 0.62, h, math.round(h * 0.7)))
	local percent = PaperUI.loud(PaperUI.words(holder, "Percent", "", barW * 0.6, 0, barW * 0.4 - h * 0.72, h, math.round(h * 0.82)))
	percent.TextXAlignment, words.ZIndex, percent.ZIndex = Enum.TextXAlignment.Right, 5, 5
	PaperUI.fitWords(words, barW * 0.62)
	local s = Gift.pieces.star
	local star = image(holder, "Star", Assets.dailygift.sheets[s.sheet], Vector2.new(s.rx, s.ry), Vector2.new(s.pw, s.ph), barW - h * 0.1, h * 0.5, h * 1.35, h * 1.35 * s.ph / s.pw, 6)
	star.AnchorPoint, star.Rotation = Vector2.new(0.5, 0.5), 10
end

-- What the bar shows: the chance (percent, written rounded down so it never says more than is true), the rarity's
-- colour and the words; `hide` leaves the number out.
function ChanceBar.set(holder, chance, tier, text, hide)
	local room, fill = holder:GetAttribute("Room"), holder.Fill
	local w = math.max(holder.Size.Y.Offset * 0.6, room * math.clamp(chance / 100, 0, 1))
	fill.Size, fill.ImageColor3 = UDim2.fromOffset(w, fill.Size.Y.Offset), TINT[tier]
	fill.ImageRectSize = Vector2.new(CRAYON[2].X * w / room, CRAYON[2].Y) -- (uncovered, never squashed)
	local number = hide and "" or math.floor(chance + 1e-6) .. "%"
	if holder.Words.Text ~= text then holder.Words.Text = text end
	if holder.Percent.Text ~= number then holder.Percent.Text = number end
end

-- The bar alone, for something else to fill (ChanceBar.set), its end left to the caller: the first match's "Win a new weapon!" (FirstVisit).
function ChanceBar.plain(parent, name, w, h)
	local holder = Instance.new("Frame")
	holder.Name, holder.Parent = name, parent
	build(holder, w, h)
	holder.Star:Destroy()
	return holder
end

function ChanceBar.words(chest) return Looks.chanceName(chest.id) .. " chance" end

-- Draws (or, with the Hangar's widgets, keeps up to date) the bar of `chest` at the player's `misses`; nil for a chest
-- that always gives its best.
function ChanceBar.draw(ui, parent, name, chest, misses, x, y, w, h)
	local chance, tier = Looks.chestChance(chest.id, misses)
	if not chance then return nil end
	local holder, fresh
	if ui.instance then holder, fresh = ui.instance(parent, name, "Frame")
	else
		holder, fresh = Instance.new("Frame"), true
		holder.Name, holder.Parent = name, parent
	end
	if fresh then build(holder, w, h) end
	holder.Position = UDim2.fromOffset(x, y)
	ChanceBar.set(holder, chance, tier, ChanceBar.words(chest))
	return holder
end

return ChanceBar
