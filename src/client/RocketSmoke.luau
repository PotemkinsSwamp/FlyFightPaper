-- Rocket Smoke (Legendary trail, approved by Alan after flying it, 2026-12-09): a long white-hot fire with a nozzle
-- glow, a thick white plume off the flame, three thin vapor rings with faint rainbow edges on a loop (small, bigger,
-- biggest, fade, pause), and an open vapor cone that flashes round the plane on the third boom.
-- Fair play: on someone else's plane, any smoke or ring between your camera and that plane goes see-through, and the
-- cone is never thicker than half see-through. On your own plane the rings and cone stay faint.
-- Use: local t = RocketSmoke.new(folder, plane); RocketSmoke.step(t, now, dt, root or nil); RocketSmoke.destroy(t)
local AssetService = game:GetService("AssetService")
local Players = game:GetService("Players")
local Compact = require(script.Parent.CompactMesh)
local Thrift = require(script.Parent.EffectThrift)

local RocketSmoke = {}

local RING_MESH = 471124075 -- free Creator Store ring 471124085 (a thin round tube)
local FAR = CFrame.new(0, 1e5, 0)
local WHITE_HOT, YELLOW, ORANGE = Color3.fromRGB(255, 252, 235), Color3.fromRGB(255, 220, 100), Color3.fromRGB(255, 120, 25)
local VAPOR = Color3.fromRGB(240, 246, 255)
local WARM_EDGE, COOL_EDGE = Color3.fromRGB(255, 170, 200), Color3.fromRGB(150, 225, 255)
local WARM, SMOKE = Color3.fromRGB(255, 214, 170), Color3.fromRGB(250, 250, 252)
local FLAME_BALLS = 30
local FLAME_LEN, FLAME_W, TAPER = 0.9, 2.2, 0.75 -- flame length as a share of the plane's length; width in studs
local PUFFS_PER_STUD, PUFF_LIFE, PUFF_START, PUFF_END, SWELL, SMOKE_CLEAR = 2.2, 1.3, 1.6, 6.5, 5, 0.08
local RING_GAP, RING_PAUSE, RING_LIFE, RING_GROW, RING_DRIFT = 0.4, 1.0, 1.1, 0.35, 6
local RING_CLEAR, RING_CLEAR_MINE = 0.3, 0.78
local CONE_LIFE, CONE_CLEAR, CONE_CLEAR_MINE, CONE_FAIR_MAX = 0.5, 0.3, 0.86, 0.5

local rng = Random.new()
local ringTemplate: MeshPart? = nil
local coneTemplate: MeshPart? = nil
local loading = false

local function lerpc(a: Color3, b: Color3, t: number): Color3 return a:Lerp(b, math.clamp(t, 0, 1)) end

-- The vapor cone: an open bell made in code (every free Creator Store cone has a closed base, which would cap the
-- plane from behind). Bright and faintly rainbow at its front lip, fading to nothing at its back edge.
-- Unit size: radius 1 at the back, z from -1 (front) to 1.
local function makeCone(): MeshPart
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
	em = Compact(em)
	local part = AssetService:CreateMeshPartAsync(Content.fromObject(em), { CollisionFidelity = Enum.CollisionFidelity.Box })
	part.DoubleSided = true; part.Material = Enum.Material.SmoothPlastic; part.Color = Color3.new(1, 1, 1)
	return part
end

local function loadShapes()
	if loading then return end
	loading = true
	task.spawn(function()
		local ok, ring = pcall(AssetService.CreateMeshPartAsync, AssetService, Content.fromUri("rbxassetid://" .. RING_MESH), { CollisionFidelity = Enum.CollisionFidelity.Box })
		if ok then ringTemplate = ring else warn("RocketSmoke ring: " .. tostring(ring)) end
		local ok2, cone = pcall(makeCone)
		if ok2 then coneTemplate = cone else warn("RocketSmoke cone: " .. tostring(cone)) end -- no editable meshes: no cone
	end)
end

local function setup(t, b)
	b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch, b.CastShadow = true, false, false, false, false
	b.CFrame = FAR; b.Parent = t.folder
	return b
end

local function ball(t, material: Enum.Material?): Part
	local b = Instance.new("Part")
	b.Shape = Enum.PartType.Ball; b.Material = material or Enum.Material.SmoothPlastic
	b.TopSurface, b.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	return setup(t, b)
end

-- Fair play for a ball: see-through when it sits between the camera and the plane.
local function clearBall(on: boolean, eye: Vector3, target: Vector3, span: number, at: Vector3, radius: number, t: number): number
	if not on then return t end
	local d = target - eye
	local len = d.Magnitude
	if len < 1 then return t end
	local u = d / len
	local s = (at - eye):Dot(u)
	if s < -radius or s > len + radius then return t end
	local off = ((at - eye) - u * s).Magnitude
	local need = radius + span * 0.6 * math.clamp(s / len, 0, 1) + 1
	return t + (1 - t) * math.clamp((need + 3 - off) / 3, 0, 1)
end

-- Fair play for a ring: see-through only where the line from the camera to the plane crosses its band.
local function clearRing(eye: Vector3, target: Vector3, span: number, centre: Vector3, axis: Vector3, r: number, tube: number, t: number): number
	local d = target - eye
	local den = d:Dot(axis)
	if math.abs(den) < 1e-3 then return t end
	local s = (centre - eye):Dot(axis) / den
	if s < 0 or s > 1 then return t end
	local miss = math.abs(((eye + d * s) - centre).Magnitude - r) - tube / 2 - span * 0.45
	return t + (1 - t) * math.clamp(1 - miss / 3, 0, 1)
end

-- The plane's tail and size in its own frame, from the parts actually with it (while launching, the game briefly
-- shows the plane on the desk; measuring that put the fire 900 studs away).
function RocketSmoke.measure(plane: Instance, cf: CFrame): (Vector3?, number, number)
	local lo: Vector3?, hi: Vector3? = nil, nil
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
	if not lo or not hi then return nil, 0, 0 end
	return Vector3.new(0, (lo.Y + hi.Y) / 2, hi.Z), hi.Z - lo.Z, hi.X - lo.X
end

function RocketSmoke.new(folder: Instance, plane: Instance)
	loadShapes()
	local player = Players.LocalPlayer
	local t: any = {
		folder = folder, plane = plane, other = not (player and plane.Name == tostring(player.UserId)),
		puffs = {}, rings = {}, flame = {}, spareBalls = {}, spareRings = {}, owed = 0, cycleStart = 0, stage = 0,
		coneAt = -9, measuredAt = -9, tail = Vector3.new(0, 0, 4), len = 8, span = 8,
	}
	for i = 1, FLAME_BALLS do
		local k = (i - 1) / (FLAME_BALLS - 1)
		local outer = ball(t, Enum.Material.Neon)
		outer.Color = lerpc(YELLOW, ORANGE, k * 1.3); outer.Transparency = 0.35 + 0.5 * k
		local inner = ball(t, Enum.Material.Neon)
		inner.Color = lerpc(WHITE_HOT, YELLOW, k * 1.4); inner.Transparency = 0.55 * k
		t.flame[i] = { outer = outer, inner = inner, k = k }
	end
	t.glow = ball(t, Enum.Material.Neon); t.glow.Color = Color3.fromRGB(255, 170, 70); t.glow.Transparency = 0.78
	local light = Instance.new("PointLight"); light.Color = Color3.fromRGB(255, 160, 70); light.Shadows = false; light.Range = 14
	light.Parent = t.glow; t.light = light
	return t
end

local function puff(t): Part return table.remove(t.spareBalls) or ball(t) end
local function releaseBall(t, b: Part) b.Material = Enum.Material.SmoothPlastic; b.CFrame = FAR; table.insert(t.spareBalls, b) end
local function ring(t): MeshPart?
	local r = table.remove(t.spareRings)
	if r then return r end
	if not ringTemplate then return nil end
	return setup(t, ringTemplate:Clone())
end
local function releaseRing(t, r: MeshPart?) if r then r.CFrame = FAR; table.insert(t.spareRings, r) end end

local function hide(t)
	for _, f in t.flame do f.outer.CFrame = FAR; f.inner.CFrame = FAR end
	if t.cone then t.cone.CFrame = FAR end
	t.glow.CFrame = FAR; t.last = nil
end

-- root: the plane's Root while it flies, nil otherwise (the fire goes out; smoke and rings already made fade on).
function RocketSmoke.step(t, now: number, dt: number, root: BasePart?)
	local camera = workspace.CurrentCamera
	local eye = t.previewEye or (if camera then camera.CFrame.Position else Vector3.zero)
	if root and not t.outlet and now - t.measuredAt > 1 then
		t.measuredAt = now
		local tail, len, span = RocketSmoke.measure(t.plane, root.CFrame)
		if tail then t.tail, t.len, t.span = tail, len, span end
	end
	if not t.cone and coneTemplate then t.cone = setup(t, coneTemplate:Clone()) end
	local LEN, SPAN, tailAt = t.len, t.span, t.tail
	local target = if root then root.Position else t.lastPos or Vector3.zero
	if not root then
		hide(t)
	else
		local cf = root.CFrame
		t.lastPos = cf.Position
		local tail = cf * tailAt
		local back, fwd = -cf.LookVector, cf.LookVector
		-- the fire: white-hot middle, orange edge, a glow round the nozzle
		local flen = LEN * FLAME_LEN
		local flick = 0.9 + 0.2 * math.noise(now * 11, 0.5)
		for _, f in t.flame do
			local w = (1 - f.k * TAPER) * FLAME_W * (0.9 + 0.2 * math.noise(now * 9, f.k * 3))
			local at = tail + back * (f.k * flen * flick + 0.2)
			Thrift.pose(f.outer, CFrame.new(at), Vector3.one * w * 1.4)
			Thrift.pose(f.inner, CFrame.new(at - back * 0.1), Vector3.one * w * 0.8)
		end
		t.glow.Size = Vector3.one * 4.2 * flick
		t.glow.CFrame = CFrame.new(tail + back * 0.6)
		t.light.Brightness = 3 * flick
		-- the plume: born at the fire's tip so fire flows into smoke
		local birth = tail + back * flen * flick * 0.92
		if t.last and (birth - t.last).Magnitude < 60 then
			local shift = birth - t.last
			t.owed += shift.Magnitude * PUFFS_PER_STUD
			while t.owed >= 1 do
				t.owed -= 1
				local u = rng:NextNumber()
				local side = rng:NextUnitVector(); side = (side - fwd * side:Dot(fwd))
				local big = rng:NextNumber(0.6, 1.3)
				table.insert(t.puffs, { b = puff(t), at = t.last + shift * u + side * 0.3, born = now - dt * (1 - u),
					out = side * SWELL * rng:NextNumber(0.3, 1), life = rng:NextNumber(0.8, 1) * PUFF_LIFE,
					s0 = big * PUFF_START, s1 = big * PUFF_END, drift = rng:NextUnitVector() * 1.2 })
			end
		end
		t.last = birth
		-- three vapor rings on a loop; the third boom flashes the cone
		local tc = now - t.cycleStart
		if tc >= RING_GAP * 2 + RING_LIFE + RING_PAUSE then t.cycleStart = now; tc = 0; t.stage = 0 end
		if t.stage < 3 and tc >= t.stage * RING_GAP then
			t.stage += 1
			local main = ring(t)
			if main then
				table.insert(t.rings, { main = main, warm = ring(t), cool = ring(t), centre = tail + back * (flen * 0.5),
					axis = fwd, frame = cf.Rotation, born = now, d = SPAN * ({ 0.7, 1.05, 1.45 })[t.stage] })
			end
			if t.stage == 3 then t.coneAt = now end
		end
		local c = t.cone
		local ck = (now - t.coneAt) / CONE_LIFE
		if c and ck >= 0 and ck < 1 then
			local alpha = if ck < 0.1 then ck / 0.1 else 1 - (ck - 0.1) / 0.9
			local grow = 0.85 + 0.25 * ck
			c.Size = Vector3.new(SPAN * 1.3 * grow, SPAN * 1.3 * grow, LEN * 0.95)
			c.CFrame = cf * CFrame.new(0, tailAt.Y, tailAt.Z - LEN * 0.175)
			local tr = 1 - (1 - (if t.other then CONE_CLEAR else CONE_CLEAR_MINE)) * alpha
			c.Transparency = if t.other then math.max(tr, CONE_FAIR_MAX) else tr
		elseif c then
			c.CFrame = FAR
		end
	end
	-- A grown puff hangs where it was left and swells slowly: 30 looks a second is enough up close, 15 far off.
	local pause = if (target - eye).Magnitude > 180 then 1 / 15 else 1 / 30
	for i = #t.puffs, 1, -1 do
		local q = t.puffs[i]
		local k = (now - q.born) / q.life
		if k > 0.12 and k < 1 and q.next and now < q.next and not t.previewSpeed then continue end
		q.next = now + pause
		if k >= 1 then
			releaseBall(t, q.b); t.puffs[i] = t.puffs[#t.puffs]; t.puffs[#t.puffs] = nil
		else
			local size = q.s0 + (q.s1 - q.s0) * k ^ 0.9
			local hot = k < 0.04
			if q.hot ~= hot then q.b.Material, q.hot = if hot then Enum.Material.Neon else Enum.Material.SmoothPlastic, hot end
			local tint = if hot then lerpc(Color3.fromRGB(255, 200, 110), WARM, k / 0.04) else lerpc(WARM, SMOKE, math.floor(k * 40) / 10)
			local at = q.at + q.drift * (now - q.born) + q.out * k ^ 0.8
			local tr = if hot then 0.35 else SMOKE_CLEAR + (1 - SMOKE_CLEAR) * k ^ 2.2
			tr = math.max(tr, 1 - math.clamp(((eye - at).Magnitude - size / 2 - 4) / 10, 0, 1)) -- fades next to the camera
			Thrift.pose(q.b, CFrame.new(at), Vector3.one * size, clearBall(t.other, eye, target, SPAN, at, size / 2, tr), tint)
		end
	end
	for i = #t.rings, 1, -1 do
		local g = t.rings[i]
		local age = now - g.born
		local k = age / RING_LIFE
		if k >= 1 then
			releaseRing(t, g.main); releaseRing(t, g.warm); releaseRing(t, g.cool); table.remove(t.rings, i)
		else
			local dm = g.d * (0.5 + 0.5 * math.min(1, age / 0.08)) * (1 + RING_GROW * k)
			local base = if t.other then RING_CLEAR else RING_CLEAR_MINE
			local tr = base + (1 - base) * math.max(0, k - 0.25) / 0.75
			local flash = math.max(0, 1 - age / 0.12)
			local rot = g.frame * CFrame.Angles(math.pi / 2, 0, 0)
			local centre = g.centre + g.axis * (-RING_DRIFT * age) -- drifts back
			for _, piece in { { g.main, 1, 0.045, VAPOR, 0 }, { g.warm, 1.07, 0.025, WARM_EDGE, 0.5 }, { g.cool, 0.94, 0.025, COOL_EDGE, 0.5 } } do
				local r: MeshPart? = piece[1]
				if r then
					local d = dm * piece[2]
					r.Size = Vector3.new(d, d * piece[3], d)
					r.Color = (piece[4] :: Color3):Lerp(Color3.fromRGB(255, 240, 200), flash * 0.7)
					r.Material = if flash > 0 then Enum.Material.Neon else Enum.Material.SmoothPlastic
					r.CFrame = CFrame.new(centre) * rot
					local t2 = tr + (1 - tr) * piece[5]
					r.Transparency = clearRing(eye, target, SPAN, centre, g.axis, d / 2, d * 0.063, t2)
				end
			end
		end
	end
end

-- Flight supplies the same measured outlet as every other trail. In the
-- stationary binder move the emitted smoke back by the virtual flight speed.
function RocketSmoke.atOutlet(t, now, dt, frame, eye)
	t.outlet = true
	t.tail = Vector3.zero
	t.previewEye = eye
	if t.previewSpeed then
		t.other = false
		t.len = math.min(4,t.previewSpeed*0.19)
		t.span = math.min(5,t.previewSpeed*0.26)
		local shift = frame.ZVector*t.previewSpeed*dt*0.47
		if t.last then t.last += shift end
		for _,p in t.puffs do p.at += shift end
		for _,g in t.rings do g.centre += shift end
	elseif now-t.measuredAt>1 then
		t.measuredAt = now
		local root = t.plane:FindFirstChild("Root")
		if root then
			local tail,len,span = RocketSmoke.measure(t.plane,root.CFrame)
			if tail then t.len,t.span = len,span end
		end
	end
	RocketSmoke.step(t,now,dt,{Position=frame.Position,CFrame=frame})
end

function RocketSmoke.destroy(t)
	for _, f in t.flame do f.outer:Destroy(); f.inner:Destroy() end
	for _, q in t.puffs do q.b:Destroy() end
	for _, g in t.rings do for _, r in { g.main, g.warm, g.cool } do if r then r:Destroy() end end end
	for _, b in t.spareBalls do b:Destroy() end
	for _, r in t.spareRings do r:Destroy() end
	if t.cone then t.cone:Destroy() end
	t.glow:Destroy()
end

return RocketSmoke
