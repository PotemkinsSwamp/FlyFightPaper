-- The shop's drawn paper (docs/decisions/2026-12-19-roblox-shop-follows-the-steam-look.md), laid down in the pixels of the
-- approved pictures (1672 x 941). The drawings are the Steam shop's own (assets/ui/shopdeals); tools/art/shop_papers.py
-- cuts them and prints PIECES.
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)

local P = {}
local K = PaperUI.W / 1672
P.K = K
local ART = Assets.shopdeals
local CENTRE = Enum.TextXAlignment.Center
local PIECES = { -- which sheet, and its box on it
	cream = { "strips", 0, 0, 399, 134 }, cream2 = { "strips", 407, 0, 405, 148 }, cream3 = { "strips", 0, 156, 408, 134 },
	yellow = { "strips", 416, 156, 400, 134 }, red = { "strips", 0, 298, 406, 136 }, green = { "strips", 414, 298, 408, 136 },
	mythical = { "strips", 0, 442, 398, 138 }, legendary = { "strips", 406, 442, 409, 133 }, rare = { "strips", 0, 588, 404, 139 },
	tan = { "strips", 412, 588, 556, 135 }, price = { "strips", 0, 735, 259, 102 }, common = { "strips", 267, 735, 386, 129 },
	card1 = { "cards", 0, 0, 494, 374 }, card2 = { "cards", 502, 0, 502, 371 }, -- two for tall cards
	card3 = { "cards", 0, 382, 400, 168 }, card4 = { "cards", 408, 382, 615, 165 }, -- two for flat ones
	outline = { "cards", 0, 558, 687, 275 }, soft = { "cards", 695, 558, 256, 96 },
	cross1 = { "cards", 0, 841, 219, 37 }, cross2 = { "cards", 227, 841, 227, 36 }, cross3 = { "cards", 462, 841, 237, 45 },
	mythicalLine = { "cards", 0, 894, 1016, 12 }, legendaryLine = { "cards", 0, 914, 1016, 12 },
	rareLine = { "cards", 0, 934, 1016, 12 }, commonLine = { "cards", 0, 954, 1016, 12 },
}
PIECES.paper = PIECES.card3 -- (a strip in the big sheet's own colour)

local function put(label, name)
	local piece = PIECES[name]
	label.Image, label.ImageRectOffset, label.ImageRectSize = ART[piece[1]], Vector2.new(piece[2], piece[3]), Vector2.new(piece[4], piece[5])
end
function P.pic(parent, name, image, x0, y0, x1, y1, rot)
	local label = PaperUI.image(parent, name, PIECES[image] and "" or image, x0 * K, y0 * K, (x1 - x0) * K, (y1 - y0) * K, rot)
	label.ScaleType = Enum.ScaleType.Stretch
	if PIECES[image] then put(label, image) end
	return label
end
function P.fit(label) label.ScaleType = Enum.ScaleType.Fit; return label end
function P.say(parent, name, text, x0, y0, x1, y1, size, loud, align)
	local label = PaperUI.words(parent, name, text, x0 * K, y0 * K, (x1 - x0) * K, (y1 - y0) * K, math.round(size * K * 1.3))
	label.TextXAlignment = align or CENTRE
	if loud then PaperUI.loud(label) end
	PaperUI.fitWords(label, (x1 - x0) * K * 0.97)
	return label
end
-- A torn edge keeps its own shape however big the paper is: its ends (a strip) or its corners (a card) are never
-- stretched. Laid from pieces by hand: Roblox's own nine-slice loses the far edges of a piece cut from a bigger picture.
local function torn(label, name, scale, strip, tint, clear, inset)
	local sheet, left, top, w, h = table.unpack(PIECES[name])
	local old = label:FindFirstChild("Torn")
	if old then old:Destroy() end
	local paper = Instance.new("Frame")
	paper.Name, paper.BackgroundTransparency, paper.Size, paper.ZIndex = "Torn", 1, UDim2.fromScale(1, 1), 0
	local function cuts(length, room, ends) -- { from, to, at, span } along one side: the picture's dots, then shares of the label
		if ends == 0 then return { { 0, length, 0, 1 } } end
		if room - 2 * ends * scale < 0.35 * (length - 2 * ends) * scale then -- too short for its middle: one end and its mirror
			local half = math.min(length, room / 2 / scale)
			return { { 0, half, 0, 0.5 }, { half, 0, 0.5, 0.5 } }
		end
		local share = ends * scale / room
		return { { 0, ends, 0, share }, { ends, length - ends, share, 1 - 2 * share }, { length - ends, length, 1 - share, share } }
	end
	inset = inset or 66
	for _, x in cuts(w, label.Size.X.Offset, strip and math.min(inset, w // 2 - 1) or inset) do
		for _, y in cuts(h, label.Size.Y.Offset, strip and 0 or inset) do
			local part = Instance.new("ImageLabel")
			part.Name, part.BackgroundTransparency, part.Image, part.ScaleType = "Part", 1, ART[sheet], Enum.ScaleType.Stretch
			part.ImageRectOffset, part.ImageRectSize = Vector2.new(left + x[1], top + y[1]), Vector2.new(x[2] - x[1], y[2] - y[1])
			part.Position, part.Size = UDim2.fromScale(x[3], y[3]), UDim2.fromScale(x[4], y[4])
			if tint then part.ImageColor3, part.ImageTransparency = tint, clear end
			part.Parent = paper
		end
	end
	paper.Parent = label
end
local function shadow(parent, name, piece, x0, y0, x1, y1, rot, scale, strip)
	local under = P.pic(parent, name .. "Shadow", "", x0 + 3, y0 + 5, x1 + 3, y1 + 5, rot)
	torn(under, piece, scale, strip, Color3.fromRGB(60, 35, 15), 0.74)
	return under
end
local function stripScale(kind, y0, y1) return (y1 - y0) * K / PIECES[kind][5] end
-- kind: a colour above, or a tier
function P.strip(parent, name, kind, x0, y0, x1, y1, rot)
	local scale = stripScale(kind, y0, y1)
	shadow(parent, name, kind, x0, y0, x1, y1, rot, scale, true)
	local label = P.pic(parent, name, "", x0, y0, x1, y1, rot)
	torn(label, kind, scale, true)
	return label
end
function P.colour(label, kind) torn(label, kind, label.Size.Y.Offset / PIECES[kind][5], true) end
function P.button(parent, name, kind, x0, y0, x1, y1, callback, rot)
	local scale = stripScale(kind, y0, y1)
	shadow(parent, name, kind, x0, y0, x1, y1, rot, scale, true)
	local button = PaperUI.button(parent, name, "", "", x0 * K, y0 * K, (x1 - x0) * K, (y1 - y0) * K, rot or 0, callback, 10)
	torn(button, kind, scale, true)
	button.AutoButtonColor = false
	return button
end
-- A card of paper (n: 1-2 tall, 3-4 flat). With `callback` the whole card can be pressed, and has a yellow crayon line
-- round it under the mouse (hover is called with true and false).
function P.card(parent, name, n, x0, y0, x1, y1, callback, hover)
	local piece = "card" .. n
	local scale = n > 2 and math.min((y1 - y0) * K / PIECES[piece][5], 1.4) or 0.77 * K
	shadow(parent, name, piece, x0, y0, x1, y1, 0, scale)
	local card = Instance.new(callback and "ImageButton" or "ImageLabel")
	card.Name, card.BackgroundTransparency, card.AnchorPoint = name, 1, Vector2.new(0.5, 0.5)
	card.Position, card.Size = UDim2.fromOffset((x0 + x1) / 2 * K, (y0 + y1) / 2 * K), UDim2.fromOffset((x1 - x0) * K, (y1 - y0) * K)
	torn(card, piece, scale)
	card.Parent = parent
	if callback then
		card.AutoButtonColor = false
		local line = P.pic(card, "Outline", "", -7, -7, x1 - x0 + 7, y1 - y0 + 7)
		torn(line, "outline", 0.83 * K, false, nil, nil, 72)
		line.ZIndex, line.Visible = 6, false
		local inside = false
		local function over(on) inside, line.Visible = on, on; if hover then hover(on) end end
		card.MouseEnter:Connect(function() over(true) end)
		card.MouseLeave:Connect(function() over(false) end)
		card.Activated:Connect(function(...) if not require(script.Parent.PageTurn).swiping() then callback(...) end end) -- (a swipe over it turned the page)
		-- A button on the card (its price) does its own thing: with the pointer on it, it pops and the card's line goes.
		card.ChildAdded:Connect(function(child)
			if not child:IsA("GuiButton") then return end
			child.MouseEnter:Connect(function() line.Visible = false end)
			child.MouseLeave:Connect(function() line.Visible = inside end)
		end)
	end
	return card
end
function P.tierLine(parent, tier, x0, y, x1) return P.pic(parent, "Tier", tier .. "Line", x0, y, x1, y + 9) end
function P.cross(word, n) -- a red crayon stroke over a word, as wide as it is
	local stroke = Instance.new("ImageLabel")
	stroke.Name, stroke.BackgroundTransparency, stroke.AnchorPoint, stroke.ZIndex = "Cross", 1, Vector2.new(0.5, 0.5), 3
	put(stroke, "cross" .. (n or 1) % 3 + 1)
	stroke.Position, stroke.Size, stroke.Rotation, stroke.Parent = UDim2.fromScale(0.5, 0.5), UDim2.new(1.16, 4, 0.17, 0), -7, word
	return stroke
end
P.ROBUX = "rbxasset://textures/ui/common/robux@3x.png" -- Roblox's own Robux symbol, shipped with the client
-- Words and pictures in a row in their box: { { picture =, w =, h = }, { "words", size, name =, cross = (a red stroke), plain = } }
function P.row(parent, name, x0, y0, x1, y1, pieces, align, gap)
	local row = Instance.new("Frame")
	row.Name, row.BackgroundTransparency = name, 1
	row.Position, row.Size = UDim2.fromOffset(x0 * K, y0 * K), UDim2.fromOffset((x1 - x0) * K, (y1 - y0) * K)
	local list = Instance.new("UIListLayout")
	list.FillDirection, list.HorizontalAlignment, list.VerticalAlignment = Enum.FillDirection.Horizontal, align or Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center
	list.Padding, list.SortOrder, list.Parent = UDim.new(0, (gap or 10) * K), Enum.SortOrder.LayoutOrder, row
	row.Parent = parent
	local made = {}
	for i, piece in pieces do
		local one
		if piece.picture then
			one = P.fit(PaperUI.image(row, piece.name or "Picture", piece.picture, 0, 0, piece.w * K, (piece.h or piece.w) * K))
			if piece.picture == P.ROBUX then one.ImageColor3 = PaperUI.INK end
		else
			one = PaperUI.words(row, piece.name or "Word" .. i, piece[1], 0, 0, 10, (y1 - y0) * K, math.round(piece[2] * K * 1.3))
			if not piece.plain then PaperUI.loud(one) end
			one.AutomaticSize, one.TextXAlignment = Enum.AutomaticSize.X, CENTRE
			if piece.cross then P.cross(one, piece.cross) end
		end
		one.LayoutOrder = i
		made[i] = one
	end
	return row, made
end
-- What something costs in Robux: the symbol, the usual price crossed out while it is a deal, and the price, a little turned, on its green patch
-- With `buy` the green patch is a button that buys at once (Alan 2026-12-20: "you shouldn't have to switch it over and then
-- click the green button": no step that isn't needed).
function P.price(parent, price, usual, x0, y0, x1, y1, size, n, buy)
	local text, deal = PaperUI.commas(price), usual ~= nil and price < usual
	local wide, tall = (#text * 0.66 + 1.15) * size, y1 - y0
	local patch = buy and P.button(parent, "Buy", "price", x1 - wide, y0, x1, y1, buy, deal and -4 or 0)
		or P.strip(parent, "Patch", "price", x1 - wide, y0, x1, y1, deal and -4 or 0)
	P.say(patch, "Price", text, 0, 0, wide, tall, size, true)
	local row = { { picture = P.ROBUX, w = tall * 0.7 } }
	if deal then table.insert(row, { PaperUI.commas(usual), size * 0.82, name = "Usual", cross = n or 1 }) end
	P.row(parent, "Was", x0, y0, x1 - wide - 5, y1, row, Enum.HorizontalAlignment.Right, 7)
	return patch
end
-- The big paper, `wide` pixels of the picture across: its two halves at their own shape; a phone's longer screen shows a
-- mirrored strip of the left half, there and back, between them. tint, clear: another colour of paper, or its shadow.
function P.sheet(parent, x0, y0, x1, y1, tint, clear)
	local half = (y1 - y0) * 960 / 1080
	local middle = x1 - x0 - 2 * half
	if middle < half * 0.1 then middle = 0 end -- (a PC's: the halves a hair wider instead)
	half = (x1 - x0 - middle) / 2
	local holder = Instance.new("Frame")
	holder.Name, holder.BackgroundTransparency = tint and "SheetShadow" or "Sheet", 1
	holder.Position, holder.Size, holder.Parent = UDim2.fromOffset(x0 * K, y0 * K), UDim2.fromOffset((x1 - x0) * K, (y1 - y0) * K), parent
	local tall = (y1 - y0) / 2
	for n = 0, 3 do
		local x, y = n % 2 == 0 and 0 or half + middle, n // 2 * tall
		local tiles = { { x, half, 0, 960 } }
		if n % 2 == 0 and middle > 0 then -- back from the halves' seam and out to it again, so both ends meet their neighbour
			local span = 480 * middle / half
			table.insert(tiles, { half, middle / 2, 960, -span })
			table.insert(tiles, { half + middle / 2, middle / 2, 960 - span, span })
		end
		for i, tile in tiles do -- (each a little over its neighbour, or a thin line shows between them)
			local label = P.pic(holder, "Tile" .. n .. i, ART.sheet[n + 1], tile[1], y, tile[1] + tile[2] + 1.6, y + tall + 1.6)
			label.ImageRectOffset, label.ImageRectSize = Vector2.new(tile[3], 0), Vector2.new(tile[4], 540)
			if tint then label.ImageColor3, label.ImageTransparency = tint, clear or 0 end
		end
	end
	return holder
end
-- A note laid over a screen: the cream paper on a blue one, a red X on its corner. Returns the frame to write on.
function P.note(parent, x0, y0, x1, y1, close)
	local w, h = x1 - x0, y1 - y0
	local holder = Instance.new("Frame")
	holder.Name, holder.BackgroundTransparency = "Paper", 1
	holder.Position, holder.Size, holder.Parent = UDim2.fromOffset(x0 * K, y0 * K), UDim2.fromOffset(w * K, h * K), parent
	P.sheet(holder, -8, 0, w + 24, h + 26, Color3.new(0, 0, 0), 0.65)
	P.sheet(holder, -18, -14, w + 16, h + 16, Color3.fromRGB(64, 150, 240)).Rotation = 0.8
	P.sheet(holder, 0, 0, w, h)
	P.button(holder, "Close", "red", w - 124, 34, w - 36, 116, close)
	P.say(holder.Close, "X", "X", 0, 0, 88, 82, 46, true)
	return holder
end
return P
