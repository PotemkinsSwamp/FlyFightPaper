-- The main menu's quick profile card, the "student ID card" (Alan 2026-12-04, docs/decisions/2026-12-04-quick-profile-card.md):
-- blue torn card, the player's head shot on a sky in a photo frame held by a paper clip, the name and rank cut out of
-- cream paper round their letters, the level panel with a three-layer XP bar, four stat squares and "My profile".
-- Places are preview.py's (.planning/profile-sheet/, 2x game size, from the card's top-left); P halves them.
-- Sheet pieces: assets/ui/profile/ready/ProfileCardLayout.txt (shadowed pieces carry 18 px of shadow room each side).
local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local UIAssets = require(Root.Shared.UIAssets)
local Economy = require(Root.Shared.EconomyRules)
local EconomyConfig = require(Root.Generated.Economy)
local Ranks = require(Root.Shared.Ranks)
local PaperUI = require(script.Parent.PaperUI)
local LevelBar = require(script.Parent.LevelBar)
local GiftLayout = require(script.Parent.GiftCalendarLayout)
local Art = UIAssets.profile

local ProfileCard = {}
-- Drawn 15% bigger than the preview's game size (Alan 2026-12-04: the board had too much empty space).
ProfileCard.SCALE = 1.15
-- The card ends under the stats (no "My profile" strip until the profile page comes with prestige in an update, Alan
-- 2026-12-04): CARD_H in preview pixels, the picture's plain middle rows squeezed to fit (its torn ends keep their shape).
local CARD_H = 894
ProfileCard.W, ProfileCard.H = 380 * ProfileCard.SCALE, CARD_H / 2 * ProfileCard.SCALE -- the card's paper on the board

local SHEETS = { card = Art.card, pieces1 = Art.pieces1, pieces2 = Art.pieces2 }
local PIECES = { -- name = { sheet, x, y, w, h } (ProfileCardLayout.txt)
	card = { "card", 0, 0, 796, 1019 }, photoFrame = { "pieces1", 0, 0, 302, 315 }, sky = { "pieces1", 308, 0, 236, 234 },
	levelPanel = { "pieces1", 0, 321, 726, 219 }, stat3 = { "pieces1", 0, 546, 376, 158 }, stat4 = { "pieces1", 382, 546, 376, 157 },
	stat1 = { "pieces1", 0, 710, 376, 156 }, stat2 = { "pieces1", 382, 710, 376, 153 }, 
	clipBack = { "pieces1", 572, 872, 73, 120 }, clipFront = { "pieces1", 651, 872, 73, 120 },
	iconDowned = { "pieces1", 730, 872, 124, 111 }, iconFlag = { "pieces1", 860, 872, 100, 100 },
	barEmpty = { "pieces2", 0, 0, 676, 98 }, barOutline = { "pieces2", 0, 104, 640, 62 }, barFill = { "pieces2", 0, 172, 626, 59 },
}
local PAD = 18 -- shadow room
local CREAM, RIM, SHADE = Color3.fromRGB(250, 243, 228), Color3.fromRGB(222, 204, 176), Color3.fromRGB(40, 28, 18)

local function P(v) return v / 2 end
-- A preview word size as the game's TextSize: Roblox sizes Kalam by its whole line (1.594 times the letters' size in
-- the preview's font file; "Pilotkid" measured 207 wide at 100 against 330).
local function T(v) return v / 2 * 1.594 end

-- A sheet piece with its top-left at preview (x, y); w, h default to its own size. Shadowed pieces are given where
-- their paper starts (the shadow room is added round it), as preview.py's put() does.
local function piece(parent, name, x, y, w, h, shadowed)
	local at = PIECES[name]
	local pad = shadowed and PAD or 0
	local label = PaperUI.image(parent, name, SHEETS[at[1]], P(x - pad), P(y - pad), P(w or at[4]), P(h or at[5]))
	label.ImageRectOffset, label.ImageRectSize, label.ScaleType = Vector2.new(at[2], at[3]), Vector2.new(at[4], at[5]), Enum.ScaleType.Stretch
	return label
end

-- One stat square at preview (sx, sy): its torn plate, the picture at the left, the number big over its label in the
-- room right of it. `alone` (not on the card): the number and label a little smaller and higher, clear of the paper's torn edges.
-- Returns the number's label.
local SQ_W, SQ_H = 340, 145
local PAPER_STAT = { "paper", 27, 540, "stat1", UIAssets.shop.iconPaperSmall, 118, 626 / 476, "Paper" }
local TOKEN_STAT = { "tokens", 27, 540, "stat2", "", 106, 1, "Tokens" }
local function statSquare(card, sx, sy, plate, icon, iw, shape, label, phoneLabel, alone)
	piece(card, plate, sx, sy, 376, SQ_H + 2 * PAD, true)
	local ih = iw / shape
	if PIECES[icon] then piece(card, icon, sx + 12, sy + (SQ_H - ih) / 2, iw, ih)
	else PaperUI.image(card, "Icon", icon, P(sx + 12), P(sy + (SQ_H - ih) / 2), P(iw), P(ih)) end
	local left, right = sx + 12 + iw + 4, sx + SQ_W - 10
	local number = PaperUI.loud(PaperUI.words(card, "Number", "", P(left), P(sy + (alone and 9 or 10)), P(right - left), P(76), T(alone and 55 or 72)))
	number.TextXAlignment = Enum.TextXAlignment.Center
	PaperUI.fitWords(number, P(right - left))
	local words = PaperUI.ink(card, "Label", label, P(left), P(sy + (alone and 77 or 84)), P(right - left), P(SQ_H - 92), T(36))
	PaperUI.fitWords(words, P(right - left))
	PaperUI.phone(words, { TextSize = alone and 30 or 35, Text = phoneLabel or label })
	return number
end
-- The Paper square on its own, for other screens (Customize's top right, Alan 2026-12-14: spot A), `w` wide with its top
-- left at (0, 0) of `holder`: laid on a second torn paper, bigger, blue and a little turned, each with a soft shadow
-- (Alan 2026-12-15: no pin, no tape, "just put another piece of paper under it and apply layering effects").
-- Returns set(amount). tokens: the same square for your upgrade tokens.
local UNDER = GiftLayout.pieces.torn8 -- a whole torn plate from the Gift Calendar's sheet
local UNDER_TINT = Color3.fromRGB(96, 176, 255) -- (over its cream: the profile card's sky blue)
local function softShadow(image, depth) -- three faint copies stepping out, so the edge is soft (as DailyGiftScreen's)
	for i = 1, 3 do
		local copy = image:Clone()
		copy.Name, copy.ImageColor3, copy.ImageTransparency = image.Name .. "Shadow", Color3.new(0, 0, 0), 0.84
		copy.Position += UDim2.fromOffset(depth * i / 3 * 0.7, depth * i / 3)
		copy.ZIndex, copy.Parent = image.ZIndex, image.Parent
	end
	image.ZIndex += 1
end
ProfileCard.PAPER_SHAPE = SQ_W / SQ_H
function ProfileCard.paperSquare(holder, w, tokens)
	local square = Instance.new("Frame")
	square.Name, square.BackgroundTransparency, square.Size, square.Parent = "PaperSquare", 1, UDim2.fromOffset(P(SQ_W), P(SQ_H)), holder
	local grow = Instance.new("UIScale")
	grow.Scale, grow.Parent = w / P(SQ_W), square
	local underW = P(SQ_W) * 1.17
	local underH = underW * UNDER.h / UNDER.w
	local under = PaperUI.image(square, "Under", UIAssets.dailygift.sheets[UNDER.sheet], (P(SQ_W) - underW) / 2, (P(SQ_H) - underH) / 2 + 1, underW, underH, -2.5)
	under.ImageRectOffset, under.ImageRectSize = Vector2.new(UNDER.rx, UNDER.ry), Vector2.new(UNDER.pw, UNDER.ph)
	under.ScaleType, under.ImageColor3, under.ZIndex = Enum.ScaleType.Stretch, UNDER_TINT, 0
	softShadow(under, 5)
	local top = Instance.new("Frame")
	top.Name, top.BackgroundTransparency, top.Size, top.ZIndex, top.Parent = "Top", 1, UDim2.fromScale(1, 1), 3, square
	local plate, icon, iw, shape, label = table.unpack(tokens and TOKEN_STAT or PAPER_STAT, 4)
	local number = statSquare(top, 0, 0, plate, icon, iw, shape, label, nil, true)
	if tokens then require(script.Parent.TokenBadge).fill(top.Icon) end
	return function(amount)
		number.Text = PaperUI.commas(amount)
		if tokens then top.Label.Text = amount == 1 and "Token" or "Tokens" end
	end
end
-- A name cut out of cream paper round its letters (no plate): the letters' thick cream outline, a cream band filling
-- the dips between them (running on to the left behind a badge by reachLeft), a darker rim, a soft shadow, ink letters
-- on top. Everything follows the text, so it works for any name. Returns the holder; set(text) fits it into `room`.
local function cutout(parent, name, size, thick, band, reachLeft)
	local holder = Instance.new("Frame")
	holder.Name, holder.BackgroundTransparency, holder.AnchorPoint = name, 1, Vector2.new(0.5, 0.5)
	holder.Parent = parent
	local layers = {}
	local function layer(colour, stroke, dx, dy, transparency)
		local bandFrame = Instance.new("Frame")
		bandFrame.Name, bandFrame.BackgroundColor3, bandFrame.BackgroundTransparency, bandFrame.BorderSizePixel = "Band", colour, transparency, 0
		bandFrame.AnchorPoint, bandFrame.Parent = Vector2.new(0, 0.5), holder
		Instance.new("UICorner").Parent = bandFrame
		local text = Instance.new("TextLabel")
		text.Name, text.BackgroundTransparency, text.Size = "Letters", 1, UDim2.fromScale(1, 1)
		text.Position, text.FontFace, text.TextColor3, text.TextTransparency = UDim2.fromOffset(dx, dy), PaperUI.font, colour, transparency
		text.Parent = holder
		local edge = Instance.new("UIStroke")
		edge.Color, edge.LineJoinMode, edge.Transparency, edge.Parent = colour, Enum.LineJoinMode.Round, transparency, text
		table.insert(layers, { band = bandFrame, text = text, edge = edge, stroke = stroke, dx = dx, dy = dy })
	end
	layer(SHADE, 1, 2, 2.5, 0.55) -- shadow
	layer(RIM, 1.12, 0, 0, 0) -- rim: a little wider than the cream
	layer(CREAM, 1, 0, 0, 0)
	layer(PaperUI.INK, 0, 0, 0, 0) -- the letters (a thin ink stroke, set below)
	layers[#layers].band.Visible = false
	local self = { holder = holder, size = size }
	function self.set(text, room, done)
		task.spawn(function()
			local params = Instance.new("GetTextBoundsParams")
			params.Text, params.Font, params.Size, params.Width = text, PaperUI.font, size, 100000
			local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
			local s = size
			local h = s * 0.508 -- the letters' own height (Kalam Bold, measured)
			if ok and bounds.X + h * 0.7 > room then s = math.floor(size * room / (bounds.X + h * 0.7)) end
			local w = ok and bounds.X * s / size or room
			h = s * 0.508
			self.size, self.width = s, w + h * 0.7
			holder.Size = UDim2.fromOffset(w + h * 0.7 + reachLeft, s * 1.4)
			for i, l in layers do
				l.text.Text, l.text.TextSize = text, s
				l.text.Position = UDim2.fromOffset(l.dx + reachLeft / 2, l.dy)
				l.edge.Thickness = i == #layers and math.max(1, s * 0.035) or h * thick * l.stroke
				l.band.Size = UDim2.fromOffset(w + h * 0.7 * l.stroke + reachLeft, h * (0.78 + 2 * band) * (i == 2 and 1.06 or 1))
				l.band.Position = UDim2.new(0, l.dx - (l.band.Size.X.Offset - w - h * 0.7 - reachLeft) / 2, 0.5, l.dy + s * 0.06)
				l.band:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, h * 0.3)
			end
			if done then done() end
		end)
	end
	return self
end

-- parent: the menu sheet; x, y: the card's top-left on it.
function ProfileCard.new(parent, x, y)
	local card = Instance.new("Frame")
	card.Name, card.BackgroundTransparency, card.Size = "ProfileCard", 1, UDim2.fromOffset(380, CARD_H / 2)
	card.AnchorPoint, card.Position = Vector2.new(0.5, 0.5), UDim2.fromOffset(x + ProfileCard.W / 2, y + ProfileCard.H / 2)
	card.Parent = parent
	local grow = Instance.new("UIScale")
	grow.Scale, grow.Parent = ProfileCard.SCALE, card
	-- The clip's short leg behind the card, the rest in front of the photo (Alan 2026-12-04).
	local CLIP_X, CLIP_Y = 62, -12
	piece(card, "clipBack", CLIP_X, CLIP_Y)
	-- The card in two crops of its picture: the top down to SEAM and the bottom, so the paper ends under the stats with
	-- both torn ends whole (a 9-slice drew it narrower, Alan 2026-12-04). The seam is in the plain blue under the level panel.
	local SEAM, FULL = 450, 1019
	local cutRows = FULL - (CARD_H + 2 * PAD)
	piece(card, "card", 0, 0, nil, SEAM, true).ImageRectSize = Vector2.new(796, SEAM)
	local bottom = piece(card, "card", 0, SEAM, nil, FULL - SEAM - cutRows, true)
	bottom.ImageRectOffset, bottom.ImageRectSize = Vector2.new(0, SEAM + cutRows), Vector2.new(796, FULL - SEAM - cutRows)
	-- Photo: the sky fills the window and runs under the frame; the player's head shot on it; the frame; the clip.
	local WIN_X, WIN_Y, WIN_W, WIN_H = 83, 79, 185, 183
	piece(card, "sky", WIN_X - 20, WIN_Y - 20, WIN_W + 40, WIN_H + 40)
	-- (sat 16% low, so the shoulders run on behind the frame's bottom edge: no sky gap under them, Alan 2026-12-04)
	local face = PaperUI.image(card, "Face", "", P(WIN_X), P(WIN_Y + WIN_H * 0.16), P(WIN_W), P(WIN_H))
	piece(card, "photoFrame", 40, 33, nil, nil, true)
	piece(card, "clipFront", CLIP_X, CLIP_Y)
	-- Name and rank in the room right of the photo (x 322-722), the rank's badge and name centred together.
	local AREA_L, AREA_R = 322, 722
	local nameCut = cutout(card, "Name", T(100), 0.2, 0, 0)
	nameCut.holder.Position = UDim2.fromOffset(P((AREA_L + AREA_R) / 2), P(104))
	local BADGE, GAP = P(160), P(-8)
	local rankRow = Instance.new("Frame")
	rankRow.Name, rankRow.BackgroundTransparency, rankRow.AnchorPoint = "Rank", 1, Vector2.new(0.5, 0.5)
	rankRow.Position, rankRow.Parent = UDim2.fromOffset(P((AREA_L + AREA_R) / 2), P(244)), card
	local rankCut = cutout(rankRow, "RankName", T(92), 0.3, 0.22, BADGE * 0.55)
	rankCut.holder.AnchorPoint = Vector2.new(1, 0.5)
	local badge = Ranks.badge(1, 0)
	badge.Size, badge.AnchorPoint, badge.Position, badge.Parent = UDim2.fromOffset(BADGE, BADGE), Vector2.new(0, 0.5), UDim2.new(0, 0, 0.5, -2), rankRow
	-- Level panel: Level and XP, the bar in three layers (cream inside, green crayon by XP share, black outline on top).
	piece(card, "levelPanel", 22, 300, 726, 241) -- (drawn 10% taller, as in the preview)
	local level = PaperUI.ink(card, "Level", "", P(66), P(328), P(264), P(66), T(58), Enum.TextXAlignment.Left)
	local xp = PaperUI.ink(card, "XP", "", P(360), P(332), P(345), P(62), T(46), Enum.TextXAlignment.Right)
	piece(card, "barEmpty", 63, 397, nil, nil, true)
	local fillClip = Instance.new("Frame")
	fillClip.Name, fillClip.BackgroundTransparency, fillClip.ClipsDescendants = "XPFill", 1, true
	fillClip.Position, fillClip.Size, fillClip.Parent = UDim2.fromOffset(P(70), P(399)), UDim2.fromOffset(0, P(59)), card
	local fill = piece(fillClip, "barFill", 0, 0)
	fill.AnchorPoint, fill.Position = Vector2.zero, UDim2.fromOffset(0, 0) -- (left-pinned, so the clip uncovers it, never squashes it)
	piece(card, "barOutline", 63, 397)
	local nextLine = PaperUI.ink(card, "Next", "", P(66), P(466), P(639), P(54), T(44), Enum.TextXAlignment.Left)
	PaperUI.fitWords(nextLine, P(639))
	-- The four stats: picture at the left, the number big over its label in the room right of it. On a phone the labels
	-- grow to the skin names' size (Alan 2026-12-14: 10-11 points there), and "Planes downed", too long for its square at
	-- that size, says "Folds" (the game's own word for downing a plane).
	local numbers = {}
	for _, s in {
		PAPER_STAT,
		{ "downed", 387, 540, "stat2", "iconDowned", 96, 124 / 111, "Planes downed", "Folds" },
		{ "wins", 27, 704, "stat3", UIAssets.results.goldStar, 108, 152 / 142, "Wins" },
		{ "matches", 387, 704, "stat4", "iconFlag", 92, 1, "Matches" },
	} do
		numbers[s[1]] = statSquare(card, s[2], s[3], table.unpack(s, 4))
	end
	-- One pin holds the card to the board.
	PaperUI.image(card, "PinTop", UIAssets.hud.pinBlue, P(365), P(-22), P(52), P(52))

	local self = { frame = card }
	local player = Players.LocalPlayer
	task.spawn(function()
		local ok, id = pcall(Players.GetUserThumbnailAsync, Players, math.max(player.UserId, 1), Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
		if ok then face.Image = id end
	end)
	nameCut.set(player.DisplayName, P(AREA_R - AREA_L))
	local shownRank
	function self.update(profile)
		local s = profile and profile.statistics or {}
		numbers.paper.Text = tostring(player:GetAttribute("Paper") or 0)
		numbers.downed.Text, numbers.wins.Text, numbers.matches.Text = tostring(s.eliminations or 0), tostring(s.wins or 0), tostring(s.matches or 0)
		local prestige = player:GetAttribute("Prestige") or 0
		local at, into, need = Economy.levelForXP(math.max(0, math.floor((profile and profile.xp or 0) * 1000)))
		at = at or 1
		local capped = at == EconomyConfig.level_cap
		level.Text = "Level " .. at
		xp.Text = capped and "max level" or string.format("%d / %d XP", (into or 0) // 1000, (need or 0) // 1000)
		fillClip.Size = UDim2.fromOffset(P(626) * (capped and 1 or need and need > 0 and math.clamp(into / need, 0, 1) or 0), P(59))
		local part = LevelBar.nextUnlock(at)
		nextLine.Text = part and string.format("Next: %s at level %d", part.name, part.min_level)
			or "Everything unlocked!"
		Ranks.set(badge, at, prestige)
		local rank = Ranks.name(at)
		if rank ~= shownRank then
			shownRank = rank
			-- badge + rank name centred together in the room right of the photo
			rankCut.set(rank, P(AREA_R - AREA_L) - BADGE - GAP, function()
				rankRow.Size = UDim2.fromOffset(BADGE + GAP + rankCut.width, BADGE)
				rankCut.holder.Position = UDim2.fromScale(1, 0.5)
			end)
		end
	end
	return self
end

return ProfileCard
