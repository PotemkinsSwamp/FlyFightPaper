-- The beta's welcome (Alan 2026-12-12, docs/plan/BETA-TESTER-REWARD-PLAN.md "The beta welcome"): once, on a player's
-- first visit, before the main menu can be used. Two notebook sheets and one button: this is a beta and things will
-- change; the time capsule, its goals and where to see them again. "Got it" saves it as read (the save's betaWelcome).
-- Everything behind is dimmed and takes no taps. Both sheets always show whole, as big as the screen allows, with no
-- scrolling (Alan 2026-12-12, on his phone: "needs to fit on the entire screen"), so the button is taped on the
-- letter's empty last lines. Studio saves nothing, so there it shows from Dev > Time capsule > "Beta welcome".
--
-- Written ON the notebook paper (Alan 2026-12-12: "it needs to look like it was written on that piece of paper"):
-- every line sits on one of the sheet's ruled lines, starts right of its red margin line and ends short of its torn
-- right edge. So the lines are broken by hand here, one per ruled line, and never wrap.
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local UIArt = require(Root.Shared.UIAssets)
local Capsule = require(Root.Shared.Capsule)
local PaperUI = require(script.Parent.PaperUI)
local BetaWelcome = {}

local SHEET_W, SHEET_H, GAP = 650, 872, 50 -- the unlock moment's notebook sheet (763 x 1024 picture), twice
local W, H = SHEET_W * 2 + GAP, SHEET_H -- the two sheets side by side
-- Measured on assets/ui/unlock/ready/sheet.png and brought to SHEET_W: the red margin line is at x 75 to 78, the torn
-- right edge comes in as far as x 621, and its 20 ruled lines are level but not evenly spaced (40 apart at the top,
-- 45 at the bottom), so each one's own height is kept (RULE, in the picture's pixels).
local K = SHEET_W / 763
local LEFT, RIGHT_EDGE = 92, 596 -- where words start (clear of the red line) and where they must end (clear of the edge)
local INNER = RIGHT_EDGE - LEFT
local RULE = { [0] = 144, 184, 224, 263, 306, 345, 386, 424, 464, 504, 550, 591, 632, 674, 720, 762, 805, 848, 892, 937 }
for k, y in RULE do RULE[k] = y * K end
local PITCH = 40 * K -- a line of writing's box
local BODY = 33 -- the writing, sized for the lines' spacing
local BIG = 47 -- the short list's writing (a phone's hangar page): a line tall, on every second ruled line
local DROP = 13 -- a line of writing's box ends this far under its ruled line, so its letters stand on the line
-- The photo piece's sky-blue picture area, as shares of the piece (DeskHangar's measure of deskmenu/photo.png).
local BLUE = { 41 / 464, 50 / 384, 422 / 464, 306 / 384 }
local PHOTO_W, PHOTO_H = 200, 165

-- (Alan's OK'd draft 2, 2026-12-12.) [ruled line, counted from 0] = its words.
local LETTER = {
	[0] = "The beta test of Fly Fight Paper",
	[2] = "This game isn't finished. You are playing it",
	[3] = "early, and that helps us make it better.",
	[5] = "Things will change. Updates may change how",
	[6] = "weapons work, what things cost and how the",
	[7] = "game plays.",
	[9] = "We want you to keep your progress when the",
	[10] = "full game comes out. If the beta shows we",
	[11] = "need big changes, it may have to be reset.",
	[12] = "Your time capsule is yours either way.",
	[14] = "Thank you for testing it with us.",
}
local CAPSULE = {
	[0] = "Finish these before the beta ends and the",
	[1] = "capsule is yours:",
	-- (lines 2 to 9: the eight goals)
	[11] = "It stays locked until the",
	[12] = "full game comes out. Then it",
	[13] = "opens: a secret skin and",
	[14] = "trail that will never be",
	[15] = "given out again.",
}
-- The sheet's last two ruled lines (17 and 18). The hangar's Secret page writes its own there (HangarCustomize).
local FOOT = { "See your progress any time:", "Hangar > Customize > Skins > Secret." }
local GOALS_FROM = 2

local showing = false
function BetaWelcome.showing() return showing end

-- One line of writing standing on ruled line k, from x to x + w. size: its writing, when not BODY.
local function write(sheet, name, text, k, x, w, align, size)
	local f = (size or BODY) / BODY
	return PaperUI.ink(sheet, name, text, x, RULE[k] + (DROP - PITCH) * f, w, PITCH * f, size or BODY, align or Enum.TextXAlignment.Left)
end
local function title(sheet, text)
	local label = PaperUI.loud(PaperUI.words(sheet, "Title", text, LEFT, RULE[0] - 80, INNER, 66, 54))
	label.TextXAlignment = Enum.TextXAlignment.Center -- (centred: clear of the tape on both top corners)
	return label
end

-- Turns and moves a viewport's camera until the model sits in the middle of the picture and fills `fill` of it.
local function centre(view, camera, model, fill)
	local corners = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			local half = part.Size / 2
			for _, sx in { -1, 1 } do for _, sy in { -1, 1 } do for _, sz in { -1, 1 } do
				table.insert(corners, part.CFrame * Vector3.new(half.X * sx, half.Y * sy, half.Z * sz))
			end end end
		end
	end
	local tan = math.tan(math.rad(camera.FieldOfView / 2))
	local aspect = view.Size.X.Offset / view.Size.Y.Offset
	for _ = 1, 4 do
		local lowX, highX, lowY, highY, depth = math.huge, -math.huge, math.huge, -math.huge, 0
		for _, point in corners do
			local p = camera.CFrame:PointToObjectSpace(point)
			local x, y = p.X / -p.Z, p.Y / -p.Z
			lowX, highX, lowY, highY = math.min(lowX, x), math.max(highX, x), math.min(lowY, y), math.max(highY, y)
			depth += -p.Z / #corners
		end
		local need = math.max((highX - lowX) / 2 / (tan * aspect), (highY - lowY) / 2 / tan) / fill
		camera.CFrame *= CFrame.new((lowX + highX) / 2 * depth, (lowY + highY) / 2 * depth, depth * (need - 1))
	end
end

-- The time capsule itself, as a taped photo: the real box (assets/models/capsule), its padlock and the sword showing.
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
	-- The padlock is on the model's -Z side and the sword on its +X side: both show from here, a little above.
	camera.CFrame = CFrame.new(box.Position) * CFrame.Angles(0, math.rad(150), 0) * CFrame.Angles(math.rad(-18), 0, 0)
		* CFrame.new(0, 0, size.Magnitude * 2)
	centre(view, camera, model, 0.84)
	return piece
end

-- The time capsule's sheet (SHEET_W x SHEET_H, not yet on a parent): the goals, a box to tick on each line, their
-- counts and the capsule's photo. profile: the player's save (its capsule ticks the goals already done). foot: its
-- last two lines, when not the welcome's. Also the hangar's Secret page (HangarCustomize).
-- short (a phone's hangar page, where the whole sheet's writing came out 7 px tall): only the title, the goals and
-- the foot's first line, in BIG writing on every second ruled line; a long goal breaks onto the next one.
function BetaWelcome.capsuleSheet(profile, foot, short)
	local capsule = Instance.new("Frame")
	capsule.Name, capsule.BackgroundTransparency, capsule.Size = "Capsule", 1, UDim2.fromOffset(SHEET_W, SHEET_H)
	PaperUI.image(capsule, "Sheet", UIArt.unlock.sheet, 0, 0, SHEET_W, SHEET_H)
	title(capsule, "Your beta time capsule")
	local size, f, step = short and BIG or BODY, short and BIG / BODY or 1, short and 2 or 1
	if short then
		write(capsule, "Foot1", (foot or FOOT)[1], 19, LEFT, INNER, nil, size)
	else
		for k, text in CAPSULE do write(capsule, "Line" .. k, text, k, LEFT, INNER) end
		for n, text in foot or FOOT do write(capsule, "Foot" .. n, text, 16 + n, LEFT, INNER) end
		photo(capsule, RIGHT_EDGE - PHOTO_W + 4, RULE[10] + 14) -- beside the "stays locked" lines
	end
	local k = short and 1 or GOALS_FROM
	for i, row in Capsule.progress(profile and profile.capsule) do
		local y = RULE[k] -- its ruled line
		local tick = Instance.new("Frame") -- a hand-drawn box standing on the line, a little turned
		tick.Name, tick.BackgroundTransparency, tick.Rotation = "Box" .. i, 1, (i % 2 == 0) and 3 or -2
		tick.Position, tick.Size, tick.Parent = UDim2.fromOffset(LEFT + 4, y - 23 * f), UDim2.fromOffset(20 * f, 20 * f), capsule -- (inside its own row: clear of the line above)
		local edge = Instance.new("UIStroke")
		edge.Color, edge.Thickness, edge.LineJoinMode, edge.Parent = PaperUI.INK, 3, Enum.LineJoinMode.Round, tick
		if row.done then PaperUI.image(capsule, "Tick" .. i, UIArt.settings.check, LEFT + 1, y - 31 * f, 32 * f, 32 * f) end
		local lines = { row.text }
		if short and #row.text > 30 then -- broken at the last space in its first 20 letters
			local cut = row.text:sub(1, 20):match("^.*() ")
			lines = { row.text:sub(1, cut - 1), row.text:sub(cut + 1) }
		end
		local count = row.counted and (short and 90 or 80) or 0 -- (the full sheet keeps the room on every row)
		for n, text in lines do
			write(capsule, "Goal" .. i .. (n > 1 and "b" or ""), text, k, LEFT + 36 * f, INNER - 36 * f - (short and count or 80), nil, size)
			k += step
		end
		if row.counted then write(capsule, "Count" .. i, row.have .. "/" .. row.need, k - step, RIGHT_EDGE - count, count, Enum.TextXAlignment.Right, size) end
	end
	return capsule
end

-- profile: the player's save as the menu has it (its capsule ticks the goals already done). done(): after "Got it".
function BetaWelcome.show(playerGui, profile, done)
	if showing then return end
	showing = true
	require(script.Parent.Audio).opened("paper")
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "BetaWelcome", true, false, 30
	local dim = Instance.new("TextButton") -- (a button so taps behind it land nowhere)
	dim.Name, dim.Text, dim.AutoButtonColor, dim.BorderSizePixel = "Dim", "", false, 0
	dim.BackgroundColor3, dim.BackgroundTransparency, dim.Size, dim.Parent = Color3.new(0, 0, 0), 0.45, UDim2.fromScale(1, 1), gui
	local group = Instance.new("Frame")
	group.Name, group.BackgroundTransparency, group.Size = "Papers", 1, UDim2.fromOffset(W, H)
	group.AnchorPoint, group.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
	local fit = Instance.new("UIScale")
	fit.Parent, group.Parent = group, gui

	-- Sheet 1: the letter.
	local letter = Instance.new("Frame")
	letter.Name, letter.BackgroundTransparency, letter.Size, letter.Rotation, letter.Parent = "Letter", 1, UDim2.fromOffset(SHEET_W, SHEET_H), -1, group
	PaperUI.image(letter, "Sheet", UIArt.unlock.sheet, 0, 0, SHEET_W, SHEET_H)
	title(letter, "Welcome to First Fold!")
	for k, text in LETTER do write(letter, "Line" .. k, text, k, LEFT, INNER, k == 0 and Enum.TextXAlignment.Center or nil) end

	-- Sheet 2: the time capsule.
	local capsule = BetaWelcome.capsuleSheet(profile)
	capsule.Rotation, capsule.Position, capsule.Parent = 1.2, UDim2.fromOffset(SHEET_W + GAP, 0), group

	local function close()
		if not showing then return end
		showing = false
		gui:Destroy()
		Root.RoundAction:FireServer("lessonDone", "betaWelcome")
		if done then done() end
	end
	-- On the letter's own empty lines (16 to 18), under "Thank you": a pop-up's button is on its paper.
	local got = PaperUI.button(letter, "GotIt", UIArt.mainmenu.strip.green, "Got it", LEFT + (INNER - 380) / 2, RULE[17] - 48, 380, 96, -1, close, 56)
	got.Label.TextColor3 = Color3.new(1, 1, 1)
	PaperUI.blackOutline(got.Label)

	-- Both sheets whole on every screen: as big as fits, never scrolled.
	local grow = 1
	local function size()
		local view = gui.AbsoluteSize
		if view.X < 2 then return end
		fit.Scale = math.min((view.X - 30) / W, (view.Y - 16) / H, 1.15) * grow
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
	gui.Parent = playerGui
	PaperUI.popUp(function(k) grow = k; size() end)
end

-- For the checks: every line of writing, to prove none is wider than the paper allows.
BetaWelcome.LINES = { LETTER, CAPSULE, FOOT }
BetaWelcome.INNER, BetaWelcome.BODY = INNER, BODY
-- The same notebook sheet's measures and writing, for the friend message (BeginnerMatch).
BetaWelcome.RULE, BetaWelcome.LEFT, BetaWelcome.write, BetaWelcome.title = RULE, LEFT, write, title
BetaWelcome.SHEET_W, BetaWelcome.SHEET_H = SHEET_W, SHEET_H

return BetaWelcome
