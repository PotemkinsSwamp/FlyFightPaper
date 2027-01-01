-- The winners of a duel (Alan 2027-01-01: "we can take the tallest building that there is and we can shrink the player model ... make it really
-- cinematic. No spotlights"): the camera climbs the map's tallest building with a flat roof, and up there stand whoever won, small, doing their
-- emotes. Two winners: who did more stands in front, the other to their left and a little behind. Then the end card (DuelScreens).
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
local Light = require(script.Parent.LightMode)
local PaperUI = require(script.Parent.PaperUI)
local ScreenFit = require(script.Parent.ScreenFit)
local dress = require(script.Parent.TornPaper).dress
local Roof = {}
local KID = 28 -- studs
local FOV, TILT = 50, math.rad(8)
local TALL, MID = 2.7, 0.8 -- the picture's height where they stand and its middle over the roof, in kids
local BOOKS_TALL, BOOKS_MID = 3.5, 1.1 -- the same for Book Kicker, whose kid needs the book stack: everybody else stands on the roof itself
local FRONT, BEHIND = Vector3.new(0.38, 0, 0.22), Vector3.new(-0.62, 0, -0.3) -- two: right and towards the camera, in kids
local CLIMB, SWAY = 3, math.rad(1.6) -- seconds up; how far round the camera drifts to each side while it holds
local WORDS = { 2.2, 5.4 } -- seconds the names stay
local BAR = 0.085 -- the black strips over and under the picture, of its height
local V = Vector2.new
local now -- the scene that plays

local function ease(t) t = math.clamp(t, 0, 1); return t * t * (3 - 2 * t) end
local function turned(v, angle) return CFrame.Angles(0, angle, 0) * v end

-- winners: { { actorId, displayName }, ... }, who did more first. title: the words at the top. stage: { at, side, swing }, the map's `roof`. untilAt: the server's time it ends at the latest.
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
	local roof, params = stage.at, RaycastParams.new()
	params.FilterDescendantsInstances, params.FilterType = Rooms.solid(), Enum.RaycastFilterType.Include
	Cutscene.choose(winners, seed)
	if winners[2] and not Players:GetPlayerByUserId(tonumber(winners[2].actorId) or 0) then Cutscene.chosen[2] = "GoodGame" end -- (a bot who won too: no Sore Loser)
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
	local s = { names = table.clone(Cutscene.chosen), winners = {}, cameraType = camera.CameraType, fov = camera.FieldOfView, home = camera.CFrame }
	TV.state = s -- (the emotes ask it which one each does; TV.stop clears up)
	s.set = Instance.new("Folder")
	s.set.Name, s.set.Parent = "DuelRoof", workspace
	s.smear, s.blur = Instance.new("BlurEffect"), Instance.new("DepthOfFieldEffect")
	s.smear.Size, s.smear.Enabled, s.smear.Parent = 0, false, camera
	s.blur.NearIntensity, s.blur.FarIntensity, s.blur.Parent = 0, 0, camera
	local function stand(place, source, place3d, unseen)
		local spot = eye + (place3d - eye) * q
		local copy = TV.stand(s, place, source, back, winners[place] and winners[place].actorId or "", spot, unseen, not (books and place == 1))
		if copy then copy.roof, copy.shown = place3d, unseen and 1 or nil end
		if copy and not unseen then -- a soft shadow where they stand (their own would fall at the lens, where they really are)
			copy.shade = {}
			for i = 1, 4 do
				local disc = Instance.new("Part")
				local wide = KID * (0.28 + i * 0.07)
				disc.Shape, disc.Size, disc.CFrame = Enum.PartType.Cylinder, Vector3.new(0.1, wide, wide), CFrame.new(place3d + Vector3.yAxis * (0.12 + i * 0.03)) * CFrame.Angles(0, 0, math.pi / 2)
				disc.Anchored, disc.CanCollide, disc.CanQuery, disc.CanTouch, disc.CastShadow = true, false, false, false, false
				disc.Color, disc.Material, disc.Transparency, disc.Parent = Color3.new(), Enum.Material.SmoothPlastic, 1, s.set
				copy.shade[i] = disc
			end
		end
		return copy
	end
	local function at(offset) return roof + (right * offset.X + back * offset.Z) * KID end
	local two = sources[2] ~= nil
	local top = stand(1, sources[1], two and at(FRONT) or roof)
	if not top then TV.stop();s.blur:Destroy();return false end
	if two then two = stand(2, sources[2], at(BEHIND)) ~= nil end
	if s.names[1] == "SkeetShoot" then -- (its two throwers, unseen where nobody stands)
		for place = two and 3 or 2, 3 do stand(place, sources[1], at(Vector3.new(place == 2 and -1.4 or 1.4, 0, 0)), true) end
	end
	local start = os.clock()
	s.arrived = start + CLIMB + 0.2 - kit.clock.light
	kit.clock.begin(s, top, 1, s.arrived)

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
	local skip = PaperUI.button(gui, "Skip", Assets.deskMenu.stripBlue, "Skip", 0, 0, 230, 104, -1, function() if now == s then Roof.stop(true) end end, 56)
	skip.AnchorPoint, skip.Position = V(1, 1), UDim2.new(1, -28, 1, -22)
	local skipScale = Instance.new("UIScale")
	skipScale.Parent = skip
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	now = s
	s.done, s.gui = done, gui
	s.stopSound = WinnersSound.play(WinnersSound.TRACKS[WinnersSound.pick()], true)
	Root:SetAttribute("WinnersMoment", true)
	Root:SetAttribute("Cutscene", true)
	Light.scene(true)
	local height = Avatars.standing_height_studs
	RunService:BindToRenderStep("DuelRoof", Enum.RenderPriority.Camera.Value + 4, function()
		local since = os.clock() - start
		local t = os.clock() - s.arrived -- the emotes' clock
		if workspace:GetServerTimeNow() >= untilAt or t >= kit.clock.leave(s) then Roof.stop(true);return end
		local steady
		if since < CLIMB then
			local a = ease(since / CLIMB)
			steady = CFrame.lookAt(climbAt(a, swing), (roof - Vector3.yAxis * roof.Y * 0.35):Lerp(aim, a))
		else steady = holdAt(SWAY * (2 * math.clamp((since - CLIMB) / 8, 0, 1) - 1)) end
		local shot = kit.clock.shaken(s, steady, t, height)
		local fov = s.extra and s.extra.made.fov and s.extra.made.fov(s.extra.st, t - s.extraAt) or FOV
		for place, w in s.winners do
			local lit = t - kit.clock.light + (place - 1) * kit.clock.turn
			if lit >= 0 and not w.lit then
				w.lit = true
				if w.held then w.emote:AdjustSpeed(w.magic and kit.clock.magic or 1) else w.emote:Play(0.3) end
			end
			-- where the small one at the lens covers the one on the roof, whatever the camera does
			w.shift = shot.Position + (w.roof - shot.Position) * q / w.scale - w.spot
			if not w.shown then -- (the building is in front of them on the way up: behind the lens until their place is in sight)
				local to = w.roof + Vector3.yAxis * KID * 0.3
				if since >= CLIMB or Rooms.raycast(shot.Position, (to - shot.Position) * 0.98, params) == nil then
					w.shown = 1
					for _, disc in w.shade do disc.Transparency = 0.87 end
				else w.shift = shot.Position - shot.LookVector * 200 - w.spot end
			end
			w.world:PivotTo(CFrame.new(w.spot + w.shift))
			kit.clock.step(w, lit, shot, steady, height, fov)
			w.since = lit
		end
		for _, w in s.winners do
			if w.extra and w.extra.made.step then w.extra.made.step(w.extra.st, w.since, shot, steady, s.winners, fov) end
		end
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame, camera.FieldOfView = shot, fov
		local soft = kit.clock.soft(s, t)
		s.smear.Size, s.smear.Enabled = soft * camera.ViewportSize.Y, soft > 0
		s.blur.FocusDistance, s.blur.InFocusRadius = distance * q / top.scale, math.max(8, distance * q / top.scale * 0.6)
		s.blur.FarIntensity = 0.12 * ease((since - CLIMB + 1) / 1)

		-- The words: pixels of a 1080-tall screen, never smaller on a phone than the duel's other slips.
		local unit = ScreenFit.scale(0.34) * (ScreenFit.kind() == "pc" and 0.8 or 1)
		for _, bar in bars do bar.Size = UDim2.fromScale(1, BAR * ease(since / 0.6)) end
		skipScale.Scale = unit
		local shown = math.min((since - WORDS[1]) / 0.25, (WORDS[2] - since) / 0.2)
		for _, piece in { words, tags[1], tags[2] } do
			piece.frame.Visible, piece.scale.Scale = shown > 0, unit * math.clamp(shown, 0.05, 1)
		end
		for place, tag in tags do
			local point = camera:WorldToViewportPoint(s.winners[place].roof)
			local half = 165 * unit + 8
			tag.frame.Position = UDim2.fromOffset(math.clamp(point.X, half, gui.AbsoluteSize.X - half), math.min(point.Y + 10 * unit, gui.AbsoluteSize.Y * (1 - BAR) - 90 * unit))
		end
	end)
	return true
end

-- over: it came to its end (or was skipped), so the card may come; else the duel is gone.
function Roof.stop(over)
	local s = now
	if not s then return end
	now = nil
	RunService:UnbindFromRenderStep("DuelRoof")
	s.stopSound()
	s.gui:Destroy()
	s.blur:Destroy()
	Cutscene.tv.stop()
	Light.scene(false)
	Root:SetAttribute("Cutscene", false)
	Root:SetAttribute("WinnersMoment", nil)
	if over and s.done then s.done() end
end

return Roof
