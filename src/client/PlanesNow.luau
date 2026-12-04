-- Every other plane drawn where it is now, not where it was (dead reckoning, shared/PlaneSync; Alan 2026-12-04).
-- Roblox's own copy of another plane arrives 0.18 s+ late (about 20 studs at our speeds), so two pilots saw each other
-- in different places and collisions looked 10-15 studs off. This client sends its own plane's pose, stamped on the
-- server clock, 20 times a second; the server sends every flying plane's latest stamped pose back; each frame every
-- other flying plane is put where that pose has flown on to by now. A new pose that disagrees with the drawn plane
-- is eased in over about a tenth of a second instead of jumping (a big gap, such as a respawn, snaps).
local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Sync = require(Root.Shared.PlaneSync)
local Now = {}
local EASE_SECONDS, SNAP_STUDS = 0.1, 25

function Now.start(getPlane)
	local planes = workspace:WaitForChild("Planes")
	local poses, stream = Root:WaitForChild("PlanePose"), Root:WaitForChild("PlaneNow")
	local me = tostring(Players.LocalPlayer.UserId)
	-- life -> {model, at, cf, v, w, drawn, drawnAt, shift (Vector3), twist (CFrame)}
	local tracks = {}
	local function modelFor(life)
		for _, model in ipairs(planes:GetChildren()) do
			if model:GetAttribute("Life") == life then return model end
		end
	end
	stream.OnClientEvent:Connect(function(data)
		local now = workspace:GetServerTimeNow()
		for _, s in ipairs(Sync.decode(data)) do
			local track = tracks[s.life]
			if not track then
				local model = modelFor(s.life)
				if not model or model.Name == me then continue end
				local body = model:FindFirstChild("Root")
				-- Eased in from Roblox's copy, so the first pose doesn't make the plane jump ahead.
				track = { model = model, shift = Vector3.zero, twist = CFrame.identity, drawn = body and body.CFrame, drawnAt = now }
				tracks[s.life] = track
			end
			if s.at < (track.at or -math.huge) then continue end -- an older pose arriving late
			if track.drawn then
				-- Keep drawing from where the plane is on screen: the gap closes over EASE_SECONDS. Compared at the moment
				-- it was drawn, not now: at 15 frames a second the plane moves 7 studs between frames.
				local fresh = Sync.predict(s.cf, s.v, s.w, (track.drawnAt or now) - s.at)
				track.shift = track.drawn.Position - fresh.Position
				track.twist = track.drawn.Rotation * fresh.Rotation:Inverse()
				if track.shift.Magnitude > SNAP_STUDS then track.shift, track.twist = Vector3.zero, CFrame.identity end
			end
			track.at, track.cf, track.v, track.w = s.at, s.cf, s.v, s.w
		end
	end)
	-- First in the frame, before the camera, HUD, aim ring and trails read where planes are.
	Run:BindToRenderStep("PlanesNow", Enum.RenderPriority.First.Value, function(dt)
		local now = workspace:GetServerTimeNow()
		local ease = math.exp(-dt / EASE_SECONDS)
		for life, track in pairs(tracks) do
			local model = track.model
			local body = model.Parent and model:FindFirstChild("Root")
			-- A plane not flying, or with no pose for longer than we'd guess ahead, goes back to Roblox's copy.
			if not body or model:GetAttribute("Life") ~= life or model:GetAttribute("State") ~= "FLYING" or now - track.at > Sync.MAX_AHEAD then
				tracks[life] = nil
				continue
			end
			track.shift *= ease
			track.twist = CFrame.identity:Lerp(track.twist, ease)
			local at = Sync.predict(track.cf, track.v, track.w, now - track.at)
			track.drawn, track.drawnAt = CFrame.new(at.Position + track.shift) * (track.twist * at.Rotation), now
			body.CFrame = track.drawn
			-- Its speed too: Roblox's copy reads a wrong velocity once we move the plane, and the aim ring, trails and
			-- sounds lead or follow planes by it (Alan 2026-12-04: the aim ring was off).
			body.AssemblyLinearVelocity = Sync.velocity(track.v, track.w, now - track.at)
			body.AssemblyAngularVelocity = track.w
		end
	end)
	-- Our own plane's pose, true on this client right after its physics step.
	local sent = 0
	Run.PostSimulation:Connect(function()
		local plane = getPlane()
		local body = plane and plane.Parent and plane:FindFirstChild("Root")
		if not body or plane:GetAttribute("State") ~= "FLYING" then return end
		local now = workspace:GetServerTimeNow()
		if now - sent < Sync.SEND_SECONDS then return end
		sent = now
		poses:FireServer(plane:GetAttribute("Life"), now, body.CFrame, body.AssemblyLinearVelocity, body.AssemblyAngularVelocity)
	end)
end
return Now
