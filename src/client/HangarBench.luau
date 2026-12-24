-- The workbench in the hangar (Alan 2026-12-24, docs/decisions/2026-12-24-one-lit-thing.md: "something that, like, guides them, like
-- guiding a flock of sheep to it"): what a player should take next stands on it, the real thing, lit and turning slowly: the gun
-- they just unlocked, or a ready-made plane. A tap: the mechanic hops over and bolts the gun on while they watch, or the plane
-- glides over and is folded on the desk (RefoldShow). In every hangar, as all its furniture; only your own ever holds something.
-- What stands on it is FirstVisit.bench's answer; HangarWalls builds it and moves the mechanic; DeskHangar takes the tap.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Aircraft = require(Root.Shared.Aircraft)
local Catalog = require(Root.Shared.Catalog).new(require(Root.Generated.Catalog), require(Root.Generated.Gameplay))
local Audio = require(script.Parent.Audio)
local Throw = require(script.Parent.LaunchThrow)
local Bench = {}

Bench.AT = Vector3.new(21.5, 0, 13) -- from the parked plane: studs right and ahead, clear of the runway, short of the mechanic
local TOP = 4.35 -- the turntable's face above the floor
local LONG = { gun = 8.4, plane = 9 } -- studs: what stands on it, along its longest side
local SLOW = 16 -- seconds a turn takes (a real shop display's)
-- The bolting, in seconds from the tap: the plane tips its belly to the mechanic as he hops over (the gun hangs under the wing: from
-- the desk's camera nobody would see it go on); the gun is in its place; three pulls on the wrench; it lies back down; the plane is
-- ready; he is home again.
local TIPPED, THERE, FIXED, PULLS, DOWN, READY, HOME = 0.6, 0.95, 1.1, { 1.2, 1.55, 1.9 }, 2.25, 2.75, 3.3
local TIP = { lift = 7.5, nose = -38, roll = 78 } -- studs up; degrees: the nose turned to the right, the right wing up
local PULL = 0.3
local TAKE = 0.6 -- a ready-made plane's way over to the desk

local function ease(a, style) return TweenService:GetValue(math.clamp(a, 0, 1), style or Enum.EasingStyle.Sine, Enum.EasingDirection.InOut) end

-- Built with HangarWalls' own `part`, in the shop stall's planks and paint.
function Bench.build(parent, at, part, shadow)
	local V, C, turn, rad = Vector3.new, CFrame.new, CFrame.Angles, math.rad
	local round, UP = Enum.PartType.Cylinder, turn(0, 0, rad(90))
	local HONEY, PALE, EDGE = Color3.fromRGB(211, 148, 86), Color3.fromRGB(240, 190, 128), Color3.fromRGB(150, 89, 51)
	local model = Instance.new("Model")
	model.Name = "Workbench"
	local function put(name, size, frame, tint, shape, material)
		local p = part(model, name, size, at * frame, tint, shape, material)
		p.CastShadow = shadow == true
		return p
	end
	local wood = Enum.Material.Wood
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do put("Leg", V(0.85, 3.4, 0.85), C(x * 3.7, 1.7, z * 1.85), EDGE, nil, wood) end
		put("Brace", V(0.4, 0.7, 3), C(x * 3.7, 1.1, 0), HONEY, nil, wood)
	end
	put("Shelf", V(7, 0.3, 3.4), C(0, 1.45, 0), HONEY, nil, wood)
	put("Apron", V(7.6, 0.8, 0.35), C(0, 3, -2.1), HONEY, nil, wood)
	put("Top", V(9.2, 0.6, 5.4), C(0, 3.7, 0), PALE, nil, wood)
	-- On the shelf: a roll of tape and a red crayon; so the bench is a bench while nothing stands on it.
	put("Tape", V(0.8, 1.5, 1.5), C(-1.9, 2, -0.3) * UP, Color3.fromRGB(246, 178, 55), round)
	put("TapeHole", V(0.82, 0.8, 0.8), C(-1.9, 2, -0.3) * UP, EDGE, round)
	put("Crayon", V(3, 0.5, 0.5), C(1.4, 1.85, -0.6) * turn(0, rad(14), 0), Color3.fromRGB(214, 62, 48), round)
	put("Turntable", V(0.3, 4.6, 4.6), C(0, 4.12, 0) * UP, Color3.fromRGB(44, 92, 168), round)
	put("Turntable", V(0.1, 4.1, 4.1), C(0, 4.3, 0) * UP, Color3.fromRGB(150, 170, 196), round)
	model.WorldPivot, model.Parent = at, parent
	return model
end

local function still(model)
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, false end
	end
	return model
end
-- The gun as it hangs on a wing (its pieces about the wing's mount), or a whole ready-made plane.
local function make(thing)
	local model = Instance.new("Model")
	model.Name = "OnBench"
	if thing.kind == "gun" then
		local pieces = Root.Assets.AircraftPieces:FindFirstChild("launcher_" .. Aircraft.look(thing.id))
		if not pieces then return nil end
		for _, piece in pieces:GetChildren() do if piece:IsA("MeshPart") then piece:Clone().Parent = model end end
	elseif not Aircraft.build(model, Catalog:classById(thing.id).loadout, Catalog, true) then return nil end
	model.WorldPivot = CFrame.identity
	return still(model)
end

-- Yours: `bench` (Bench.build's model), `floor` (under the parked plane, looking out), the light's own switch.
function Bench.new(bench, floor, parent)
	local self = {}
	local at = bench:GetPivot()
	local shown, model, middle, unit, foot -- the thing on it: its key, its model, its middle and size at scale 1, half its height as it stands
	local clock, moving = 0, nil
	local light = Instance.new("SpotLight")
	light.Face, light.Angle, light.Range, light.Brightness, light.Color, light.Enabled = Enum.NormalId.Bottom, 60, 22, 2.5, Color3.fromRGB(255, 226, 170), false
	local lamp = Instance.new("Part") -- (unseen: the light over the bench)
	lamp.Name, lamp.Size, lamp.Transparency, lamp.CFrame = "BenchLight", Vector3.new(3, 0.2, 3), 1, at * CFrame.new(0, 15, 0)
	lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.CanTouch, lamp.CastShadow, lamp.Parent = true, false, false, false, false, parent
	light.Parent = lamp
	local post = Instance.new("Part") -- (what holds it up)
	post.Name, post.Shape, post.Color, post.Material = "BenchPost", Enum.PartType.Cylinder, Color3.fromRGB(40, 30, 24), Enum.Material.SmoothPlastic
	post.Anchored, post.CanCollide, post.CanQuery, post.CanTouch, post.CastShadow, post.Transparency, post.Parent = true, false, false, false, false, 1, parent
	local function drop()
		if model then model:Destroy() end
		model, shown = nil, nil
		light.Enabled, post.Transparency = false, 1
	end
	-- `cf` is where the thing's middle goes, `k` its size (1 = as in the parts' folder).
	local function set(cf, k)
		if math.abs(model:GetScale() - k) > 1e-4 then model:ScaleTo(k) end
		model:PivotTo(cf * CFrame.new(-middle * k))
	end
	local function stand()
		local k = LONG[shown.kind] / math.max(unit.X, unit.Y, unit.Z)
		return at * CFrame.new(0, TOP + 1.1 + unit.Y * k / 2, 0) * CFrame.Angles(0, clock / SLOW * 2 * math.pi, 0), k
	end
	local turning = RunService.PreRender:Connect(function(dt)
		if shown and not moving then clock += dt; set(stand()) end
	end)
	lamp.Destroying:Once(function() turning:Disconnect() end) -- (the hangar's furniture is built anew)
	-- What stands on it now (FirstVisit.bench), or nil. Not while something is on its way to the plane.
	function self.show(thing)
		if moving or (shown and shown.key) == (thing and thing.key) then return end
		drop()
		model = thing and make(thing)
		if not model then return end
		shown, clock = thing, 0.12 * SLOW -- (it starts side on)
		local box, size = model:GetBoundingBox()
		middle, unit = box.Position, size
		local cf, k = stand()
		set(cf, k)
		foot = 1.1
		post.Size, post.CFrame, post.Transparency = Vector3.new(foot, 0.45, 0.45), at * CFrame.new(0, TOP + foot / 2, 0) * CFrame.Angles(0, 0, math.pi / 2), 0
		light.Enabled = true
		model.Parent = parent
	end
	function self.thing() return not moving and shown or nil end
	function self.model() return not moving and model or nil end

	-- The thing goes onto `plane`. fix(): it is there (the server is told: the plane gets the gun, or the desk folds the new one). done(): the plane is ready. walk(f): the mechanic's place and wrench arm each moment (HangarWalls), nil: home.
	function self.take(plane, fix, done, walk, home)
		if not model or moving then return end
		local body = plane:FindFirstChild("Root")
		local from, k = stand()
		local began, fixed, pulls = os.clock(), false, 0
		local thing = shown
		post.Transparency, light.Enabled, moving = 1, false, true
		local gun = thing.kind == "gun"
		Root:SetAttribute("Bolting", true) -- (RefoldShow: a gun going on needs no folding. FirstVisit: nothing else shows)
		-- The gun's own place on this plane (the same sums as Aircraft.build's), and the copy of the plane that tips.
		local goal, small, copy = CFrame.new(0, 1, 0), 0.6 * k, nil
		if gun then
			local look = plane:FindFirstChild("Appearance")
			local factor, fit = look and look:GetAttribute("Factor") or 1, Aircraft.fitOf(plane)
			small = factor * fit.scale
			goal = CFrame.new(Aircraft.mountOffset(thing.slot, factor, fit, thing.id) + middle * small)
			copy = Throw.planeCopy(plane)
			if copy then copy.Parent = parent end
		end
		-- How the plane lies: tipped up and back again.
		local function pose(t)
			local u = copy and (t < DOWN and ease(t / TIPPED) or 1 - ease((t - DOWN) / (READY - DOWN))) or 0
			return body.CFrame * CFrame.new(0, TIP.lift * u, 0) * CFrame.Angles(0, math.rad(TIP.nose) * u, 0) * CFrame.Angles(0, 0, math.rad(TIP.roll) * u)
		end
		-- He stands by the wing the pilot sees best, on the bench's side, facing the plane.
		local beside = floor * CFrame.new(15.5, 0, -4.5) * CFrame.Angles(0, math.rad(100), 0)
		if gun then
			walk(function(now)
				local t = now - began
				if t >= HOME then return nil end
				local u = t < THERE and t / THERE or t > DOWN and 1 - (t - DOWN) / (HOME - DOWN) or 1
				local hop = u > 0 and u < 1 and 3.2 * math.abs(math.sin(math.pi * 3 * u)) or 0
				local arm = 118
				for _, pull in PULLS do if t >= pull and t < pull + PULL then arm = 118 - 62 * math.sin(math.pi * (t - pull) / PULL) end end
				return home:Lerp(beside, ease(u)) + Vector3.yAxis * hop, arm
			end)
		end
		local link
		-- (cut: they launched meanwhile. Nothing waits for the show.)
		local function finish(cut)
			if not link.Connected then return end
			link:Disconnect()
			self.cut = nil
			if not fixed then fix() end
			if copy then
				copy:Destroy()
				if plane.Parent then Throw.show(plane, false); plane:SetAttribute("InHand", nil) end
			end
			Root:SetAttribute("Bolting", nil)
			moving = nil
			drop()
			if not cut then done() end
		end
		self.cut = function() finish(true) end
		link = RunService.PreRender:Connect(function()
			local t = os.clock() - began
			if not (body and body.Parent and model.Parent) or plane:GetAttribute("State") ~= "DESK" then finish(true); return end
			local lies = pose(t)
			if copy then
				plane:SetAttribute("InHand", true) -- (its moving pieces hide too: WeaponMotion)
				Throw.show(plane, true) -- (every frame: the new gun's own pieces arrive unhidden)
				copy:PivotTo(lies)
			end
			local u = ease(t / (gun and THERE or TAKE))
			set(from:Lerp(lies * goal, u) + Vector3.yAxis * 5 * math.sin(math.pi * u), k + (small - k) * u)
			if not gun then
				if t >= TAKE then finish() end
				return
			end
			if not fixed and t >= FIXED then
				fixed = true
				-- (what hung there comes off as the new one goes on)
				for _, piece in copy and copy:GetChildren() or {} do if piece.Name:match("^Mount" .. thing.slot .. "%f[%D]") then piece:Destroy() end end
				fix()
			end
			if PULLS[pulls + 1] and t >= PULLS[pulls + 1] then pulls += 1; Audio.play("chestMetal") end
			if t >= READY then Audio.play("service"); finish() end
		end)
	end
	return self
end

return Bench
