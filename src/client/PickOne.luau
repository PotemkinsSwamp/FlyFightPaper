-- "Pick one!": the treasure chest's opening and the choice inside it (docs/plan/PLAYTIME-REWARDS-PLAN.md, "The look").
-- Built from Alan's approved concept (.planning/playtime/chest-open.png) the way the Treasure Map is: the concept's
-- pieces drawn again clean by Codex, each put where the concept draws it (PickOneLayout, made by
-- .planning/playtime/pack_pick.py). His changes (2026-11-28): a wide open wooden chest nearly as wide as the screen,
-- coin mounds at its ends and a dip in the middle, about its bottom quarter off the screen, the three prizes sitting in
-- it (the notes on the mounds, their feet behind the chest's front coins; the wheel in the dip); a side prize is
-- tapped, then taken with a Take strip.
-- How it plays: the map dims; the chest comes up big from under the screen, rattles, and its lid bursts open on piles
-- of coins, coins flying; the notebook paper and the light come in behind and the three choices pop out of the chest:
-- 3,000 Paper, the wheel, the boost pair. Spin! drops the side prizes back in and turns the wheel for about four
-- seconds, the pencil ticking, onto the slice the server rolled. The wheel's slices are as wide as their chances
-- (.planning/playtime/wheel_face.py draws it from config/economy.json); the "?" lists the exact numbers.
-- The prizes and the roll are the server's (HangarService takePlaytime, shared/PlaytimeRules); this only shows them.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Assets = require(Root.Shared.UIAssets)
local Rules = require(Root.Shared.PlaytimeRules)
local Looks = require(Root.Shared.LooksRules)
local Economy = require(Root.Generated.Economy).playtime
local PaperUI = require(script.Parent.PaperUI)
local Audio = require(script.Parent.Audio)
local Layout = require(script.Parent.PickOneLayout)
local MapLayout = require(script.Parent.TreasureMapLayout)
local PickOne = {}

local ART = Assets.playtime.pick
local POP = TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local QUICK = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local SPIN_SECONDS, SPIN_TURNS = 4.2, 6
local UNDER = 760 -- how far below its resting place the chest waits, out of sight
local WIDER, TALLER = 1.07, 1.03
local KEPT = require(game.ReplicatedFirst.FlyFightPaper.Unseen) -- a picture nothing draws is dropped by the engine: "hidden" ones stay drawn, all but see-through
local LIGHT = 0.4 -- the rays lie on the open lid, behind the prizes: this see-through

function PickOne.length(seconds) -- in minutes only, never hours (Alan 2026-12-01): 1800 -> "30 min", 3840 -> "64 min"
	return (seconds // 60) .. " min"
end
local length = PickOne.length
-- A prize's name as the wheel writes it, in lines (a config prize: paper, a boost pair, or a chest).
local function lines(prize)
	if prize.chest then return { (Looks.chest(prize.chest).name:gsub(" Treasure Chest$", "")), "chest" } end
	if prize.paper_seconds or prize.xp_seconds then
		local out = {}
		if prize.paper_seconds then table.insert(out, length(prize.paper_seconds) .. " 2x Paper") end
		if prize.xp_seconds then table.insert(out, (#out > 0 and "+ " or "") .. length(prize.xp_seconds) .. " 2x XP") end
		return out
	end
	return { PaperUI.commas(prize.paper), "Paper" }
end
-- What the server says was won (a boost a pass already covers comes as Paper).
local function won(result)
	local parts = {}
	if result.paper then table.insert(parts, PaperUI.commas(result.paper) .. " Paper") end
	if result.paperSeconds then table.insert(parts, length(result.paperSeconds) .. " 2x Paper") end
	if result.xpSeconds then table.insert(parts, length(result.xpSeconds) .. " 2x XP") end
	if result.chest then table.insert(parts, Looks.chest(result.chest).name) end
	return table.concat(parts, " + ")
end

-- api = { take(choice): "paper", "boosts" or "spin"; openChest(id): open a chest that was won, now }
function PickOne.new(playerGui, api)
	local player = Players.LocalPlayer
	local cover, sheet = PaperUI.screen(playerGui, "PickOne", {})
	cover.Active = true -- (a tap beside its papers stops here)
	cover.Parent.DisplayOrder, cover.BackgroundTransparency = 12, 1 -- over the map (10), under a won chest's opening (28)
	local dim = Instance.new("TextButton") -- dims the map and keeps taps off it
	dim.Name, dim.Text, dim.AutoButtonColor, dim.BorderSizePixel = "Dim", "", false, 0
	dim.BackgroundColor3, dim.BackgroundTransparency = Color3.fromRGB(20, 14, 8), 1
	dim.Size, dim.ZIndex, dim.Parent = UDim2.fromScale(1, 1), 0, cover
	local self = {}

	-- A piece that moves: held by its middle, with a scale of its own.
	local function held(gui)
		local scale = Instance.new("UIScale")
		scale.Parent = gui
		return { gui = gui, scale = scale, rest = gui.Position }
	end
	local function picture(name, p, class, parent)
		local gui = Instance.new(class or "ImageLabel")
		gui.Name, gui.BackgroundTransparency, gui.Image = name, 1, ART.sheets[p.sheet]
		gui.ImageRectOffset, gui.ImageRectSize = Vector2.new(p.rx, p.ry), Vector2.new(p.rw, p.rh)
		gui.AnchorPoint, gui.Size, gui.ZIndex = Vector2.new(0.5, 0.5), UDim2.fromOffset(p.w, p.h), p.z
		if gui:IsA("ImageButton") then gui.AutoButtonColor = false end
		gui.Parent = parent or sheet
		return gui
	end
	-- One piece of the concept at its concept spot (`from`: the corner of the group it sits in).
	local function piece(name, class, parent, from)
		local p = Layout.pieces[name]
		local gui = picture(name, p, class, parent)
		gui.Position = UDim2.fromOffset(p.x + p.w / 2 - (from and from.X or 0), p.y + p.h / 2 - (from and from.Y or 0))
		return held(gui)
	end

	-- The notebook paper (2 x 2 tiles) and the light out of the chest.
	local tiles = {}
	for i, t in Layout.tiles do
		local tile = Instance.new("ImageLabel")
		tile.Name, tile.BackgroundTransparency, tile.Image, tile.ZIndex = "Paper" .. i, 1, ART.tiles[i], 1
		-- (a little wider than drawn, about its middle: it covers the map's blue sheet, which is wider than the concept's
		-- notebook paper and showed as a blue fringe down both sides in Play;
		-- and a little taller from its top, so its torn bottom edge is under the screen's)
		local top = Layout.tiles[1].y
		tile.Position = UDim2.fromOffset(PaperUI.W / 2 + (t.x - PaperUI.W / 2) * WIDER, top + (t.y - top) * TALLER)
		tile.Size, tile.Parent = UDim2.fromOffset(t.w * WIDER + 1, t.h * TALLER + 1), sheet
		tiles[i] = tile
	end
	local rays = Instance.new("ImageLabel")
	rays.Name, rays.BackgroundTransparency, rays.Image, rays.ZIndex = "Rays", 1, ART.rays, 3
	rays.Position, rays.Size, rays.Parent = UDim2.fromOffset(Layout.rays.x, Layout.rays.y), UDim2.fromOffset(Layout.rays.w, Layout.rays.w), sheet

	-- The chest: three poses standing on one spot (the middle of its box's bottom edge, below the screen's).
	-- A pose wider than one picture can hold comes as halves side by side (`tiles`).
	local C = Layout.chest
	local chest = Instance.new("Frame")
	chest.Name, chest.BackgroundTransparency, chest.Size, chest.ZIndex = "Chest", 1, UDim2.fromOffset(0, 0), 2
	chest.Position, chest.Parent = UDim2.fromOffset(C.x, C.foot), sheet
	local chestM = held(chest)
	local poses = {}
	for _, name in { "closed", "half", "open" } do
		local c = C[name]
		poses[name] = {}
		for i, t in c.tiles or { { x = 0, w = c.w } } do
			local pose = Instance.new("ImageLabel")
			pose.Name, pose.BackgroundTransparency, pose.Image = name .. i, 1, ART.chest[name][i]
			pose.Position, pose.Size, pose.Parent = UDim2.fromOffset(t.x - c.ax, -c.h), UDim2.fromOffset(t.w, c.h), chest
			poses[name][i] = pose
		end
	end
	local function pose(shown)
		for name, guis in poses do
			for _, gui in guis do gui.ImageTransparency = name == shown and 0 or KEPT end
		end
	end
	-- The open chest's own coins again, in front of the notes' feet: the notes sit in the mounds.
	local frontCoins = { piece("coins-left").gui, piece("coins-right").gui }

	-- The wheel: the plate's face turns; the pencil and the gold pin stay.
	local W = Layout.wheel
	local wheel = Instance.new("Frame")
	wheel.Name, wheel.BackgroundTransparency, wheel.AnchorPoint, wheel.ZIndex = "Wheel", 1, Vector2.new(0.5, 0.5), 5
	wheel.Position, wheel.Size, wheel.Parent = UDim2.fromOffset(W.x + W.w / 2, W.y + W.w / 2), UDim2.fromOffset(W.w, W.w), sheet
	local wheelM = held(wheel)
	local face = Instance.new("ImageLabel")
	face.Name, face.BackgroundTransparency, face.Image = "Face", 1, ART.wheel
	face.AnchorPoint, face.Position, face.Size, face.Parent = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 1), wheel
	local slices, prizes = W.slices.slices, Rules.wheel()
	if #prizes ~= #slices then warn("PickOne: the wheel's picture has", #slices, "slices, the config", #prizes) end
	for i, s in slices do
		local prize = prizes[i]
		if prize and prize.weight ~= W.slices.weights[i] then
			warn("PickOne: the wheel's picture is out of date (run .planning/playtime/wheel_face.py): slice", i)
		end
		if prize and s.words then -- (a slice too thin for words carries its picture only)
			local text = lines(prize.prize)
			local a, r = math.rad((s.from + s.to) / 2), s.words * W.w / 2
			local label = PaperUI.ink(face, "Words" .. i, table.concat(text, "\n"), W.w / 2 + r * math.sin(a) - 120,
				W.w / 2 - r * math.cos(a) - 45, 240, 90, #text[1] < 9 and 44 or 37)
			label.LineHeight = 0.8
		end
	end
	local corner = Vector2.new(W.x, W.y)
	local pencil = piece("pencil", nil, wheel, corner)
	-- Where the pencil's tip points on the plate, in degrees clockwise from the top: the concept draws the pencil a
	-- little right of the middle, and the slice under the TIP is the prize (Alan 2026-11-28: "if the tip of the pencil
	-- lands on something, that's the actual reward that's given").
	local tip = Layout.pieces.pencil
	local POINTER = math.deg(math.atan2(tip.x + tip.w / 2 - (W.x + W.w / 2), W.y + W.w / 2 - (tip.y + tip.h)))
	piece("pin", nil, wheel, corner)

	-- The two sure prizes: a note each, its prize written on it.
	local function note(name, choice, text, cx, cy, size, across)
		local m = piece(name, "ImageButton")
		local p = Layout.pieces[name]
		local label = PaperUI.ink(m.gui, "Words", text, cx - p.x - 200, cy - p.y - 70, 400, 140, size)
		label.LineHeight = 0.8
		PaperUI.fitWords(label, across) -- (as wide as the concept's lettering: Kalam is narrow for its size)
		m.choice = choice
		return m
	end
	local sure = Economy.chest
	local drop = Layout.noteDrop -- (the notes sit lower than the concept's, on the coin mounds)
	local paperNote = note("note-yellow", "paper", PaperUI.commas(sure.paper.paper) .. " Paper", 456, 612 + drop, 80, 276)
	local boostNote = note("note-cream", "boosts",
		length(sure.boosts.paper_seconds) .. " 2x Paper +\n" .. length(sure.boosts.xp_seconds) .. " 2x XP", 1478, 607 + drop, 76, 322)
	local title, spin = piece("title"), piece("spin", "ImageButton")
	title.gui.ZIndex = wheel.ZIndex - 1 -- behind the wheel, so the pencil draws over "Pick one!" as in the concept (Alan 2026-12-02)
	-- The map's own red X, where the concept puts it.
	local x = MapLayout.pieces.close
	local close = picture("Close", { sheet = 1, rx = x.rx, ry = x.ry, rw = x.w, rh = x.h, w = x.w, h = x.h, z = 6 }, "ImageButton")
	close.Image, close.Position = Assets.playtime.map.sheets[x.sheet], UDim2.fromOffset(1594 + x.w / 2, 79 + x.h / 2)
	local closeM = held(close)
	-- "?": the wheel's exact chances (the slices show them by size; Alan 2026-11-25). A small taped sticky note up and
	-- right of the wheel, near it but not on it: the same taped paper as the two prize notes, so it belongs here
	-- (Alan 2026-11-28: the cream disc on the coins was in a bad spot and too loud; a drawn grey ring after it did not
	-- match the painted pieces around it).
	local ask = Instance.new("ImageButton")
	ask.Name, ask.Image, ask.BackgroundTransparency, ask.AutoButtonColor = "Chances", Assets.ingame.stickyNote, 1, false
	ask.AnchorPoint, ask.Rotation, ask.ZIndex = Vector2.new(0.5, 0.5), 7, 6
	ask.Size, ask.Position, ask.Parent = UDim2.fromOffset(92, 96), UDim2.fromOffset(1340, 276), sheet
	local mark = PaperUI.ink(ask, "Mark", "?", 0, 0, 92, 96, 80)
	mark.Position, mark.Size = UDim2.fromScale(0, 0.08), UDim2.fromScale(1, 0.92) -- (under the tape)
	local askM = held(ask)
	-- Phones (Alan 2026-11-28: a bigger "?"): 32 points across there; 136 is 48.
	PaperUI.phone(ask, { Size = UDim2.fromOffset(136, 143) })
	PaperUI.phone(mark, { TextSize = 100 }) -- (the largest the engine draws)
	local chances = PaperUI.image(sheet, "ChanceList", Assets.shop.tabCream, 610, 242, 700, 595)
	chances.ZIndex, chances.Visible = 9, false
	PaperUI.ink(chances, "Title", "Spin chances", 0, 46, 700, 64, 62)
	for i, e in prizes do
		local y = 136 + (i - 1) * 64
		PaperUI.fitWords(PaperUI.ink(chances, "Name" .. i, table.concat(lines(e.prize), " "), 84, y, 400, 56, 46, Enum.TextXAlignment.Left), 400)
		PaperUI.ink(chances, "Chance" .. i, string.format("%g%%", e.percent), 496, y, 120, 56, 46, Enum.TextXAlignment.Right)
	end
	local shut = Instance.new("TextButton") -- a tap anywhere puts the list away
	shut.Name, shut.Text, shut.BackgroundTransparency, shut.Size = "ChancesShut", "", 1, UDim2.fromOffset(PaperUI.W, PaperUI.H)
	shut.ZIndex, shut.Visible, shut.Parent = 8, false, sheet
	local function showChances(on) chances.Visible, shut.Visible = on, on end
	shut.Activated:Connect(function() showChances(false) end)

	-- What was won, on a plain sheet (the Missions cards' paper, in the yellow of the sure-prize note; the chests' ruled
	-- prize paper put a second margin line and holes over the notebook's own).
	local prize = PaperUI.image(sheet, "Prize", Assets.mainmenu.cardWhite, 460, 318, 1000, 446)
	prize.ScaleType, prize.ImageColor3, prize.ZIndex = Enum.ScaleType.Stretch, Color3.fromRGB(255, 236, 150), 8
	local prizeM = held(prize)
	PaperUI.loud(PaperUI.words(prize, "Got", "You got", 110, 48, 850, 72, 64)).TextXAlignment = Enum.TextXAlignment.Center
	local prizeName = PaperUI.loud(PaperUI.words(prize, "PrizeName", "", 110, 122, 850, 140, 112))
	prizeName.TextXAlignment = Enum.TextXAlignment.Center
	PaperUI.fitWords(prizeName, 800)

	-- "shut": not showing; "opening": the chest's show; "pick": waiting for a choice; "busy": asked the server;
	-- "spinning"; "result": the prize paper is up; "leaving".
	local stage, onClosed, selected, serial, loop = "shut", nil, nil, 0, nil
	local coins = {}
	local function throwCoins(count)
		for _ = 1, count do
			local gui = picture("Coin", Layout.pieces["coin" .. math.random(1, 6)])
			local coin = { gui = gui, x = C.x + math.random(-620, 620), y = Layout.mouth - 40,
				vx = math.random(-560, 560), vy = -math.random(900, 1650), turn = math.random(-420, 420) }
			gui.Position = UDim2.fromOffset(coin.x, coin.y)
			table.insert(coins, coin)
		end
	end
	local popped = { paperNote, boostNote, wheelM, title, spin, closeM, askM, prizeM }
	local mouth = UDim2.fromOffset(C.x, Layout.mouth)
	local function fade(gui, to, seconds)
		TweenService:Create(gui, TweenInfo.new(seconds), { ImageTransparency = to }):Play()
	end
	local function pop(m) TweenService:Create(m.scale, POP, { Scale = 1 }):Play() end
	local function tuck(m) TweenService:Create(m.scale, QUICK, { Scale = 0 }):Play() end
	local take, done, openNow, later

	local function leave()
		if stage == "shut" or stage == "leaving" or stage == "busy" or stage == "spinning" then return end
		stage = "leaving"
		serial += 1
		selected, take.Visible = nil, false
		showChances(false)
		for _, m in popped do tuck(m) end
		TweenService:Create(chest, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = chestM.rest + UDim2.fromOffset(0, UNDER) }):Play()
		TweenService:Create(dim, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
		for _, tile in tiles do fade(tile, KEPT, 0.25) end
		fade(rays, KEPT, 0.25)
		for _, gui in frontCoins do gui.ImageTransparency = KEPT end
		task.wait(0.32)
		self.shut()
	end
	function self.busy() return stage ~= "shut" end -- (a boost's note waits for it: MenuController)
	-- Away at once (the map closed under it), and the map told.
	function self.shut()
		if stage == "shut" then return end
		stage = "shut"
		serial += 1
		cover.Visible = false
		Audio.quiet("pick", false)
		if loop then loop:Disconnect(); loop = nil end
		for _, coin in coins do coin.gui:Destroy() end
		table.clear(coins)
		local told = onClosed
		onClosed = nil
		if told then told() end
	end

	local function choose(m)
		if stage ~= "pick" then return end
		selected = m ~= selected and m or nil -- (a second tap puts it back)
		for _, n in { paperNote, boostNote } do
			TweenService:Create(n.scale, TweenInfo.new(0.15), { Scale = n == selected and 1.08 or 1 }):Play()
		end
		take.Visible = selected ~= nil
		if selected then
			local p = Layout.pieces[selected.gui.Name]
			take.Position = UDim2.fromOffset(p.x + p.w / 2, p.y + p.h + 62)
			Audio.play("service")
		end
	end
	-- Asks the server for the chest's prize and waits for its word: a new prize, the chest's. (Not the chest ticked off on
	-- the map: taking it starts a new map with nothing ticked, so that never came and Spin froze; Play 2026-12-02.)
	local function claim(choice)
		if stage ~= "pick" then return nil end
		stage = "busy"
		local before, said, asked = player:GetAttribute("PlaytimePrize"), player:GetAttribute("MenuAnswer"), os.clock()
		api.take(choice)
		while os.clock() - asked < 6 do
			local now = player:GetAttribute("PlaytimePrize")
			if now ~= before then -- (the server stamps every prize, so even the same prize twice is a change)
				local ok, result = pcall(HttpService.JSONDecode, HttpService, now)
				if ok and type(result) == "table" and result.box == Rules.BOX_COUNT then return result end
			end
			if player:GetAttribute("MenuAnswer") ~= said then break end -- (refused: the server's reason; HangarService:message)
			task.wait(0.05)
			if stage ~= "busy" then return nil end
		end
		-- Refused, or no answer: back to the map, whose "Next stop" line says the server's words (they used to go to the
		-- menu's message line, hidden under this screen).
		stage = "pick"
		local why = player:GetAttribute("MenuAnswer")
		if api.refused then api.refused(why ~= said and why:gsub("^%d+\n", "") or "That didn't work. Try again shortly.") end
		task.spawn(leave)
		return nil
	end
	local function show(result)
		stage = "result"
		prizeName.Text = won(result) .. "!"
		done.Visible, openNow.Visible, later.Visible = result.chest == nil, result.chest ~= nil, result.chest ~= nil
		openNow:SetAttribute("Chest", result.chest)
		for _, m in { paperNote, boostNote, wheelM, spin, askM } do tuck(m) end -- the prize paper has the stage to itself
		pop(prizeM)
		pop(closeM)
	end

	take = PaperUI.button(sheet, "Take", Assets.hangar.buttonGreen, "Take", 0, 0, 320, 100, -1, function()
		local m = selected
		local result = m and claim(m.choice)
		if not result then return end
		take.Visible = false
		Audio.play("purchase")
		throwCoins(12)
		show(result)
	end, 56)
	take.ZIndex, take.Visible = 7, false -- (over the coins in front of the notes)
	for _, m in { paperNote, boostNote } do m.gui.Activated:Connect(function() choose(m) end) end
	spin.gui.Activated:Connect(function()
		local result = claim("spin")
		local slice = result and slices[result.wheelIndex]
		if not slice then if result then show(result) end; return end
		stage, selected, take.Visible = "spinning", nil, false
		local mine = serial
		-- the side prizes drop back into the chest; the wheel has the stage
		for _, m in { paperNote, boostNote } do
			TweenService:Create(m.gui, QUICK, { Position = mouth }):Play()
			tuck(m)
		end
		for _, m in { spin, closeM, askM } do tuck(m) end -- (the wheel keeps its size: bigger, its pencil ran into the title)
		-- The face turns until the pencil's tip is inside the slice the server rolled, clear of its edges.
		-- (a thin slice gets its dead middle: the 2% one is only about 20 sheet pixels wide under the tip)
		local wide = slice.to - slice.from
		local target = (slice.from + slice.to) / 2 + (math.random() - 0.5) * wide * (wide < 12 and 0 or 0.5)
		local from, to = face.Rotation, POINTER - (target % 360) - 360 * SPIN_TURNS
		local started, under, tickAt, kick = os.clock(), nil, 0, 0
		while mine == serial do
			local t = math.min(1, (os.clock() - started) / SPIN_SECONDS)
			face.Rotation = from + (to - from) * (1 - (1 - t) ^ 4)
			local at = (POINTER - face.Rotation - slices[1].from) % 360 + slices[1].from
			local now = nil
			for i, s in slices do if at >= s.from and at < s.to then now = i end end
			if now ~= under then -- a slice's edge passes the pencil: a tick, and the pencil flicks
				under = now
				if os.clock() - tickAt > 0.05 then tickAt = os.clock(); kick = 1; Audio.play("service") end
			end
			kick = math.max(0, kick - RunService.RenderStepped:Wait() * 9)
			pencil.gui.Rotation = -10 * kick
			if t >= 1 then break end
		end
		if mine ~= serial then return end
		pencil.gui.Rotation = 0
		task.wait(0.9) -- a look at where it stopped
		if mine ~= serial then return end
		Audio.play("ding")
		throwCoins(14)
		show(result)
	end)
	local function askChances() if stage == "pick" then showChances(true) end end
	-- (tapArea: a phone's 46-point tap around a smaller button, as on every paper button)
	for button, action in { [close] = leave, [ask] = askChances } do
		button.Activated:Connect(action)
		PaperUI.tapArea(button).Activated:Connect(action)
	end
	done = PaperUI.button(prize, "Done", Assets.hangar.buttonGreen, "Done", 345, 280, 380, 116, -1, leave, 64)
	openNow = PaperUI.button(prize, "OpenNow", Assets.hangar.buttonGreen, "Open now", 170, 280, 400, 116, -1, function()
		api.openChest(openNow:GetAttribute("Chest"))
		leave()
	end, 60)
	later = PaperUI.button(prize, "Later", Assets.hangar.buttonRed, "Later", 600, 280, 300, 116, 1, leave, 60)

	-- The pictures start loading as soon as the map shows a chest ready to open, so the opening doesn't wait for them.
	local warmed = false
	function self.warm()
		if warmed then return end
		warmed = true
		task.spawn(function()
			pcall(ContentProvider.PreloadAsync, ContentProvider, { ART.chest.closed[1], ART.chest.half[1], ART.chest.open[1],
				ART.chest.open[2], ART.wheel, ART.rays, ART.sheets[1], ART.sheets[2], table.unpack(ART.tiles) })
		end)
	end

	-- The chest's show, then the choice. closed(): called when the screen has gone again, chosen or not.
	function self.open(closed)
		if stage ~= "shut" then return end
		stage, onClosed, selected = "opening", closed, nil
		serial += 1
		local mine = serial
		local quiet = Root:GetAttribute("ReducedShake")
		for _, m in popped do m.scale.Scale = 0; m.gui.Position = m.rest end
		for _, tile in tiles do tile.ImageTransparency = KEPT end
		rays.ImageTransparency, face.Rotation, wheelM.scale.Scale = KEPT, 0, 0
		for _, gui in frontCoins do gui.ImageTransparency = KEPT end
		take.Visible = false
		showChances(false)
		pose("closed")
		chest.Position, chest.Rotation, chestM.scale.Scale = chestM.rest + UDim2.fromOffset(0, UNDER), 0, 1
		dim.BackgroundTransparency = 1
		cover.Visible = true
		Audio.quiet("pick", true) -- the music turns right down while the chest is up and comes back after (Alan 2026-11-29)
		TweenService:Create(dim, TweenInfo.new(0.3), { BackgroundTransparency = 0.45 }):Play()
		loop = RunService.RenderStepped:Connect(function(dt)
			for i = #coins, 1, -1 do
				local coin = coins[i]
				coin.vy += 2600 * dt
				coin.x, coin.y = coin.x + coin.vx * dt, coin.y + coin.vy * dt
				coin.gui.Position, coin.gui.Rotation = UDim2.fromOffset(coin.x, coin.y), coin.gui.Rotation + coin.turn * dt
				if coin.y > 1250 then coin.gui:Destroy(); table.remove(coins, i) end
			end
			if stage == "pick" then -- Spin! breathes: the main thing to press
				spin.scale.Scale = 1 + 0.035 * math.sin(os.clock() * 4.5)
			end
		end)
		local since = os.clock() -- (the chest's picture: warm() asked for it when the map showed the chest ready)
		while not poses.closed[1].IsLoaded and os.clock() - since < 0.6 do task.wait() end
		if mine ~= serial then return end
		-- up from under the screen, big
		local rise = TweenService:Create(chest, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = chestM.rest })
		rise:Play()
		rise.Completed:Wait()
		-- it rattles: the lid bumps, with a wood knock at each bump, loudest in the middle where it shakes hardest
		-- (Alan 2026-11-29: one long rattle recording was "not in sync with the actual rattle movement")
		local started, bumped = os.clock(), false
		while mine == serial and os.clock() - started < 0.9 do
			local t = (os.clock() - started) / 0.9
			local shake = math.sin(t * math.pi * 9)
			chest.Rotation = shake * (quiet and 0.8 or 4) * math.sin(t * math.pi)
			local up = shake > 0.55
			pose(up and "half" or "closed")
			if up and not bumped then -- wood, and the metal latch on it
				for _, name in { "chestKnock", "chestMetal" } do
					local knock = Audio.play(name)
					if knock then knock.Volume *= 0.45 + 0.55 * math.sin(t * math.pi) end
				end
			end
			bumped = up
			RunService.RenderStepped:Wait()
		end
		if mine ~= serial then return end
		-- the lid bursts open on piles of coins; coins fly; the paper and the light come in behind
		chest.Rotation = 0
		pose("open")
		chestM.scale.Scale = 1.12
		TweenService:Create(chestM.scale, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		Audio.play("chestOpen") -- the wooden lid, and metal coins thrown out
		Audio.play("coinBurst")
		throwCoins(quiet and 8 or 30)
		for _, tile in tiles do fade(tile, 0, 0.25) end
		fade(rays, LIGHT, 0.45)
		task.wait(0.25)
		if mine ~= serial then return end
		task.delay(0.2, function() -- (once the chest has settled from its burst: they lie exactly on its own coins)
			if mine ~= serial then return end
			for _, gui in frontCoins do gui.ImageTransparency = 0 end
		end)
		-- the three choices pop out of the chest
		for i, m in { paperNote, wheelM, boostNote } do
			task.delay(0.1 * (i - 1), function()
				if mine ~= serial then return end
				m.gui.Position, m.scale.Scale = mouth, 0.1
				TweenService:Create(m.gui, POP, { Position = m.rest }):Play()
				pop(m)
				Audio.play("pop")
			end)
		end
		task.wait(0.6)
		if mine ~= serial then return end
		for _, m in { title, spin, closeM, askM } do pop(m) end
		task.wait(0.45)
		if mine == serial then stage = "pick" end
	end
	self.frame = cover
	return self
end

return PickOne
