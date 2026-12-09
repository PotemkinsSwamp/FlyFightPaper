-- Rocket Smoke prototype (test copy only): on the player's own plane, and on a harmless dummy plane flying a
-- rounded square ahead of them, so the trail can be seen from your own seat and from behind.
if _G.RocketStop then _G.RocketStop() end
local RS = game:GetService("RunService")
local R = game.ReplicatedStorage.FlyFightPaper
local Aircraft = require(R.Shared.Aircraft)
local Catalog = require(R.Shared.Catalog).new(require(R.Generated.Catalog), require(R.Generated.Gameplay))
local P = {}
_G.RocketParams = P
local function p(k, v) if P[k] == nil then P[k] = v end return P[k] end
local FAR = CFrame.new(0, 1e5, 0)
local folder = Instance.new("Folder"); folder.Name = "RocketTest"; folder.Parent = workspace
local function part(mat)
	local b = Instance.new("Part")
	b.Shape = Enum.PartType.Ball; b.Material = mat or Enum.Material.SmoothPlastic
	b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch, b.CastShadow = true, false, false, false, false
	b.TopSurface, b.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	b.CFrame = FAR; b.Parent = folder
	return b
end
local rng = Random.new()
local function lerpc(a, b, t) return a:Lerp(b, math.clamp(t, 0, 1)) end
local WHITE_HOT, YELLOW, ORANGE = Color3.fromRGB(255, 250, 220), Color3.fromRGB(255, 214, 90), Color3.fromRGB(255, 128, 30)
local RINGC = Color3.fromRGB(236, 242, 255)
local WARM, SMOKE = Color3.fromRGB(255, 196, 140), Color3.fromRGB(246, 244, 240)
local spare = {}
local function puff() return table.remove(spare) or part() end
local function release(b) b.Material = Enum.Material.SmoothPlastic; b.CFrame = FAR; table.insert(spare, b) end

-- Fair play: smoke between the camera and the plane it belongs to turns see-through (other people's planes only).
local function clear(fair, eye, target, span, at, radius, t)
	if not fair then return t end
	local d = target - eye
	local len = d.Magnitude
	if len < 1 then return t end
	local u = d / len
	local s = (at - eye):Dot(u)
	if s < -radius or s > len + radius then return t end
	local off = ((at - eye) - u * s).Magnitude
	local need = radius + span * 0.6 * math.clamp(s / len, 0, 1) + 1
	local k = math.clamp((need + 3 - off) / 3, 0, 1)
	-- small young smoke right behind the plane hides almost nothing: it stays, so the fire flows into the plume
	k *= math.clamp((radius * 2 - p("clearFrom", 3)) / p("clearRamp", 4), 0, 1)
	return t + (1 - t) * k
end

local function newTrail(fair)
	local T = { fair = fair, puffs = {}, rings = {}, flame = {}, owed = 0, cycleStart = 0, stage = 0 }
	for i = 1, 26 do
		local k = (i - 1) / 25
		local outer = part(Enum.Material.Neon)
		outer.Color = lerpc(YELLOW, ORANGE, k); outer.Transparency = 0.3 + 0.5 * k
		local inner = part(Enum.Material.Neon)
		inner.Color = lerpc(WHITE_HOT, YELLOW, k); inner.Transparency = 0.05 + 0.4 * k
		T.flame[i] = { outer = outer, inner = inner, k = k }
	end
	-- cf: the plane's frame now (nil = not flying); tailAt, len, span: its tail in its own frame and its size.
	function T.step(clock, dt, cf, tailAt, LEN, SPAN, eye)
		local target = cf and cf.Position or T.lastPos or Vector3.zero
		if not cf then
			for _, f in T.flame do f.outer.CFrame = FAR; f.inner.CFrame = FAR end
			T.last = nil
		else
			T.lastPos = cf.Position
			local tail = cf * tailAt
			local back, fwd = -cf.LookVector, cf.LookVector
			local flen = LEN * p("flameLen", 0.55)
			for _, f in T.flame do
				local w = (1 - f.k * p("taper", 0.8)) * p("flameW", 2.0) * (0.92 + 0.16 * math.noise(clock * 9, f.k * 3))
				local at = tail + back * (f.k * flen + 0.3)
				f.outer.Size = Vector3.one * w * 1.35
				f.inner.Size = Vector3.one * w * 0.75
				f.outer.CFrame = CFrame.new(at); f.inner.CFrame = CFrame.new(at - back * 0.1)
			end
			local birth = tail + back * flen * 0.8
			if T.last and (birth - T.last).Magnitude < 60 then
				local shift = birth - T.last
				T.owed += shift.Magnitude * p("puffsPerStud", 2.2)
				while T.owed >= 1 do
					T.owed -= 1
					local t = rng:NextNumber()
					local side = rng:NextUnitVector(); side = (side - fwd * side:Dot(fwd))
					local big = rng:NextNumber(0.55, 1.45)
					table.insert(T.puffs, { b = puff(), at = T.last + shift * t + side * 0.5, born = clock - dt * (1 - t),
						out = side * p("swell", 6) * rng:NextNumber(0.3, 1),
						life = rng:NextNumber(0.8, 1) * p("puffLife", 0.95), s0 = big * 1.4, s1 = big * p("puffEnd", 9),
						drift = rng:NextUnitVector() * 1.5 })
				end
			end
			T.last = birth
			local gap, pause, rlife = p("ringGap", 0.35), p("ringPause", 1.0), p("ringLife", 1.0)
			local tc = clock - T.cycleStart
			if tc >= gap * 2 + rlife + pause then T.cycleStart = clock; tc = 0; T.stage = 0 end
			if T.stage < 3 and tc >= T.stage * gap then
				T.stage += 1
				local diam = SPAN * ({ 0.6, 1.0, 1.4 })[T.stage]
				local n = p("ringBalls", 40)
				local balls, lumps = {}, {}
				for j = 1, n do balls[j] = puff(); lumps[j] = 1 + 0.15 * rng:NextNumber(-1, 1) end
				table.insert(T.rings, { balls = balls, lumps = lumps, centre = tail + back * flen * 0.6, frame = cf.Rotation, born = clock, r = diam / 2, n = n })
			end
		end
		for i = #T.puffs, 1, -1 do
			local q = T.puffs[i]
			local k = (clock - q.born) / q.life
			if k >= 1 then release(q.b); T.puffs[i] = T.puffs[#T.puffs]; T.puffs[#T.puffs] = nil
			else
				local size = q.s0 + (q.s1 - q.s0) * k ^ 1.3
				q.b.Size = Vector3.one * size
				local hot = k < 0.12
				q.b.Material = if hot then Enum.Material.Neon else Enum.Material.SmoothPlastic
				q.b.Color = if hot then lerpc(Color3.fromRGB(255, 190, 90), Color3.fromRGB(255, 225, 180), k / 0.12) else lerpc(WARM, SMOKE, k / p("warmShare", 0.2))
				local at = q.at + q.drift * (clock - q.born) + q.out * k ^ 0.8
				q.b.Transparency = clear(T.fair, eye, target, SPAN, at, size / 2, if k > 0.55 then (k - 0.55) / 0.45 else 0)
				q.b.CFrame = CFrame.new(at)
			end
		end
		for i = #T.rings, 1, -1 do
			local g = T.rings[i]
			local k = (clock - g.born) / p("ringLife", 1.0)
			if k >= 1 then for _, b in g.balls do release(b) end; table.remove(T.rings, i)
			else
				local pop = math.min(1, (clock - g.born) / 0.09)
				local r = g.r * (0.55 + 0.45 * pop) * (1 + k)
				local thick = g.r * p("ringThick", 0.32) * (1 + 0.5 * k)
				local base = p("ringClear", 0.15)
				local tr = base + (1 - base) * math.max(0, k - 0.3) / 0.7
				local flash = math.max(0, 1 - (clock - g.born) / 0.15)
				for j, b in g.balls do
					local a = (j / g.n) * math.pi * 2 + k * 0.6
					local size = thick * g.lumps[j]
					local at = g.centre + g.frame:VectorToWorldSpace(Vector3.new(math.cos(a) * r, math.sin(a) * r, (g.lumps[j] - 1) * thick))
					b.Size = Vector3.one * size
					b.Color = RINGC:Lerp(Color3.fromRGB(255, 236, 190), flash * 0.6)
					b.Transparency = clear(T.fair, eye, target, SPAN, at, size / 2, tr)
					b.CFrame = CFrame.new(at)
				end
			end
		end
	end
	return T
end

local function measure(model, cf)
	local box, size = model:GetBoundingBox()
	local rel = cf:ToObjectSpace(box)
	local ext = rel.Rotation * size
	local LEN, SPAN = math.abs(ext.Z), math.abs(ext.X)
	return Vector3.new(0, rel.Position.Y, rel.Position.Z + LEN / 2), LEN, SPAN
end

-- The dummy: a plain plane flying a rounded square, never fighting (it is not one of the game's planes).
local dummy = Instance.new("Model"); dummy.Name = "TrailDummy"; dummy.Parent = folder
local droot = Instance.new("Part"); droot.Name = "Root"; droot.Anchored = true; droot.CanCollide = false; droot.CanQuery = false; droot.Transparency = 1
droot.Size = Vector3.new(2, 1, 6); droot.Parent = dummy; dummy.PrimaryPart = droot
Aircraft.build(dummy, Catalog:starterLoadout(), Catalog, true)
for _, d in dummy:GetDescendants() do if d:IsA("BasePart") then d.CanQuery = false; d.CanTouch = false end end
local dTail, dLen, dSpan = measure(dummy, droot.CFrame)
dummy:PivotTo(FAR)
local path, total -- points of a rounded square, and its length
local function makePath(centre)
	local half, R = p("square", 130), p("corner", 45)
	path = {}
	local corners = { Vector3.new(half - R, 0, half - R), Vector3.new(-(half - R), 0, half - R), Vector3.new(-(half - R), 0, -(half - R)), Vector3.new(half - R, 0, -(half - R)) }
	for c = 1, 4 do
		local a0 = (c - 1) * math.pi / 2
		for i = 0, 12 do
			local a = a0 + i / 12 * math.pi / 2
			table.insert(path, centre + corners[c] + Vector3.new(math.cos(a), 0, math.sin(a)) * R)
		end
	end
	table.insert(path, path[1])
	total = 0
	for i = 2, #path do total += (path[i] - path[i - 1]).Magnitude end
end
local function along(s)
	s %= total
	for i = 2, #path do
		local seg = path[i] - path[i - 1]
		local l = seg.Magnitude
		if s <= l then return path[i - 1] + seg * (s / l), seg.Unit end
		s -= l
	end
	return path[1], (path[2] - path[1]).Unit
end

local mine, theirs = newTrail(false), newTrail(true)
local me = tostring(game.Players.LocalPlayer.UserId)
local clock, s, measuredAt, myTail, myLen, mySpan = 0, 0, -1, Vector3.zero, 8, 8
local conn
conn = RS.RenderStepped:Connect(function(dt)
	if P.paused then return end
	clock += dt
	local eye = workspace.CurrentCamera.CFrame.Position
	local planes = workspace:FindFirstChild("Planes")
	local plane = planes and planes:FindFirstChild(me)
	local root = plane and plane:FindFirstChild("Root")
	local flying = root and plane:GetAttribute("State") == "FLYING" and not plane:GetAttribute("InHand")
	if flying and clock - measuredAt > 1 then
		measuredAt = clock
		myTail, myLen, mySpan = measure(plane:FindFirstChild("Appearance") or plane, root.CFrame)
	end
	mine.step(clock, dt, flying and root.CFrame or nil, myTail, myLen, mySpan, eye)
	if flying and not path then -- the square starts just ahead of you, at your height
		local look = root.CFrame.LookVector * Vector3.new(1, 0, 1)
		makePath(root.Position + (if look.Magnitude > 0.1 then look.Unit else Vector3.xAxis) * (p("square", 130) + 40))
	end
	if path then
		s += p("dummySpeed", 85) * dt
		local pos, dir = along(s)
		local cf = CFrame.lookAlong(pos, dir)
		local ahead = select(2, along(s + 20))
		local turn = dir:Cross(ahead).Y -- bank into the corners
		cf *= CFrame.Angles(0, 0, math.clamp(-turn * 2.5, -0.6, 0.6))
		dummy:PivotTo(cf)
		local chaser = P.chaser and (cf * Vector3.new(0, 3, P.chaser)) -- a pretend chaser this far behind (for measuring)
		_G.RocketDummyCf, _G.RocketChaserEye = cf, chaser
		theirs.step(clock, dt, cf, dTail, dLen, dSpan, chaser or eye)
	end
end)
_G.RocketStop = function() conn:Disconnect(); folder:Destroy() end
_G.RocketRestartSquare = function() path = nil end
_G.RocketStartSquare = function(at) makePath(at) end
return "ready"
