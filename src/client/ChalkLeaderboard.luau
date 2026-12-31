-- The leaderboard written on the classroom chalkboard (Alan 2026-12-20,
-- docs/decisions/2026-12-20-chalkboard-leaderboard-and-live-balance.md; the approved picture is
-- .planning/chalkboard-board/concept-c-near.png): "TOP PILOTS" over four chalk columns, WINS (yellow, star), FOLDS
-- (pink, plane), RANK (green, medal: the rank badge itself) and DUELS won (light blue, two planes nose to nose; Alan 2026-12-31), each with the top 5 (place, a pinned photo,
-- name, number; first place a little bigger) and, under a line, your own place and number, drawn on your screen only.
-- Every word is written by hand, letter by letter, and every line bends a little, as chalk does; they are a SurfaceGui on
-- the board. The photos and their pins are real parts; an empty row shows a grey silhouette, no name and 0.
-- Written three times over, and BoardDetail shows the one its size on screen needs (Alan 2026-12-21: "a low resolution
-- version that gets sharper as they get close"): NEAR has every chalk streak and smudge, MIDDLE the same letters without
-- them, FAR whole words. A board costs the same at any distance and behind walls (docs/research/WHERE-A-FRAME-GOES-2026-12-21.md).
-- Drawn on every part tagged "ChalkLeaderboard" (the classroom's writing face: tools/chalkboard_bigger.lua; a later
-- map's chalkboard gets the same tag), on the part's Back face, laid out for a 952 x 317 board and scaled to fit.
-- Rows come from the server's workspace attribute TopPilots and your own place from your <name>Place attributes
-- (server/Leaderboards). Numbers and places: shared/TopPilots.
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local TopPilots = require(Root.Shared.TopPilots)
local Ranks = require(Root.Shared.Ranks)
local BoardDetail = require(script.Parent.BoardDetail)
local breathe = require(script.Parent.Breathe) -- (2,800 pieces: built at once it froze the match 60 to 100 ms as a small map went up)

local ChalkLeaderboard = {}

local DESIGN = Vector2.new(952, 317) -- the layout's board, in its own units (studs on the classroom's board)
local PX = 2 -- canvas pixels a unit (the title stays under TextSize's 100-pixel ceiling)
local WHITE = Color3.fromRGB(244, 242, 232)
local COLUMNS = { -- the store, its word and its chalk colour, left to right
	{ name = "Wins", word = "WINS", color = Color3.fromRGB(250, 222, 92), icon = "star" },
	{ name = "Folds", word = "FOLDS", color = Color3.fromRGB(248, 152, 192), icon = "plane" },
	{ name = "HighestLevel", word = "RANK", color = Color3.fromRGB(164, 230, 124), icon = "medal", rank = true }, -- (ordered by level: ranks go by level)
	{ name = "DuelWins", word = "DUELS", color = Color3.fromRGB(142, 210, 246), icon = "duel" },
}
local MARGIN, GAP = 22, 16 -- units: the board's edge to a column, between columns
local COLUMN_W = (DESIGN.X - 2 * MARGIN - 3 * GAP) / 4
local TITLE = { y = 2, h = 50, text = 46 } -- units
local HEADER = { y = 54, h = 32 }
local ROWS = { 94, 132, 164, 196, 228 } -- each row's top; first place is taller
local ROW_H, FIRST_H = 32, 38
local LINE_Y, YOU = 266, { y = 272, h = 38 } -- the line over your own row, and your row's box
local TEXT, FIRST_TEXT, MIN_TEXT = 27, 31, 21 -- row lettering heights (units); a long name shrinks to MIN_TEXT, then "…"
local CHALK = 2 -- units: a chalk line's width
local NEAR, FAR = 1, 3 -- (2: MIDDLE)
local SHARP = { 28, 18, 0 } -- a version shows while a row's lettering stands at least this many screen pixels high
-- The plain versions carry the same amount of chalk as the full one (measured on captures at 600 studs, 2026-12-21): their
-- lines a little fainter for the streaks they leave out, their letters' edges a little heavier for the dust.
local WORN, DUSTY = 0.52, 0.07
local PIN = Color3.fromRGB(214, 46, 42)
local PHOTO_PAPER, PHOTO_BACK = Color3.fromRGB(246, 243, 236), Color3.fromRGB(196, 222, 240)
-- The game's own lettering (Kalam Bold, PaperUI.font), written in chalk (Alan 2026-12-20: "Why not just use the font we
-- use for everything else? And just make it look like it was written with chalk").
local WORD_FONT = require(script.Parent.PaperUI).font
local NAME_FONT = WORD_FONT
local SHADOW = Color3.fromRGB(150, 162, 176) -- an empty row's silhouette on its photo

local function headshot(id) return "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=150&h=150" end

-- Chalk is uneven: streaks of thinner and thicker chalk across a stroke or a word (a gradient of random fades).
local streaks = Random.new(20261220)
local function chalk(parent)
	local keys = {}
	for i = 0, 15 do table.insert(keys, NumberSequenceKeypoint.new(i / 15, streaks:NextNumber(0, 0.4))) end
	local g = Instance.new("UIGradient")
	g.Transparency, g.Rotation, g.Parent = NumberSequence.new(keys), streaks:NextNumber(60, 120), parent
end

-- Words written by hand in chalk: each letter its own label, a little turned, lifted and sized differently, so no two
-- letters sit like print. A word shrinks to fit its box down to `small`, then ends in "…". Returns set(text, size, small),
-- which gives the written width (units).
local advances = {} -- font and letter -> its width at 100 pixels
local function advance(font, letter)
	local key = font.Family .. font.Weight.Name .. letter
	if not advances[key] then
		local params = Instance.new("GetTextBoundsParams")
		params.Font, params.Size, params.Width, params.Text = font, 100, 100000, letter == " " and "n" or letter
		local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
		advances[key] = (ok and bounds.X or 50) * (letter == " " and 0.6 or 1)
	end
	return advances[key]
end
-- Every letter gets a soft chalk edge (heavier, as the game's loud words are) and a faint smudge of chalk dust behind it.
-- set's `wide` gives the box a new width. `boards`: the board's three versions, each written in its own detail.
local function writing(boards, font, color, x, y, w, h, align)
	local boxes = {}
	for i, board in boards do
		local box = Instance.new("Frame")
		box.BackgroundTransparency, box.Position, box.Size = 1, UDim2.fromOffset(x * PX, y * PX), UDim2.fromOffset(w * PX, h * PX)
		box.Parent, boxes[i] = board, box
	end
	-- One letter, or a whole word for the far version, `wide` across with its middle at (cx, cy).
	local function label(detail, text, size, cx, cy, wide, px, turned, clear)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency, l.Text, l.FontFace, l.TextColor3 = 1, text, font, color
		l.TextSize, l.Rotation, l.AnchorPoint = math.min(100, size), turned, Vector2.new(0.5, 0.5)
		l.Size, l.Position = UDim2.fromOffset(wide + px * 0.3, h * PX), UDim2.fromOffset(cx, cy)
		l.TextTransparency = clear
		local edge = Instance.new("UIStroke")
		edge.Color, edge.Thickness, edge.Transparency, edge.Parent = color, (if detail == NEAR then 0.05 else DUSTY) * px, 0.4, l
		if detail == NEAR then chalk(edge); chalk(l) end
		return l
	end
	local turn = 0 -- a newer set wins over one still measuring (measuring waits on the font)
	local written, writtenWide -- what stands on the board now, and its width: the same again is left as it is
	return function(text, size, small, wide)
		local key = table.concat({ text, size, small, wide or w }, "\0")
		if key == written then return writtenWide end
		written = nil
		turn += 1
		local mine, room = turn, (wide or w) * PX
		local letters, seed = {}, 7
		for _, code in utf8.codes(text) do
			table.insert(letters, utf8.char(code))
			seed = (seed * 31 + code) % 1000003
		end
		local function width(px)
			local total = 0
			for _, letter in letters do total += advance(font, letter) end
			return total * px / 100
		end
		local px = size * PX
		if width(px) > room then px = math.max(small * PX, px * room / width(px) * 0.999) end -- (a hair under: rounding)
		if width(px) > room then
			while #letters > 1 and width(px) + advance(font, "…") * px / 100 > room do table.remove(letters) end
			table.insert(letters, "…")
		end
		advance(font, "…")
		breathe()
		if turn ~= mine then return 0 end
		for _, box in boxes do
			box:ClearAllChildren()
			box.Size = UDim2.fromOffset(room, h * PX)
		end
		local long = width(px)
		local at = align == "right" and room - long or align == "centre" and (room - long) / 2 or 0
		if #letters > 0 then label(FAR, table.concat(letters), px * 0.99, at + long / 2, h * PX / 2, long, px, 0, 0.06).Parent = boxes[FAR] end
		local hand = Random.new(seed)
		for _, letter in letters do
			local wide = advance(font, letter) * px / 100
			if letter ~= " " then
				local tall, turned = px * hand:NextNumber(0.92, 1.06), hand:NextNumber(-6, 6)
				local cx, cy = at + wide / 2, h * PX / 2 + hand:NextNumber(-0.06, 0.06) * px
				local clear = hand:NextNumber(0, 0.12)
				label(2, letter, tall, cx, cy, wide, px, turned, clear).Parent = boxes[2]
				local l = label(NEAR, letter, tall, cx, cy, wide, px, turned, clear)
				local dust = l:Clone() -- (behind, a little off: chalk rubs onto the board round each stroke)
				dust.TextTransparency, dust.ZIndex = 0.82, 0
				dust.Position += UDim2.fromOffset(hand:NextNumber(-0.03, 0.03) * px, hand:NextNumber(-0.03, 0.03) * px)
				dust.UIStroke.Thickness, dust.UIStroke.Transparency = 0.14 * px, 0.86
				dust.Parent, l.Parent = boxes[NEAR], boxes[NEAR]
			end
			at += wide
		end
		written, writtenWide = key, width(px) / PX
		return writtenWide
	end
end

-- A straight piece of a chalk stroke, in units.
local function segment(parent, detail, x1, y1, x2, y2, color, width, fade)
	local length = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
	local f = Instance.new("Frame")
	f.BorderSizePixel, f.BackgroundColor3 = 0, color
	f.BackgroundTransparency = if detail == NEAR then fade or 0.08 else 1 - (1 - (fade or 0.08)) * WORN
	f.AnchorPoint, f.Position = Vector2.new(0.5, 0.5), UDim2.fromOffset((x1 + x2) / 2 * PX, (y1 + y2) / 2 * PX)
	f.Size, f.Rotation = UDim2.fromOffset((length + (width or CHALK)) * PX, (width or CHALK) * PX), math.deg(math.atan2(y2 - y1, x2 - x1))
	if detail == NEAR then
		local corner = Instance.new("UICorner")
		corner.CornerRadius, corner.Parent = UDim.new(0.5, 0), f
		chalk(f)
	end
	f.Parent = parent
end

-- A chalk stroke from (x1, y1) to (x2, y2), in units: drawn by hand, so its middle bends a little.
local function line(boards, x1, y1, x2, y2, color, width, fade)
	breathe()
	local length = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
	local bend = streaks:NextNumber(-0.025, 0.025) * length
	local mx, my = (x1 + x2) / 2 - (y2 - y1) / length * bend, (y1 + y2) / 2 + (x2 - x1) / length * bend
	for detail, board in boards do
		if detail == FAR or detail ~= NEAR and length < 10 then segment(board, detail, x1, y1, x2, y2, color, width, fade) continue end
		segment(board, detail, x1, y1, mx, my, color, width, fade)
		segment(board, detail, mx, my, x2, y2, color, width, fade)
	end
end

local function outline(f, detail, color, fade, round) -- a chalk line round a frame
	local stroke, corner = Instance.new("UIStroke"), Instance.new("UICorner")
	stroke.Color, stroke.Thickness, stroke.Parent = color, CHALK * PX, f
	stroke.Transparency = if detail == NEAR then fade else 1 - (1 - fade) * WORN
	if detail == NEAR then chalk(stroke) end
	corner.CornerRadius, corner.Parent = round, f
end

local function path(boards, points, color, x, y, s, closed)
	for i = 1, #points - (closed and 0 or 1) do
		local a, b = points[i], points[i % #points + 1]
		line(boards, x + a[1] * s, y + a[2] * s, x + b[1] * s, y + b[2] * s, color)
	end
end

local function star(r) -- the ten corners of a star of radius r round (0.5, 0.5) of a 1 x 1 box
	local points = {}
	for i = 0, 9 do
		local a, d = math.rad(-90 + i * 36), (i % 2 == 0) and r or r * 0.45
		table.insert(points, { 0.5 + math.cos(a) * d, 0.53 + math.sin(a) * d })
	end
	return points
end

-- Each column's chalk drawing in an s x s box at (x, y).
local ICONS = {
	star = function(boards, color, x, y, s) path(boards, star(0.5), color, x, y, s, true) end,
	plane = function(boards, color, x, y, s)
		path(boards, { { 1, 0.08 }, { 0, 0.5 }, { 0.36, 0.62 }, { 1, 0.08 }, { 0.48, 0.98 }, { 0.36, 0.62 } }, color, x, y, s)
	end,
	duel = function(boards, color, x, y, s)
		path(boards, { { 0, 0.12 }, { 0.46, 0.5 }, { 0, 0.88 }, { 0.14, 0.5 } }, color, x, y, s, true)
		path(boards, { { 1, 0.12 }, { 0.54, 0.5 }, { 1, 0.88 }, { 0.86, 0.5 } }, color, x, y, s, true)
	end,
	medal = function(boards, color, x, y, s)
		line(boards, x + 0.28 * s, y, x + 0.42 * s, y + 0.36 * s, color)
		line(boards, x + 0.72 * s, y, x + 0.58 * s, y + 0.36 * s, color)
		for detail, board in boards do
			local ring = Instance.new("Frame")
			ring.BackgroundTransparency, ring.Position = 1, UDim2.fromOffset((x + 0.2 * s) * PX, (y + 0.34 * s) * PX)
			ring.Size = UDim2.fromOffset(0.6 * s * PX, 0.6 * s * PX)
			outline(ring, detail, color, 0.08, UDim.new(0.5, 0))
			ring.Parent = board
		end
		path(boards, star(0.17), color, x + 0.0 * s, y + 0.15 * s, s, true)
	end,
}

-- A rank badge, `size` units square, in place of a number. Returns set(level or nil), which gives its width as `writing` does.
local function badge(boards, x, y, size)
	local made = {}
	for i, board in boards do
		made[i] = Ranks.badge(1, 0)
		made[i].Position, made[i].Size, made[i].Visible, made[i].Parent = UDim2.fromOffset(x * PX, y * PX), UDim2.fromOffset(size * PX, size * PX), false, board
	end
	return function(level)
		for _, one in made do
			one.Visible = level ~= nil
			if level then Ranks.set(one, level, 0) end
		end
		return level and size or 0
	end
end

local function build(face)
	local player = Players.LocalPlayer
	local scale = math.min(face.Size.X / DESIGN.X, face.Size.Y / DESIGN.Y) -- studs a unit
	local canvas = Vector2.new(face.Size.X, face.Size.Y) / scale -- units
	local origin = (canvas - DESIGN) / 2 -- the layout's corner on the canvas

	local guis, boards = {}, {} -- one of each a version
	for detail = NEAR, FAR do
		local gui = Instance.new("SurfaceGui")
		gui.Name, gui.Face, gui.SizingMode = "TopPilots" .. detail, Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.FixedSize
		gui.CanvasSize, gui.LightInfluence, gui.Brightness = canvas * PX, 0.5, 1.3 -- (half lit: chalk stays bright on the dark board)
		gui.MaxDistance, gui.ZOffset, gui.ResetOnSpawn, gui.Enabled = 0, 1, false, false
		local board = Instance.new("Frame")
		board.BackgroundTransparency, board.Position = 1, UDim2.fromOffset(origin.X * PX, origin.Y * PX)
		board.Size, board.Parent = UDim2.fromOffset(DESIGN.X * PX, DESIGN.Y * PX), gui
		guis[detail], boards[detail] = gui, board
	end
	local photos = Instance.new("Folder")
	photos.Name = "TopPilotPhotos"

	-- A photo pinned at the units point (x, y) (its top-left corner), `size` units square, a little crooked.
	local function photo(x, y, size, seed)
		breathe()
		local stud = size * scale
		local centre = origin + Vector2.new(x + size / 2, y + size / 2) - canvas / 2
		local tilt = math.rad(((seed * 37) % 9) - 4)
		local card = Instance.new("Part")
		card.Name, card.Anchored, card.CanCollide, card.CanQuery, card.CanTouch, card.CastShadow = "Photo", true, false, false, false, false
		card.Size, card.Color, card.Material = Vector3.new(stud, stud, 0.4 * scale), PHOTO_PAPER, Enum.Material.SmoothPlastic
		card.CFrame = face.CFrame * CFrame.new(centre.X * scale, -centre.Y * scale, face.Size.Z / 2 + 0.25 * scale) * CFrame.Angles(0, 0, tilt)
		local sgui, picture = Instance.new("SurfaceGui"), Instance.new("ImageLabel")
		sgui.Face, sgui.CanvasSize, sgui.LightInfluence = Enum.NormalId.Back, Vector2.new(150, 150), 1
		picture.BorderSizePixel, picture.BackgroundColor3 = 0, PHOTO_BACK
		picture.Position, picture.Size = UDim2.fromScale(0.08, 0.08), UDim2.fromScale(0.84, 0.84)
		picture.Parent, sgui.Parent = sgui, card
		local nobody = Instance.new("Frame") -- an empty row: a grey head and shoulders instead of a face
		nobody.BackgroundTransparency, nobody.Size, nobody.Parent = 1, UDim2.fromScale(1, 1), picture
		for _, piece in { { 0.5, 0.36, 0.36, 0.36 }, { 0.5, 0.86, 0.72, 0.44 } } do
			local f, round = Instance.new("Frame"), Instance.new("UICorner")
			f.BorderSizePixel, f.BackgroundColor3, f.AnchorPoint = 0, SHADOW, Vector2.new(0.5, 0.5)
			f.Position, f.Size = UDim2.fromScale(piece[1], piece[2]), UDim2.fromScale(piece[3], piece[4])
			round.CornerRadius, round.Parent, f.Parent = UDim.new(0.5, 0), f, nobody
		end
		local pin = Instance.new("Part")
		pin.Name, pin.Shape, pin.Anchored, pin.CanCollide, pin.CanQuery, pin.CanTouch = "Pin", Enum.PartType.Ball, true, false, false, false
		pin.Size, pin.Color, pin.Material = Vector3.one * 0.17 * stud, PIN, Enum.Material.SmoothPlastic
		pin.CFrame = card.CFrame * CFrame.new(0, stud * 0.38, 0.3 * scale + pin.Size.Z * 0.35)
		card.Parent, pin.Parent = photos, photos
		return { picture = picture, nobody = nobody }
	end

	-- The title and its chalk flourishes
	local titleW = writing(boards, WORD_FONT, WHITE, 0, TITLE.y, DESIGN.X, TITLE.h, "centre")("TOP PILOTS", TITLE.text, TITLE.text)
	for side = -1, 1, 2 do -- three short strokes either side, fanning out from the title
		local x, y = DESIGN.X / 2 + side * (titleW / 2 + 4), TITLE.y + TITLE.h / 2
		for _, a in { -32, 0, 32 } do
			local dx, dy = side * math.cos(math.rad(a)), math.sin(math.rad(a))
			line(boards, x + dx * 14, y + dy * 14, x + dx * 36, y + dy * 36, COLUMNS[1].color)
		end
	end

	local cells = {} -- [column][row] = { place, picture, name, number }
	local mine = {}
	for c, column in COLUMNS do
		local x0 = MARGIN + (c - 1) * (COLUMN_W + GAP)
		if c > 1 then -- a dashed chalk line between columns
			for y = HEADER.y + 2, YOU.y + YOU.h, 14 do line(boards, x0 - GAP / 2, y, x0 - GAP / 2, y + 7, WHITE, 1.6, 0.45) end
		end
		-- the column's word with its drawing in front, centred together
		-- (the word's box starts 39 units in: the drawing and its gap, so the pair sits in the middle)
		local wordW = writing(boards, WORD_FONT, column.color, x0 + 39, HEADER.y, COLUMN_W - 39, HEADER.h, "centre")(column.word, 31, 20)
		ICONS[column.icon](boards, column.color, x0 + 39 + (COLUMN_W - 39 - wordW) / 2 - 39, HEADER.y + 1, 30)
		cells[c] = {}
		local numberW = 96 -- the widest a number may be; the name takes what the number leaves
		for r, top in ROWS do
			local h, text = r == 1 and FIRST_H or ROW_H, r == 1 and FIRST_TEXT or TEXT
			local size = h - 4
			cells[c][r] = {
				photo = photo(x0 + 22, top + 2, size, c * 7 + r),
				name = writing(boards, NAME_FONT, WHITE, x0 + 26 + size, top + 1, COLUMN_W - 33 - size, h),
				room = COLUMN_W - 33 - size, -- units from the name's start to the number's right edge
				number = column.rank and badge(boards, x0 + COLUMN_W - size - 5, top + 2, size) or writing(boards, WORD_FONT, column.color, x0 + COLUMN_W - numberW - 5, top, numberW, h, "right"),
				text = text,
			}
			writing(boards, WORD_FONT, WHITE, x0, top, 18, h, "centre")(tostring(r), text - 2, text - 2)
		end
		line(boards, x0 + 4, LINE_Y, x0 + COLUMN_W - 4, LINE_Y + 1.5, WHITE, CHALK, 0.25)
		-- your own row in a chalk box
		for detail, board in boards do
			local box = Instance.new("Frame")
			box.BackgroundTransparency, box.Position = 1, UDim2.fromOffset((x0 + 2) * PX, YOU.y * PX)
			box.Size = UDim2.fromOffset((COLUMN_W - 4) * PX, YOU.h * PX)
			outline(box, detail, WHITE, 0.12, UDim.new(0, 3 * PX))
			box.Parent = board
		end
		local you = photo(x0 + 7, YOU.y + 5, YOU.h - 10, c * 11)
		you.picture.Image, you.nobody.Visible = headshot(player.UserId), false
		writing(boards, WORD_FONT, WHITE, x0 + 40, YOU.y, 52, YOU.h)("YOU", TEXT - 1, MIN_TEXT)
		mine[c] = { -- (a "1000+" and a "99,999" side by side shrink to their boxes)
			place = writing(boards, WORD_FONT, WHITE, x0 + 92, YOU.y, 54, YOU.h),
			number = column.rank and badge(boards, x0 + COLUMN_W - YOU.h, YOU.y + 3, YOU.h - 6) or writing(boards, WORD_FONT, column.color, x0 + 152, YOU.y, COLUMN_W - 158, YOU.h, "right"),
		}
	end
	if not face.Parent then return end -- (its small map is gone already: it takes a second to draw)
	for _, gui in guis do gui.Parent = face end
	photos.Parent = face
	BoardDetail.watch(face, guis, SHARP, TEXT * scale)

	local function drawRows()
		local ok, tops = pcall(HttpService.JSONDecode, HttpService, workspace:GetAttribute("TopPilots") or "{}")
		tops = ok and tops or {}
		for c, column in COLUMNS do
			local rows = tops[column.name] or {}
			for r, cell in cells[c] do
				local row = rows[r] -- an empty row: a silhouette, no name, 0
				cell.photo.nobody.Visible = row == nil
				cell.photo.picture.Image = row and headshot(row[1] > 0 and row[1] or player.UserId) or "" -- (pretend rows: yours)
				-- a number is never cut (at most six characters, shrunk only if wider than its box); the name takes the rest
				local numberW = if column.rank then cell.number(row and row[2]) else cell.number(row and TopPilots.short(row[2]) or "0", cell.text, 8)
				cell.name(row and row[3] or "", cell.text, MIN_TEXT, cell.room - numberW - 8)
			end
		end
	end
	local function drawMine()
		for c, column in COLUMNS do
			local n, place = player:GetAttribute(column.name), player:GetAttribute(column.name .. "Place")
			if column.rank then mine[c].number(n) else mine[c].number(n and TopPilots.short(n) or "", TEXT, 8) end
			mine[c].place(place and TopPilots.ordinal(place) or "", TEXT - 4, 8)
		end
	end
	local links = { workspace:GetAttributeChangedSignal("TopPilots"):Connect(drawRows) }
	for _, column in COLUMNS do
		table.insert(links, player:GetAttributeChangedSignal(column.name):Connect(drawMine)) -- (signals may yield)
		table.insert(links, player:GetAttributeChangedSignal(column.name .. "Place"):Connect(drawMine))
	end
	guis[1].Destroying:Connect(function() for _, link in links do link:Disconnect() end end)
	task.spawn(drawRows)
	task.spawn(drawMine)
end

function ChalkLeaderboard.start()
	CollectionService:GetInstanceAddedSignal("ChalkLeaderboard"):Connect(build) -- (and again when it streams back in)
	for _, face in CollectionService:GetTagged("ChalkLeaderboard") do task.spawn(build, face) end
end

return ChalkLeaderboard
