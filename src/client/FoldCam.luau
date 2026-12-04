-- The fold cam (Alan's idea; docs/plan/FIRST-MINUTES-PLAN.md piece 6). Folded by another plane, you watch your own
-- plane tear apart for a moment; then the camera whips over to the plane that got you and films a fly-by: it comes at
-- the camera, does a victory roll, passes and flies on, "Folded by" and its name and rank badge under it, until your
-- new plane is at the desk. All of it on your screen only: a copy of the plane does the roll while the real one hides.
-- No fold cam for practice, for a crash nobody gets the fold for, or when the folder is already down.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Gameplay = require(Root.Generated.Gameplay)
local Throw = require(script.Parent.LaunchThrow)
local PaperUI = require(script.Parent.PaperUI)
local NameLine = require(script.Parent.NameLine)

-- Timing, in seconds. It all fits inside the wait for your new plane (gameplay.json combat.respawn_seconds).
local WAIT = 0.9 -- your own plane tearing apart first
local WHIP = { 0.5, 0.8 } -- the camera's flight over to the folder: 120 studs away or nearer, to 600 or farther
local RIDE = 2.6 -- the fly-by, from the camera's arrival
-- The camera. The chase camera's field of view is 72; this is a longer lens that tightens as the plane passes.
local ARC = 0.12 -- the whip rises this share of its length (45 studs at most): over the rooftops, not through them
local LENS, CLOSER, KICK = 50, 2, 10 -- field of view on arrival, how much it tightens over the ride, how much wider mid-whip
local TIGHT = 30 -- and how much wider when a wall pushes the camera right up to the plane
local CLEAR = 5 -- studs of open air kept round the line of sight
-- The plane stays sharp and what is behind or in front of it goes soft (Roblox's own camera blur, as the winners'
-- cutscene uses): it stands out from a busy town, and a prop close to the lens turns into a soft shape.
local BLUR_FAR, BLUR_NEAR = 0.2, 0.5
-- Where the camera sits against the folder as the ride starts and ends, in plane lengths (16 to 24 studs): to its
-- side, above it, ahead of it. It starts ahead and ends behind: the plane overtakes the camera.
local FROM, TO = Vector3.new(1.15, 0.28, 1.6), Vector3.new(1.45, 0.2, -0.55)
local LEAD = math.rad(4) -- the folder sits this far off the middle of the picture: room ahead of its nose
-- The victory roll, in seconds after the camera arrives: it leans back first, rolls a little too far and settles.
local ROLL_AT, WIND_UP, ROLL, SETTLE = 0.3, 0.2, 0.9, 0.45
local BACK, OVER, HOP = math.rad(14), math.rad(12), 1.2 -- the lean back, the roll too far, studs it lifts mid-roll
-- The caption: "Folded by" over the badge and name, in one fixed place under the plane (1080p sizes).
local CAPTION_AT, POP, CAPTION_Y = 0.15, 0.25, 0.8
local WHITE, YELLOW = Color3.new(1, 1, 1), Color3.fromRGB(255, 222, 40)
-- Streamers off both wingtips while it rolls: they draw the corkscrew, so the roll reads from any side.
local STREAMER = { width = 0.4, seconds = 0.28, colour = Color3.fromRGB(252, 250, 240) }

local FoldCam = {}
local planes = workspace:WaitForChild("Planes")

local function outCubic(x) x = 1 - math.clamp(x, 0, 1); return 1 - x * x * x end
local function inOutCubic(x)
	x = math.clamp(x, 0, 1)
	return x < 0.5 and 4 * x * x * x or 1 - (-2 * x + 2) ^ 3 / 2
end
local function outBack(x) x = math.clamp(x, 0, 1) - 1; return 1 + 2.7 * x * x * x + 1.7 * x * x end

-- The plane that folded you, when the fold cam should show it (FlightHUD holds the fold offer back until the desk).
function FoldCam.folder(event)
	local me = tostring(Players.LocalPlayer.UserId)
	if event.kind ~= "death" or event.practice or event.victimId ~= me or not event.killerId or event.killerId == me then return nil end
	local model = planes:FindFirstChild(tostring(event.killerId))
	return model and model:GetAttribute("State") == "FLYING" and model:FindFirstChild("Root") and model or nil
end

-- Two streamers that follow a plane's wingtips (`span` studs apart); they fade out by themselves after `off()`.
local function streamers(span)
	local tips = Instance.new("Part")
	tips.Name, tips.Anchored, tips.Transparency, tips.Size = "FoldCamTips", true, 1, Vector3.one
	tips.CanCollide, tips.CanQuery, tips.CanTouch = false, false, false
	local trails = {}
	for _, x in { -span / 2, span / 2 } do
		local inner, outer = Instance.new("Attachment"), Instance.new("Attachment")
		inner.Position, outer.Position = Vector3.new(x - math.sign(x) * STREAMER.width, 0, 0), Vector3.new(x, 0, 0)
		inner.Parent, outer.Parent = tips, tips
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1, trail.Lifetime, trail.FaceCamera = inner, outer, STREAMER.seconds, true
		trail.Color, trail.LightInfluence, trail.MinLength = ColorSequence.new(STREAMER.colour), 0.3, 0.05
		trail.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1) })
		trail.WidthScale = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.2) })
		trail.Parent = tips
		table.insert(trails, trail)
	end
	tips.Parent = workspace
	return tips, function()
		for _, trail in trails do trail.Enabled = false end
		game:GetService("Debris"):AddItem(tips, STREAMER.seconds + 0.1)
	end
end

-- The roll `a` seconds after its wind-up began: the angle so far and the lift.
local function flourish(a)
	if a <= 0 then return 0, 0 end
	if a < WIND_UP then return -BACK * outCubic(a / WIND_UP), 0 end
	a -= WIND_UP
	if a < ROLL then
		local u = inOutCubic(a / ROLL)
		return -BACK + (2 * math.pi + OVER + BACK) * u, HOP * math.sin(math.pi * u)
	end
	a -= ROLL
	return 2 * math.pi + OVER * math.exp(-6 * a) * (math.cos(11 * a) + 6 / 11 * math.sin(11 * a)), 0
end

function FoldCam.start(getPlane)
	local params = RaycastParams.new()
	params.FilterType, params.RespectCanCollide = Enum.RaycastFilterType.Include, true
	params.FilterDescendantsInstances = { workspace:FindFirstChild("Arena") or workspace:WaitForChild("GreyboxRoom") }
	-- How much of the way from one point to another is open air (1 = all of it).
	local function open(from, to)
		local way = to - from
		local hit = workspace:Spherecast(from, 1.5, way, params)
		return hit and hit.Distance / way.Magnitude or 1
	end

	local gui = Instance.new("ScreenGui")
	gui.Name, gui.IgnoreGuiInset, gui.ResetOnSpawn, gui.DisplayOrder, gui.Enabled = "FoldCam", true, false, 4, false
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local caption = Instance.new("Frame")
	caption.Name, caption.BackgroundTransparency, caption.AnchorPoint, caption.Rotation = "Caption", 1, Vector2.new(0.5, 0.5), -2
	caption.Position, caption.Size, caption.Parent = UDim2.fromScale(0.5, CAPTION_Y), UDim2.fromOffset(1100, 206), gui
	local pop = Instance.new("UIScale")
	pop.Parent = caption
	local by = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(caption, "By", "Folded by", 0, 0, 1100, 80, 66)))
	local name = PaperUI.blackOutline(PaperUI.loud(PaperUI.words(caption, "Name", "", 0, 80, 1100, 126, 104)))
	by.TextColor3, by.TextXAlignment, name.TextColor3, name.TextXAlignment = WHITE, Enum.TextXAlignment.Center, YELLOW, Enum.TextXAlignment.Center

	local focus = Instance.new("DepthOfFieldEffect")
	focus.Name, focus.Enabled, focus.Parent = "FoldCamFocus", false, workspace.CurrentCamera

	-- The fold cam now: folder, mine, began, who; then from, fov, whip, arc, side, long, yaw, pull, copy, rolling, rolled, last, lens.
	local shot
	-- The folder's own small name tag hides while the caption names it.
	local function ownTag(on)
		local own = shot.folder.Parent and shot.folder:FindFirstChild("Root") and shot.folder.Root:FindFirstChild("PilotName")
		if own then own.Enabled = on end
	end
	local function unroll()
		if shot.copy then shot.copy:Destroy(); shot.copy = nil end
		if shot.tipsOff then shot.tipsOff(); shot.tipsOff = nil end
		if shot.rolling and shot.folder.Parent then Throw.show(shot.folder, false); shot.folder:SetAttribute("StandIn", nil); ownTag(false) end
		shot.rolling, shot.rolled = false, true
	end
	local function stop()
		if not shot then return end
		unroll()
		ownTag(true)
		focus.Enabled = false
		gui.Enabled = false
		shot = nil
	end
	-- who: the folder's name, level and prestige. mine: your folded plane (nil: a dev showing, which skips the wait).
	function FoldCam.show(folder, who, mine)
		stop()
		shot = { folder = folder, who = who, mine = mine, began = os.clock() - (mine and 0 or WAIT) }
	end

	Root:WaitForChild("CombatEvents").OnClientEvent:Connect(function(events)
		for _, event in events do
			local folder, mine = FoldCam.folder(event), getPlane()
			if folder and mine then FoldCam.show(folder, { event.killer, event.killerLevel, event.killerPrestige }, mine) end
		end
	end)

	RunService:BindToRenderStep("FoldCam", Enum.RenderPriority.Camera.Value + 2, function(dt)
		if not shot then return end
		local t, mine = os.clock() - shot.began, shot.mine
		-- Your new plane is at the desk (or the wait ran out): the chase camera has it again.
		if t > Gameplay.combat.respawn_seconds + (mine and 0.5 or 0)
			or mine and (getPlane() ~= mine or not mine.Parent or mine:GetAttribute("State") ~= "DESTROYED") then
			stop()
			return
		end
		if t < WAIT then return end
		local camera = workspace.CurrentCamera
		local body = shot.folder.Parent and shot.folder:FindFirstChild("Root")
		if not (body and shot.folder:GetAttribute("State") == "FLYING") then
			-- Folded or gone itself: the camera holds still and watches it fall.
			unroll()
			gui.Enabled, focus.Enabled = false, false
			if not shot.last then stop(); return end
			camera.CFrame, camera.FieldOfView = shot.last, shot.lens
			return
		end
		local at = body.Position
		local look = body.CFrame.LookVector
		local flat = Vector3.new(look.X, 0, look.Z)
		-- The camera turns with the folder slowly (a loop flips its heading; the camera swings round, never jumps).
		if flat.Magnitude > 0.2 then
			local yaw = math.atan2(-flat.X, -flat.Z)
			shot.yaw = shot.yaw and shot.yaw + math.atan2(math.sin(yaw - shot.yaw), math.cos(yaw - shot.yaw)) * (1 - math.exp(-3 * dt)) or yaw
		end
		local heading = CFrame.Angles(0, shot.yaw or 0, 0)
		if not shot.from then
			shot.from, shot.fov, shot.pull = camera.CFrame, camera.FieldOfView, 1
			-- Its stand-in for the roll, made now for its size: the camera keeps its distance in plane lengths.
			local copy, size = Throw.planeCopy(shot.folder)
			shot.copy, shot.long, shot.span = copy, size and math.max(size.X, size.Z) or 16, size and size.X or 14
			local far = (shot.from.Position - at).Magnitude
			shot.whip = WHIP[1] + (WHIP[2] - WHIP[1]) * math.clamp((far - 120) / 480, 0, 1)
			shot.arc = math.min(45, far * ARC)
			-- The side with more open air, now and where the folder will be when the ride ends; a tie goes to the near side.
			local ahead, best = body.AssemblyLinearVelocity * RIDE, -1
			for _, side in { 1, -1 } do
				local near = (shot.from.Position - at):Dot(heading.RightVector) * side > 0 and 0.05 or 0
				local score = open(at, at + heading * (Vector3.new(side * FROM.X, FROM.Y, -FROM.Z) * shot.long))
					+ open(at + ahead, at + ahead + heading * (Vector3.new(side * TO.X, TO.Y, -TO.Z) * shot.long)) + near
				if score > best then best, shot.side = score, side end
			end
			ownTag(false)
			NameLine.draw(name, NameLine.parts("\1", { ["\1"] = shot.who }), 1080)
		end
		local side, long = shot.side, shot.long
		local ride = t - WAIT - shot.whip -- seconds since the camera arrived
		local u = math.clamp(ride / RIDE, 0, 1)
		local rel = FROM:Lerp(TO, u) * long
		local offset = heading * Vector3.new(side * rel.X, rel.Y, -rel.Z)
		-- Pull in at once when a wall comes between, and quickly when something hangs close beside the line of sight
		-- (it would fill the front of the picture); ease back out after.
		local hit, near = workspace:Spherecast(at, 1.5, offset, params), workspace:Spherecast(at, CLEAR, offset, params)
		local pull = hit and math.max(5, hit.Distance - 0.5) / offset.Magnitude or 1
		local roomy = math.min(pull, near and math.max(5, near.Distance) / offset.Magnitude or 1)
		shot.pull = pull < shot.pull and pull or shot.pull + (roomy - shot.pull) * (1 - math.exp(-(roomy < shot.pull and 8 or 3) * dt))
		local eye = at + offset * shot.pull
		-- (pulled in by a wall the plane goes back to the middle of the picture, and the lens widens to keep all of it in)
		local function facing(from)
			return CFrame.lookAt(from, at) * CFrame.Angles(0, -side * LEAD * math.clamp(shot.pull * 2 - 1, 0, 1), 0)
		end
		if ride < 0 then
			-- The whip: it turns to find the folder early, then rushes in over the rooftops.
			local w = (t - WAIT) / shot.whip
			local e = inOutCubic(w)
			local spot = shot.from.Position:Lerp(eye, e) + Vector3.yAxis * shot.arc * math.sin(math.pi * e)
			camera.CFrame = CFrame.new(spot) * shot.from.Rotation:Lerp(facing(spot).Rotation, outCubic(w * 1.7))
			shot.lens = shot.fov + (LENS - shot.fov) * e + KICK * math.sin(math.pi * w)
		else
			camera.CFrame = facing(eye)
			shot.lens = LENS - CLOSER * u - 2.5 * math.exp(-7 * ride) * math.sin(11 * ride) -- (a small bump as it lands)
		end
		shot.lens += (1 - shot.pull) * TIGHT
		camera.FieldOfView = shot.lens
		shot.last = camera.CFrame
		local sharp = math.clamp((t - WAIT) / shot.whip, 0, 1) -- (the blur comes in over the whip)
		focus.FocusDistance, focus.InFocusRadius = (camera.CFrame.Position - at).Magnitude, long * 1.2
		focus.FarIntensity, focus.NearIntensity, focus.Enabled = BLUR_FAR * sharp, BLUR_NEAR * sharp, true

		-- The victory roll: the copy rolls once round its nose while the real plane hides.
		local a = ride - ROLL_AT
		if a > 0 and not shot.rolled then
			if a >= WIND_UP + ROLL + SETTLE or not shot.copy then
				unroll()
			else
				if not shot.rolling then
					shot.rolling = true
					shot.copy.Parent = workspace
					shot.folder:SetAttribute("StandIn", true) -- its moving gun pieces hide with it (WeaponMotion)
					Throw.show(shot.folder, true)
					shot.tips, shot.tipsOff = streamers(shot.span)
				end
				local angle, lift = flourish(a)
				local pose = body.CFrame * CFrame.new(0, lift, 0) * CFrame.Angles(0, 0, -side * angle)
				shot.copy:PivotTo(pose)
				shot.tips.CFrame = pose
			end
		end

		pop.Scale = camera.ViewportSize.Y / 1080 * outBack((ride - CAPTION_AT) / POP)
		gui.Enabled = ride > CAPTION_AT
	end)
end

return FoldCam
