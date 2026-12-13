-- How tally marks work (Alan's design, 2026-12-02; docs/plan/TALLY-MARKS-PLAN.md). A note in the room beside your
-- report card, which stays where it is, lit, while the rest of the screen dims (the card never moves: Alan
-- 2026-12-02). On an account's first report card the tutorial's crayon frame also rings the card's tally box, with the
-- arrow beside it pointing at it; after that a "?" is written in the box's corner and a tap on the box shows the note.
-- It stays up until Got it or a tap on the report card (RoundEnd holds the card for it; taps on the dim do nothing).
-- Each line has a little drawing (Alan's pick 2026-12-02: "too bland" without): pencil tally marks, the game's Paper,
-- the red alarm clock. Pieces the game already has: the welcome note's sticky note and green strip, the tutorial's
-- frame and arrow, the shop's icons.
local TextService = game:GetService("TextService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Art = require(Root.Shared.UIAssets)
local Economy = require(Root.Generated.Economy)
local TallyMarks = require(Root.Shared.TallyMarks)
local PaperUI = require(script.Parent.PaperUI)
local TallyHelp = {}

local TALLY = Economy.tally
-- (Alan 2026-12-02: "you lose them", not "rub out"; "top half" is TALLY.top_fraction 0.5)
TallyHelp.LINES = {
	"Play a match: 1 mark.",
	"Finish in the top half: 2 marks.",
	string.format("Every mark: %d%% more Paper (up to %d%%).", TALLY.paper_per_mark * 100, TALLY.paper_per_mark * TALLY.max_marks * 100),
	string.format("Leave for %d minutes and you lose them.", Economy.away_seconds // 60),
}
-- Sheet pixels. The note is as wide as its longest line needs (Alan 2026-12-02: the first one was "too large").
-- Phones (the sheet drawn at about a third): about 1.5 times bigger.
local SIZES = {
	pc = { title = 58, line = 36, pitch = 56, icon = 50, pad = 54, top = 92, button = { 240, 80, 42 } },
	phone = { title = 86, line = 54, pitch = 80, icon = 72, pad = 64, top = 112, button = { 340, 112, 60 } },
}
local DIM, PENCIL = Color3.fromRGB(20, 14, 8), Color3.fromRGB(64, 64, 72)

function TallyHelp.new(playerGui)
	-- Two layers, the dim under the note's. The dim is four panels round the card, so it stays lit and its own buttons
	-- still work; the panels catch taps on everything else. (A dim under the note's sheet in its own layer drew
	-- nothing, nor did the tutorial's one-frame spotlight, a 4000-wide outline: Edit 2026-12-02.)
	local dim = Instance.new("ScreenGui")
	dim.Name, dim.IgnoreGuiInset, dim.ResetOnSpawn, dim.Enabled = "TallyHelpDim", true, false, false
	dim.ScreenInsets, dim.DisplayOrder, dim.Parent = Enum.ScreenInsets.None, 7, playerGui -- over the report card (6)
	local shades, lit = {}, nil
	for i = 1, 4 do
		local shade = Instance.new("TextButton")
		shade.Name, shade.Text, shade.AutoButtonColor, shade.BorderSizePixel = "Shade" .. i, "", false, 0
		shade.BackgroundColor3, shade.BackgroundTransparency, shade.Parent = DIM, 0.45, dim
		shades[i] = shade
	end
	local cover, sheet = PaperUI.screen(playerGui, "TallyHelp", {}, true) -- (floating: no pop-in, the frame stays on its card)
	cover.Parent.DisplayOrder, cover.BackgroundTransparency = 8, 1 -- over the dim, under the menus
	local self, onClosed = { showing = false }, nil
	local function shade()
		if not lit then return end
		local scale = sheet.AbsoluteSize.X / PaperUI.W
		local a = sheet.AbsolutePosition - cover.AbsolutePosition + lit[1] * scale
		local b = sheet.AbsolutePosition - cover.AbsolutePosition + lit[2] * scale
		shades[1].Position, shades[1].Size = UDim2.new(), UDim2.new(1, 0, 0, a.Y)
		shades[2].Position, shades[2].Size = UDim2.fromOffset(0, b.Y), UDim2.new(1, 0, 1, -b.Y)
		shades[3].Position, shades[3].Size = UDim2.fromOffset(0, a.Y), UDim2.fromOffset(a.X, b.Y - a.Y)
		shades[4].Position, shades[4].Size = UDim2.fromOffset(b.X, a.Y), UDim2.new(1, -b.X, 0, b.Y - a.Y)
	end
	sheet:GetPropertyChangedSignal("AbsoluteSize"):Connect(shade)
	sheet:GetPropertyChangedSignal("AbsolutePosition"):Connect(shade)
	local frame = PaperUI.image(sheet, "Frame", Art.tutorial.frameBox, 0, 0, 10, 10)
	frame.ScaleType, frame.SliceCenter, frame.SliceScale = Enum.ScaleType.Slice, Rect.new(64, 64, 448, 192), 0.45
	local arrow = PaperUI.image(sheet, "Arrow", Art.tutorial.arrow, 0, 0, 150, 94)

	local note = PaperUI.image(sheet, "Note", Art.ingame.stickyWide, 0, 0, 10, 10)
	note.ScaleType, note.SliceCenter = Enum.ScaleType.Slice, Rect.new(120, 120, 880, 280) -- (tape and peeled corner keep their shape)
	local title = PaperUI.loud(PaperUI.words(note, "Title", "Tally marks", 0, 0, 10, 10, 58))
	title.TextXAlignment = Enum.TextXAlignment.Center
	-- Each line: its drawing in a square on the left, its words beside it.
	local lines = {}
	for i, text in TallyHelp.LINES do
		local label = PaperUI.words(note, "Line" .. i, text, 0, 0, 10, 10, 36)
		label.TextWrapped = true
		local icon = Instance.new("Frame")
		icon.Name, icon.BackgroundTransparency, icon.Parent = "Icon" .. i, 1, note
		lines[i] = { label = label, icon = icon }
	end
	-- 1 mark and 2 marks, in pencil (the box's own strokes); the 20-stroke set with the rest hidden.
	local function marks(icon, held)
		local box = Instance.new("Frame")
		box.Name, box.BackgroundTransparency, box.Size, box.Parent = "Marks", 1, UDim2.fromOffset(50, 50), icon
		local scale = Instance.new("UIScale")
		scale.Parent = box
		local set = TallyMarks.new(box, held == 1 and 18 or 12.5, 0, 50, 50, 0, 0, 4, PENCIL) -- (moved over: centred in the square)
		set(held, 1)
		return scale
	end
	local markScales = { marks(lines[1].icon, 1), marks(lines[2].icon, 2) }
	for i, id in { [3] = Art.shop.iconPaperSmall, [4] = Art.shop.tabClock } do
		local picture = Instance.new("ImageLabel")
		picture.Name, picture.BackgroundTransparency, picture.Image, picture.ScaleType = "Picture", 1, id, Enum.ScaleType.Fit
		picture.Size, picture.Parent = UDim2.fromScale(1, 1), lines[i].icon
	end
	local function hide()
		if not self.showing then return end
		self.showing, cover.Visible, dim.Enabled, lit = false, false, false, nil
		if self.freed then self.freed = nil; Root:SetAttribute("OverlayOpen", false); Root.RoundAction:FireServer("overlay", false) end
		local told = onClosed
		onClosed = nil
		if told then told() end
	end
	local gotIt = PaperUI.button(note, "GotIt", Art.mainmenu.strip.green, "Got it!", 0, 0, 240, 80, -1, hide, 42)

	-- The words laid out on a note no wider than `room`: as wide as the longest line needs; a line too long for the
	-- room goes onto two and the paper grows taller (words never shrink). Returns its size. (Yields: measures words.)
	local function shape(s, room)
		local function measure(text, width)
			local params = Instance.new("GetTextBoundsParams")
			params.Text, params.Font, params.Size, params.Width = text, PaperUI.font, s.line, width
			local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
			return ok and bounds or Vector2.new(width, s.line)
		end
		local widest = 0
		for _, line in lines do widest = math.max(widest, measure(line.label.Text, 1e5).X) end
		local w = math.min(room, math.ceil(widest) + 16 + s.icon + 20 + 2 * s.pad)
		local words = w - 2 * s.pad - s.icon - 20
		title.Position, title.Size, title.TextSize = UDim2.fromOffset(0, s.top), UDim2.fromOffset(w, s.title + 8), s.title
		local y = s.top + s.title + 20
		for i, line in lines do
			local one = measure(line.label.Text, 1e5).Y
			local rows = math.max(1, math.round(measure(line.label.Text, words).Y / one))
			local high = s.pitch + (rows - 1) * one
			line.label.Position, line.label.Size = UDim2.fromOffset(s.pad + s.icon + 20, y), UDim2.fromOffset(words, high)
			line.label.TextSize = s.line
			line.icon.Position = UDim2.fromOffset(s.pad, y + (high - s.icon) / 2)
			line.icon.Size = UDim2.fromOffset(s.icon, s.icon)
			if markScales[i] then markScales[i].Scale = s.icon / 50 end
			y += high
		end
		local b = s.button
		local h = y + 24 + b[2] + 60
		note.Size, note.SliceScale = UDim2.fromOffset(w, h), math.min(1, w / 1024)
		PaperUI.set(gotIt, { Size = UDim2.fromOffset(b[1], b[2]), Position = UDim2.fromOffset(w / 2, h - 60 - b[2] / 2) })
		gotIt.Label.TextSize = b[3]
		return Vector2.new(w, h)
	end

	-- around = { card = { low, high }, box = { low, high } } in sheet pixels: the card stays lit where it is; the note
	-- goes in the room beside it, on the side with more. first: the frame rings the box and the arrow beside it, over
	-- the card, points at it. closed(): called when it goes.
	function self.show(around, first, closed)
		onClosed, self.showing = closed, true
		frame.Visible, arrow.Visible = first == true, first == true
		local s = SIZES[PaperUI.isPhone() and "phone" or "pc"]
		local low, high = around.card[1], around.card[2]
		lit = { low, high }
		-- the frame's band lies on the box's printed edge; a little less on the left, where "REPORT CARD" ends
		local fLow, fHigh = around.box[1] - Vector2.new(10, 18), around.box[2] + Vector2.new(18, 18)
		frame.Position, frame.Size = UDim2.fromOffset((fLow.X + fHigh.X) / 2, (fLow.Y + fHigh.Y) / 2), UDim2.fromOffset(fHigh.X - fLow.X, fHigh.Y - fLow.Y)
		local right = PaperUI.W - high.X > low.X
		local size = shape(s, (right and PaperUI.W - high.X or low.X) - 60)
		local x = right and high.X + 30 + size.X / 2 or low.X - 30 - size.X / 2
		local y = math.clamp((fLow.Y + fHigh.Y) / 2 + size.Y / 2 - 140, 30 + size.Y / 2, PaperUI.H - 30 - size.Y / 2)
		note.Position = UDim2.fromOffset(x, y)
		PaperUI.pointArrow(arrow, Vector2.new(x, (fLow.Y + fHigh.Y) / 2), fLow, fHigh, 1)
		cover.Visible, dim.Enabled = true, true
		require(script.Parent.Audio).opened("paper")
		shade()
		-- The mouse is free while it shows, even mid-flight, so Got it! can be clicked (Alan 2026-12-05); the plane holds
		-- its fire meanwhile (the same switch as a menu over the game).
		if Root:GetAttribute("OverlayOpen") ~= true then
			self.freed = true
			Root:SetAttribute("OverlayOpen", true); Root.RoundAction:FireServer("overlay", true)
		end
		-- It puts itself away after 15 s (Alan 2026-12-05), so an unread help never holds up what comes after it.
		local token = {}
		self.token = token
		task.delay(15, function() if self.showing and self.token == token then hide() end end)
	end
	self.hide = hide
	return self
end

return TallyHelp
