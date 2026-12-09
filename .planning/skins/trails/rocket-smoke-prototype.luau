-- Rocket Smoke prototype v2 (test copy only): on the player's own plane, and on a harmless dummy plane flying a loop
-- round the whole town over the rooftops, so the trail can be seen from your own seat and from behind.
-- v2 (approved beats, 2026-12-09): longer brighter fire with a nozzle glow; a thick white plume off the flame (Alan after flying v2:
-- "that thick white plumage"; it fades next to your camera and goes see-through for chasers); three thin
-- vapor rings with a faint rainbow edge on a loop; a vapor cone flashes round the plane on the third boom; your own
-- rings and cone stay faint. Fair play: anything between a camera and another plane goes see-through.
-- Needs game.ReplicatedStorage.RS_RingA (free Creator Store ring 471124085, a thin round tube). The vapor cone is an
-- open bell made in code: every free Creator Store cone has a closed base that would cap the plane from behind.
if _G.RocketStop then _G.RocketStop() end
local RS = game:GetService("RunService")
local R = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local Aircraft = require(R.Shared.Aircraft)
local Catalog = require(R.Shared.Catalog).new(require(R.Generated.Catalog), require(R.Generated.Gameplay))
local RING = game.ReplicatedStorage:WaitForChild("RS_RingA"):FindFirstChildWhichIsA("MeshPart", true)
local P = _G.RocketParams or {}
_G.RocketParams = P
local function p(k, v) if P[k] == nil then P[k] = v end return P[k] end
local FAR = CFrame.new(0, 1e5, 0)
local folder = Instance.new("Folder"); folder.Name = "RocketTest"; folder.Parent = workspace
local function setup(b)
	b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch, b.CastShadow = true, false, false, false, false
	b.CFrame = FAR; b.Parent = folder
	return b
end
local function ball(mat)
	local b = Instance.new("Part")
	b.Shape = Enum.PartType.Ball; b.Material = mat or Enum.Material.SmoothPlastic
	b.TopSurface, b.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	return setup(b)
end
local rng = Random.new()
local function lerpc(a, b, t) return a:Lerp(b, math.clamp(t, 0, 1)) end
local WHITE_HOT, YELLOW, ORANGE = Color3.fromRGB(255, 252, 235), Color3.fromRGB(255, 220, 100), Color3.fromRGB(255, 120, 25)
local VAPOR = Color3.fromRGB(240, 246, 255)
local WARM_EDGE, COOL_EDGE = Color3.fromRGB(255, 170, 200), Color3.fromRGB(150, 225, 255)
local WARM, SMOKE = Color3.fromRGB(255, 214, 170), Color3.fromRGB(250, 250, 252)
local spareBalls, spareRings = {}, {}
local function puff() return table.remove(spareBalls) or ball() end
local function releaseBall(b) b.Material = Enum.Material.SmoothPlastic; b.CFrame = FAR; table.insert(spareBalls, b) end
local function ring()
	local r = table.remove(spareRings)
	if not r then r = setup(RING:Clone()); r.Material = Enum.Material.SmoothPlastic end
	return r
end
local function releaseRing(r) r.CFrame = FAR; table.insert(spareRings, r) end
-- The vapor cone: an open bell made in code (no closed base, so it never caps the plane from behind). Bright and
-- faintly rainbow at its front lip, fading to nothing at its back edge. Unit size: radius 1 at the back, z -1..1.
local function makeCone()
	local AssetService = game:GetService("AssetService")
	local em = AssetService:CreateEditableMesh()
	local N, M, rows = 40, 8, {}
	for i = 0, M do
		local t = i / M
		local r = 0.3 + 0.7 * math.sqrt(t)
		local alpha = (1 - t) ^ 1.5 * math.min(1, 0.35 + t * 6)
		rows[i] = {}
		for j = 0, N - 1 do
			local a = j / N * math.pi * 2
			local tint = if i <= 1 then Color3.fromHSV(j / N, 0.22, 1) else VAPOR
			rows[i][j] = { v = em:AddVertex(Vector3.new(math.cos(a) * r, math.sin(a) * r, t * 2 - 1)), c = em:AddColor(tint, alpha) }
		end
	end
	for i = 1, M do
		for j = 0, N - 1 do
			local a, b, c, d = rows[i - 1][j], rows[i - 1][(j + 1) % N], rows[i][(j + 1) % N], rows[i][j]
			local f = em:AddTriangle(a.v, b.v, c.v); em:SetFaceColors(f, { a.c, b.c, c.c })
			f = em:AddTriangle(a.v, c.v, d.v); em:SetFaceColors(f, { a.c, c.c, d.c })
		end
	end
	local part = AssetService:CreateMeshPartAsync(Content.fromObject(em), { CollisionFidelity = Enum.CollisionFidelity.Box })
	part.DoubleSided = true; part.Material = Enum.Material.SmoothPlastic; part.Color = Color3.new(1, 1, 1)
	return part
end
local CONE = makeCone()

-- Fair play for a ball: see-through when it sits between the camera and the plane.
local function clearBall(on, eye, target, span, at, radius, t)
	if not on then return t end
	local d = target - eye
	local len = d.Magnitude
	if len < 1 then return t end
	local u = d / len
	local s = (at - eye):Dot(u)
	if s < -radius or s > len + radius then return t end
	local off = ((at - eye) - u * s).Magnitude
	local need = radius + span * 0.6 * math.clamp(s / len, 0, 1) + 1
	local k = math.clamp((need + 3 - off) / 3, 0, 1)
	return t + (1 - t) * k
end
-- Fair play for a ring: see-through only where the line from the camera to the plane crosses its band (the plane
-- seen through the hole stays visible, so the ring stays).
local function clearRing(on, eye, target, span, centre, axis, r, tube, t)
	if not on then return t end
	local d = target - eye
	local den = d:Dot(axis)
	if math.abs(den) < 1e-3 then return t end
	local s = (centre - eye):Dot(axis) / den
	if s < 0 or s > 1 then return t end
	local miss = math.abs(((eye + d * s) - centre).Magnitude - r) - tube / 2 - span * 0.45
	local k = math.clamp(1 - miss / 3, 0, 1)
	return t + (1 - t) * k
end

local function newTrail(other) -- other: it belongs to someone else's plane (full look, fair play to your camera)
	local T = { other = other, puffs = {}, rings = {}, flame = {}, cone = {}, owed = 0, cycleStart = 0, stage = 0, coneAt = -9 }
	local NF = 30
	for i = 1, NF do
		local k = (i - 1) / (NF - 1)
		local outer = ball(Enum.Material.Neon)
		outer.Color = lerpc(YELLOW, ORANGE, k * 1.3); outer.Transparency = 0.35 + 0.5 * k
		local inner = ball(Enum.Material.Neon)
		inner.Color = lerpc(WHITE_HOT, YELLOW, k * 1.4); inner.Transparency = 0.0 + 0.55 * k
		T.flame[i] = { outer = outer, inner = inner, k = k }
	end
	T.glow = ball(Enum.Material.Neon); T.glow.Color = Color3.fromRGB(255, 170, 70)
	local light = Instance.new("PointLight"); light.Color = Color3.fromRGB(255, 160, 70); light.Shadows = false
	light.Parent = T.glow; T.light = light
	T.cone = setup(CONE:Clone())

	-- cf: the plane's frame now (nil = not flying); tailAt, LEN, SPAN: its tail in its own frame and its size.
	function T.step(clock, dt, cf, tailAt, LEN, SPAN, eye)
		local target = cf and cf.Position or T.lastPos or Vector3.zero
		if not cf then
			for _, f in T.flame do f.outer.CFrame = FAR; f.inner.CFrame = FAR end
			T.cone.CFrame = FAR
			T.glow.CFrame = FAR; T.last = nil
		else
			T.lastPos = cf.Position
			local tail = cf * tailAt
			local back, fwd = -cf.LookVector, cf.LookVector
			-- (1) fire: longer, white-hot middle, orange edge, glow round the nozzle
			local flen = LEN * p("flameLen", 0.9)
			local flick = 0.9 + 0.2 * math.noise(clock * 11, 0.5)
			for _, f in T.flame do
				local w = (1 - f.k * p("taper", 0.75)) * p("flameW", 2.2) * (0.9 + 0.2 * math.noise(clock * 9, f.k * 3))
				local at = tail + back * (f.k * flen * flick + 0.2)
				f.outer.Size = Vector3.one * w * 1.4
				f.inner.Size = Vector3.one * w * 0.8
				f.outer.CFrame = CFrame.new(at); f.inner.CFrame = CFrame.new(at - back * 0.1)
			end
			local gw = p("glowW", 4.2) * flick
			T.glow.Size = Vector3.one * gw
			T.glow.Transparency = p("glowClear", 0.78)
			T.glow.CFrame = CFrame.new(tail + back * 0.6)
			T.light.Brightness = p("lightBright", 3) * flick; T.light.Range = p("lightRange", 14)
			-- (2) smoke: thin, wispy, see-through; born at the fire's tip so fire flows into smoke
			local birth = tail + back * flen * flick * 0.92
			if T.last and (birth - T.last).Magnitude < 60 then
				local shift = birth - T.last
				T.owed += shift.Magnitude * p("puffsPerStud", 2.2)
				while T.owed >= 1 do
					T.owed -= 1
					local t = rng:NextNumber()
					local side = rng:NextUnitVector(); side = (side - fwd * side:Dot(fwd))
					local big = rng:NextNumber(0.6, 1.3)
					table.insert(T.puffs, { b = puff(), at = T.last + shift * t + side * 0.3, born = clock - dt * (1 - t),
						out = side * p("swell", 5) * rng:NextNumber(0.3, 1),
						life = rng:NextNumber(0.8, 1) * p("puffLife", 1.3), s0 = big * p("puffStart", 1.6), s1 = big * p("puffEnd", 6.5),
						drift = rng:NextUnitVector() * 1.2 })
				end
			end
			T.last = birth
			-- (3) three vapor rings on a loop: small, bigger, biggest, fade, pause
			local gap, pause, rlife = p("ringGap", 0.4), p("ringPause", 1.0), p("ringLife", 1.1)
			local tc = clock - T.cycleStart
			if tc >= gap * 2 + rlife + pause then T.cycleStart = clock; tc = 0; T.stage = 0 end
			if T.stage < 3 and tc >= T.stage * gap then
				T.stage += 1
				local diam = SPAN * ({ 0.7, 1.05, 1.45 })[T.stage]
				table.insert(T.rings, { main = ring(), warm = ring(), cool = ring(), centre = tail + back * (flen * 0.5),
					axis = fwd, frame = cf.Rotation, born = clock, d = diam })
				if T.stage == 3 then T.coneAt = clock end -- (4) the third boom flashes the vapor cone
			end
			-- (4) vapor cone: a stack of thin rings round the plane, narrow at the nose, wide behind the wings
			local ck = (clock - T.coneAt) / p("coneLife", 0.5)
			if ck >= 0 and ck < 1 then
				local alpha = if ck < 0.1 then ck / 0.1 else 1 - (ck - 0.1) / 0.9
				local base = if T.other then p("coneClear", 0.3) else p("coneClearMine", 0.86)
				local grow = 0.85 + 0.25 * ck
				local c = T.cone
				c.Size = Vector3.new(SPAN * 1.3 * grow, SPAN * 1.3 * grow, LEN * 0.95)
				c.CFrame = cf * CFrame.new(0, tailAt.Y, tailAt.Z - LEN * 0.175)
				local tr = 1 - (1 - base) * alpha
				-- fair play: the open cone shows the plane through its mouth; never thicker than coneFairMax to others
				c.Transparency = if T.other then math.max(tr, p("coneFairMax", 0.5)) else tr
			else
				T.cone.CFrame = FAR
			end
		end
		for i = #T.puffs, 1, -1 do
			local q = T.puffs[i]
			local k = (clock - q.born) / q.life
			if k >= 1 then releaseBall(q.b); T.puffs[i] = T.puffs[#T.puffs]; T.puffs[#T.puffs] = nil
			else
				local size = q.s0 + (q.s1 - q.s0) * k ^ 0.9
				q.b.Size = Vector3.one * size
				local hot = k < p("hotShare", 0.04)
				q.b.Material = if hot then Enum.Material.Neon else Enum.Material.SmoothPlastic
				q.b.Color = if hot then lerpc(Color3.fromRGB(255, 200, 110), WARM, k / p("hotShare", 0.04)) else lerpc(WARM, SMOKE, k / 0.25)
				local at = q.at + q.drift * (clock - q.born) + q.out * k ^ 0.8
				local tr = p("smokeClear", 0.08) + (1 - p("smokeClear", 0.08)) * k ^ 2.2
				if hot then tr = 0.35 end
				tr = math.max(tr, 1 - math.clamp(((eye - at).Magnitude - size / 2 - 4) / 10, 0, 1)) -- fades right next to the camera
				q.b.Transparency = clearBall(T.other, eye, target, SPAN, at, size / 2, tr)
				q.b.CFrame = CFrame.new(at)
			end
		end
		for i = #T.rings, 1, -1 do
			local g = T.rings[i]
			local age = clock - g.born
			local k = age / p("ringLife", 1.1)
			if k >= 1 then releaseRing(g.main); releaseRing(g.warm); releaseRing(g.cool); table.remove(T.rings, i)
			else
				local pop = math.min(1, age / 0.08)
				local dm = g.d * (0.5 + 0.5 * pop) * (1 + p("ringGrow", 0.35) * k)
				local base = if T.other then p("ringClear", 0.3) else p("ringClearMine", 0.78)
				local fade = math.max(0, k - 0.25) / 0.75
				local tr = base + (1 - base) * fade
				local flash = math.max(0, 1 - age / 0.12)
				local rot = g.frame * CFrame.Angles(math.pi / 2, 0, 0)
				local centre = g.centre + g.axis * (-p("ringDrift", 6) * age) -- drifts back
				for _, part in { { g.main, 1, 0.045, VAPOR, 0 }, { g.warm, 1.07, 0.025, WARM_EDGE, 0.5 }, { g.cool, 0.94, 0.025, COOL_EDGE, 0.5 } } do
					local r, s, thick, col, extra = part[1], part[2], part[3], part[4], part[5]
					local d = dm * s
					r.Size = Vector3.new(d, d * thick, d)
					r.Color = col:Lerp(Color3.fromRGB(255, 240, 200), flash * 0.7)
					r.Material = if flash > 0 then Enum.Material.Neon else Enum.Material.SmoothPlastic
					r.CFrame = CFrame.new(centre) * rot
					local t2 = tr + (1 - tr) * extra
					r.Transparency = clearRing(true, eye, target, SPAN, centre, g.axis, d / 2, d * 0.063, t2)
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

-- Your plane, from the parts actually with it: while you launch, the game shows your plane on the desk for a moment,
-- and measuring that put the fire 900 studs away (Alan's first flight of v2).
local function measureNear(plane, cf)
	local lo, hi
	for _, d in (plane:FindFirstChild("Appearance") or plane):GetDescendants() do
		if d:IsA("BasePart") and (d.Position - cf.Position).Magnitude < 40 then
			local rc, h = cf:ToObjectSpace(d.CFrame), d.Size / 2
			local e = Vector3.new(
				math.abs(rc.XVector.X) * h.X + math.abs(rc.YVector.X) * h.Y + math.abs(rc.ZVector.X) * h.Z,
				math.abs(rc.XVector.Y) * h.X + math.abs(rc.YVector.Y) * h.Y + math.abs(rc.ZVector.Y) * h.Z,
				math.abs(rc.XVector.Z) * h.X + math.abs(rc.YVector.Z) * h.Y + math.abs(rc.ZVector.Z) * h.Z)
			lo = if lo then lo:Min(rc.Position - e) else rc.Position - e
			hi = if hi then hi:Max(rc.Position + e) else rc.Position + e
		end
	end
	if not lo then return nil end
	return Vector3.new(0, (lo.Y + hi.Y) / 2, hi.Z), hi.Z - lo.Z, hi.X - lo.X
end

-- The dummy: a plain plane flying a rounded square, never fighting (it is not one of the game's planes).
local dummy = Instance.new("Model"); dummy.Name = "TrailDummy"; dummy.Parent = folder
local droot = Instance.new("Part"); droot.Name = "Root"; droot.Anchored = true; droot.CanCollide = false; droot.CanQuery = false; droot.Transparency = 1
droot.Size = Vector3.new(2, 1, 6); droot.Parent = dummy; dummy.PrimaryPart = droot
Aircraft.build(dummy, Catalog:starterLoadout(), Catalog, true)
for _, d in dummy:GetDescendants() do if d:IsA("BasePart") then d.CanQuery = false; d.CanTouch = false end end
local dTail, dLen, dSpan = measure(dummy, droot.CFrame)
dummy:PivotTo(FAR)
-- The dummy's route: one big rounded loop round the whole town, at the lowest height that clears every building
-- under it (measured), climbing before a building and coming down gently after it. Built once, a few points a frame.
local path, total, arcAt -- points of the loop (closed), its length, and the distance along it at each point
local function buildLoop()
	local hx, hz, rc, stepLen = p("loopX", 820), p("loopZ", 540), p("loopCorner", 220), 12
	local flat = {}
	local corners = { Vector2.new(hx - rc, hz - rc), Vector2.new(-(hx - rc), hz - rc), Vector2.new(-(hx - rc), -(hz - rc)), Vector2.new(hx - rc, -(hz - rc)) }
	for c = 1, 4 do -- each corner arc, then the straight side to the next corner
		local a0 = (c - 1) * math.pi / 2
		for i = 0, 17 do
			local a = a0 + i / 18 * math.pi / 2
			table.insert(flat, corners[c] + Vector2.new(math.cos(a), math.sin(a)) * rc)
		end
		local from = corners[c] + Vector2.new(math.cos(a0 + math.pi / 2), math.sin(a0 + math.pi / 2)) * rc
		local nxt = corners[c % 4 + 1]
		local a1 = c * math.pi / 2
		local to = nxt + Vector2.new(math.cos(a1), math.sin(a1)) * rc
		local n = math.max(1, math.floor((to - from).Magnitude / stepLen))
		for i = 0, n - 1 do table.insert(flat, from:Lerp(to, i / n)) end
	end
	local prm = OverlapParams.new(); prm.FilterType = Enum.RaycastFilterType.Exclude
	prm.FilterDescendantsInstances = { folder, workspace:FindFirstChild("Planes"), workspace:FindFirstChild("SpeedPickups") }
	local box = Vector3.new(34, 28, 34) -- the dummy plus room to spare
	local function clear(at)
		for _, part in workspace:GetPartBoundsInBox(CFrame.new(at), box, prm) do
			if part.Transparency < 0.9 then return false end
		end
		return true
	end
	local ys, minY, maxY = {}, p("loopMinY", 70), p("loopMaxY", 520)
	for i, q in flat do
		local y = minY
		while y < maxY and not clear(Vector3.new(q.X, y, q.Y)) do y += 12 end
		ys[i] = y + 4
		if i % 12 == 0 then task.wait() end
	end
	local n, slope = #ys, 0.45 -- at most 0.45 studs up or down per stud along the loop
	for _ = 1, 2 do
		for i = 1, n do local j = (i - 2) % n + 1; ys[i] = math.max(ys[i], ys[j] - stepLen * slope) end
		for i = n, 1, -1 do local j = i % n + 1; ys[i] = math.max(ys[i], ys[j] - stepLen * slope) end
	end
	local pts = {}
	for i, q in flat do pts[i] = Vector3.new(q.X, ys[i], q.Y) end
	-- Last check along every stretch between points (thin things like the monorail beam slip between samples):
	-- lift any stretch that touches something, and its neighbours, until none does.
	local function touches(a, b)
		local m = math.ceil((b - a).Magnitude / 3)
		for k = 0, m do
			local at = a:Lerp(b, k / m)
			for _, part in workspace:GetPartBoundsInBox(CFrame.lookAt(at, b + Vector3.new(0, 0.01, 0)), Vector3.new(20, 10, 20), prm) do
				if part.Transparency < 0.9 then return true end
			end
		end
		return false
	end
	for _ = 1, 10 do
		local bad = 0
		for i = 1, n do
			if touches(pts[i], pts[i % n + 1]) then
				bad += 1
				for d = -3, 3 do local j = (i + d - 1) % n + 1; pts[j] += Vector3.new(0, 10 * (1 - math.abs(d) / 4), 0) end
			end
			if i % 30 == 0 then task.wait() end
		end
		if bad == 0 then break end
	end
	table.insert(pts, pts[1])
	arcAt = { 0 }
	for i = 2, #pts do arcAt[i] = arcAt[i - 1] + (pts[i] - pts[i - 1]).Magnitude end
	total = arcAt[#pts]
	path = pts
	_G.RocketLoop = { points = #pts, length = total, lowest = math.min(table.unpack(ys)), highest = math.max(table.unpack(ys)) }
end
task.spawn(buildLoop)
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
local function aheadOf(pos) -- the distance along the loop of the point nearest pos
	local best, at = math.huge, 0
	for i, q in path do local d = (q - pos).Magnitude; if d < best then best, at = d, arcAt[i] end end
	return at
end

local mine, theirs = newTrail(false), newTrail(true)
local me = tostring(game.Players.LocalPlayer.UserId)
local clock, s, measuredAt, myTail, myLen, mySpan, placed, flewFor = 0, 0, -1, Vector3.zero, 8, 8, false, 0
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
		local t, l, w = measureNear(plane, root.CFrame)
		if t then myTail, myLen, mySpan = t, l, w end
	end
	_G.RocketMineState = plane and plane:GetAttribute("State")
	mine.step(clock, dt, flying and root.CFrame or nil, myTail, myLen, mySpan, eye)
	-- a second after each launch the dummy joins the loop at the point nearest you, a little ahead
	flewFor = if flying then flewFor + dt else 0
	if path and flewFor > 1 and not placed then placed = true; s = aheadOf(root.Position) + p("headStart", 90) end
	if not flying then placed = false end
	if path then
		-- it waits for you: slower when you fall behind, its full speed when you are close
		local gapTo = if flying and placed and _G.RocketDummyCf then (_G.RocketDummyCf.Position - root.Position).Magnitude else 0
		s += p("dummySpeed", 85) * math.clamp(1.4 - gapTo / 250, 0.25, 1) * dt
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
_G.RocketTrails = { mine = mine, theirs = theirs } -- theirs.other = false shows the dummy's trail as your own
_G.RocketStop = function() conn:Disconnect(); folder:Destroy() end
_G.RocketRestart = function() placed = false end -- the dummy jumps back to just ahead of you
return "ready"
