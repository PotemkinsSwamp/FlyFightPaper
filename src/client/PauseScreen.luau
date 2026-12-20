-- In-match quick menu: a clipboard over the dimmed game (the match keeps going behind it).
-- Leaving asks first on a sticky note, because it ends this life and streak.
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Art = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local PauseScreen = {}

-- api = { resume(), hangar(), boosts(), settings(), feedback(), leave() }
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
	local confirm = Instance.new("Frame")
	confirm.Name, confirm.BackgroundTransparency, confirm.Size, confirm.Visible = "Confirm", 1, UDim2.fromOffset(PaperUI.W, PaperUI.H), false
	confirm.ZIndex, confirm.Parent = 5, sheet
	local confirmPop = PaperUI.mover(confirm).scale -- the note pops in like every pop-up
	local pieces = { board, title, note,
		button(sheet, "Resume", strip.yellow, "Keep flying", 700, 400, 520, 120, -1, api.resume, 72),
		button(sheet, "Hangar", strip.blue, "Hangar", 715, 530, 490, 100, 1, api.hangar),
		button(sheet, "Settings", strip.green, "Settings", 715, 640, 490, 100, -1, api.settings),
		button(sheet, "Feedback", strip.yellow, "Feedback", 715, 750, 490, 100, 0.5, api.feedback),
		button(sheet, "Leave", strip.red, "Leave match", 715, 860, 490, 100, -0.5, function() confirm.Visible = true; PaperUI.popUp(function(k) confirmPop.Scale = k end) end, 64),
	}
	-- Boosts shares the Hangar's row (Alan 2026-12-19): the two halves of that strip's own box.
	local hangar = sheet.Hangar
	local at, half, tall = hangar.Position, hangar.Size.X.Offset * 0.46, hangar.Size.Y.Offset -- (together as wide as Keep flying)
	PaperUI.set(hangar, { Position = at - UDim2.fromOffset(half / 2 + 3, 0), Size = UDim2.fromOffset(half, tall) })
	local boosts = button(sheet, "Boosts", strip.yellow, "Boosts", at.X.Offset + 3, at.Y.Offset - tall / 2, half, tall, -1, api.boosts, 44)
	hangar.Label.TextSize = 44
	require(script.Parent.BoostsScreen).count(boosts, 36, 64)
	table.insert(pieces, 5, boosts)
	-- The sticky note sits on top of the clipboard when you press Leave.
	blocker(confirm, 3).ZIndex = 1 -- (while it asks, only its own two answers can be pressed: a tap beside Stay opened the Hangar under it)
	image(confirm, "Sticky", Art.ingame.stickyNote, 660, 260, 600, 540, 3)
	local ask = words(confirm, "Ask", "Leave the match?\nYou keep what you earned, but this life and streak end.", 720, 350, 480, 230, 40)
	ask.TextXAlignment, ask.TextWrapped = Enum.TextXAlignment.Center, true
	button(confirm, "ConfirmLeave", strip.red, "Leave", 738, 610, 200, 100, -2, function() confirm.Visible = false; api.leave() end, 52)
	button(confirm, "CancelLeave", strip.green, "Stay", 964, 610, 200, 100, 2, function() confirm.Visible = false end, 52)
	PaperUI.popIn(cover, pieces)
	cover:GetPropertyChangedSignal("Visible"):Connect(function() if not cover.Visible then confirm.Visible = false end end)
	confirm:GetPropertyChangedSignal("Visible"):Connect(function() note.Visible = not confirm.Visible end) -- (its first letter peeked out beside the note)

	local self = { frame = cover }
	-- In the Range there's no match to leave: say what Leave does there (Alan 2026-10-28).
	local leave, matchAsk = sheet:FindFirstChild("Leave"), ask.Text
	function self.update()
		local Root = game.ReplicatedStorage.FlyFightPaper
		local range = Root:GetAttribute("TutorialOpen") == true and Root:GetAttribute("TutorialLesson") == "range"
		leave.Label.Text = range and "Leave Range" or "Leave match"
		ask.Text = range and "Leave the Range?\nBack to the main menu." or matchAsk
	end
	return self
end

return PauseScreen
