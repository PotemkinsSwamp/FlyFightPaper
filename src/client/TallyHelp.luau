-- How tally marks work (Alan's design, 2026-12-02; docs/plan/TALLY-MARKS-PLAN.md). On an account's first report card
-- the rest of the screen dims, the tutorial's crayon frame rings your card's tally box, the arrow beside it points at
-- it, and the note sits in the room beside the card (the card never moves: Alan 2026-12-02). After that a "?" is written in the box's
-- corner and a tap anywhere on the box shows the same note in the middle of the screen. Only Got it puts it away.
-- Pieces the game already has: the welcome note's sticky note and green strip, the tutorial's frame and arrow.
local TextService = game:GetService("TextService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Art = require(Root.Shared.UIAssets)
local Economy = require(Root.Generated.Economy)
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
-- Sheet pixels. PC: words as the welcome note's; phones (the sheet drawn at about a third): about 1.4 times bigger.
local SIZES = {
	pc = { w = 1000, title = 66, line = 44, pitch = 62, top = 112, button = { 300, 96, 50 } },
	phone = { w = 1200, title = 92, line = 60, pitch = 82, top = 124, button = { 380, 120, 66 } },
}
local DIM = Color3.fromRGB(20, 14, 8)

function TallyHelp.new(playerGui)
	-- Two layers: the dim (and a wall that catches every tap but Got it: memory "overlays catch taps") under the note's.
	-- The first time the dim is four panels round your card, so it stays lit. (In one layer a dim under the note's
	-- sheet drew nothing, nor did the tutorial's one-frame spotlight, a 4000-wide outline: Edit 2026-12-02.)
	local dim = Instance.new("ScreenGui")
	dim.Name, dim.IgnoreGuiInset, dim.ResetOnSpawn, dim.Enabled = "TallyHelpDim", true, false, false
	dim.ScreenInsets, dim.DisplayOrder, dim.Parent = Enum.ScreenInsets.None, 7, playerGui -- over the report card (6)
	local shades, lit = {}, nil
	for i = 1, 4 do
		local shade = Instance.new("Frame")
		shade.Name, shade.BackgroundColor3, shade.BackgroundTransparency, shade.BorderSizePixel = "Shade" .. i, DIM, 0.45, 0
		shade.Parent, shades[i] = dim, shade
	end
	local wall = Instance.new("TextButton")
	wall.Name, wall.Text, wall.AutoButtonColor, wall.BackgroundTransparency = "Wall", "", false, 1
	wall.Size, wall.Parent = UDim2.fromScale(1, 1), dim
	local cover, sheet = PaperUI.screen(playerGui, "TallyHelp", {})
	cover.Parent.DisplayOrder, cover.BackgroundTransparency = 8, 1 -- over the dim, under the menus
	local self, onClosed = { showing = false }, nil
	local function shade()
		if not lit then -- the note in the middle: all dim
			shades[1].Position, shades[1].Size = UDim2.new(), UDim2.fromScale(1, 1)
			for i = 2, 4 do shades[i].Size = UDim2.new() end
			return
		end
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
	local title = PaperUI.loud(PaperUI.words(note, "Title", "Tally marks", 0, 0, 10, 10, 66))
	title.TextXAlignment = Enum.TextXAlignment.Center
	local lines = {}
	for i, text in TallyHelp.LINES do
		lines[i] = PaperUI.words(note, "Line" .. i, text, 0, 0, 10, 10, 44)
		lines[i].TextXAlignment, lines[i].TextWrapped = Enum.TextXAlignment.Center, true
	end
	local function hide()
		if not self.showing then return end
		self.showing, cover.Visible, dim.Enabled = false, false, false
		local told = onClosed
		onClosed = nil
		if told then told() end
	end
	local gotIt = PaperUI.button(note, "GotIt", Art.mainmenu.strip.green, "Got it!", 0, 0, 300, 96, -1, hide, 50)
	-- The words laid out on a note `w` wide: a line too long for it goes onto two and the paper grows taller (words
	-- never shrink). Returns the note's height. (Yields: measures the words.)
	local function shape(s, w)
		local function measure(text, width)
			local params = Instance.new("GetTextBoundsParams")
			params.Text, params.Font, params.Size, params.Width = text, PaperUI.font, s.line, width
			local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
			return ok and bounds.Y or 0
		end
		title.Position, title.Size, title.TextSize = UDim2.fromOffset(0, s.top), UDim2.fromOffset(w, s.title + 10), s.title
		local y = s.top + s.title + 24
		for _, label in lines do
			local one = measure(label.Text, 1e5)
			local rows = one > 0 and math.max(1, math.round(measure(label.Text, w - 60) / one)) or 1
			local high = s.pitch + (rows - 1) * one
			label.Position, label.Size, label.TextSize = UDim2.fromOffset(30, y), UDim2.fromOffset(w - 60, high), s.line
			y += high
		end
		local b = s.button
		local h = y + 30 + b[2] + 76
		note.Size, note.SliceScale = UDim2.fromOffset(w, h), s.w / 1024
		PaperUI.set(gotIt, { Size = UDim2.fromOffset(b[1], b[2]), Position = UDim2.fromOffset(w / 2, h - 76 - b[2] / 2) })
		gotIt.Label.TextSize = b[3]
		return h
	end

	-- around: nil = the note in the middle over a full dim; or { card = { low, high }, box = { low, high } } in sheet
	-- pixels: the card stays lit where it is, the frame rings the box with the arrow beside it, over the card, pointing
	-- at it from the note's side; the note in the room beside the card, on the side with more, as wide as fits there.
	function self.show(around, closed)
		onClosed, self.showing = closed, true
		frame.Visible, arrow.Visible, lit = around ~= nil, around ~= nil, nil
		local s = SIZES[PaperUI.isPhone() and "phone" or "pc"]
		if not around then
			shape(s, s.w)
			note.Position = UDim2.fromOffset(PaperUI.W / 2, PaperUI.H / 2)
		else
			local low, high = around.card[1], around.card[2]
			lit = { low, high }
			-- the frame's band lies on the box's printed edge; a little less on the left, where "REPORT CARD" ends
			local fLow, fHigh = around.box[1] - Vector2.new(10, 18), around.box[2] + Vector2.new(18, 18)
			frame.Position, frame.Size = UDim2.fromOffset((fLow.X + fHigh.X) / 2, (fLow.Y + fHigh.Y) / 2), UDim2.fromOffset(fHigh.X - fLow.X, fHigh.Y - fLow.Y)
			local right = PaperUI.W - high.X > low.X
			local w = math.min(s.w, (right and PaperUI.W - high.X or low.X) - 50)
			local h = shape(s, w)
			local x = right and high.X + 20 + w / 2 or low.X - 20 - w / 2
			local y = math.clamp((fLow.Y + fHigh.Y) / 2 + h / 2 - 140, 30 + h / 2, PaperUI.H - 30 - h / 2)
			note.Position = UDim2.fromOffset(x, y)
			PaperUI.pointArrow(arrow, Vector2.new(x, (fLow.Y + fHigh.Y) / 2), fLow, fHigh, 1)
		end
		cover.Visible, dim.Enabled = true, true
		shade()
	end
	self.hide = hide
	return self
end

return TallyHelp
