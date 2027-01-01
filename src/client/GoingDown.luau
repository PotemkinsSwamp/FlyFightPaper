-- Every time you go down: what that flight earned (docs/plan/GOING-DOWN-PAYOUT-PLAN.md, Alan 2026-12-26). Paper slams down slip
-- by slip, each with its picture and number, onto one count, a boom for every plane you took down; then the slips pour their
-- XP into your level bar one after another. The bar fills level by level, each a bigger boom (Alan 2026-12-26: "boom, up a
-- level, boom, up a level"; it always took 0.7 s before, however much you had earned). At the top right, clear of the fold
-- cam's cards and of Launch, which is never held up: launching early runs what is left in RUSH seconds. The server counts and sends it (RoundRuntime:flightDown); nothing earned, nothing shown.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Economy = require(Root.Shared.EconomyRules)
local PaperUI = require(script.Parent.PaperUI)
local LevelBar = require(script.Parent.LevelBar)
local Guide = require(script.Parent.Guide)
local Quick = require(script.Parent.QuickLaunch)
local HitFeel = require(script.Parent.HitFeel)
local Audio = require(script.Parent.Audio)

local PICTURE = { air = "plane", hit = "gun", lift = "fan", land = "desk", bolt = "bolt", down = "ball", fold = "burst" } -- (anything else: a gold star)
local MOST = 6 -- slips; the smallest beyond that go together under a star
local BEAT, LAND = 0.12, 0.1 -- seconds from one slip to the next, and from big to down
local FOLDS, FOLD = 1.5, 0.17 -- seconds for all the planes you took down, and at most for each
local REST, FLY = 0.34, 0.45 -- seconds from the last slip to the burst, and a scrap's way to the bar
local FILL, QUICKER, LEAST = 0.75, 0.86, 0.32 -- seconds to fill a whole bar; each next level is quicker, down to this
local HOLD = 0.24 -- the bar stands full under its boom
local RUSH, READ = 1.6, 0.6 -- seconds for all that is left once you launch; and it stays this long when done
local FADE = 0.3
-- 1080p sizes. A phone's are PHONE times bigger.
local W, H, TOP, EDGE, PHONE = 500, 452, 128, 26, 1.3
local SLIP, PLATE = 224, 313 / 90
local ROW, CARD_H = 62, 170 -- one row of slips, and the level bar's paper under them
local BAR = 330

local GoingDown = {}

local function outBack(u)
	u = math.clamp(u, 0, 1) - 1
	return 1 + 2.7 * u * u * u + 1.7 * u * u
end
local function boom(speed, loud)
	local sound = Audio.play("comboSlam", nil, nil, nil, speed)
	if sound then sound.Volume *= loud end
	HitFeel.buzz(loud > 0.8 and "bite" or "tap")
end

-- The slips in the order they land: small to big, a takedown last.
function GoingDown.order(slips)
	local list = {}
	for what, each in slips do
		if each.paper >= 1 then table.insert(list, { what = what, paper = each.paper, xp = each.xp, n = each.n }) end
	end
	table.sort(list, function(a, b)
		if (a.what == "fold") ~= (b.what == "fold") then return b.what == "fold" end
		return a.paper < b.paper or a.paper == b.paper and a.what < b.what
	end)
	while #list > MOST do
		local least = table.remove(list, 1)
		list[1] = { what = "more", paper = list[1].paper + least.paper, xp = list[1].xp + least.xp, n = 0 }
	end
	return list
end
-- When the bar fills which part of which level (`levels`: EconomyRules.levelSteps), from second `at` on; and when it is done.
function GoingDown.pace(levels, at)
	local whole = FILL
	for _, each in levels do
		each.at, each.dur = at, math.max(LEAST, whole * (each.to - each.from))
		at += each.dur + (each.up and HOLD or 0)
		if each.up then whole = math.max(LEAST, whole * QUICKER) end
	end
	return at
end

function GoingDown.start(getPlane)
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "GoingDown", false, 5, false
	gui.ScreenInsets, gui.ZIndexBehavior = Enum.ScreenInsets.DeviceSafeInsets, Enum.ZIndexBehavior.Sibling
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local show -- the one on the screen
	local function clear()
		if show then show.board:Destroy(); if show.count then show.count:Stop() end end
		show, gui.Enabled = nil, false
	end

	-- The bar: which level, and how much of it.
	local function fill(s, level, share)
		s.bar.Size = UDim2.fromOffset(BAR * 0.96 * math.clamp(share, 0.01, 1), 30)
		s.level.Text = "Level " .. level
	end
	-- What stands at the bar's end: the next thing you unlock (a gun's own picture, else a gold star).
	local function next(s, level)
		local part = LevelBar.nextPart(level)
		s.prize.Image = part and Assets.weapons[part.id] or Assets.results.goldStar
	end

	local function make(event)
		clear()
		local list = GoingDown.order(event.slips)
		if #list == 0 then return end
		local gained, paper = 0, 0
		for _, each in event.slips do gained += each.xp; paper += each.paper end
		local board = Instance.new("CanvasGroup")
		board.Name, board.BackgroundTransparency, board.AnchorPoint = "Board", 1, Vector2.new(1, 0)
		-- (room round it: a slip lands from bigger, a scrap flies wide, and a CanvasGroup cuts at its edge)
		board.Size, board.Parent = UDim2.fromOffset(W + 80, H + 80), gui
		local scale = Instance.new("UIScale")
		scale.Parent = board
		local sheet = Instance.new("Frame")
		sheet.BackgroundTransparency, sheet.Position, sheet.Size, sheet.Parent = 1, UDim2.fromOffset(40, 40), UDim2.fromOffset(W, H), board
		PaperUI.image(sheet, "Pile", Assets.shop.iconPassPaper, 18, 0, 104, 80)
		local total = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(sheet, "Total", "+0", 134, 0, 300, 80, 66)))
		total.TextColor3 = Color3.new(1, 1, 1)
		local hop = Instance.new("UIScale")
		hop.Parent = total
		local under = 96 + math.ceil(#list / 2) * ROW
		local card = PaperUI.image(sheet, "Card", Assets.ingame.prizePaper, 0, under, W, CARD_H)
		card.ScaleType = Enum.ScaleType.Stretch
		local level = PaperUI.loud(PaperUI.words(card, "Level", "", 36, 22, 320, 66, 54))
		local frame = PaperUI.image(card, "XPFrame", Assets.results.xpFrame, 32, 94, BAR, 46)
		frame.ScaleType = Enum.ScaleType.Stretch
		local bar = PaperUI.image(card, "XPFill", Assets.results.xpFill, 0, 0, BAR * 0.96, 30)
		bar.ScaleType, bar.AnchorPoint, bar.Position = Enum.ScaleType.Stretch, Vector2.new(0, 0.5), UDim2.fromOffset(32 + BAR * 0.02, 117)
		local prize = PaperUI.image(card, "Prize", "", 370, 32, 112, 112)
		local prizeHop = Instance.new("UIScale")
		prizeHop.Parent = prize
		local xp = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(sheet, "XP", string.format("+%d XP", gained), 210, under + 30, 150, 50, 38)))
		xp.TextXAlignment, xp.TextColor3, xp.Visible = Enum.TextXAlignment.Right, Color3.fromRGB(255, 205, 40), false
		local xpHop = Instance.new("UIScale")
		xpHop.Parent = xp
		local slips, at = {}, 0
		for i, each in list do
			local count = math.max(1, each.n or 0)
			local gap = math.min(FOLD, FOLDS / count)
			local big = each.what == "fold"
			local w = big and SLIP * 1.16 or SLIP
			local h = w / PLATE
			local x, y = 14 + (i - 1) % 2 * 236, 88 + (i - 1) // 2 * ROW
			if i == #list and i % 2 == 1 then x = (W - w) / 2 end -- (an odd last one in the middle)
			local strip = PaperUI.image(sheet, "Slip" .. i, Assets.hangarShelf.statLabel, x, y, w, h, ({ -4, 3, 2, -3, -2, 4 })[i])
			strip.ScaleType, strip.Visible, strip.ZIndex = Enum.ScaleType.Stretch, false, 2 + i
			if big then strip.ImageColor3 = Color3.fromRGB(255, 214, 92) end
			local size = h * 1.05
			if PICTURE[each.what] then Guide.picture(strip, PICTURE[each.what], w * 0.12, (h - size) / 2, size)
			else PaperUI.image(strip, "Star", Assets.results.goldStar, w * 0.12, (h - size) / 2, size, size) end
			local label = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(strip, "Number", "+" .. math.floor(each.paper), w * 0.46, 0, w * 0.46, h, math.round(h * 0.72))))
			label.TextColor3 = Color3.new(1, 1, 1)
			local times
			if count > 1 then
				times = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(strip, "Times", "", w * 0.02, h * 0.5, w * 0.3, h * 0.6, math.round(h * 0.52))))
				times.TextColor3, times.ZIndex = Color3.new(1, 1, 1), 4 + i
			end
			local grow = Instance.new("UIScale")
			grow.Parent = strip
			slips[i] = { strip = strip, grow = grow, at = at, x = x + w / 2, y = y + h / 2, big = big, paper = each.paper, xp = each.xp, count = count, gap = gap, hits = 0, label = label, times = times }
			at += (count - 1) * gap + BEAT
		end
		local burst = at - BEAT + LAND + REST
		local levels = Economy.levelSteps(math.max(0, math.floor((event.xp - gained) * 1000)), event.xp * 1000)
		local whole = 0
		for _, each in levels do whole += each.xp end
		local done = GoingDown.pace(levels, burst + 0.2)
		show = { board = board, scale = scale, total = total, hop = hop, bar = bar, level = level, prize = prize, prizeHop = prizeHop, xp = xp, under = under, sheet = sheet, slips = slips,
			scraps = {}, sparks = {}, xpHop = xpHop, whole = whole, t = 0, sum = 0, paper = paper, gained = gained, stay = event.stay,
			burst = burst, levels = levels, step = 0, ups = 0, done = done }
		if levels[1] then fill(show, levels[1].level, levels[1].from); next(show, levels[1].level) end
	end

	local function stamp(s, level)
		if s.stamp then s.stamp:Destroy() end
		s.stamp = PaperUI.image(s.sheet, "Stamp", Assets.shop.burstNew, 292, math.max(-30, s.under - ROW - 150), 226, 162, -8) -- (clear of the takedown slip and the Paper count)
		s.stamp.ZIndex = 20
		local words = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(s.stamp, "Words", "Level " .. level, 0, 0, 226, 162, 44)))
		words.Size, words.TextXAlignment, words.TextColor3, words.ZIndex = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center, Color3.new(1, 1, 1), 21
		PaperUI.fitWords(words, 148)
		s.stampHop = Instance.new("UIScale")
		s.stampHop.Parent = s.stamp
		s.stampAt, s.prizeAt, s.shakeAt = s.t, s.t, s.t
		-- scraps fly out of the full bar's end, a few more for each level
		for _ = 1, math.min(6 + s.ups * 2, 14) do
			local size, angle, far = math.random(24, 40), math.random() * 2 * math.pi, math.random(110, 230)
			local x, y = s.bar.Position.X.Offset + s.bar.Size.X.Offset, s.under + s.bar.Position.Y.Offset
			local piece = Guide.picture(s.sheet, "scrap" .. math.random(2), x - size / 2, y - size / 2, size, math.random(360))
			piece.ZIndex = 18
			table.insert(s.sparks, { piece = piece, x = piece.Position.X.Offset, y = piece.Position.Y.Offset, outX = math.cos(angle) * far, outY = math.sin(angle) * far, turn = math.random(-500, 500), at = s.t })
		end
		boom(0.62 * 2 ^ (s.ups * 1.5 / 12), math.min(1.1 + 0.08 * s.ups, 1.5))
		s.ups += 1
	end

	-- Each slip pours its XP in turn: it bursts when the bar has all of it.
	local function pour(s)
		local xp, start = 0, s.burst
		for _, slip in s.slips do
			xp += slip.xp
			local left, stop = xp / s.gained * s.whole, s.done
			for _, each in s.levels do
				if left <= each.xp then stop = each.at + each.dur * left / each.xp; break end
				left -= each.xp
			end
			slip.out, slip.gone = start, math.max(start + 0.05, stop - 0.2)
			for i = 1, math.clamp(math.ceil((slip.gone - start) / 0.09), 2, 24) do
				local size = math.random(26, 42)
				local piece = Guide.picture(s.sheet, "scrap" .. math.random(2), slip.x - size / 2, slip.y - size / 2, size, math.random(360))
				piece.ZIndex, piece.Visible = 15, false
				table.insert(s.scraps, { piece = piece, x = slip.x, y = slip.y, outX = (math.random() - 0.5) * 150, outY = -20 - math.random() * 70, turn = math.random(-500, 500), at = math.max(start, slip.gone - FLY + 0.2 - i * 0.09) })
			end
			start = slip.gone
		end
	end

	local function step(s, dt)
		local plane = getPlane()
		local state = plane and plane.Parent and plane:GetAttribute("State")
		if (state ~= "DESTROYED" or Root:GetAttribute("InBox")) and not (s.stay and s.t < s.done + 1) then s.left = (s.left or 0) + dt end -- back in the air, at the desk, or out in the glass box
		if s.left and not s.rush and (state == "TAKEOFF" or state == "FLYING") and s.t < s.done then s.rush = math.max(1, (s.done - s.t) / RUSH) end
		s.t += dt * (s.rush or 1)
		local t, phone = s.t, PaperUI.isPhone()
		s.scale.Scale = Quick.scale() * (phone and PHONE or 1)
		s.board.Position = UDim2.new(1, (40 - EDGE) * s.scale.Scale, 0, (TOP - 40) * Quick.scale())
		if t >= s.burst and not s.torn then
			s.torn, s.xp.Visible, s.xpAt = true, true, t
			pour(s)
			Audio.play("tear")
			boom(1, 0.8)
		end
		for i, slip in s.slips do
			local since = t - slip.at
			local pop = slip.gone and math.clamp((t - slip.gone) / 0.16, 0, 1) or 0
			slip.strip.Visible = since >= 0 and pop < 1
			if since < 0 then continue end
			local hit = math.min(slip.count, math.floor((since - LAND) / slip.gap + 1)) -- (slams that have landed)
			if since < LAND then slip.grow.Scale = 2.2 - 1.2 * (since / LAND) ^ 2
			else
				if hit > slip.hits then
					slip.hits, slip.hitAt, s.hopAt = hit, t, t
					local whole = hit == slip.count
					slip.label.Text = "+" .. math.floor(slip.paper * hit / slip.count)
					if slip.times then slip.times.Text = "x" .. hit end
					if whole then s.sum += slip.paper end
					s.total.Text = "+" .. math.floor(whole and i == #s.slips and s.paper or whole and s.sum or s.sum + slip.paper * hit / slip.count)
					boom(slip.big and 0.72 * 2 ^ (math.min(hit - 1, 12) / 12) or 2 ^ ((i - 1) * 1.5 / 12), slip.big and 1 or 0.5)
					if slip.big then s.shakeAt = t end
				end
				local pouring = slip.out and t > slip.out and pop == 0
				slip.grow.Scale = 1 + 0.24 * math.exp(-14 * (t - slip.hitAt)) + (pouring and 0.04 * math.sin(t * 40) or 0) + pop * 0.5
				slip.strip.ImageTransparency = pop
			end
		end
		s.hop.Scale = 1 + 0.35 * math.exp(-12 * (t - (s.hopAt or -9)))
		s.xpHop.Scale = 1 + 1.1 * math.exp(-9 * (t - (s.xpAt or -9)))
		-- the bar, one level after another; full, it stands a moment under its boom
		local now = s.levels[s.step]
		while s.step < #s.levels and t >= s.levels[s.step + 1].at do
			if now and now.up and not now.stamped then now.stamped = true; stamp(s, now.level + 1) end
			s.step += 1
			now = s.levels[s.step]
			next(s, now.level)
			if s.count then s.count:Stop() end
			s.count = Audio.play("comboCount", nil, nil, nil, 1 + 0.08 * math.min(s.ups, 6), now.dur + 0.1)
		end
		if now then
			local u = math.clamp((t - now.at) / now.dur, 0, 1)
			fill(s, now.level, now.from + (now.to - now.from) * u)
			if s.count then
				s.count.PlaybackSpeed = (1 + 0.08 * math.min(s.ups, 6)) * (1 + 0.4 * u)
				if u >= 1 then s.count:Stop(); s.count = nil end
			end
			if u >= 1 and now.up then
				if not now.stamped then now.stamped = true; stamp(s, now.level + 1) end
				s.level.Text = "Level " .. now.level + 1
				if s.step == #s.levels and t >= now.at + now.dur + HOLD then fill(s, now.level + 1, 0); next(s, now.level + 1) end
			end
		end
		local endX, endY = s.bar.Position.X.Offset + s.bar.Size.X.Offset, s.under + s.bar.Position.Y.Offset
		for _, scrap in s.scraps do
			local u = math.clamp((t - scrap.at) / FLY, 0, 1)
			local k = u * u
			scrap.piece.Visible = u > 0 and u < 1
			scrap.piece.Position = UDim2.fromOffset(scrap.x + (endX - scrap.x) * k + scrap.outX * u * (1 - u) * 3, scrap.y + (endY - scrap.y) * k + scrap.outY * u * (1 - u) * 3)
			scrap.piece.Rotation = scrap.turn * u
		end
		for i = #s.sparks, 1, -1 do
			local spark = s.sparks[i]
			local u = (t - spark.at) / 0.5
			if u >= 1 then spark.piece:Destroy(); table.remove(s.sparks, i); continue end
			local out = 1 - (1 - u) ^ 3
			spark.piece.Position = UDim2.fromOffset(spark.x + spark.outX * out, spark.y + spark.outY * out + 90 * u * u)
			spark.piece.Rotation, spark.piece.ImageTransparency = spark.turn * u, math.max(0, u * 2 - 1)
		end
		local shake = 9 * math.exp(-11 * (t - (s.shakeAt or -9)))
		s.sheet.Position = UDim2.fromOffset(40 + shake * math.sin(t * 70), 40 + shake * math.cos(t * 57))
		s.prizeHop.Scale = 1 + 0.6 * math.exp(-7 * (t - (s.prizeAt or -9)))
		if s.stampHop then s.stampHop.Scale = math.max(0.01, 1 + 1.4 * (1 - outBack((t - s.stampAt) / 0.18))) end
		local gone = s.left and t > s.done + READ and s.left or 0
		if gone > 0 then s.goneAt = s.goneAt or s.left; s.board.GroupTransparency = math.clamp((s.left - s.goneAt) / FADE, 0, 1) end
		if s.goneAt and s.left - s.goneAt >= FADE then clear() end
	end

	Root:WaitForChild("CombatEvents").OnClientEvent:Connect(function(events)
		for _, event in events do
			if event.kind == "flight" and type(event.slips) == "table" and type(event.xp) == "number" then make(event) end
		end
	end)
	RunService.RenderStepped:Connect(function(dt)
		if not show then return end
		if Root:GetAttribute("WinnersMoment") then clear(); return end
		gui.Enabled = not Root:GetAttribute("OverlayOpen") and not Quick.busy()
		step(show, dt)
	end)
	GoingDown.show = make -- (the Dev menu's "Going down")
end

return GoingDown
