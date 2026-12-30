-- Other planes fly on while no word of them comes (Alan 2026-12-27: "They were freezing and then teleporting"). Roblox stops a plane in the
-- air when the connection or the server stalls, then jumps it to where it has got to. Here it keeps its last speed and turn instead, and
-- once word is back it is eased over to where Roblox has it. Measured on bots, how far off after 0.3 s: 31 studs frozen, 4 flown on; after
-- 1 s, 95 and 27 (docs/systems/performance.md). While word comes in, a plane is drawn exactly where Roblox has it.
-- Roblox's own body can't be moved for this: each move here makes it drop a quarter second of its own (measured the same day: the planes
-- stuck). So on this screen the plane hangs on a second body, which takes the name Root; Roblox's is called Flown here and only read.
local Run = game:GetService("RunService")
local Rooms = require(game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper").Shared.Rooms)
local Glide = { flown = {}, gliding = {} } -- plane -> Roblox's body of it; plane -> its speed, while it is drawn elsewhere
local LATE = 0.06 -- seconds without a new place before it flies on (a frame or two is nothing)
local MOST = 1.2 -- and for how long; after that it waits, as before
local TURN = 0.5 -- its turn dies away over about this long: nobody turns the same way for ever
local EASE = 0.25 -- seconds to ease over to where it is, but never closing faster than half its own speed: it doesn't stop or fly backwards
local SLOW = 10 -- studs a second: no plane flies this slowly
local HOP = 5 -- studs from where it should be, all in one frame: eased over too, with no stop before it (a normal frame is off by one or two)
local JUMP = 150 -- studs: further off than this is another flight, not a gap

local function turned(w: Vector3, dt: number): CFrame
	local angle = w.Magnitude * dt
	return angle > 1e-5 and CFrame.fromAxisAngle(w.Unit, angle) or CFrame.identity
end

-- One frame of one plane. at, v, w: where Roblox has it, its speed and its turn. `free(from, to)`: is the way clear?
-- Gives where to draw it, or nil: where Roblox has it. t keeps: real (Roblox's last place), cf (that flown on to now), v, w, age,
-- on, shift + twist (how far what is drawn is from cf).
function Glide.step(t, at: CFrame, v: Vector3, w: Vector3, dt: number, free): CFrame?
	if not t.real then t.real, t.cf, t.v, t.w, t.age = at, at, v, w, 0; return nil end
	local age = t.age + dt
	-- (after a gap Roblox plays what it missed first too slowly, then too fast, and calls the speed 0 all the while: no word yet)
	local word = (at.Position - t.real.Position).Magnitude > 1e-3 and (v.Magnitude > SLOW or t.v.Magnitude <= SLOW or age > MOST)
	if age < MOST then
		local turn = turned(t.w * math.exp(-age / TURN), dt)
		local speed = turn:VectorToWorldSpace(t.v)
		local to = t.cf.Position + speed * dt
		if word or not t.on or free(t.cf.Position, to) then t.cf, t.v = CFrame.new(to) * turn * t.cf.Rotation, speed end
	end
	if word then
		if not t.on and (t.cf.Position - at.Position).Magnitude > HOP then t.on, t.shift, t.twist = true, Vector3.zero, CFrame.identity end
		if t.on then
			t.shift += t.cf.Position - at.Position
			t.twist = t.twist * t.cf.Rotation * at.Rotation:Inverse()
			if t.shift.Magnitude > JUMP then t.shift, t.twist = Vector3.zero, CFrame.identity end
		end
		t.real, t.cf, t.v, t.w, age = at, at, v, w, 0
	elseif not t.on and age > LATE and t.v.Magnitude > SLOW then
		t.on, t.shift, t.twist = true, at.Position - t.cf.Position, at.Rotation * t.cf.Rotation:Inverse()
	end
	t.age = age
	if not t.on then return nil end
	local off = t.shift.Magnitude
	if off > 0 then t.shift *= math.max(math.exp(-dt / EASE), 1 - 0.5 * t.v.Magnitude * dt / off, 0) end
	t.twist = CFrame.identity:Lerp(t.twist, math.exp(-dt / EASE))
	if word and t.shift.Magnitude < 0.5 then t.on = false; return nil end
	return CFrame.new(t.cf.Position + t.shift) * (t.twist * t.cf.Rotation)
end

-- How fast a plane goes, by its Root. Over a gap Roblox calls it 0, or what it was long ago.
function Glide.velocity(root: BasePart): Vector3
	return Glide.gliding[root.Parent] or root.AssemblyLinearVelocity
end

-- The second body, in Roblox's place and jointed to it: Roblox carries both, and only the joint is bent to draw the plane elsewhere.
local function stand(model, flown)
	local root, joint = Instance.new("Part"), Instance.new("Weld")
	root.Size, root.CFrame, root.Transparency, root.Massless, root.RootPriority = flown.Size, flown.CFrame, 1, true, -127
	root.CanCollide, root.CanTouch, root.CanQuery, root.CastShadow = false, false, false, false
	joint.Part0, joint.Part1, joint.Parent = flown, root, root
	flown.Name, root.Name, root.Parent, model.PrimaryPart = "Flown", "Root", model, root
	return root, joint
end
-- What is seen moves over from Roblox's body to ours: the pieces by their welds, and the name tag, smoke and shreds. (The hidden hit
-- shapes stay: nobody rams a plane that is drawn elsewhere.) Only while the joint is straight: a weld keeps two parts as far apart as
-- it finds them.
local function hang(model, flown, root)
	local look = model:FindFirstChild("Appearance")
	for _, weld in look and look:GetDescendants() or {} do
		if weld:IsA("WeldConstraint") and weld.Part0 == flown then weld.Part0 = root end
	end
	for _, child in flown:GetChildren() do
		if not (child:IsA("Constraint") or child:IsA("Attachment")) then child.Parent = root end
	end
	root.Size = flown.Size
end

function Glide.start()
	local planes, me, tracks = workspace:WaitForChild("Planes"), tostring(game:GetService("Players").LocalPlayer.UserId), {}
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { planes }
	local function free(from, to) return Rooms.raycast(from, (to - from) * 3, params) == nil end -- (it stops short of a wall)
	local function forget(model)
		local t = tracks[model]
		if t then t.added:Disconnect(); t.root:Destroy() end
		tracks[model], Glide.flown[model], Glide.gliding[model] = nil, nil, nil
	end
	planes.ChildRemoved:Connect(forget)
	-- First in the frame, before the camera, the aim ring and the trails read where planes are.
	Run:BindToRenderStep("PlaneGlide", Enum.RenderPriority.First.Value, function(dt)
		for _, model in planes:GetChildren() do
			if model.Name == me then continue end
			local t = tracks[model]
			if t and t.flown.Parent ~= model then forget(model); t = nil end -- (it streamed out)
			if not t then
				local flown = model:FindFirstChild("Root")
				if not flown then continue end
				t = { flown = flown, hung = 0, at = {} }
				t.root, t.joint = stand(model, flown)
				t.added = model.DescendantAdded:Connect(function(thing)
					if thing:IsA("WeldConstraint") or thing.Parent == flown then t.hung = 0 end
				end)
				tracks[model], Glide.flown[model] = t, flown
			end
			local flown, drawn, at = t.flown, nil, nil
			if model:GetAttribute("State") == "FLYING" and not flown.Anchored then
				at = flown.CFrame
				drawn = Glide.step(t.at, at, flown.AssemblyLinearVelocity, flown.AssemblyAngularVelocity, dt, free)
			elseif t.at.real then
				t.at = {}
			end
			if drawn then
				t.joint.C0 = at:ToObjectSpace(drawn)
				Glide.gliding[model] = t.at.v
			elseif Glide.gliding[model] then
				t.joint.C0 = CFrame.identity
				Glide.gliding[model] = nil
			end
			if not drawn and t.hung < 0.3 then -- (what has just come in is given a few frames to take its place on Roblox's body)
				local before = t.hung
				t.hung += dt
				if before == 0 or t.hung >= 0.3 then hang(model, flown, t.root) end
			end
		end
	end)
end
return Glide
