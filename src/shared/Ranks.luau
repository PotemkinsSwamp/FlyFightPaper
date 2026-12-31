-- Ranks you can see: ten fold ranks by Rank Points (Alan 2026-12-31, shared/RankPoints; by level until then), shown as a
-- cut-paper badge before a pilot's name; prestige shows as gold stars along the badge's foot. A rank is 1 to 10.
local UIAssets = require(script.Parent.UIAssets)
local Ranks = {}

Ranks.NAMES = { "Creased", "Folded", "Dart", "Glider", "Swift", "Hawk", "Falcon", "Eagle", "Thunderbird", "Phoenix" }
-- Each badge's main colour, for the rank word in Roblox's chat (measured off the badges, dark greens and purples
-- lifted so they read on the dark chat window).
Ranks.COLOURS = { "E4E4E4", "FCE4E4", "6CC46C", "CCFC84", "3C9CE4", "9CE4FC", "B070E0", "CCB4FC", "FCCC3C", "FC7C1C" }

local function index(rank) return math.clamp(math.floor(rank or 1), 1, #Ranks.NAMES) end
function Ranks.name(rank) return Ranks.NAMES[index(rank)] end

-- A pilot's level, prestige and rank: a player's own Level, Prestige and Rank attributes (ProfileRuntime sets them), a
-- bot's from its skill (FlightService:add sets p.level, p.prestige and p.rank).
function Ranks.pilot(p)
	local player = p and p.player
	if typeof(player) == "Instance" then return player:GetAttribute("Level") or 1, player:GetAttribute("Prestige") or 0, player:GetAttribute("Rank") or 1 end
	return p and p.level or 1, p and p.prestige or 0, p and p.rank or 1
end

-- Bots wear a level from their skill (Alan 2026-11-30, "spread, like real players"): rookies 1-14, veterans 10-34, aces
-- 30-50 and one ace in four has 1-2 prestige stars. Same seed, same level, so a bot keeps it all match.
local BOT_LEVELS = { rookie = { 1, 14 }, experienced = { 10, 34 }, ace = { 30, 50 } }
function Ranks.botLevel(tier, seed)
	local span = BOT_LEVELS[tier] or BOT_LEVELS.rookie
	local random = Random.new(seed)
	local level = random:NextInteger(span[1], span[2])
	-- ponytail: no prestige stars until prestige comes in Update 1 (Alan 2026-12-04); aces drew 1-2 here before.
	return level, 0
end

-- Their rank sits around the skill's strength on the points scale (rookie 0, regular 200, veteran 400, ace 600).
local BOT_RANKS = { rookie = { 1, 2 }, regular = { 2, 4 }, experienced = { 4, 6 }, ace = { 6, 8 } }
function Ranks.botRank(tier, seed)
	local span = BOT_RANKS[tier] or BOT_RANKS.rookie
	return Random.new(seed):NextInteger(span[1], span[2])
end

-- The badge picture for a rank, with one gold star per prestige along its foot. Sized by scale: the caller sets
-- Size/Position. ponytail: stars squeeze closer past three so ten still fit under the badge.
function Ranks.badge(rank, prestige)
	local badge = Instance.new("ImageLabel")
	badge.Name, badge.BackgroundTransparency, badge.ScaleType = "RankBadge", 1, Enum.ScaleType.Fit
	return Ranks.set(badge, rank, prestige)
end
-- Show a rank's badge and prestige stars on a badge made by Ranks.badge.
function Ranks.set(badge, rank, prestige)
	badge.Image = UIAssets.ranks[index(rank)]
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
