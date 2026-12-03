-- First visit (Alan 2026-12-02, docs/plan/FIRST-MINUTES-PLAN.md pieces 1 and 3; it replaces the "Want a quick
-- tutorial?" question): a brand-new account is led, not asked. The tutorial's crayon frame breathes round the one thing
-- to press, the crayon arrow sits beside it, and one line on a sticky note waits in the free space beside that. Nothing
-- dims, freezes or moves (a help note never moves the screen, Alan 2026-12-02). In order: Play on the main menu; at
-- the desk, Switch to presets, then Fighter, then LAUNCH. LAUNCH (or Enter) at any point ends it, saved as
-- tipFirstVisit, with tipDesk (the desk's match tip says the same thing). New = no match played and not yet seen.
-- Studio saves nothing, so there it shows only after the dev button "Dev: first visit" (DevTools).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Art = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local ScreenFit = require(script.Parent.ScreenFit)
local FirstVisit = { atMenu = false }

-- Each step's line and the side of its button the note goes on (the free space there).
local STEPS = {
	play = { text = "Press Play to fly!", side = "left" },
	switch = { text = "Press Switch to presets to pick a plane.", side = "right" },
	fighter = { text = "Pick a plane. Fighter is a good first one.", side = "right" },
	launch = { text = "Press LAUNCH to fly!", side = "up" },
}
local WORDS, PAD, TOP, BOTTOM = 44, 54, 70, 44 -- at 1080p: letters, the note's side margins, under its tape, its bottom

local desk -- DeskHangar's pieces (FirstVisit.desk)
local profile, done = nil, false

local function isNew()
	if done then return false end
	if RunService:IsStudio() then return Root:GetAttribute("DevFirstVisit") == true end
	local stats, lessons = profile and profile.statistics, profile and profile.lessons
	return type(stats) == "table" and stats.matches == 0 and type(lessons) == "table" and lessons.tipFirstVisit ~= true
end

-- The step showing now and the button it rings, or nil.
local function current(player)
	if not isNew() or player:GetAttribute("Welcome") or player:GetAttribute("Routing") then return nil end -- (a friend's welcome note first)
	if FirstVisit.atMenu and not player:GetAttribute("InMatch") then
		local board = player.PlayerGui:FindFirstChild("MenuBoard")
		local play = board and board:FindFirstChild("Play", true)
		return play and play.Visible and "play", play
	end
	if not desk or not desk.cover.Visible or Root:GetAttribute("OverlayOpen") or Root:GetAttribute("TutorialOpen") then return nil end
	if player:GetAttribute("SelectedClass") ~= nil then return "launch", desk.launch end
	if desk.presets.Visible then return "fighter", desk.fighter end
	return "switch", desk.switch.Visible and desk.switch or nil
end

function FirstVisit.start(playerGui)
	local player = Players.LocalPlayer
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "FirstVisit", true, false, 12, false -- over the menu board (10)
	gui.ScreenInsets, gui.Parent = Enum.ScreenInsets.None, playerGui
	local frame = PaperUI.image(gui, "Frame", Art.tutorial.frameBox, 0, 0, 10, 10)
	frame.ScaleType, frame.SliceCenter = Enum.ScaleType.Slice, Rect.new(64, 64, 448, 192)
	local arrow = PaperUI.image(gui, "Arrow", Art.tutorial.arrow, 0, 0, 150, 94)
	local note = PaperUI.image(gui, "Note", Art.ingame.stickyWide, 0, 0, 10, 10, -1.5)
	note.ScaleType, note.SliceCenter = Enum.ScaleType.Slice, Rect.new(120, 120, 880, 280) -- (tape and peeled corner keep their shape)
	-- The game's usual white letters with a dark edge (Alan 2026-12-02), on one line.
	local words = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(note, "Words", "", 0, 0, 10, 10, WORDS)))
	words.TextColor3, words.TextXAlignment = Color3.new(1, 1, 1), Enum.TextXAlignment.Center
	for _, piece in { frame, arrow, note, words } do piece.AnchorPoint = Vector2.new(0.5, 0.5) end

	-- Each line's width at 1080p, measured once (it never changes).
	local widths = {}
	task.spawn(function()
		for key, step in STEPS do
			local params = Instance.new("GetTextBoundsParams")
			params.Text, params.Font, params.Size, params.Width = step.text, PaperUI.font, WORDS, 1e5
			local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
			widths[key] = ok and bounds.X or #step.text * WORDS * 0.5
		end
	end)

	Root:WaitForChild("ProfileView").OnClientEvent:Connect(function(view)
		if type(view) == "table" then profile = view end
	end)
	Root:GetAttributeChangedSignal("DevFirstVisit"):Connect(function() if Root:GetAttribute("DevFirstVisit") then done = false end end)

	RunService.RenderStepped:Connect(function()
		local key, target = current(player)
		gui.Enabled = (key and target and widths[key] and target.AbsoluteSize.X > 0) == true
		if not gui.Enabled then return end
		local s = ScreenFit.scale(ScreenFit.NOTE)
		local origin = gui.AbsolutePosition
		local low = target.AbsolutePosition - origin
		local high = low + target.AbsoluteSize
		local t = os.clock()
		-- The ring: round the button with a little room, breathing and wobbling to catch the eye (the lessons' look).
		local room, breathe = Vector2.new(22, 22) * s, 1 + 0.035 * math.sin(t * 5.5)
		local box = (high - low + room * 2) * breathe
		frame.Position, frame.Size = UDim2.fromOffset((low.X + high.X) / 2, (low.Y + high.Y) / 2), UDim2.fromOffset(box.X, box.Y)
		frame.Rotation, frame.SliceScale = 0.8 * math.sin(t * 2.3), 0.45 * s
		-- The note: as wide as its line, in the free space on its side, its near edge clear of the arrow.
		local step = STEPS[key]
		local size = Vector2.new(widths[key] + PAD * 2, TOP + WORDS * 1.35 + BOTTOM) * s
		note.Size, note.SliceScale = UDim2.fromOffset(size.X, size.Y), 0.5 * s -- (the tape's corner stays above the words)
		words.Size, words.Position = UDim2.fromOffset(size.X - PAD * 2 * s, WORDS * 1.35 * s), UDim2.fromOffset(size.X / 2, (TOP + WORDS * 0.675) * s)
		words.TextSize = math.floor(WORDS * s)
		local gap, middle = (70 + 75 + 34) * s, (low + high) / 2
		local at = step.side == "left" and Vector2.new(low.X - gap - size.X / 2, middle.Y)
			or step.side == "right" and Vector2.new(high.X + gap + size.X / 2, middle.Y)
			or Vector2.new(middle.X, low.Y - gap - size.Y / 2)
		local screen = gui.AbsoluteSize
		at = Vector2.new(math.clamp(at.X, size.X / 2 + 12, screen.X - size.X / 2 - 12), math.clamp(at.Y, size.Y / 2 + 12, screen.Y - size.Y / 2 - 12))
		note.Position = UDim2.fromOffset(at.X, at.Y)
		-- The arrow by the button, pointing in at it from the note's side, nudging toward it.
		arrow.Size = UDim2.fromOffset(150 * s, 94 * s)
		PaperUI.pointArrow(arrow, at, low, high, s)
		local tip = Vector2.new(arrow.Position.X.Offset, arrow.Position.Y.Offset)
		local toward = (middle - tip).Magnitude > 1 and (middle - tip).Unit or Vector2.zero
		local nudge = toward * (8 * s * math.sin(t * 6))
		arrow.Position = UDim2.fromOffset(tip.X + nudge.X, tip.Y + nudge.Y)
	end)
end

-- DeskHangar's pieces: { cover, switch, presets (the presets' cork board), fighter (Fighter's photo), launch }.
function FirstVisit.desk(pieces)
	desk = pieces
end

-- LAUNCH was pressed (the desk's button or Enter): the first visit is over.
function FirstVisit.launched()
	if not isNew() then return end
	done = true
	Root:SetAttribute("DevFirstVisit", nil)
	if RunService:IsStudio() then return end
	Root.RoundAction:FireServer("lessonDone", "tipFirstVisit")
	Root.RoundAction:FireServer("lessonDone", "tipDesk")
end

-- Still new (MenuController holds the Gift Calendar back until the first match is over).
FirstVisit.isNew = isNew

return FirstVisit
