-- The beta's welcome (Alan 2026-12-12, docs/plan/BETA-TESTER-REWARD-PLAN.md "The beta welcome"): once, on a player's
-- first visit, before the main menu can be used. Two notebook sheets and one button: this is a beta and things will
-- change; the time capsule, its goals and where to see them again. "Got it" saves it as read (the save's betaWelcome).
-- Everything behind is dimmed and takes no taps. A PC shows both sheets whole; a phone shows them at a readable size
-- and scrolls down to the button. Studio saves nothing, so there it shows from Dev > Time capsule > "Beta welcome".
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local UIArt = require(Root.Shared.UIAssets)
local Capsule = require(Root.Shared.Capsule)
local PaperUI = require(script.Parent.PaperUI)
local ScreenFit = require(script.Parent.ScreenFit)
local BetaWelcome = {}

local SHEET_W, SHEET_H, GAP = 650, 872, 50 -- the unlock moment's notebook sheet (763 x 1024 picture), twice
local W, H = SHEET_W * 2 + GAP, SHEET_H + 24 + 104 -- the two sheets and the button under them
local LEFT, RIGHT, TOP = 62, 34, 74 -- the sheet's plain paper: right of its holes, under its torn top
local INNER = SHEET_W - LEFT - RIGHT
local BODY, LETTER_BODY = 34, 40 -- the letter has fewer words than the list: bigger, so both sheets are full
-- The photo piece's sky-blue picture area, as shares of the piece (DeskHangar's measure of deskmenu/photo.png).
local BLUE = { 41 / 464, 50 / 384, 422 / 464, 306 / 384 }
local PHOTO_W, PHOTO_H = 236, 195

local LETTER = { -- (Alan's OK'd draft 2, 2026-12-12)
	"This game isn't finished. You are playing it early, and that helps us make it better.",
	"Things will change. Updates may change how weapons work, what things cost and how the game plays.",
	"We want you to keep your progress when the full game comes out. If the beta shows we need big changes, it may have to be reset. Your time capsule is yours either way.",
	"Thank you for testing it with us.",
}

local showing = false
function BetaWelcome.showing() return showing end

-- A column of pieces down a sheet's plain paper, each as tall as its words.
local function column(sheet, width, gap)
	local box = Instance.new("Frame")
	box.Name, box.BackgroundTransparency = "Column", 1
	box.Position, box.Size, box.Parent = UDim2.fromOffset(LEFT, TOP), UDim2.fromOffset(width, SHEET_H - TOP - 40), sheet
	local list = Instance.new("UIListLayout")
	list.SortOrder, list.Padding, list.Parent = Enum.SortOrder.LayoutOrder, UDim.new(0, gap or 14), box
	return box
end
local order = 0
local function line(box, name, text, size, align, loud)
	order += 1
	local label
	if loud then
		label = PaperUI.loud(PaperUI.words(box, name, text, 0, 0, box.Size.X.Offset, 0, size))
		label.TextXAlignment = align
	else
		label = PaperUI.ink(box, name, text, 0, 0, box.Size.X.Offset, 0, size, align)
	end
	label.TextWrapped, label.AutomaticSize, label.LayoutOrder = true, Enum.AutomaticSize.Y, order
	label.TextYAlignment = Enum.TextYAlignment.Top
	return label
end

-- The time capsule itself, as a taped photo: the real box (assets/models/capsule) seen from its padlock side.
local function photo(sheet, x, y)
	local piece = PaperUI.image(sheet, "Photo", UIArt.deskMenu.photo, x, y, PHOTO_W, PHOTO_H, 3)
	piece.ScaleType = Enum.ScaleType.Stretch -- (as the desk's photo is drawn)
	local view = Instance.new("ViewportFrame")
	view.Name, view.BackgroundTransparency = "Box", 1
	view.Position = UDim2.fromOffset(PHOTO_W * BLUE[1], PHOTO_H * BLUE[2])
	view.Size = UDim2.fromOffset(PHOTO_W * (BLUE[3] - BLUE[1]), PHOTO_H * (BLUE[4] - BLUE[2]))
	view.Ambient, view.LightColor, view.LightDirection = Color3.fromRGB(150, 150, 160), Color3.fromRGB(255, 250, 235), Vector3.new(-0.6, -1, -0.4)
	view.Parent = piece
	local source = Root:FindFirstChild("Assets") and Root.Assets:FindFirstChild("TimeCapsule")
	if not source then return piece end
	local world = Instance.new("WorldModel")
	world.Parent = view
	local model = source:Clone()
	model.Parent = world
	local camera = Instance.new("Camera")
	camera.FieldOfView, camera.Parent, view.CurrentCamera = 30, view, camera
	local box, size = model:GetBoundingBox()
	local distance = math.max(size.X, size.Y, size.Z) / 2 * 1.02 / math.sin(math.rad(15))
	-- From the padlock's side, a little above and to one side, rolled with the photo's turn.
	camera.CFrame = CFrame.new(box.Position) * CFrame.Angles(0, math.rad(BetaWelcome.YAW), 0) * CFrame.Angles(math.rad(-18), 0, 0)
		* CFrame.new(0, 0, distance) * CFrame.Angles(0, 0, math.rad(3))
	return piece
end
BetaWelcome.YAW = 150 -- degrees: the padlock is on the model's -Z side, the sword on its +X side; both show from here

-- profile: the player's save as the menu has it (its capsule ticks the goals already done). done(): after "Got it".
function BetaWelcome.show(playerGui, profile, done)
	if showing then return end
	showing = true
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "BetaWelcome", true, false, 30
	local dim = Instance.new("TextButton") -- (a button so taps behind it land nowhere)
	dim.Name, dim.Text, dim.AutoButtonColor, dim.BorderSizePixel = "Dim", "", false, 0
	dim.BackgroundColor3, dim.BackgroundTransparency, dim.Size, dim.Parent = Color3.new(0, 0, 0), 0.45, UDim2.fromScale(1, 1), gui
	local scroll = Instance.new("ScrollingFrame")
	scroll.Name, scroll.BackgroundTransparency, scroll.BorderSizePixel, scroll.Size = "Scroll", 1, 0, UDim2.fromScale(1, 1)
	scroll.ScrollingDirection, scroll.ScrollBarThickness, scroll.Parent = Enum.ScrollingDirection.Y, 8, gui
	local group = Instance.new("Frame")
	group.Name, group.BackgroundTransparency, group.AnchorPoint, group.Size = "Papers", 1, Vector2.new(0.5, 0), UDim2.fromOffset(W, H)
	local fit = Instance.new("UIScale")
	fit.Parent, group.Parent = group, scroll

	-- Sheet 1: the letter.
	local letter = Instance.new("Frame")
	letter.Name, letter.BackgroundTransparency, letter.Size, letter.Rotation, letter.Parent = "Letter", 1, UDim2.fromOffset(SHEET_W, SHEET_H), -1, group
	PaperUI.image(letter, "Sheet", UIArt.unlock.sheet, 0, 0, SHEET_W, SHEET_H)
	local a = column(letter, INNER - 18, 26) -- (its long lines stay clear of the torn right edge)
	line(a, "Title", "Welcome to First Fold!", 70, Enum.TextXAlignment.Center, true)
	line(a, "Under", "The beta test of Fly Fight Paper", 42, Enum.TextXAlignment.Center)
	for i, text in LETTER do line(a, "Line" .. i, text, LETTER_BODY, Enum.TextXAlignment.Left) end

	-- Sheet 2: the time capsule, its photo beside the title, the goals with their boxes.
	local capsule = Instance.new("Frame")
	capsule.Name, capsule.BackgroundTransparency, capsule.Size, capsule.Rotation = "Capsule", 1, UDim2.fromOffset(SHEET_W, SHEET_H), 1.2
	capsule.Position, capsule.Parent = UDim2.fromOffset(SHEET_W + GAP, 0), group
	PaperUI.image(capsule, "Sheet", UIArt.unlock.sheet, 0, 0, SHEET_W, SHEET_H)
	photo(capsule, SHEET_W - RIGHT - PHOTO_W - 4, TOP + 8)
	local b = column(capsule, INNER, 9) -- (tight: its last line must clear the tape on the bottom corner)
	local head = Instance.new("Frame") -- (beside the photo)
	head.Name, head.BackgroundTransparency, head.Size, head.AutomaticSize = "Head", 1, UDim2.fromOffset(INNER - PHOTO_W - 16, 0), Enum.AutomaticSize.Y
	local headList = Instance.new("UIListLayout")
	headList.SortOrder, headList.Padding, headList.Parent = Enum.SortOrder.LayoutOrder, UDim.new(0, 4), head
	order += 1
	head.LayoutOrder, head.Parent = order, b
	line(head, "Title", "Your beta time capsule", 56, Enum.TextXAlignment.Left, true)
	line(head, "Intro", "Finish these before the beta ends and the capsule is yours:", BODY, Enum.TextXAlignment.Left)
	local goals = Instance.new("Frame")
	goals.Name, goals.BackgroundTransparency = "Goals", 1
	order += 1
	goals.LayoutOrder, goals.Parent = order, b
	local rows = Capsule.progress(profile and profile.capsule)
	local ROW = 40
	goals.Size = UDim2.fromOffset(INNER, #rows * ROW)
	for i, row in rows do
		local y = (i - 1) * ROW
		local tick = Instance.new("Frame") -- a hand-drawn box, a little turned
		tick.Name, tick.BackgroundTransparency, tick.Rotation = "Box" .. i, 1, (i % 2 == 0) and 3 or -2
		tick.Position, tick.Size, tick.Parent = UDim2.fromOffset(4, y + 7), UDim2.fromOffset(26, 26), goals
		local edge = Instance.new("UIStroke")
		edge.Color, edge.Thickness, edge.LineJoinMode, edge.Parent = PaperUI.INK, 3, Enum.LineJoinMode.Round, tick
		if row.done then PaperUI.image(goals, "Tick" .. i, UIArt.settings.check, 0, y - 4, 44, 44) end
		PaperUI.ink(goals, "Goal" .. i, row.text, 48, y, INNER - 48 - 86, ROW, 31, Enum.TextXAlignment.Left)
		if row.counted then PaperUI.ink(goals, "Count" .. i, row.have .. "/" .. row.need, INNER - 86, y, 86, ROW, 31, Enum.TextXAlignment.Right) end
	end
	line(b, "Locked", "It stays locked until the full game comes out. Then it opens: a secret skin and trail that will never be given out again.", BODY, Enum.TextXAlignment.Left)
	line(b, "Where", "See your progress any time:\nHangar > Customize > Skins > Secret.", BODY, Enum.TextXAlignment.Left)

	local function close()
		if not showing then return end
		showing = false
		gui:Destroy()
		Root.RoundAction:FireServer("lessonDone", "betaWelcome")
		if done then done() end
	end
	local got = PaperUI.button(group, "GotIt", UIArt.mainmenu.strip.green, "Got it", W / 2 - 190, SHEET_H + 24, 380, 96, -1, close, 56)
	got.Label.TextColor3 = Color3.new(1, 1, 1)
	PaperUI.blackOutline(got.Label)

	-- A PC shows it all at once. A phone (a short, wide screen) fills the width instead, so the words stay readable,
	-- and scrolls down to the button.
	local function size()
		local view = gui.AbsoluteSize
		if view.X < 2 then return end
		local wide = (view.X - 30) / W
		local whole = math.min(wide, (view.Y - 30) / H, 1.15)
		local s = PaperUI.isPhone() and math.min(wide, 0.62) or whole
		fit.Scale = s
		local tall = H * s + 30
		scroll.CanvasSize = UDim2.fromOffset(0, math.max(tall, view.Y))
		group.Position = UDim2.new(0.5, 0, 0, math.max(15, (view.Y - H * s) / 2))
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
	ScreenFit.watch(size)
	gui.Parent = playerGui
	size()
end

return BetaWelcome
