-- A player's first fold ever (FIRST-MINUTES-PLAN piece 6c; Alan 2026-12-04: look A, "slow only the fold"): the
-- shreds burst bigger and run at a quarter speed for half a second (PlaneDeaths.firstFold), the camera drifts in and
-- knocks (ChaseCamera, the player's FirstFoldAt), a red-ink FIRST FOLD! stamp thumps down above the aim, a +100 Paper
-- slip peels off it and flies into a Paper tab that slides down left of the match strip. The server pays the gift
-- once (ProfileService firstFoldGift); this shows it at once rather than waiting for the save.
-- Preview: .planning/first-fold/preview.py. Studio saves nothing, so there it shows on the first fold of each Play.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local UIArt = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local ScreenFit = require(script.Parent.ScreenFit)
local Audio = require(script.Parent.Audio)
local Deaths = require(script.Parent.PlaneDeaths)
local GIFT = require(Root.Generated.Economy).first_fold_gift.paper
local FirstFold = {}

local function tween(object, seconds, goal, style, direction)
	local t = TweenService:Create(object, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out), goal)
	t:Play()
	return t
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

local function show(paperBefore)
	local player = Players.LocalPlayer
	local s = ScreenFit.scale(ScreenFit.NOTE)
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "FirstFold", true, false, 7
	gui.Parent = player:WaitForChild("PlayerGui")
	-- The points pop-ups would sit under the stamp: the stamp says it (they last 1.3 s).
	local popups = gui.Parent:FindFirstChild("ScorePopups")
	-- (the fold's points reach the screen a moment before the fold itself: hide those already up too)
	if popups then
		for _, up in popups:GetChildren() do if up:IsA("GuiObject") then up.Visible = false end end
		popups.Enabled = false; task.delay(1.8, function() popups.Enabled = true end)
	end

	-- The fold: slow shreds, the camera drifts in (and knocks as the stamp lands), the slowed whoosh.
	Deaths.firstFold()
	player:SetAttribute("FirstFoldAt", os.clock())
	Audio.play("slowDown")

	-- The stamp: above the aim, under the match strip, 40% of the screen wide; slammed down from twice its size. On
	-- landing (Alan 2026-12-04: "punchier") the shop's light rays flare behind it, red ink drops and paper bits burst
	-- out of it, and it squashes and wobbles before it settles.
	task.wait(0.15)
	local view = gui.AbsoluteSize
	local w = math.max(view.X * 0.4, 520 * s)
	local h = w * 193 / 856
	local centre = Vector2.new(view.X * 0.5, view.Y * 0.33)
	local rays = Instance.new("ImageLabel")
	rays.Name, rays.BackgroundTransparency, rays.Image, rays.ImageTransparency = "Rays", 1, UIArt.shop.rays, 1
	rays.AnchorPoint, rays.Position, rays.Size = Vector2.new(0.5, 0.5), UDim2.fromOffset(centre.X, centre.Y), UDim2.fromOffset(w * 1.25, w * 1.25)
	rays.Parent = gui
	local stamp = Instance.new("ImageLabel")
	stamp.Name, stamp.BackgroundTransparency, stamp.Image = "Stamp", 1, UIArt.ingame.firstFoldStamp
	stamp.AnchorPoint, stamp.Position, stamp.Rotation = Vector2.new(0.5, 0.5), UDim2.fromOffset(centre.X, centre.Y), -7
	stamp.Size, stamp.ImageTransparency, stamp.Parent = UDim2.fromOffset(w, h), 1, gui
	local grow = Instance.new("UIScale")
	grow.Scale, grow.Parent = 2, stamp
	tween(stamp, 0.06, { ImageTransparency = 0 }, Enum.EasingStyle.Linear)
	tween(grow, 0.15, { Scale = 0.88 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Wait()
	Audio.play("chestKnock")
	tween(grow, 0.5, { Scale = 1 }, Enum.EasingStyle.Elastic)
	stamp.Rotation = -11; tween(stamp, 0.6, { Rotation = -7 }, Enum.EasingStyle.Elastic)
	local raysGrow = Instance.new("UIScale")
	raysGrow.Scale, raysGrow.Parent = 0.5, rays
	rays.ImageTransparency = 0.1
	tween(raysGrow, 0.35, { Scale = 1 }); tween(rays, 1.2, { ImageTransparency = 1, Rotation = 35 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	for i = 1, 30 do
		local ink = i <= 18
		local a = math.random() * 2 * math.pi
		local edge = centre + Vector2.new(math.cos(a) * w * 0.45, math.sin(a) * h * 0.5)
		local out = edge + Vector2.new(math.cos(a), math.sin(a) * 0.8) * (ink and 70 + math.random() * 130 or 110 + math.random() * 170) * s
		local size = (ink and 7 + math.random() * 11 or 12 + math.random() * 14) * s
		local bit = Instance.new("Frame")
		bit.AnchorPoint, bit.BorderSizePixel, bit.Size = Vector2.new(0.5, 0.5), 0, UDim2.fromOffset(size, ink and size or size * 0.7)
		bit.Position, bit.Rotation = UDim2.fromOffset(edge.X, edge.Y), math.random(0, 90)
		bit.BackgroundColor3 = ink and Color3.fromRGB(160, 18, 26) or Color3.fromRGB(246, 243, 230)
		if ink then Instance.new("UICorner", bit).CornerRadius = UDim.new(1, 0) else Instance.new("UIStroke", bit).Color = PaperUI.INK end
		bit.Parent = gui
		local fly = ink and 0.4 or 0.7
		tween(bit, fly, { Position = UDim2.fromOffset(out.X, out.Y + (ink and 0 or 40 * s)), Rotation = bit.Rotation + (ink and 0 or math.random(-260, 260)) })
		task.delay(fly * 0.6, function() tween(bit, fly * 0.5, { BackgroundTransparency = 1 }) end)
		task.delay(fly * 1.2, bit.Destroy, bit)
	end

	-- The Paper tab: slides down left of the match strip (its own place when the strip isn't there).
	local round = gui.Parent:FindFirstChild("FlightHUD") and gui.Parent.FlightHUD:FindFirstChild("Round", true)
	local tabW = 330 * s
	local tabX = round and round.AbsoluteSize.X > 0 and round.AbsolutePosition.X - 12 * s - tabW / 2 or gui.AbsoluteSize.X * 0.5 - 470 * s
	local tabY = round and round.AbsoluteSize.Y > 0 and round.AbsolutePosition.Y + round.AbsoluteSize.Y / 2 or 40 * s
	local tab = paper(gui, UIArt.ingame.tapeLabel, 984 / 134, tabW, "Paper  " .. paperBefore, 28 * s)
	tab.Rotation, tab.Position = -2, UDim2.fromOffset(tabX, tabY - 90 * s)
	local tabGrow = Instance.new("UIScale")
	tabGrow.Parent = tab
	task.delay(0.15, function() tween(tab, 0.25, { Position = UDim2.fromOffset(tabX, tabY) }) end)

	-- The slip: peels off the stamp's lower edge, hangs a moment to be read, then flies on a curve into the tab's
	-- right end and is gone.
	task.wait(0.35)
	local from = centre + Vector2.new(w * 0.1, h * 0.75)
	local slipW = w * 0.42
	local slip = paper(gui, UIArt.mainmenu.strip.yellow, 761 / 197, slipW, "+" .. GIFT .. " Paper", slipW / 7)
	slip.Position, slip.Rotation = UDim2.fromOffset(from.X, from.Y), -4
	local slipGrow = Instance.new("UIScale")
	slipGrow.Scale, slipGrow.Parent = 0.6, slip
	tween(slipGrow, 0.3, { Scale = 1 }, Enum.EasingStyle.Back); tween(slip, 0.3, { Rotation = -12, Position = UDim2.fromOffset(from.X, from.Y + 12 * s) })
	task.wait(0.6)
	local to = Vector2.new(tabX + tabW / 2 - 30 * s, tabY)
	local start = os.clock()
	while true do
		local k = math.min((os.clock() - start) / 0.5, 1)
		local e = k * k * (3 - 2 * k)
		local at = from:Lerp(to, e) - Vector2.new(0, 120 * s * math.sin(math.pi * e))
		slip.Position, slip.Rotation = UDim2.fromOffset(at.X, at.Y), -12 + 30 * e
		slipGrow.Scale = 1 - 0.95 * e
		slip.ImageTransparency = math.clamp((e - 0.7) / 0.3, 0, 1)
		slip.Words.TextTransparency = slip.ImageTransparency
		if k >= 1 then break end
		task.wait()
	end
	slip:Destroy()

	-- Into the tab: it bumps and counts up.
	Audio.play("purchase")
	tabGrow.Scale = 1.12; tween(tabGrow, 0.25, { Scale = 1 })
	start = os.clock()
	task.spawn(function()
		repeat
			local k = math.min((os.clock() - start) / 0.4, 1)
			tab.Words.Text = "Paper  " .. (paperBefore + math.floor(GIFT * k + 0.5))
			task.wait()
		until k >= 1
	end)

	-- The stamp pops off; the tab slides back up a little later.
	task.wait(0.3)
	tween(grow, 0.25, { Scale = 1.15 }); tween(stamp, 0.25, { ImageTransparency = 1 })
	task.wait(0.85)
	tween(tab, 0.3, { Position = UDim2.fromOffset(tabX, tabY - 90 * s) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Wait()
	gui:Destroy()
end

function FirstFold.start()
	local myId = tostring(Players.LocalPlayer.UserId)
	local done, paper -- from the save; nil until the first profile view
	Root:WaitForChild("ProfileView").OnClientEvent:Connect(function(view)
		if done ~= true and type(view.lessons) == "table" then done = view.lessons.firstFold == true end
		paper = view.paper or paper
	end)
	Root:WaitForChild("CombatEvents").OnClientEvent:Connect(function(events)
		for _, event in events do
			if done == false and event.kind == "death" and event.killerId == myId and event.victimId ~= myId and not event.practice
				and not Root:GetAttribute("TutorialRoom") then
				done = true
				task.spawn(show, paper or 0)
			end
		end
	end)
end

return FirstFold
