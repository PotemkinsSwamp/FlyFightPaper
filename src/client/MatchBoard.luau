-- The charcoal boards of what players do to each other in a match (Alan 2026-12-16, docs/plan/PLAYER-INTERACTION-PLAN.md):
-- torn charcoal paper on a sheet in the subject's colour, a small tab on its top edge saying what it is. The fold cam's
-- RIVAL and CHALLENGE scores and the notices (MatchNotices) are all made here, from the Hangar's label paper.
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)

local MatchBoard = {}
local PLATE = 313 / 90 -- the label paper's own shape: never stretched
local CHARCOAL, WHITE = Color3.fromRGB(58, 54, 52), Color3.new(1, 1, 1)
MatchBoard.COLOURS = { -- (FlightHUD's MARKS use the same)
	wanted = Color3.fromRGB(225, 20, 35), bounty = Color3.fromRGB(255, 200, 40), challenge = Color3.fromRGB(50, 190, 85), rival = Color3.fromRGB(170, 85, 255),
}
local SHEET = { bounty = Color3.fromRGB(196, 34, 48), challenge = Color3.fromRGB(38, 140, 66), rival = Color3.fromRGB(132, 60, 214), unlock = Color3.fromRGB(36, 112, 214) } -- the paper under

-- parent: a ScreenGui. Sizes in 1080p units; `pop` is the board's UIScale. Returns the board:
--   frame, pop, height; paint(kind, tab): its colour and its tab's words (nil: no tab); say(...): words on it.
function MatchBoard.new(parent, name, width)
	local height = width / PLATE
	local frame = Instance.new("Frame")
	frame.Name, frame.BackgroundTransparency, frame.AnchorPoint = name, 1, Vector2.new(0.5, 0)
	frame.Size, frame.Visible, frame.Parent = UDim2.fromOffset(width, height), false, parent
	local pop = Instance.new("UIScale")
	pop.Parent = frame
	local function sheet(key, x, y, w, turn, colour)
		local paper = PaperUI.image(frame, key, Assets.hangarShelf.statLabel, x, y, w, w / PLATE, turn)
		paper.ScaleType, paper.ImageColor3 = Enum.ScaleType.Stretch, colour or WHITE
		return paper
	end
	local under = sheet("Under", -22, -6, width + 44, 1.2)
	sheet("Paper", 0, 0, width, -0.8, CHARCOAL)
	local board = { frame = frame, pop = pop, height = height }
	-- White words with the dark edge unless another colour is given, in a box at x, y.
	function board.say(key, text, x, y, w, h, size, colour, align, on)
		local label = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(on or frame, key, text, x, y, w, h, size)))
		label.TextColor3, label.TextXAlignment = colour or WHITE, align or Enum.TextXAlignment.Center
		return label
	end
	local tab = sheet("Tab", width / 2 - 150, -46, 300, -3)
	local tabWords = board.say("Words", "", 0, 0, 300, 300 / PLATE, 56, nil, nil, tab)
	tabWords.Size = UDim2.fromScale(1, 1)
	function board.paint(kind, text)
		under.ImageColor3, tab.ImageColor3 = SHEET[kind], SHEET[kind]
		tab.Visible, tabWords.Text = text ~= nil, text or ""
	end
	return board
end

return MatchBoard
