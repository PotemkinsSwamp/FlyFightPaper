-- Chase camera for mouse-aim: looks along the aim, sits behind the plane, never leaves the room.
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local FlightState = require(script.Parent.FlightController).state
local Deaths = require(script.Parent.PlaneDeaths)
local Course = require(Root.Shared.TrainingCourse)
local Air = require(Root.Shared.Airstream)
local Rules = require(Root.Shared.FlightRules)
local View = require(Root.Shared.ChaseView)
local Camera = {}

-- Feel tuning. Position follows a bit slower than rotation so turns read as motion.
-- (The view's own numbers are ChaseView's: the bots see by them too.)
local DISTANCE, HEIGHT, LOOK_AHEAD = View.distance, View.height, View.ahead
-- The Range: a still camera behind and above the plane, tipped down a little, so the plane sits small at the bottom
-- like the concept (Alan 2026-10-19).
local RANGE_DISTANCE, RANGE_HEIGHT, RANGE_TILT = 22, 8, math.rad(4)
local POSITION_RESPONSE, ROTATION_RESPONSE = View.follow, 16
local FIRM_RESPONSE = View.turn -- the mouse's view: just enough to smooth out a mouse's uneven steps
local GIVE = math.rad(require(Root.Generated.Gameplay).flight.aim_circle_give_deg)
local BASE_FOV, FOV_RESPONSE = View.fov, 4
-- Parked at the desk (Alan 2026-12-18, Astra's pick in the real hangar): a little closer and wider than in flight, so
-- both wall boards, the tool tote and the mechanic's waving wrench fit. `fov` is for 16:9 and wider; a narrower screen
-- (a tablet) gets a wider lens so it sees the same width of the room.
local DESK = { back = 22.8, fov = 77 }
local function deskFov(camera)
	local size = camera.ViewportSize
	return 2 * math.deg(math.atan(math.tan(math.rad(DESK.fov / 2)) * math.max(1, 16 / 9 * size.Y / math.max(size.X, 1))))
end
local SHAKE_ON_HIT, SHAKE_ON_NEAR_MISS, SHAKE_DECAY = 0.6, 0.3, 3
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
	local previousHealth, previousLife, shake, fov, tuck = 0, nil, 0, BASE_FOV, 0
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = require(Root.Shared.Rooms).solid()
	params.RespectCanCollide = true
	-- One frame of the airstream; `scale`: how strongly it blows (Air.scale).
	local air, airParts, moved, frames = {}, {}, {}, {}
	local told, parked = {}, {} -- each line's see-through as last written, and whether it already waits far away
	local function airstream(camera, dt, scale)
		local lines = Air.step(air, dt, scale)
		table.clear(moved); table.clear(frames)
		for i = 1, math.max(#lines, #airParts) do
			local line, part = lines[i], airParts[i]
			if line and not (part and part.Parent) then
				part = airLine(camera)
				airParts[i], told[i], parked[i] = part, nil, nil
			end
			if part then
				local x, y, ahead, solid
				if line then
					x, y, ahead, solid = Air.line(PATTERNS[line.n], line)
					-- (in steps: a see-through write is the dearest one; the ends are always written)
					local alpha, was = 1 - solid, told[i]
					if alpha ~= was and (not was or alpha == 1 or alpha == 1 - Air.LINES.solid or math.abs(alpha - was) >= 0.05) then
						part.Transparency, told[i] = alpha, alpha
					end
				end
				if line or not parked[i] then
					parked[i] = not line
					table.insert(moved, part)
					table.insert(frames, line and camera.CFrame * CFrame.new(x, y, -ahead) or FAR)
				end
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
	RunService:BindToRenderStep("PlaneCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
		local plane = getPlane()
		local body = plane and plane.Parent and plane:FindFirstChild("Root")
		local camera = workspace.CurrentCamera
		if not body then airstream(camera, dt, 0); return end
		if Root:GetAttribute("InBox") then airstream(camera, dt, 0); position = nil; return end -- (walking in the glass box: Roblox's own camera)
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
		local focus = remains or body.Position + aimUp * View.lift
		local atDesk = plane:GetAttribute("State") == "DESK" and not remains
		-- Everybody's camera since 2026-12-24 (Alan): nothing shakes, the horizon stays level (Rules.calmAim) and the
		-- plane is seen from further back. The one before it is Settings > Screen > Crazy Camera Flight (`legacyCamera`).
		local calm = not Root:GetAttribute("LegacyCamera")
		local back = calm and View.calm or 1
		local distance, height = atDesk and DESK.back or DISTANCE * back, atDesk and HEIGHT or HEIGHT * back
		local lens = BASE_FOV
		if atDesk then lens = deskFov(camera); Camera.VIEW.fov = lens end
		if not position then position, look, up, fov = focus - aim * distance + aimUp * height, aim, aimUp, lens end
		-- With the mouse the view turns with the hand, as in Wings Fight (Alan 2026-12-21): the blue circle keeps its place
		-- on the screen but for a little give, and only the way the camera trails a moving plane stays soft.
		local firm = FlightState.mouseAim and FlightState.aim and not remains
		local trail = firm and position + look * distance - up * height -- the spot the camera's arm hangs on
		up = up:Lerp(aimUp, smooth(firm and FIRM_RESPONSE or ROTATION_RESPONSE, dt)).Unit
		local desired = focus - aim * distance + up * height
		if (desired - position).Magnitude > 150 then position, look, trail = desired, aim, focus end
		look = look:Lerp(aim, smooth(firm and FIRM_RESPONSE or ROTATION_RESPONSE, dt)).Unit
		if firm then
			look = Rules.turnDirection(aim, look, GIVE)
			position = trail:Lerp(focus, smooth(POSITION_RESPONSE, dt)) - look * distance + up * height
		else
			position = position:Lerp(desired, smooth(POSITION_RESPONSE, dt))
		end
		-- In a turn the plane flies out from under a view this quick, down to the instruments in a hard loop: half of that
		-- sideways trail is left out.
		tuck += ((firm and View.tuck or 0) - tuck) * smooth(POSITION_RESPONSE, dt)
		local behind = position + look * distance - up * height - focus
		-- Pull in when a wall or building sits between the plane and the camera.
		local offset = position - (behind - look * behind:Dot(look)) * tuck - focus
		-- (not on its way out of or into the hangar: its solid back wall is nearer than the camera, which looks in through it)
		local final = (remains or plane:GetAttribute("State") == "FLYING") and View.place(focus, offset, params) or focus + offset
		local health = plane:GetAttribute("Health") or 0
		if previousLife == plane:GetAttribute("Life") and health < previousHealth then shake = SHAKE_ON_HIT end
		previousLife, previousHealth = plane:GetAttribute("Life"), health
		shake = math.max(0, shake - SHAKE_DECAY * dt)
		local jitter = CFrame.identity
		if shake > 0 and not calm and not Root:GetAttribute("ReducedShake") then
			local t = os.clock() * 40
			jitter = CFrame.Angles(math.noise(t, 1) * shake * 0.05, math.noise(t, 2) * shake * 0.05, 0)
		end
		local view = CFrame.lookAt(final, focus + look * LOOK_AHEAD, up)
		if firm then -- (the same tilt down as that, without the sideways part a trailing camera adds in a turn)
			local back = math.max(distance, (focus - position):Dot(look))
			view = CFrame.lookAt(final, final + look, up) * View.tilt(back)
		end
		camera.CFrame = view * jitter
		-- Wider view and the airstream when faster than cruise (boost, speed power-ups, dives), for everybody: without them "it actually
		-- doesn't look like you're going faster" (Alan 2026-12-24).
		local cruise = math.max(1, plane:GetAttribute("Speed") or 1)
		local wider = plane:GetAttribute("State") == "FLYING" and View.lens(body.AssemblyLinearVelocity.Magnitude, cruise) - View.fov or 0
		local overspeed = wider / View.extraFov
		fov += (lens + wider - fov) * smooth(FOV_RESPONSE, dt)
		local drift = (os.clock() - foldAt) / 0.9
		camera.FieldOfView = fov - (drift < 1 and not calm and 4 * math.sin(math.pi * drift) or 0)
		airstream(camera, dt, Air.scale(air, overspeed, plane:GetAttribute("Boosting") == true))
	end)
end
return Camera
