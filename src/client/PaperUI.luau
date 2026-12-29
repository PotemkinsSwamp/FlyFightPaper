-- Shared pieces for the paper-and-crayon menu screens (concepts: assets/references/ui-concepts/).
-- Each screen is a fixed 1920x1080 sheet that UIScale stretches to cover the screen; words are live text.
local TweenService = game:GetService("TweenService")
local Content = game:GetService("ContentProvider")
local ScreenFit = require(script.Parent.ScreenFit)
local PageTurn = require(script.Parent.PageTurn)
local BoardPlate = require(game.ReplicatedFirst:WaitForChild("FlyFightPaper"):WaitForChild("BoardPlate"))
local PaperUI = {}

PaperUI.W, PaperUI.H = 1920, 1080
PaperUI.INK = Color3.fromRGB(40, 30, 24) -- warm black (text style C)
PaperUI.font = Font.new("rbxasset://fonts/families/Kalam.json", Enum.FontWeight.Bold)

-- A full-screen layer (own ScreenGui so its pieces stack simply) holding a hidden cover and the scaled sheet.
-- With no background ids the cover is a see-through dim (for overlays on top of the game). floating: the background
-- art has its own see-through edges (the game shows around it), so the cover is clear and the sheet fits inside.
-- A number for floating also shrinks the sheet to that share of the screen (the Training board: a smaller board).
function PaperUI.screen(playerGui, name, backgroundIds, floating)
	local layer = Instance.new("ScreenGui")
	layer.Name, layer.IgnoreGuiInset, layer.ResetOnSpawn, layer.DisplayOrder = name, true, false, 10
	layer.ScreenInsets = Enum.ScreenInsets.None -- the background reaches past a phone's notch; the sheet stays clear of it
	layer.ZIndexBehavior, layer.Parent = Enum.ZIndexBehavior.Sibling, playerGui
	-- The safe area (clear of notches and rounded corners) is what a default ScreenGui fills: one empty probe measures it.
	local safe = playerGui:FindFirstChild("SafeArea")
	if not safe then
		safe = Instance.new("ScreenGui")
		safe.Name, safe.IgnoreGuiInset, safe.ResetOnSpawn, safe.Parent = "SafeArea", true, false, playerGui
	end
	local cover = Instance.new("Frame")
	cover.Name, cover.Size, cover.BackgroundColor3, cover.BorderSizePixel = "Cover", UDim2.fromScale(1, 1), Color3.fromRGB(150, 105, 60), 0
	cover.ClipsDescendants, cover.Visible, cover.Parent = true, false, layer -- hidden until shown (plays the pop-in)
	if #backgroundIds == 0 then cover.BackgroundColor3, cover.BackgroundTransparency = Color3.fromRGB(20, 14, 8), 0.45 end
	if floating then cover.BackgroundTransparency = 1 end
	local function page(name)
		local frame = Instance.new("Frame")
		frame.Name, frame.AnchorPoint, frame.Position = name, Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
		frame.Size, frame.BackgroundTransparency, frame.Parent = UDim2.fromOffset(PaperUI.W, PaperUI.H), 1, cover
		Instance.new("UIScale").Parent = frame
		return frame
	end
	-- The background art covers the screen (cropping its edges on other shapes); the buttons and words sit on their own
	-- sheet that always fits inside it, so on a phone's wide screen nothing is cut off at the top and bottom (2026-10-24).
	local backdrop = #backgroundIds > 0 and not floating and page("Backdrop") or nil
	local board -- its picture. The wait below hides this, never the backdrop: whether that shows is the screen's own business (the
	-- Hangar hides it to show its room, and the wait brought it back as cork over the whole room, 2026-12-25).
	local sheet = page("Sheet")
	local grow = 1 -- the pop-in's share of the sheet's size
	local function fit()
		local full, room = layer.AbsoluteSize, safe.AbsoluteSize
		if full.X < 2 or room.X < 2 or not sheet.Parent then return end -- (a screen that was destroyed: the safe area's signal outlives it)
		sheet.UIScale.Scale = math.min(room.X / PaperUI.W, room.Y / PaperUI.H) * (type(floating) == "number" and floating or 1) * grow
		local middle = safe.AbsolutePosition + room / 2 - layer.AbsolutePosition
		sheet.Position = UDim2.fromOffset(middle.X, middle.Y)
		if backdrop then
			backdrop.UIScale.Scale = math.max(full.X / PaperUI.W, full.Y / PaperUI.H)
			-- Phones crop a lot off a drawn background: from the bottom only, so titles drawn at the top stay whole.
			local phone = PaperUI.isPhone()
			backdrop.AnchorPoint, backdrop.Position = Vector2.new(0.5, phone and 0 or 0.5), UDim2.fromScale(0.5, phone and 0 or 0.5)
		end
	end
	for _, gui in { layer, safe } do
		gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		gui:GetPropertyChangedSignal("AbsolutePosition"):Connect(fit)
	end
	fit()
	-- A pop-up over another screen (dimmed, no background of its own) pops in each time it shows. Whole screens and
	-- floating layers don't: those move their own pieces, and a help note must stay on the thing it points at.
	-- Never half-built (Alan 2026-12-12: buttons showed before their paper): a screen whose pictures aren't all in
	-- waits for them out of sight and arrives whole with the same pop. Checked a moment after the cover shows, so what
	-- the screen draws as it opens counts too. A slow phone (Alan 2026-12-14: the Gift Calendar's days and prizes
	-- floated over the menu with no paper) waits longer than PaperUI.HOLD: an overlay then steps out entirely, so the
	-- menu behind still answers taps, and comes back once its pictures are in.
	local shows = 0
	cover:GetPropertyChangedSignal("Visible"):Connect(function()
		if not cover.Visible then return end
		shows += 1
		local this = shows
		local pop = #backgroundIds == 0 and not floating
		if pop then grow = 0.94; fit() end
		task.defer(function()
			if this ~= shows or not cover.Visible then return end
			local late, same = {}, {}
			if sheet.Visible and not cover:GetAttribute("Ready") then late, same = PaperUI.missing(layer) end -- (Ready: the first loading screen, Loading.show)
			if #late > 0 then
				sheet.Visible = false
				if backdrop then board.Visible = false end
				local stepped = false
				PaperUI.fetch(late, same, layer.Parent, function()
					if not backdrop and layer.Enabled then layer.Enabled, stepped = false, true end
				end)
				if not sheet.Parent then return end
				if stepped then layer.Enabled = true end
				sheet.Visible = true
				if backdrop then board.Visible = true end
				if this ~= shows or not cover.Visible then return end
				pop = not floating
			end
			if pop then PaperUI.popUp(function(k) grow = k; fit() end) end
		end)
	end)
	-- Background plates come as a 2x2 grid of tiles, drawn as one 3D board (first/BoardPlate: ~7x smaller downloads).
	if #backgroundIds > 0 then
		board = BoardPlate.new(backgroundIds)
		board.Size, board.Parent = UDim2.fromOffset(PaperUI.W, PaperUI.H), backdrop or sheet
	end
	return cover, sheet
end

-- Pieces are centred on their box so they can pop in from the middle.
function PaperUI.image(parent, name, id, x, y, w, h, rotation)
	local label = Instance.new("ImageLabel")
	label.Name, label.Image, label.BackgroundTransparency = name, id, 1
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position, label.Size, label.Rotation = UDim2.fromOffset(x + w / 2, y + h / 2), UDim2.fromOffset(w, h), rotation or 0
	label.ScaleType = Enum.ScaleType.Fit
	label.Parent = parent
	return label
end

-- A paper strip drawn narrower than its file (Alan 2026-12-04, a phone's match strip looked blurry): squashed sideways,
-- the GPU picks a smaller copy for the squashed side, so the paper goes soft. Instead its two torn ends keep the file's
-- own shape and meet in the middle (plain ruled paper, no seam). Wider than its file it just stretches. id: the picture
-- (its size from first/UISheets; a picture outside the sheets is left as it is).
local Sheets = require(game.ReplicatedFirst.FlyFightPaper:WaitForChild("UISheets"))
function PaperUI.keepShape(label, id)
	local piece = Sheets[id]
	if not piece then return label end
	local w, h = piece[4], piece[5]
	local function fit()
		local bw, bh = label.Size.X.Offset, label.Size.Y.Offset
		if bw <= 0 or bh <= 0 or bw / bh >= w / h then label.ScaleType = Enum.ScaleType.Stretch; return end
		local scale = bh / h
		local ends = math.floor(bw / scale / 2)
		label.ScaleType, label.SliceCenter, label.SliceScale = Enum.ScaleType.Slice, Rect.new(ends, 0, w - ends, h), scale
	end
	label:GetPropertyChangedSignal("Size"):Connect(fit)
	fit()
	return label
end

function PaperUI.words(parent, name, value, x, y, w, h, size)
	local label = Instance.new("TextLabel")
	label.Name, label.Text, label.BackgroundTransparency = name, value, 1
	label.Position, label.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	label.FontFace, label.TextSize, label.TextColor3 = PaperUI.font, size, PaperUI.INK
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent
	return PaperUI.crayon(label)
end

-- Style C (Alan 2026-11-08, docs/decisions/2026-11-08-text-style-crayon.md): warm-black Kalam over a cream edge and a soft
-- shadow. Loud words (buttons, titles, names, HUD slips: `PaperUI.loud`) are also made heavier with a stroke of their own
-- colour and get the full edge; every other word is quiet (Alan, same night: descriptive words with the full look were
-- hard to read), a thin edge and a fainter shadow. A label draws only one UIStroke, so the label's own letters are hidden
-- (MaxVisibleGraphemes 0 keeps its TextBounds) and three child copies draw the look, following its text, colour and
-- fades. A label that gets its own UIStroke later keeps that look; a text box shows its own letters while typing or empty.
local CREAM, SHADOW = Color3.fromRGB(255, 248, 232), Color3.new(0, 0, 0)
-- ZIndex too: copies left at 1 drew under whatever the label sits over (Alan's phone 2026-11-11: FIRE's crayon fill
-- covered its words).
local FOLLOW = { "Text", "TextSize", "TextScaled", "TextWrapped", "RichText", "FontFace", "TextXAlignment",
	"TextYAlignment", "LineHeight", "TextTruncate", "ZIndex" }
local WATCH = { TextColor3 = true, TextTransparency = true, TextBounds = true }
for _, key in FOLLOW do WATCH[key] = true end
function PaperUI.crayon(label)
	local copies, strokes, watching, typing = {}, {}, nil, false
	for _, name in { "CrayonShadow", "CrayonOutline", "CrayonInk" } do -- later children draw on top
		local copy = Instance.new("TextLabel")
		copy.Name, copy.BackgroundTransparency, copy.Size = name, 1, UDim2.fromScale(1, 1)
		local stroke = Instance.new("UIStroke")
		stroke.LineJoinMode, stroke.Parent = Enum.LineJoinMode.Round, copy
		copy.Parent = label
		table.insert(copies, copy)
		table.insert(strokes, stroke) -- held, not looked up by name (a lookup threw when a stroke was gone, 2026-11-14)
	end
	local shadow, outline, ink = copies[1], copies[2], copies[3]
	local shadowEdge, outlineEdge, inkEdge = strokes[1], strokes[2], strokes[3]
	local box, tall, wasHigh = label:IsA("TextBox"), nil, nil -- the letters' and the label's height the last time a scaled label was measured
	local function refresh()
		local own = typing or box and label.Text == ""
		label.MaxVisibleGraphemes = own and -1 or 0
		-- A size cap on the label caps its copies too (they drew scaled words at full box size: 2026-11-09).
		local cap = label:FindFirstChildOfClass("UITextSizeConstraint")
		for _, copy in copies do
			copy.Visible = not own
			for _, key in FOLLOW do copy[key] = label[key] end
			local mine = copy:FindFirstChildOfClass("UITextSizeConstraint")
			if cap and not mine then mine = Instance.new("UITextSizeConstraint"); mine.Parent = copy end
			if mine then mine.MaxTextSize, mine.MinTextSize = cap and cap.MaxTextSize or 1000, cap and cap.MinTextSize or 1 end
		end
		-- Sheet-sized letters: a scaled label's TextBounds are screen pixels, its offset height is sheet units.
		local size = label.TextSize
		if label.TextScaled and label.AbsoluteSize.Y > 0 then
			tall, wasHigh = ink.TextBounds.Y, label.AbsoluteSize.Y
			size = tall * (label.Size.Y.Offset > 0 and label.Size.Y.Offset / wasHigh or 1)
		end
		local loud, t = label:GetAttribute("Loud") == true, label.TextTransparency
		local heavy = loud and size * (size >= 40 and 0.03 or 0.018) or 0
		local edge = loud and heavy + math.max(2, size * 0.07) or math.max(1, size * 0.035)
		local blackOutline = label:GetAttribute("BlackOutline") == true
		local edgeColor = blackOutline and SHADOW or CREAM
		if blackOutline then
			edge = heavy + math.max(1.5, size * 0.065)
			shadow.Visible = false
		end
		local dim = (loud and 0.72 or 0.85) + (loud and 0.28 or 0.15) * t
		local drop = loud and 1 or 0.6
		ink.TextColor3, ink.TextTransparency = label.TextColor3, t
		inkEdge.Enabled, inkEdge.Color, inkEdge.Thickness, inkEdge.Transparency = loud, label.TextColor3, heavy, t
		outline.TextColor3, outline.TextTransparency = edgeColor, t
		outlineEdge.Color, outlineEdge.Thickness, outlineEdge.Transparency = edgeColor, edge, t
		shadow.TextColor3, shadow.TextTransparency = SHADOW, dim
		shadowEdge.Color, shadowEdge.Thickness, shadowEdge.Transparency = SHADOW, edge, dim
		shadow.Position = UDim2.fromOffset((size * 0.04 + 1) * drop, (size * 0.06 + 1) * drop)
	end
	refresh()
	-- A counter's new number (the flight screen's, every second or oftener) changes only the copies' words, not the fifty other settings,
	-- unless the letters come out another size.
	local function same() return not label.TextScaled or ink.TextBounds.Y == tall and label.AbsoluteSize.Y == wasHigh end
	watching = label.Changed:Connect(function(key)
		if key == "Text" and not box then
			for _, copy in copies do copy.Text = label.Text end
			if same() then return end
		elseif key == "TextBounds" and same() then return end
		if WATCH[key] then refresh() end
	end)
	label.AttributeChanged:Connect(function(key)
		if watching and (key == "Loud" or key == "BlackOutline") then refresh() end
	end)
	if label:IsA("TextBox") then
		label.Focused:Connect(function() typing = true; if watching then refresh() end end)
		label.FocusLost:Connect(function() typing = false; if watching then refresh() end end)
	end
	label.ChildAdded:Connect(function(child)
		if child:IsA("UITextSizeConstraint") and watching then
			refresh()
			child.Changed:Connect(function() if watching then refresh() end end)
		end
		if child:IsA("UIStroke") and watching then
			watching:Disconnect(); watching = nil
			for _, copy in copies do copy:Destroy() end
			label.MaxVisibleGraphemes = -1
		end
	end)
	return label
end
-- 18500 -> "18,500".
function PaperUI.commas(n)
	local s = tostring(n)
	while true do
		local next, k = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2")
		s = next
		if k == 0 then return s end
	end
end

-- Words that grab attention (buttons, titles, names) get the full style C.
function PaperUI.loud(label)
	label:SetAttribute("Loud", true)
	return label
end

-- Words as the playtime concepts write them (the Treasure Map, "Pick one!"): plain dark crayon, a little heavy, with no
-- cream edge or shadow (in Play 2026-11-28 the game's own lettering read blurry beside the concept).
function PaperUI.ink(parent, name, text, x, y, w, h, size, align)
	local label = Instance.new("TextLabel")
	label.Name, label.Text, label.BackgroundTransparency, label.ZIndex = name, text, 1, 3
	label.Position, label.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
	label.FontFace, label.TextSize, label.TextColor3 = PaperUI.font, size, PaperUI.INK
	label.TextXAlignment = align or Enum.TextXAlignment.Center
	local heavy = Instance.new("UIStroke")
	heavy.Color, heavy.LineJoinMode, heavy.Thickness, heavy.Parent = PaperUI.INK, Enum.LineJoinMode.Round, size * 0.022, label
	label:GetPropertyChangedSignal("TextSize"):Connect(function() heavy.Thickness = label.TextSize * 0.022 end)
	label.Parent = parent
	return label
end

-- A little mouse, `h` tall in the middle of `box`, with the button that fires a gun coloured in ("L" orange, "R" blue), like
-- the gun's mark in the air (Alan 2026-12-24: people "are not going to intuitively know which buttons do what"; it was a
-- letter, L or R).
function PaperUI.mouse(box, key, h)
	local s = h / 36
	local function piece(parent, x, y, w, tall, color, round)
		local f = Instance.new("Frame")
		f.BorderSizePixel, f.BackgroundColor3, f.Position, f.Size = 0, color, UDim2.fromOffset(x * s, y * s), UDim2.fromOffset(w * s, tall * s)
		if round then
			local corner = Instance.new("UICorner")
			corner.CornerRadius, corner.Parent = UDim.new(0, round * s), f
		end
		f.Parent = parent
		return f
	end
	local body = piece(box, 0, 0, 26, 36, PaperUI.INK, 13)
	body.Name, body.AnchorPoint, body.Position = "Mouse", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	piece(body, 3, 3, 20, 30, Color3.fromRGB(255, 252, 240), 10)
	local clip = piece(body, key == "L" and 3 or 13, 3, 10, 13, PaperUI.INK) -- (the coloured half: a whole rounded shape, cut to its corner)
	clip.BackgroundTransparency, clip.ClipsDescendants = 1, true
	piece(clip, key == "L" and 0 or -10, 0, 20, 30, key == "L" and Color3.fromRGB(255, 130, 20) or Color3.fromRGB(20, 160, 235), 10)
	piece(body, 3, 15, 20, 3, PaperUI.INK)
	piece(body, 12, 3, 3, 13, PaperUI.INK)
end

-- Light letters over mixed paper or artwork need a black edge around the actual crayon fill.
function PaperUI.blackOutline(label)
	label:SetAttribute("BlackOutline", true)
	return label
end

-- Phones (Alan 2026-10-24: readable and good-looking there too): a screen under 540 points tall. Sheets drawn for
-- 1080p shrink to about a third there, so pieces get phone sizes (bigger words, bigger taps) while a PC keeps exactly
-- what was drawn. The pop-in and the buttons' squish go back to a piece's resting size, kept here.
local rest = setmetatable({}, { __mode = "k" }) -- piece -> { size, rotation }

function PaperUI.isPhone()
	return ScreenFit.kind() == "phone"
end

-- apply(phone) now and again whenever the screen crosses the phone size.
function PaperUI.onPhone(apply)
	local last
	local function check()
		local phone = PaperUI.isPhone()
		if phone ~= last then last = phone; apply(phone) end
	end
	ScreenFit.watch(check)
end

-- Gives a piece other property values on a phone, e.g. PaperUI.phone(label, { TextSize = 40 }).
function PaperUI.phone(piece, props)
	local pc = {}
	for key in props do pc[key] = piece[key] end
	PaperUI.onPhone(function(phone)
		PaperUI.set(piece, phone and props or pc)
	end)
	return piece
end

-- Sets a piece's properties now; a button keeps its new size as its resting size.
function PaperUI.set(piece, props)
	for key, value in props do piece[key] = value end
	if rest[piece] then rest[piece] = { size = piece.Size, rotation = piece.Rotation } end
end

PaperUI.TAP = 46 -- points: a phone's least tap size (44 asked, a little over so rounding never drops under)
-- Phones (Alan 2026-10-28: make mobile work): a sheet drawn for 1080p shows at a third on a small phone, so a
-- button can come out 18-37 points tall. An invisible tap area ("Hit") reaches at least TAP points each way around
-- it, the size Apple and Google ask for; the art stays as drawn. It takes the taps, so code that listens to a
-- button's own presses (a hold, a drag) listens to its Hit too. tallOnly: grow up and down only (a row of buttons
-- close together, so one's tap area never covers its neighbour).
-- Never over a neighbour: small buttons stacked close had areas that covered each other, and the lower one won, so on a
-- small phone a tap in the middle of Shop opened Missions (2026-12-19). Each grows at most half way to the next button
-- and takes what is missing on its free side.
local taps = setmetatable({}, { __mode = "k" }) -- button -> its grow()
local waiting = setmetatable({}, { __mode = "k" }) -- a parent whose buttons are asked again at the end of this step
local function growAll(parent)
	if not parent or waiting[parent] then return end
	waiting[parent] = true
	task.defer(function()
		waiting[parent] = nil
		for _, child in parent:GetChildren() do if taps[child] then taps[child]() end end
	end)
end
-- Free points on each side of a button before half way to the next one: left, right, up, down.
-- ponytail: a neighbour standing off a corner isn't asked; only its corner could be covered.
function PaperUI.tapRoom(low, high, others)
	local left, right, up, down = math.huge, math.huge, math.huge, math.huge
	for _, other in others do
		local a, b = other[1], other[2]
		local across, along = math.min(high.X, b.X) - math.max(low.X, a.X), math.min(high.Y, b.Y) - math.max(low.Y, a.Y)
		local thin, flat = math.min(high.X - low.X, b.X - a.X) / 2, math.min(high.Y - low.Y, b.Y - a.Y) / 2
		if across > thin and along > flat then continue end -- one lies on the other (Invite on its flap)
		if across > 2 and along <= flat then
			if a.Y + b.Y < low.Y + high.Y then up = math.min(up, math.max(0, -along / 2)) else down = math.min(down, math.max(0, -along / 2)) end
		elseif along > 2 and across <= thin then
			if a.X + b.X < low.X + high.X then left = math.min(left, math.max(0, -across / 2)) else right = math.min(right, math.max(0, -across / 2)) end
		end
	end
	return left, right, up, down
end
-- How far to grow on two opposite sides for `need` points in all.
function PaperUI.tapSplit(need, roomA, roomB)
	local b = math.min(need / 2, roomB)
	local a = math.min(need - b, roomA)
	return a, math.min(need - a, roomB)
end
function PaperUI.tapArea(button, tallOnly)
	local hit = Instance.new("TextButton")
	hit.Name, hit.Text, hit.BackgroundTransparency, hit.AutoButtonColor = "Hit", "", 1, false
	hit.AnchorPoint, hit.Position, hit.Visible, hit.Parent = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), false, button
	local function grow()
		-- Measured at the button's resting size: the hover grow (1.05x) once lifted a button just under TAP over it,
		-- hiding the Hit mid-tap so the tap was lost (the Range Hangar's Back, Alan's phone run 2026-10-28).
		-- (A button sized as a share of its parent, a red box's X, has no drawn size: what shows is its resting size.)
		local base, size = rest[button] and rest[button].size or button.Size, button.AbsoluteSize
		if base.X.Offset > 0 then size = Vector2.new(base.X.Offset, base.Y.Offset) * size.X / math.max(button.Size.X.Offset, 1) end
		local wide, tall = tallOnly and 0 or math.max(0, PaperUI.TAP - size.X), math.max(0, PaperUI.TAP - size.Y)
		hit.Visible = PaperUI.isPhone() and size.X > 0 and size.Y > 0 and (wide > 0 or tall > 0)
		if not hit.Visible then return end
		local others = {}
		for _, other in button.Parent and button.Parent:GetChildren() or {} do
			if taps[other] and other ~= button and other.Visible then table.insert(others, { other.AbsolutePosition, other.AbsolutePosition + other.AbsoluteSize }) end
		end
		local left, right, up, down = PaperUI.tapRoom(button.AbsolutePosition, button.AbsolutePosition + button.AbsoluteSize, others)
		left, right = PaperUI.tapSplit(wide, left, right)
		up, down = PaperUI.tapSplit(tall, up, down)
		hit.Size = UDim2.fromScale(1 + (left + right) / size.X, 1 + (up + down) / size.Y)
		hit.Position = UDim2.fromScale(0.5 + (right - left) / 2 / size.X, 0.5 + (down - up) / 2 / size.Y)
	end
	taps[button] = grow
	for _, property in { "AbsoluteSize", "Position", "Visible", "Parent" } do
		button:GetPropertyChangedSignal(property):Connect(function() growAll(button.Parent) end)
	end
	grow()
	growAll(button.Parent)
	return hit
end
-- Words too long for `room` (sheet units across, or a function giving it) get smaller until they fit; words that fit
-- keep their size (Alan 2026-11-09: "Paper Pellet Gun" ran off its card while "Spitball Straw" fit). Follows later
-- changes of the text.
local TextService = game:GetService("TextService")
function PaperUI.fitWords(label, room)
	local want, mine, asked = label.TextSize, nil, 0
	local function fit()
		asked += 1
		local ticket = asked
		task.spawn(function()
			local params = Instance.new("GetTextBoundsParams")
			params.Text, params.Font, params.Size, params.Width = label.Text, label.FontFace, want, 100000
			params.RichText = label.RichText
			local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
			if not ok or ticket ~= asked then return end
			local across = type(room) == "function" and room() or room
			mine = bounds.X > across and math.floor(want * across / bounds.X) or want
			label.TextSize = mine
		end)
	end
	label:GetPropertyChangedSignal("Text"):Connect(fit)
	-- A size set from outside (a phone's bigger words) is the new size to aim for.
	label:GetPropertyChangedSignal("TextSize"):Connect(function()
		if label.TextSize ~= mine then want = label.TextSize; fit() end
	end)
	fit()
end

-- A press counts where it began. Roblox asks where the button is as the pointer lets go, and ours has shrunk by then: a
-- click near an edge or a tilted corner was lost (2026-12-20: 4 of 21 spots on the menu's Emotes). So when the pointer
-- hardly moved and Roblox gave no press, this gives it.
local SLIP = 14 -- points a click or a tap may wander
local Input = game:GetService("UserInputService")
local function onScreen(object)
	while object and not object:IsA("LayerCollector") do
		if object:IsA("GuiObject") and not object.Visible then return false end
		object = object.Parent
	end
	return object ~= nil and object.Enabled
end
-- What takes a press at this point: the front button, or something that soaks presses up.
local function front(at)
	for _, object in game:GetService("Players").LocalPlayer.PlayerGui:GetGuiObjectsAtPosition(at.X, at.Y) do
		if object.Active and (not object:IsA("GuiButton") or object.Interactable) then return object end
	end
end
-- Every press that counts also marks `button` (the target, or the button whose tap area it is) with a "Pressed" attribute:
-- the tutorial waits for one, and a phone's press lands on the tap area, not on the button.
function PaperUI.onPress(target, answer, button)
	local press = {}
	local function callback(...)
		if PageTurn.swiping() then return end -- (a swipe over the button turned the page)
		(button or target):SetAttribute("Pressed", os.clock())
		answer(...)
	end
	target.Activated:Connect(function(...) press.counted = true; callback(...) end)
	target.InputBegan:Connect(function(input)
		local kind, from = input.UserInputType, input.Position
		if kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch or front(from) ~= target then return end
		local this = {}
		press = this
		local ended
		ended = Input.InputEnded:Connect(function(up)
			if up ~= input and not (kind == Enum.UserInputType.MouseButton1 and up.UserInputType == kind) then return end
			ended:Disconnect()
			local moved = (up.Position - from).Magnitude
			task.wait(0.04) -- (Roblox's own answer comes in the same frame)
			if not this.counted and moved <= SLIP and target.Interactable and onScreen(target) then callback(up, 1) end
		end)
	end)
end
-- A paper button with a word on it: grows and tilts under the mouse, squishes when pressed.
function PaperUI.button(parent, name, id, label, x, y, w, h, rotation, callback, size, fixedTarget)
	local button = Instance.new("ImageButton")
	button.Name, button.Image, button.BackgroundTransparency = name, id, 1
	button.AnchorPoint = Vector2.new(0.5, 0.5)
	button.Position, button.Size, button.Rotation = UDim2.fromOffset(x + w / 2, y + h / 2), UDim2.fromOffset(w, h), rotation or 0
	-- The picture keeps its own shape inside the box (Alan 2026-11-09: stretched strips squashed their painted tacks);
	-- the box is still what takes the clicks.
	button.ScaleType = Enum.ScaleType.Fit
	button.Parent = parent
	rest[button] = { size = button.Size, rotation = button.Rotation }
	local text = PaperUI.loud(PaperUI.words(button, "Label", label, 0, 0, w, h, size or 80))
	text.Size, text.TextXAlignment = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center
	PaperUI.fitWords(text, function() return (rest[button] or { size = button.Size }).size.X.Offset * 0.7 end) -- between a strip's painted tacks
	local info = TweenInfo.new(0.12, Enum.EasingStyle.Quad)
	local function to(sx, sy, turn)
		local base = rest[button]
		local size = base.size
		TweenService:Create(button, info, { Size = UDim2.fromOffset(size.X.Offset * sx, size.Y.Offset * sy), Rotation = base.rotation + turn }):Play()
	end
	local hit = PaperUI.tapArea(button)
	for _, target in { button, hit } do
		if not fixedTarget then
			target.MouseEnter:Connect(function() to(1.05, 1.05, -1.5) end)
			target.MouseLeave:Connect(function() to(1, 1, 0) end)
			target.MouseButton1Down:Connect(function() to(0.95, 0.92, -1.5) end)
			target.MouseButton1Up:Connect(function() to(1.05, 1.05, -1.5) end)
		end
		PaperUI.onPress(target, function(...)
			if fixedTarget and target == button and hit.Visible then return end
			callback(...)
		end, button)
	end
	return button
end

-- A red "!" on a button's top right corner: something behind it is waiting (a shape and a mark, not colour alone).
-- Hidden until the caller shows it. size, phoneSize: its width in sheet pixels on a PC and on a phone.
function PaperUI.bang(strip, size, phoneSize)
	local flag = Instance.new("Frame")
	flag.Name, flag.Size, flag.Position, flag.AnchorPoint = "Ready", UDim2.fromOffset(size, size), UDim2.new(1, -6, 0, 6), Vector2.new(0.5, 0.5)
	flag.BackgroundColor3, flag.BorderSizePixel, flag.Visible, flag.ZIndex, flag.Parent = Color3.fromRGB(214, 60, 52), 0, false, 4, strip
	Instance.new("UICorner", flag).CornerRadius = UDim.new(0.5, 0)
	local edge = Instance.new("UIStroke"); edge.Color, edge.Thickness, edge.Parent = Color3.fromRGB(255, 244, 228), 3, flag
	local bang = PaperUI.words(flag, "Bang", "!", 0, -2, size, size, math.floor(size * 0.82))
	bang.TextXAlignment, bang.TextColor3 = Enum.TextXAlignment.Center, Color3.fromRGB(255, 255, 255)
	bang.ZIndex = flag.ZIndex + 1 -- (GameMenu sorts every piece together: the Menu badge's number drew under its own circle)
	PaperUI.phone(flag, { Size = UDim2.fromOffset(phoneSize, phoneSize) })
	PaperUI.phone(bang, { Size = UDim2.fromOffset(phoneSize, phoneSize), TextSize = math.floor(phoneSize * 0.82) })
	return flag
end

-- Every time the cover is shown, the named pieces pop onto the sheet one after another.
-- Puts the crayon arrow just outside a box (screen pixels, low and high corners), on the side facing `from`, pointing
-- in at it. `s` is the screen's scale. Used by the Range's notes and the Match Tips.
function PaperUI.pointArrow(arrow, from, low, high, s)
	local middle, half = (low + high) / 2, (high - low) / 2
	local away = from - middle
	away = away.Magnitude > 1 and away.Unit or Vector2.new(0, -1)
	local edge = math.min(math.abs(away.X) > 1e-3 and half.X / math.abs(away.X) or math.huge, math.abs(away.Y) > 1e-3 and half.Y / math.abs(away.Y) or math.huge)
	local tip = middle + away * (edge + 70 * s)
	arrow.Position, arrow.Rotation = UDim2.fromOffset(tip.X, tip.Y), math.deg(math.atan2(-away.Y, -away.X))
end

-- Draws a picture small and almost see-through for `seconds`, under every screen. Fetching a picture (PreloadAsync)
-- is not enough: one that was never drawn still takes ~0.3 s to show the first time, one drawn once shows in two
-- frames, also after it has gone again (Play 2026-12-12). How see-through: first/Unseen.
function PaperUI.warm(id, seconds, playerGui)
	local gui = playerGui:FindFirstChild("Warm")
	if not gui then
		gui = Instance.new("ScreenGui")
		gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.Parent = "Warm", false, -10, playerGui
	end
	local twin = Instance.new("ImageLabel")
	twin.Image, twin.BackgroundTransparency, twin.ImageTransparency, twin.Size = id, 1, require(game.ReplicatedFirst.FlyFightPaper.Unseen), UDim2.fromOffset(64, 64)
	twin.Parent = gui
	task.delay(seconds, function() twin:Destroy() end)
	return twin
end

-- What `root` shows right now that hasn't been drawn this visit: one label per picture to wait for, and every label
-- by its picture. Kept by picture, not by label: a label drawn for the first time says "not loaded" for a frame or two
-- even when its picture is ready (judged by the label, every open was held back). A 3D card or board (ViewportFrame)
-- counts only while the join's background load is still running (Loading sets AssetLoadFailures when it's done; by
-- then every menu board and card has been drawn).
PaperUI.arrived = {} -- picture ids drawn, or waited for once, this visit (Loading adds what it warms)
function PaperUI.missing(root)
	local list, same, loading = {}, {}, workspace:GetAttribute("AssetLoadFailures") == nil
	local function walk(gui)
		for _, child in gui:GetChildren() do
			if child:IsA("GuiObject") and not child.Visible then continue end
			if child:IsA("ViewportFrame") then
				if loading then table.insert(list, child) end
				continue
			end
			if child:IsA("ImageLabel") or child:IsA("ImageButton") then
				local id = child.Image
				if child.IsLoaded then
					PaperUI.arrived[id] = true
				elseif id ~= "" and not PaperUI.arrived[id] then
					if not same[id] then same[id] = {}; table.insert(list, child) end
					table.insert(same[id], child)
				end
			end
			walk(child)
		end
	end
	walk(root)
	return list, same
end

-- Waits until each is ready to draw (a picture: its small twin has loaded, or Roblox gave up on it; a 3D card: its
-- files are in). Past HOLD seconds it calls long() once and goes on waiting, LATE seconds at most. A picture is waited
-- for once a visit, ready or not (a refused one would hold its screen back every time); one still on its way after
-- LATE fades in when it lands instead of blinking on (only a label that was fully solid: a piece its screen fades
-- itself is left alone).
PaperUI.HOLD, PaperUI.LATE = 0.5, 30
local function gaveUp(id)
	local ok, status = pcall(Content.GetAssetFetchStatus, Content, id)
	return ok and (status.Name == "Failure" or status.Name == "TimedOut")
end
function PaperUI.fetch(late, same, playerGui, long)
	local ready, done, began = {}, {}, os.clock()
	-- (the picture each was waiting for: a rank badge can be given another while it loads, and looking that one up in `same`
	-- failed, which left the whole screen hidden, 2026-12-16)
	local ids = {}
	for i, item in late do ids[i] = item:IsA("ViewportFrame") and "" or item.Image end
	for i, item in late do
		if item:IsA("ViewportFrame") then
			task.spawn(function() pcall(Content.PreloadAsync, Content, { item }); ready[i], done[i] = true, true end)
		else
			local twin = PaperUI.warm(ids[i], PaperUI.LATE + 1, playerGui)
			task.spawn(function()
				while twin.Parent and not twin.IsLoaded and not gaveUp(ids[i]) do task.wait() end
				ready[i], done[i] = twin.IsLoaded, true
				twin:Destroy()
			end)
		end
	end
	local function all() for i in late do if not done[i] then return false end end return true end
	while not all() and os.clock() - began < PaperUI.HOLD do task.wait() end
	if not all() and long then long() end
	while not all() and os.clock() - began < PaperUI.LATE do task.wait(0.1) end
	for i, item in late do
		if item:IsA("ViewportFrame") then continue end
		PaperUI.arrived[ids[i]] = true
		if ready[i] then continue end
		for _, label in same[ids[i]] do
			if label.ImageTransparency ~= 0 then continue end
			label.ImageTransparency = require(game.ReplicatedFirst.FlyFightPaper.Unseen)
			task.spawn(function()
				local since = os.clock()
				while label.Parent and not label.IsLoaded and os.clock() - since < 10 do task.wait(0.05) end
				TweenService:Create(label, TweenInfo.new(0.2), { ImageTransparency = 0 }):Play()
			end)
		end
	end
end

-- Pop-ups pop (backlog G4, Alan's Take): 94% of its size, up to 101%, settled at 100%, in a quarter second.
-- size(k) draws the pop-up at k times its size.
function PaperUI.popUp(size)
	local began, step = os.clock(), nil
	size(0.94)
	step = game:GetService("RunService").RenderStepped:Connect(function()
		local t = (os.clock() - began) / 0.25
		if t >= 1 then step:Disconnect(); size(1); return end
		size(t < 0.6 and 0.94 + 0.07 * (1 - (1 - t / 0.6) ^ 2) or 1.01 - 0.01 * ((t - 0.6) / 0.4) ^ 2)
	end)
end

function PaperUI.popIn(cover, pieces)
	for _, piece in pieces do rest[piece] = rest[piece] or { size = piece.Size, rotation = piece.Rotation } end
	local pop = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	cover:GetPropertyChangedSignal("Visible"):Connect(function()
		if not cover.Visible then return end
		for i, piece in pieces do
			local base = rest[piece]
			piece.Size = UDim2.fromOffset(base.size.X.Offset * 0.6, base.size.Y.Offset * 0.6)
			piece.Rotation = base.rotation + (i % 2 == 0 and 8 or -8)
			task.delay(0.04 * i, function()
				TweenService:Create(piece, pop, { Size = base.size, Rotation = base.rotation }):Play()
			end)
		end
	end)
end

-- Pieces that move like the Treasure Map's (Alan 2026-11-28): held by their middle, with a scale of their own, so they
-- pop in, hop, shake and squash. Used by the Treasure Map and the Gift Calendar.
PaperUI.POP = TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
function PaperUI.mover(gui)
	gui.AnchorPoint = Vector2.new(0.5, 0.5)
	gui.Position += UDim2.fromOffset(gui.Size.X.Offset / 2, gui.Size.Y.Offset / 2)
	local scale = Instance.new("UIScale")
	scale.Parent = gui
	return { gui = gui, scale = scale, rest = gui.Position, hop = 0, turn = 0, shakeAt = -1 }
end
function PaperUI.pop(m)
	m.gui.Visible, m.scale.Scale = true, 0
	TweenService:Create(m.scale, PaperUI.POP, { Scale = 1 }):Play()
end
-- Squashes a little under the finger, back on release.
function PaperUI.pressable(m, button)
	local press = TweenInfo.new(0.08, Enum.EasingStyle.Quad)
	button.AutoButtonColor = false
	button.MouseButton1Down:Connect(function() TweenService:Create(m.scale, press, { Scale = 0.92 }):Play() end)
	for _, up in { button.MouseButton1Up, button.MouseLeave } do
		up:Connect(function() TweenService:Create(m.scale, press, { Scale = 1 }):Play() end)
	end
end
-- Call every frame: a hop, then a shake on landing, every 1.7 s while `m.ready`; a short head-shake after `m.shakeAt`.
function PaperUI.sway(m, now, phase)
	local hop, turn = 0, 0
	if m.ready then
		local t = (now + phase) % 1.7
		if t < 0.35 then
			hop = math.sin(math.pi * t / 0.35) * 14
		elseif t < 0.7 then
			local f = (t - 0.35) / 0.35
			turn = math.sin(f * math.pi * 5) * 4 * (1 - f)
		end
	end
	local since = now - m.shakeAt
	if since < 0.3 then turn += math.sin(since * 42) * 7 * (1 - since / 0.3) end
	if hop ~= m.hop then m.hop = hop; m.gui.Position = m.rest - UDim2.fromOffset(0, hop) end
	if turn ~= m.turn then m.turn = turn; m.gui.Rotation = turn end
end

-- A green strip with words, Roblox's own Robux symbol and a price, centred: "Unlock now (R) 49" (Hangar), "2x Paper (R) 79"
-- (report card).
-- A soft shadow under a picture instead of a backing circle (Alan 2026-11-12, docs/workshop/design-examples.md):
-- stacked faint ovals centred on x, y, the widest w across. Make it before the picture so the picture sits on top.
function PaperUI.shadow(parent, x, y, w)
	for i, f in { 1, 0.82, 0.64, 0.45 } do
		local shade = Instance.new("Frame")
		shade.Name, shade.AnchorPoint, shade.BorderSizePixel = "Shadow" .. i, Vector2.new(0.5, 0.5), 0
		shade.Position, shade.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w * f, w * f * 0.21)
		shade.BackgroundColor3, shade.BackgroundTransparency = Color3.fromRGB(10, 10, 40), 0.85
		Instance.new("UICorner", shade).CornerRadius = UDim.new(0.5, 0)
		shade.Parent = parent
	end
end

function PaperUI.robuxButton(parent, name, x, y, w, h, label, price, size, callback)
	local button = PaperUI.button(parent, name, require(game.ReplicatedStorage.FlyFightPaper.Shared.UIAssets).mainmenu.strip.green, "", x, y, w, h, -1, callback, size)
	local row = Instance.new("Frame")
	row.Name, row.BackgroundTransparency, row.Size, row.ZIndex = "Price", 1, UDim2.fromScale(1, 1), button.ZIndex
	local list = Instance.new("UIListLayout")
	list.FillDirection, list.HorizontalAlignment, list.VerticalAlignment = Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center
	list.Padding, list.SortOrder, list.Parent = UDim.new(0, size * 0.25), Enum.SortOrder.LayoutOrder, row
	for i, text in { label, false, tostring(price) } do
		local piece
		if text then
			piece = PaperUI.loud(PaperUI.words(row, "Word" .. i, text, 0, 0, 0, h, size))
			piece.AutomaticSize = Enum.AutomaticSize.X
		else
			piece = Instance.new("ImageLabel")
			piece.Name, piece.Image, piece.BackgroundTransparency, piece.ImageColor3 = "Robux", "rbxasset://textures/ui/common/robux@3x.png", 1, PaperUI.INK
			piece.Size = UDim2.fromOffset(size * 0.9, size * 0.9)
		end
		piece.LayoutOrder, piece.Parent = i, row
	end
	row.Parent = button
	return button
end

return PaperUI
