-- The blimp wins (Alan 2027-01-02, his yes to the five beats: docs/decisions/2027-01-02-the-modes-after-the-playtest.md). Nobody brought it down:
-- 30 s before the end its motors get louder and the room darkens; at zero all its guns fire and every flying plane comes down
-- (server/BlimpFlight finale, seen by each pilot round their own plane); then the camera swings low as it comes through the falling paper, the words
-- slam down, and it flies off over the town. The camera stays with it behind the report card. On this screen only; where it flies is
-- BlimpBody.wonPose, by the clock.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local N = require(Root.Shared.BlimpRules).NUMBERS
local DayState = require(script.Parent.DayState)
local Audio = require(script.Parent.Audio)
local BlimpWorld = require(script.Parent.BlimpWorld)
local DuelRoof = require(script.Parent.DuelRoof)
local LastShot = require(script.Parent.LastShot)
local Light = require(script.Parent.LightMode)
local LightsOut = require(script.Parent.LightsOut)
local PlaneDeaths = require(script.Parent.PlaneDeaths)
local ScreenFit = require(script.Parent.ScreenFit)
local BlimpWins = {}
local V = Vector3.new

local WARN = 30 -- seconds before the end the room begins to darken
local DARK, DARKEST = 0.55, 0.7 -- shares of LightsOut's night: at the end, and in the scene
local CUT, AT_DESK = 1.9, 0.25 -- seconds after the end: from your own plane to the low camera (at once for somebody who isn't flying)
local SWOOP = 3 -- seconds it takes down to the floor
local LATEST = 6 -- joined or out of a menu later than this: no scene
-- The low camera, by the desks at the room's east end, and where it swings down from: nothing stands between it and the blimp all the way
-- (rays in Studio, 2027-01-02), and the whole town is behind.
local STAND, HIGH = V(1050, 60, 400), V(960, 290, 330)
local FOV, WIDE = 46, 64
local SLAM = 6.2 -- the words
local BAR = 0.085
local PAPERS, LOW_PAPERS = 90, 30 -- scraps in the air round the low camera
local WRECKS, LOW_WRECKS = 9, 4 -- planes seen coming down there
local FALL = 62 -- studs a second
local COLOURS = { Color3.fromRGB(246, 243, 230), Color3.fromRGB(226, 60, 50), Color3.fromRGB(50, 110, 225), Color3.fromRGB(255, 205, 40), Color3.fromRGB(246, 243, 230), Color3.fromRGB(70, 190, 80) }

local now, loop, tint

local function ease(t) t = math.clamp(t, 0, 1); return t * t * (3 - 2 * t) end

-- THE LAST 30 SECONDS: the dark and the motors ------------------------------------------------------------------------------------------------

local function dark(k)
	if k <= 0 then
		if tint then tint:Destroy(); tint = nil; LightsOut.restore() end
		return
	end
	if not tint then
		tint = Instance.new("ColorCorrectionEffect")
		tint.Name, tint.Parent = "BlimpDark", game:GetService("Lighting")
	end
	tint.TintColor = Color3.new(1, 1, 1):Lerp(LightsOut.TINT, k)
	LightsOut.dim(k)
end

-- It has won, and for how long (seconds), or nil.
local function wonFor(view) return view and view.mode == "BLIMP" and not view.burstAt and view.phase ~= "FIGHT" and workspace:GetServerTimeNow() - view.startedAt - N.endAt or nil end

local function tick()
	local view = DayState.view
	local u = wonFor(view)
	local left = not view.burstAt and (u and -u or view.startedAt + N.endAt - workspace:GetServerTimeNow())
	local near = left and math.clamp(1 - left / WARN, 0, 1) or 0
	BlimpWorld.motor(0.3 + 0.7 * near * near)
	if near <= 0 or not Players.LocalPlayer:GetAttribute("InMatch") or Root:GetAttribute("HangarBreak") then dark(0); return end
	dark(DARK * ease(near) + (u and (DARKEST - DARK) * ease(u / 2) or 0))
end

-- THE SCENE ------------------------------------------------------------------------------------------------------------------------------

local function stop()
	local s = now
	if not s then return end
	now = nil
	RunService:UnbindFromRenderStep("BlimpWins")
	s.gui:Destroy()
	s.set:Destroy()
	local camera = workspace.CurrentCamera
	camera.CameraType, camera.FieldOfView = Enum.CameraType.Scriptable, s.fov
	if not s.told then Root:SetAttribute("Cutscene", false) end
end
-- The report card is up: the words go, the camera stays behind it.
local function tell(s)
	if s.told then return end
	s.told = true
	s.gui.Enabled = false
	Root:SetAttribute("Cutscene", false)
end

-- A copy of one plane, to come down by the low camera: its parts and their places about its middle.
local function wreck(s, model, i)
	local body = model:FindFirstChild("Root")
	if not body then return end
	local each = { parts = PlaneDeaths.pieces(model, s.set), rels = {}, at = s.cut + 0.3 + i * 0.42, spin = V(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 7 }
	for k, part in each.parts do each.rels[k], part.CFrame, part.CastShadow = body.CFrame:ToObjectSpace(part.CFrame), CFrame.new(0, -900, 0), false end
	-- To both sides of the line from the camera to the blimp as it comes.
	local way = (V(752, 0, 120) - STAND) * V(1, 0, 1)
	each.spot = STAND + way.Unit * (55 + 30 * (i % 4)) + way.Unit:Cross(Vector3.yAxis) * ((i % 2 == 0 and 1 or -1) * (14 + 11 * (i % 3)))
	table.insert(s.wrecks, each)
end

local function play(start)
	local low, camera = Light.on(), workspace.CurrentCamera
	local mine = workspace.Planes:FindFirstChild(tostring(Players.LocalPlayer.UserId))
	local cut = mine and mine:GetAttribute("State") == "FLYING" and CUT or AT_DESK
	local s = { cut = cut, scraps = {}, papers = {}, wrecks = {}, set = Instance.new("Folder"), fov = camera.FieldOfView }
	s.set.Name, s.set.Parent = "BlimpWins", workspace
	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder, gui.ScreenInsets = "BlimpWins", true, false, 8, Enum.ScreenInsets.None
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local bars = {}
	for i = 0, 1 do
		local bar = Instance.new("Frame")
		bar.BackgroundColor3, bar.BorderSizePixel, bar.AnchorPoint, bar.Position, bar.Size, bar.Parent = Color3.new(), 0, Vector2.new(0, i), UDim2.fromScale(0, i), UDim2.new(), gui
		bars[i + 1] = bar
	end
	local title = LastShot.slip(gui, "Title", "red", 1, 760, 190, "THE BLIMP WINS!", 104)
	local tag = LastShot.slip(gui, "Tag", "row", 2, 460, 100, "Nobody brought it down", 50)
	title.frame.Position, tag.frame.Position = UDim2.fromScale(0.5, 1 - BAR - 0.24), UDim2.fromScale(0.5, 1 - BAR - 0.08)
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	s.gui, now = gui, s
	Root:SetAttribute("Cutscene", true)
	for i = 1, low and LOW_PAPERS or PAPERS do
		local part, size = Instance.new("Part"), 1.6 + 2.6 * math.random()
		part.Size, part.Color, part.Material = V(size, 0.12, size * (0.5 + 0.5 * math.random())), COLOURS[i % #COLOURS + 1], Enum.Material.SmoothPlastic
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow, part.CFrame, part.Parent = true, false, false, false, false, CFrame.new(0, -900, 0), s.set
		local round, far = math.random() * 2 * math.pi, 18 + 150 * math.random()
		s.papers[i] = { part = part, x = STAND.X + math.cos(round) * far, z = STAND.Z + math.sin(round) * far, drop = 16 + 16 * math.random(), from = 220 * math.random(), phase = math.random() * 6, turn = 1 + 3 * math.random() }
	end
	local models, copied = {}, 0
	for _, model in workspace.Planes:GetChildren() do if model:GetAttribute("State") ~= "DESTROYED" and #models < (low and LOW_WRECKS or WRECKS) then table.insert(models, model) end end
	local slammed, named, hidden = false, false, false
	local parts, places = {}, {}
	RunService:BindToRenderStep("BlimpWins", Enum.RenderPriority.Camera.Value + 6, function(dt)
		if now ~= s then return end
		if Root:GetAttribute("OverlayOpen") or Root:GetAttribute("HangarBreak") or not Players.LocalPlayer:GetAttribute("InMatch") then stop(); return end
		local hull = BlimpWorld.place()
		if not hull then stop(); return end
		local u = workspace:GetServerTimeNow() - start
		if copied < #models then copied += 1; wreck(s, models[copied], copied) end -- (one a frame)
		camera.CameraType = Enum.CameraType.Scriptable
		local hard = 0.5 * math.clamp(u, 0, 1)
		if u >= cut then
			if not hidden then hidden = true; Audio.play("blimp_drum"); Audio.play("pilotWhoosh") end
			local k = ease((u - cut) / SWOOP)
			local at = HIGH:Lerp(STAND, k)
			-- It is watched a little ahead of its middle as it comes, and its middle as it goes.
			camera.CFrame = CFrame.lookAt(at, hull * V(0, -45, -60 * (1 - ease((u - 6) / 3))))
			camera.FieldOfView = WIDE + (FOV - WIDE) * ease((u - 7.5) / 4)
			hard = 0.7 * math.exp(-(hull.Position - at).Magnitude / 400) -- (its motors, as it comes over)
		end
		local v = u - SLAM
		if v > 0 then
			if not slammed then
				slammed = true
				Audio.play("aPlusSlap");Audio.play("comboSlam", nil, nil, nil, 0.7);Audio.play("blimp_drum")
				DuelRoof.burst(s, camera.CFrame * V(0, -16, -70), low and 10 or 30, 1.4, 1)
			end
			hard += 2 * math.exp(-v * 6)
			camera.FieldOfView -= 7 * math.exp(-v * 5)
		end
		camera.CFrame *= CFrame.new(math.sin(u * 61) * 0.5 * hard, math.cos(u * 73) * 0.6 * hard, 0) * CFrame.Angles(0, 0, math.sin(u * 47) * math.rad(0.6) * hard)
		DuelRoof.flutter(s, dt)
		table.clear(parts);table.clear(places)
		if u >= cut then
			for _, each in s.papers do
				local y = 224 - (each.from + u * each.drop) % 220
				table.insert(parts, each.part)
				table.insert(places, CFrame.new(each.x + math.sin(u * 1.3 + each.phase) * 7, y, each.z + math.cos(u * 1.1 + each.phase) * 7) * CFrame.Angles(u * each.turn + each.phase, each.phase, u * each.turn * 0.7))
			end
			for _, each in s.wrecks do
				local t = u - each.at
				if t <= 0 then continue end
				local y = math.max(250 - FALL * t, 5)
				local turning = math.min(t, 245 / FALL)
				local cf = CFrame.new(each.spot + V(math.sin(t * 2) * 6, y - STAND.Y, 0)) * CFrame.Angles(each.spin.X * turning, each.spin.Y * turning, each.spin.Z * turning)
				for k, part in each.parts do table.insert(parts, part); table.insert(places, cf * each.rels[k]) end
			end
			workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
		end
		if s.told then return end
		local unit = ScreenFit.scale(0.34) * (ScreenFit.kind() == "pc" and 0.8 or 1)
		for _, bar in bars do bar.Size = UDim2.fromScale(1, BAR * ease(u / 0.6)) end
		local slam = math.clamp(v / 0.14, 0, 1)
		title.frame.Visible, title.scale.Scale = v > 0, unit * (2.6 - 1.6 * slam * slam + 0.1 * math.sin(math.clamp((v - 0.14) / 0.2, 0, 1) * math.pi))
		title.frame.Rotation = -2 - 10 * (1 - slam)
		local w = math.clamp((v - 0.6) / 0.2, 0, 1)
		if w > 0 and not named then named = true; Audio.play("pop") end
		tag.frame.Visible, tag.scale.Scale = w > 0, unit * math.max(w * (1 + 0.5 * (1 - w)), 0.05)
	end)
end

local function heard()
	local view = DayState.view
	if not view or view.mode ~= "BLIMP" then
		if loop then loop:Disconnect(); loop = nil; dark(0) end
		stop()
		return
	end
	if not loop then
		local clock = 0
		loop = RunService.Heartbeat:Connect(function(dt)
			clock += dt
			if clock >= 0.1 then clock = 0; tick() end
		end)
	end
	local u = wonFor(view)
	if now then
		if not u then stop() elseif view.phase == "OVER" then tell(now) end
	elseif u and view.phase == "WON" and u < LATEST and Players.LocalPlayer:GetAttribute("InMatch") and not Root:GetAttribute("OverlayOpen") then
		play(view.startedAt + N.endAt)
	end
end

function BlimpWins.start()
	DayState.changed.Event:Connect(heard)
	heard()
end

return BlimpWins
