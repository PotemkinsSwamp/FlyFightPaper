-- Every time you go down: what that flight earned (docs/plan/GOING-DOWN-PAYOUT-PLAN.md, Alan 2026-12-26). Paper slams down slip
-- by slip, each with its picture and number, onto one count; then the slips burst into XP scraps that rush into your level
-- bar. At the top right, clear of the fold cam's cards and of Launch, which is never held up: launching early rushes the rest
-- in at once. The server counts and sends it (RoundRuntime:flightDown); nothing earned, nothing shown.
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
local REST, FILL = 0.34, 0.75 -- seconds from the last slip to the burst, and the bar's filling
local RUSH = 4 -- how much faster what is left runs once you launch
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
local function levelAt(xp) return (Economy.levelForXP(math.max(0, math.floor(xp)) * 1000)) or 1 end

-- The slips in the order they land: small to big, a takedown last.
function GoingDown.order(slips)
	local list = {}
	for what, each in slips do
		if each.paper >= 1 then table.insert(list, { what = what, paper = each.paper, xp = each.xp }) end
	end
	table.sort(list, function(a, b)
		if (a.what == "fold") ~= (b.what == "fold") then return b.what == "fold" end
		return a.paper < b.paper or a.paper == b.paper and a.what < b.what
	end)
	while #list > MOST do
		local least = table.remove(list, 1)
		list[1] = { what = "more", paper = list[1].paper + least.paper, xp = list[1].xp + least.xp }
	end
	return list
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
		local slips = {}
		for i, each in list do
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
			local grow = Instance.new("UIScale")
			grow.Parent = strip
			slips[i] = { strip = strip, grow = grow, at = (i - 1) * BEAT, x = x + w / 2, y = y + h / 2, big = big, paper = each.paper, xp = each.xp }
		end
		show = { board = board, scale = scale, total = total, hop = hop, bar = bar, level = level, prize = prize, prizeHop = prizeHop, xp = xp, under = under, sheet = sheet, slips = slips,
			scraps = {}, plane = getPlane(), t = 0, sum = 0, paper = paper, from = event.xp - gained, to = event.xp, gained = gained, stay = event.stay,
			burst = (#list - 1) * BEAT + LAND + REST }
	end

	-- The bar at `xp`: words, filling and what stands at its end.
	local function fill(s, xp)
		local level, into, need = Economy.levelForXP(math.max(0, math.floor(xp)) * 1000)
		s.bar.Size = UDim2.fromOffset(BAR * 0.96 * (need and need > 0 and math.clamp(into / need, 0.01, 1) or 1), 30)
		s.level.Text = "Level " .. (level or 1)
	end
	-- What stands at the bar's end: the next thing you unlock (a gun's own picture, else a gold star).
	local function next(s, level)
		if s.next == level then return end
		s.next = level
		local part = LevelBar.nextPart(level)
		s.prize.Image = part and Assets.weapons[part.id] or Assets.results.goldStar
	end
	local function stamp(s, level)
		if s.stamp then s.stamp:Destroy() end
		s.stamp = PaperUI.image(s.sheet, "Stamp", Assets.shop.burstNew, 190, s.under - 186, 270, 193, -8)
		s.stamp.ZIndex = 20
		local words = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(s.stamp, "Words", "Level " .. level, 0, 0, 270, 193, 50)))
		words.Size, words.TextXAlignment, words.TextColor3, words.ZIndex = UDim2.fromScale(1, 1), Enum.TextXAlignment.Center, Color3.new(1, 1, 1), 21
		PaperUI.fitWords(words, 176)
		s.stampHop = Instance.new("UIScale")
		s.stampHop.Parent = s.stamp
		s.stampAt, s.prizeAt = s.t, s.t
		boom(0.62, 1.15)
	end

	local function step(s, dt)
		local up = s.plane and s.plane.Parent and s.plane:GetAttribute("State") == "DESTROYED"
		if not up and not (s.stay and s.t < s.burst + FILL + 1) then s.left = (s.left or 0) + dt end -- back in the air, or at the desk
		s.t += dt * (s.left and RUSH or 1)
		local t, phone = s.t, PaperUI.isPhone()
		s.scale.Scale = Quick.scale() * (phone and PHONE or 1)
		s.board.Position = UDim2.new(1, (40 - EDGE) * s.scale.Scale, 0, (TOP - 40) * Quick.scale())
		for i, slip in s.slips do
			local u = (t - slip.at) / LAND
			slip.strip.Visible = u >= 0 and t < s.burst + 0.16
			if u < 0 then continue end
			slip.grow.Scale = u < 1 and 2.2 - 1.2 * u * u or t > s.burst and 1 + (t - s.burst) * 2 or 1 + 0.12 * math.exp(-14 * (t - slip.at - LAND))
			if t > s.burst then slip.strip.ImageTransparency = math.clamp((t - s.burst) / 0.16, 0, 1) end
			if u >= 1 and not slip.down then
				slip.down = true
				s.sum += slip.paper
				s.total.Text = "+" .. math.floor(i == #s.slips and s.paper or s.sum)
				s.hopAt = t
				boom(slip.big and 0.72 or 2 ^ ((i - 1) * 1.5 / 12), slip.big and 1 or 0.5)
			end
		end
		s.hop.Scale = 1 + 0.35 * math.exp(-12 * (t - (s.hopAt or -9)))
		-- the burst: a handful of XP scraps out of every slip, into the bar's filling end
		if t >= s.burst and not s.torn then
			s.torn, s.xp.Visible = true, true
			Audio.play("tear")
			for _, slip in s.slips do
				for _ = 1, math.clamp(math.ceil(slip.xp / 8), 2, 4) do
					local size = math.random(26, 42)
					local piece = Guide.picture(s.sheet, "scrap" .. math.random(2), slip.x - size / 2, slip.y - size / 2, size, math.random(360))
					piece.ZIndex = 15
					table.insert(s.scraps, { piece = piece, x = slip.x, y = slip.y, outX = (math.random() - 0.5) * 150, outY = -20 - math.random() * 70, turn = math.random(-500, 500), at = s.burst + math.random() * (FILL - 0.45) })
				end
			end
			s.count = Audio.play("comboCount", nil, nil, nil, 1, FILL + 0.1)
		end
		local full = math.clamp((t - s.burst - 0.2) / (FILL - 0.1), 0, 1)
		if s.count and s.torn then s.count.PlaybackSpeed = 1 + 0.5 * full; if full >= 1 then s.count:Stop(); s.count = nil end end
		local now = s.from + s.gained * full
		if now ~= s.at then
			local level = levelAt(now)
			if s.at and level > levelAt(s.at) then stamp(s, level) end
			s.at = now
			fill(s, now)
			next(s, level)
		end
		local endX, endY = s.bar.Position.X.Offset + s.bar.Size.X.Offset, s.under + s.bar.Position.Y.Offset
		for _, scrap in s.scraps do
			local u = math.clamp((t - scrap.at) / 0.45, 0, 1)
			local k = u * u
			scrap.piece.Visible = u < 1
			scrap.piece.Position = UDim2.fromOffset(scrap.x + (endX - scrap.x) * k + scrap.outX * u * (1 - u) * 3, scrap.y + (endY - scrap.y) * k + scrap.outY * u * (1 - u) * 3)
			scrap.piece.Rotation = scrap.turn * u
		end
		s.prizeHop.Scale = 1 + 0.6 * math.exp(-7 * (t - (s.prizeAt or -9)))
		if s.stampHop then s.stampHop.Scale = math.max(0.01, 1 + 1.4 * (1 - outBack((t - s.stampAt) / 0.18))) end
		local gone = s.left and t > s.burst + FILL + 0.25 and s.left or 0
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
