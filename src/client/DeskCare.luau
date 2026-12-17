-- The repair and the refill at your desk, as something you can watch (Alan 2026-12-17, backlog B14; the beats are his yes):
--   Repair (the 3 s it takes): a strip of tape slaps onto the left wing, one onto the right, one across the body; the plane
--   dips at each, then shakes itself once. The tape stays on until you leave the desk.
--   Refill (2 s): crayon wind curls up under the wings, the plane floats up off the desk, wobbles, and settles as the wind
--   fades. Nothing stays.
-- On this screen only, on a copy (LaunchThrow.planeCopy) while the real plane hides, as in the refold (RefoldShow).
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Gameplay = require(Root.Generated.Gameplay)
local Assets = require(Root.Shared.UIAssets)
local Throw = require(script.Parent.LaunchThrow)

local Care = {}
local TAPE, TAPE_SHAPE = Assets.ingame.tapeLabel, 3.6 -- our paper tape, its torn ends drawn; how many times as long as it is wide
local SWIRL = "rbxassetid://85637394548007" -- the fans' crayon swirl (FanWind)
local SLAPS, FALL, DIP = { 0.35, 1.05, 1.75 }, 0.16, 0.5 -- seconds: when each strip lands, its fall, the dip after it
local SHAKE = 2.4 -- seconds: the shake at the end of a repair
local RISE = 1.5 -- studs the wind lifts the plane

-- Where the three strips go, in the plane's own frame: { where, along }. Found by looking down on the copy itself, so they
-- lie on any body, wing or skin.
local function places(copy, size)
	local body = copy.PrimaryPart.CFrame
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { copy }
	for _, piece in copy:GetChildren() do if piece:IsA("BasePart") and piece ~= copy.PrimaryPart then piece.CanQuery = true end end
	local found = {}
	for i, spot in { { -0.27, 0.12, 24 }, { 0.27, 0.12, -24 }, { 0, -0.08, 90 } } do
		local from = body * Vector3.new(spot[1] * size.X, size.Y + 4, spot[2] * size.Z)
		local hit = workspace:Raycast(from, body.UpVector * -(size.Y * 2 + 8), params)
		local at = hit and body:PointToObjectSpace(hit.Position) or Vector3.new(spot[1] * size.X, 0.4, spot[2] * size.Z)
		local up = hit and body:VectorToObjectSpace(hit.Normal) or Vector3.yAxis
		if up.Y < 0.5 then up = Vector3.yAxis end
		local side = CFrame.Angles(0, math.rad(spot[3]), 0).ZVector
		found[i] = CFrame.fromMatrix(at + up * 0.06, up:Cross(side).Unit, up)
	end
	for _, piece in copy:GetChildren() do if piece:IsA("BasePart") then piece.CanQuery = false end end
	return found
end

local function strip(long)
	local part = Instance.new("Part")
	part.Name, part.Size, part.Transparency = "DeskTape", Vector3.new(long, 0.05, long / TAPE_SHAPE), 1
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	local print = Instance.new("Decal")
	print.Face, print.Texture, print.Parent = Enum.NormalId.Top, TAPE, part
	return part
end

local function wind(size)
	local base = Instance.new("Part")
	base.Name, base.Size, base.Transparency = "DeskWind", Vector3.new(size.X * 0.8, 0.2, size.Z * 0.6), 1
	base.Anchored, base.CanCollide, base.CanQuery, base.CanTouch = true, false, false, false
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Rate, e.LightInfluence, e.EmissionDirection = SWIRL, 16, 0.1, Enum.NormalId.Top
	e.Speed, e.Lifetime, e.SpreadAngle = NumberRange.new(4, 7), NumberRange.new(0.6, 0.9), Vector2.new(25, 25)
	e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-90, 90)
	e.Size = NumberSequence.new(1.2, 3)
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.1), NumberSequenceKeypoint.new(0.7, 0.3), NumberSequenceKeypoint.new(1, 1) })
	e.Parent = base
	return base, e
end

local function ease(x, style, way) return TweenService:GetValue(math.clamp(x, 0, 1), style, way) end

-- getPlane() returns your plane model; play = Audio.play.
function Care.start(getPlane, play)
	local show -- { plane, job, at, copy, size, pieces, spots, landed, wind, blow }
	local tapes, taped = {}, nil -- the strips on the plane now, each { part, at (in the plane's frame) }, and the plane they are on

	local function peel()
		for _, tape in tapes do tape.part:Destroy() end
		tapes, taped = {}, nil
	end
	local function stop()
		if not show then return end
		show.copy:Destroy()
		if show.wind then show.wind:Destroy() end
		-- (a launch throw that began meanwhile has the plane hidden for itself, and shows it again when it ends)
		if show.plane.Parent and not Root:GetAttribute("Cutscene") then
			Throw.show(show.plane, false)
			show.plane:SetAttribute("InHand", nil)
		end
		show = nil
	end
	local function begin(plane, job)
		local copy, size = Throw.planeCopy(plane)
		if not copy then return end
		copy.Parent = workspace
		show = { plane = plane, job = job, at = os.clock(), copy = copy, size = size, pieces = {}, landed = 0 }
		for _, piece in copy:GetChildren() do
			if piece:IsA("BasePart") and piece ~= copy.PrimaryPart then table.insert(show.pieces, { part = piece, at = plane.Root.CFrame:ToObjectSpace(piece.CFrame) }) end
		end
		if job == "repair" then
			peel()
			taped, show.spots = plane, places(copy, size)
		else
			show.wind, show.blow = wind(size)
			show.wind.CFrame, show.wind.Parent = plane.Root.CFrame * CFrame.new(0, -0.5, 0), workspace
			play("testFlightWhoosh")
		end
	end

	local function frame()
		local plane = getPlane()
		local atDesk = plane and plane.Parent and plane:GetAttribute("State") == "DESK" and plane:FindFirstChild("Root") ~= nil
		local away = not atDesk or Root:GetAttribute("Cutscene") == true
		if #tapes > 0 and (away or taped ~= plane or Root:GetAttribute("Refolding")) then peel() end
		local job = not away and plane:GetAttribute("ServiceBusy") and plane:GetAttribute("Service")
		if job ~= "repair" and job ~= "refill" then job = nil end
		if show and (show.plane ~= plane or show.job ~= job) then stop() end
		if job and not show then begin(plane, job) end
		if not atDesk then return end
		local move = CFrame.identity -- how the copy moves, in the plane's own frame
		if show then
			plane:SetAttribute("InHand", true) -- its guns' moving pieces hide with it (WeaponMotion), as in the launch throw
			Throw.show(plane, true)
			local t = os.clock() - show.at
			if show.job == "repair" then
				for i, spot in show.spots do
					local lands = SLAPS[i]
					if t >= lands - FALL and not tapes[i] then
						tapes[i] = { part = strip(math.clamp(show.size.X * (i == 3 and 0.3 or 0.26), 2, 5)), at = spot }
						tapes[i].part.Parent = workspace
					end
					if t >= lands and show.landed < i then show.landed = i; play("foldFlap") end
					if tapes[i] then tapes[i].up = (1 - ease((t - lands + FALL) / FALL, Enum.EasingStyle.Quad, Enum.EasingDirection.In)) * 4 end
					local after = (t - lands) / DIP
					if after > 0 and after < 1 then -- pushed down by the slap, over to its side, and back
						local push = math.sin(after * math.pi) * (1 - after * 0.5)
						move *= CFrame.new(0, -0.3 * push, 0) * CFrame.Angles(0, 0, math.rad(i == 1 and 6 or i == 2 and -6 or 0) * push)
					end
				end
				local s = (t - SHAKE) / 0.45
				if s > 0 and s < 1 then move *= CFrame.Angles(0, 0, math.rad(4) * math.sin(s * math.pi * 6) * (1 - s)) end
			else
				local long = Gameplay.service.refill_seconds
				show.blow.Enabled = t < long * 0.55
				local lift = ease(t / 0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.Out) * (1 - ease((t - long * 0.65) / (long * 0.3), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut))
				move = CFrame.new(0, RISE * lift, 0) * CFrame.Angles(math.rad(3) * math.sin(t * 5) * lift, 0, math.rad(5) * math.sin(t * 7) * lift)
			end
			local base = plane.Root.CFrame * move
			for _, piece in show.pieces do piece.part.CFrame = base * piece.at end
		end
		for _, tape in tapes do tape.part.CFrame = plane.Root.CFrame * move * tape.at * CFrame.new(0, tape.up or 0, 0) end
	end
	RunService.RenderStepped:Connect(function()
		local ok, problem = pcall(frame)
		if not ok then -- never leave the plane hidden
			warn("DeskCare: " .. tostring(problem))
			pcall(stop)
			show = nil
			pcall(peel)
		end
	end)
end

return Care
