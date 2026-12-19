-- Chase camera for mouse-aim: looks along the aim, sits behind the plane, never leaves the room.
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local FlightState = require(script.Parent.FlightController).state
local Deaths = require(script.Parent.PlaneDeaths)
local Course = require(Root.Shared.TrainingCourse)
local Air = require(Root.Shared.Airstream)
local Camera = {}

-- Feel tuning. Position follows a bit slower than rotation so turns read as motion.
local DISTANCE, HEIGHT, LOOK_AHEAD = 24, 6, 60
-- The Range: a still camera behind and above the plane, tipped down a little, so the plane sits small at the bottom
-- like the concept (Alan 2026-10-19).
local RANGE_DISTANCE, RANGE_HEIGHT, RANGE_TILT = 22, 8, math.rad(4)
local POSITION_RESPONSE, ROTATION_RESPONSE = 9, 16
local BASE_FOV, MAX_EXTRA_FOV, FOV_RESPONSE = 72, 12, 4
-- Parked at the desk (Alan 2026-12-18, Astra's pick in the real hangar): a little closer and wider than in flight, so
-- both wall boards, the tool tote and the mechanic's waving wrench fit. `fov` is for 16:9 and wider; a narrower screen
-- (a tablet) gets a wider lens so it sees the same width of the room.
local DESK = { back = 22.8, fov = 77 }
local function deskFov(camera)
	local size = camera.ViewportSize
	return 2 * math.deg(math.atan(math.tan(math.rad(DESK.fov / 2)) * math.max(1, 16 / 9 * size.Y / math.max(size.X, 1))))
end
local SHAKE_ON_HIT, SHAKE_ON_NEAR_MISS, SHAKE_DECAY = 0.6, 0.3, 3
-- Looking around the hangar (Alan 2026-12-18, docs/decisions/2026-12-18-hangar-you-can-look-around.md): while the plane
-- is parked the view turns from where it is, up to `yaw` left and right and `pitch` up and down, so the plane stays on
-- screen. It stays still until asked (Alan's first Play: a view that followed the pointer made the plane hard to grab,
-- moved the wall buttons about and felt queasy). Phone and PC: drag anywhere that isn't the plane or a button (PC: the
-- left button held), the view following the finger, a full turn over `swipe` of the screen's width; it drifts back
-- `back` seconds after letting go. Controller: the right stick, past its middle `dead` share. `response`: how fast it eases.
-- Camera.look.on: DeskHangar turns it off under its Pit stop sheet.
local LOOK = { yaw = math.rad(40), pitch = math.rad(15), dead = 0.12, response = 5, swipe = 0.4, back = 1.5 }
Camera.look = { on = true }
-- Where the lens sits behind the parked plane, for the launch throw's camera to start from (`fov` is kept at this
-- screen's desk lens while parked; the throw ends in the real chase view).
Camera.VIEW = { back = DESK.back, up = HEIGHT, ahead = LOOK_AHEAD, fov = DESK.fov }

local function smooth(rate, dt)
	return 1 - math.exp(-rate * dt)
end

-- The airstream's lines (numbers: Shared.Airstream): plain white parts drawn as stretched balls, see-through, kept
-- under the camera so only this player sees them; ones not in use wait far away (moving a part is cheaper than hiding it).
local FAR = CFrame.new(0, 1e5, 0)
local PATTERNS = Air.patterns()
local function airLine(camera)
	local L = Air.LINES
	local part = Instance.new("Part")
	part.Name = "Airstream"
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	part.Size, part.Material, part.Color = Vector3.one, Enum.Material.SmoothPlastic, Color3.new(1, 1, 1)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType, mesh.Scale, mesh.Parent = Enum.MeshType.Sphere, Vector3.new(L.thick, L.thick, L.long), part
	part.CFrame, part.Parent = FAR, camera
	return part
end

function Camera.start(getPlane)
	local position, look, up
	local previousHealth, previousLife, shake, fov = 0, nil, 0, BASE_FOV
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { workspace:FindFirstChild("Arena") or workspace:WaitForChild("GreyboxRoom") }
	params.RespectCanCollide = true
	-- One frame of the airstream; `scale`: how strongly it blows (Air.scale).
	local air, airParts, moved, frames = {}, {}, {}, {}
	local function airstream(camera, dt, scale)
		local lines = Air.step(air, dt, scale)
		table.clear(moved); table.clear(frames)
		for i = 1, math.max(#lines, #airParts) do
			local line, part = lines[i], airParts[i]
			if line and not (part and part.Parent) then
				part = airLine(camera)
				airParts[i] = part
			end
			if part then
				local x, y, ahead, solid
				if line then
					x, y, ahead, solid = Air.line(PATTERNS[line.n], line)
					part.Transparency = 1 - solid
				end
				table.insert(moved, part)
				table.insert(frames, line and camera.CFrame * CFrame.new(x, y, -ahead) or FAR)
			end
		end
		workspace:BulkMoveTo(moved, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	-- A smaller shake when an enemy shot passes close by.
	game:GetService("Players").LocalPlayer:GetAttributeChangedSignal("NearMissAt"):Connect(function()
		shake = math.max(shake, SHAKE_ON_NEAR_MISS)
	end)
	-- A first fold ever (FirstFold): the view drifts in a little for 0.9 s, and knocks as the stamp lands (0.3 s in).
	local foldAt = -math.huge
	game:GetService("Players").LocalPlayer:GetAttributeChangedSignal("FirstFoldAt"):Connect(function()
		foldAt = os.clock()
		task.delay(0.3, function() shake = math.max(shake, SHAKE_ON_HIT) end)
	end)
	-- Looking around: where the player wants the view turned (radians: left is +yaw, up is +pitch).
	local yaw, pitch, parked = 0, 0, false
	local dragTouch, dragYaw, dragPitch, liftedAt = nil, 0, 0, -math.huge -- dragTouch: the finger, or the mouse's last place
	local stick = Vector2.zero
	local function drag(delta)
		local full = LOOK.swipe * workspace.CurrentCamera.ViewportSize.X
		dragYaw = math.clamp(dragYaw + delta.X / full * LOOK.yaw, -LOOK.yaw, LOOK.yaw)
		dragPitch = math.clamp(dragPitch + delta.Y / full * LOOK.yaw, -LOOK.pitch, LOOK.pitch)
	end
	Input.TouchStarted:Connect(function(touch, processed)
		if parked and not processed and not dragTouch then dragTouch = touch end
	end)
	Input.TouchMoved:Connect(function(touch)
		if touch == dragTouch then drag(touch.Delta) end
	end)
	Input.TouchEnded:Connect(function(touch)
		if touch == dragTouch then dragTouch, liftedAt = nil, os.clock() end
	end)
	Input.InputBegan:Connect(function(input, processed)
		if input.UserInputType == Enum.UserInputType.MouseButton1 and parked and not processed and not dragTouch then dragTouch = input.Position end
	end)
	Input.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 and typeof(dragTouch) == "Vector3" then dragTouch, liftedAt = nil, os.clock() end
	end)
	Input.InputChanged:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Thumbstick2 then stick = Vector2.new(input.Position.X, input.Position.Y) end
		if input.UserInputType == Enum.UserInputType.MouseMovement and typeof(dragTouch) == "Vector3" then
			drag(input.Position - dragTouch)
			dragTouch = input.Position
		end
	end)
	local function past(x) -- a pointer or stick share (-1 to 1) with the middle taken out
		return math.sign(x) * math.clamp((math.abs(x) - LOOK.dead) / (1 - LOOK.dead), 0, 1)
	end
	local function wanted()
		if Input.PreferredInput == Enum.PreferredInput.Gamepad then
			return -past(stick.X) * LOOK.yaw, past(stick.Y) * LOOK.pitch
		end
		if not dragTouch and os.clock() - liftedAt > LOOK.back then dragYaw, dragPitch = 0, 0 end
		return dragYaw, dragPitch
	end
	RunService:BindToRenderStep("PlaneCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
		local plane = getPlane()
		local body = plane and plane.Parent and plane:FindFirstChild("Root")
		local camera = workspace.CurrentCamera
		if not body then airstream(camera, dt, 0); return end
		camera.CameraType = Enum.CameraType.Scriptable
		-- The Range: the camera stays still; the crosshair moves over the stage and the plane turns to follow it
		-- (Alan 2026-10-19: a swinging camera made the flat scenery slide about and showed past the stage).
		if plane:GetAttribute("Pinned") and not Deaths.remains(plane) then
			camera.CFrame = Course.RANGE.origin * CFrame.new(0, RANGE_HEIGHT, RANGE_DISTANCE) * CFrame.Angles(-RANGE_TILT, 0, 0)
			camera.FieldOfView, fov, position = BASE_FOV, BASE_FOV, nil
			airstream(camera, dt, 0)
			return
		end
		-- The camera rolls with the aim, so it stays behind the pilot through loops and inverted flight.
		-- After a death it keeps its last heading and follows the paper ball or the falling shreds until respawn.
		local remains = Deaths.remains(plane)
		local flat = look and Vector3.new(look.X, 0, look.Z)
		local aim = remains and flat and flat.Magnitude > 0.1 and (flat.Unit - Vector3.yAxis * 0.4).Unit or FlightState.aim or body.CFrame.LookVector
		local aimUp = not remains and FlightState.aimUp or Vector3.yAxis
		local focus = remains or body.Position + aimUp * 2
		local atDesk = plane:GetAttribute("State") == "DESK" and not remains
		local distance, height = atDesk and DESK.back or DISTANCE, HEIGHT
		local lens = BASE_FOV
		if atDesk then lens = deskFov(camera); Camera.VIEW.fov = lens end
		if not position then position, look, up, fov = focus - aim * distance + aimUp * height, aim, aimUp, lens end
		up = up:Lerp(aimUp, smooth(ROTATION_RESPONSE, dt)).Unit
		local desired = focus - aim * distance + up * height
		if (desired - position).Magnitude > 150 then position, look = desired, aim end
		position = position:Lerp(desired, smooth(POSITION_RESPONSE, dt))
		look = look:Lerp(aim, smooth(ROTATION_RESPONSE, dt)).Unit
		-- Pull in when a wall or building sits between the plane and the camera.
		local offset = position - focus
		local hit = offset.Magnitude > 0.1 and workspace:Spherecast(focus, 1.5, offset, params)
		local final = hit and focus + offset.Unit * math.max(2, hit.Distance - 0.5) or position
		local health = plane:GetAttribute("Health") or 0
		if previousLife == plane:GetAttribute("Life") and health < previousHealth then shake = SHAKE_ON_HIT end
		previousLife, previousHealth = plane:GetAttribute("Life"), health
		shake = math.max(0, shake - SHAKE_DECAY * dt)
		local jitter = CFrame.identity
		if shake > 0 and not Root:GetAttribute("ReducedShake") then
			local t = os.clock() * 40
			jitter = CFrame.Angles(math.noise(t, 1) * shake * 0.05, math.noise(t, 2) * shake * 0.05, 0)
		end
		parked = plane:GetAttribute("State") == "DESK" and Camera.look.on and not remains
			and not (Root:GetAttribute("OverlayOpen") or Root:GetAttribute("Cutscene") or Root:GetAttribute("PhotoMode"))
		local wantYaw, wantPitch = 0, 0
		if parked then wantYaw, wantPitch = wanted() else dragTouch, dragYaw, dragPitch = nil, 0, 0 end
		yaw += (wantYaw - yaw) * smooth(LOOK.response, dt)
		pitch += (wantPitch - pitch) * smooth(LOOK.response, dt)
		local view = CFrame.lookAt(final, focus + look * LOOK_AHEAD, up)
		if math.abs(yaw) > 1e-4 or math.abs(pitch) > 1e-4 then -- (the head turns where it is: round the room's up, then up and down)
			view = CFrame.new(final) * CFrame.Angles(0, yaw, 0) * view.Rotation * CFrame.Angles(pitch, 0, 0)
		end
		camera.CFrame = view * jitter
		-- Wider view and the airstream when faster than cruise (boost, speed power-ups, dives).
		local cruise = math.max(1, plane:GetAttribute("Speed") or 1)
		local overspeed = plane:GetAttribute("State") == "FLYING" and math.clamp(body.AssemblyLinearVelocity.Magnitude / cruise - 1, 0, 0.4) / 0.4 or 0
		fov += (lens + MAX_EXTRA_FOV * overspeed - fov) * smooth(FOV_RESPONSE, dt)
		local drift = (os.clock() - foldAt) / 0.9
		camera.FieldOfView = fov - (drift < 1 and 4 * math.sin(math.pi * drift) or 0)
		airstream(camera, dt, Air.scale(air, overspeed, plane:GetAttribute("Boosting") == true))
	end)
end
return Camera
