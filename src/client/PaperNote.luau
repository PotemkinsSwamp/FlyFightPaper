-- The counting Paper note: a tab slides down left of the match strip, a yellow "+100 Paper" slip flies into it and it
-- counts up to your new total. FirstFold plays it under its stamp; a Most Wanted or a bounty you claim plays it on its
-- own (Alan 2026-12-16), when the server says that Paper is in your save (ProfileRuntime's "paper" event). The number
-- it stops at is the save's own (the player's Paper attribute), so it is true at that moment.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local UIArt = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local ScreenFit = require(script.Parent.ScreenFit)
local Audio = require(script.Parent.Audio)
local PATIENCE = 20 -- seconds a claim waits for the fold cam or a menu to go before it is left to the report card
local PaperNote = { playing = false } -- playing: one at a time, the first fold's included

local function tween(object, seconds, goal, style, direction)
	local t = TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
end

function PaperNote.gui(name)
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = name, true, false, 7
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return gui
end

-- A paper picture with ink words on it, `width` points wide at the picture's own shape (never stretched).
local function paper(parent, image, aspect, width, text, size)
	local p = Instance.new("ImageLabel")
	p.BackgroundTransparency, p.Image, p.AnchorPoint = 1, image, Vector2.new(0.5, 0.5)
	p.Size = UDim2.fromOffset(width, width / aspect)
	local words = Instance.new("TextLabel")
	words.Name, words.BackgroundTransparency, words.Size = "Words", 1, UDim2.fromScale(1, 1)
	words.FontFace, words.TextSize, words.TextColor3, words.Text = PaperUI.font, size, PaperUI.INK, text
	words.Parent, p.Parent = p, parent
	return p
end

-- The tab: slides down left of the match strip (its own place when the strip isn't there).
function PaperNote.tab(gui, total)
	local s = ScreenFit.scale(ScreenFit.NOTE)
	local round = gui.Parent:FindFirstChild("FlightHUD") and gui.Parent.FlightHUD:FindFirstChild("Round", true)
	local w = 330 * s
	local x = round and round.AbsoluteSize.X > 0 and round.AbsolutePosition.X - 12 * s - w / 2 or gui.AbsoluteSize.X * 0.5 - 470 * s
	local y = round and round.AbsoluteSize.Y > 0 and round.AbsolutePosition.Y - gui.AbsolutePosition.Y + round.AbsoluteSize.Y / 2 or 40 * s
	-- It would lie on the Menu button or the friends tag beside it (most windows): one row lower, still left of the strip.
	for _, name in { "GameMenu", "FriendsTag" } do
		local other = gui.Parent:FindFirstChild(name)
		other = other and other.Enabled and other:FindFirstChild(name == "GameMenu" and "OpenMenu" or "FriendsTag", true)
		if other and other.Visible and other.AbsolutePosition.X + other.AbsoluteSize.X + ScreenFit.GAP > x - w / 2 then
			local h = w * 134 / 984
			local left, top = ScreenFit.topLeft(gui, Vector2.new(w, h)) -- (right of a phone's Health and Lift)
			x, y = math.max(x, left + w / 2), top + h / 2
			break
		end
	end
	local tab = paper(gui, UIArt.ingame.tapeLabel, 984 / 134, w, "Paper  " .. PaperUI.commas(total), 36 * s)
	tab.Rotation, tab.Position = -2, UDim2.fromOffset(x, -40 * s)
	local grow = Instance.new("UIScale")
	grow.Parent = tab
	task.delay(0.15, function() tween(tab, 0.25, { Position = UDim2.fromOffset(x, y) }) end)
	return { gui = gui, s = s, w = w, x = x, y = y, tab = tab, grow = grow }
end

-- The slip: pops up at `from`, hangs a moment to be read, then flies on a curve into the tab's right end and is gone.
function PaperNote.fly(note, from, width, amount)
	local s = note.s
	local slip = paper(note.gui, UIArt.mainmenu.strip.yellow, 761 / 197, width, "+" .. PaperUI.commas(amount) .. " Paper", width / 7)
	slip.Position, slip.Rotation = UDim2.fromOffset(from.X, from.Y), -4
	local grow = Instance.new("UIScale")
	grow.Scale, grow.Parent = 0.6, slip
	tween(grow, 0.3, { Scale = 1 }, Enum.EasingStyle.Back); tween(slip, 0.3, { Rotation = -12, Position = UDim2.fromOffset(from.X, from.Y + 12 * s) })
	task.wait(0.6)
	local to = Vector2.new(note.x + note.w / 2 - 30 * s, note.y)
	local start = os.clock()
	while true do
		local k = math.min((os.clock() - start) / 0.5, 1)
		local e = k * k * (3 - 2 * k)
		local at = from:Lerp(to, e) - Vector2.new(0, 120 * s * math.sin(math.pi * e))
		slip.Position, slip.Rotation = UDim2.fromOffset(at.X, at.Y), -12 + 30 * e
		grow.Scale = 1 - 0.95 * e
		slip.ImageTransparency = math.clamp((e - 0.7) / 0.3, 0, 1)
		slip.Words.TextTransparency = slip.ImageTransparency
		if k >= 1 then break end
		task.wait()
	end
	slip:Destroy()
end

-- Into the tab: it bumps and counts up.
function PaperNote.count(note, from, to)
	Audio.play("purchase")
	note.grow.Scale = 1.12; tween(note.grow, 0.25, { Scale = 1 })
	local start = os.clock()
	task.spawn(function()
		repeat
			local k = math.min((os.clock() - start) / 0.4, 1)
			note.tab.Words.Text = "Paper  " .. PaperUI.commas(math.floor(from + (to - from) * k + 0.5))
			task.wait()
		until k >= 1
	end)
end

function PaperNote.away(note)
	tween(note.tab, 0.3, { Position = UDim2.fromOffset(note.x, -40 * note.s) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Wait()
	note.gui:Destroy()
end

local waiting, owed = {}, 0 -- claims not shown yet, and their sum (already in the save, not yet on the note)
local function play()
	local player = Players.LocalPlayer
	local function total() return (player:GetAttribute("Paper") or 0) - owed end
	local note
	while waiting[1] do
		local amount = table.remove(waiting, 1)
		if not note then
			note = PaperNote.tab(PaperNote.gui("PaperNote"), total())
			task.wait(0.35)
		end
		-- Left of the aim: the fold's own lines have the right side (ScorePopups).
		local view, s = note.gui.AbsoluteSize, note.s
		PaperNote.fly(note, Vector2.new(view.X * 0.5 - 400 * s, view.Y * 0.5 - 120 * s), 300 * s, amount)
		local before = total()
		owed -= amount
		PaperNote.count(note, before, total())
		task.wait(1.15)
	end
	PaperNote.away(note)
end

local running = false
local function run(busy)
	task.wait(0.4) -- the fold's own lines land first
	while waiting[1] do
		local since = os.clock()
		while (PaperNote.playing or busy()) and os.clock() - since < PATIENCE do task.wait(0.1) end
		if PaperNote.playing or busy() then break end
		PaperNote.playing = true
		local ok, problem = pcall(play)
		PaperNote.playing = false
		if not ok then warn("Paper note: " .. tostring(problem)); break end
	end
	table.clear(waiting); owed, running = 0, false
	local left = Players.LocalPlayer.PlayerGui:FindFirstChild("PaperNote")
	if left then left:Destroy() end
end

function PaperNote.start()
	local busy = require(script.Parent.MatchNotices).busy
	Root:WaitForChild("CombatEvents").OnClientEvent:Connect(function(events)
		for _, event in events do
			if event.kind ~= "paper" or not Players.LocalPlayer:GetAttribute("InMatch") then continue end
			table.insert(waiting, event.amount)
			owed += event.amount
			if not running then running = true; task.spawn(run, busy) end
		end
	end)
end

return PaperNote
