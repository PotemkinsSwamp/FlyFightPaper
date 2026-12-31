-- Your level, a crayon XP bar filled to how far you are into it, and the next thing you unlock. Used on the results
-- card, the main menu board and the hangar (Alan 2026-10-17). `t` is the text size; stacked it is about t * 4.4 tall
-- (level and XP count, the bar, then the next unlock); inline it is one row t * 1.6 tall.
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Art = require(Root.Shared.UIAssets).results
local Economy = require(Root.Shared.EconomyRules)
local LEVEL_CAP = require(Root.Generated.Economy).level_cap
local PER_RANK = require(Root.Generated.Gameplay).ranks.per_rank
local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
local PaperUI = require(script.Parent.PaperUI)
local Ranks = require(Root.Shared.Ranks)
local Upgrades = require(Root.Shared.PartUpgrades)

local LevelBar = {}

-- The cheapest gun or booster unlocked at the next level above yours.
local function nextUnlock(level)
	local best
	local function consider(part)
		if part.min_level > level and (not best or part.min_level < best.min_level or part.min_level == best.min_level and part.paper_price < best.paper_price) then best = part end
	end
	for _, list in { Catalog.weapons, Catalog.utilities } do for _, part in list do consider(part) end end
	for _, list in Catalog.structuresBySlot do for _, part in list do consider(part) end end
	return best
end
LevelBar.nextPart = nextUnlock
-- "Next: Staple Burst Gun at level 3"; or the next token or condition, whichever comes first.
function LevelBar.nextLine(level)
	local part = nextUnlock(level)
	local words, at = Upgrades.nextAt(level)
	if part and part.min_level <= (at or math.huge) then words, at = part.name, part.min_level end
	return words and string.format("Next: %s at level %d", words, at) or "Everything unlocked!"
end

-- rankGoal: the last line names the next rank ("40 points to Glider", the report card) instead of the next unlock.
function LevelBar.new(parent, x, y, w, t, inline, rankGoal)
	local words = PaperUI.words
	local barX, barY, barW, barH = x, y + t * 1.3, w, t * 1.7
	local level = words(parent, "Level", "", x, y, w * 0.45, t * 1.2, t * 1.1)
	local count = words(parent, "XPCount", "", x + w * 0.4, y, w * 0.6, t * 1.2, t * 0.85)
	local unlock = words(parent, "NextUnlock", "", x, y + t * 3.2, w, t * 1.2, t * 0.85)
	if inline then
		barX, barY, barW, barH = x + t * 4.4, y, w * 0.35, t * 1.6
		level.Size = UDim2.fromOffset(t * 4.4, barH)
		count.Visible = false
		unlock.Position, unlock.Size = UDim2.fromOffset(barX + barW + t * 0.6, y), UDim2.fromOffset(w - barW - t * 5, barH)
	end
	count.TextXAlignment, unlock.TextTruncate = Enum.TextXAlignment.Right, Enum.TextTruncate.AtEnd
	-- Your rank badge just after "Level 12" (shared/Ranks; Alan saw it on the stats card 2026-11-30): the level's words
	-- size to their text so the badge follows them.
	level.AutomaticSize, level.Size = Enum.AutomaticSize.X, UDim2.fromOffset(0, level.Size.Y.Offset)
	local badge = Ranks.badge(1, 0)
	badge.AnchorPoint, badge.Position, badge.Size = Vector2.new(0, 0.5), UDim2.new(1, t * 0.35, 0.5, t * 0.1), UDim2.fromOffset(t * 1.6, t * 1.6)
	badge.Parent = level
	-- The frame keeps its own long thin shape (its picture is 799 x 79), centred where the bar was laid out.
	local thin = math.min(barH, barW * 79 / 799)
	barY, barH = barY + (barH - thin) / 2, thin
	local frame = PaperUI.image(parent, "XPFrame", Art.xpFrame, barX, barY, barW, barH)
	frame.ScaleType = Enum.ScaleType.Stretch
	local fillW, fillH = barW - barW * 0.04, barH * 0.66
	local fill = PaperUI.image(parent, "XPFill", Art.xpFill, barX + barW * 0.02, barY + barH * 0.17, fillW, fillH)
	fill.ScaleType, fill.AnchorPoint = Enum.ScaleType.Stretch, Vector2.new(0, 0.5) -- drawn over the frame (made after it), inside its rim
	fill.Position = UDim2.fromOffset(barX + barW * 0.02, barY + barH / 2)

	-- Prestige rank: a gold star stuck on the end of the bar with the rank on it (hidden at rank 0).
	local star = PaperUI.image(parent, "PrestigeStar", Art.goldStar, barX + barW - t * 1.3, barY - t * 0.45, t * 2.6, t * 2.6, 8)
	local rank = PaperUI.words(star, "Rank", "", 0, 0, 0, 0, t * 1.3)
	rank.Size, rank.Position, rank.TextXAlignment = UDim2.fromScale(1, 1), UDim2.fromScale(0, 0.08), Enum.TextXAlignment.Center
	local edge = Instance.new("UIStroke") -- a white edge keeps the number readable on the gold
	edge.Color, edge.Thickness, edge.Parent = Color3.new(1, 1, 1), 2, rank

	local self = { pieces = { level, count, unlock, frame, fill, star } }
	local ranked = false
	-- xp: whole XP points (the profile's `xp`). The prestige rank comes from the player's Prestige attribute.
	function self.set(xp)
		local prestige = game.Players.LocalPlayer:GetAttribute("Prestige") or 0
		ranked = prestige > 0
		star.Visible, rank.Text = ranked and frame.Visible, tostring(prestige)
		local at, into, need = Economy.levelForXP(math.max(0, math.floor(xp * 1000)))
		at = at or 1
		local capped = at == LEVEL_CAP
		level.Text = "Level " .. at
		local place = game.Players.LocalPlayer:GetAttribute("Rank") or 1
		Ranks.set(badge, place, prestige)
		count.Text = capped and "max level" or string.format("%d / %d XP", (into or 0) // 1000, (need or 0) // 1000)
		fill.Size = UDim2.fromOffset(fillW * (capped and 1 or need and need > 0 and math.clamp(into / need, 0, 1) or 0), fillH)
		unlock.Text = LevelBar.nextLine(at)
		local nextRank = Ranks.NAMES[place + 1] -- (nil at Phoenix)
		if rankGoal and nextRank then
			local gap = place * PER_RANK - (game.Players.LocalPlayer:GetAttribute("RankPoints") or 0)
			unlock.Text = string.format("%d point%s to %s", gap, gap == 1 and "" or "s", nextRank)
		end
	end
	function self.show(on) for _, piece in self.pieces do piece.Visible = on and (piece ~= count or not inline) and (piece ~= star or ranked) end end
	return self
end

return LevelBar
