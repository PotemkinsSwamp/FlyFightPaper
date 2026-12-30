-- The Crash Course (Alan 2026-12-24, docs/decisions/2026-12-24-crash-course-and-calm-camera.md, made longer the same day:
-- docs/decisions/2026-12-24-calm-camera-for-everybody.md): a piece of everything, offered after the first match with a Sticker chest at the
-- end (CrashOffer). One short line at a time while you fly: nothing is held still, nothing to read first, nothing can fold you.
-- Two halves the lessons' engine (Tutorial) plays as one: `crash` in the air (balloons, the fan, the brake turn, boost and a speed bolt,
-- the guided eraser, home through the ring, the mechanic's three guns), then `crash2` in the Range (the real Hangar with the player doing
-- every tap: a gun goes on an empty spot, one is swapped, one more is added, the wings are upgraded, then changed, what its numbers say; the targets; the Settings; the chest).
local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Gameplay = require(Root.Generated.Gameplay)
local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), Gameplay)
local Aircraft = require(Root.Shared.Aircraft)
local PaperUI = require(script.Parent.PaperUI)
local TornPaper = require(script.Parent.TornPaper)
local Options = require(script.Parent.Options)
local Touch = require(script.Parent.TouchControls)
local Audio = require(script.Parent.Audio)
local Crash = {}

local player = Players.LocalPlayer
local STEPS = 17
local STUCK = 10 -- seconds on one thing before it comes closer
local STEERED = 2 -- seconds of steering before the balloons are spoken of...
local UNSTEERED = 6 -- ...or of flying without any (the end wall is 10 s off)
-- A share of match speed: slow enough to read a line while flying (Alan 2026-12-24: at full speed from the fan on, "my plane is moving too fast").
local SLOW = { first = 0.5, fan = 0.6, turn = 0.7, boost = 0.8, eraser = 0.7, home = 0.7, ring = 0.55 }
local GUNS = { "rubber", "thumbtack", "staple" } -- what the mechanic holds out: each weighs 2, so three fit the practice plane (6)
local picked -- the gun chosen, for the hangar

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
local function auto() return Touch.active() and Root:GetAttribute("AutoFire") ~= false end
-- Whoever takes their time on a step never runs out of Lift there (the fan step has shown what it is).
local function topUp(ctx)
	if (ctx.plane:GetAttribute("Lift") or 100) < 15 and os.clock() - (ctx.data.topped or 0) > 1 then ctx.data.topped = os.clock(); ctx.lesson({ lift = 1 }) end
end

local function first() -- in the air at once: aim where it will be
	return { text = function(ctx)
			if not ctx.data.steered then return touch() and "Left thumb aims. The view follows. Dragging on the right works too." or "Move the mouse to aim. The view follows." end
			if auto() then
				-- (breaking away: the aim holds on to the one you picked until you push away from it)
				if ctx.data.best > 0 then return "Your aim sticks to one. Push hard away, then steer at the next!" end
				return "Pop the balloons! Put your aim on the orange ring. It shoots by itself."
			end
			return "Pop the balloons! Put your aim on the orange ring and hold left click."
		end, count = 3, counts = function(ctx) return ctx.data.steered end, linger = 0.6, leave = function() Touch.restStick = false end,
		enter = function(ctx) ctx.data.held, ctx.data.best, ctx.data.asked, ctx.data.base = 0, 0, 0, ctx.count("DrillDown"); Touch.restStick = touch() end,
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
				if ctx.data.held < STEERED and ctx.data.flown < UNSTEERED then return 0 end
				ctx.data.steered = true
				ctx.data.last = now
				ctx.lesson({ balloons = "drift", left = 3, lift = 1 }) -- (far ahead, and they float off in front of you: TrainingCourse.floatOff)
			end
			local got, list = popped(ctx), balloons(ctx)
			if got > ctx.data.best then ctx.data.best, ctx.data.last = got, now; ctx.ding() end
			ctx.pulse(auto() and "StickBase" or "Fire") -- (guns that shoot by themselves: the thumb has the work)
			if list[1] then ctx.marker(list[1].Root.Position, "POP", 13, list[1]); ctx.softSpot("LeadPipper"); ctx.softTag("AIM HERE") end
			-- 10 s without one: the rest come round in front again, and let you nearer.
			if got < 3 and now - ctx.data.last > STUCK then
				ctx.data.last = now
				ctx.lesson({ balloons = "drift", left = 3 - got, near = true, lift = 1 })
			end
			return got
		end }
end
local function fan() -- low Lift, and what fills it
	return { text = function(ctx) return ctx.data.inWind and "Full again! Any fan does that. So does your desk." or "Lift is low! Fly into the fan's wind to fill it." end, linger = 2.6,
		enter = function(ctx) ctx.lesson({ slow = SLOW.fan, balloons = false, lift = 0.25 }) end,
		update = function(ctx)
			if not ctx.body then return false end
			ctx.pulse("LiftStrip")
			local fan = ctx.fan(ctx.body.Position)
			if not ctx.data.inWind and (ctx.plane:GetAttribute("Lift") or 0) < 8 and os.clock() - (ctx.data.topped or 0) > 1 then ctx.data.topped = os.clock(); ctx.lesson({ lift = 0.25 }) end -- (low, never out)
			ctx.marker(fan.center - Vector3.new(0, fan.half.Y * 0.5, 0), "THE FAN", fan.half.X, fan.blades)
			if not ctx.data.inWind and ctx.inFan(ctx.body.Position) then ctx.data.inWind = true; ctx.lesson({ lift = 1 }) end
			return ctx.data.inWind == true
		end }
end
local TURN = 150 -- degrees round with the brake held: nearly back the way you came
local function whip() -- the brake turn
	return { text = function() return touch() and "Hold BRAKE and steer hard. You whip round faster!" or "Hold " .. Options.keyName("brake") .. " and steer hard. You whip round faster!" end, linger = 1,
		enter = function(ctx) ctx.data.turned, ctx.data.at = 0, os.clock(); ctx.lesson({ slow = SLOW.turn }) end,
		update = function(ctx)
			if not ctx.body then return false end
			topUp(ctx)
			ctx.pulse("Brake")
			local look = ctx.body.CFrame.LookVector
			if ctx.data.look and ctx.plane:GetAttribute("Braking") then ctx.data.turned += math.deg(look:Angle(ctx.data.look)) end
			ctx.data.look = look
			return ctx.data.turned > TURN and os.clock() - ctx.data.at > 4 -- (time to read it: a quick hand was done in 2 s)
		end }
end
local function boost() -- the boost key, then a bolt in the air
	return { text = function(ctx)
			if (ctx.data.boosted or 0) < 1 then return "Hold Shift to boost! You go much faster." end
			return "Now fly through that speed bolt. More speed, for free!"
		end, linger = 1.4,
		enter = function(ctx) ctx.data.boosted = 0; ctx.lesson({ slow = SLOW.boost }) end,
		update = function(ctx)
			if not ctx.body then return false end
			topUp(ctx)
			if ctx.plane:GetAttribute("Boosting") then
				ctx.data.boosted += ctx.dt
				if ctx.data.boosted >= 1 and not ctx.data.since then ctx.data.since, ctx.data.before = os.clock(), ctx.plane:GetAttribute("PickupUntil") or 0; ctx.ding() end -- (a bolt flown through before the words asked doesn't count)
			end
			if not ctx.data.since then ctx.pulse("BoostStrip"); return false end
			local bolt = ctx.nearestBolt(ctx.body.Position)
			if bolt then ctx.marker(bolt.Position, "SPEED BOLT", 14, bolt) end
			return (ctx.plane:GetAttribute("PickupUntil") or 0) > ctx.data.before or os.clock() - ctx.data.since > STUCK * 3
		end }
end
local ERASER = Catalog:get("eraser")
local function eraser() -- something to look forward to
	return { text = function(ctx)
			local progress = ctx.plane and ctx.plane:GetAttribute("LockProgress") or 0
			if ctx.count("PalFolds") > (ctx.data.start or 0) then return "Direct hit! The " .. ERASER.name .. " can be yours from level " .. ERASER.min_level .. "." end
			if ctx.data.fired then return "There it goes. It chases the plane by itself!" end
			if progress > 0 then return "Keep it in the pink circle... it fires by itself!" end
			if ctx.data.far then return "An enemy, and it's getting away! Hold Shift to catch up." end
			return "Try a " .. ERASER.name .. "! Hold right click with the plane in the pink circle."
		end, linger = 3,
		enter = function(ctx) ctx.data.start, ctx.data.since = ctx.count("PalFolds"), os.clock(); Touch.noAuto = true; ctx.lesson({ eraser = true, pal = "run", slow = SLOW.eraser }) end,
		leave = function() Touch.noAuto = nil end,
		update = function(ctx)
			local pal = ctx.pal()
			if pal and ctx.body then
				topUp(ctx)
				local far = (pal.Root.Position - ctx.body.Position).Magnitude
				if far > 480 then ctx.data.far = true elseif far < 330 then ctx.data.far = false end
				ctx.marker(pal.Root.Position, "LOCK ON", 16, pal)
				ctx.pulse(ctx.data.far and "BoostStrip" or "RightStrip")
				if not ctx.data.far then ctx.softSpot("EraserSeeker") end
				-- Locked, then not: it has gone. (Missed after 6 s: the words start over.)
				local progress = ctx.plane:GetAttribute("LockProgress") or 0
				if (ctx.data.lock or 0) > 0.85 and progress < 0.2 then ctx.data.fired = os.clock() end
				if ctx.data.fired and os.clock() - ctx.data.fired > 6 then ctx.data.fired = nil end
				ctx.data.lock = progress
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
-- Which guns, and where they go, on the course's own practice plane: one Pellet Gun and three empty spots, whatever hangs in the player's Range
-- (Alan 2026-12-24: "it should have had me click the weapon attachment point and then put on the rubber repeater, not replace one").
local BASE = Catalog:starterLoadout()
for i, gun in { "pellet", false, false, false } do BASE.weapon_mounts[i] = gun end
local SPOTS = Catalog:get(BASE.body).mount_types
local function offers()
	local list = {}
	for i, id in GUNS do -- on the first empty spot; `swap`: the gun that takes the Pellet's place, and then goes on the last spot too
		list[i] = { id = id, spot = 2, swap = id == GUNS[1] and GUNS[3] or GUNS[1], last = 3 }
	end
	return list
end
Crash.offers, Crash.base = offers, BASE
local HOLD = 0.7 -- seconds from the mechanic's hands to their places
local function choose()
	local function bring(ctx)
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
		ctx.data.guns = { hand = require(script.Parent.Hand).new(gui, 5), gui = gui, folder = folder, shown = shown, at = os.clock() }
		Audio.play("testFlightWhoosh")
	end
	return { text = "Which gun do you want? Choose one.", land = true, linger = 0.5,
		enter = function(ctx) picked = nil; ctx.lesson({ slow = false }) end,
		leave = function(ctx)
			Root:SetAttribute("DeskAway", nil)
			if ctx.data.guns then ctx.data.guns.gui:Destroy(); ctx.data.guns.folder:Destroy(); ctx.data.guns = nil end
		end,
		update = function(ctx)
			if not ctx.data.guns and not ctx.data.none then
				if ctx.state == "DESK" and ctx.body then bring(ctx)
				elseif os.clock() - (ctx.data.asked or 0) > 1 then ctx.data.asked = os.clock(); ctx.lesson({ home = true }) end -- (Skip was pressed on the way home)
			end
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
			-- The hand taps each of the three in turn: any of them will do.
			if t > 1.5 and not picked then
				local tap = set.shown[math.floor((t - 1.5) / 1.5) % #set.shown + 1].tap
				set.hand.show("tap", Vector2.new(tap.Position.X.Offset, tap.Position.Y.Offset), view.Y * 0.16)
			else set.hand.hide() end
			return picked ~= nil
		end }
end

---------------------------------------------------------------------------------------------------------------------------------
-- The Hangar, the player's own taps (Alan 2026-12-24: "it should not do it for you. It should just highlight them and have you click").
-- `beats`: one lit button after another inside one step; done(state) looks at the Hangar's own state, so whatever was already so is passed over.
local function follow(hangar, beats, finished)
	return function(ctx)
		local tour = hangar.tour
		local s = tour and tour.state.draft and tour.state
		if not s or not ctx.menuOpen() then return false end
		if finished(ctx, s) then return true end
		for i, beat in beats do
			if not beat.done(s, ctx) then
				if ctx.data.beat and i > ctx.data.beat then ctx.ding() end
				ctx.data.beat, ctx.data.words = i, beat.words
				ctx.spotlight(beat.at(s))
				return false
			end
		end
		return false
	end
end
local function said(ctx) local words = ctx.data.words; return type(words) == "function" and words() or words or "" end
local CARDS = { "Card1", "Card2", "Card3", "Card4", "Card5", "Card6" }
local SEE = 2.3 -- seconds a change on the plane is looked at
local function gun() picked = picked or offers()[1]; return picked end
local function called(id) return Catalog:get(id).name end
-- One gun onto one spot: the spot first, then the gun, each a tap of the player's (`intro` before them, `which`: the gun, the spot).
local function fit(hangar, intro, which, spotWords, gunWords)
	local function place(s, id) -- the page the gun is on, and its card there
		for i, part in Catalog.weapons do if part.id == id then return math.ceil(i / s.ctx.per), (i - 1) % s.ctx.per + 1 end end
	end
	local beats = table.clone(intro)
	table.insert(beats, { words = "Click Guns.", at = function() return "Tab_weapons" end, done = function(s) return s.slot == "weapons" end })
	table.insert(beats, { words = spotWords, at = function() return "Mount" .. select(2, which()) end, done = function(s) return s.mount == select(2, which()) end })
	table.insert(beats, { words = "That gun is on the other page. Click the arrow.", at = function(s) return place(s, (which())) > (s.pages.weapons or 1) and "Next" or "Prev" end,
		done = function(s) return place(s, (which())) == (s.pages.weapons or 1) end })
	table.insert(beats, { words = function() return gunWords(called((which()))) end, at = function(s) return "Card" .. select(2, place(s, (which()))) end, done = function() return false end })
	return { text = said, page = #intro == 0 and "customize" or nil, linger = SEE,
		update = follow(hangar, beats, function(ctx, s)
			local id, spot = which()
			-- The spot is always the player's own tap: another one is the chosen one first.
			if s.slot == "weapons" and s.mount and not ctx.data.off then ctx.data.off = true; if s.mount == spot then s.mount = spot % #SPOTS + 1; hangar.tour.render() end end
			return s.draft.weapon_mounts[spot] == id
		end) }
end
local function addGun(hangar)
	local step = fit(hangar, {
		{ words = "This is your Hangar. Click the glowing Customize button.", at = function() return "Customize" end, done = function(s) return s.page == "customize" end },
		{ words = "Every tab is a part of your plane. Click Guns.", at = function() return "Tab_weapons" end, done = function(s) return s.slot == "weapons" end },
	}, function() return gun().id, gun().spot end,
		"The rings are gun spots. Click this empty one!", function(name) return "Now click the " .. name .. ". It goes on that spot." end)
	local update = step.update
	step.update = function(ctx)
		local tour = hangar.tour
		local s = tour and tour.state.draft and tour.state
		if s and s.builder and ctx.menuOpen() and not ctx.data.base then ctx.data.base = true; s.builder:setCandidate(BASE); tour.render() end
		return update(ctx)
	end
	return step
end
local function swapGun(hangar)
	return fit(hangar, {}, function() return gun().swap, 1 end,
		"Now swap a gun. Click the spot with the " .. called("pellet") .. ".", function(name) return "Click the " .. name .. ". It takes the old one's place!" end)
end
local function oneMore(hangar)
	return fit(hangar, {}, function() return gun().swap, gun().last end,
		"One more! Click this empty spot.", function(name) return "Click the " .. name .. " again. You can have two of the same!" end)
end
-- One upgrade, seen on the plane (Alan 2026-12-26: "a brief, very brief explanation and maybe showing something"): before the wings are
-- changed, while the starter's are on. The Paper is the lesson's own (Hangar's `practice`).
local function partUp(hangar)
	return { text = said, page = "customize", linger = 3.6,
		update = follow(hangar, {
			{ words = "Now your wings. Click Wings.", at = function() return "Tab_wings" end, done = function(s) return s.slot == "wings" end },
			{ words = "They're Crumpled! Fill the three boxes: click the green button.", at = function() return "Action1" end, done = function() return false end },
		}, function(ctx, s)
			if s.practice and s.practice.paper > 0 then return false end
			ctx.data.words = "They're Creased now! Upgrades cost Paper.\nYou earn Paper in every match."
			return true
		end) }
end
local function partOn(hangar)
	return { text = said, page = "customize", linger = SEE,
		update = follow(hangar, {
			{ words = "Click Wings.", at = function() return "Tab_wings" end, done = function(s) return s.slot == "wings" end },
			{ words = "Now click any other wings. Every part is free!", at = function() return table.unpack(CARDS) end, done = function() return false end },
		}, function(ctx, s)
			ctx.data.from = ctx.data.from or s.draft.wings
			return s.draft.wings ~= ctx.data.from
		end) }
end
local function numbers()
	local names = {}
	for _, name in { "Health", "Speed", "Climb", "Swerve", "Lift", "Weight" } do table.insert(names, name .. "Row") end
	return { text = function(ctx)
			if (ctx.data.page or 1) == 1 then return "These are your plane's numbers. Green went up, red went down." end
			return "Every part weighs something. Weight full? Take a part off to add another."
		end, gotIt = true, pages = 2, page = "customize",
		update = function(ctx)
			if (ctx.data.page or 1) == 1 then ctx.spotlight(table.unpack(names)) else ctx.spotlight("WeightRow") end
			return false
		end }
end
local function tryIt()
	return { text = "Click Test in Range to try it out!", page = "customize", update = function(ctx) ctx.spotlight("Fly"); return ctx.clicked("Fly") end }
end

local function range()
	return { text = function(ctx)
			if ctx.data.best and ctx.data.best >= 2 then return "Try any gun here, any time. It's free." end
			local name = picked and Catalog:get(picked.id).name or "gun"
			local second = ctx.plane and ctx.plane:GetAttribute("AlternateName") == name
			if auto() and ctx.plane and (ctx.plane:GetAttribute("AlternateName") or "None") ~= "None" then return "Break 3 targets! Orange ring: gun 1. Blue diamond: gun 2. Aim at either." end
			if ctx.plane and not second then name = ctx.plane:GetAttribute("PrimaryName") or name end -- (the fitting steps skipped: what is really on it)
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

---------------------------------------------------------------------------------------------------------------------------------
-- The Settings, opened for the player (Alan 2026-12-24): first the question, and on a yes an arrow shows the whole way to the switch, which
-- the player flips; then what else is in there.
local SCREEN = "SettingsScreen"
local GO = 0.9 -- seconds the arrow is on its way
local function openSettings(ctx, section)
	if ctx.menuOpen() then return true end
	if os.clock() - (ctx.data.opened or 0) > 1 then
		ctx.data.opened = os.clock()
		require(script.Parent.MenuController).show("settings", true)
		require(script.Parent.SettingsScreen).section(section)
	end
	return false
end
local function crazy()
	return { screen = SCREEN, linger = 2.4,
		text = function(ctx)
			if ctx.data.on then return "Loops and rolls are on! Turn them off here any time." end
			return ctx.data.there and "Click the box next to Crazy Camera Flight." or "Menu, then Settings, then Screen..."
		end,
		enter = function(ctx) ctx.ask("Crazy flying?", "Want crazy cool flying, with loops and rolls? We'll show you the switch!", function(yes) ctx.data.yes = yes end) end,
		leave = function(ctx) ctx.ask(nil) end,
		update = function(ctx)
			if ctx.data.yes == nil then return false end
			if not ctx.data.yes then return true end
			if Root:GetAttribute("LegacyCamera") then ctx.data.on = true; return true end
			if not openSettings(ctx, 1) then return false end
			ctx.data.at = ctx.data.at or os.clock() + 0.7 -- (a look at the page first)
			local t = os.clock() - ctx.data.at
			if t < 0 then return false end
			if not ctx.data.there then
				ctx.arrow("SectionScreen", math.min(1, t / GO), t > GO + 0.4)
				if t > GO + 0.4 and not ctx.data.pressed then ctx.data.pressed = true; Audio.play("plate"); require(script.Parent.SettingsScreen).section(3) end
				if t > GO + 0.8 then ctx.data.there, ctx.data.at = true, os.clock() end
				return false
			end
			ctx.arrow("legacyCameraRow", math.min(1, t / GO))
			ctx.spotlight("legacyCameraRow")
			return false
		end }
end
local function settings()
	return { screen = SCREEN, gotIt = true, pages = 2, reach = true, -- (`reach`: what is lit can be used too)
		text = function(ctx)
			if (ctx.data.page or 1) == 1 then return "Drag the pencil: that's how fast you aim. " .. (touch() and "You can move your buttons and turn off Auto-fire here too." or "Your keys are here too.") end
			return "Sound and music are here. Find it all in Menu, then Settings."
		end,
		enter = function(ctx) if ctx.menuOpen() then require(script.Parent.SettingsScreen).section(1) end end,
		leave = function() require(script.Parent.MenuController).away() end,
		update = function(ctx)
			if not openSettings(ctx, 1) then return false end
			if (ctx.data.page or 1) == 1 then ctx.spotlight("SensitivityLabel", "sensitivityTrack", "sensitivityTag"); return false end
			if not ctx.data.sound then ctx.data.sound = true; require(script.Parent.SettingsScreen).section(2) end
			ctx.spotlight("SoundLabel", "soundTrack", "soundTag", "musicTrack", "musicTag")
			return false
		end }
end

-- helpers: what TutorialLessons knows of the room (fans, the way home).
function Crash.lessons(ways, hangar)
	return {
		name = "Crash Course", live = true, total = STEPS, next = nil, thenKey = "crash2",
		steps = { first(), fan(), whip(), boost(), eraser(), home(ways), choose() },
	}, {
		name = "Crash Course", live = true, total = STEPS, before = 7, reportAs = "crash", screen = "HangarScreen", ding = "softDing", waitText = "Opening the hangar...",
		prize = true, doneTitle = "Crash Course done!", doneText = "Do it again any time: Tutorials, on the main menu.",
		ready = function(ctx, step) return step.screen ~= nil or ways.ready(ctx, step) end,
		steps = { addGun(hangar), swapGun(hangar), oneMore(hangar), partUp(hangar), partOn(hangar), numbers(), tryIt(), range(), crazy(), settings() },
	}, {
		-- "Quick lesson now" at the very first desk (FirstVisit; Alan 2026-12-29): the flying only, then straight into a match. The Crash
		-- Course offered after that match goes on from here (its second half, with the chest).
		name = "Quick lesson", live = true, straightOn = "tipQuick", steps = { first(), fan(), whip(), boost(), home(ways) },
	}
end

return Crash
