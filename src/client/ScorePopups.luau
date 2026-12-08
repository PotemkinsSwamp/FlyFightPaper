-- Points pop up just above your plane as you earn them (Alan's points workshop, 2026-10-14): number + word in
-- marker crayon, floating up and fading. Quick ones stack. The server sends one "score" event per earned row.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")

local WORDS = {
	fold = { "FOLD", Color3.fromRGB(255, 205, 40) },
	fold_assist = { "FOLD ASSIST", Color3.fromRGB(255, 240, 200) },
	first_fold = { "FIRST FOLD", Color3.fromRGB(255, 140, 50) },
	streak = { "STREAK", Color3.fromRGB(255, 140, 50) },
	revenge = { "REVENGE", Color3.fromRGB(255, 90, 80) },
	finishing_shot = { "FINAL TEAR", Color3.fromRGB(255, 205, 40) }, -- Alan 2026-10-17: themed name for the finishing shot
	fold_at_distance = { "FOLD AT A DISTANCE", Color3.fromRGB(120, 200, 255) }, -- Alan 2026-11-07: a falling shot's fold
	zone = { "ZONE", Color3.fromRGB(255, 225, 90) },
	target = { "TARGET", Color3.fromRGB(110, 225, 120) },
	prop = { "", Color3.fromRGB(235, 235, 235) },
	combo = { "COMBO", Color3.fromRGB(255, 110, 220) }, -- the chain's payout (MatchService:_payCombo)
}
local WINDOW = require(Root.Generated.Economy).points.combo_window_seconds
local BONUS = require(Root.Generated.Economy).points.combo_bonus
local RunService = game:GetService("RunService")
local SECONDS, RISE, GAP = 1.3, 60, 48 -- how long one shows, how far it floats up, spacing between stacked ones (px at 1080p)

local ScreenFit = require(script.Parent.ScreenFit)
local Audio = require(script.Parent.Audio)
local ScorePopups = {}

function ScorePopups.start()
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = "ScorePopups", false, true, 5
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local showing = {} -- labels still on screen, oldest first
	-- The combo counter (Alan 2026-12-08): "x2" beside the pop-ups from a chain's second fold, a pencil line under it
	-- running out over the window; it hops at each new step and goes when the chain pays (or its time is up).
	local counter = Instance.new("TextLabel")
	counter.Name, counter.BackgroundTransparency, counter.Visible = "ComboCounter", 1, false
	counter.AnchorPoint = Vector2.new(0, 0.5)
	counter.FontFace = Font.fromEnum(Enum.Font.PermanentMarker)
	counter.TextColor3, counter.TextXAlignment = WORDS.combo[2], Enum.TextXAlignment.Left
	local counterStroke = Instance.new("UIStroke")
	counterStroke.Color = Color3.fromRGB(28, 26, 30)
	counterStroke.Parent = counter
	local hop = Instance.new("UIScale")
	hop.Parent = counter
	local line = Instance.new("Frame")
	line.BorderSizePixel, line.BackgroundColor3 = 0, Color3.fromRGB(28, 26, 30)
	line.Position = UDim2.fromScale(0, 1)
	line.Parent = counter
	local fill = Instance.new("Frame")
	fill.BorderSizePixel, fill.BackgroundColor3, fill.Size = 0, WORDS.combo[2], UDim2.fromScale(1, 1)
	fill.Parent = line
	counter.Parent = gui
	local chainToken
	-- Paper crumpled into a ball at every step of the chain and again when it pays, three half steps higher for each
	-- step past x2, so a growing chain is heard climbing (Alan 2026-12-08).
	local function crumple(count)
		local pick = (RunService:IsStudio() and Players.LocalPlayer:GetAttribute("DevComboSound")) or 1
		local sound = Audio.play("combo" .. pick)
		if sound then sound.PlaybackSpeed *= 2 ^ ((count - 2) * 3 / 12) end
	end
	local function showChain(count)
		crumple(count)
		local scale = ScreenFit.scale(ScreenFit.NOTE)
		counter.Position, counter.Size = UDim2.new(0.5, 150 * scale, 0.5, -90 * scale), UDim2.fromOffset(140 * scale, 80 * scale)
		counter.TextSize, counterStroke.Thickness = 80 * scale, 4 * scale
		line.Size = UDim2.fromOffset(96 * scale, 7 * scale)
		counter.Text, counter.Visible = "x" .. count, true
		hop.Scale = 1.45
		TweenService:Create(hop, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		fill.Size = UDim2.fromScale(1, 1)
		TweenService:Create(fill, TweenInfo.new(WINDOW, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) }):Play()
		local token = {}; chainToken = token
		task.delay(WINDOW + 0.5, function() if chainToken == token then counter.Visible = false end end)
	end
	local function show(event)
		local word = WORDS[event.reason] or { "", Color3.new(1, 1, 1) }
		if event.reason == "fold" and (event.combo or 0) >= 2 then showChain(event.combo) end
		if event.reason == "combo" then chainToken = nil; counter.Visible = false; crumple(event.combo) end
		local scale = ScreenFit.scale(ScreenFit.NOTE)
		-- Older pop-ups still showing move up a row so the new one has room. The holder
		-- carries that move; the label inside it does the float-up, so the two don't fight.
		for _, holder in showing do holder.Position -= UDim2.fromOffset(0, GAP * scale) end
		local holder = Instance.new("Frame")
		holder.AnchorPoint, holder.BackgroundTransparency = Vector2.new(0.5, 0.5), 1
		holder.Position, holder.Size = UDim2.new(0.5, 0, 0.5, -90 * scale), UDim2.fromOffset(600 * scale, 56 * scale)
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency, label.Size = 1, UDim2.fromScale(1, 1)
		label.FontFace = Font.fromEnum(Enum.Font.PermanentMarker)
		-- The chain's payout is the big moment: larger and up a little longer.
		local big = event.reason == "combo"
		label.TextSize, label.TextColor3 = (big and 64 or 44) * scale, word[2]
		label.Text = string.format("+%d %s", event.points, word[1]) .. (event.reason == "combo" and " x" .. tostring(event.combo) or "")
		local stroke = Instance.new("UIStroke")
		stroke.Thickness, stroke.Color = (big and 4 or 3) * scale, Color3.fromRGB(28, 26, 30)
		stroke.Parent = label
		label.Parent = holder
		holder.Parent = gui
		table.insert(showing, holder)
		local seconds = big and 2.2 or SECONDS
		local info = TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(label, info, { TextTransparency = 1, Position = UDim2.fromOffset(0, -RISE * scale) }):Play()
		TweenService:Create(stroke, info, { Transparency = 1 }):Play()
		task.delay(seconds, function()
			table.remove(showing, table.find(showing, holder))
			holder:Destroy()
		end)
	end
	Root:WaitForChild("CombatEvents").OnClientEvent:Connect(function(events)
		for _, event in events do
			if event.kind == "score" and type(event.points) == "number" then show(event) end
		end
	end)
	-- Studio only, Dev > Match > "Range combos" (Alan 2026-12-08): the Range pays no points, so there its folds act out
	-- the chain here (same window, numbers and sound) to see and hear it; the real one is the server's.
	if not RunService:IsStudio() then return end
	local myId, chain, last, token = tostring(Players.LocalPlayer.UserId), 0, -math.huge, nil
	Root.CombatEvents.OnClientEvent:Connect(function(events)
		if not Players.LocalPlayer:GetAttribute("DevRangeCombo") then return end
		for _, event in events do
			if event.kind ~= "death" or not event.practice or event.killerId ~= myId then continue end
			local now = os.clock()
			chain = now - last < WINDOW and chain + 1 or 1
			last = now
			show({ reason = "fold", points = 100, combo = chain })
			local mine = {}; token = mine
			task.delay(WINDOW, function()
				if token ~= mine then return end
				if chain >= 2 then show({ reason = "combo", points = BONUS * 2 ^ (chain - 2), combo = chain }) end
				chain = 0
			end)
		end
	end)
end

return ScorePopups
