-- The winners of a duel (Alan 2027-01-01: "we can take the tallest building that there is and we can shrink the player model ... make it really
-- cinematic. No spotlights"): the camera climbs the map's tallest building with a flat roof, and up there stand whoever won, small, doing their
-- emotes. Two winners: who did more stands in front, the other to their left and a little behind. Then the end card (DuelScreens).
-- The beats (Alan the same day: "there's no oomph ... no smashing of the camera ... it just ends abruptly"): the camera rushes up the building, they
-- drop onto the roof with a thud, a shake and paper scraps, the title slams in, each emote plays to its end (EMOTES, PARTNERS: the scene is as
-- long as they need) with a punch of the camera on its big moments, scraps fly, and the end card slams down over the roof, which stays alive
-- behind it, out of focus, until the duel goes on.
-- The emotes are the winners' moment's own (WinnersCutscene), on the same clock. That moment's winners look 140 studs tall and stand right at the
-- lens; here they look KID tall on the roof: `q` is how much bigger the emotes' own space is than the town, seen from where the camera holds.
-- The roof comes with the server's view (shared/SmallMaps `roof`). On this screen only.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Avatars = require(Root.Generated.Gameplay).avatar_display
local Rooms = require(Root.Shared.Rooms)
local Assets = require(Root.Shared.UIAssets)
local Cutscene = require(script.Parent.WinnersCutscene)
local WinnersSound = require(script.Parent.WinnersSound)
local Audio = require(script.Parent.Audio)
local Light = require(script.Parent.LightMode)
local PaperUI = require(script.Parent.PaperUI)
local PlanePhoto = require(script.Parent.PlanePhoto)
local ScreenFit = require(script.Parent.ScreenFit)
local dress = require(script.Parent.TornPaper).dress
local Roof = {}
local KID = 28 -- studs
Roof.KID = KID -- (and on the bell tower after a class match: WinnersCutscene)
local FOV, TILT = 50, math.rad(8)
local TALL, MID = 2.4, 0.78 -- the picture's height where they stand and its middle over the roof, in kids
local BOOKS_TALL, BOOKS_MID = 3.5, 1.1 -- the same for Book Kicker, whose kid needs the book stack: everybody else stands on the roof itself
local FRONT, BEHIND = Vector3.new(0.38, 0, 0.22), Vector3.new(-0.62, 0, -0.3) -- two: right and towards the camera, in kids
local CLIMB, SWAY = 1.7, math.rad(2.5) -- seconds up; how far round the camera drifts to each side while it holds
local DROP, HIGH = 0.3, 3.2 -- they fall onto the roof: seconds, from how many kids up
local WORDS = 2.8 -- seconds the names stay, from the landing
local RUSH = 82 -- the lens on the way up, degrees
-- Seconds after their light. covers: the emote takes the lens from here (a partner's is over by then, or the first one waits); done: it has been
-- seen whole; hits: its big moments, a punch of the camera each; lands: it ends on the lens, no scraps needed.
local EMOTES = {
	ToyPilot = { done = 9, hits = { 3, 4.5 } }, CameraFlick = { covers = 5.6, done = 7.3, lands = true }, BookKicker = { covers = 5.9, done = 7.4, hits = { 3.85 }, lands = true },
	Bubblegum = { covers = 9.8, done = 12.4, hits = { 2 }, lands = true }, Magician = { done = 10.3, hits = { 3.3, 8 } }, APlus = { covers = 7.7, done = 9, hits = { 2.2 }, lands = true },
	SkeetShoot = { done = 9.2, hits = { 2.85, 4.85 } }, FoldItUp = { done = 10.2 },
}
local PARTNERS = { GoodGame = 6.6, Nap = 5.4, NextOne = 7, SoClose = 6, SneakyToss = 8, SoreLoser = 8.5, TestFlight = 9.7, Doodler = 7.5 } -- (seconds after the FIRST one's light)
local SCRAPS = { Color3.fromRGB(240, 70, 60), Color3.fromRGB(255, 205, 40), Color3.fromRGB(60, 140, 255), Color3.fromRGB(90, 205, 90), Color3.fromRGB(250, 246, 236), Color3.fromRGB(180, 110, 235) }
local BAR = 0.085 -- the black strips over and under the picture, of its height
local V = Vector2.new
local now -- the scene that plays

local function ease(t) t = math.clamp(t, 0, 1); return t * t * (3 - 2 * t) end
local function turned(v, angle) return CFrame.Angles(0, angle, 0) * v end

-- Scraps of paper thrown from a point, in studs of the town: each flies, slows in the air and flutters down.
local function burst(s, from, count, speed, up)
	for _ = 1, count do
		local part = Instance.new("Part")
		local size = KID * (0.05 + 0.05 * math.random())
		part.Size, part.Color, part.Material = Vector3.new(size, size * 0.06, size * (0.5 + 0.5 * math.random())), SCRAPS[math.random(#SCRAPS)], Enum.Material.SmoothPlastic
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
		local round = math.random() * 2 * math.pi
		part.CFrame, part.Parent = CFrame.new(from), s.set
		table.insert(s.scraps, { part = part, at = from, v = (Vector3.new(math.cos(round), 0, math.sin(round)) * (0.4 + 0.6 * math.random()) + Vector3.yAxis * up * (0.5 + 0.5 * math.random())) * speed * KID,
			turn = CFrame.Angles(math.random() * 6, math.random() * 6, 0), spin = 4 + 8 * math.random(), born = os.clock(), life = 1.6 + 1.2 * math.random() })
	end
end
local function flutter(s, dt)
	for i = #s.scraps, 1, -1 do
		local scrap = s.scraps[i]
		local age = os.clock() - scrap.born
		if age > scrap.life then
			scrap.part:Destroy()
			table.remove(s.scraps, i)
		else
			scrap.v = scrap.v * math.exp(-2.2 * dt) - Vector3.yAxis * KID * 1.9 * dt
			scrap.at += scrap.v * dt
			scrap.part.CFrame = CFrame.new(scrap.at) * scrap.turn * CFrame.Angles(age * scrap.spin, age * scrap.spin * 0.6, 0)
			scrap.part.Transparency = math.clamp((age - scrap.life + 0.4) / 0.4, 0, 1)
		end
	end
end
Roof.burst, Roof.flutter = burst, flutter -- (LastShot throws the same scraps: `s` is { scraps = {}, set = a folder })
-- A knock for the camera: how hard (1: the landing) and how far the lens punches in (degrees).
local function knock(s, hard, punch) s.knock = { at = os.clock(), hard = hard, punch = punch } end
function Roof.jolt(k) -- this frame: how the camera is thrown, and degrees off the lens
	local u = os.clock() - k.at
	local left = math.exp(-u * 7)
	return CFrame.new(math.sin(u * 71) * 0.045 * KID * k.hard * left, math.cos(u * 83) * 0.06 * KID * k.hard * left, 0) * CFrame.Angles(0, 0, math.sin(u * 47) * math.rad(1.6) * k.hard * left),
		k.punch * math.min(u / 0.05, 1) * math.exp(-u * 5)
end
-- A soft shadow where somebody stands, unseen until they land (their own would fall at the lens, where they really are); and it goes where they
-- go: Book Kicker hops off the books.
function Roof.shade(s, at)
	local discs = {}
	for i = 1, 4 do
		local disc = Instance.new("Part")
		local wide = KID * (0.28 + i * 0.07)
		disc.Shape, disc.Size, disc.CFrame = Enum.PartType.Cylinder, Vector3.new(0.1, wide, wide), CFrame.new(at + Vector3.yAxis * (0.12 + i * 0.03)) * CFrame.Angles(0, 0, math.pi / 2)
		disc.Anchored, disc.CanCollide, disc.CanQuery, disc.CanTouch, disc.CastShadow = true, false, false, false, false
		disc.Color, disc.Material, disc.Transparency, disc.Parent = Color3.new(), Enum.Material.SmoothPlastic, 1, s.set
		discs[i] = disc
	end
	return discs
end
function Roof.follow(w, shot, q, floor)
	local body = w.shade and w.model:FindFirstChild("LowerTorso")
	if not body then return end
	local under = shot.Position + (body.Position - shot.Position) * w.scale / q
	for i, disc in w.shade do disc.CFrame = CFrame.new(under.X, floor + 0.12 + i * 0.03, under.Z) * CFrame.Angles(0, 0, math.pi / 2) end
end

-- The winners' planes, for the emotes that hold one: made here, as the ones in the map are swapped for fresh ones just as the scene starts. Called
-- while the last round's words are up: a skin that is a shape of its own needs up to three seconds to go on, and a shelf to stand on.
local planes, shelf = {}, Instance.new("Folder") -- (the shelf stands nowhere)
function Roof.ready(winners)
	for _, plane in planes do plane:Destroy() end
	planes = {}
	for _, winner in winners do
		local plane = winner.loadout and PlanePhoto.copy(winner.loadout, winner.skin)
		if plane then planes[winner.actorId], plane.Parent = plane, shelf end
	end
end

-- winners: { { actorId, displayName, loadout, skin }, ... }, who did more first. title: the words at the top. stage: { at, side, swing }, the map's `roof`. untilAt: the server's time it ends at the latest.
-- done(): called once, when it is over. False when it cannot play.
function Roof.play(winners, title, stage, seed, untilAt, done)
	Roof.stop()
	local TV, kit, camera = Cutscene.tv, Cutscene.kit, workspace.CurrentCamera
	TV.stop()
	local sources = {}
	for _, kid in Rooms.kids() do
		for place, one in winners do if kid:GetAttribute("PilotId") == one.actorId then sources[place] = kid end end
	end
	if Cutscene.now() or not sources[1] then return false end
	local roof = stage.at
	Cutscene.choose(winners, seed)
	local second = Cutscene.chosen[2]
	if winners[2] and (second == "SoreLoser" or second == "SoClose") and not Players:GetPlayerByUserId(tonumber(winners[2].actorId) or 0) then Cutscene.chosen[2] = "GoodGame" end -- (a bot who won too is not sad)
	local books = Cutscene.chosen[1] == "BookKicker"
	local tall, mid = books and BOOKS_TALL or TALL, books and BOOKS_MID or MID
	local q, distance = Avatars.standing_height_studs / KID, tall * KID / 2 / math.tan(math.rad(FOV / 2))
	local back, swing = turned(Vector3.zAxis, math.rad(stage.side)), math.rad(stage.swing)
	local look = (-back * math.cos(TILT) - Vector3.yAxis * math.sin(TILT)).Unit
	local right, aim = look:Cross(Vector3.yAxis).Unit, roof + Vector3.yAxis * mid * KID
	local eye = aim - look * distance
	local function holdAt(angle) return CFrame.lookAt(aim + turned(eye - aim, angle), aim) end

	-- The way up: round the building from low down, on the side where nothing stands in the way.
	local low, out = Vector3.new(0, roof.Y * 0.3 - eye.Y, 0), 1.35
	local function climbAt(a, swing)
		local flat = Vector3.new(eye.X - aim.X, 0, eye.Z - aim.Z) * (out + (1 - out) * a)
		return Vector3.new(aim.X, eye.Y, aim.Z) + turned(flat, -SWAY + swing * (1 - a)) + low * (1 - a)
	end
	local s = { names = table.clone(Cutscene.chosen), winners = {}, scraps = {}, cameraType = camera.CameraType, fov = camera.FieldOfView, home = camera.CFrame }
	for _, winner in winners do if not planes[winner.actorId] then Roof.ready(winners);break end end -- (told too late: a whole-shape skin may miss)
	function s.planeOf(actorId) return planes[actorId] end -- (WinnersCutscene's holdPlane)
	TV.state = s -- (the emotes ask it which one each does; TV.stop clears up)
	kit.roof = { winners = winners[2] and 2 or 1 } -- (A+ and Fold It Up show something else here than after a match)
	s.set = Instance.new("Folder")
	s.set.Name, s.set.Parent = "DuelRoof", workspace
	s.smear, s.blur = Instance.new("BlurEffect"), Instance.new("DepthOfFieldEffect")
	s.smear.Size, s.smear.Enabled, s.smear.Parent = 0, false, camera
	s.blur.NearIntensity, s.blur.FarIntensity, s.blur.Parent = 0, 0, camera
	local function stand(place, source, place3d, unseen)
		local spot = eye + (place3d - eye) * q
		local copy = TV.stand(s, place, source, back, (winners[place] or winners[1]).actorId, spot, unseen, not (books and place == 1))
		if copy then copy.roof, copy.shown = place3d, unseen and 1 or nil end
		if copy and not unseen then copy.shade = Roof.shade(s, place3d) end
		return copy
	end
	local function at(offset) return roof + (right * offset.X + back * offset.Z) * KID end
	local two = sources[2] ~= nil
	local top = stand(1, sources[1], two and at(FRONT) or roof)
	if not top then TV.stop();kit.roof = nil;s.blur:Destroy();return false end
	if two then two = stand(2, sources[2], at(BEHIND)) ~= nil end
	if s.names[1] == "SkeetShoot" then -- (its two throwers, unseen where nobody stands)
		for place = two and 3 or 2, 3 do stand(place, sources[1], at(Vector3.new(place == 2 and -1.4 or 1.4, 0, 0)), true) end
	end
	-- When: the partner drops first, then the one in front; the first one's light; with an emote that takes the lens before the partner is
	-- done, the first one waits `lead` seconds (the camera is on the partner meanwhile).
	local start, landed = os.clock(), { two and CLIMB + 0.35 or CLIMB, CLIMB }
	local mine, other = EMOTES[s.names[1]] or { done = 9 }, two and (PARTNERS[s.names[2]] or 7) or 0
	local lead = two and mine.covers and math.max(0, other - mine.covers) or 0
	local lightAt = landed[1] + (two and 0.85 or 0.3)
	local over = lightAt + math.max(lead + mine.done, other)
	s.seen = math.max(lead + (mine.covers or mine.done), other) -- (Doodler fits its drawing into it: kit.seenFor)
	s.arrived = start + lightAt + lead - kit.clock.light
	kit.clock.begin(s, top, 1, s.arrived)
	-- What the partner's emote takes for the first one's: the same, `lead` seconds ahead.
	local ahead = setmetatable({}, { __index = top })
	local seenBy = { ahead, s.winners[2], s.winners[3] }
	Audio.play("pilotWhoosh")

	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder, gui.ScreenInsets = "DuelRoof", true, false, 8, Enum.ScreenInsets.None
	local bars = {}
	for i = 0, 1 do
		local bar = Instance.new("Frame")
		bar.BackgroundColor3, bar.BorderSizePixel, bar.AnchorPoint, bar.Position, bar.Parent = Color3.new(), 0, V(0, i), UDim2.fromScale(0, i), gui
		bars[i + 1] = bar
	end
	-- A slip of paper with one line of words, its top or bottom middle at a place.
	local function slip(name, paper, turn, w, h, words, size, anchor)
		local frame = Instance.new("Frame")
		frame.Name, frame.BackgroundTransparency, frame.Size, frame.AnchorPoint, frame.Visible, frame.Parent = name, 1, UDim2.fromOffset(w, h), anchor, false, gui
		dress(frame, paper, turn)
		local label = PaperUI.loud(PaperUI.words(frame, "Words", words, w * 0.08, 0, w * 0.84, h, size))
		label.TextXAlignment, label.ZIndex = Enum.TextXAlignment.Center, 3
		PaperUI.fitWords(label, w * 0.8)
		local scale = Instance.new("UIScale")
		scale.Parent = frame
		return { frame = frame, scale = scale }
	end
	local words = slip("Title", "goldBoard", 1, 620, 150, title, 92, V(0.5, 0))
	words.frame.Position = UDim2.fromScale(0.5, BAR + 0.02)
	local tags = {}
	for place in s.winners do
		if winners[place] and two then tags[place] = slip("Name" .. place, place == 1 and "row" or "paleBlue", place, 330, 84, winners[place].displayName, 48, V(0.5, 0)) end
	end
	local skip = PaperUI.button(gui, "Skip", Assets.deskMenu.stripBlue, "Skip", 0, 0, 230, 104, -1, function() if now == s then Roof.finish() end end, 56)
	skip.AnchorPoint, skip.Position = V(1, 1), UDim2.new(1, -28, 1, -22)
	local skipScale = Instance.new("UIScale")
	skipScale.Parent = skip
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	now = s
	s.done, s.gui = done, gui
	s.stopSound = WinnersSound.play(WinnersSound.TRACKS[WinnersSound.pick()], over)
	Root:SetAttribute("WinnersMoment", true)
	Root:SetAttribute("Cutscene", true)
	Light.scene(true)
	local height = Avatars.standing_height_studs
	local hits = table.clone(mine.hits or {})
	local thuds, flourished = 0, mine.lands == true
	RunService:BindToRenderStep("DuelRoof", Enum.RenderPriority.Camera.Value + 4, function(dt)
		local since = os.clock() - start
		local t = os.clock() - s.arrived -- the emotes' clock
		if not s.over and (workspace:GetServerTimeNow() >= untilAt or since >= over) then Roof.finish() end
		if now ~= s then return end
		local steady
		local near = 0 -- how close in on the partner, degrees of the lens
		if since < CLIMB then
			local a = 1 - (1 - since / CLIMB) ^ 2.6 -- (a rush that brakes hard at the top)
			steady = CFrame.lookAt(climbAt(a, swing), (roof - Vector3.yAxis * roof.Y * 0.35):Lerp(aim, a)) * CFrame.Angles(0, 0, math.rad(9) * (1 - a) * math.sign(swing))
		else
			steady = holdAt(SWAY * (2 * ease((since - CLIMB) / math.max(over - CLIMB, 1)) - 1))
			if lead > 1 then -- on the partner while the first one waits, and back with a snap
				local on = ease((since - lightAt + 0.2) / 0.5) * (1 - ease((since - lightAt - lead + 0.25) / 0.25))
				local to = s.winners[2].roof + Vector3.yAxis * KID * 0.62
				steady, near = steady:Lerp(CFrame.lookAt(steady.Position, aim:Lerp(to, 0.9)), on), 13 * on
			end
		end
		-- The big moments: both landings, the emote's own, the scraps at the end.
		while thuds < (two and 2 or 1) and since >= landed[two and 2 - thuds or 1] do
			local place = two and 2 - thuds or 1
			thuds += 1
			burst(s, s.winners[place].roof + Vector3.yAxis * 2, place == 1 and 34 or 16, place == 1 and 1.9 or 1.3, 0.9)
			knock(s, place == 1 and 1 or 0.55, place == 1 and 9 or 4)
			Audio.play("kickThud", nil, nil, nil, place == 1 and 0.75 or 1.1)
			if place == 1 then Audio.play("comboSlam", nil, nil, nil, 0.8) end
		end
		if hits[1] and since >= lightAt + lead + hits[1] then
			table.remove(hits, 1)
			knock(s, 0.3, 5)
		end
		if not flourished and since >= over - 1 then
			flourished = true
			for side = -1, 1, 2 do burst(s, roof + right * side * KID * 1.5 - back * KID * 0.3, 26, 2.1, 2) end
			knock(s, 0.45, 7)
			Audio.play("pop", nil, nil, nil, 0.8)
			Audio.play("coinBurst")
		end
		flutter(s, dt)
		local shot = kit.clock.shaken(s, steady, t, KID) -- (the camera moves in the town's own studs)
		local fov = s.extra and s.extra.made.fov and s.extra.made.fov(s.extra.st, t - s.extraAt) or FOV
		if since < CLIMB then fov = FOV + (RUSH - FOV) * (1 - ease(since / CLIMB)) end
		fov -= near
		if s.knock then
			local jolt, punch = Roof.jolt(s.knock)
			shot, fov = shot * jolt, fov - punch
		end
		ahead.since = t + lead - kit.clock.light
		for place, w in s.winners do
			local lit = t + (place == 1 and 0 or lead) - kit.clock.light + (place - 1) * kit.clock.turn
			if lit >= 0 and not w.lit then
				w.lit = true
				if w.held then w.emote:AdjustSpeed(w.magic and kit.clock.magic or 1) else w.emote:Play(0.3) end
			end
			-- where the small one at the lens covers the one on the roof, whatever the camera does
			local fallen = math.clamp((since - (landed[place] or 0)) / DROP + 1, 0, 1)
			w.shift = shot.Position + (w.roof + Vector3.yAxis * HIGH * KID * (1 - fallen * fallen) - shot.Position) * q / w.scale - w.spot
			if not w.shown then -- (behind the lens until they come down)
				if fallen >= 1 then
					w.shown = 1
					for _, disc in w.shade do disc.Transparency = 0.87 end
				elseif fallen <= 0 then w.shift = shot.Position - shot.LookVector * 200 - w.spot end
			end
			w.world:PivotTo(CFrame.new(w.spot + w.shift))
			Roof.follow(w, shot, q, roof.Y)
			if fallen >= 1 or fallen > 0 and not w.flick then kit.clock.step(w, lit, shot, steady, height, fov) end -- (Camera Flick's plane is placed by the camera: not before its kid is there)
			w.since = lit
		end
		for place, w in s.winners do
			if w.extra and w.extra.made.step then w.extra.made.step(w.extra.st, w.since, shot, steady, place == 1 and s.winners or seenBy, fov) end
		end
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame, camera.FieldOfView = shot, fov
		local soft = kit.clock.soft(s, t)
		local veil = s.over and 20 * ease((os.clock() - s.over) / 0.3) or since < CLIMB and 7 * (1 - ease(since / CLIMB)) or 0 -- (behind the card; rushing up)
		s.smear.Size, s.smear.Enabled = math.max(soft * camera.ViewportSize.Y, veil), soft > 0 or veil > 0.1
		s.blur.FocusDistance, s.blur.InFocusRadius = distance * q / top.scale, math.max(8, distance * q / top.scale * 0.6)
		s.blur.FarIntensity = 0.12 * ease((since - CLIMB + 1) / 1)
		if s.over then gui.Enabled = false;return end

		-- The words: pixels of a 1080-tall screen, never smaller on a phone than the duel's other slips.
		local unit = ScreenFit.scale(0.34) * (ScreenFit.kind() == "pc" and 0.8 or 1)
		for _, bar in bars do bar.Size = UDim2.fromScale(1, BAR * ease(since / 0.6)) end
		skipScale.Scale = unit
		-- The title slams in as they land, big to small, and the names pop up after it.
		local u = since - landed[1]
		local leaves = math.clamp((WORDS - u) / 0.15, 0, 1)
		local slam = math.clamp(u / 0.14, 0, 1)
		words.frame.Visible, words.scale.Scale = u > 0 and leaves > 0, unit * (2.6 - 1.6 * slam * slam + 0.1 * math.sin(math.clamp((u - 0.14) / 0.2, 0, 1) * math.pi)) * math.max(leaves, 0.05)
		words.frame.Rotation = -2 - 10 * (1 - slam)
		for place, tag in tags do
			local v = math.clamp((u - 0.25 - place * 0.12) / 0.2, 0, 1)
			if v > 0 and not tag.heard then tag.heard = true;Audio.play("pop") end
			tag.frame.Visible, tag.scale.Scale = v > 0 and leaves > 0, unit * math.max(v * (1 + 0.5 * (1 - v)) * leaves, 0.05)
		end
		for place, tag in tags do
			local point = camera:WorldToViewportPoint(s.winners[place].roof)
			local half = 165 * unit + 8
			tag.frame.Position = UDim2.fromOffset(math.clamp(point.X, half, gui.AbsoluteSize.X - half), math.min(point.Y + 10 * unit, gui.AbsoluteSize.Y * (1 - BAR) - 90 * unit))
		end
	end)
	return true
end

-- The emotes are over (or skipped): the card comes, and the roof stays alive behind it until Roof.stop.
function Roof.finish()
	local s = now
	if not s or s.over then return end
	s.over = os.clock()
	task.delay(0.14, function() if now == s then knock(s, 0.8, 0) end end) -- (as the card lands)
	s.done()
end

-- The duel goes on, or is gone.
function Roof.stop()
	local s = now
	if not s then return end
	now = nil
	RunService:UnbindFromRenderStep("DuelRoof")
	s.stopSound()
	s.gui:Destroy()
	s.blur:Destroy()
	Roof.ready({})
	Cutscene.kit.roof = nil
	Cutscene.tv.stop()
	Light.scene(false)
	Root:SetAttribute("Cutscene", false)
	Root:SetAttribute("WinnersMoment", nil)
end

return Roof
