-- What a duel shows (docs/systems/duels.md; pictures .planning/beta-05/13 to 15): between rounds the score, the clock, Ready and what
-- the other one flies; how a round went; the card at the end. While flying the score stands on the match's own pencil strip (FlightHUD, `line`).
-- Everything comes from the server's DuelView. The Root attribute Duel (this client only) is the phase, or nil outside a duel.
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local PaperUI = require(script.Parent.PaperUI)
local Ranks = require(Root.Shared.Ranks)
local PlanePhoto = require(script.Parent.PlanePhoto)
local ScreenFit = require(script.Parent.ScreenFit)
local Quick = require(script.Parent.QuickLaunch)
local Sheets = require(game.ReplicatedFirst:WaitForChild("FlyFightPaper"):WaitForChild("UISheets"))
local dress = require(script.Parent.TornPaper).dress
local Roof = require(script.Parent.DuelRoof)
local Audio = require(script.Parent.Audio)
local RunService = game:GetService("RunService")
local Rules = require(Root.Shared.DuelRules)
local Emotes = require(Root.Shared.EmoteRules)
local DuelScreens = { view = nil, changed = Instance.new("BindableEvent") }
local me = tostring(Players.LocalPlayer.UserId)
local V = Vector2.new
local GOLD, BRONZE, PALE, PURPLE, WHITE = Color3.fromRGB(255, 205, 40), Color3.fromRGB(176, 116, 10), Color3.fromRGB(236, 222, 250), Color3.fromRGB(112, 62, 170), Color3.new(1, 1, 1)
local WINS, PER_RANK = require(Root.Generated.Gameplay).duel.wins, require(Root.Generated.Gameplay).ranks.per_rank
local RankPoints = require(Root.Shared.RankPoints)

-- A piece at a place on the screen, drawn in 1080p points: `at` its spot there (UDim2), `anchor` the same corner of the piece.
local function holder(parent, name, anchor, at, w, h, turn)
	local frame = Instance.new("Frame")
	frame.Name, frame.BackgroundTransparency, frame.AnchorPoint = name, 1, anchor
	frame.Position, frame.Size, frame.Rotation, frame.Parent = at, UDim2.fromOffset(w, h), turn or 0, parent
	return frame
end
-- Torn paper with one line of words in its middle, that shrink to stay on it.
local function slip(parent, name, paper, turn, x, y, w, h, words, size, tilt)
	local frame = holder(parent, name, V(0, 0), UDim2.fromOffset(x, y), w, h, tilt)
	dress(frame, paper, turn)
	local label = PaperUI.loud(PaperUI.words(frame, "Words", words, w * 0.08, 0, w * 0.84, h, size))
	label.TextXAlignment, label.ZIndex = Enum.TextXAlignment.Center, 3
	PaperUI.fitWords(label, w * 0.8)
	return frame, label
end
local function words(parent, name, text, x, y, w, h, size)
	local label = PaperUI.loud(PaperUI.words(parent, name, text, x, y, w, h, size))
	label.TextXAlignment, label.ZIndex = Enum.TextXAlignment.Center, 3
	PaperUI.fitWords(label, w)
	return label
end
local function dot(parent, x, y, size, won)
	local ring = holder(parent, "Dot", V(0.5, 0.5), UDim2.fromOffset(x, y), size, size)
	ring.BackgroundColor3, ring.BackgroundTransparency, ring.ZIndex = PALE, 0, 3
	Instance.new("UICorner", ring).CornerRadius = UDim.new(0.5, 0)
	local edge = Instance.new("UIStroke")
	edge.Color, edge.Thickness, edge.Parent = won and BRONZE or PURPLE, size * 0.07, ring
	if won then
		local paper = PaperUI.image(ring, "Won", Assets.shop.circlePale, 0, 0, size, size)
		paper.ImageColor3, paper.ZIndex = GOLD, 3
	end
	return ring
end

-- A person's Roblox profile picture in the quick profile's frame on its sky; a bot's own face (drawn here: nothing to upload).
local function cut(label, id, x, y, w, h)
	local sheet = Sheets[id]
	label.Image, label.ImageRectOffset, label.ImageRectSize = sheet and sheet[1] or id, V(x, y) + (sheet and V(sheet[2], sheet[3]) or Vector2.zero), V(w, h)
end
local function robot(parent, s)
	local function piece(x, y, w, h, color, round, line)
		local f = Instance.new("Frame")
		f.BorderSizePixel, f.BackgroundColor3, f.Position, f.Size, f.ZIndex = 0, color, UDim2.fromScale(x, y), UDim2.fromScale(w, h), 4
		Instance.new("UICorner", f).CornerRadius = UDim.new(round, 0)
		if line then
			local edge = Instance.new("UIStroke")
			edge.Color, edge.Thickness, edge.Parent = PaperUI.INK, s * 0.022, f
		end
		f.Parent = parent
		return f
	end
	local paper = Color3.fromRGB(246, 232, 210)
	piece(0.485, 0.2, 0.03, 0.16, PaperUI.INK, 0)
	piece(0.45, 0.13, 0.1, 0.1, GOLD, 0.5, true)
	piece(0.13, 0.47, 0.12, 0.2, paper, 0.3, true)
	piece(0.75, 0.47, 0.12, 0.2, paper, 0.3, true)
	piece(0.2, 0.34, 0.6, 0.46, paper, 0.2, true)
	piece(0.32, 0.48, 0.09, 0.09, PaperUI.INK, 0.5)
	piece(0.59, 0.48, 0.09, 0.09, PaperUI.INK, 0.5)
	piece(0.38, 0.66, 0.24, 0.035, PaperUI.INK, 0.5)
end
function DuelScreens.face(parent, x, y, size, userId, turn)
	local frame = holder(parent, "Face", V(0, 0), UDim2.fromOffset(x, y), size, size, turn)
	local pieces = Assets.profile.pieces1
	local sky = PaperUI.image(frame, "Sky", "", size * 0.12, size * 0.12, size * 0.76, size * 0.76)
	sky.ScaleType, sky.ZIndex = Enum.ScaleType.Stretch, 2
	cut(sky, pieces, 308, 0, 236, 234)
	if userId then
		local head = PaperUI.image(frame, "Head", "rbxthumb://type=AvatarHeadShot&id=" .. userId .. "&w=150&h=150", size * 0.12, size * 0.12, size * 0.76, size * 0.76)
		head.ZIndex = 3
	else robot(sky, size * 0.76) end
	local edge = PaperUI.image(frame, "Frame", "", 0, 0, size, size)
	edge.ScaleType, edge.ZIndex = Enum.ScaleType.Stretch, 5
	cut(edge, pieces, 0, 0, 302, 315)
	return frame
end

local function sides(view)
	local mine, theirs = {}, {}
	for _, plane in view.planes do table.insert(plane.side == view.side and mine or theirs, plane) end
	table.sort(mine, function(a, b) return a.id == me or b.id ~= me and a.id < b.id end)
	return mine, theirs
end
local function nameOf(list) return #list == 1 and (list[1].bot and "Bot" or list[1].name) or "Them" end

-- The words of the pencil strip while flying, or nil. crayon: FlightHUD's (text, colour).
function DuelScreens.line(crayon)
	local view = DuelScreens.view
	if not view or view.phase ~= "FIGHT" and view.phase ~= "SHOWN" then return nil end
	local _, theirs = sides(view)
	local function dots(won) return crayon(string.rep("●", won), "F2B010") .. crayon(string.rep("●", WINS - won), "A78CC4") end
	local left = crayon(view.size > 1 and "Us" or "You", "D7282F") .. "  " .. dots(view.wins[view.side])
	local right = dots(view.wins[3 - view.side]) .. "  " .. crayon((nameOf(theirs):gsub("[<>&]", "")), "7B3FB8")
	return left .. string.rep("\u{A0}", view.size > 1 and 24 or 13) .. right, left, right
end

-- In the gap of that line everybody's plane, small: you red, your partner blue, the others orange; grey once down, gold while they glow.
-- strip, line: FlightHUD's pencil and its words.
local icons, probes = {}, nil
function DuelScreens.icons(strip, line)
	if not probes then
		probes = { line:Clone(), line:Clone() }
		for i, probe in probes do
			probe.Name, probe.TextTransparency, probe.Parent = "Probe" .. i, 1, strip
			for _, child in probe:GetDescendants() do if child:IsA("UIStroke") then child:Destroy() end end
			probe:GetPropertyChangedSignal("TextBounds"):Connect(function() DuelScreens.icons(strip, line) end)
		end
		line:GetPropertyChangedSignal("TextBounds"):Connect(function() DuelScreens.icons(strip, line) end)
	end
	local text, left, right = DuelScreens.line(function(words, hex) return ('<font color="#%s">%s</font>'):format(hex, words) end)
	for i, probe in probes do
		local part = ({ left, right })[i] or ""
		if probe.Text ~= part then probe.Text = part end
	end
	local shown = 0
	local view = DuelScreens.view
	if text and line.AbsoluteSize.Y > 0 then
		local k = line.Size.Y.Offset / line.AbsoluteSize.Y
		local middle, half = line.Position.X.Offset + line.Size.X.Offset / 2, line.TextBounds.X * k / 2
		local from, to = middle - half + probes[1].TextBounds.X * k, middle + half - probes[2].TextBounds.X * k
		local w, all = line.Size.Y.Offset * 0.6, view.size * 2
		local step = w * 1.08
		local x = (from + to) / 2 - (all * step + w * 0.3) / 2 + step / 2
		local mine, theirs = sides(view)
		for i = 1, all do
			local plane = i <= view.size and mine[view.size + 1 - i] or theirs[i - view.size] -- (you in the middle, beside the others)
			if plane then
				shown += 1
				local icon = icons[shown]
				if not icon then
					icon = PaperUI.image(strip, "Plane", Assets.mainmenu.plane, 0, 0, 10, 10)
					icon.AnchorPoint, icon.ZIndex = V(0.5, 0.5), 5
					icons[shown] = icon
				end
				local glows = view.pulse and i > view.size and view.phase == "FIGHT"
				local big = w * (glows and 1.25 or 1)
				icon.Visible, icon.Size = true, UDim2.fromOffset(big, big * 589 / 680)
				icon.Position = UDim2.fromOffset(x + (i - 1) * step + (i > view.size and w * 0.3 or 0), line.Size.Y.Offset / 2 + 2)
				icon.ImageRectOffset, icon.ImageRectSize = V(i <= view.size and 0 or 680, 0), V(i <= view.size and 680 or -680, 589)
				icon.ImageColor3 = plane.down and Color3.fromRGB(120, 112, 128) or i > view.size and (glows and GOLD or Color3.fromRGB(255, 150, 60)) or plane.id == me and Color3.fromRGB(255, 92, 84) or Color3.fromRGB(96, 156, 255)
				icon.ImageTransparency = plane.down and 0.35 or 0
			end
		end
	end
	for i = shown + 1, #icons do icons[i].Visible = false end
end

local gui, stage, pieces, clock, phaseShown
local rankMoved, timesShown -- the bar has run for this duel; how many times over the card's Paper counts (2x)
local rankStart, rankBit -- your Rank Points as the duel began; what writes the end card's bit of paper
local function clear()
	rankBit = nil
	if stage then stage:Destroy() end
	stage, pieces, clock = nil, {}, nil
end
local function scaled(frame, pc, phone, tablet)
	local scale = Instance.new("UIScale")
	scale.Parent = frame
	local function fit() scale.Scale = ScreenFit.scale(0.34) * (({ pc = pc, phone = phone, tablet = tablet })[ScreenFit.kind()] or 1) end
	ScreenFit.watch(fit)
	fit()
	return scale
end

-- Between rounds, bottom right: what you do on the roof if you win (Alan 2027-01-01: "a quick way while you're in the duels to switch your
-- emotes"). < and > go through the emotes you have; what stands there is worn, as on the Emotes page. Two a side: also the one for who did less.
local SAVE_AFTER = 0.5 -- seconds without a tap
local picked = {} -- what you tapped here, until the save has it
local function emotes(size)
	local player = Players.LocalPlayer
	local kinds = { { "leader", "EmoteLeader", size > 1 and "Emote, in front" or "Emote if you win" }, size > 1 and { "runner_up", "EmoteRunnerUp", "Emote, behind" } or nil }
	local box = holder(stage, "Emotes", V(1, 1), UDim2.new(1, -24, 1, -20), 560, 214 * #kinds)
	scaled(box, 0.72, 1, 0.85)
	pieces.emotes = box
	for i, kind in kinds do
		local own = {}
		for _, emote in Emotes.list(kind[1]) do
			if Emotes.owns({ owned = Emotes.ownedSet(player:GetAttribute("EmotesOwned")) }, emote.id) then table.insert(own, emote) end
		end
		local row = holder(box, kind[1], V(0, 0), UDim2.fromOffset(0, (i - 1) * 214), 560, 214)
		local paper = holder(row, "Paper", V(0, 0), UDim2.fromOffset(0, 58), 560, 150, i % 2 == 1 and -0.6 or 0.6)
		dress(paper, "paleBlue", i)
		slip(row, "When", "tagGold", i, 80, 0, 400, 76, kind[3], 46, 0.8)
		local name = words(paper, "Name", "", 130, 10, 300, 136, 66)
		local function show()
			local worn = picked[kind[1]] or player:GetAttribute(kind[2]) or Emotes.free(kind[1])
			name.Text = Emotes.get(worn).name
			PaperUI.fitWords(name, 300)
			return worn
		end
		show()
		local function turn(by)
			local worn, at = show(), 1
			for n, emote in own do if emote.id == worn then at = n end end
			local id = own[(at - 1 + by) % #own + 1].id
			picked[kind[1]] = id
			show()
			task.delay(SAVE_AFTER, function()
				if picked[kind[1]] ~= id then return end
				if player:GetAttribute(kind[2]) ~= id then Root.RoundAction:FireServer("wearEmote", id) end
				task.delay(3, function() if picked[kind[1]] == id then picked[kind[1]] = nil end end) -- (from then on the save says what is worn)
			end)
		end
		if #own > 1 then
			for _, arrow in { { "Previous", "<", 8, -1 }, { "Next", ">", 432, 1 } } do
				PaperUI.button(paper, arrow[1], Assets.shop.circlePale, arrow[2], arrow[3], 15, 120, 120, 0, function() turn(arrow[4]) end, 84).ImageColor3 = GOLD
			end
		end
	end
end

-- Between rounds: the score with the clock in its middle, the round, Ready, what they fly.
local function rest(view)
	local mine, theirs = sides(view)
	local top = holder(stage, "Score", V(0.5, 0), UDim2.new(0.5, 0, 0, 10), 1340, 260)
	scaled(top, 0.72, 0.8)
	if PaperUI.isPhone() then top.Position = UDim2.new(0.5, 0, 0, 48) end -- (under the Menu button: a way out)
	local paper = holder(top, "Paper", V(0, 0), UDim2.fromOffset(0, 14), 1340, 176)
	dress(paper, "lilac", 0)
	words(paper, "You", view.size > 1 and "Us" or "You", 90, 0, 210, 176, 84)
	words(paper, "Them", nameOf(theirs), 1040, 0, 220, 176, 84)
	for i = 1, WINS do
		dot(paper, 340 + (i - 1) * 84, 88, 72, i <= view.wins[view.side])
		dot(paper, 832 + (i - 1) * 84, 88, 72, i <= view.wins[3 - view.side])
	end
	local face = PaperUI.image(top, "Clock", Assets.shop.circlePale, 670 - 102, 0, 204, 204)
	face.ZIndex = 4
	clock = words(top, "Seconds", "", 670 - 80, 4, 160, 196, 112)
	clock.ZIndex = 5
	slip(top, "Round", "row", 1, 670 - 160, 196, 320, 66, "Round " .. view.round + 1, 46)
	for _, list in { mine, theirs } do
		local all = true
		for _, plane in list do all = all and (plane.ready or plane.bot) end
		if all then PaperUI.image(paper, "Tick", Assets.trainingboard.tick, list == mine and 158 or 1112, 124, 74, 66).ZIndex = 5 end
	end

	local ready = false
	for _, plane in mine do if plane.id == me then ready = plane.ready end end
	local low = holder(stage, "Low", V(0.5, 1), UDim2.new(0.5, 0, 1, -16), 640, 176)
	scaled(low, 0.72, 1, 0.85) -- (a tablet has less width for the three along the bottom)
	local button = PaperUI.button(low, "Ready", Assets.deskMenu.stripGreen, ready and "Ready!" or "Ready", 0, 6, 640, 164, -1, function() Root.FlightAction:FireServer("launch") end, 100)
	button.ImageColor3 = ready and Color3.fromRGB(170, 170, 170) or WHITE
	for _, x in { 34, 560 } do PaperUI.image(button, "Pin", Assets.hud.pinRed, x, 4, 46, 46).ZIndex = 3 end
	pieces.low = low

	emotes(view.size)

	-- What they fly: the plane as it is and its guns.
	local both = holder(stage, "TheyFly", V(0, 1), UDim2.new(0, 24, 1, -20), 640, 150 * #theirs)
	scaled(both, 0.72, 1, 0.85)
	pieces.card = both
	for i, other in theirs do
		local wide = 640
		local card = holder(both, "Plane" .. i, V(0, 0), UDim2.fromOffset(0, (i - 1) * 154), wide, 150, i % 2 == 1 and 1 or -0.6)
		dress(card, "row", 1)
		words(card, "Who", nameOf({ other }) .. " flies", 44, 0, 224, 150, 60)
		local view3d = PlanePhoto.viewport(card, "Plane", 268, 4, 170, 142)
		view3d.ZIndex = 3
		PlanePhoto.show(view3d, other.loadout, 0.8, 0, other.skin)
		local shown, x = {}, 442
		for _, gun in other.loadout.weapon_mounts do
			if gun and not shown[gun] and Assets.weapons[gun] and x < 600 then
				shown[gun] = true
				PaperUI.image(card, gun, Assets.weapons[gun], x, 34, 82, 82).ZIndex = 3
				x += 86
			end
		end
	end
end

-- For three seconds: how the round went.
local function told(view)
	local won = view.won == view.side
	local text = view.won == nil and "Nobody's round" or won and "Your round!" or view.size > 1 and "Their round" or nameOf(select(2, sides(view))) .. "'s round"
	local top = holder(stage, "Told", V(0.5, 0), UDim2.fromScale(0.5, 0.2), 620, 150, -1)
	scaled(top, 0.85)
	slip(top, "Slip", won and "tagGreen" or view.won and "tagRed" or "grey", 0, 0, 0, 620, 150, text, 84)
end

-- The card comes down onto the screen like a slap: big to small, a knock, scraps of paper from under it (Alan 2027-01-01: "no boom, pop").
local LAND = 0.14
local function slam(card, scale, size)
	local scraps, began = {}, os.clock()
	for i = 1, 18 do
		local scrap = holder(card, "Scrap", V(0.5, 0.5), UDim2.fromOffset(565, 430), 74, 40)
		dress(scrap, ({ "tagRed", "tagGold", "tagGreen", "paleBlue", "lilac", "row" })[i % 6 + 1], i % 4)
		scrap.ZIndex, scrap.Visible = -1, false
		local way = i / 18 * 2 * math.pi + math.random() * 0.3
		table.insert(scraps, { frame = scrap, v = V(math.cos(way) * 1500, math.sin(way) * 1150) * (0.8 + 0.5 * math.random()), spin = math.random(-500, 500) })
	end
	Audio.play("aPlusSlap")
	Audio.play("comboSlam", nil, nil, nil, 0.7)
	local step
	step = RunService.RenderStepped:Connect(function()
		local t = os.clock() - began
		if not card.Parent or t > 1.1 then
			step:Disconnect()
			for _, scrap in scraps do scrap.frame:Destroy() end
			if card.Parent then scale.Scale, card.Rotation, card.Position = size, 0, UDim2.fromScale(0.5, 0.5) end
			return
		end
		local a = math.min(t / LAND, 1)
		local u = math.max(t - LAND, 0)
		local left = u > 0 and math.exp(-u * 9) or 0
		scale.Scale = size * (2.3 - 1.3 * a * a - 0.05 * math.sin(math.min(u / 0.16, 1) * math.pi))
		card.Rotation = 9 * (1 - a) + 1.6 * math.sin(u * 50) * left
		card.Position = UDim2.new(0.5, 14 * math.sin(u * 71) * left, 0.5, 18 * math.cos(u * 83) * left)
		for _, scrap in scraps do
			scrap.frame.Visible = u > 0
			local far = scrap.v * (1 - math.exp(-3 * u)) / 3
			scrap.frame.Position = UDim2.fromOffset(565 + far.X * 1.9, 430 + far.Y * 1.9 + 900 * u * u)
			scrap.frame.Rotation = scrap.spin * u
		end
	end)
end

-- The end: who won, how, the Paper, and the question.
local function over(view, again)
	local mine, theirs = sides(view)
	local won = view.winner == view.side
	local dim = Instance.new("TextButton") -- (taps behind it land nowhere)
	dim.Name, dim.Text, dim.AutoButtonColor, dim.BorderSizePixel, dim.ZIndex = "Dim", "", false, 0, 0
	dim.BackgroundColor3, dim.BackgroundTransparency, dim.Size, dim.Parent = Color3.new(0, 0, 0), 0.45, UDim2.fromScale(1, 1), stage
	local card = holder(stage, "Card", V(0.5, 0.5), UDim2.fromScale(0.5, 0.5), 1130, 1040)
	local scale = scaled(card, 0.92)
	local size = scale.Scale
	if not again then slam(card, scale, size) end -- (drawn again for an answer or a late 2x: it lies there already)
	local back = holder(card, "Back", V(0, 0), UDim2.fromOffset(90, 0), 950, 830, -1)
	dress(back, "goldBoard", 0)
	back.ZIndex = 0 -- (under the sheet whatever happens to the card's other pieces: taking the scraps away shuffled the order, and the gold covered everything, Alan 2027-01-01)
	local sheet = holder(card, "Sheet", V(0, 0), UDim2.fromOffset(118, 26), 894, 778)
	dress(sheet, "board", 1)
	slip(sheet, "Title", won and "red" or "blue", 0, 40, 32, 560, 150, won and "You win!" or view.winner and "You lose" or "Draw", 104, -1)
	local star = PaperUI.image(sheet, "Star", Assets.results.goldStar, 622, 4, 210, 210, 4)
	star.ZIndex = 3
	words(sheet, "Score", view.wins[view.side] .. " - " .. view.wins[3 - view.side], 646, 58, 162, 114, 68).ZIndex = 4
	local function people(list, x)
		local n = #list
		for i, plane in list do
			if n > 1 then x = list == mine and 34 or 490 end -- (two a side: a gap with VS between them, and each side's own paper)
			local at = x + (i - 1) * 196
			DuelScreens.face(sheet, at, 196, n > 1 and 164 or 182, plane.userId, i % 2 == 1 and -2 or 2)
			slip(sheet, "Name", n == 1 and "row" or list == mine and "paleBlue" or "lilac", i, n > 1 and at - 10 or at - 47, n > 1 and 364 or 382, n > 1 and 188 or 276, 74, plane.id == me and "You" or plane.bot and "Bot" or plane.name, 46)
		end
	end
	words(sheet, "Versus", "VS", 397, 234, 100, 100, 70)
	people(mine, 146)
	people(theirs, 566)

	-- What the duel moved your Rank Points (Alan 2027-01-01): your badge, the crayon bar to the next one filling or falling, the change. They can
	-- land after the card. Beginners have none yet: no bar.
	local points = holder(sheet, "Rank", V(0, 0), UDim2.fromOffset(24, 462), 846, 126)
	dress(points, "row", 3)
	points.Visible = false
	local function badgeAt(x)
		local badge = Ranks.badge(1, 0)
		badge.AnchorPoint, badge.Position, badge.Size, badge.ZIndex, badge.Parent = V(0.5, 0.5), UDim2.fromOffset(x, 62), UDim2.fromOffset(88, 88), 3, points
		return badge
	end
	local own, next = badgeAt(80), badgeAt(634)
	local named = words(points, "Named", "", 136, 6, 442, 50, 42)
	local frame = PaperUI.image(points, "Frame", Assets.results.xpFrame, 136, 58, 442, 48)
	frame.ScaleType, frame.ZIndex = Enum.ScaleType.Stretch, 3
	local function fill(name, z)
		local bar = PaperUI.image(points, name, Assets.results.xpFill, 144, 59, 0, 46)
		bar.ScaleType, bar.ZIndex, bar.AnchorPoint = Enum.ScaleType.Stretch, z, V(0, 0.5)
		return bar
	end
	local light, dark = fill("Moved", 4), fill("Held", 5) -- (what came or went, light; what you have for sure, dark)
	dark.ImageColor3 = Color3.fromRGB(170, 170, 170)
	local change = words(points, "Change", "", 690, 14, 136, 96, 66)
	local begun = os.clock()
	local landed, last
	function rankBit()
		local player = Players.LocalPlayer
		local after = player:GetAttribute("RankPoints")
		local before = after and rankStart or after
		points.Visible = after ~= nil and (after > 0 or before > 0)
		if not points.Visible then return end
		if after ~= last then last, landed = after, math.max(os.clock(), begun + 0.5) end
		local p = rankMoved and 1 or math.clamp((os.clock() - landed) / 0.9, 0, 1)
		if p == 1 and after ~= before then rankMoved = true end
		local value = before + (after - before) * p * (2 - p)
		local rank = math.max(RankPoints.rank(value), p == 1 and player:GetAttribute("Rank") or 1)
		local function wide(n) return UDim2.fromOffset(426 * (rank >= #Ranks.NAMES and 1 or math.clamp(n / PER_RANK - (rank - 1), 0, 1)), 46) end
		Ranks.set(own, rank, player:GetAttribute("Prestige") or 0)
		next.Visible = rank < #Ranks.NAMES
		if next.Visible then Ranks.set(next, rank + 1, 0) end
		light.Size, dark.Size = wide(math.max(before, value)), wide(math.min(before, value))
		light.ImageColor3 = after < before and Color3.fromRGB(235, 90, 80) or WHITE
		named.Text = ("%d Rank Points"):format(value + 0.5)
		local by = after - before
		change.Text = (by > 0 and "+" or "") .. by
		change.TextColor3 = by >= 0 and Color3.fromRGB(30, 130, 50) or Color3.fromRGB(140, 30, 30)
	end
	rankBit()

	-- What it paid, and for what.
	local earned = view.paper or {}
	local pay = holder(sheet, "Pay", V(0, 0), UDim2.fromOffset(24, 598), 708, 156)
	dress(pay, "row", 2)
	if earned.parts then
		local i = 0
		for _, part in { { "Flying", "finished" }, { "Hits", "hits" }, { "Folds", "folds" }, { "Rounds", "rounds" }, { "Untouched", "clean" }, { "Win", "win" } } do
			local paper = earned.parts[part[2]]
			if paper > 0 then
				local line = PaperUI.words(pay, part[2], part[1] .. " +" .. paper, 32 + i % 2 * 204, 10 + i // 2 * 46, 196, 46, 42)
				line.ZIndex = 3
				PaperUI.fitWords(line, 196)
				i += 1
			end
		end
	end
	PaperUI.image(pay, "Stack", Assets.shop.iconStack, 446, 34, 94, 80).ZIndex = 3
	words(pay, "Paper", "+" .. math.floor((earned.paper or 0) * (earned.times or 1)), 544, 8, 146, 140, 66)
	if (earned.times or 1) > 1 then words(pay, "Times", earned.times .. "x", 446, 108, 94, 42, 42) end
	if (earned.paper or 0) == 0 then
		for _, piece in pay:GetChildren() do if piece:IsA("TextLabel") or piece.Name == "Stack" then piece:Destroy() end end
		words(pay, "None", view.left and "No Paper" or "3 a day with the same pilot", 30, 0, 648, 156, 48)
	end
	local waiting = view.again == true
	local function answer(again) return function() Root.RoundAction:FireServer("duelAnswer", again) end end
	if view.size > 1 then -- (two a side: also with the same partner against somebody else)
		local x = view.left and 200 or 0
		if not view.left then
			local again = PaperUI.button(card, "Rematch", Assets.deskMenu.stripYellow, waiting and "Asked..." or "Rematch", 0, 846, 370, 140, -1, answer(true), 72)
			if view.again then again.ImageColor3, again.Interactable = Color3.fromRGB(175, 175, 175), false end
			x = 390
		end
		local rivals = PaperUI.button(card, "Rivals", Assets.deskMenu.stripGreen, view.again == "rivals" and "Asked..." or "New rivals", x, 846, 410, 140, 1, answer("rivals"), 72)
		if view.again then rivals.ImageColor3, rivals.Interactable = Color3.fromRGB(175, 175, 175), false end
		PaperUI.button(card, "Back", Assets.deskMenu.stripBlue, "Back", x + 430, 846, 310, 140, -1, answer(false), 72)
	elseif view.left then
		PaperUI.button(card, "Back", Assets.deskMenu.stripBlue, "Back to match", 290, 846, 550, 150, 1, answer(false), 76)
	else
		local again = PaperUI.button(card, "Rematch", Assets.deskMenu.stripYellow, waiting and "Asked..." or "Rematch", 0, 846, 550, 150, -1, answer(true), 86)
		if waiting then again.ImageColor3, again.Interactable = Color3.fromRGB(175, 175, 175), false end
		PaperUI.button(card, "Back", Assets.deskMenu.stripBlue, "Back to match", 580, 846, 550, 150, 1, answer(false), 76)
	end
	PaperUI.image(sheet, "Clock", Assets.shop.circlePale, 748, 624, 108, 108).ZIndex = 3 -- (how long there is to answer)
	clock = words(sheet, "Seconds", "", 762, 626, 80, 104, 54)
	clock.ZIndex = 4
end

-- First the winners on the tallest roof (DuelRoof), then the card. True while they have the screen.
local function winnersOf(view, side)
	local mine, theirs = sides(view)
	local won = side == view.side
	local list, winners = won and mine or theirs, {}
	table.sort(list, Rules.better)
	for i, plane in list do winners[i] = { actorId = plane.id, displayName = plane.id == me and "You" or plane.bot and "Bot" or plane.name, loadout = plane.loadout, skin = plane.skin } end
	return winners, won
end
local roofFor -- the duel's end it was shown for
local function onRoof(view)
	if not view.scene or roofFor == view.scene then return Root:GetAttribute("DuelRoof") == true end
	roofFor = view.scene
	local winners, won = winnersOf(view, view.winner)
	local title = won and "You win!" or #winners > 1 and "They win!" or winners[1].displayName .. " wins!"
	local plays = Roof.play(winners, title, view.roof, tostring(view.scene), view.scene, function()
		Root:SetAttribute("DuelRoof", nil)
		if DuelScreens.view and DuelScreens.view.phase == "OVER" then DuelScreens.show(DuelScreens.view) end
	end)
	Root:SetAttribute("DuelRoof", plays or nil)
	return plays
end

local DRAW = { REST = rest, SHOWN = told, OVER = over }
function DuelScreens.show(view)
	-- A duel (or a rematch) begins: remember the points it starts from.
	if view and view.phase ~= "OVER" and (not DuelScreens.view or DuelScreens.view.phase == "OVER") then
		rankStart, rankMoved = Players.LocalPlayer:GetAttribute("RankPoints"), nil
	end
	DuelScreens.view = view
	if Root:GetAttribute("Duel") ~= (view and view.phase) then Root:SetAttribute("Duel", view and view.phase) end
	DuelScreens.changed:Fire()
	if view and view.phase == "OVER" and phaseShown == "OVER" and stage and view.again == nil and timesShown == (view.paper and view.paper.times) then return end -- (the same card)
	local again = phaseShown == "OVER"
	clear()
	if not view or view.phase ~= "OVER" then Roof.stop();Root:SetAttribute("DuelRoof", nil) elseif onRoof(view) then phaseShown = nil;return end
	if view and view.phase == "SHOWN" and view.won and view.wins[view.won] >= WINS then Roof.ready((winnersOf(view, view.won))) end -- (that was the last round)
	phaseShown, timesShown = view and view.phase, view and view.paper and view.paper.times
	if not view or not DRAW[view.phase] then return end
	stage = Instance.new("Frame")
	stage.Name, stage.BackgroundTransparency, stage.Size, stage.Parent = "Stage", 1, UDim2.fromScale(1, 1), gui
	DRAW[view.phase](view, again)
end

function DuelScreens.start(playerGui)
	gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "Duel", true, false, 7
	gui.ScreenInsets, gui.ZIndexBehavior, gui.Parent = Enum.ScreenInsets.DeviceSafeInsets, Enum.ZIndexBehavior.Sibling, playerGui
	Root:WaitForChild("DuelView").OnClientEvent:Connect(DuelScreens.show)
	task.spawn(function()
		while true do
			task.wait(rankBit and 0 or 0.1)
			local view = DuelScreens.view
			if rankBit then rankBit() end
			if clock and clock.Parent and view then
				local text = tostring(math.max(0, math.ceil((view.untilAt or 0) - workspace:GetServerTimeNow())))
				if clock.Text ~= text then clock.Text = text end
			end
			-- The mechanic's sheet or a menu lies over the desk: only the end card stays.
			gui.Enabled = not (Root:GetAttribute("OverlayOpen") or phaseShown == "REST" and Quick.sheet)
		end
	end)
end

return DuelScreens
