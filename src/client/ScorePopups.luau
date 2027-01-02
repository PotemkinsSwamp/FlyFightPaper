-- Points pop up just above your plane as you earn them (Alan's points workshop, 2026-10-14): number + word in
-- marker crayon, floating up and fading. Quick ones stack. The server sends one "score" event per earned row.
-- Folds build a list instead (Alan 2026-12-08, the combo chain): each fold's row slams in and stays while the chain
-- can grow; when it ends the rows count up into one total that flies to the score at the top. Every number is what
-- the server paid: a fold's line ("+100 FOLD") with each of its bonuses on its own short line under it ("+50 COMBO").
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")

local WORDS = {
	fold = { "FOLD", Color3.fromRGB(255, 205, 40) },
	fold_assist = { "FOLD ASSIST", Color3.fromRGB(255, 240, 200) },
	first_fold = { "FIRST FOLD", Color3.fromRGB(255, 140, 50) },
	streak = { "STREAK", Color3.fromRGB(255, 140, 50) },
	revenge = { "REVENGE", Color3.fromRGB(255, 90, 80) },
	rammed = { "RAMMED", Color3.fromRGB(255, 140, 50) },
	clutch = { "CLUTCH", Color3.fromRGB(255, 90, 80) },
	turned_tables = { "TURNED THE TABLES", Color3.fromRGB(255, 90, 80) },
	bodyguard = { "BODYGUARD", Color3.fromRGB(120, 200, 255) },
	beyond_bin = { "BEYOND THE BIN", Color3.fromRGB(255, 90, 80) },
	class_dismissed = { "CLASS DISMISSED", Color3.fromRGB(255, 205, 40) },
	walled_off = { "WALLED OFF", Color3.fromRGB(255, 140, 50) },
	final_bell = { "FINAL BELL", Color3.fromRGB(255, 205, 40) },
	avenged = { "AVENGED", Color3.fromRGB(255, 90, 80) },
	clean_fold = { "CLEAN FOLD", Color3.fromRGB(120, 200, 255) },
	teachers_pet = { "TEACHER'S PET", Color3.fromRGB(255, 205, 40) },
	finishing_shot = { "FINAL TEAR", Color3.fromRGB(255, 205, 40) }, -- Alan 2026-10-17: themed name for the finishing shot
	fold_at_distance = { "FOLD AT A DISTANCE", Color3.fromRGB(120, 200, 255) }, -- Alan 2026-11-07: a falling shot's fold
	zone = { "ZONE", Color3.fromRGB(255, 225, 90) },
	target = { "TARGET", Color3.fromRGB(110, 225, 120) },
	prop = { "", Color3.fromRGB(235, 235, 235) },
	combo = { "COMBO", Color3.fromRGB(255, 110, 220) }, -- the chain's payout (MatchService:_payCombo)
	-- The day's modes (the rules' `why`)
	loose = { "KNOCKED LOOSE", Color3.fromRGB(255, 240, 200) },
	cleared = { "OUT OF THE WAY", Color3.fromRGB(255, 240, 200) },
	grabbed = { "SNATCHED!", Color3.fromRGB(255, 205, 40) },
	saved = { "SAVED!", Color3.fromRGB(120, 200, 255) },
	carried = { "ON THE RUN", Color3.fromRGB(255, 225, 90) },
	escort = { "ESCORT", Color3.fromRGB(120, 200, 255) },
	guarded = { "BODYGUARD", Color3.fromRGB(120, 200, 255) },
	stopped = { "CAUGHT COPYING!", Color3.fromRGB(255, 140, 50) },
	handed = { "HOMEWORK HANDED IN!", Color3.fromRGB(110, 225, 120) },
	clean = { "STILL CLEAN", Color3.fromRGB(120, 200, 255) },
	inked = { "INKED!", Color3.fromRGB(150, 130, 255) },
	wiped = { "WIPED OUT!", Color3.fromRGB(255, 140, 50) },
	dent = { "BLIMP HIT", Color3.fromRGB(255, 240, 200) },
	weak = { "INSIDE! DOUBLE", Color3.fromRGB(255, 110, 220) },
	torn = { "TORE IT OFF!", Color3.fromRGB(255, 205, 40) },
	spotless = { "SPOTLESS!", Color3.fromRGB(110, 225, 120) },
}
-- A fold's extras arrive just after it and join its row.
local EXTRAS = { streak = true, revenge = true, first_fold = true, fold_at_distance = true, combo = true,
	rammed = true, clutch = true, turned_tables = true, bodyguard = true, beyond_bin = true, class_dismissed = true,
	walled_off = true, final_bell = true, avenged = true, clean_fold = true, teachers_pet = true }
local INK = Color3.fromRGB(28, 26, 30)
local Economy = require(Root.Generated.Economy)
local POINTS = Economy.points
local WINDOW = POINTS.combo_window_seconds
local SECONDS, RISE, GAP = 1.3, 60, 48 -- how long one shows, how far it floats up, spacing between stacked ones (px at 1080p)
local MAX_ROWS = 5 -- the oldest line slides up and away when a 6th comes, so the list never grows long (Alan 2026-12-08)

local ScreenFit = require(script.Parent.ScreenFit)
local Audio = require(script.Parent.Audio)
local Guide = require(script.Parent.Guide)
local ScorePopups = {}
-- Small pay for simple flying (the server's FlightPay): its picture and "+2", no word; more of the same soon after adds to it.
local PAY = { air = "plane", hit = "gun", lift = "fan", land = "desk", bolt = "bolt" }
-- Everything sits to the right of the aim point, in view but out of the line of sight (Alan 2026-12-08).
local SIDE = 230 -- px at 1080p right of the screen's centre

local function marker(parent, size, color, stroke)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.FontFace = Font.fromEnum(Enum.Font.PermanentMarker)
	label.TextSize, label.TextColor3 = size, color
	local edge = Instance.new("UIStroke")
	edge.Thickness, edge.Color = stroke, INK
	edge.Parent = label
	label.Parent = parent
	return label, edge
end

function ScorePopups.start()
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset, gui.DisplayOrder = "ScorePopups", false, true, 5
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local showing = {} -- floating labels still on screen, oldest first

	-- Anything that isn't a fold: number + word floating up and fading, as before.
	local function popup(event)
		local word = WORDS[event.reason] or { "", Color3.new(1, 1, 1) }
		local scale = ScreenFit.scale(ScreenFit.NOTE)
		-- Older pop-ups still showing move up a row so the new one has room. The holder
		-- carries that move; the label inside it does the float-up, so the two don't fight.
		for _, holder in showing do holder.Position -= UDim2.fromOffset(0, GAP * scale) end
		local holder = Instance.new("Frame")
		holder.AnchorPoint, holder.BackgroundTransparency = Vector2.new(0, 0.5), 1
		holder.Position, holder.Size = UDim2.new(0.5, SIDE * scale, 0.5, -60 * scale), UDim2.fromOffset(600 * scale, 56 * scale)
		local label, stroke = marker(holder, 44 * scale, word[2], 3 * scale)
		label.Size, label.TextXAlignment = UDim2.fromScale(1, 1), Enum.TextXAlignment.Left
		label.Text = event.text or string.format("+%d %s", event.points, word[1])
		holder.Parent = gui
		table.insert(showing, holder)
		local info = TweenInfo.new(SECONDS, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(label, info, { TextTransparency = 1, Position = UDim2.fromOffset(0, -RISE * scale) }):Play()
		TweenService:Create(stroke, info, { Transparency = 1 }):Play()
		task.delay(SECONDS, function()
			table.remove(showing, table.find(showing, holder))
			holder:Destroy()
		end)
	end

	local paid = {} -- by kind: { sum, label, till }
	local function pay(event)
		local last = paid[event.what]
		if last and os.clock() < last.till then
			last.sum += event.paper
			last.label.Text = "+" .. last.sum
			return
		end
		popup({ text = "+" .. event.paper })
		local holder = showing[#showing]
		local label = holder:FindFirstChildOfClass("TextLabel")
		local size = holder.Size.Y.Offset
		local picture = Guide.picture(label, PAY[event.what], 0, 0, size)
		TweenService:Create(picture, TweenInfo.new(SECONDS, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { ImageTransparency = 1 }):Play()
		local room = Instance.new("UIPadding")
		room.PaddingLeft, room.Parent = UDim.new(0, size * 1.1), label
		picture.Position = UDim2.fromOffset(-size * 0.6, size / 2)
		paid[event.what] = { sum = event.paper, label = label, till = os.clock() + SECONDS * 0.6 }
	end

	-- The chain's counter: "x2", "x3"... beside the list's top with a line running out over the window.
	local counter, counterStroke = marker(gui, 0, WORDS.combo[2], 0)
	counter.Name, counter.Visible = "ComboCounter", false
	counter.TextXAlignment = Enum.TextXAlignment.Left
	local hop = Instance.new("UIScale")
	hop.Parent = counter
	local line = Instance.new("Frame")
	line.BorderSizePixel, line.BackgroundColor3, line.Position = 0, INK, UDim2.fromScale(0, 1)
	line.Parent = counter
	local fill = Instance.new("Frame")
	fill.BorderSizePixel, fill.BackgroundColor3, fill.Size = 0, WORDS.combo[2], UDim2.fromScale(1, 1)
	fill.Parent = line

	-- A slam for every step of the chain, two half steps higher each step (Alan's pick by ear: Pro Sound Effects
	-- "Boxing Hits 5"); the count-up's money-counter tings rise as the total climbs.
	local function slam(step)
		local sound = Audio.play("comboSlam")
		if sound then sound.PlaybackSpeed *= 2 ^ ((step - 2) * 2 / 12) end
	end
	local function pop(label)
		local grow = Instance.new("UIScale")
		grow.Scale, grow.Parent = 1.7, label
		TweenService:Create(grow, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end
	-- Takes a label out of its list to the gui at the same spot, then sends it up to the score at the top and away.
	local function flyToScore(label)
		local at, size = label.AbsolutePosition, label.AbsoluteSize
		label.AnchorPoint, label.Size = Vector2.new(0.5, 0.5), UDim2.fromOffset(size.X, size.Y)
		label.Position, label.Parent = UDim2.fromOffset(at.X + size.X / 2, at.Y + size.Y / 2), gui
		local info = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local shrink = label:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
		shrink.Parent = label
		TweenService:Create(label, info, { Position = UDim2.new(0.5, 0, 0, 40 * ScreenFit.scale(ScreenFit.NOTE)), TextTransparency = 1 }):Play()
		TweenService:Create(shrink, info, { Scale = 0.5 }):Play()
		local edge = label:FindFirstChildOfClass("UIStroke")
		if edge then TweenService:Create(edge, info, { Transparency = 1 }):Play() end
		task.delay(0.5, function() label:Destroy() end)
	end

	local list -- the open fold list: { frame, rows = { {label, points, words} }, total, count, token, ending }
	-- text: a line that isn't points (the total leaves it out).
	local function addRow(points, word, color, small, text)
		local scale = ScreenFit.scale(ScreenFit.NOTE)
		if #list.rows >= MAX_ROWS then
			local old = table.remove(list.rows, 1).label
			local info = TweenInfo.new(0.2)
			TweenService:Create(old, info, { TextTransparency = 1 }):Play()
			TweenService:Create(old:FindFirstChildOfClass("UIStroke"), info, { Transparency = 1 }):Play()
			task.delay(0.2, function() old:Destroy() end)
			old.Size = UDim2.new(1, 0, 0, 0) -- the list closes up at once; the line fades where it was
		end
		local label = marker(list.frame, (small and 32 or 42) * scale, color, 3 * scale)
		label.Size, label.LayoutOrder = UDim2.new(1, 0, 0, (small and 38 or 50) * scale), list.serial
		label.TextXAlignment, label.Text = Enum.TextXAlignment.Left, text or string.format("+%d %s", points, word)
		list.serial += 1
		table.insert(list.rows, { label = label })
		list.total += points or 0
		pop(label)
	end
	local function finish(l)
		if not l or l.ending then return end
		l.ending = true
		if list == l then list = nil end
		counter.Visible = false
		if l.serial == 1 then -- a lone fold with no bonuses: its line just goes up to the score
			flyToScore(l.rows[1].label); l.frame:Destroy(); return
		end
		-- The rows count up into one total (money-counter tings rising), which then flies to the score.
		local scale = ScreenFit.scale(ScreenFit.NOTE)
		local total = marker(l.frame, 60 * scale, WORDS.fold[2], 4 * scale)
		total.Size, total.LayoutOrder, total.Text = UDim2.new(1, 0, 0, 70 * scale), 1e6, "+0"
		total.TextXAlignment = Enum.TextXAlignment.Left
		local seconds = math.clamp(0.15 * l.serial, 0.6, 1.4)
		task.delay(0.35, function()
			Audio.quiet(l, true) -- the music dips for the count-up
			-- Paper money being counted the whole time the total climbs (Alan: like a real money counter).
			local counting = Audio.play("comboCount")
			local start = os.clock()
			for _, row in l.rows do
				TweenService:Create(row.label, TweenInfo.new(seconds), { TextTransparency = 1 }):Play()
				TweenService:Create(row.label:FindFirstChildOfClass("UIStroke"), TweenInfo.new(seconds), { Transparency = 1 }):Play()
			end
			while os.clock() - start < seconds do
				local k = (os.clock() - start) / seconds
				total.Text = "+" .. math.floor(l.total * k)
				task.wait()
			end
			if counting then counting:Stop() end
			total.Text = "+" .. l.total
			pop(total)
			task.wait(0.45)
			flyToScore(total)
			l.frame:Destroy()
			Audio.quiet(l, false)
		end)
	end
	local function addFold(event)
		local count = event.combo or 1
		if count < 2 or not list then -- a new list (an open one that didn't chain goes up first)
			finish(list)
			local scale = ScreenFit.scale(ScreenFit.NOTE)
			local frame = Instance.new("Frame")
			frame.Name, frame.BackgroundTransparency, frame.AnchorPoint = "FoldList", 1, Vector2.new(0, 0)
			frame.Position, frame.Size = UDim2.new(0.5, SIDE * scale, 0.5, -120 * scale), UDim2.fromOffset(460 * scale, 0)
			frame.AutomaticSize = Enum.AutomaticSize.Y
			local layout = Instance.new("UIListLayout")
			layout.SortOrder, layout.HorizontalAlignment = Enum.SortOrder.LayoutOrder, Enum.HorizontalAlignment.Left
			layout.Parent = frame
			frame.Parent = gui
			list = { frame = frame, rows = {}, total = 0, serial = 0 }
		end
		list.count, list.lastAt = count, os.clock()
		addRow(event.points, WORDS.fold[1], WORDS.fold[2])
		if count >= 2 then
			slam(count)
			local scale = ScreenFit.scale(ScreenFit.NOTE)
			counter.Position, counter.Size = UDim2.new(0.5, SIDE * scale, 0.5, -200 * scale), UDim2.fromOffset(140 * scale, 70 * scale)
			counter.TextSize, counterStroke.Thickness = 72 * scale, 4 * scale
			line.Size = UDim2.fromOffset(96 * scale, 7 * scale)
			counter.Text, counter.Visible = "x" .. count, true
			hop.Scale = 1.45
			TweenService:Create(hop, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
			fill.Size = UDim2.fromScale(1, 1)
			TweenService:Create(fill, TweenInfo.new(WINDOW, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) }):Play()
		end
		-- The server pays a chain when its window runs out; a list that never chained goes up a moment after.
		local mine, token = {}, nil
		list.token = mine; token = list
		task.delay(WINDOW + 0.6, function() if token.token == mine then finish(token) end end)
	end

	local function show(event)
		if event.reason == "fold" then return addFold(event) end
		if EXTRAS[event.reason] and list and not list.ending and os.clock() - list.lastAt < 0.5 then
			addRow(event.points, WORDS[event.reason][1], WORDS[event.reason][2], true)
			return
		end
		popup(event)
	end
	local myId = tostring(Players.LocalPlayer.UserId)
	Root:WaitForChild("CombatEvents").OnClientEvent:Connect(function(events)
		for _, event in events do
			if event.kind == "pay" and PAY[event.what] then pay(event) end
			if event.kind == "score" and type(event.points) == "number" then show(event) end
			if event.kind == "death" and event.victimId == myId then finish(list) end -- folded: the chain is over
			if event.kind ~= "death" or event.practice then continue end
			local paid = event.killerId == myId and {} or nil -- Paper, not points: lines of their own
			if paid and event.wanted then table.insert(paid, string.format("+%d PAPER, MOST WANTED", POINTS.most_wanted_paper)) end
			if paid and event.bounty then table.insert(paid, string.format("+%d PAPER, BOUNTY", event.bounty)) end
			for _, text in paid or {} do
				if list then addRow(nil, nil, Color3.fromRGB(110, 225, 120), true, text) else popup({ text = text }) end
			end
		end
	end)
	-- Studio only, Dev > Match > "Range combos" (Alan 2026-12-08): the Range pays no points, so there its folds act out
	-- what the server would pay (MatchService: fold, combo, streak; the streak counts Range folds since it was turned on).
	if not RunService:IsStudio() then return end
	-- Dev > Match > "Show a bonus": a fold with that bonus, on the screen only.
	function ScorePopups.demo(kind)
		show({ reason = "fold", points = POINTS.fold, combo = 1 })
		if kind == "most_wanted" then addRow(nil, nil, Color3.fromRGB(110, 225, 120), true, string.format("+%d PAPER, MOST WANTED", POINTS.most_wanted_paper))
		else show({ reason = kind, points = POINTS[kind] }) end
	end
	local chain, streak, last = 0, 0, -math.huge
	Players.LocalPlayer:GetAttributeChangedSignal("DevRangeCombo"):Connect(function() streak = 0 end)
	Root.CombatEvents.OnClientEvent:Connect(function(events)
		if not Players.LocalPlayer:GetAttribute("DevRangeCombo") then return end
		for _, event in events do
			if event.kind ~= "death" or not event.practice or event.killerId ~= myId then continue end
			local now = os.clock()
			chain = now - last < WINDOW and chain + 1 or 1
			last, streak = now, streak + 1
			show({ reason = "fold", points = POINTS.fold, combo = chain })
			if chain >= 2 then show({ reason = "combo", points = math.min(POINTS.combo_bonus * (chain - 1), POINTS.combo_bonus_max), combo = chain }) end
			if streak >= POINTS.streak_from then show({ reason = "streak", points = POINTS.streak_bonus }) end
		end
	end)
end

return ScorePopups
