-- Rocket Smoke (Legendary trail, approved by Alan after flying it, 2026-12-09): a long white-hot fire with a nozzle
-- glow, a thick white plume off the flame, three thin vapor rings with faint rainbow edges on a loop (small, bigger,
-- biggest, fade, pause), and an open vapor cone that flashes round the plane on the third boom.
-- Fair play: on someone else's plane, any smoke or ring between your camera and that plane goes see-through, and the
-- cone is never thicker than half see-through. On your own plane the rings and cone stay faint.
-- Use: local t = RocketSmoke.new(folder, plane); RocketSmoke.step(t, now, dt, root or nil); RocketSmoke.destroy(t)
local AssetService = game:GetService("AssetService")
local Players = game:GetService("Players")
local Finished = require(script.Parent.FinishedShape)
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
local FIRE_LONG = 13.5 -- the fire of a plane 15 studs long: its joined lengths are built for this
local PUFFS_PER_STUD, PUFF_LIFE, PUFF_START, PUFF_END, SWELL, SMOKE_CLEAR = 2.2, 1.3, 1.6, 6.5, 5, 0.08
local CLOUD_BALLS, CLOUD_LONG, CLOUD_WIDE = 8, 1.7, 0.57 -- a clump of the plume, in widths of one puff: how long, how far out its puffs stand
local RING_GAP, RING_PAUSE, RING_LIFE, RING_GROW, RING_DRIFT = 0.4, 1.0, 1.1, 0.35, 6
local RING_CLEAR, RING_CLEAR_MINE = 0.3, 0.78
local CONE_LIFE, CONE_CLEAR, CONE_CLEAR_MINE, CONE_FAIR_MAX = 0.5, 0.3, 0.86, 0.5

local rng = Random.new()
local ringTemplate: MeshPart? = nil
local coneTemplate: MeshPart? = nil
local cloudTemplate: MeshPart? = nil
local fireTemplates: { any }? = nil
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
	local part = Finished(em)
	part.DoubleSided = true; part.Material = Enum.Material.SmoothPlastic; part.Color = Color3.new(1, 1, 1)
	return part
end

-- Balls joined into one shape. On its own each of the plume's 275 puffs and the fire's 60 balls had to be moved, resized and faded many
-- times a second, which was nearly all this trail cost (docs/research/ENGINE-COSTS-2026-12-20.md); joined, 35 clumps and six lengths do.
local function addBall(em: EditableMesh, middle: Vector3, size: number, color: number?)
	local sides, bands = 12, 7 -- 144 triangles, as Roblox's own ball has
	local function point(b, j)
		local up, round = b / bands * math.pi, j / sides * math.pi * 2
		local n = Vector3.new(math.sin(up) * math.cos(round), math.cos(up), math.sin(up) * math.sin(round))
		return { em:AddVertex(middle + n * size / 2), em:AddNormal(n) }
	end
	local function face(x, y, z)
		local f = em:AddTriangle(x[1], y[1], z[1])
		em:SetFaceNormals(f, { x[2], y[2], z[2] })
		if color then em:SetFaceColors(f, { color, color, color }) end
	end
	local top, bottom, rows = point(0, 0), point(bands, 0), {}
	for b = 1, bands - 1 do rows[b] = {}; for j = 0, sides - 1 do rows[b][j] = point(b, j) end end
	for j = 0, sides - 1 do
		local n = (j + 1) % sides
		face(top, rows[1][n], rows[1][j]); face(bottom, rows[bands - 1][j], rows[bands - 1][n])
		for b = 2, bands - 1 do face(rows[b - 1][j], rows[b - 1][n], rows[b][n]); face(rows[b - 1][j], rows[b][n], rows[b][j]) end
	end
	task.wait() -- one a frame, so building never makes a long one
end

-- A clump of the plume, in widths of one puff. It swells as a whole, so its puffs stay round.
local function makeCloud(): MeshPart
	local em = AssetService:CreateEditableMesh()
	local dice = Random.new(7) -- the same clump for everyone; each is rolled its own way round
	for i = 1, CLOUD_BALLS do
		local a, out = i * 2.4, CLOUD_WIDE * dice:NextNumber(0.25, 0.95)
		addBall(em, Vector3.new(math.cos(a) * out, math.sin(a) * out, ((i - 0.5) / CLOUD_BALLS - 0.5) * CLOUD_LONG),
			0.6 + 0.7 * (i * 5 % CLOUD_BALLS) / (CLOUD_BALLS - 1)) -- in a row front to back: a see-through shape draws its balls in this order, near or not
	end
	return Finished(em)
end

-- The fire's balls: how far along (0 the nozzle, 1 the tip), width, colour, how see-through. White-hot middle, orange edge.
local function flameBall(i: number)
	local k = (i - 1) / (FLAME_BALLS - 1)
	local w = (1 - k * TAPER) * FLAME_W
	return k, w * 0.8, lerpc(WHITE_HOT, YELLOW, k * 1.4), 0.55 * k, w * 1.4, lerpc(YELLOW, ORANGE, k * 1.3), 0.35 + 0.5 * k
end
-- The same balls in lengths of five, for a fire FIRE_LONG studs long; other planes stretch them a little.
local function makeFire()
	local list = {}
	for first = 1, FLAME_BALLS, 5 do
		local em = AssetService:CreateEditableMesh()
		local middle = (first + 1) / (FLAME_BALLS - 1) * FIRE_LONG -- (a shape is drawn round its own zero)
		for layer = 1, 2 do -- what is drawn last covers the rest: the orange edge over the white middle
			for i = first, first + 4 do
				local k, inner, hot, clear, outer, edge, clearer = flameBall(i)
				local at = k * FIRE_LONG - middle
				if layer == 1 then addBall(em, Vector3.new(0, 0, at - 0.1), inner, em:AddColor(hot, (1 - clear) * 0.1)) -- (faint: each length is drawn over the edge of the one ahead)
				else addBall(em, Vector3.new(0, 0, at), outer, em:AddColor(edge, 1 - clearer)) end
			end
		end
		local part = Finished(em)
		part.Material, part.Color, part.Transparency = Enum.Material.Neon, Color3.new(1, 1, 1), 0.02 -- (not 0: its balls are see-through)
		table.insert(list, { part = part, k = middle / FIRE_LONG })
	end
	return list
end

local function loadShapes()
	if loading then return end
	loading = true
	task.spawn(function()
		local ok, ring = pcall(AssetService.CreateMeshPartAsync, AssetService, Content.fromUri("rbxassetid://" .. RING_MESH), { CollisionFidelity = Enum.CollisionFidelity.Box })
		if ok then ringTemplate = ring else warn("RocketSmoke ring: " .. tostring(ring)) end
		local ok2, cone = pcall(makeCone)
		if ok2 then coneTemplate = cone else warn("RocketSmoke cone: " .. tostring(cone)) end -- no editable meshes: no cone
		local ok3, cloud = pcall(makeCloud)
		if ok3 then cloudTemplate = cloud else warn("RocketSmoke clumps: " .. tostring(cloud)) end -- then every puff is a ball of its own
		local ok4, fire = pcall(makeFire)
		if ok4 then fireTemplates = fire else warn("RocketSmoke fire: " .. tostring(fire)) end -- the same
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

-- The fire's pieces: its six lengths, or loose balls until those are built and on a page (its short fire would squash them).
local function lightFire(t)
	for _, f in t.flame do f.b:Destroy() end
	t.flame, t.joined = {}, fireTemplates ~= nil and not t.previewSpeed
	if fireTemplates and t.joined then
		for i, f in fireTemplates do
			t.flame[i] = { b = setup(t, f.part:Clone()), k = f.k, near = 0.2, size = f.part.Size, long = true }
		end
		return
	end
	for i = 1, FLAME_BALLS do
		local k, inner, hot, clear, outer, edge, clearer = flameBall(i)
		for _, v in { { inner, hot, clear, 0.1 }, { outer, edge, clearer, 0.2 } } do
			local b = ball(t, Enum.Material.Neon)
			b.Color, b.Transparency = v[2], v[3]
			table.insert(t.flame, { b = b, k = k, near = v[4], size = Vector3.one * v[1] })
		end
	end
end

function RocketSmoke.new(folder: Instance, plane: Instance)
	loadShapes()
	local player = Players.LocalPlayer
	local t: any = {
		folder = folder, plane = plane, other = not (player and plane.Name == tostring(player.UserId)),
		puffs = {}, rings = {}, flame = {}, spareBalls = {}, spareClouds = {}, spareRings = {}, owed = 0, cycleStart = 0, stage = 0,
		coneAt = -9, measuredAt = -9, tail = Vector3.new(0, 0, 4), len = 8, span = 8,
	}
	t.glow = ball(t, Enum.Material.Neon); t.glow.Color = Color3.fromRGB(255, 170, 70); t.glow.Transparency = 0.78
	local light = Instance.new("PointLight"); light.Color = Color3.fromRGB(255, 160, 70); light.Shadows = false; light.Range = 14
	light.Parent = t.glow; t.light = light
	return t
end

local function puff(t, cloud: MeshPart?): BasePart
	if cloud then
		local b = table.remove(t.spareClouds)
		if b then return b end
		b = cloud:Clone(); b.Name, b.Material = "Smoke", Enum.Material.SmoothPlastic
		return setup(t, b)
	end
	return table.remove(t.spareBalls) or ball(t)
end
local function releasePuff(t, q) q.b.Material = Enum.Material.SmoothPlastic; q.b.CFrame = FAR; table.insert(if q.wide == 1 then t.spareBalls else t.spareClouds, q.b) end
local function ring(t): MeshPart?
	local r = table.remove(t.spareRings)
	if r then return r end
	if not ringTemplate then return nil end
	return setup(t, ringTemplate:Clone())
end
local function releaseRing(t, r: MeshPart?) if r then r.CFrame = FAR; table.insert(t.spareRings, r) end end

local function hide(t)
	for _, f in t.flame do f.b.CFrame = FAR end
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
		if #t.flame == 0 or fireTemplates and not t.joined and not t.previewSpeed then lightFire(t) end
		for _, f in t.flame do
			local wobble = 0.9 + 0.2 * math.noise(now * 9, f.k * 3)
			local size = if f.long then f.size * Vector3.new(wobble, wobble, flen * flick / FIRE_LONG) else f.size * wobble
			Thrift.pose(f.b, cf.Rotation + (tail + back * (f.k * flen * flick + f.near)), size)
		end
		t.glow.Size = Vector3.one * 4.2 * flick
		t.glow.CFrame = CFrame.new(tail + back * 0.6)
		t.light.Brightness = 3 * flick
		-- the plume: born at the fire's tip so fire flows into smoke
		local birth = tail + back * flen * flick * 0.92
		if t.last and (birth - t.last).Magnitude < 60 then
			local shift = birth - t.last
			local cloud = if t.previewSpeed then nil else cloudTemplate -- (a page's plume is too short for clumps, and there is only one)
			local rate = PUFFS_PER_STUD / (if cloud then CLOUD_BALLS else 1)
			t.owed += shift.Magnitude * rate
			while t.owed >= 1 do
				t.owed -= 1
				local u = 1 - math.min(1, t.owed / math.max(shift.Magnitude * rate, 1e-3)) -- evenly along the path
				local side = rng:NextUnitVector(); side = (side - fwd * side:Dot(fwd))
				local big = if cloud then rng:NextNumber(0.9, 1.1) else rng:NextNumber(0.6, 1.3)
				local at = t.last + shift * u + side * 0.3
				local turn = cf.Rotation * CFrame.Angles(0, if (eye - at):Dot(back) < 0 then math.pi else 0, rng:NextNumber(0, 6.3)) -- its last ball toward you
				table.insert(t.puffs, { b = puff(t, cloud), at = at, born = now - dt * (1 - u),
					unit = if cloud then cloud.Size else Vector3.one, wide = if cloud then 2.2 else 1, turn = turn,
					out = if cloud then side else side * SWELL * rng:NextNumber(0.3, 1), life = rng:NextNumber(0.8, 1) * PUFF_LIFE,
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
			releasePuff(t, q); t.puffs[i] = t.puffs[#t.puffs]; t.puffs[#t.puffs] = nil
		else
			local size = q.s0 + (q.s1 - q.s0) * k ^ 0.9
			local hot = k < 0.04
			if q.hot ~= hot then q.b.Material, q.hot = if hot then Enum.Material.Neon else Enum.Material.SmoothPlastic, hot end
			local tint = if hot then lerpc(Color3.fromRGB(255, 200, 110), WARM, k / 0.04) else lerpc(WARM, SMOKE, math.floor(k * 40) / 10)
			local at = q.at + q.drift * (now - q.born) + q.out * k ^ 0.8
			local tr = if hot then 0.35 else SMOKE_CLEAR + (1 - SMOKE_CLEAR) * k ^ 2.2
			local radius = size / 2 * q.wide
			tr = math.max(tr, 1 - math.clamp(((eye - at).Magnitude - radius - 4) / 10, 0, 1)) -- fades next to the camera
			tr = clearBall(t.other, eye, target, SPAN, at, radius, tr)
			if q.wide > 1 and tr < 0.12 then tr = 0 end -- (solid, a clump hides its own far side; see-through it can't)
			Thrift.pose(q.b, q.turn + at, q.unit * size, tr, tint, if q.wide == 1 then 1 else 0.4) -- (a clump is big: it fades in finer steps)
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
	for _, f in t.flame do f.b:Destroy() end
	for _, q in t.puffs do q.b:Destroy() end
	for _, g in t.rings do for _, r in { g.main, g.warm, g.cool } do if r then r:Destroy() end end end
	for _, list in { t.spareBalls, t.spareClouds } do for _, b in list do b:Destroy() end end
	for _, r in t.spareRings do r:Destroy() end
	if t.cone then t.cone:Destroy() end
	t.glow:Destroy()
end

return RocketSmoke
