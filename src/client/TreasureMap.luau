-- The Treasure Map (the playtime chart; docs/plan/PLAYTIME-REWARDS-PLAN.md, "The look"). Built from Alan's approved
-- concept (.planning/playtime/map-c.png) by his rule (docs/decisions/2026-11-25-concept-to-screen.md): the concept's
-- pieces, drawn again clean by Codex on cut-out sheets, each put where the concept draws it (TreasureMapLayout, made by
-- .planning/playtime/pack_map.py).
-- Playing walks the trail: the teal ribbon and the paper plane show how far today's play has got, a gold star marks a stop
-- reached, a tick a stop taken. Tap a starred stop to take its prize; the chest on the X takes the chest's choice.
-- The counting and the prizes are the server's (RoundRuntime, HangarService, shared/PlaytimeRules); this only draws them.
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Rules = require(Root.Shared.PlaytimeRules)
local Economy = require(Root.Generated.Economy).playtime
local PaperUI = require(script.Parent.PaperUI)
local Layout = require(script.Parent.TreasureMapLayout)
local TreasureMap = {}

local BOX_SECONDS = Economy.box_seconds
-- ponytail: the layout's word widths (.planning/playtime/words.json) are about 8% narrower than the concept's lettering
-- (both measured on a Play capture, 2026-11-28). Correct words.json at the next rebuild of the layout and drop this.
local WORD_WIDTH = 1.08
local LANDMARK = { [4] = true, [8] = true, [12] = true, [16] = true } -- the half-hour stops say their time too
-- Star (reached) and tick (taken) beside each stop's icon, from the concept's row 3: offsets from where the path
-- crosses the stop. The landmarks carry them beside their pictures.
local STAR, TICK = Vector2.new(-38, 27), Vector2.new(45, 10)
local MARKS = { [4] = { Vector2.new(52, 25), Vector2.new(96, 2) }, [8] = { Vector2.new(-125, 42), Vector2.new(125, 42) },
	[12] = { Vector2.new(-100, 32), Vector2.new(100, 28) }, [16] = { Vector2.new(-72, 50), Vector2.new(72, 50) } }

local function clock(seconds)
	seconds = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end
local function length(seconds) -- 1800 -> "30 min", 3600 -> "1 h", 5400 -> "1 h 30"
	local h, m = seconds // 3600, (seconds % 3600) // 60
	return h == 0 and (m .. " min") or m == 0 and (h .. " h") or (h .. " h " .. m)
end
function TreasureMap.words(box) -- the lines written on a stop's label, as the concept writes them
	local prize, lines = Rules.prize(box), {}
	if LANDMARK[box] then table.insert(lines, length(box * BOX_SECONDS)) end
	if prize.paper then table.insert(lines, PaperUI.commas(prize.paper) .. " Paper") end
	if prize.paper_seconds then table.insert(lines, (prize.paper_seconds // 60) .. " min 2x Paper") end
	if prize.xp_seconds then table.insert(lines, (prize.xp_seconds // 60) .. " min 2x XP") end
	return lines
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
	local cover, sheet = PaperUI.screen(playerGui, "TreasureMap", Assets.mainmenu.bg)
	local ids = Assets.playtime.map
	local self = { frame = cover }

	-- One piece of the concept, from its upload sheet, at its concept spot.
	local function piece(name, parent, class)
		local p = Layout.pieces[name]
		local label = Instance.new(class or "ImageLabel")
		label.Name, label.BackgroundTransparency, label.Image = name, 1, ids.sheets[p.sheet] or ""
		label.ImageRectOffset, label.ImageRectSize = Vector2.new(p.rx, p.ry), Vector2.new(p.w, p.h)
		label.Position, label.Size, label.ZIndex = UDim2.fromOffset(p.x, p.y), UDim2.fromOffset(p.w, p.h), p.z
		label.Parent = parent or sheet
		return label
	end
	for i, t in Layout.tiles do
		local tile = Instance.new("ImageLabel")
		tile.Name, tile.BackgroundTransparency, tile.Image, tile.ZIndex = "Sheet" .. i, 1, ids.tiles[i] or "", 0
		tile.Position, tile.Size, tile.Parent = UDim2.fromOffset(t.x, t.y), UDim2.fromOffset(t.w, t.h), sheet
	end
	for _, name in { "title", "footer", "start" } do piece(name) end
	local close = piece("close", nil, "ImageButton")
	close.Activated:Connect(function() api.back() end)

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
	local function ink(name, text, x, y, w, h, size, align)
		local label = Instance.new("TextLabel")
		label.Name, label.Text, label.BackgroundTransparency, label.ZIndex = name, text, 1, 3
		label.Position, label.Size = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h)
		label.FontFace, label.TextSize, label.TextColor3, label.TextXAlignment = PaperUI.font, size, PaperUI.INK, align
		local heavy = Instance.new("UIStroke")
		heavy.Color, heavy.LineJoinMode, heavy.Thickness, heavy.Parent = PaperUI.INK, Enum.LineJoinMode.Round, size * 0.022, label
		label:GetPropertyChangedSignal("TextSize"):Connect(function() heavy.Thickness = label.TextSize * 0.022 end)
		label.Parent = sheet
		return label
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

	-- The stops: the concept's icon and label, the prize written on the label, a star and a tick to show.
	local stops = {}
	for box = 1, Rules.BOX_COUNT do
		local name = string.format("stop%02d", box)
		local button = piece(name, nil, "ImageButton")
		button.AutoButtonColor = false
		-- The words sit in the middle of their label with even room round them (Alan 2026-11-28: they poked out of the
		-- landmarks' labels); the layout gives each line's centre and width.
		local lines, across = {}, {}
		for i, line in TreasureMap.words(box) do
			local cx, cy, inkH, inkW = table.unpack(Layout.words[name][i])
			lines[i] = ink(name .. "Words" .. i, line, cx - 170, cy - inkH / 2 - 6, 340, inkH + 12, inkH, Enum.TextXAlignment.Center)
			across[i] = inkW * WORD_WIDTH
		end
		sizeWords(lines, across)
		local cross = at(Layout.path.stops[box + 1]) -- where the path crosses this stop
		local marks = MARKS[box] or { STAR, TICK }
		local star = piece("star")
		local tick = piece("tick")
		star.Position = UDim2.fromOffset(cross.X + marks[1].X - star.Size.X.Offset / 2, cross.Y + marks[1].Y - star.Size.Y.Offset / 2)
		tick.Position = UDim2.fromOffset(cross.X + marks[2].X - tick.Size.X.Offset / 2, cross.Y + marks[2].Y - tick.Size.Y.Offset / 2)
		star.Name, tick.Name = name .. "Star", name .. "Tick"
		button.Activated:Connect(function() if box < Rules.BOX_COUNT then api.take(box) else api.chest() end end)
		stops[box] = { button = button, star = star, tick = tick }
	end
	-- The chest on the X stands on its own: it bounces when it's ready to open.
	local chest = piece("chest", nil, "ImageButton")
	chest.AutoButtonColor = false
	chest.Activated:Connect(function() api.chest() end)
	local chestRest = chest.Position
	local bounce
	local plane = piece("plane")
	plane.AnchorPoint = Vector2.new(0.5, 0.5)
	-- "Next stop in 4:12" is 412 sheet pixels wide in the concept, ending at x 1626.
	local nextStop = ink("NextStop", "Next stop in 4:12", 1060, 104, 566, 56, 50, Enum.TextXAlignment.Right)
	PaperUI.fitWords(nextStop, 566) -- (the longer "Come back tomorrow" line gets smaller to fit)
	sizeWords({ nextStop }, { 412 })

	function self.update(player)
		local seconds = (player:GetAttribute("PlaytimeSeconds") or 0) + (player:GetAttribute("PlaytimePending") or 0)
		local chart = { day = 0, seconds = math.min(seconds, Rules.CAP), taken = player:GetAttribute("PlaytimeTaken") or 0 }
		local earned = Rules.earned(chart.seconds)
		for box, stop in stops do
			stop.star.Visible = box <= earned
			stop.tick.Visible = Rules.isTaken(chart, box)
		end
		-- the plane on its way to the next stop (never sitting on a stop's picture), the teal ribbon behind it
		local f = (chart.seconds % BOX_SECONDS) / BOX_SECONDS
		local s0, s1 = Layout.path.stops[math.min(earned, Rules.BOX_COUNT) + 1], Layout.path.stops[math.min(earned + 1, Rules.BOX_COUNT) + 1]
		local room = math.min(70, (s1 - s0) / 3)
		local along = earned >= Rules.BOX_COUNT and s1 or (s0 + room + (s1 - s0 - 2 * room) * f)
		local spot, heading = at(along)
		for _, part in trail do part.image.Visible = part.s <= along end
		plane.Visible = earned < Rules.BOX_COUNT
		plane.Position = UDim2.fromOffset(spot.X, spot.Y)
		plane.Rotation = heading - Layout.plane_heading
		local box, toGo = Rules.nextBox(chart)
		nextStop.Text = box and ("Next stop in " .. clock(toGo)) or "Come back tomorrow for a new map."
		local ready = earned >= Rules.BOX_COUNT and not Rules.isTaken(chart, Rules.BOX_COUNT)
		if ready and not bounce then
			bounce = TweenService:Create(chest, TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{ Position = chestRest - UDim2.fromOffset(0, 14) })
			bounce:Play()
		elseif not ready and bounce then
			bounce:Cancel(); bounce = nil; chest.Position = chestRest
		end
	end
	function self.open() end
	-- Counted time arrives every second while the player is playing: keep the map moving while it shows.
	local player = game:GetService("Players").LocalPlayer
	for _, name in { "PlaytimeSeconds", "PlaytimePending", "PlaytimeTaken" } do
		player:GetAttributeChangedSignal(name):Connect(function() if cover.Visible then self.update(player) end end)
	end
	return self
end

return TreasureMap
