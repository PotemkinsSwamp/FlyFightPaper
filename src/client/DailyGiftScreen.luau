-- The daily gift as a Gift Calendar (docs/plan/DAILY-GIFT-PLAN.md; Alan's concept assets/ui/dailygift/concept/calendar.png,
-- tenth round of docs/decisions/2026-12-01-aim-for-the-charts-loop.md): torn blue paper, a strip per week, all 28 days'
-- prizes in view, day 28's Golden Star chest big on the right. The concept's pieces were drawn again by Codex on cut-out
-- sheets (.planning/daily-gift/build) and sit where the concept draws them (GiftCalendarLayout).
-- How it moves (Alan 2026-12-02): the days pop in week by week; today hops and shakes until claimed, as a ready stop on
-- the Treasure Map does; the Golden Star chest's star bobs and its rays pulse. Claim pops today's day up and settles it,
-- then a red crayon scratches it out stroke by stroke, "like you're recording your progress"; claimed days stay
-- scratched out. "Save your streak?" is a note over it when missed days wait on an answer.
-- Showing up counts the day and its gift waits until claimed (Alan 2026-12-18): one Claim takes every waiting gift.
-- Claim, Save and No thanks ask the server (HangarService claimDailyGift); this only draws it.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Looks = require(Root.Shared.LooksRules)
local Rules = require(Root.Shared.CommerceRules)
local Economy = require(Root.Generated.Economy)
local Clock = require(Root.Shared.DevClock)
local PaperUI = require(script.Parent.PaperUI)
local Widgets = require(script.Parent.HangarWidgets)
local Audio = require(script.Parent.Audio)
local Layout = require(script.Parent.GiftCalendarLayout)
local DailyGiftScreen = {}

local GIFT = Economy.daily_gift
local DAYS = 28
-- Screen spots (1920 x 1080), measured off the concept and moved onto the paper's own strips.
local STRIPS = { { top = 216, h = 183 }, { top = 399, h = 191 }, { top = 590, h = 174 }, { top = 764, h = 155 } }
local COLS = { 343, 508, 669, 829, 986, 1142, 1304 }
local COLS4 = { 365, 538, 714, 890, 1065, 1240 } -- the last week has six days on its strip (day 28 is the panel)
local STOP_W, STOP_H = 116, 132
local TAPES = { Color3.fromRGB(150, 214, 96), Color3.fromRGB(110, 178, 236), Color3.fromRGB(184, 140, 232), Color3.fromRGB(246, 164, 96) }
local CHEST = Vector2.new(1583, 559) -- the Golden Star chest's middle
local STICKERS = { Vector2.new(1451, 371), Vector2.new(1716, 364), Vector2.new(1435, 845), Vector2.new(1715, 859) }

local function clock(seconds)
	seconds = math.max(0, math.floor(seconds))
	return string.format("%d:%02d:%02d", seconds // 3600, seconds % 3600 // 60, seconds % 60)
end
-- A day's prize as the concept writes it: "200 Paper" on one line, a boost or a chest on two.
function DailyGiftScreen.lines(reward)
	if reward.chest then return { (Looks.chest(reward.chest).name:gsub(" Treasure Chest$", "")), "chest" } end
	if reward.paper then return { PaperUI.commas(reward.paper) .. " Paper" } end
	return { (reward.xp_seconds or reward.paper_seconds) // 60 .. " min", reward.xp_seconds and "2x XP" or "2x Paper" }
end
local function stopPiece(reward)
	if reward.xp_seconds then return "xpstop" elseif reward.paper_seconds then return "stop2x" end
	return "paperstop"
end

-- api = { back(), claim(), save(), drop() }
function DailyGiftScreen.new(playerGui, api)
	local cover, sheet = PaperUI.screen(playerGui, "DailyGiftScreen", {}, true) -- an overlay (Alan 2026-12-02): the menu stays behind
	cover.Parent.DisplayOrder = 11
	-- It catches every tap, so the menu's buttons behind can't be pressed through it; only its X goes back (Alan
	-- 2026-12-02: he hit Settings and Training through the overlay).
	local blocker = Instance.new("TextButton")
	blocker.Name, blocker.Text, blocker.BackgroundTransparency, blocker.AutoButtonColor = "Blocker", "", 1, false
	blocker.Size, blocker.ZIndex, blocker.Parent = UDim2.fromScale(1, 1), 0, cover
	local ids = Assets.dailygift
	local ui = Widgets.new()
	local self = { frame = cover }
	local state -- { gift, today, prestige, now }
	local message = "" -- the server's answer to Save / No thanks (MenuMessage), shown on the note
	local answered -- the last MenuAnswer looked at (self.update)

	-- One piece from the upload sheet, drawn at x, y (its top-left) and w, h (default: its packed size).
	local function piece(name, parent, x, y, w, h, class)
		local p = Layout.pieces[name]
		local label = Instance.new(class or "ImageLabel")
		label.Name, label.BackgroundTransparency, label.Image = name, 1, ids.sheets[p.sheet] or ""
		label.ImageRectOffset, label.ImageRectSize = Vector2.new(p.rx, p.ry), Vector2.new(p.pw, p.ph)
		label.Position, label.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w or p.w, h or p.h)
		label.Parent = parent or sheet
		return label
	end
	-- A hand-torn plate at its own shape (never stretched: stretching flattened its torn edge into an "index tab", Alan
	-- 2026-12-02), h tall, turned a little so no two sit alike.
	local turns = 0
	local function plate(name, parent, cx, cy, h)
		local p = Layout.pieces[name]
		local w = h * p.w / p.h
		local image = piece(name, parent, cx - w / 2, cy - h / 2, w, h)
		turns += 1
		image.Rotation = ((turns * 7) % 5 - 2) * 0.8
		return image
	end
	-- A soft dark copy of a piece just below and right of it, one layer down: the piece looks laid on the paper under it
	-- (Alan 2026-12-02: "the pieces of paper are layered on each other").
	-- Three faint copies stepping out, so the shadow's edge is soft (one hard copy drew a straight dark line under each
	-- plate: "like an index tab", Alan 2026-12-02). shadowsOf[piece] keeps them, to hide with it.
	local shadowsOf = {}
	local function shadow(image, depth, z)
		depth, image.ZIndex = depth or 5, z or image.ZIndex
		local copies = {}
		for i = 1, 3 do
			local copy = image:Clone()
			copy:ClearAllChildren()
			copy.Name, copy.ImageColor3, copy.ImageTransparency = image.Name .. "Shadow" .. i, Color3.new(0, 0, 0), 0.86
			copy.Position, copy.ZIndex = image.Position + UDim2.fromOffset(depth * i / 3 * 0.7, depth * i / 3), math.max(0, image.ZIndex - 1)
			if copy:IsA("GuiButton") then copy.Active, copy.AutoButtonColor = false, false end
			copy.Parent = image.Parent
			copies[i] = copy
		end
		shadowsOf[image] = copies
		return image
	end
	local function ink(parent, name, text, cx, cy, w, size)
		local label = PaperUI.ink(parent, name, text, cx - w / 2, cy - size * 0.7, w, size * 1.4, size)
		label.ZIndex, label.TextColor3 = 4, Color3.new(1, 1, 1)
		-- the game's usual lettering: white with a dark edge (Alan 2026-12-02: dark-only "looks like dry erase marker")
		local edge = label:FindFirstChildOfClass("UIStroke")
		edge.Thickness = math.max(2, size * 0.08)
		-- (deferred: PaperUI.ink's own thin stroke also follows TextSize and must not have the last word)
		label:GetPropertyChangedSignal("TextSize"):Connect(function() task.defer(function() edge.Thickness = math.max(2, label.TextSize * 0.08) end) end)
		return label
	end
	for i, t in Layout.tiles do
		local tile = Instance.new("ImageLabel")
		tile.Name, tile.BackgroundTransparency, tile.Image, tile.ZIndex = "Paper" .. i, 1, ids.tiles[i] or "", 1
		tile.Position, tile.Size, tile.Parent = UDim2.fromOffset(t.x, t.y), UDim2.fromOffset(t.w, t.h), sheet
		shadow(tile, 12)
	end

	for i, x in { 168, 1754 } do -- the concept's yellow push pins at the paper's top corners
		local pin = Instance.new("Frame")
		pin.Name, pin.AnchorPoint, pin.Position, pin.Size = "Pin" .. i, Vector2.new(0.5, 0.5), UDim2.fromOffset(x, 112), UDim2.fromOffset(34, 34)
		pin.BackgroundColor3, pin.BorderSizePixel, pin.ZIndex, pin.Parent = Color3.fromRGB(242, 196, 46), 0, 2, sheet
		Instance.new("UICorner", pin).CornerRadius = UDim.new(0.5, 0)
		local edge = Instance.new("UIStroke"); edge.Color, edge.Thickness, edge.Parent = Color3.fromRGB(150, 104, 20), 2, pin
		local shine = Instance.new("Frame")
		shine.Position, shine.Size, shine.BackgroundColor3, shine.BackgroundTransparency, shine.BorderSizePixel, shine.ZIndex = UDim2.fromOffset(8, 6), UDim2.fromOffset(10, 8), Color3.new(1, 1, 1), 0.2, 0, 3
		Instance.new("UICorner", shine).CornerRadius = UDim.new(0.5, 0)
		shine.Parent = pin
	end
	-- The top line: the title, the day, the clock and the X.
	local title = Layout.pieces.title and piece("title", sheet, 438 - Layout.pieces.title.w / 2, 145 - Layout.pieces.title.h / 2)
	if title then title.ZIndex = 3 end
	if not title then ink(sheet, "Title", "Gift Calendar", 438, 140, 520, 72) end
	shadow(plate("torn6", sheet, 870, 151, 78), nil, 3)
	local dayWords = ink(sheet, "DayOf", "", 870, 151, 296, 52)
	local timer = PaperUI.ink(sheet, "Timer", "", 960, 106, 652, 86, 66, Enum.TextXAlignment.Right)
	timer.TextColor3 = Color3.new(1, 1, 1)
	timer:FindFirstChildOfClass("UIStroke").Thickness = 5
	local close = PaperUI.button(sheet, "Close", Assets.mainmenu.boxRed, "", 1636, 106, 94, 88, 1, function() api.back() end, 46)
	close.ZIndex = 4
	local cross = PaperUI.ink(close, "X", "X", 0, 0, 94, 88, 62)
	cross.TextColor3, cross.ZIndex = Color3.fromRGB(255, 255, 255), 5
	cross:FindFirstChildOfClass("UIStroke").Color, cross:FindFirstChildOfClass("UIStroke").Thickness = PaperUI.INK, 3
	PaperUI.tapArea(close).Activated:Connect(function() api.back() end) -- a bigger tap on a phone

	-- The week patches, each with its strip's tape.
	for w, strip in STRIPS do
		local cy = strip.top + strip.h / 2 - 6
		local patch = plate("torn10", sheet, 208, cy, 120)
		patch.ZIndex = 3
		shadow(patch)
		local tape = piece("tape", sheet, 202 - 29, cy - 59 - 18, 58, 36)
		tape.ImageColor3, tape.ZIndex = TAPES[w], 5
		ink(sheet, "WeekWord" .. w, "Week", 208, cy - 22, 100, 38)
		ink(sheet, "WeekNumber" .. w, tostring(w), 208, cy + 28, 100, 60)
	end

	-- The days. Each sits in one group (its number, stop or chest, words, crayon scratch-out), so it pops, hops and
	-- squashes as one. The scratch-out sits in a frame that clips it, so it can be drawn in from the top.
	-- Claiming: the Claim button, or a tap on today's day itself (Alan 2026-12-02: players "click the thing that's moving").
	local claiming = false
	local say -- (made below, with the plate it writes on)
	local function claim()
		if claiming then return end
		claiming = true
		api.claim()
		task.delay(8, function() claiming = false end) -- (no answer: let it be pressed again)
	end
	local function tappable(m, group)
		local hit = Instance.new("TextButton")
		hit.Name, hit.Text, hit.BackgroundTransparency, hit.ZIndex = "Tap", "", 1, 9
		hit.Size, hit.Parent = UDim2.fromScale(1, 1), group
		PaperUI.pressable(m, hit)
		-- A day that can't be opened shakes and says why (Alan's list 2026-12-12, "greyed buttons say why"): m.why,
		-- set with m.ready below, shows on the "Every day's gift" plate for two and a half seconds (say).
		PaperUI.onPress(hit, function() if m.ready then claim() else m.shakeAt = os.clock(); if m.why then say(m.why) end end end)
	end
	local days, order = {}, {}
	-- A prize's words on a phone (Alan 2026-12-14: 11 points there, the skin names' 14 is the aim): bigger, two lines a
	-- little further apart (dy), and never wider than room.
	local function phoneWords(label, size, dy, room)
		PaperUI.phone(label, { TextSize = size, Position = label.Position + UDim2.fromOffset(0, dy) })
		PaperUI.fitWords(label, room)
	end
	-- A plate drawn h tall on a phone (its shape kept, its middle and its shadows' offsets kept).
	local function phonePlate(image, h)
		local size = image.Size
		local w = h * size.X.Offset / size.Y.Offset
		local shift = UDim2.fromOffset((size.X.Offset - w) / 2, (size.Y.Offset - h) / 2)
		for _, p in { image, table.unpack(shadowsOf[image]) } do
			PaperUI.phone(p, { Size = UDim2.fromOffset(w, h), Position = p.Position + shift })
		end
	end
	local function scratchFrame(group, d, cx, cy, w, h)
		local clip = Instance.new("Frame")
		clip.Name, clip.BackgroundTransparency, clip.ClipsDescendants, clip.ZIndex = "Scratch", 1, true, 5
		clip.Position, clip.Size, clip.Visible, clip.Parent = UDim2.fromOffset(cx - w / 2, cy - h / 2), UDim2.fromOffset(w, h), false, group
		piece("scratch" .. (d % 3 + 1), clip, 0, 0, w, h).ZIndex = 5
		return clip
	end
	for d = 1, DAYS - 1 do
		local week = (d - 1) // 7 + 1
		local strip = STRIPS[week]
		local cx = (week == 4 and COLS4 or COLS)[(d - 1) % 7 + 1]
		local group = Instance.new("Frame")
		group.Name, group.BackgroundTransparency, group.ZIndex = "Day" .. d, 1, 3
		group.Position, group.Size, group.Parent = UDim2.fromOffset(cx - 75, strip.top - 4), UDim2.fromOffset(150, STOP_H + 36), sheet
		local reward = Rules.dailyGiftReward(d)
		local lines = DailyGiftScreen.lines(reward)
		local circle -- the picture's middle, in the group
		if reward.chest then
			local size = 72 + week * 6
			local p = Layout.pieces["chest-" .. ({ "paper", "sticker", "ribbon" })[week]]
			local w = size * p.w / p.h
			local chest = piece("chest-" .. ({ "paper", "sticker", "ribbon" })[week], group, 75 - w / 2, 80 - size / 2 + 4, w, size)
			chest.ZIndex = 3
			shadow(chest, 4)
			local under = plate("torn9", group, 75, 80 + size / 2 + 24, 58)
			under.ZIndex = 2
			shadow(under, 4)
			phonePlate(under, 64)
			for i, line in lines do
				local words = ink(group, "Words" .. i, line, 75, 80 + size / 2 + 24 + (i - 1.5) * 25, 136, 27)
				phoneWords(words, 36, (i - 1.5) * -1, 136)
			end
			circle = Vector2.new(75, 80)
		else
			local stop = piece(stopPiece(reward), group, 75 - STOP_W / 2, 30, STOP_W, STOP_H)
			stop.ZIndex = 2
			shadow(stop, 4)
			local below = 30 + STOP_H * 0.8 -- the label plate's middle
			-- Phones: the bigger words get a torn plate of their own over the picture's (its plate is too small for
			-- them), as the chest days have. (piece, not plate: plate's turn count would tilt the computer's plates anew)
			local h = #lines == 1 and 58 or 62
			local w = h * Layout.pieces.torn9.w / Layout.pieces.torn9.h
			local own = piece("torn9", group, 75 - w / 2, below - h / 2, w, h)
			own.Rotation, own.ZIndex = ((d * 3) % 5 - 2) * 0.8, 3
			shadow(own, 4)
			for _, p in { own, table.unpack(shadowsOf[own]) } do p.Visible = false; PaperUI.phone(p, { Visible = true }) end
			for i, line in lines do
				local words = ink(group, "Words" .. i, line, 75, #lines == 1 and below or below + (i - 1.5) * 26, 116, 30)
				phoneWords(words, #lines == 1 and 40 or 36, #lines == 1 and 0 or (i - 1.5) * -2, 116)
			end
			circle = Vector2.new(75, 30 + STOP_H * 0.3)
		end
		local number = plate("torn" .. (d % 3 + 1), group, 75, 18, 46)
		number.ZIndex = 4
		shadow(number, 3)
		ink(group, "Number", tostring(d), 75, 18, 60, 40).ZIndex = 5
		local m = PaperUI.mover(group)
		tappable(m, group)
		local entry = { m = m, reward = reward, circle = circle, scratch = scratchFrame(group, d, circle.X, circle.Y, 104, 78) }
		days[d], order[#order + 1] = entry, m
	end
	-- Day 28: the panel's Golden Star chest, big, with its rays and stickers round it and its words above and below.
	shadow(plate("torn7", sheet, 1586, 298, 90), nil, 3)
	ink(sheet, "Day28", "Day 28", 1586, 298, 260, 68)
	shadow(plate("torn8", sheet, 1584, 815, 128), nil, 3)
	ink(sheet, "Chest28a", "Golden Star", 1584, 789, 296, 54)
	ink(sheet, "Chest28b", "chest", 1584, 842, 296, 54)
	-- The rays: five above the chest and five below, as the concept fans them (spots from the Codex sheet, halved).
	local RAYS = { { -100, -28, -38 }, { -52, -50, -18 }, { 0, -58, 0 }, { 52, -50, 18 }, { 100, -28, 38 },
		{ -100, 20, 38 }, { -52, 40, 18 }, { 0, 46, 0 }, { 52, 40, -18 }, { 100, 20, -38 } }
	local rays = {}
	for i, r in RAYS do
		local p = Layout.pieces["ray" .. i]
		local y = i <= 5 and 394 + r[2] * 0.5 or 724 + r[2] * 0.45
		local ray = piece("ray" .. i, sheet, CHEST.X + r[1] - p.w / 2, y - p.h / 2)
		ray.ZIndex = 2
		rays[i] = PaperUI.mover(ray)
	end
	local stickers = {}
	for i, at in STICKERS do
		local p = Layout.pieces.sticker
		local s = piece("sticker", sheet, at.X - p.w / 2, at.Y - p.h / 2)
		s.ZIndex = 4 -- on top of the plates, as the concept sticks them
		stickers[i] = PaperUI.mover(s)
	end
	local chestGroup = Instance.new("Frame")
	chestGroup.Name, chestGroup.BackgroundTransparency, chestGroup.ZIndex = "Day28", 1, 3
	local cp = Layout.pieces.chest
	chestGroup.Position, chestGroup.Size, chestGroup.Parent = UDim2.fromOffset(CHEST.X - cp.w / 2, CHEST.Y - cp.h / 2), UDim2.fromOffset(cp.w, cp.h), sheet
	shadow(piece("chest", chestGroup, 0, 0), 8, 1)
	local sp = Layout.pieces.star
	local star = PaperUI.mover(piece("star", chestGroup, CHEST.X + 32 - sp.w / 2 - (CHEST.X - cp.w / 2), CHEST.Y - 13 - sp.h / 2 - (CHEST.Y - cp.h / 2)))
	star.gui.ZIndex = 2
	local chestM = PaperUI.mover(chestGroup)
	tappable(chestM, chestGroup)
	days[DAYS] = { m = chestM, reward = Rules.dailyGiftReward(DAYS), circle = Vector2.new(cp.w / 2, cp.h / 2),
		scratch = scratchFrame(chestGroup, DAYS, cp.w / 2, cp.h / 2, 300, 234) }
	order[#order + 1] = chestM

	-- Today: a soft warm glow behind its picture and the red "Today!" tag on its corner.
	local glow = Instance.new("Frame")
	glow.Name, glow.BackgroundTransparency, glow.Size, glow.AnchorPoint, glow.ZIndex = "Glow", 1, UDim2.fromOffset(0, 0), Vector2.new(0.5, 0.5), 2
	for i, f in { 1, 0.84, 0.7 } do
		local ring = Instance.new("Frame")
		ring.AnchorPoint, ring.Position, ring.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(170 * f, 170 * f)
		ring.BackgroundColor3, ring.BackgroundTransparency, ring.BorderSizePixel, ring.ZIndex = Color3.fromRGB(255, 222, 96), ({ 0.62, 0.35, 0.08 })[i], 0, 2
		Instance.new("UICorner", ring).CornerRadius = UDim.new(0.5, 0)
		ring.Parent = glow
	end
	local tag = PaperUI.mover(piece("today", sheet, 0, 0, 84, 84 * Layout.pieces.today.h / Layout.pieces.today.w))
	tag.gui.ZIndex, tag.gui.Rotation = 6, -6

	-- The bottom line: what coming back leads to, and Claim between.
	local LEFT_NOTE, RIGHT_NOTE = 468, 1392 -- the long torn strips either side of Claim
	shadow(plate("torn4", sheet, LEFT_NOTE, 963, 68), nil, 3)
	local BIGGER = "Every day's gift is bigger than the last."
	local bigger = ink(sheet, "Bigger", BIGGER, LEFT_NOTE, 963, 580, 39)
	local saidAt, resting = 0, BIGGER -- (resting: the plate's own line; "3 gifts are waiting!" while more than one waits)
	say = function(text)
		local mine = os.clock()
		saidAt, bigger.Text = mine, text
		task.delay(2.5, function() if saidAt == mine then bigger.Text = resting end end)
	end
	shadow(plate("torn5", sheet, RIGHT_NOTE, 963, 68), nil, 3)
	local toGo = ink(sheet, "ToGo", "", RIGHT_NOTE, 963, 580, 39)
	local claimButton = piece("claim", sheet, 927 - 150, 958 - 58, 300, 116, "ImageButton")
	claimButton.ZIndex = 4
	shadow(claimButton, 6)
	if Layout.pieces.claimword then
		local cw = Layout.pieces.claimword
		piece("claimword", claimButton, 150 - cw.w / 2, 60 - cw.h / 2).ZIndex = 5
	else
		ink(claimButton, "Word", "Claim!", 150, 56, 270, 74)
	end
	local claimM = PaperUI.mover(claimButton)
	PaperUI.pressable(claimM, claimButton)
	PaperUI.onPress(claimButton, claim)
	local tomorrowPaper = shadow(plate("torn6", sheet, 927, 962, 80), nil, 3)
	local tomorrow = ink(sheet, "Tomorrow", "See you tomorrow!", 927, 962, 300, 36)

	-- The crayon that scratches today's day out (Alan 2026-12-02: "you see the stroke happening, and then it's done").
	local crayon = piece("crayon", sheet, 0, 0)
	crayon.ZIndex, crayon.Visible, crayon.AnchorPoint = 7, false, Vector2.new(0, 1) -- held by its tip (bottom-left)
	local function scratchOut(entry, done, span)
		local clip, m = entry.scratch, entry.m
		local full = clip.Size
		clip.Size, clip.Visible = UDim2.fromOffset(full.X.Offset, 0), true
		local group = m.gui
		local function at(fx, fy) -- a point of the scratch-out, on the sheet
			local origin = group.AbsolutePosition - sheet.AbsolutePosition
			local scale = sheet.AbsoluteSize.X / PaperUI.W
			return Vector2.new(origin.X / scale + clip.Position.X.Offset + fx * full.X.Offset, origin.Y / scale + clip.Position.Y.Offset + fy * full.Y.Offset)
		end
		local start = at(1.1, -0.4)
		crayon.Position, crayon.Visible = UDim2.fromOffset(start.X, start.Y), true
		local first = at(0, 0)
		local come = TweenService:Create(crayon, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(first.X, first.Y) })
		come:Play()
		come.Completed:Wait()
		local t0, SPAN = os.clock(), span or 0.75
		while true do
			local f = math.min(1, (os.clock() - t0) / SPAN)
			clip.Size = UDim2.fromOffset(full.X.Offset, full.Y.Offset * f)
			local tip = at(0.5 - 0.5 * math.cos(f * math.pi * 9), f) -- back and forth, working down
			crayon.Position = UDim2.fromOffset(tip.X, tip.Y)
			if f >= 1 then break end
			RunService.RenderStepped:Wait()
		end
		Audio.play("ding")
		local away = TweenService:Create(crayon, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Position = crayon.Position + UDim2.fromOffset(90, -120) })
		away:Play()
		away.Completed:Wait()
		crayon.Visible = false
		if done then done() end
	end
	-- Claiming: a waiting day pops up big, its prize's words rise off it, it settles, then the crayon scratches it out.
	-- One Claim takes every gift that waits (Alan 2026-12-18): they go one after another, oldest first, quicker when
	-- several wait. busy: the days whose claim is playing or queued.
	local busy, queue, celebrating, todayDay = {}, {}, false, nil
	function self.busy() return celebrating or next(busy) ~= nil end -- (a boost's note waits for it: MenuController)
	local function celebrate(d, quick)
		local entry = days[d]
		local m = entry.m
		m.ready = false
		Audio.play("purchase")
		TweenService:Create(m.scale, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.35 }):Play()
		if d == todayDay then TweenService:Create(tag.scale, TweenInfo.new(0.2), { Scale = 0 }):Play() end
		local lines = DailyGiftScreen.lines(entry.reward)
		local rest = m.rest
		local got = ink(sheet, "Got", "+" .. table.concat(lines, " "), rest.X.Offset, rest.Y.Offset - 110, 420, 40)
		got.ZIndex = 8
		local fade = TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(got, TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = got.Position - UDim2.fromOffset(0, 40) }):Play()
		TweenService:Create(got, fade, { TextTransparency = 1 }):Play()
		TweenService:Create(got:FindFirstChildOfClass("UIStroke"), fade, { Transparency = 1 }):Play()
		task.delay(1.05, got.Destroy, got)
		task.wait(quick and 0.15 or 0.45)
		local settle = TweenService:Create(m.scale, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 })
		settle:Play()
		settle.Completed:Wait()
		if d == todayDay then glow.Visible = false end
		scratchOut(entry, nil, quick and 0.3 or nil)
	end
	local function celebrateAll()
		if celebrating then return end
		celebrating = true
		while #queue > 0 do
			local d = table.remove(queue, 1)
			celebrate(d, #queue >= 2)
			busy[d] = nil
		end
		celebrating = false
		self.redraw()
	end

	-- Draws the state: which days wait, which are scratched out, today's glow and tag, the words.
	-- A day's gift waits from the day you showed up until you claim it (profile.dailyGift.waiting: the row days, oldest
	-- first; docs/decisions/2026-12-18-daily-gift-showing-up-counts.md). Today's also waits in the moment before the
	-- server has counted the visit.
	local before -- the days that waited at the last drawing (day -> how many), nil before the first
	function self.redraw()
		if not state then return end
		local gift, today = state.gift, state.today
		local arrived = gift.lastDay == today
		local day = math.clamp(Rules.dailyGiftDay(gift, today), 1, DAYS)
		local saving = Rules.giftSaveCost(gift, today) ~= nil
		local waits, count = {}, 0
		for _, d in gift.waiting or {} do
			if days[d] then waits[d] = (waits[d] or 0) + 1; count += 1 end
		end
		if not arrived and not saving and not waits[day] then waits[day] = 1; count += 1 end
		local todayWaits = waits[day] ~= nil and (arrived or not saving)
		todayDay = day
		-- Gifts the server has just paid (they waited at the last drawing, fewer do now) play their claim.
		if before and claiming and cover.Visible then
			for d, n in before do
				if (waits[d] or 0) < n and not busy[d] then busy[d] = true; table.insert(queue, d) end
			end
			table.sort(queue)
		end
		before = waits
		for d, entry in days do
			local waiting = waits[d] ~= nil
			local done = not waiting and (d < day or (d == day and arrived))
			if not busy[d] then entry.scratch.Visible = done end
			entry.m.ready = waiting and not saving and not busy[d]
			entry.m.why = done and "Already opened." or (not waiting and d > day) and ("Come back on day " .. d .. ".") or nil
		end
		local todayEntry = days[day]
		local spot = todayEntry.m.rest
		glow.Parent = sheet
		glow.Position = UDim2.fromOffset(spot.X.Offset - todayEntry.m.gui.Size.X.Offset / 2 + todayEntry.circle.X, spot.Y.Offset - todayEntry.m.gui.Size.Y.Offset / 2 + todayEntry.circle.Y)
		glow.Visible = todayWaits and not busy[day]
		local corner = day == DAYS and Vector2.new(1586 + 120, 298 - 30) or Vector2.new(spot.X.Offset + 70, spot.Y.Offset - todayEntry.m.gui.Size.Y.Offset / 2 + 36)
		tag.rest = UDim2.fromOffset(corner.X, corner.Y)
		tag.gui.Position, tag.gui.Visible = tag.rest, todayWaits or busy[day] == true
		if todayWaits and not busy[day] then tag.scale.Scale = 1 end
		dayWords.Text = "Day " .. day .. " of " .. DAYS
		local left = DAYS - day
		toGo.Text = left > 0 and (left .. (left == 1 and " day" or " days") .. " to the Golden Star chest!")
			or (todayWaits and "Today: the Golden Star chest!" or "You got the Golden Star chest!")
		resting = count > 1 and (count .. " gifts are waiting!") or BIGGER
		if os.clock() - saidAt > 2.5 then bigger.Text = resting end
		claimButton.Visible = count > 0 and not saving
		for _, copy in shadowsOf[claimButton] do copy.Visible = claimButton.Visible end -- (its shadow stayed behind: Alan's grey blob)
		tomorrow.Visible = arrived and count == 0 and next(busy) == nil
		tomorrowPaper.Visible = tomorrow.Visible
		for _, copy in shadowsOf[tomorrowPaper] do copy.Visible = tomorrow.Visible end
		if #queue > 0 then task.spawn(celebrateAll) end
		-- The note, redrawn with the state.
		ui.begin()
		if saving then self.saveNote(sheet, day) end
		ui.finish()
	end
	function self.tick()
		if state then timer.Text = "New gift in " .. clock((state.today + 1) * 86400 - state.now) end
	end

	-- "Save your streak?" (Alan 2026-12-01: up to 7 missed days, all or none): a note over the calendar's lower weeks, so
	-- the streak and the Golden Star chest stay in view (P2: a streak holds by what you'd lose). Real price, a plain
	-- "No thanks".
	local LEFT = 300
	function self.saveNote(layer, day)
		local gift, today = state.gift, state.today
		local missed = Rules.giftMissedOnVisit(gift, today) -- (a day you came by with the question open is not one more missed day)
		local paid, free = Rules.giftSaveCost(gift, today)
		local paper = ui.image(layer, "SaveNote", Assets.mainmenu.cardWhite, LEFT, 668, 1356, 292, 0.6)
		paper.ScaleType, paper.SliceCenter, paper.SliceScale = Enum.ScaleType.Slice, Rect.new(30, 30, 974, 124), 0.5
		paper.ZIndex, paper.ImageColor3 = 8, Color3.fromRGB(255, 236, 200)
		local function line(name, text, y, size)
			local words = ui.words(layer, name, text, LEFT + 50, y, 760, size + 18, size)
			words.ZIndex = 9
			return words
		end
		PaperUI.loud(line("NoteMissed", "You missed " .. missed + GIFT.grace_days .. " days!", 690, 62)) -- (the first one is forgiven, so never just one)
		line("NoteAsk", "Save your streak and keep Day " .. day .. "?", 772, 46)
		local dropped = Rules.giftDropped(gift, today, state.prestige)
		line("NoteLose", "If not, you go back to Day " .. (dropped and Rules.dailyGiftDay(dropped, today) or 1) .. ".", 834, 46)
		if message ~= "" then line("NoteMessage", message, 896, 38).TextColor3 = Color3.fromRGB(190, 30, 30) end -- the server's answer
		local cost, each = paid * GIFT.save_robux_per_day, GIFT.save_robux_per_day
		local right = LEFT + 1356 - 60 - 500
		if paid == 0 then
			ui.button(layer, "Save", Assets.hangar.buttonGreen, "Save for free", right, 696, 500, 104, -1, function() api.save() end, 56).ZIndex = 10
		else
			ui.robuxButton(layer, "Save", right, 696, 500, 104, "Save", cost, 56, function() api.save() end).ZIndex = 10
		end
		local gratis = free + GIFT.grace_days
		local sum = paid == 0 and "Your free streak save covers it" or string.format("%d %s free + %d x %d Robux", gratis, gratis == 1 and "day" or "days", paid, each)
		local words = ui.words(layer, "Sum", sum, right - 20, 806, 540, 44, 34)
		words.TextXAlignment, words.ZIndex = Enum.TextXAlignment.Center, 9
		ui.button(layer, "Drop", Assets.unlock.buttonCream, "No thanks", right + 70, 856, 360, 86, 1, function() api.drop() end, 44).ZIndex = 10
	end

	-- state = { gift = profile.dailyGift, today = the player's day (CommerceRules.giftToday), prestige, now = their own clock }
	function self.show(newState)
		state = newState
		self.redraw()
		self.tick()
	end
	-- MenuController's redraw: the gift from the profile, the day and the clock from the server's time.
	function self.update(player, profile)
		message = player:GetAttribute("MenuMessage") or ""
		-- A Claim the server refused says why on the "Every day's gift" plate, and can be pressed again at once.
		-- (MenuAnswer: the same words with a count in front, so the same refusal twice is still news; HangarService:message.)
		local answer = player:GetAttribute("MenuAnswer")
		if answer ~= answered then
			answered = answer
			local reply = answer and answer:gsub("^%d+\n", "") or ""
			if claiming and reply ~= "" and not reply:find("^Gifts? claimed") and not reply:find("earned!") then
				claiming = false
				say(reply)
			end
		end
		if not (profile and profile.dailyGift) then return end
		local now, offset = Clock.now(), player:GetAttribute("DayOffset") or 0
		self.show({ gift = profile.dailyGift, offset = offset, today = Rules.giftToday(profile.dailyGift, now, offset), prestige = player:GetAttribute("Prestige") or 0, now = now + offset })
	end

	-- While the page shows: the days pop in week by week, then today hops, the star bobs, the rays pulse, the stickers
	-- twinkle; the clock ticks (a new day redraws the calendar).
	local running
	cover:GetPropertyChangedSignal("Visible"):Connect(function()
		if running then running:Disconnect(); running = nil end
		if not cover.Visible then return end
		for _, m in order do m.scale.Scale = 0 end
		for i, m in order do task.delay(0.025 * i, function() TweenService:Create(m.scale, PaperUI.POP, { Scale = 1 }):Play() end) end
		local last = 0
		running = RunService.RenderStepped:Connect(function()
			local now = os.clock()
			for d, entry in days do PaperUI.sway(entry.m, now, d * 0.13) end
			star.gui.Position = star.rest - UDim2.fromOffset(0, math.abs(math.sin(now * 2.4)) * 12)
			star.gui.Rotation = math.sin(now * 1.7) * 9
			for i, ray in rays do
				local f = 0.5 + 0.5 * math.sin(now * 3 + i * 0.63)
				ray.scale.Scale, ray.gui.ImageTransparency = 0.85 + 0.3 * f, 0.35 * (1 - f)
			end
			for i, s in stickers do
				s.gui.Rotation = math.sin(now * 1.3 + i * 1.7) * 12
				s.scale.Scale = 1 + 0.08 * math.sin(now * 2.1 + i)
			end
			if now - last >= 1 and state then
				last = now
				local offset = state.offset or 0
				state.now = Clock.now() + offset
				if Rules.giftToday(state.gift, state.now - offset, offset) ~= state.today then self.update(game:GetService("Players").LocalPlayer, { dailyGift = state.gift }) end
				self.tick()
			end
		end)
	end)
	return self
end

return DailyGiftScreen
