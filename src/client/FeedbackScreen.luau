-- The Feedback page (Alan 2026-12-19, docs/plan/BUG-REPORT-PLAN.md): opened from the main menu's small strip or the Menu's
-- in a match. Pick "Something's broken" or "I have an idea", type, Send; the server keeps it (server/Feedback). The papers
-- are the shop's (client/PaperPieces), in the same concept pixels (1672 x 941). The page starts just under Roblox's own
-- buttons and the typing box is near its top, so a phone's keyboard leaves what you write in view. What was
-- typed stays until it is sent, also when the page closes.
local LogService = game:GetService("LogService")
local RunService = game:GetService("RunService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local PaperUI = require(script.Parent.PaperUI)
local P = require(script.Parent.PaperPieces)
local Audio = require(script.Parent.Audio)
local Report = require(script.Parent.Report)

local MOST = 2000 -- letters, about a full page (server/Feedback checks it again; Alan 2026-12-20: 300 "isn't much")
local PICKS = {
	{ key = "bug", words = "Something's broken", ask = "What went wrong? What were you doing?" },
	{ key = "idea", words = "I have an idea", ask = "What would make the game better?" },
}
local ANSWERS = {
	sent = "Got it, thanks!", empty = "Write a few words first.", wait = "One a minute. Try again soon.",
	full = "That's ten today. Thank you! More tomorrow.", failed = "Couldn't send. Try again.",
}
local FeedbackScreen = {}

-- api = { back() }
function FeedbackScreen.new(playerGui, api)
	local cover, sheet = PaperUI.screen(playerGui, "FeedbackScreen", {})
	cover.Parent.DisplayOrder = 12 -- over the Menu's clipboard (11)
	local blocker = Instance.new("TextButton") -- takes every tap, so nothing behind can be pressed through the page
	blocker.Name, blocker.Text, blocker.BackgroundTransparency, blocker.AutoButtonColor = "Blocker", "", 1, false
	blocker.Size, blocker.ZIndex, blocker.Parent = UDim2.fromScale(1, 1), 0, cover

	local errors = {} -- the last few errors on this device, newest last
	LogService.MessageOut:Connect(function(message, kind)
		if kind ~= Enum.MessageType.MessageError then return end
		table.insert(errors, message:sub(1, 200))
		if #errors > 5 then table.remove(errors, 1) end
	end)

	local paper = P.note(sheet, 206, 116, 1466, 686, api.back)
	P.strip(paper, "Title", "tan", 54, 36, 334, 118, -1)
	P.say(paper.Title, "Words", "Feedback", 20, 0, 260, 82, 50, true)
	local picked, sending = PICKS[1], false
	local box, send, line, tabs = nil, nil, nil, {}
	local function say(text) line.Text = text end
	local function left()
		local more = MOST - (utf8.len(box.Text) or 0)
		return more > 200 and "Say as much as you like." or string.format("%d letters left", more)
	end
	local function pick(choice)
		picked = choice
		for _, each in PICKS do P.colour(tabs[each.key], each == choice and "yellow" or "cream2") end
		box.PlaceholderText = choice.ask
	end
	for i, each in PICKS do
		local x = 360 + (i - 1) * 380
		tabs[each.key] = P.button(paper, "Pick_" .. each.key, "cream2", x, 38, x + 364, 116, function() pick(each) end)
		P.say(tabs[each.key], "Words", each.words, 16, 0, 348, 78, 38, true)
	end
	local card = P.card(paper, "Writing", 4, 54, 136, 1206, 352)
	box = Instance.new("TextBox")
	box.Name, box.BackgroundTransparency, box.ClearTextOnFocus, box.Text = "Box", 1, false, "" -- (one paragraph: Enter puts the keyboard away)
	box.PlaceholderColor3, box.FontFace, box.TextColor3 = Color3.fromRGB(110, 92, 74), PaperUI.font, PaperUI.INK
	box.TextWrapped, box.TextXAlignment, box.TextYAlignment = true, Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
	box.TextSize = math.round(34 * P.K * 1.3)
	-- The box is far taller than its window on the card, and the window scrolls as far as the words go: a line with no room
	-- in its box isn't drawn at all, and what doesn't fit isn't counted in TextBounds.
	local WIDE, TALL = 1096 * P.K, 176 * P.K
	local window = Instance.new("ScrollingFrame")
	window.Name, window.BackgroundTransparency, window.BorderSizePixel, window.ScrollingDirection = "Window", 1, 0, Enum.ScrollingDirection.Y
	window.ScrollBarThickness, window.ScrollBarImageColor3, window.ElasticBehavior = 10, PaperUI.INK, Enum.ElasticBehavior.Never
	window.Position, window.Size, window.CanvasSize, window.Parent = UDim2.fromOffset(36 * P.K, 22 * P.K), UDim2.fromOffset(WIDE, TALL), UDim2.new(), card
	box.Size, box.Parent = UDim2.fromOffset(WIDE - 26, 6000), window
	local function fit()
		local scale = window.AbsoluteSize.X / WIDE
		if scale <= 0 then return end
		local tall = box.TextBounds.Y / scale + 8
		window.CanvasSize = UDim2.fromOffset(0, tall > TALL and tall or 0)
		-- Writing at the end keeps the last line in view; a change further up leaves the page where it was put.
		if box:IsFocused() and box.CursorPosition > #box.Text then window.CanvasPosition = Vector2.new(0, math.max(0, tall - TALL) * scale) end
	end
	box:GetPropertyChangedSignal("TextBounds"):Connect(fit)
	box:GetPropertyChangedSignal("CursorPosition"):Connect(fit) -- (typing moves it after the words have grown)
	P.strip(paper, "Note", "cream3", 54, 366, 1206, 434)
	P.say(paper.Note, "Words", "Basic device and game info is included to help us fix it. No personal details, please.", 20, 0, 1132, 68, 30, true)
	P.strip(paper, "Answer", "cream", 54, 450, 820, 534)
	line = P.say(paper.Answer, "Words", "", 24, 0, 742, 84, 38, true)

	local frames, since = 0, os.clock() -- the frame rate while the page is up, over the game or the menu behind it
	send = P.button(paper, "Send", "green", 846, 450, 1206, 534, function()
		if sending then return end
		if (utf8.len((box.Text:gsub("%s", ""))) or 0) < 3 then say(ANSWERS.empty); return end
		sending = true
		send.Words.Text = "Sending"
		local view = workspace.CurrentCamera.ViewportSize
		local facts = {
			device = string.format("%s%s %dx%d", require(script.Parent.ScreenFit).kind(), game:GetService("UserInputService").TouchEnabled and " touch" or "", view.X, view.Y),
			fps = frames / math.max(os.clock() - since, 0.1), screens = table.concat(Report.trail, " > "), errors = errors,
		}
		local reached, answer = pcall(function() return Root.FeedbackSend:InvokeServer(picked.key, box.Text, facts) end)
		answer = reached and ANSWERS[answer] and answer or "failed"
		sending = false
		send.Words.Text = "Send"
		if answer == "sent" then box.Text = ""; Audio.play("ding") end
		say(ANSWERS[answer])
		if answer == "sent" then
			task.wait(1.6)
			if cover.Visible and box.Text == "" and not box:IsFocused() then api.back() end
		end
	end)
	P.say(send, "Words", "Send", 16, 0, 344, 84, 46, true)
	box:GetPropertyChangedSignal("Text"):Connect(function()
		local letters = utf8.len(box.Text)
		if letters and letters > MOST then box.Text = box.Text:sub(1, utf8.offset(box.Text, MOST + 1) - 1); return end -- (comes back here)
		if not sending then say(left()) end
	end)
	pick(picked)
	say(left())

	cover:GetPropertyChangedSignal("Visible"):Connect(function()
		if not cover.Visible then box:ReleaseFocus(); return end
		frames, since = 0, os.clock()
		say(left())
		while cover.Visible do RunService.RenderStepped:Wait(); frames += 1 end
	end)
	return { frame = cover, update = function() end }
end

return FeedbackScreen
