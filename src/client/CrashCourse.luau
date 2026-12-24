-- The Crash Course (Alan 2026-12-24, docs/decisions/2026-12-24-crash-course-and-calm-camera.md; plan docs/plan/FLIGHT-SCHOOL-AND-COMFORT-PLAN.md,
-- section 2): a small piece of everything in about two minutes, offered after the first match with a Sticker chest at the end
-- (CrashOffer). One short line at a time while you fly: nothing is held still, nothing to read first, nothing can fold you.
-- Two halves the lessons' engine (Tutorial) plays as one, seven steps in all: `crash` in the air (balloons; up the fan and over the top;
-- the runaway; home through the ring; the mechanic's three guns), then `crash2` in the Range (the hangar walk, the targets, the chest).
-- The hangar walk presses the real Customize board for you: a crayon arrow goes from button to button and each one does what it does
-- (HangarStage's own taps), so it can never show an old hangar. A tap hurries it.
-- A setting comes up where it is felt (`setting`): one small paper with its switch on it, gone by itself.
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Gameplay = require(Root.Generated.Gameplay)
local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), Gameplay)
local Aircraft = require(Root.Shared.Aircraft)
local PaperUI = require(script.Parent.PaperUI)
local ScreenFit = require(script.Parent.ScreenFit)
local TornPaper = require(script.Parent.TornPaper)
local Options = require(script.Parent.Options)
local Touch = require(script.Parent.TouchControls)
local Audio = require(script.Parent.Audio)
local Crash = {}

local player = Players.LocalPlayer
local STEPS = 7
local STUCK = 10 -- seconds on one thing before it comes closer
local STEERED = 2 -- seconds of steering before the balloons are spoken of
-- A share of match speed: slow enough to read a line while flying (Alan 2026-12-24: at full speed from the fan on, "my plane is moving too fast").
local SLOW = { first = 0.5, fan = 0.6, chase = 0.7, home = 0.7, ring = 0.55 }
local GUNS = { "rubber", "crayon", "thumbtack", "staple", "popper" } -- what the mechanic holds out: the first three the Range plane can take on
local picked -- the gun chosen, for the hangar walk

---------------------------------------------------------------------------------------------------------------------------------
-- A setting where it is felt: what it does, a switch, and where to find it again. Phones tap the paper; a PC has one key (the mouse is
-- flying). The change is felt at once, and the same press puts it back.
local SETTINGS = {
	calmCamera = { text = "Do turns make you dizzy?\nTry Calm camera.", place = "Settings > Screen", value = function() return Root:GetAttribute("CalmCamera") == true end },
	stayUpright = { text = "You roll level by yourself.\nRather stay upside down?", place = "Settings > Screen", value = function() return Root:GetAttribute("StayUpright") ~= false end },
	autoShoot = { text = "Rather not hold FIRE?\nTry Auto-fire.", place = "Settings > Controls", value = function() return Root:GetAttribute("AutoFire") == true end },
	sensitivity = { text = "Aim too fast or too slow?\nChange the mouse speed.", place = "Settings > Controls", value = function() return Options.settings and Options.settings.sensitivity or 1 end },
}
local SPEEDS = { 0.6, 1, 1.5 }
local SETTING_SECONDS = 7
local W, H = 620, 172 -- at 1080p
local note -- the paper that is up
local shownSettings = {}
local function putAway()
	if not note then return end
	local old = note
	note = nil
	for _, link in old.links do link:Disconnect() end
	local out = TweenService:Create(old.paper, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = old.paper.Position + UDim2.fromOffset(old.paper.AbsoluteSize.X + 40, 0) })
	out.Completed:Once(function() old.gui:Destroy() end)
	out:Play()
end
local function setting(key)
	if shownSettings[key] then return end
	shownSettings[key] = true
	putAway()
	local spec = SETTINGS[key]
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "SettingNote", true, false, 21
	gui.ZIndexBehavior, gui.Parent = Enum.ZIndexBehavior.Sibling, player.PlayerGui
	local paper = Instance.new("TextButton")
	paper.Name, paper.Text, paper.AutoButtonColor, paper.BackgroundTransparency = "Setting", "", false, 1
	paper.AnchorPoint, paper.Size, paper.Rotation = Vector2.new(1, 0), UDim2.fromOffset(W, H), 1
	TornPaper.dress(paper, "cream", 1)
	local scale = Instance.new("UIScale")
	scale.Scale, scale.Parent = ScreenFit.scale(ScreenFit.NOTE), paper
	if PaperUI.isPhone() then scale.Scale = gui.AbsoluteSize.X * 0.285 / W end
	paper.Parent = gui
	local words = PaperUI.words(paper, "Words", spec.text, 34, 20, 372, 84, 33)
	words.TextWrapped, words.TextScaled = true, true
	Instance.new("UITextSizeConstraint", words).MaxTextSize = 33
	local place = PaperUI.words(paper, "Place", spec.place, 34, 110, 372, 38, 30)
	place.TextColor3 = Color3.fromRGB(150, 60, 40)
	local switch = Instance.new("Frame")
	switch.Name, switch.BackgroundTransparency, switch.Size, switch.Position, switch.Parent = "Switch", 1, UDim2.fromOffset(170, 74), UDim2.fromOffset(418, 28), paper
	local state = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(switch, "State", "", 0, 0, 170, 74, 40)))
	state.TextXAlignment, state.TextColor3, state.ZIndex = Enum.TextXAlignment.Center, Color3.new(1, 1, 1), 3
	local press = PaperUI.words(paper, "Press", "", 410, 110, 186, 38, 28)
	press.TextXAlignment, press.Text = Enum.TextXAlignment.Center, Touch.active() and "Tap to change" or "Press T"
	local function draw()
		local value = spec.value()
		state.Text = type(value) == "number" and (value < 0.9 and "Slow" or value > 1.2 and "Fast" or "Normal") or value and "On" or "Off"
		TornPaper.dress(switch, (type(value) == "number" or value) and "green" or "red", 0)
	end
	draw()
	local until_ = os.clock() + SETTING_SECONDS
	local function change()
		local value = spec.value()
		if type(value) == "number" then
			local at = 1
			for i, speed in SPEEDS do if math.abs(speed - value) < math.abs(SPEEDS[at] - value) then at = i end end
			value = SPEEDS[at % #SPEEDS + 1]
		else value = not value end
		Options.change(key, value)
		Audio.play("plate")
		until_ = os.clock() + SETTING_SECONDS -- (time to feel it, and to put it back)
		draw()
	end
	-- Off the aim: at the right, under a PC's top row; in a phone's top corner, above its buttons. Always under the lesson's
	-- note, wherever that stands (it covered Skip on a phone, 2026-12-24).
	local function home()
		local view, phone = gui.AbsoluteSize, PaperUI.isPhone()
		local right, y = view.X - (phone and 10 or 18), view.Y * (phone and 0.03 or 0.3)
		local lesson = player.PlayerGui:FindFirstChild("Tutorial")
		local strip = lesson and lesson:FindFirstChild("Note")
		if strip and strip.Visible then
			local corner = strip.AbsolutePosition - gui.AbsolutePosition
			local foot = corner.Y + strip.AbsoluteSize.Y
			if corner.X + strip.AbsoluteSize.X > right - paper.AbsoluteSize.X and corner.Y < y + paper.AbsoluteSize.Y and foot > y then y = foot + 4 end
		end
		return UDim2.fromOffset(right, y)
	end
	paper.Position = home() + UDim2.fromOffset(W, 0)
	local slide = TweenService:Create(paper, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Position = home() })
	slide:Play()
	Audio.play("rustle")
	local mine = { gui = gui, paper = paper, links = {} }
	note = mine
	table.insert(mine.links, paper.Activated:Connect(change))
	table.insert(mine.links, Input.InputBegan:Connect(function(input, processed) if not processed and input.KeyCode == Enum.KeyCode.T then change() end end))
	table.insert(mine.links, RunService.Heartbeat:Connect(function(dt)
		if slide.PlaybackState == Enum.PlaybackState.Completed then paper.Position = paper.Position:Lerp(home(), math.min(1, dt * 10)) end
		if os.clock() > until_ or not Root:GetAttribute("TutorialOpen") then putAway() end
	end))
end
Crash.setting = setting -- (Studio's look at one)

---------------------------------------------------------------------------------------------------------------------------------
-- In the air.
local function balloons(ctx)
	local folder, list = workspace:FindFirstChild("RangeCards"), {}
	for _, model in folder and folder:GetChildren() or {} do
		local root = model:FindFirstChild("Root")
		if root and model:GetAttribute("DrillOf") == player.UserId and model:GetAttribute("RangeTarget") == "balloon" and model:GetAttribute("State") == "FLYING" then table.insert(list, model) end
	end
	if ctx.body then table.sort(list, function(a, b) return (a.Root.Position - ctx.body.Position).Magnitude < (b.Root.Position - ctx.body.Position).Magnitude end) end
	return list
end
-- Balloons popped in this step (the server's count starts over a moment after the step does).
local function popped(ctx)
	local now = ctx.count("DrillDown")
	if now < (ctx.data.base or 0) then ctx.data.base = 0 end
	return now - (ctx.data.base or 0)
end
local function touch() return Touch.active() end
local function boostKey() return "Hold Shift" end -- (Tutorial writes the player's own key; a phone's words come from TouchWords)

local function first() -- in the air at once: aim where it will be
	return { text = function(ctx)
			if not ctx.data.steered then return touch() and "Left thumb aims. The view follows. Dragging on the right works too." or "Move the mouse to aim. The view follows." end
			return "Pop the balloons! Put your aim on the orange ring and hold left click."
		end, count = 3, counts = function(ctx) return ctx.data.steered end, linger = 0.4,
		enter = function(ctx) ctx.data.held, ctx.data.best, ctx.data.asked, ctx.data.base = 0, 0, 0, ctx.count("DrillDown"); Touch.restStick = touch(); table.clear(shownSettings) end,
		update = function(ctx)
			local now = os.clock()
			if ctx.state ~= "FLYING" then
				if ctx.state == "DESK" and now - ctx.data.asked > 1 then ctx.data.asked = now; ctx.lesson({ air = true, slow = SLOW.first }) end
				return 0
			end
			if not ctx.data.steered then
				ctx.pulse("StickBase")
				if Touch.steering or not touch() and Input:GetMouseDelta().Magnitude > 0 then ctx.data.held += ctx.dt end
				ctx.data.flown = (ctx.data.flown or 0) + ctx.dt
				if ctx.data.held < STEERED and ctx.data.flown < STUCK then return 0 end
				ctx.data.steered, Touch.restStick = true, false
				ctx.data.last = now
				ctx.lesson({ balloons = "drift", left = 3 })
				ctx.data.asked = now
			end
			local got, list = popped(ctx), balloons(ctx)
			if got > ctx.data.best then ctx.data.best, ctx.data.last = got, now; ctx.ding() end
			if got >= 1 then setting("calmCamera") end
			ctx.pulse("Fire")
			if list[1] then ctx.marker(list[1].Root.Position, "POP", 13, list[1]); ctx.softSpot("LeadPipper"); ctx.softTag("AIM HERE") end
			-- All of them behind you, or 10 s without one: the rest come round in front, nearer.
			local ahead = false
			for _, model in list do if (model.Root.Position - ctx.body.Position):Dot(ctx.body.CFrame.LookVector) > 0 then ahead = true end end
			local stuck = now - ctx.data.last > STUCK
			if got < 3 and now - ctx.data.asked > 2.5 and (not ahead or stuck) then
				ctx.data.asked = now
				if stuck then ctx.data.last = now end
				ctx.lesson({ balloons = "drift", left = 3 - got, near = stuck or nil })
			end
			return got
		end }
end
local function over() -- up the fan's wind and over the top
	return { text = function(ctx)
			local got = popped(ctx)
			if not ctx.data.inWind then return "Lift is low! Fly into the fan's wind to fill it." end
			if got < 2 then return "Up you go! Pop the balloons." end
			return Root:GetAttribute("CalmCamera") and "One more, up there!" or "Keep pulling up, right over the top!"
		end, count = 3, counts = function(ctx) return ctx.data.inWind end, linger = 1.6,
		enter = function(ctx)
			ctx.data.base, ctx.data.last, ctx.data.best = ctx.count("DrillDown"), os.clock(), 0
			ctx.lesson({ slow = SLOW.fan, balloons = "fan", calm = Root:GetAttribute("CalmCamera") == true or nil, lift = 0.25 })
		end,
		update = function(ctx)
			if not ctx.body then return 0 end
			local got, list = popped(ctx), balloons(ctx)
			if ctx.inFan(ctx.body.Position) then ctx.data.inWind = true end
			if got > ctx.data.best then ctx.data.best, ctx.data.last = got, os.clock(); ctx.ding() end
			if not ctx.data.inWind then
				ctx.pulse("LiftStrip")
				local fan = ctx.fan(ctx.body.Position)
				ctx.marker(fan.center - Vector3.new(0, fan.half.Y * 0.5, 0), "THE FAN", fan.half.X, fan.blades)
			else
				table.sort(list, function(a, b) return a.Name < b.Name end) -- (in order: up, up, over)
				if list[1] then ctx.marker(list[1].Root.Position, "POP", 13, list[1]) end
			end
			if ctx.body.CFrame.UpVector.Y < -0.3 then ctx.data.under = true end
			if ctx.data.under and ctx.body.CFrame.UpVector.Y > 0.8 then setting("stayUpright") end
			-- Been up the wind and no balloon for 20 s: that will do.
			if ctx.data.inWind and os.clock() - ctx.data.last > STUCK * 2 then return 3 end
			return got
		end }
end
local function chase()
	return { text = function(ctx)
			if ctx.data.close then return "Now your second gun: hold right click!" end
			return "It's getting away! " .. boostKey() .. " to go faster."
		end, linger = 1.4,
		enter = function(ctx) ctx.lesson({ balloons = false, pal = "run", slow = SLOW.chase }); ctx.data.start, ctx.data.since = ctx.count("PalFolds"), os.clock() end,
		update = function(ctx)
			local pal = ctx.pal()
			if pal and ctx.body then
				local far = (pal.Root.Position - ctx.body.Position).Magnitude
				if far < 210 then ctx.data.close = true elseif far > 420 then ctx.data.close = false end
				ctx.marker(pal.Root.Position, "CATCH IT", 16, pal)
				ctx.pulse(ctx.data.close and "RightStrip" or "BoostStrip")
				if ctx.data.close then setting(touch() and "autoShoot" or "sensitivity") end
				if os.clock() - ctx.data.since > STUCK then ctx.data.since = os.clock(); ctx.lesson({ tire = true }) end
			end
			return ctx.count("PalFolds") > ctx.data.start
		end }
end
local function home(ways)
	return { text = function(ctx) return ctx.data.home and "Now press Repair. Your pieces fly back on!" or "You're torn! Fly home through the ring." end, land = true, linger = 2.2,
		enter = function(ctx) ctx.lesson({ pal = false, hurt = true, slow = SLOW.home }) end,
		update = function(ctx)
			local ring, rel = ways.approach(ctx)
			if ring and ctx.state == "FLYING" then
				local off = ctx.data.off ~= false
				if off and ways.lined(rel) then off = false elseif not off and ways.drifted(rel) then off = true end
				if off ~= ctx.data.off then ctx.data.off = off; ctx.lesson({ slow = off and SLOW.home or SLOW.ring }) end
				if off then ctx.marker((ring * ways.LINE_UP).Position, "THIS WAY", 24) else ctx.marker(ring.Position, "HOME", 24, ways.ringPart(ctx, ring)) end
			end
			if ctx.state ~= "DESK" or not ctx.data.flew then ctx.data.home = nil; return false end
			-- Repair is pressed by the pilot, as in a match (DeskHangar's own button); after 10 s it is done for them.
			local health = ctx.plane:GetAttribute("Health") or 0
			if not ctx.data.home then ctx.data.home, ctx.data.hurt = os.clock(), health end
			ctx.pulse("Repair")
			if os.clock() - ctx.data.home > STUCK then ctx.lesson({ repair = true }) end
			return health > ctx.data.hurt + 1
		end }
end

---------------------------------------------------------------------------------------------------------------------------------
-- The mechanic holds out three guns: the real things, in the air before the desk, turning slowly, each with its name. A tap takes one.
-- What the Range plane can carry (HangarParts' own rules): { id, spot } for a gun with a spot of its own.
local function offers()
	local profile = Crash.profile
	local build = profile and profile.rangePresets and profile.rangePresets[player:GetAttribute("RangeSlot") or profile.rangeSlot or 1]
	local loadout = build and build.loadout or Catalog:starterLoadout()
	local Builder = require(Root.Shared.BuilderModel)
	local everything = {}
	for _, list in { Catalog.weapons, Catalog.utilities } do for _, part in list do everything[part.id] = true end end
	for _, list in Catalog.structuresBySlot do for _, part in list do everything[part.id] = true end end
	local list = {}
	for _, id in GUNS do
		if table.find(loadout.weapon_mounts, id) or #list == 3 then continue end
		local spot
		for pass = 1, 2 do -- an empty spot first, then one with a gun on it
			for i = 1, Catalog:get(loadout.body).mount_count do
				local scratch = Builder.new(Catalog, loadout, everything, 1e9)
				local ok, at = scratch:placeWeapon(id, i)
				if not spot and ok and at == i and (pass == 2 or not loadout.weapon_mounts[i]) then spot = i end
			end
		end
		if spot then table.insert(list, { id = id, spot = spot }) end
	end
	return list
end
Crash.offers = offers
local HOLD = 0.7 -- seconds from the mechanic's hands to their places
local function choose()
	return { text = "Which gun do you want? Choose one.", land = true, linger = 0.5,
		enter = function(ctx)
			ctx.lesson({ slow = false })
			picked = nil
			local list = offers()
			if #list == 0 then ctx.data.none = true; return end
			local gui = Instance.new("ScreenGui")
			gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder = "ThreeGuns", true, false, 19
			gui.ScreenInsets, gui.ZIndexBehavior, gui.Parent = Enum.ScreenInsets.None, Enum.ZIndexBehavior.Sibling, player.PlayerGui
			local folder = Instance.new("Folder")
			folder.Name, folder.Parent = "ThreeGuns", workspace
			-- The toy mechanic himself (HangarWalls' own), on the runway just past the plane, tall enough to look over the guns.
			if ctx.body then
				local look = (ctx.body.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit
				local at = ctx.body.Position + look * 17
				local rule = RaycastParams.new()
				rule.FilterDescendantsInstances = { workspace.Planes, folder }
				local ground = workspace:Raycast(at + Vector3.new(0, 6, 0), Vector3.new(0, -30, 0), rule)
				local feet = ground and ground.Position or at - Vector3.new(0, 4, 0)
				local camera = workspace.CurrentCamera
				local ray = camera:ViewportPointToRay(camera.ViewportSize.X / 2, camera.ViewportSize.Y * 0.27)
				local out = (feet - ray.Origin):Dot(look) / math.max(ray.Direction:Dot(look), 0.1)
				local tall = math.clamp(ray.Origin.Y + ray.Direction.Y * out - feet.Y, 8, 40) / 1.12 -- (his cap stands over his crown)
				local guy = Instance.new("Model")
				guy.Name = "Mechanic"
				require(script.Parent.HangarWalls).figure(guy, CFrame.lookAt(feet, feet - look), tall)
				guy.Parent = folder
			end
			local shown = {}
			for i, offer in list do
				local source = Root.Assets.AircraftPieces:FindFirstChild("launcher_" .. Aircraft.look(offer.id))
				local model = Instance.new("Model")
				for _, piece in source:GetChildren() do if piece:IsA("MeshPart") then piece:Clone().Parent = model end end
				for _, d in model:GetDescendants() do if d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, false end end
				model.WorldPivot = CFrame.identity
				local box, size = model:GetBoundingBox()
				model.Parent = folder
				local glow = Instance.new("Highlight")
				glow.FillTransparency, glow.OutlineColor, glow.DepthMode, glow.Parent = 1, Color3.fromRGB(255, 214, 64), Enum.HighlightDepthMode.Occluded, model
				local tap = Instance.new("TextButton")
				tap.Name, tap.Text, tap.BackgroundTransparency, tap.AnchorPoint, tap.Parent = "Gun" .. i, "", 1, Vector2.new(0.5, 0.5), gui
				local name = Instance.new("Frame")
				name.Name, name.BackgroundTransparency, name.AnchorPoint, name.Size, name.Parent = "Name", 1, Vector2.new(0.5, 0.5), UDim2.fromOffset(400, 84), gui
				name.Rotation = ({ -2, 1, -1 })[i]
				TornPaper.dress(name, "cream", i % 2)
				local fit = Instance.new("UIScale")
				fit.Parent = name
				local label = PaperUI.loud(PaperUI.words(name, "Words", Catalog:get(offer.id).name, 26, 14, 348, 56, 38))
				label.TextXAlignment, label.TextScaled, label.ZIndex = Enum.TextXAlignment.Center, true, 3
				Instance.new("UITextSizeConstraint", label).MaxTextSize = 38
				tap.Activated:Connect(function()
					if picked then return end
					picked = offer
					Audio.play("chestMetal")
				end)
				shown[i] = { model = model, middle = box.Position, size = math.max(size.X, size.Y, size.Z), tap = tap, name = name, fit = fit, scale = 1 }
			end
			Root:SetAttribute("DeskAway", true)
			ctx.data.guns = { gui = gui, folder = folder, shown = shown, at = os.clock() }
			Audio.play("testFlightWhoosh")
		end,
		leave = function(ctx)
			Root:SetAttribute("DeskAway", nil)
			if ctx.data.guns then ctx.data.guns.gui:Destroy(); ctx.data.guns.folder:Destroy(); ctx.data.guns = nil end
		end,
		update = function(ctx)
			local set = ctx.data.guns
			if not set then return ctx.data.none == true end
			local camera = workspace.CurrentCamera
			local view = camera.ViewportSize
			local far = 24
			local tall = 2 * far * math.tan(math.rad(camera.FieldOfView) / 2) -- studs the screen shows there, top to bottom
			local apart = math.min(tall * 0.62, tall * view.X / view.Y * 0.3)
			local wide = apart * 0.74
			local t = os.clock() - set.at
			local origin = set.gui.AbsolutePosition
			for i, it in set.shown do
				local u = TweenService:GetValue(math.clamp((t - (i - 1) * 0.12) / HOLD, 0, 1), Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				local x = (i - (#set.shown + 1) / 2) * apart
				-- out of his hands, to its place across the middle
				local place = Vector3.new(0, -tall * 0.12, -far - 10):Lerp(Vector3.new(x, -tall * 0.02 + math.sin(t * 1.6 + i) * tall * 0.008, -far), u)
				local k = wide / it.size * (it.gone or 1)
				if math.abs(it.scale - k) > 1e-4 then it.scale = k; it.model:ScaleTo(k) end
				it.model:PivotTo(camera.CFrame * CFrame.new(place) * CFrame.Angles(math.rad(10), math.rad(107) + math.sin(t * 0.7 + i) * 0.5, 0) * CFrame.new(-it.middle * k))
				local at = camera:WorldToViewportPoint(camera.CFrame * place)
				local px = view.Y / tall
				local shift = game:GetService("GuiService"):GetGuiInset() + origin
				it.tap.Position, it.tap.Size = UDim2.fromOffset(at.X - shift.X, at.Y - shift.Y), UDim2.fromOffset(apart * px * 0.96, tall * 0.5 * px)
				it.fit.Scale = apart * px * 0.92 / 400
				it.name.Position, it.name.Visible = UDim2.fromOffset(at.X - shift.X, at.Y - shift.Y + tall * 0.2 * px), u > 0.8 and picked == nil
				if picked and it.gone ~= 0.01 then it.gone = math.max(0.01, (it.gone or 1) - ctx.dt * 4) end
			end
			return picked ~= nil
		end }
end

---------------------------------------------------------------------------------------------------------------------------------
-- The hangar walk: what the arrow goes to, the words beside it, and the press (the stage's own answer to that tap).
local BEAT = { go = 0.75, hold = 0.95, after = 0.45 } -- seconds: on its way, there with its words, after the press
local function walk(hangar)
	local function api() return hangar.tour.api end
	local function cardOf() -- the card of the gun, on the page it is on
		local ctx = hangar.tour.state.ctx
		for i, part in Catalog.weapons do if picked and part.id == picked.id then return math.ceil(i / ctx.per), (i - 1) % ctx.per + 1 end end
		return 1, 1
	end
	local beats = {
		{ name = function() return "Customize" end, words = "Change any part", press = function() api().customize() end },
		{ name = function() return "Tab_weapons" end, words = "Pick a kind", press = function() api().kind("weapons") end },
		{ name = function() return "Mount" .. picked.spot end, words = "Pick a spot", press = function() api().mount(picked.spot) end,
			skip = function() return hangar.tour.state.mount == picked.spot end },
		{ name = function() return "Next" end, words = "More guns", press = function() local page = cardOf(); api().page(page > (hangar.tour.state.pages.weapons or 1) and 1 or -1) end,
			skip = function() return cardOf() == (hangar.tour.state.pages.weapons or 1) end },
		{ name = function() local _, i = cardOf(); return "Card" .. i end, words = "Tap to put it on", press = function() local _, i = cardOf(); api().card(i) end,
			skip = function() return table.find(hangar.tour.state.draft.weapon_mounts, picked.id) ~= nil end, after = 1.5 },
		{ name = function() return "Fly" end, words = "Try it out!", press = function() hangar.tour.fly() end, after = 3 },
	}
	return { text = "", quiet = true, linger = 0.1, land = true,
		enter = function(ctx) ctx.data.beat, ctx.data.at = 1, nil end,
		update = function(ctx)
			if not picked then picked = offers()[1] end
			if not picked then return true end
			local beat = beats[ctx.data.beat]
			if not beat then return true end
			if not ctx.menuOpen() then return ctx.data.pressed == true and ctx.data.beat == #beats end -- (Test in Range closed it: on to the stage)
			if not ctx.data.at then
				if beat.skip and beat.skip() then ctx.data.beat += 1; return false end
				if not ctx.box({ beat.name() }) then -- (its button isn't there yet: the page is still opening; after 4 s go on without it)
					ctx.data.wait = (ctx.data.wait or 0) + ctx.dt
					if ctx.data.wait > 4 then ctx.data.wait = 0; beat.press(); ctx.data.beat += 1 end
					return false
				end
				ctx.data.at, ctx.data.wait, ctx.data.pressed = os.clock(), 0, false
			end
			if ctx.hurried() then ctx.data.at -= 0.6 end
			local t = os.clock() - ctx.data.at
			ctx.arrow(beat.name(), math.clamp(t / BEAT.go, 0, 1), ctx.data.pressed)
			if t > BEAT.go * 0.8 and not ctx.data.pressed then ctx.spotlight(beat.name()); ctx.words(beat.words) end
			if t > BEAT.go + BEAT.hold and not ctx.data.pressed then ctx.data.pressed = true; Audio.play("plate"); beat.press() end
			if t > BEAT.go + BEAT.hold + (beat.after or BEAT.after) then ctx.data.beat, ctx.data.at = ctx.data.beat + 1, nil end
			return ctx.data.beat > #beats
		end }
end
local function range()
	return { text = function(ctx)
			if ctx.data.best and ctx.data.best >= 2 then return "Try any gun here, any time. It's free." end
			local name = picked and Catalog:get(picked.id).name or "gun"
			local second = ctx.plane and ctx.plane:GetAttribute("AlternateName") == name
			return second and "Break 3 targets! Hold right click to fire the " .. name .. "." or "Break 3 targets! Hold left click to fire the " .. name .. "."
		end, count = 3, out = true, linger = 1.2,
		enter = function(ctx) ctx.data.broken, ctx.data.best, ctx.data.since = {}, 0, os.clock() end,
		update = function(ctx)
			local folder, n = workspace:FindFirstChild("RangeCards"), 0
			for _, card in folder and folder:GetChildren() or {} do
				if card:GetAttribute("DrillOf") == player.UserId and card:GetAttribute("State") == "DESTROYED" then ctx.data.broken[card] = true end
			end
			for _ in ctx.data.broken do n += 1 end
			if n > ctx.data.best then ctx.data.best, ctx.data.since = n, os.clock(); ctx.ding() end
			ctx.softSpot("LeadPipper"); ctx.softTag("AIM HERE")
			local name = picked and Catalog:get(picked.id).name
			ctx.pulse(ctx.plane and ctx.plane:GetAttribute("AlternateName") == name and "RightStrip" or "LeftStrip")
			if os.clock() - ctx.data.since > 45 then return 3 end -- (never stuck here: 45 s without a hit)
			return n
		end }
end

-- helpers: what TutorialLessons knows of the room (fans, the way home).
function Crash.lessons(ways, hangar)
	return {
		name = "Crash Course", live = true, total = STEPS, next = nil, thenKey = "crash2",
		steps = { first(), over(), chase(), home(ways), choose() },
	}, {
		name = "Crash Course", live = true, total = STEPS, before = 5, reportAs = "crash", screen = "HangarScreen", ding = "softDing", waitText = "Opening the hangar...",
		prize = true, doneTitle = "Crash Course done!", doneText = "Do it again any time: Training, on the main menu.",
		ready = ways.ready, steps = { walk(hangar), range() },
	}
end

return Crash
