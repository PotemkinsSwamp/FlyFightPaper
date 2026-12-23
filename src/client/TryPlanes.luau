-- "Try a different plane!" (Alan 2026-12-22, docs/plan/HITS-AND-UPRIGHT-PLAN.md 3): once, from the second time a new player goes down
-- (Alan 2026-12-23: the first is the chest's; the chest goes first whenever it is due) with nobody to watch, one sheet of paper over the empty screen: the three presets open from the start, each a photo in its own paint
-- with one line and "Fly this", which puts you straight back up in it. Launch and Hangar stay under it and work at once (QuickLaunch
-- opens and shuts it); the X closes it. It does the job of the mechanic's call (FirstVisit.owed): a player gets one or the other.
-- The buy note's cream sheet and title strip, WearPicker's photos and torn labels. Studio: Dev > Rewards > "Try a plane".
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
local Looks = require(Root.Shared.LooksRules)
local PaperUI = require(script.Parent.PaperUI)
local PlanePhoto = require(script.Parent.PlanePhoto)
local TornPaper = require(script.Parent.TornPaper)
local FirstVisit = require(script.Parent.FirstVisit)
local Audio = require(script.Parent.Audio)
local Report = require(script.Parent.Report)

local TryPlanes = {}
-- Each preset and its one line (his words; tests/unit/TryPlanes.spec.luau checks they are true of the planes).
TryPlanes.LINES = {
	{ "fighter", "One more gun,\nhits harder" },
	{ "striker", "Fastest, but\ntears easily" },
	{ "scout", "Toughest, stays\nup longest" },
}
-- 1080p sizes. The sheet; a card's width, the room between two; the photos' top, under the title.
local W, H, CARD, GAP, TOP = 1380, 862, 384, 44, 116
local PHOTO, TAPE, LINE, FLY, FOOT = CARD * PlanePhoto.RATIO, 62, 134, 98, Vector2.new(780, 106)
local HUD = 112 -- a PC's match strip along the top, which the sheet stays under (a phone needs the room)
local TILTS = { -1.5, 1, -1 }
local DEAF = 0.5 -- seconds a tap on a plane or the X doesn't count for at first (a thumb was still on the stick)
local WHITE = Color3.new(1, 1, 1)

local gui, upSince, board, pop -- the sheet while it is up
function TryPlanes.up() return upSince and os.clock() - upSince end

function TryPlanes.due(downs)
	return RunService:IsStudio() and workspace:GetAttribute("DevTryPlanes") == true or downs > 1 and FirstVisit.owed()
end

local function torn(parent, name, paper, turn, x, y, w, h, tilt)
	local plate = Instance.new("Frame")
	plate.Name, plate.BackgroundTransparency, plate.Rotation = name, 1, tilt or 0
	plate.Position, plate.Size, plate.Parent = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), parent
	TornPaper.dress(plate, paper, turn)
	return plate
end
local function say(parent, text, w, h, size)
	local words = PaperUI.loud(PaperUI.words(parent, "Words", text, w * 0.08, h * 0.08, w * 0.84, h * 0.84, size))
	words.TextXAlignment, words.TextWrapped, words.ZIndex = Enum.TextXAlignment.Center, true, 3
	return words
end

-- fly(id): a plane was picked. shut(): the X.
function TryPlanes.open(fly, shut)
	TryPlanes.close()
	workspace:SetAttribute("DevTryPlanes", nil)
	FirstVisit.presetsShown()
	upSince = os.clock()
	local function press(answer, ...)
		if upSince and os.clock() - upSince >= DEAF then answer(...) end
	end
	gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "TryPlanes", true, false, 6
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	board = PaperUI.image(gui, "Sheet", Assets.ingame.prizePaper, 0, 0, W, H)
	board.AnchorPoint, board.ScaleType, board.SliceCenter, board.SliceScale = Vector2.new(0.5, 1), Enum.ScaleType.Slice, Rect.new(93, 93, 931, 379), W / 1024
	pop = Instance.new("UIScale")
	pop.Parent = board
	local title = PaperUI.image(board, "Title", Assets.mainmenu.strip.blue, (W - 860) / 2, -40, 860, 128, -1)
	title.ScaleType = Enum.ScaleType.Stretch
	local name = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(title, "Name", "Try a different plane!", 60, 12, 740, 100, 70)))
	name.TextColor3, name.TextXAlignment = WHITE, Enum.TextXAlignment.Center
	PaperUI.fitWords(name, 740)
	local left = (W - #TryPlanes.LINES * CARD - (#TryPlanes.LINES - 1) * GAP) / 2
	for i, line in TryPlanes.LINES do
		local id, class = line[1], Catalog:classById(line[1])
		local x, y, tilt = left + (i - 1) * (CARD + GAP), TOP, TILTS[i]
		PaperUI.image(board, "Photo" .. i, Assets.deskMenu.photo, x, y, CARD, PHOTO, tilt).ScaleType = Enum.ScaleType.Stretch
		local blue = PlanePhoto.BLUE
		local view = PlanePhoto.viewport(board, "Plane" .. i, x + CARD * blue[1], y + PHOTO * blue[2], CARD * (blue[3] - blue[1]), PHOTO * (blue[4] - blue[2]))
		view.ZIndex = 2
		task.spawn(PlanePhoto.show, view, class.loadout, 0.8, tilt, (Looks.flown(FirstVisit.looks(), "class:" .. id)))
		local tape = torn(board, "Name" .. i, "tape", i % 4, x + CARD * 0.16, y + PHOTO - TAPE - 4, CARD * 0.68, TAPE, tilt)
		tape.ZIndex = 3
		say(tape, class.name, CARD * 0.68, TAPE, 46)
		y += PHOTO + 10
		say(torn(board, "Line" .. i, "paleBlue", i % 4, x, y, CARD, LINE), line[2], CARD, LINE, 48)
		y += LINE + 12
		local go = PaperUI.button(board, "Fly" .. i, Assets.mainmenu.strip.green, "Fly this", x + (CARD - FLY * 3.84) / 2, y, FLY * 3.84, FLY, i == 2 and 1 or -1, function() press(fly, id) end, 58)
		PaperUI.blackOutline(go.Label).TextColor3 = WHITE
		-- The photo and its line are the button too.
		local tap = Instance.new("TextButton")
		tap.Name, tap.Text, tap.BackgroundTransparency, tap.AutoButtonColor, tap.ZIndex = "Card" .. i, "", 1, false, 5
		tap.Position, tap.Size, tap.Parent = UDim2.fromOffset(x, TOP), UDim2.fromOffset(CARD, PHOTO + 10 + LINE), board
		tap.Activated:Connect(function() press(fly, id) end)
	end
	say(torn(board, "Foot", "tape", 1, (W - FOOT.X) / 2, H - FOOT.Y - 38, FOOT.X, FOOT.Y), "Find them any time: Hangar, then Presets.", FOOT.X, FOOT.Y, 44)
	local close = PaperUI.button(board, "Close", Assets.mainmenu.boxRed, "X", W - 104, -30, 124, 124, 2, function() press(shut) end, 84)
	PaperUI.blackOutline(close.Label).TextColor3 = WHITE
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	Audio.opened("paper")
end

-- Every frame it is up: over the row of buttons (`row`: its height and the edge's, in 1080p sizes), as big as fits above them.
function TryPlanes.place(scale, row, k)
	if not gui then return end
	local view = gui.AbsoluteSize
	local top, foot = PaperUI.isPhone() and 0 or HUD * scale, view.Y - (row + 26) * scale -- (26: Hangar's tag stands over it)
	local fit = math.min(scale, (foot - top) / (H + 44), view.X / (W + 60)) -- (44: the title over its top edge)
	board.Position = UDim2.fromOffset(view.X / 2, foot - math.max(0, (foot - top) - (H + 44) * fit) / 2)
	pop.Scale = fit * k
end

function TryPlanes.close()
	if not gui then return end
	Report.view("presets pop-up", os.clock() - upSince)
	gui:Destroy()
	gui, upSince = nil, nil
end

return TryPlanes
