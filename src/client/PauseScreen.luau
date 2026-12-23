-- In-match quick menu: a clipboard over the dimmed game (the match keeps going behind it).
-- "Go to menu" doesn't ask: the match waits for you, only the plane in the air and its streak end (Alan 2026-12-22).
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Art = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local PauseScreen = {}

-- api = { resume(), hangar(), boosts(), settings(), feedback(), shop(), leave() }
function PauseScreen.new(playerGui, api)
	local cover, sheet = PaperUI.screen(playerGui, "PauseScreen", {})
	cover.Parent.DisplayOrder = 11 -- over the Hangar it was opened on (MenuController: Esc keeps the Hangar underneath)
	local image, words, button = PaperUI.image, PaperUI.words, PaperUI.button
	local function blocker(parent, wide) -- takes every tap beside the buttons (2026-12-20: the goals board and the chest behind opened)
		local all = Instance.new("TextButton")
		all.Name, all.Text, all.BackgroundTransparency, all.AutoButtonColor, all.ZIndex = "Blocker", "", 1, false, 0
		all.AnchorPoint, all.Position, all.Size, all.Parent = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(wide, wide), parent
		return all
	end
	blocker(cover, 1)
	local strip = Art.mainmenu.strip
	local board = image(sheet, "Clipboard", Art.ingame.clipboard, 610, 40, 700, 1000, 0)
	local title = PaperUI.loud(words(sheet, "Title", "Still flying!", 700, 215, 520, 90, 70))
	title.TextXAlignment = Enum.TextXAlignment.Center
	local note = words(sheet, "Note", "Your plane keeps flying and can be hit while this is open.", 700, 300, 520, 80, 30)
	note.TextXAlignment, note.TextWrapped = Enum.TextXAlignment.Center, true
	PaperUI.phone(note, { Position = UDim2.fromOffset(690, 296), Size = UDim2.fromOffset(540, 104), TextSize = 40 }) -- was 10 points on a phone
	local pieces = { board, title, note,
		button(sheet, "Resume", strip.yellow, "Keep flying", 700, 400, 520, 120, -1, api.resume, 72),
		button(sheet, "Hangar", strip.blue, "Hangar", 715, 530, 490, 100, 1, api.hangar, 44),
		button(sheet, "Shop", strip.green, "Shop", 715, 640, 490, 100, -1, api.shop, 72), -- (the shop was on the main menu only: Alan 2026-12-22)
		button(sheet, "Settings", strip.blue, "Settings", 715, 750, 490, 100, 1, api.settings, 44),
		button(sheet, "Leave", strip.red, "Go to menu", 715, 860, 490, 100, -0.5, api.leave, 64),
	}
	-- Two on a row (Alan 2026-12-19: Boosts beside the Hangar), together as wide as Keep flying: `left` narrows to its half.
	local function beside(left, name, id, label, press)
		local at, half, tall = left.Position, left.Size.X.Offset * 0.46, left.Size.Y.Offset
		PaperUI.set(left, { Position = at - UDim2.fromOffset(half / 2 + 3, 0), Size = UDim2.fromOffset(half, tall) })
		local right = button(sheet, name, id, label, at.X.Offset + 3, at.Y.Offset - tall / 2, half, tall, -1, press, 44)
		table.insert(pieces, table.find(pieces, left) + 1, right)
		return right
	end
	require(script.Parent.BoostsScreen).count(beside(sheet.Hangar, "Boosts", strip.yellow, "Boosts", api.boosts), 36, 64)
	beside(sheet.Settings, "Feedback", strip.yellow, "Feedback", api.feedback)
	PaperUI.popIn(cover, pieces)

	local self = { frame = cover }
	-- In the Range there's no match to leave: say what Leave does there (Alan 2026-10-28).
	local leave = sheet:FindFirstChild("Leave")
	function self.update()
		local Root = game.ReplicatedStorage.FlyFightPaper
		local range = Root:GetAttribute("TutorialOpen") == true and Root:GetAttribute("TutorialLesson") == "range"
		leave.Label.Text = range and "Leave Range" or "Go to menu"
	end
	return self
end

return PauseScreen
