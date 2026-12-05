-- Ranks you can see (Alan 2026-11-30, docs/decisions/2026-11-30-ranks-by-level.md): ten fold ranks, one per five levels,
-- shown as a cut-paper badge before a pilot's name; prestige shows as gold stars along the badge's foot.
local UIAssets = require(script.Parent.UIAssets)
local Ranks = {}

Ranks.NAMES = { "Creased", "Folded", "Dart", "Glider", "Swift", "Hawk", "Falcon", "Eagle", "Thunderbird", "Phoenix" }
-- Each badge's main colour, for the rank word in Roblox's chat (measured off the badges, dark greens and purples
-- lifted so they read on the dark chat window).
Ranks.COLOURS = { "E4E4E4", "FCE4E4", "6CC46C", "CCFC84", "3C9CE4", "9CE4FC", "B070E0", "CCB4FC", "FCCC3C", "FC7C1C" }

-- Levels 1-4 Creased, 5-9 Folded ... 45-50 Phoenix.
function Ranks.of(level)
	return math.clamp(math.floor(level or 1) // 5 + 1, 1, #Ranks.NAMES)
end
function Ranks.name(level) return Ranks.NAMES[Ranks.of(level)] end
-- True on the level that starts a new rank (5, 10 ... 45).
function Ranks.isRankUp(level) return level ~= nil and level > 1 and Ranks.of(level) ~= Ranks.of(level - 1) end
-- The next rank's name and how many levels away it is; nil at Phoenix.
function Ranks.next(level)
	local index = Ranks.of(level)
	if index >= #Ranks.NAMES then return nil end
	return Ranks.NAMES[index + 1], index * 5 - math.floor(level or 1)
end

-- A pilot's level and prestige: a player's own Level and Prestige attributes (ProfileRuntime sets them), a bot's from its
-- skill (FlightService:add sets p.level and p.prestige).
function Ranks.pilot(p)
	local player = p and p.player
	if typeof(player) == "Instance" then return player:GetAttribute("Level") or 1, player:GetAttribute("Prestige") or 0 end
	return p and p.level or 1, p and p.prestige or 0
end

-- Bots wear a rank from their skill (Alan 2026-11-30, "spread, like real players"): rookies 1-14, veterans 10-34, aces
-- 30-50 and one ace in four has 1-2 prestige stars. Same seed, same rank, so a bot keeps it all match.
local BOT_LEVELS = { rookie = { 1, 14 }, experienced = { 10, 34 }, ace = { 30, 50 } }
function Ranks.botLevel(tier, seed)
	local span = BOT_LEVELS[tier] or BOT_LEVELS.rookie
	local random = Random.new(seed)
	local level = random:NextInteger(span[1], span[2])
	-- ponytail: no prestige stars until prestige comes in Update 1 (Alan 2026-12-04); aces drew 1-2 here before.
	return level, 0
end

-- The badge picture for a level, with one gold star per prestige along its foot. Sized by scale: the caller sets
-- Size/Position. ponytail: stars squeeze closer past three so ten still fit under the badge.
function Ranks.badge(level, prestige)
	local badge = Instance.new("ImageLabel")
	badge.Name, badge.BackgroundTransparency, badge.ScaleType = "RankBadge", 1, Enum.ScaleType.Fit
	return Ranks.set(badge, level, prestige)
end
-- Show a level's badge and prestige stars on a badge made by Ranks.badge.
function Ranks.set(badge, level, prestige)
	badge.Image = UIAssets.ranks[Ranks.of(level)]
	Ranks.stars(badge, prestige)
	return badge
end
function Ranks.stars(badge, prestige)
	for _, old in badge:GetChildren() do if old.Name == "PrestigeStar" then old:Destroy() end end
	local count = math.clamp(math.floor(prestige or 0), 0, 10)
	local size, room = 0.46, 1.1
	local step = count > 1 and math.min(0.34, (room - size) / (count - 1)) or 0
	for i = 1, count do
		local star = Instance.new("ImageLabel")
		star.Name, star.BackgroundTransparency, star.Image = "PrestigeStar", 1, UIAssets.results.goldStar
		star.AnchorPoint, star.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(size, size)
		star.Position = UDim2.fromScale(0.5 + (i - (count + 1) / 2) * step, 0.92)
		star.ZIndex = badge.ZIndex + 1
		star.Parent = badge
	end
end

return Ranks
