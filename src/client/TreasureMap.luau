-- The Treasure Map (the playtime chart; docs/plan/PLAYTIME-REWARDS-PLAN.md, "The look"). Built from Alan's approved
-- concept (.planning/playtime/map-c.png) by his rule (docs/decisions/2026-11-25-concept-to-screen.md): the concept's
-- pieces, drawn again clean by Codex on cut-out sheets, each put where the concept draws it (TreasureMapLayout, made by
-- .planning/playtime/pack_map.py).
-- Playing walks the trail: the teal ribbon and the paper plane show how far today's play has got, a gold star marks a stop
-- reached, a tick a stop taken. Tap a starred stop to take its prize; the chest on the X opens the chest's choice
-- (PickOne).
-- How it moves (Alan 2026-11-28): the stops pop in when the map opens; the ribbon grows with the plane at its tip from
-- where it was last seen to where play has got, a star landing on each stop it reaches; a stop with a prize to take hops
-- and shakes; taking it stamps the tick on with a jolt, a coin sound and the prize's words rising off it.
-- The counting and the prizes are the server's (RoundRuntime, HangarService, shared/PlaytimeRules); this only draws them.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Rules = require(Root.Shared.PlaytimeRules)
local Economy = require(Root.Generated.Economy).playtime
local PaperUI = require(script.Parent.PaperUI)
local Audio = require(script.Parent.Audio)
local Layout = require(script.Parent.TreasureMapLayout)
local PickOne = require(script.Parent.PickOne)
local TreasureMap = {}

local BOX_SECONDS = Economy.box_seconds
-- ponytail: the layout's word widths (.planning/playtime/words.json) are about 8% narrower than the concept's lettering
-- (both measured on a Play capture, 2026-11-28). Correct words.json at the next rebuild of the layout and drop this.
local WORD_WIDTH = 1.08
local LANDMARK = { [4] = true, [8] = true, [12] = true, [16] = true } -- every fourth stop says its time too
-- Star (reached) and tick (taken) beside each stop's icon, from the concept's row 3: offsets from where the path
-- crosses the stop. The landmarks carry them beside their pictures.
local STAR, TICK = Vector2.new(-38, 27), Vector2.new(45, 10)
local MARKS = { [4] = { Vector2.new(52, 25), Vector2.new(96, 2) }, [8] = { Vector2.new(-125, 42), Vector2.new(125, 42) },
	[12] = { Vector2.new(-100, 32), Vector2.new(100, 28) }, [16] = { Vector2.new(-72, 50), Vector2.new(72, 50) } }
local POP = PaperUI.POP

local function clock(seconds)
	seconds = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end
local length = PickOne.length -- 960 -> "16 min", 3840 -> "64 min"
function TreasureMap.words(box) -- the lines written on a stop's label, as the concept writes them
	local prize, lines = Rules.prize(box), {}
	if LANDMARK[box] then table.insert(lines, length(box * BOX_SECONDS)) end
	if prize.paper then table.insert(lines, PaperUI.commas(prize.paper) .. " Paper") end
	if prize.paper_seconds then table.insert(lines, (prize.paper_seconds // 60) .. " min 2x Paper") end
	if prize.xp_seconds then table.insert(lines, (prize.xp_seconds // 60) .. " min 2x XP") end
	return lines
end

-- The map's door is a "Rewards" strip (Alan 2026-11-28): this puts the red "!" on one, shown only while a prize waits
-- on the map or a daily gift waits to be claimed (GiftWaiting, set by MenuController; Alan 2026-12-18), hopping the way
-- a ready stop does so the eye finds it.
function TreasureMap.notify(strip, size, phoneSize)
	local player = game:GetService("Players").LocalPlayer
	local flag = PaperUI.bang(strip, size, phoneSize)
	local hop = TweenService:Create(flag, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1, true),
		{ Position = flag.Position - UDim2.fromOffset(0, size * 0.3) })
	local function show()
		flag.Visible = (player:GetAttribute("PlaytimeReady") or 0) + (player:GetAttribute("GiftWaiting") or 0) > 0
		if flag.Visible then hop:Play() else hop:Cancel() end
	end
	player:GetAttributeChangedSignal("PlaytimeReady"):Connect(show)
	player:GetAttributeChangedSignal("GiftWaiting"):Connect(show)
	show()
end

-- Where the plane is: `along` sheet pixels down the path, and which way the path runs there.
local path = Layout.path
local function at(along)
	local s, points = path.s, path.points
	for i = 2, #s do
		if s[i] >= along or i == #s then
			local f = math.clamp((along - s[i - 1]) / math.max(1e-3, s[i] - s[i - 1]), 0, 1)
			local a, b = Vector2.new(table.unpack(points[i - 1])), Vector2.new(table.unpack(points[i]))
			local d = b - a
			return a:Lerp(b, f), math.deg(math.atan2(d.Y, d.X))
		end
	end
	return Vector2.new(table.unpack(points[1])), 0
end

function TreasureMap.new(playerGui, api)
	-- An overlay (Alan 2026-12-04): the main menu stays behind it, dimmed; the map's own picture without the cork round it.
	local cover, sheet = PaperUI.screen(playerGui, "TreasureMap", {})
	cover.Parent.DisplayOrder = 11
	-- It catches every tap, so the menu's buttons behind can't be pressed through it; only its X goes back.
	local blocker = Instance.new("TextButton")
	blocker.Name, blocker.Text, blocker.BackgroundTransparency, blocker.AutoButtonColor = "Blocker", "", 1, false
	blocker.Size, blocker.ZIndex, blocker.Parent = UDim2.fromScale(1, 1), 0, cover
	local ids = Assets.playtime.map
	local self = { frame = cover }

	-- One piece of the concept, from its upload sheet, at its concept spot (`from`: the corner of the group it sits in).
	local function piece(name, parent, class, from)
		local p = Layout.pieces[name]
		local label = Instance.new(class or "ImageLabel")
		label.Name, label.BackgroundTransparency, label.Image = name, 1, ids.sheets[p.sheet] or ""
		label.ImageRectOffset, label.ImageRectSize = Vector2.new(p.rx, p.ry), Vector2.new(p.w, p.h)
		label.Position = UDim2.fromOffset(p.x - (from and from.X or 0), p.y - (from and from.Y or 0))
		label.Size, label.ZIndex = UDim2.fromOffset(p.w, p.h), p.z
		label.Parent = parent or sheet
		return label
	end
	local mover, pop, pressable, sway = PaperUI.mover, PaperUI.pop, PaperUI.pressable, PaperUI.sway
	local tiles = {}
	for i, t in Layout.tiles do
		local tile = Instance.new("ImageLabel")
		tile.Name, tile.BackgroundTransparency, tile.Image, tile.ZIndex = "Sheet" .. i, 1, ids.tiles[i] or "", 0
		tile.Position, tile.Size, tile.Parent = UDim2.fromOffset(t.x, t.y), UDim2.fromOffset(t.w, t.h), sheet
		tiles[i] = tile
	end
	-- At the desk in a match (Alan 2026-11-29): only the map, over the live game. No board behind it, no dimming, and
	-- the sheet's own picture without the cork round it or the tape ("no piece of tape, just the map"). Called before
	-- the map is shown.
	-- Over the main menu it is an overlay too (Alan 2026-12-04): the same map with no cork or tape, the menu dimmed.
	function self.float(on)
		cover.BackgroundTransparency = on and 1 or 0.45
		for i, tile in tiles do tile.Image = ids.floatTiles[i] or "" end
	end
	local pick -- the chest's choice (PickOne), made below
	function self.busy() return pick ~= nil and pick.busy() end -- the chest's choice is up
	self.float(false)
	for _, name in { "title", "start" } do piece(name) end
	-- The daily gift's door (docs/plan/DAILY-GIFT-PLAN.md), at the map's foot where the concept's footer was. It was a
	-- taped cream strip; Alan 2026-12-18, after his Play: "it just looks like a piece of tape. I didn't even know it
	-- was there"; it must show what it is and "jump and kind of pulsate" while a gift waits. So the door is the Gift
	-- Calendar's own Golden Star chest beside a torn plate saying "Daily gift", both from the calendar's sheets (no new
	-- pictures), centred on the map with its plate tucked under the lighthouse's label. While a gift waits it hops and shakes as a ready stop does, the chest
	-- swells and shrinks over a warm glow, and it wears the red mark: "!" for one, the count for more.
	local giftIds, giftCut = Assets.dailygift.sheets, require(script.Parent.GiftCalendarLayout).pieces
	local giftGroup = Instance.new("Frame")
	giftGroup.Name, giftGroup.BackgroundTransparency, giftGroup.ZIndex = "DailyGift", 1, 4
	giftGroup.Position, giftGroup.Size, giftGroup.Parent = UDim2.fromOffset(759, 922), UDim2.fromOffset(420, 116), sheet -- (centred on the map, Alan 2026-12-18: 969 is its middle)
	giftGroup.Visible = api.gift ~= nil -- (shown once MenuController opens the gift page with it)
	local function giftPiece(name, parent, x, y, w, h)
		local p, label = giftCut[name], Instance.new("ImageLabel")
		label.Name, label.BackgroundTransparency, label.Image = name, 1, giftIds[p.sheet] or ""
		label.ImageRectOffset, label.ImageRectSize = Vector2.new(p.rx, p.ry), Vector2.new(p.pw, p.ph)
		label.Position, label.Size, label.Parent = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), parent
		return label
	end
	local giftGlow = Instance.new("Frame")
	giftGlow.Name, giftGlow.BackgroundTransparency, giftGlow.AnchorPoint, giftGlow.Visible = "Glow", 1, Vector2.new(0.5, 0.5), false
	giftGlow.Position, giftGlow.Size, giftGlow.Parent = UDim2.fromOffset(62, 60), UDim2.fromOffset(150, 150), giftGroup
	for i, f in { 1, 0.84, 0.7 } do
		local ring = Instance.new("Frame")
		ring.AnchorPoint, ring.Position, ring.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(f, f)
		ring.BackgroundColor3, ring.BackgroundTransparency, ring.BorderSizePixel = Color3.fromRGB(255, 222, 96), ({ 0.62, 0.35, 0.08 })[i], 0
		Instance.new("UICorner", ring).CornerRadius = UDim.new(0.5, 0)
		ring.Parent = giftGlow
	end
	giftPiece("torn6", giftGroup, 112, 38, 305, 76).ZIndex = 2 -- (its top just under the lighthouse's label, which ends at 960)
	local giftWords = PaperUI.ink(giftGroup, "Label", "Daily gift", 127, 42, 265, 68, 58, Enum.TextXAlignment.Center) -- (as tall as the stops' words)
	giftWords.ZIndex = 3
	local giftChest = Instance.new("Frame")
	giftChest.Name, giftChest.BackgroundTransparency, giftChest.ZIndex = "Chest", 1, 4
	giftChest.Position, giftChest.Size, giftChest.Parent = UDim2.fromOffset(0, 4), UDim2.fromOffset(123, 110), giftGroup
	giftPiece("chest", giftChest, 0, 0, 123, 110)
	giftPiece("star", giftChest, 50, 28, 48, 45).ZIndex = 2
	local giftChestM, gift = PaperUI.mover(giftChest), PaperUI.mover(giftGroup)
	local giftTap = Instance.new("TextButton")
	giftTap.Name, giftTap.Text, giftTap.BackgroundTransparency, giftTap.ZIndex = "Tap", "", 1, 5
	giftTap.Size, giftTap.Parent = UDim2.fromOffset(420, 116), giftGroup
	PaperUI.pressable(gift, giftTap)
	for _, target in { giftTap, PaperUI.tapArea(giftTap) } do
		target.Activated:Connect(function() if api.gift then api.gift() end end)
	end
	local giftFlag = PaperUI.bang(giftGroup, 40, 64)
	giftFlag.ZIndex, giftFlag.Position = 6, UDim2.fromOffset(406, 78)
	local me = game:GetService("Players").LocalPlayer
	local function giftCount()
		local n = me:GetAttribute("GiftWaiting") or 0
		gift.ready, giftGlow.Visible = n > 0, n > 0
		giftFlag.Visible, giftFlag.Bang.Text = n > 0, n > 9 and "9+" or n > 1 and tostring(n) or "!"
	end
	me:GetAttributeChangedSignal("GiftWaiting"):Connect(giftCount)
	giftCount()
	-- Every frame while the map shows (the loop below): the hop and shake, and the chest's swell over its glow.
	local function giftMoves(now)
		PaperUI.sway(gift, now, 0.6)
		giftChestM.scale.Scale = gift.ready and 1 + 0.08 * math.sin(now * 5.5) or 1
	end
	local close = piece("close", nil, "ImageButton")
	close.Activated:Connect(function() api.back() end)
	PaperUI.tapArea(close).Activated:Connect(function() api.back() end) -- 37 x 34 points on a phone: a 46-point tap

	-- The trail walked so far: the teal ribbon lies along the whole trail in short pieces; the ones behind the plane
	-- show, so the ribbon's end is always under the plane.
	local trail = {}
	for name, p in Layout.pieces do
		if p.s then
			local image = piece(name)
			-- ponytail: the pieces' see-through pixels are black on the sheet, so smooth scaling drew a dark line at every
			-- join; sharp scaling doesn't mix them in. Bleed the ribbon's colour outward in path_map.py at the next rebuild.
			image.ResampleMode = Enum.ResamplerMode.Pixelated
			table.insert(trail, { s = p.s, image = image })
		end
	end
	-- Words as the concept writes them: plain dark crayon, a little heavy, no cream edge or shadow (the rest of the game's
	-- lettering, PaperUI.crayon, has both; in Play 2026-11-28 that read blurry beside the concept).
	local function ink(name, text, x, y, w, h, size, align, parent)
		return PaperUI.ink(parent or sheet, name, text, x, y, w, h, size, align)
	end
	-- Words as wide as the concept's lettering: the size at which Kalam fills `across` sheet pixels (the lines of one
	-- label share the smaller size). The concept's words fit their labels, so words this wide do too (the layout's fifth
	-- number, a biggest size guessed from a stand-in font, made them a quarter too small in Play and is not used).
	local function sizeWords(labels, across)
		task.spawn(function()
			local size = math.huge
			for i, label in labels do
				local params = Instance.new("GetTextBoundsParams")
				params.Text, params.Font, params.Size, params.Width = label.Text, label.FontFace, 100, 100000
				local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
				if ok and bounds.X > 0 then size = math.min(size, 100 * across[i] / bounds.X) end
			end
			if size < math.huge then for _, label in labels do label.TextSize = math.floor(size) end end
		end)
	end

	-- The stops: the concept's icon and label, the prize written on the label, a star and a tick to show. Each stop's
	-- pieces sit in one group, so they pop, hop and squash together.
	local stops, chest = {}, nil
	-- The chest's choice ("Pick one!") plays over the dimmed map. A ready chest that is tapped leaves its X with a hop
	-- and drops out of the bottom of the screen; it comes back up big there (PickOne), and is back on its X when that
	-- screen goes, chosen or not.
	local say
	pick = PickOne.new(playerGui, { take = api.take, openChest = api.openChest, refused = function(why) say(why) end })
	local away = false
	-- A tap that can't do anything says why (Alan's list 2026-12-12, "greyed buttons say why"): for two and a half
	-- seconds the "Next stop" line gives the reason, then goes back (say; the line is made further down).
	local function pressChest()
		if away then return end
		if not chest.ready then chest.shakeAt = os.clock(); say("Reach the last stop to open it."); return end
		away = true
		local up = TweenService:Create(chest.gui, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Position = chest.rest - UDim2.fromOffset(0, 50) })
		up:Play()
		up.Completed:Wait()
		local down = TweenService:Create(chest.gui, TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Position = UDim2.fromOffset(chest.rest.X.Offset - 90, PaperUI.H + 260), Rotation = -22 })
		down:Play()
		down.Completed:Wait()
		pick.open(function()
			chest.gui.Position, chest.gui.Rotation, chest.hop, chest.turn = chest.rest, 0, 0, 0
			away = false
			pop(chest)
		end)
	end
	for box = 1, Rules.BOX_COUNT do
		local name = string.format("stop%02d", box)
		local p = Layout.pieces[name]
		local from = Vector2.new(p.x, p.y)
		local group = Instance.new("Frame")
		group.Name, group.BackgroundTransparency, group.ZIndex = name .. "Group", 1, 3
		group.Position, group.Size, group.Parent = UDim2.fromOffset(p.x, p.y), UDim2.fromOffset(p.w, p.h), sheet
		local stop = mover(group)
		local button = piece(name, group, "ImageButton", from)
		button.ZIndex = 1
		pressable(stop, button)
		-- The words sit in the middle of their label with even room round them (Alan 2026-11-28: they poked out of the
		-- landmarks' labels); the layout gives each line's centre and width.
		-- A line at least three letters' height wide: the concept's "1 h" and "2 h" are now "32 min" and "64 min"
		-- (minutes only, Alan 2026-12-01), and sized to "1 h" they were tiny (Edit 2026-12-02). Every other line is wider.
		local lines, across = {}, {}
		for i, line in TreasureMap.words(box) do
			local cx, cy, inkH, inkW = table.unpack(Layout.words[name][i])
			lines[i] = ink(name .. "Words" .. i, line, cx - 170 - from.X, cy - inkH / 2 - 6 - from.Y, 340, inkH + 12, inkH,
				Enum.TextXAlignment.Center, group)
			lines[i].ZIndex, across[i] = 2, math.max(inkW, (box == Rules.BOX_COUNT and 2.4 or 3) * inkH) * WORD_WIDTH -- (the chest's label is the narrow one)
		end
		sizeWords(lines, across)
		local cross = at(Layout.path.stops[box + 1]) - from -- where the path crosses this stop
		local marks = MARKS[box] or { STAR, TICK }
		for i, key in { "star", "tick" } do
			local mark = piece(key, group)
			mark.Name, mark.ZIndex, mark.Visible = name .. (i == 1 and "Star" or "Tick"), 2 + i, false
			mark.Position = UDim2.fromOffset(cross.X + marks[i].X - mark.Size.X.Offset / 2, cross.Y + marks[i].Y - mark.Size.Y.Offset / 2)
			stop[key] = mover(mark)
		end
		button.Activated:Connect(function()
			if box == Rules.BOX_COUNT then return pressChest() end
			if not stop.ready then -- not reached yet, or taken already: a shake of the head and the reason
				stop.shakeAt = os.clock()
				say(stop.taken and "Already collected." or "Keep playing to reach this one.")
			end
			if not stop.taken then api.take(box) end -- (not reached: the server says "Keep playing to reach this one.")
		end)
		stops[box] = stop
	end
	-- The chest on the X stands on its own: it hops when it's ready to open.
	local chestButton = piece("chest", nil, "ImageButton")
	chest = mover(chestButton)
	pressable(chest, chestButton)
	chestButton.Activated:Connect(pressChest)
	local plane = piece("plane")
	plane.AnchorPoint, plane.ZIndex = Vector2.new(0.5, 0.5), 2 -- over the ribbon, behind the stops' pictures
	-- "Next stop in 4:12" is 412 sheet pixels wide in the concept, ending at x 1626.
	local nextStop = ink("NextStop", "Next stop in 4:12", 1060, 104, 566, 56, 50, Enum.TextXAlignment.Right)
	PaperUI.fitWords(nextStop, 566) -- (the longer "Open the treasure" line gets smaller to fit)
	sizeWords({ nextStop }, { 412 })
	local said, saidUntil = nil, 0
	say = function(text)
		said, saidUntil, nextStop.Text = text, os.clock() + 2.5, text
		task.delay(2.55, function() if os.clock() >= saidUntil and cover.Visible then self.update(game.Players.LocalPlayer) end end)
	end
	-- Collect all (Alan 2026-11-28): every prize waiting, stamped one after another. The Missions' green Claim strip; it
	-- shows only while something waits. The chest is not one of them (it asks for a choice). One word to the server,
	-- which takes every stop reached: a take sent per stop ran into its click budget and some were dropped.
	local collecting = false
	local collect = PaperUI.button(sheet, "CollectAll", Assets.hangar.buttonGreen, "Collect all", 1400, 938, 350, 96, -1, function()
		if collecting then return end
		collecting = true
		api.takeAll()
		task.wait(1.5)
		collecting = false
	end, 50)
	collect.ZIndex, collect.Visible = 4, false
	-- The engine drops pictures nothing draws (first/LoadingFirst), so a hidden button's words showed before its strip:
	-- the strip stays drawn, all but see-through, where the button will be.
	PaperUI.image(sheet, "CollectKeep", Assets.hangar.buttonGreen, 1400, 938, 350, 96).ImageTransparency = require(game.ReplicatedFirst.FlyFightPaper.Unseen)

	-- `shown`: how far along the trail the map draws; it runs after `goal`, where today's play has got. It starts where
	-- the plane waits before the first stop (not on the Start flag).
	local shown, goal, speed, holdUntil, earned = math.min(70, (path.stops[2] - path.stops[1]) / 3), 0, 0, 0, 0
	local function draw()
		local spot, heading = at(shown)
		for _, part in trail do part.image.Visible = part.s <= shown end
		plane.Position, plane.Rotation = UDim2.fromOffset(spot.X, spot.Y), heading - Layout.plane_heading
		local waiting = false
		for box, stop in stops do
			if not stop.starred and box <= earned and shown >= Layout.path.stops[box + 1] then -- the plane has got here
				stop.starred = true
				pop(stop.star)
				stop.tick.gui.Visible = stop.taken == true
				if not stop.taken and cover.Visible then Audio.play("ding") end
			end
			stop.ready = stop.starred == true and not stop.taken and box < Rules.BOX_COUNT
			waiting = waiting or stop.ready
		end
		local last = stops[Rules.BOX_COUNT]
		chest.ready = last.starred == true and not last.taken
		if chest.ready then pick.warm() end
		collect.Visible = waiting
	end
	-- Taking a prize: the tick comes down like a rubber stamp, the stop jolts, gold bits fly and the prize's words rise.
	local function stamp(box, stop)
		local tick = stop.tick
		tick.gui.Visible, tick.gui.ImageTransparency, tick.scale.Scale = true, 1, 2.6
		local slam = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		TweenService:Create(tick.gui, slam, { ImageTransparency = 0 }):Play()
		local down = TweenService:Create(tick.scale, slam, { Scale = 1 })
		down.Completed:Once(function()
			Audio.play("purchase")
			stop.shakeAt, stop.scale.Scale = os.clock(), 0.86
			TweenService:Create(stop.scale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
			local size = stop.gui.Size
			local x, y = stop.rest.X.Offset - size.X.Offset / 2 + tick.rest.X.Offset, stop.rest.Y.Offset - size.Y.Offset / 2 + tick.rest.Y.Offset
			for i = 1, 6 do
				local bit, angle = piece("star"), i / 6 * 2 * math.pi + 0.5
				bit.AnchorPoint, bit.ZIndex, bit.Size, bit.Position = Vector2.new(0.5, 0.5), 6, UDim2.fromOffset(26, 26), UDim2.fromOffset(x, y)
				TweenService:Create(bit, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Position = UDim2.fromOffset(x + math.cos(angle) * 95, y + math.sin(angle) * 95), Rotation = 180, ImageTransparency = 1,
				}):Play()
				task.delay(0.55, bit.Destroy, bit)
			end
			local lines = TreasureMap.words(box)
			-- (a short rise: the row above is only about 60 sheet pixels away, and Collect all sends up a row of these)
			local got = ink("Got", (Rules.prize(box).paper and "+" or "") .. lines[#lines], stop.rest.X.Offset - 200,
				stop.rest.Y.Offset - size.Y.Offset / 2 - 32, 400, 60, 44, Enum.TextXAlignment.Center)
			got.ZIndex = 6
			local fade = TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			TweenService:Create(got, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = got.Position - UDim2.fromOffset(0, 26) }):Play()
			TweenService:Create(got, fade, { TextTransparency = 1 }):Play()
			TweenService:Create(got:FindFirstChildOfClass("UIStroke"), fade, { Transparency = 1 }):Play()
			task.delay(0.85, got.Destroy, got)
		end)
		down:Play()
	end

	local stampAt = 0 -- several taken at once (Collect all) are stamped one after another
	function self.update(player)
		local seconds = (player:GetAttribute("PlaytimeSeconds") or 0) + (player:GetAttribute("PlaytimePending") or 0)
		local chart = { day = 0, seconds = math.min(seconds, Rules.CAP), taken = player:GetAttribute("PlaytimeTaken") or 0 }
		earned = Rules.earned(chart.seconds)
		for box, stop in stops do
			if box > earned and stop.starred then stop.starred = false; stop.star.gui.Visible = false end -- a new day's map
			local taken = Rules.isTaken(chart, box)
			if taken ~= stop.taken then
				stop.taken = taken
				if taken and stop.starred and cover.Visible then
					stampAt = math.max(stampAt, os.clock())
					task.delay(stampAt - os.clock(), stamp, box, stop)
					stampAt += 0.12
				else
					stop.tick.gui.Visible, stop.tick.gui.ImageTransparency, stop.tick.scale.Scale = taken and stop.starred == true, 0, 1
				end
			end
		end
		-- the plane on its way to the next stop, the teal ribbon behind it
		local f = (chart.seconds % BOX_SECONDS) / BOX_SECONDS
		local s0, s1 = Layout.path.stops[math.min(earned, Rules.BOX_COUNT) + 1], Layout.path.stops[math.min(earned + 1, Rules.BOX_COUNT) + 1]
		local room = math.min(70, (s1 - s0) / 3)
		goal = earned >= Rules.BOX_COUNT and s1 or (s0 + room + (s1 - s0 - 2 * room) * f)
		if goal < shown then shown = goal end -- (a new day: straight back to Start)
		speed = math.abs(goal - shown) / math.clamp(math.abs(goal - shown) / 900, 0.5, 1.8) -- catch up in 0.5 to 1.8 s
		plane.Visible = earned < Rules.BOX_COUNT
		draw()
		local box, toGo = Rules.nextBox(chart)
		nextStop.Text = os.clock() < saidUntil and said or box and ("Next stop in " .. clock(toGo)) or "Open the treasure to start a new map."
	end
	function self.open() end
	-- While the map shows: the stops pop on one after another, Start to the chest, then the trail catches up.
	local order = table.clone(stops)
	table.insert(order, chest)
	-- The pop-in waits for the map's own pictures, a second at most (the engine has dropped them since the loading screen:
	-- in Play 2026-11-28 the words stood on a bare board for a few frames. PreloadAsync here took 3 s: don't).
	-- (one always-drawn piece from each of the two piece sheets, then the four tiles; a piece at scale 0 never loads)
	local pictures = { close, sheet:FindFirstChild("start") }
	for _, item in sheet:GetChildren() do if item.Name:match("^Sheet%d") then table.insert(pictures, item) end end
	local running
	cover:GetPropertyChangedSignal("Visible"):Connect(function()
		if running then running:Disconnect(); running = nil end
		if not cover.Visible then pick.shut(); return end
		for _, m in order do m.scale.Scale = 0 end
		holdUntil, nextStop.Visible = math.huge, false
		task.spawn(function()
			local since, drawn = os.clock(), false
			while not drawn and os.clock() - since < 1 do
				drawn = true
				for _, item in pictures do drawn = drawn and item.IsLoaded end
				if not drawn then task.wait() end
			end
			nextStop.Visible = true
			if not cover.Visible then return end
			for i, m in order do
				task.delay(0.035 * i, function() TweenService:Create(m.scale, POP, { Scale = 1 }):Play() end)
			end
			holdUntil = os.clock() + 0.035 * #order + 0.25
		end)
		running = RunService.RenderStepped:Connect(function(dt)
			local now = os.clock()
			if shown ~= goal and now >= holdUntil then
				shown = math.min(goal, shown + speed * dt)
				draw()
			end
			for box, stop in stops do sway(stop, now, box * 0.13) end
			if not away then sway(chest, now, 0) end
			giftMoves(now)
		end)
	end)
	-- Counted time arrives every second while the player is playing: keep the map moving while it shows.
	local player = game:GetService("Players").LocalPlayer
	for _, name in { "PlaytimeSeconds", "PlaytimePending", "PlaytimeTaken" } do
		player:GetAttributeChangedSignal(name):Connect(function() if cover.Visible then self.update(player) end end)
	end
	return self
end

return TreasureMap
