-- Last Plane Flying, out and waiting (docs/plan/COME-BACK-TOMORROW-PLAN.md "Last Plane Flying"; picture
-- .planning/beta-05/25-fri-waiting-box.jpg). The server gives you your character in the glass box above the ceiling
-- (server/WaitingBox); this is your screen there: Roblox's own walking and camera, no ceiling under your feet, the
-- planes marked, Watch (WatchPilot). Whoever still flies sees neither the box nor the people in it.
-- The Root attribute InBox (this client only) is on while you are in it: chase camera and flying screen step aside.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local DayState = require(script.Parent.DayState)
local Light = require(script.Parent.LightMode)
local Touch = require(script.Parent.TouchControls)
local WatchPilot = require(script.Parent.WatchPilot)
local GlassBox = {}
local HIGH = 700 -- above this your character is in the box (the ceiling is at 620, the box's floor at 790)
local ZOOM, NEAR, FAR, FOV = 60, 15, 110, 70 -- the camera in the box: studs behind you to start, and how close and far it goes
local ORANGE = Color3.fromRGB(255, 120, 80)
local TAG_FAR = 5000 -- a plane's name from up there (FlightService makes it for 800)

local player = Players.LocalPlayer
local controls
local PAINT = Color3.fromRGB(214, 196, 168) -- the room's own walls
local walls
local gui, pilot, inside, watching, saved, boxView, clock
local hidden, tags, outlines = {}, {}, {} -- the ceiling's pieces as they were; name tags as they were; outlines made here

local function walk(on)
	if not controls then return end
	if on then controls:Enable() else controls:Disable() end
end

local function see(item, amount)
	if (item:IsA("BasePart") or item:IsA("Decal")) and item.LocalTransparencyModifier ~= amount then item.LocalTransparencyModifier = amount end
end

-- The box and the others in it: there for who is in it, not drawn for who flies.
local function veil()
	local amount, low = if inside then 0 else 1, Light.on()
	local box = workspace:FindFirstChild("WaitingBox")
	for _, part in box and box:GetChildren() or {} do
		see(part, amount)
		local shine = part:GetAttribute("Shine")
		if shine then part.Reflectance = if low then 0 else shine end
	end
	for _, other in Players:GetPlayers() do
		local character = other ~= player and other.Character
		if not character then continue end
		for _, item in character:GetDescendants() do see(item, amount) end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then humanoid.DisplayDistanceType = if inside then Enum.HumanoidDisplayDistanceType.Viewer else Enum.HumanoidDisplayDistanceType.None end
	end
end

-- You look down through the glass floor: no ceiling and no ducts on this screen. Again and again, for pieces that stream in.
local function openCeiling()
	local ducts = workspace.Arena:FindFirstChild("Ducts")
	for _, item in ducts and ducts:GetDescendants() or {} do
		if (item:IsA("BasePart") or item:IsA("Decal")) and item.LocalTransparencyModifier < 1 then
			hidden[item] = item.LocalTransparencyModifier
			item.LocalTransparencyModifier = 1
		end
	end
end

-- The room's walls go on up while you're above them: over them you'd see the practice rooms next door.
local function raise()
	walls = Instance.new("Folder")
	walls.Name = "BoxWalls"
	for _, way in { -1, 1 } do
		for _, half in { -700, 700 } do
			for _, at in { { Vector3.new(half, 1100, way * 1101), Vector3.new(1400, 960, 2) }, { Vector3.new(way * 1401, 1100, half), Vector3.new(2, 960, 1400) } } do
				local part = Instance.new("Part")
				part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
				part.Material, part.Color, part.Position, part.Size, part.Parent = Enum.Material.SmoothPlastic, PAINT, at[1], at[2], walls
			end
		end
	end
	walls.Parent = workspace
end

-- From up here a plane is tiny: every one still flying wears an outline and its name.
local function mark()
	for _, id in DayState.view.flying or {} do
		local model = DayState.plane(id)
		if not model or model:GetAttribute("State") ~= "FLYING" then continue end
		if not outlines[model] then
			local outline = Instance.new("Highlight")
			outline.Name, outline.FillTransparency, outline.OutlineColor = "BoxOutline", 1, ORANGE
			outline.DepthMode, outline.Parent = Enum.HighlightDepthMode.AlwaysOnTop, model
			outlines[model] = outline
		end
		local tag = model:FindFirstChild("Root") and model.Root:FindFirstChild("PilotName")
		if tag then
			tags[tag] = tags[tag] or { tag.MaxDistance, tag.AlwaysOnTop }
			tag.MaxDistance, tag.AlwaysOnTop = TAG_FAR, true
		end
	end
	for model, outline in outlines do
		if model.Parent and model:GetAttribute("State") == "FLYING" then continue end
		outline:Destroy()
		outlines[model] = nil
	end
end

local function zoom(least, most)
	-- (in this order neither is ever past the other)
	if least < player.CameraMinZoomDistance then player.CameraMinZoomDistance = least; player.CameraMaxZoomDistance = most
	else player.CameraMaxZoomDistance = most; player.CameraMinZoomDistance = least end
end

local function boxCamera(humanoid)
	local camera = workspace.CurrentCamera
	camera.CameraSubject, camera.CameraType, camera.FieldOfView = humanoid, Enum.CameraType.Custom, FOV
end

local function enter(character, humanoid, root)
	local camera = workspace.CurrentCamera
	inside = character
	saved = { subject = camera.CameraSubject, fov = camera.FieldOfView, least = player.CameraMinZoomDistance, most = player.CameraMaxZoomDistance }
	Root:SetAttribute("InBox", true)
	-- Behind you, looking past you at where the light goes. Roblox's camera carries on from the way this one looks.
	local light = DayState.view.light
	local way = light and Vector3.new(light.x - root.Position.X, 0, light.z - root.Position.Z) or Vector3.zero
	way = if way.Magnitude > 1 then way.Unit else -Vector3.zAxis
	camera.CFrame = CFrame.lookAt(root.Position - way * ZOOM * 0.85 + Vector3.yAxis * ZOOM * 0.5, root.Position)
	boxCamera(humanoid)
	zoom(ZOOM, ZOOM)
	task.delay(0.2, function() if inside == character then zoom(NEAR, FAR) end end)
	walk(true)
	gui.Enabled = true
	openCeiling()
	raise()
	veil()
	mark()
end

-- Camera and controls exactly as at the desk.
local function leave()
	if not inside then return end
	inside, watching = nil, false
	pilot.close()
	gui.Enabled = false
	walls:Destroy()
	for item, was in hidden do item.LocalTransparencyModifier = was end
	for _, outline in outlines do outline:Destroy() end
	for tag, was in tags do tag.MaxDistance, tag.AlwaysOnTop = was[1], was[2] end
	table.clear(hidden); table.clear(outlines); table.clear(tags)
	local camera = workspace.CurrentCamera
	camera.CameraType, camera.FieldOfView = Enum.CameraType.Scriptable, saved.fov
	camera.CameraSubject = if saved.subject and saved.subject.Parent then saved.subject else nil
	zoom(saved.least, saved.most)
	Input.MouseBehavior = Enum.MouseBehavior.Default -- (left while turning the camera with the right button held)
	walk(not Touch.active()) -- (a phone's walking stick would sit under the flying buttons: TouchControls)
	Root:SetAttribute("InBox", nil)
end

local function step(dt)
	local view = DayState.view
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local there = view.phase == "FIGHT" and humanoid ~= nil and root ~= nil and humanoid.Health > 0 and root.Position.Y > HIGH
	if inside and (not there or character ~= inside) then leave() end
	if there and not inside then
		local fold = player.PlayerGui:FindFirstChild("FoldCam") -- (your own fold's moment first)
		if not (fold and fold.Enabled) then enter(character, humanoid, root) end
	end
	clock += dt
	if clock >= 0.2 then
		clock = 0
		veil()
		if inside then openCeiling(); mark() end
	end
	if not inside then return end
	gui.Enabled = not Root:GetAttribute("OverlayOpen")
	local camera = workspace.CurrentCamera
	local before = camera.CFrame
	local now = pilot.step(camera, dt)
	if now == watching then
		if now then camera.CameraType = Enum.CameraType.Scriptable end
		return
	end
	watching = now
	walk(not now) -- (no walking blind)
	if now then boxView, camera.CameraType = before, Enum.CameraType.Scriptable
	else camera.CFrame = boxView; boxCamera(humanoid) end
end

local function stop()
	if not gui then return end
	RunService:UnbindFromRenderStep("GlassBox")
	leave()
	gui:Destroy()
	gui, pilot = nil, nil
end

local function heard()
	local view = DayState.view
	if not view or view.mode ~= "LAST" or view.over then stop(); return end
	if gui then return end
	gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "GlassBox", true, false, 6, false
	gui.ZIndexBehavior, gui.Parent = Enum.ZIndexBehavior.Sibling, player:WaitForChild("PlayerGui")
	pilot, clock, watching = WatchPilot.new(gui), 0, false
	-- (after Roblox's camera and the chase camera)
	RunService:BindToRenderStep("GlassBox", Enum.RenderPriority.Camera.Value + 4, step)
end

function GlassBox.start()
	task.spawn(function()
		local module = player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule", 10)
		controls = module and require(module):GetControls()
	end)
	DayState.changed.Event:Connect(heard)
	heard()
end

return GlassBox
