-- Continuous Legendary effects use the recent flight path of the plane wearing them.
-- Work stays on this client. All pieces for one plane disappear together when it lands or changes trails.
local Mythical = require(script.Parent.MythicalTrailEffects)
local Rocket = require(script.Parent.RocketSmoke)
local Compact = require(script.Parent.CompactMesh)
local Finished = require(script.Parent.FinishedShape)
local Thrift = require(script.Parent.EffectThrift)
local breathe = require(script.Parent.Breathe)
local Effects = {}
local random = Random.new()
local OFF = CFrame.new(0, 1e5, 0)
local WHITE = Color3.new(1, 1, 1)
local JAWS = {
	upper_jaw = { offset = Vector3.new(0, 0.058356, 0.494816), size = Vector3.new(1.259032, 0.371288, 1.070369), turn = -1 },
	lower_jaw = { offset = Vector3.new(0, -0.058218, 0.422755), size = Vector3.new(1.159108, 0.371564, 0.914490), turn = 0.8 },
}
local SPARK_COLORS = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(100, 27, 5)),
	ColorSequenceKeypoint.new(0.65, Color3.fromRGB(246, 116, 28)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 227, 154)),
})
local GLINT_COLORS = ColorSequence.new(Color3.fromRGB(147, 118, 190), Color3.fromRGB(205, 162, 238))
local GLINT_FADE = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 0.78),
	NumberSequenceKeypoint.new(0.65, 0.76), NumberSequenceKeypoint.new(1, 1),
})
local function smooth(x)
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

-- Keep at most one committed sample per 1/40 second plus the current frame.
local function remember(s, now, frame, growth)
	local h = s.history
	if #h < 2 or now - h[#h - 1].time >= 1 / 40 then
		h[#h + 1] = { time = now, frame = frame, growth = growth }
	else
		local last = h[#h]
		last.time, last.frame, last.growth = now, frame, growth
	end
	if #h > 2 and h[2].time < now - 1.05 then table.remove(h, 1) end
	local before, last = h[#h - 1], h[#h]
	last.distance = if before then before.distance + (frame.Position - before.frame.Position).Magnitude else 0
end

-- Is it time to draw this trail again? The engine does not skip our work for what is out of view, so it is skipped here:
-- behind you or off the screen a trail is redrawn five times a second (so a quick turn never finds an old one), and at
-- once when it comes into view. Past the planes right beside you, the ones that redraw a whole surface or cloud do it 30
-- times a second, far off 20. In between they ride along with the plane (`ride`), which on a straight flight is the same.
-- However many there are, about PER_FRAME of them redraw in one frame: a crowd shares the turns, so a slow frame never
-- brings more work with it.
local REACH, UNSEEN, BESIDE, AFAR, PER_FRAME = 24, 0.2, 60, 180, 2
local crowd = { at = 0, frame = 1 / 60, now = 0, before = 0 } -- how many are taking turns, this frame and the last
local TAKES_TURNS = { pollen = true, sea = true, map = true, lava = true, dragon_embers = true, paint = true, blossom = true, pixel_burst = true, spirit_wake = true, shard_dust = true, pencil = true, leaves = true }
function Effects.due(s, now, view, fov, size)
	local up = math.tan(math.rad(fov) * 0.5)
	local across = up * size.X / math.max(size.Y, 1)
	local h, near, seen = s.history, math.huge, false
	for i = #h, 1, -4 do
		local p = view:PointToObjectSpace(h[i].frame.Position)
		local ahead = math.max(0, -p.Z)
		near = math.min(near, p.Magnitude)
		if p.Z < REACH and math.abs(p.X) < REACH + across * ahead and math.abs(p.Y) < REACH + up * ahead then seen = true end
	end
	s.pixels = size.Y / (2 * up * math.max(near, 1)) -- how many pixels tall one stud is at its nearest point
	if now ~= crowd.at then
		crowd.frame, crowd.before, crowd.now, crowd.at = math.clamp(now - crowd.at, 1 / 240, 0.1), crowd.now, 0, now
	end
	local queued = seen and near > BESIDE and TAKES_TURNS[s.kind]
	if queued then crowd.now += 1 end
	if seen and not s.seen then s.nextPose = 0 end
	s.seen = seen
	if now < (s.nextPose or 0) then return false end
	local wait = if not seen then UNSEEN elseif queued then math.max(if near < AFAR then 1 / 30 else 1 / 20, crowd.before * crowd.frame / PER_FRAME) else 0
	s.nextPose = now + wait * random:NextNumber(0.8, 1.2) -- (never all in the same frame)
	return true
end

local function past(s, time)
	if s.previewSpeed then
		return s.frame * CFrame.new(0, 0, math.max(0, s.now - time) * s.previewSpeed), 1
	end
	local h = s.history
	local lo, hi = 1, #h
	while lo < hi do
		local mid = math.ceil((hi + lo) / 2)
		if h[mid].time <= time then lo = mid else hi = mid - 1 end
	end
	local a, b = h[lo], h[lo + 1]
	if not b or time <= a.time then return a.frame, a.growth end
	local k = math.clamp((time - a.time) / (b.time - a.time), 0, 1)
	return a.frame:Lerp(b.frame, k), a.growth + (b.growth - a.growth) * k
end

local function makeBeam(s, name, colors, fade)
	if s.previewSpeed then
		-- ViewportFrames don't draw Beams. A slim streak and its bright tip share the flight endpoints.
		local line = Instance.new("Part")
		line.Name, line.Anchored, line.CanCollide, line.CanTouch, line.CanQuery = name, true, false, false, false
		line.Material, line.Color, line.Transparency = Enum.Material.Neon, colors.Keypoints[2].Value, 1
		line.Parent = s.anchor
		local tip = line:Clone()
		tip.Name, tip.Color, tip.Parent = name .. "Tip", colors.Keypoints[#colors.Keypoints].Value, s.anchor
		return { line = line, tip = tip }
	end
	local a, b, beam = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
	a.Parent, b.Parent = s.anchor, s.anchor
	beam.Attachment0, beam.Attachment1 = a, b
	beam.Name, beam.Color, beam.Transparency = name, colors, fade
	beam.FaceCamera, beam.LightEmission, beam.LightInfluence, beam.Segments = true, 1, 0, 4
	beam.Enabled, beam.Parent = false, s.anchor
	return { a = a, b = b, beam = beam }
end

local function hideStroke(q)
	if q.beam then q.beam.Enabled = false else q.line.Transparency, q.tip.Transparency = 1, 1 end
end

local function stroke(q, a, b, thin, thick, brightness, clear)
	if q.beam then
		q.a.WorldPosition, q.b.WorldPosition = a, b
		q.beam.Width0, q.beam.Width1 = thin, thick
		q.beam.Brightness, q.beam.Enabled = brightness, true
	else
		local delta = b - a
		if delta.Magnitude < 0.01 then hideStroke(q); return end
		local dir = delta.Unit
		local turn = CFrame.lookAlong(Vector3.zero, dir)
		q.line.Size = Vector3.new(thick, thick, delta.Magnitude)
		q.line.CFrame = CFrame.new((a + b) * 0.5) * turn
		q.tip.Size = Vector3.new(thick * 1.18, thick * 1.18, delta.Magnitude * 0.22)
		q.tip.CFrame = CFrame.new(b - delta * 0.11) * turn
		q.line.Transparency, q.tip.Transparency = clear, clear
	end
end

local function jaws(s, now)
	local phase = (now - s.start + s.phase) % 2.36
	if phase >= 0.85 then
		if s.showing then
			for _, jaw in s.jaws do jaw.CFrame = OFF end
			s.showing = false
		end
		return
	end
	local delay = 0.024 + 0.026 * phase + 0.024 * smooth((phase - 0.68) / 0.17)
	local frame, growth = past(s, now - delay)
	local gape = 0.12 + 0.65 * smooth(phase / 0.18) - 0.59 * smooth((phase - 0.39) / 0.13)
	local size = math.max(0.005, 3 * growth * smooth(phase / 0.12) * (1 - smooth((phase - 0.66) / 0.19)))
	local hinge = frame * CFrame.new(0.42, 0.22 + 0.88 * math.sin(phase / 0.85 * math.pi), 0) * CFrame.Angles(0, -0.56, 0)
	for name, data in JAWS do
		local jaw = s.jaws[name]
		local needsSize = s.jawSize ~= size
		if not jaw and s.shapes[name] then
			jaw = s.shapes[name].part:Clone()
			jaw.Material, jaw.Color = Enum.Material.SmoothPlastic, WHITE
			jaw.CFrame, jaw.Parent, s.jaws[name] = OFF, s.anchor, jaw
			needsSize = true
		end
		if jaw then
			if needsSize then jaw.Size = data.size * size end
			jaw.CFrame = hinge * CFrame.Angles(gape * data.turn, 0, 0) * CFrame.new(data.offset * size)
		end
	end
	s.showing, s.jawSize = true, size
end

local function triangular(low, high, mode)
	local r = random:NextNumber()
	if r < (mode - low) / (high - low) then return low + math.sqrt(r * (high - low) * (mode - low)) end
	return high - math.sqrt((1 - r) * (high - low) * (high - mode))
end

local function spray(s, now, side, count)
	local kick, lift = random:NextNumber(9, 25), random:NextNumber(2, 13)
	for _ = 1, count do
		local q = table.remove(s.spare) or makeBeam(s, "GrindingSpark", SPARK_COLORS, NumberSequence.new(0))
		q.side, q.born = side, now + random:NextNumber(0, 0.02)
		q.life, q.exposure = triangular(0.14, 0.58, 0.27), triangular(0.030, 0.14, 0.069)
		q.kick, q.lift = kick * random:NextNumber(0.57, 1.46), lift + random:NextNumber(-4, 6)
		q.gravity, q.width, q.heat = random:NextNumber(48, 95), random:NextNumber(0.028, 0.078), random:NextNumber(0.63, 1)
		table.insert(s.sparks, q)
	end
end

local function sparkPoint(s, q, now, age)
	local f = past(s, now - age * 0.56)
	local travel = (1 - math.exp(-1.65 * age)) / 1.65
	return f * Vector3.new(q.side * (1.44 + travel * q.kick), -0.48 + travel * q.lift, 0)
		- Vector3.yAxis * (q.gravity * age * age * 0.5)
end

local function sparks(s, now)
	if now >= s.nextBurst then
		s.nextBurst = now + random:NextNumber(0.52, 0.94)
		local side = if random:NextInteger(0, 1) == 0 then -1 else 1
		spray(s, now, side, random:NextInteger(3, 7))
		if random:NextNumber() < 0.32 then spray(s, now + random:NextNumber(0.04, 0.09), side, random:NextInteger(2, 4)) end
	end
	for i = #s.sparks, 1, -1 do
		local q = s.sparks[i]
		local age = now - q.born
		if age >= q.life then
			hideStroke(q)
			table.insert(s.spare, q)
			s.sparks[i] = s.sparks[#s.sparks]
			s.sparks[#s.sparks] = nil
		elseif age >= 0 then
			local tail = math.max(0, age - q.exposure)
			local width = q.width * math.min(1, (q.life - age) * 18)
			stroke(q, sparkPoint(s, q, now, tail), sparkPoint(s, q, now, age), width * 0.10, width,
				4 * q.heat * (1 - 0.66 * age / q.life), 0.12 + 0.4 * age / q.life)
		end
	end
end

local function createWake(s)
	local assets = s.assets
	local rig = assets and assets:FindFirstChild("CloakStream")
	local template = rig and (if rig:IsA("MeshPart") then rig else rig:FindFirstChildWhichIsA("MeshPart", true))
	local mesh = s.shapes.cloak_stream
	if not (template and mesh) then return end
	local part = mesh.part:Clone()
	-- Rojo can deliver the binds while Studio strips MeshContent. Always use the canonical mesh from the catalog.
	for _, child in part:GetChildren() do if child:IsA("Bone") then child:Destroy() end end
	for _, child in template:GetChildren() do if child:IsA("Bone") then child:Clone().Parent = part end end
	part.Size = template.Size
	local bones = {}
	for _, bone in part:GetDescendants() do
		if bone:IsA("Bone") then
			local k = bone:GetAttribute("WakeK")
			if typeof(k) == "number" then
				local bind = part.CFrame:ToObjectSpace(bone.WorldCFrame)
				bones[#bones + 1] = {bone = bone, k = k, bind = bind}
			end
		end
	end
	if #bones ~= 13 then part:Destroy(); return end
	table.sort(bones, function(a, b) return a.k < b.k end)
	for _, row in bones do
		row.parentBind = if row.bone.Parent:IsA("Bone") then part.CFrame:ToObjectSpace(row.bone.Parent.WorldCFrame) else CFrame.identity
		row.inverse = row.bone.CFrame:Inverse() * row.parentBind:Inverse()
	end
	part.Name, part.Material, part.Color = "CloakStream", Enum.Material.Glass, Color3.fromRGB(219, 211, 233)
	part.Transparency, part.Reflectance, part.CastShadow = 0.73, 0.04, false
	if s.previewSpeed then
		-- The preview bends its paper print under this faint surface. Keep the creases, without
		-- painting a solid ribbon over the warped ruling.
		part.Material, part.Color, part.Transparency = Enum.Material.SmoothPlastic, Color3.fromRGB(216, 224, 238), 0.84
	end
	part.CFrame, part.Parent = OFF, s.anchor
	s.bones, s.wake = bones, part
	for i = 1, 3 do s.glints[i] = makeBeam(s, "CloakGlint", GLINT_COLORS, GLINT_FADE) end
end

local function cloak(s, now)
	if not s.wake then
		if now < s.nextLoad then return end
		s.nextLoad = now + 0.3
		createWake(s)
		if not s.wake then return end
	end
	local first, last = past(s, now), past(s, now - 0.8)
	local frame = CFrame.new((first.Position + last.Position) / 2) * first.Rotation
	-- Keeping the part near the midpoint also keeps its native render bounds over the flight path.
	s.wake.CFrame = frame
	for i, row in s.bones do
		local k = row.k
		local f, growth = past(s, now - k * 0.8)
		local phase = k * 22 - now * 3.9
		local width = (0.48 + 2.25 * (1 - math.exp(-16 * k))) * (1 - k ^ 2.4) * growth
		local height = width * (0.41 + 0.12 * math.sin(phase))
		local center = f * Vector3.new(width * 0.17 * math.sin(phase * 0.74), height * 0.31 * math.cos(phase), 0)
		local turn = f.Rotation * CFrame.Angles(0, 0, 0.20 * math.sin(phase))
		local target = CFrame.new(center) * turn * row.bind.Rotation
		row.bone.Transform = row.inverse * frame:ToObjectSpace(target)
		if s.previewSpeed then row.center, row.radius = center, width end
		-- The textureless glass bends the room. Tiny broken reflections pick out three separate creases.
		row.glint = center + turn:VectorToWorldSpace(Vector3.new(width * 0.77 * math.cos(phase), height * math.sin(phase), 0))
	end
	for i, g in s.glints do
		local station = 2 + (i - 1) * 4
		if now - s.start > s.bones[station].k * 0.8 then
			stroke(g, s.bones[station].glint, s.bones[station + 1].glint, 0.025, 0.055, 1, 0.5)
		else hideStroke(g) end
	end
end

-- The stinger leaves one connected volume. Each cross-section follows the
-- same gust as the flowers born there, even when the plane banks away.
Effects.windSpeed = 7.8
function Effects.wind(frame, born)
	local angle = born * 7 + 0.35 * math.sin(born * 2)
	return (frame.RightVector * math.cos(angle) + frame.UpVector * math.sin(angle)) * Effects.windSpeed
end

local STATIONS, PLANES, DURATION = 30, 6, 0.58
local profile = {0, 0.055, 0.30, 0.74, 1, 0.74, 0.30, 0.055, 0}
local blush = Color3.fromRGB(255, 89, 156)
local rose = Color3.fromRGB(242, 42, 121)
local honey = Color3.fromRGB(235, 132, 25)
local sun = Color3.fromRGB(255, 209, 88)
local sea = Color3.fromRGB(12, 175, 133)
local ocean = Color3.fromRGB(22, 125, 224)
local aqua = Color3.fromRGB(101, 228, 239)
-- One shared, vertically seamless foam mask. Broad banks of froth split into
-- lace and pinholes. The image stays fixed while the crests move through it.
local foamImage
local function foamMask(service)
	if foamImage then return foamImage end
	local size = Vector2.new(128, 256)
	local image = service:CreateEditableImage({Size = size})
	if not image then return nil end
	foamImage = image -- (shared while it is still being painted, so two sea trails never paint two)
	local pixels = buffer.create(size.X * size.Y * 4)
	buffer.fill(pixels, 0, 255)
	for y = 0, size.Y - 1 do
		breathe()
		local angle = 2 * math.pi * y / size.Y
		local v, w = math.cos(angle), math.sin(angle)
		for x = 0, size.X - 1 do
			local u = x / size.X
			local bank = math.noise(u * 4, v * 1.9, w * 1.9)
			local ripple = math.noise(u * 13, v * 5, w * 5)
			local pores = math.noise(u * 35, v * 12, w * 12)
			local grain = math.noise(u * 77, v * 28, w * 28)
			local mass = 0.045 + bank + 0.52 * ripple + 0.21 * grain
			local holes = math.abs(pores + 0.23 * grain)
			local lace = smooth((0.24 + mass * 0.58 - holes) * 12)
			local alpha = smooth((mass + 0.34) * 6) * math.max(lace, smooth((mass - 0.08) * 8))
			buffer.writeu8(pixels, (y * size.X + x) * 4 + 3, math.floor(255 * alpha))
		end
	end
	image:WritePixelsBuffer(Vector2.zero, size, pixels)
	return image
end

-- A fine spray thins to isolated flecks at the sides. Reuse the same
-- seamless alpha mask across colours, with different offsets per band.
local paintImage
local function paintMask(service)
	if paintImage then return paintImage end
	local size = Vector2.new(128, 512)
	local image = service:CreateEditableImage({Size = size})
	if not image then return nil end
	paintImage = image
	local pixels = buffer.create(size.X * size.Y * 4)
	buffer.fill(pixels, 0, 255)
	local random = Random.new(73)
	for y = 0, size.Y - 1 do
		breathe()
		for x = 0, size.X - 1 do
			local core = 1 - smooth(math.abs((x + 0.5)/64 - 1))
			local grain = random:NextNumber()
			local alpha = if grain < 0.09 + core * 0.48 then 1 else core * 0.36 * grain
			buffer.writeu8(pixels, 4*(y*size.X+x)+3, math.floor(255*alpha))
		end
	end
	image:WritePixelsBuffer(Vector2.zero, size, pixels)
	return image
end

function Effects.paintWidth(age)
	local k = math.clamp(age / DURATION, 0, 1)
	return 0.33 + 1.65 * (1 - (1-k)^3) + 0.36*k
end

local function paintSection(s, i, frame, k, now, width, fade)
	for layer, rows in s.slices do
		local row = rows[i]
		local band = math.ceil(layer / 2)
		local lane = 2 * (band-1) / (#s.palette-1) - 1
		local tilt = if layer % 2 == 0 then 0.84 else -0.84
		local wave = 0.08 * math.sin(13*k - 2*now + band)
		for j = 1, #profile do
			local u = (j-5)/4
			local x = lane + 0.54*u
			local y = wave + u*tilt*0.58 + 0.07*math.sin(18*k + band + u*2 - now*3)
			s.mesh:SetPosition(row[j], frame * Vector3.new(width*x, width*y, 0))
			s.mesh:SetColorAlpha(row.tint[j], fade * (1-u^4) * 0.91)
			if s.mask then
				s.mesh:SetUV(row.uv[j], Vector2.new(0.5 + 0.49*u, 6*k - (now*1.8 % 1) + 0.13*layer))
			end
		end
	end
end

-- Bake small, overlapping curls into the soot once. Their relief changes
-- brightness much more than opacity, so scenery cannot show through the ash.
local ashImage
local function ashMask(service)
	if ashImage then return ashImage end
	local side = 192
	local size = Vector2.new(side,side)
	local image = service:CreateEditableImage({Size = size})
	if not image then return nil end
	ashImage = image -- Share the texture even while its layers are being baked.
	local heights = table.create(side*side,0)
	local function index(x,y)
		return (y%side)*side+x%side+1
	end
	-- Stack rounded caps at successively smaller scales. Taking the highest
	-- surface at each scale leaves a crease where neighbouring curls meet.
	local rng = Random.new(418)
	for _,radius in {35,16,7,3,1.5} do
		local caps = table.create(side*side,0)
		for _ = 1,math.ceil(1.6*side*side/(radius*radius)) do
			breathe()
			local x,y = rng:NextNumber(0,side),rng:NextNumber(0,side)
			local r = radius*rng:NextNumber(0.54,1.31)
			for py = math.floor(y-r),math.ceil(y+r) do
				for px = math.floor(x-r),math.ceil(x+r) do
					local h = r*r-(px-x)^2-(py-y)^2
					local i = index(px,py)
					if h > caps[i] then caps[i] = h end
				end
			end
		end
		for i,h in caps do heights[i] += math.sqrt(h)*radius^(-0.25) end
	end
	local pixels = buffer.create(side*side*4)
	for y = 0,side-1 do
		breathe()
		for x = 0,side-1 do
			local i = index(x,y)
			local h = heights[i]
			local slope = (h-heights[index(x-1,y-2)])/2.24
			local shadow = math.max(0,(heights[index(x-4,y-8)]-h)/9,
				(heights[index(x-9,y-18)]-h)/20)
			local light = smooth(0.55+0.36*slope-0.51*shadow+0.13*math.noise(x*0.45,y*0.45,1))
			local offset = (i-1)*4
			buffer.fill(pixels,offset,math.floor(68+187*light),3)
			buffer.writeu8(pixels,offset+3,math.floor(255*(0.85+0.15*light)))
		end
	end

	image:WritePixelsBuffer(Vector2.zero,size,pixels)
	return image
end


local coal, ember, gold = Color3.fromRGB(29,26,34), Color3.fromRGB(255,65,9), Color3.fromRGB(255,189,44)
local function lavaTint(k, weight)
	local heat = (1-smooth(k/0.66))*weight^3
	return coal:Lerp(ember, smooth(heat*1.6)):Lerp(gold, heat^4)
end

-- The ash is a moving bank of overlapping, rounded lobes. Each has a
-- turbulent skin, a soft silhouette and a hot inward side facing the fire.
local BANKS = 32
local dragonCoal, dragonAsh = Color3.fromRGB(19,12,15), Color3.fromRGB(76,49,44)
local function addBillows(s)
	local mesh = s.mesh
	s.billows = {}
	for i = 1, BANKS*3 do
		breathe()
		local small = i%3 ~= 1
		local sides, rings = if small then 6 else 8, if small then 4 else 5
		local repeatX = if small then 1 else 2
		local lobe = {}
		s.billows[i] = lobe
		local function vertex(n, u, v)
			local rough = math.noise(n.X*2+i, n.Y*2, n.Z*2)
			local q = {n=n, offset=n*(1+0.16*rough), rough=rough,
				id=mesh:AddVertex(n), tint=mesh:AddColor(coal,0)}
			if s.mask then q.uv = mesh:AddUV(Vector2.new(repeatX*u+i*0.37, v*repeatX*0.52+i*0.21)) end
			table.insert(lobe,q)
			return q
		end
		local function face(a,b,c,poleUV)
			local id = mesh:AddTriangle(a.id,b.id,c.id)
			mesh:SetFaceColors(id,{a.tint,b.tint,c.tint})
			if s.mask then mesh:SetFaceUVs(id,{poleUV or a.uv,b.uv,c.uv}) end
		end
		-- Give each polar triangle its own centre longitude. Sharing one UV
		-- here stretches the curls into long stripes as a cloud rolls over.
		local function pole(j,v)
			if s.mask then
				return mesh:AddUV(Vector2.new(repeatX*(j-0.5)/sides+i*0.37,v*repeatX*0.52+i*0.21))
			end
		end
		local top = vertex(Vector3.yAxis,0.5,0)
		local bottom = vertex(-Vector3.yAxis,0.5,1)
		local previous
		for r = 1,rings-1 do
			local ring = {}
			local lat = math.pi*r/rings
			for j = 0,sides do
				local a = 2*math.pi*j/sides
				local n = Vector3.new(math.sin(lat)*math.cos(a),math.cos(lat),math.sin(lat)*math.sin(a))
				ring[j] = vertex(n,j/sides,r/rings)
				if j > 0 then
					if previous then
						face(previous[j-1],previous[j],ring[j])
						face(previous[j-1],ring[j],ring[j-1])
					else
						face(top,ring[j],ring[j-1],pole(j,0))
					end
					if r == rings-1 then face(bottom,ring[j-1],ring[j],pole(j,1)) end
				end
			end
			previous = ring
		end
	end
end

local ashLight = Color3.fromRGB(166,166,188)
local function billows(s,now,frame,eye)
	local mesh = s.mesh
	local elapsed = now-s.start
	local camera = eye or (frame * Vector3.new(0,12,18))
	local dragon = s.kind == "dragon_embers"
	local dark, lightAsh = if dragon then dragonCoal else coal, if dragon then dragonAsh else ashLight
	for i,lobe in s.billows do
		local bank = math.floor((i-1)/3)
		local child = (i-1)%3
		local phase = elapsed/2.3 + bank/BANKS
		local k = phase%1
		local seed = bank*2.39996 + math.floor(phase)*1.7
		local opacity = (if dragon then smooth(k/0.068) else smooth((k-0.065)/0.105))*(1-smooth((k-0.63)/0.37))
		if not s.previewSpeed then opacity *= smooth((elapsed-k*2.3)/0.12) end
		local f = past(s,now-k*DURATION)
		-- Each pair of smaller rolls grows out of the same parent and moves
		-- with it. The broad centres overlap along the flight path.
		local swell = (if dragon then 0.72+1.27*smooth(k/0.16)+0.54*k else 0.62+1.55*smooth(k/0.25)+0.84*k)*s.lavaScale
		local size = swell*(0.94+0.16*math.sin(bank*1.32)+0.07*math.sin(seed*3.2))
		local a = seed+0.55*math.sin(4*k+seed)
		local outward = f.RightVector*math.cos(a)+f.UpVector*math.sin(a)
		local centre = f.Position + outward*swell*0.23
		if child > 0 then
			local angle = a+(child-1)*2.75+0.65*k
			outward = f.RightVector*math.cos(angle)+f.UpVector*math.sin(angle)
			centre += size*(outward*0.91+f.LookVector*0.32*math.sin(seed+child))
			size *= 0.68+0.16*math.sin(seed*2+child)
		end
		local view = camera-centre
		if eye and not s.previewSpeed then opacity *= smooth((view.Magnitude-5)/9) end
		if opacity < 0.002 then
			if not lobe[1].hidden then
				for _,v in lobe do mesh:SetColorAlpha(v.tint,0) end
				lobe[1].hidden = true
			end
			continue
		end
		lobe[1].hidden = false
		local roll = f.Rotation*CFrame.Angles(k*2,seed+k,seed+2*k)
		local localPose = frame:ToObjectSpace(CFrame.new(centre)*roll)
		local axis = frame:VectorToObjectSpace(f.ZVector)
		local sight = roll:VectorToObjectSpace(view/math.max(view.Magnitude,0.01))
		local inward = roll:VectorToObjectSpace(-outward)
		local light = roll:VectorToObjectSpace(Vector3.new(-0.35,0.84,-0.41))
		local heat = if dragon then (1-smooth(k/0.60))*(0.51+0.23*math.sin(seed)) else (1-smooth(k/0.28))*(0.82+0.18*math.sin(seed))
		for _,v in lobe do
			local facing = v.n:Dot(sight)
			local alpha = opacity*smooth((facing+0.05)/0.79)
			mesh:SetColorAlpha(v.tint,alpha)
			local point = localPose*(v.offset*size)
			if child == 0 then
				point += axis*((point-localPose.Position):Dot(axis)*(if dragon then 0.85 else 0.42))
			end
			mesh:SetPosition(v.id,point)
			if alpha > 0 then
				local shade = smooth(0.46+0.50*v.n:Dot(light)+v.rough*0.36)
				local hot = heat*smooth((v.n:Dot(inward)+0.53+v.rough*0.4)/0.85)
				mesh:SetColor(v.tint,dark:Lerp(lightAsh,shade):Lerp(ember:Lerp(gold,hot^4),hot))
			end
		end
	end
end

-- Narrow streams of fire remain visible through gaps between the clouds.
local function lavaSection(s,i,frame,k,now,fade)
	if k >= 0.42 then -- burnt out from here back: told so once
		if s.burnt[i] then return end
		s.burnt[i] = true
	end
	local flow = 22*k-3.8*now
	for layer,rows in s.slices do
		local row = rows[i]
		local a = layer*math.pi/3 + 0.5*math.sin(7*k-now)
		local dir = Vector3.new(math.cos(a),math.sin(a),0)
		local shift = Vector3.new(math.sin(flow+layer*2),math.cos(flow*0.8+layer),0)
		local width = (0.64+0.8*smooth(k/0.14)+0.27*math.sin(flow+layer)^2)*s.lavaScale
		for j,weight in profile do
			s.mesh:SetPosition(row[j],frame*(shift*(0.12+0.6*smooth(k/0.15))*s.lavaScale+dir*width*((j-5)/4)))
			s.mesh:SetColorAlpha(row.tint[j],fade*math.sqrt(weight)*(1-smooth(k/0.42)))
			if s.mask then
				s.mesh:SetUV(row.uv[j],Vector2.new((j-1)/42,0.76*k-(now*0.21%1)+layer*0.17))
			end
		end
	end
end


local function cinderPart(s, name, material, tint, class)
	local p = Instance.new(class or "Part")
	p.Name, p.Material, p.Color = name, material, tint
	p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
	p.Transparency, p.Parent = 1, s.anchor
	return p
end

-- One repeat of the plume is a twisted hexagonal cage. Each triangular
-- face splits into three smaller copies around a recessed, translucent
-- centre. A second, counter-turning copy runs through the open interior.
local DYE_STEPS = 24
local TURN = math.pi/6
-- A single repeating wash spans four consecutive lattice cells. The
-- spiral centres and broken white fold marks cross the crystal edges.
local DYE_REPEAT = 4
local dyeImage
local function dyeWash(service,inks)
	if dyeImage then return dyeImage end
	local side = 256
	local size = Vector2.new(side,side)
	local image = assert(service:CreateEditableImage({Size=size}))
	dyeImage = image
	local pixels = buffer.create(side*side*4)
	local tau = 2*math.pi
	for y = 0,side-1 do
		breathe()
		for x = 0,side-1 do
			local u,v = x/side,y/side
			local row = math.floor(v+0.5)
			local dx,dy = (u+0.5)%1-0.5,v-row
			local r = math.sqrt(dx*dx+dy*dy)
			local a = math.atan2(dy,dx)
			local n = math.noise(13*dx,13*dy,0.53)
			local grain = math.noise(86*dx,86*dy,0.27)
			local whirl = a/tau+2.55*r
			local join = 1-smooth((r-0.37)/0.13)
			local base = u+v+0.12*math.sin(tau*(u-v))
			local phase = base+((whirl-base+0.5)%1-0.5)*join
			local band = ((phase+0.025*n+0.012*grain)%1)*#inks
			local j = math.floor(band)
			local ink = inks[j+1]:Lerp(inks[(j+1)%#inks+1],smooth((band-j-0.48)/0.51))
			local rays = math.cos(19*a+5*r+1.7*n+0.8*grain)
			local white = smooth((rays+0.85*n+0.38*grain-0.48)/0.5)*join*smooth(r/0.05)
			local tint = ink:Lerp(WHITE,white*0.96)
			local offset = 4*(y*side+x)
			buffer.writeu8(pixels,offset,math.round(255*tint.R))
			buffer.writeu8(pixels,offset+1,math.round(255*tint.G))
			buffer.writeu8(pixels,offset+2,math.round(255*tint.B))
			buffer.writeu8(pixels,offset+3,255)
		end
	end
	image:WritePixelsBuffer(Vector2.zero,size,pixels)
	return image
end

local function dyeSection(service,s,section)
	local mesh = assert(service:CreateEditableMesh())
	s.dyeMeshes[section+1] = mesh
	local function triangle(a,b,c,shade,alpha)
		local id = mesh:AddTriangle(a.id,b.id,c.id)
		local uv = {}
		local start
		for i,v in {a,b,c} do
			-- Undo the half-sector twist so the next cell picks up exactly
			-- where this one ends. Unwrap triangles crossing the angle seam.
			local z = v.p.Z+0.5
			local u = v.u
			start = start or u
			u += math.round(start-u)
			uv[i] = mesh:AddUV(Vector2.new(u,(section+z)/DYE_REPEAT))
		end
		local tint = WHITE:Lerp(Color3.new(0.45,0.38,0.63),math.clamp(0.11-shade*0.36,0,1))
		local color = mesh:AddColor(tint,0.84+0.16*alpha)
		mesh:SetFaceColors(id,{color,color,color})
		mesh:SetFaceUVs(id,uv)
	end

	local function vertex(p,u)
		return {p=p,u=u,id=mesh:AddVertex(p)}
	end
	local function middle(a,b)
		local du = b.u-a.u
		return vertex((a.p+b.p)/2,a.u+(du-math.round(du))/2)
	end
	local function split(a,b,c,level,seed)
		breathe()
		if level==0 then
			triangle(a,b,c,({0.02,-0.32,0.12})[seed%3+1],0.95)
			return
		end
		local ab,bc,ca = middle(a,b),middle(b,c),middle(c,a)
		split(a,ab,ca,level-1,seed+1)
		split(ab,b,bc,level-1,seed+2)
		split(ca,bc,c,level-1,seed+3)
		-- Recess each smaller triangle into the volume. The three planes
		-- share the same dye coordinates, even at the bottom of the recess.
		local p = (a.p+b.p+c.p)/3
		local du,dv = b.u-a.u,c.u-a.u
		local u = a.u+(du-math.round(du)+dv-math.round(dv))/3
		local inset = vertex(Vector3.new(p.X,p.Y,0)*(if level==2 then 0.87 else 0.96)+Vector3.zAxis*p.Z,u)
		triangle(ab,bc,inset,-0.42,0.48)
		triangle(bc,ca,inset,0.04,0.19)
		triangle(ca,ab,inset,0.31,0.41)
	end
	local front,back = {},{}
	for j = 1,6 do
		local a = (j-1)*2*TURN
		local r = if j%2==1 then 1.19 else 0.67
		front[j] = vertex(Vector3.new(r*math.cos(a),r*math.sin(a),-0.5),a/(2*math.pi))
		back[j] = vertex(Vector3.new(r*math.cos(a+TURN),r*math.sin(a+TURN),0.5),a/(2*math.pi))
	end
	for j = 1,6 do
		local k = j%6+1
		split(front[j],front[k],back[j],2,j)
		split(back[j],front[k],back[k],2,j+1)
	end
	mesh = Compact(mesh) -- built: from here its points only move
	if not s.dyeMeshes then mesh:Destroy(); return end
	s.dyeMeshes[section+1] = mesh
	local part = service:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
	if s.dead then part:Destroy(); return end
	s.unitSize = part.MeshSize
	part.Name,part.Color,part.Material = "DyeLattice",WHITE,Enum.Material.SmoothPlastic
	part.Anchored,part.CanCollide,part.CanTouch,part.CanQuery,part.CastShadow = true,false,false,false,false
	part.DoubleSided,part.Transparency = true,1
	part.TextureContent = Content.fromObject(s.dyeImage)
	return part
end

local function buildDye(s)
	local service = game:GetService("AssetService")
	s.dyeImage = dyeWash(service,s.inks)
	if s.dead then return end
	s.dyeMeshes = {}
	local sections = {}
	for i = 1,DYE_REPEAT do
		local part = dyeSection(service,s,i-1)
		if not part then return end
		part.Parent = s.anchor
		sections[i] = part
	end
	for i = 1,DYE_STEPS do
		breathe()
		local source = sections[1+(i-1)%DYE_REPEAT]
		local outer = if i<=DYE_REPEAT then source else source:Clone()
		local inner = source:Clone()
		outer.Parent,inner.Parent = s.anchor,s.anchor
		s.cells[i] = {outer=outer,inner=inner}
	end
end

local function clearDyeMeshes(s)
	if not s.dyeMeshes then return end
	for _,mesh in s.dyeMeshes do mesh:Destroy() end
	s.dyeMeshes = nil
end

local function startDye(s)
	local ok,err = pcall(buildDye,s)
	if ok or s.dead then return end
	warn("Tie-Dye using a simpler crystal lattice: "..tostring(err))
	clearDyeMeshes(s)
	for i = 1,DYE_STEPS do
		local cell = {}
		for j = 1,4 do
			cell[j] = cinderPart(s,"DyeFacet",Enum.Material.SmoothPlastic,s.inks[1+(i+j)%#s.inks],"WedgePart")
		end
		s.cells[i] = cell
	end
end

-- Advance rigid cells along the recorded path. The nested turns settle
-- briefly at each sixth of a revolution. No vertex waves or scrolling UVs.
local function latticeTurn(turns)
	local whole = math.floor(turns)
	return (whole+smooth((turns-whole)/0.84))*2*TURN
end

local function dye(s,now,frame,eye)
	if not s.cells[DYE_STEPS] then return end
	local elapsed = now-s.start
	local scale = if s.previewSpeed then math.min(1,s.previewSpeed*DURATION/38) else 1
	local phase = elapsed*DYE_STEPS/4.4
	local previous = frame
	for j = 0,DYE_STEPS-1 do
		local index = j-math.floor(phase)
		local cell = s.cells[1+index%DYE_STEPS]
		local k = (j+phase%1)/DYE_STEPS
		local f = past(s,now-k*DURATION)
		local delta = f.Position-previous.Position
		local length = delta.Magnitude
		local midpoint = previous.Position+delta*0.5
		local up = previous.UpVector:Lerp(f.UpVector,0.5)
		previous = f
		local opacity = 1-smooth((k-0.51)/0.49)
		if not s.previewSpeed then opacity *= smooth(((eye-midpoint).Magnitude-5)/10) end
		if length<0.005 then opacity = 0 end
		local pose = if length>0.005 then CFrame.lookAlong(midpoint,-delta,up) else f
		local width = scale*(0.50+1.38*smooth(k/0.24)+0.77*k)
		local angle = index*TURN+latticeTurn(elapsed*0.77)
		if cell.outer then
			Thrift.pose(cell.outer,pose*CFrame.Angles(0,0,angle),Vector3.new(s.unitSize.X*width,s.unitSize.Y*width,math.max(0.01,length*1.08)),1-0.53*opacity)
			Thrift.pose(cell.inner,pose*CFrame.Angles(0,0,index*TURN-latticeTurn(elapsed*1.31)),Vector3.new(s.unitSize.X*width*0.56,s.unitSize.Y*width*0.56,math.max(0.01,length*1.08)),1-0.89*opacity)
		else
			for m,part in cell do
				part.Size = Vector3.new(width,0.64*width,math.max(0.01,length*1.08))
				part.CFrame = pose*CFrame.Angles(0,0,angle+m*math.pi/2)*CFrame.new(0,width*0.38,0)
				part.Transparency = 1-0.76*opacity
			end
		end
	end
end


-- Trace the equator of the existing folded star and heart. Their top
-- and bottom fans share this outline, even when the import splits vertices.
local outlines = {}
local graphite = Color3.fromRGB(60,59,72)
local function outline(source)
	local service = game:GetService("AssetService")
	local original = service:CreateEditableMeshAsync(source.MeshContent)
	local mesh = assert(service:CreateEditableMesh())
	local span = math.max(source.MeshSize.X,source.MeshSize.Z)
	local edges = 0
	local segments = {}
	local function edge(a,b)
		table.insert(segments,{a,b})
		local axis = (b-a).Unit
		local side = axis:Cross(Vector3.yAxis).Unit
		local w = 0.024+0.004*math.sin(edges*4)
		local rings = {}
		for j,p in {a-axis*w,(a+b)*0.5+side*(w*0.21),b+axis*w} do
			local ring = {}
			for k,d in {side,Vector3.yAxis,-side,-Vector3.yAxis} do
				ring[k] = mesh:AddVertex(p+d*w*(if j==2 then 0.88 else 1))
			end
			if j>1 then
				local prev = rings[j-1]
				for k = 1,4 do
					local n = k%4+1
					mesh:AddTriangle(prev[k],prev[n],ring[n])
					mesh:AddTriangle(prev[k],ring[n],ring[k])
				end
			end
			rings[j] = ring
		end
		edges += 1
	end
	for _,id in original:GetFaces() do
		breathe()
		local rim,top = {},false
		for _,v in original:GetFaceVertices(id) do
			local p = original:GetPosition(v)/span
			if math.abs(p.Y)<0.001 then table.insert(rim,p) elseif p.Y>0 then top=true end
		end
		if top and #rim==2 then edge(rim[1],rim[2]) end
	end
	original:Destroy()
	assert(edges>=10,"Missing folded paper outline")
	local part = Finished(mesh)
	part.DoubleSided = true
	-- Imported faces have no drawing order. Walk the connected rim from
	-- its lowest point, where the sketch sits on the graphite line.
	local start = segments[1][1]
	for _,pair in segments do
		for _,v in pair do if v.Z<start.Z then start=v end end
	end
	local path = {start}
	while #segments>0 do
		local found
		for i,pair in segments do
			for j,v in pair do
				if (v-path[#path]).Magnitude<0.001 then
					table.insert(path,pair[3-j])
					found=i
					break
				end
			end
			if found then break end
		end
		assert(found,"Broken doodle outline")
		table.remove(segments,found)
	end
	return {part=part,unit=part.MeshSize,path=path}
end

-- The streamer is a coiled strip. Average opposite edges of each
-- cross-section, then follow the coil from one end to the other.
local function curlPath(part)
	local mesh = game:GetService("AssetService"):CreateEditableMeshAsync(part.MeshContent)
	local size = part.MeshSize
	local span = math.max(size.X,size.Y,size.Z)
	local rows = {}
	for _,id in mesh:GetVertices() do
		breathe()
		local v = mesh:GetPosition(id)/span
		local row
		for _,r in rows do
			if Vector2.new(v.X-r.low.X,v.Y-r.low.Y).Magnitude<0.055 then row=r break end
		end
		if row then row.low,row.high = row.low:Min(v),row.high:Max(v)
		else table.insert(rows,{low=v,high=v}) end
	end
	mesh:Destroy()
	local path = {}
	for _,r in rows do table.insert(path,(r.low+r.high)*0.5) end
	table.sort(path,function(a,b) return a.Z<b.Z end)
	assert(#path>=2,"Missing curl path")
	return path
end

local function pencilShape(s,name)
	local source = s.shapes[name]
	if not source then return nil end
	if name=="curl" then
		if source.path==nil then
			source.path=false
			task.spawn(function()
				local ok,path = pcall(curlPath,source.part)
				if ok then source.path=path else warn("Doodle curl: "..tostring(path)) end
			end)
		end
		return source
	end
	if outlines[name]==nil then
		outlines[name] = false
		task.spawn(function()
			local ok,result = pcall(outline,source.part)
			if ok then outlines[name] = result
			else
				warn("Using folded "..name.." for Doodles: "..tostring(result))
				outlines[name] = source
			end
		end)
	end
	return outlines[name]
end

local MARKS = 44
local DOODLE_TRAVEL_SECONDS = 16
local DRAW_SHARE = 0.75
local DOODLE_TURN_SECONDS = 8
local symbols = {"star","heart","star","curl","star","heart"}

-- Keep each drawing stable as it travels along its stroke.
local function mark(s,id)
	local slot = id%(MARKS+12)
	local m = s.marks[slot]
	if m and m.id==id then return m end
	local rng = Random.new(s.pencilSeed+id*7919)
	m = {
		id=id, time=id+rng:NextNumber(0.37,0.63),
		name=symbols[rng:NextInteger(1,#symbols)], tilt=rng:NextNumber(-1,1),
		size=rng:NextNumber(1.19,1.96), strand=id%2+1,
	}
	s.marks[slot] = m
	return m
end

-- Reflect across the local vertical plane so the two spirals have opposite
-- handedness even when the plane banks. Both keep the same pencil wobble.
local function pencilWave(k,elapsed)
	local angle = 21*k-2.35*elapsed
	local radius = 1.85+0.19*math.sin(2.4*angle)
	return radius*math.cos(angle)+0.045*math.sin(9*angle),
		0.75*radius*math.sin(angle)+0.04*math.cos(7*angle)
end

-- The two spirals are one bending shape, a thin four-sided tube each: 144 loose sticks moved, stretched and faded one by one cost
-- several times as much (docs/research/ENGINE-COSTS-2026-12-20.md). Points are in studs from the plane's tail.
local WIRE_ROWS = 72
local function buildWire(s)
	local service = game:GetService("AssetService")
	local mesh = assert(service:CreateEditableMesh(),"No editable mesh memory")
	s.wire = mesh
	local rows = {{},{}}
	for strand,list in rows do
		local x = if strand==1 then 2 else -2
		for i = 0,WIRE_ROWS do
			breathe()
			local row = {tint=mesh:AddColor(WHITE,0),alpha=0}
			for c,at in {{1,1},{1,-1},{-1,-1},{-1,1}} do
				row[c] = mesh:AddVertex(Vector3.new(x+at[1]*0.06,2*math.sin(i)+at[2]*0.06,i*1.6))
			end
			local last = list[i-1]
			for c = 1,if last then 4 else 0 do
				local n = c%4+1
				mesh:SetFaceColors(mesh:AddTriangle(last[c],last[n],row[n]),{last.tint,last.tint,row.tint})
				mesh:SetFaceColors(mesh:AddTriangle(last[c],row[n],row[c]),{last.tint,row.tint,row.tint})
			end
			list[i] = row
		end
	end
	mesh = Compact(mesh) -- built: from here its points only move
	s.wire = mesh
	local part = service:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
	if s.dead then part:Destroy(); mesh:Destroy(); s.wire = nil; return end
	part.Name,part.Color,part.Material = "PencilSpirals",graphite,Enum.Material.SmoothPlastic
	part.Anchored,part.CanCollide,part.CanTouch,part.CanQuery,part.CastShadow = true,false,false,false,false
	part.Transparency,part.Parent = 0.02,s.anchor -- (not 0: its points fade one by one; one-sided, or each fade counts twice)
	s.wire,s.wireRows,s.wirePart = Thrift.sheet(mesh),rows,part
end
local function startWire(s)
	local ok,err = pcall(buildWire,s)
	if ok or s.dead then return end
	warn("Doodle Line using loose strokes: "..tostring(err))
	if s.wire then s.wire:Destroy(); s.wire = nil end
	local lines,mirror = {},{}
	for i = 1,WIRE_ROWS do
		lines[i] = cinderPart(s,"PencilLine",Enum.Material.SmoothPlastic,graphite)
		mirror[i] = cinderPart(s,"PencilMirror",Enum.Material.SmoothPlastic,graphite)
	end
	s.lines,s.mirror = lines,mirror
end
-- One ring of a spiral: its corners stand off the line outward and round it, further round where the line runs aslant (`lean`: how much
-- of its length goes round), so it is as thick there as anywhere.
local function wireRing(s,row,at,x,y,cx,cy,width,opacity,lean)
	local r = math.max(math.sqrt(x*x+y*y),0.001)
	local half = width*0.5/r
	local u,v = x*half,y*half
	half /= math.sqrt(1-math.min(lean*lean,0.75))
	local a,b = -y*half,x*half
	local wire = s.wire
	wire:SetPosition(row[1],at*Vector3.new(cx+u+a,cy+v+b,0))
	wire:SetPosition(row[2],at*Vector3.new(cx+u-a,cy+v-b,0))
	wire:SetPosition(row[3],at*Vector3.new(cx-u-a,cy-v-b,0))
	wire:SetPosition(row[4],at*Vector3.new(cx-u+a,cy-v+b,0))
	if math.abs(opacity-row.alpha)>0.02 or opacity~=row.alpha and (opacity<=0 or opacity>=1) then
		row.alpha = opacity
		wire:SetColorAlpha(row.tint,opacity)
	end
end

-- The classroom pencil mesh points along local +Y. Place its graphite
-- tip exactly at the last visible stroke, then lift it to the next sketch.
local function writeMark(s,pen,pose,path,size,progress,opacity,basis,side)
	local template = s.shapes.drawing_pencil
	if not template then return end
	if not pen.part then
		pen.part = template.part:Clone()
		pen.part.Name = "DrawingPencil"
		pen.part.Color = WHITE
		pen.part.Size = template.unit*Vector3.new(1.32,1,1.32)*s.pencilScale*2.65
		pen.part.Parent = s.anchor
	end
	-- Ease into contact and lift off gently. Follow distance along the rim
	-- so short edges and long edges take proportionate time.
	local u = math.min(1,progress/DRAW_SHARE)
	local ink = u-0.11*math.sin(2*math.pi*u)
	local tip = pose.Position
	if path then
		tip = pose*(path[1]*size)
		if not path.length then
			path.length = 0
			for j=2,#path do path.length += (path[j]-path[j-1]).Magnitude end
		end
		local remaining = ink*path.length
		for j=2,#path do
			local length = (path[j]-path[j-1]).Magnitude
			if length<0.00001 then continue end
			local fraction = math.clamp(remaining/length,0,1)
			remaining -= length
			if fraction<=0 then break end
			local finish = pose*(path[j-1]:Lerp(path[j],fraction)*size)
			local delta = finish-tip
			if ink<1 and delta.Magnitude>0.001 then
				local i = pen.used+1
				local stroke = pen.ink[i]
				if not stroke then
					stroke = cinderPart(s,"FreshGraphite",Enum.Material.SmoothPlastic,graphite)
					pen.ink[i] = stroke
				end
				pen.used = i
				local w = size*0.049
				Thrift.pose(stroke,CFrame.lookAlong((finish+tip)*0.5,delta),Vector3.new(w,w,delta.Magnitude+w*0.4),1-opacity)
			end
			tip = finish
		end
	end
	local lift = math.clamp((progress-DRAW_SHARE)/(1-DRAW_SHARE),0,1)
	if pen.nextTip then
		tip = tip:Lerp(pen.nextTip,smooth(lift))+basis.ZVector*(math.sin(math.pi*lift)^2*0.15*s.pencilScale)
	end
	local axis = basis:VectorToWorldSpace(Vector3.new(side*0.82,0.48,0.58)).Unit
	local y = -axis
	local x = y:Cross(basis.ZVector).Unit
	Thrift.pose(pen.part,CFrame.fromMatrix(tip+axis*pen.part.Size.Y/2,x,y),nil,1-opacity)
	pen.active = true
end

local function pencil(s,now,frame,eye)
	local elapsed = now-s.start
	local scale = s.pencilScale
	local phase = elapsed*MARKS/DOODLE_TRAVEL_SECONDS
	-- Roll both strokes and their riders together about the local flight axis.
	local spin = CFrame.Angles(0,0,elapsed*2*math.pi/DOODLE_TURN_SECONDS)
	local duration = if s.previewSpeed then 1 else math.min(1,elapsed/DURATION)
	local function fade(p,k)
		local alpha = 1-smooth((k-0.57)/0.43)
		if not s.previewSpeed then alpha *= smooth(((eye-p).Magnitude-4)/10) end
		return alpha
	end
	for _,points in s.strokePoints do points[0] = frame.Position end
	local rows = s.wireRows
	local home = rows and frame:Inverse()
	if rows then
		s.wirePart.CFrame = frame
		for _,list in rows do wireRing(s,list[0],CFrame.identity,1,0,0,0,scale*0.119,fade(frame.Position,0),0) end
	end
	for i = 1,WIRE_ROWS do
		local k = duration*i/WIRE_ROWS
		local f = past(s,now-k*DURATION)*spin
		local x,y = pencilWave(k,elapsed)
		local spread = scale*smooth(k/0.065)
		local width = scale*(0.119+0.019*math.sin(41*k-3*elapsed))
		local at = home and home*f
		for strand,points in s.strokePoints do
			local side = if strand==1 then x else -x
			local previous = points[i-1]
			local p = f*Vector3.new(side*spread,y*spread,0)
			points[i] = p
			if at then
				local round = 21*duration/WIRE_ROWS*spread*math.sqrt(x*x+y*y)
				wireRing(s,rows[strand][i],at,side,y,side*spread,y*spread,width,fade(p,k),round/math.max((p-previous).Magnitude,0.001))
				continue
			end
			if not s.lines then continue end -- (the shape is still being built)
			local line = if strand==1 then s.lines[i] else s.mirror[i]
			local delta = p-previous
			if delta.Magnitude>0.001 then
				Thrift.pose(line,CFrame.lookAlong((p+previous)*0.5,delta),Vector3.new(width,width,delta.Magnitude+width*0.38),1-fade(p,k),nil,0) -- (0: the strokes must keep touching)
			else
				Thrift.hide(line)
			end
		end
	end
	if rows then s.wire:flush() end
	for _,pool in s.drawings do pool.used = 0 end
	for _,pen in s.pens do
		pen.used,pen.active,pen.nextTip = 0,false,nil
	end
	-- Leave space behind the tail for the two tips to be visible in chase.
	local drawingStart = 0.12
	local first = math.floor(-phase)
	for id = first-3,first+MARKS+4 do
		local m = mark(s,id)
		local age = m.time+phase
		-- Draw at a fixed spot on the moving strand. Only release the mark
		-- once the lead lifts, so the pencil never races back up the trail.
		local interval = m.time-mark(s,id-2).time
		local progress = age/interval
		local released = math.max(0,age-interval*DRAW_SHARE)
		local travel = released*released/(released+0.55)
		local k = drawingStart+(1-drawingStart)*travel/MARKS
		if k>=duration or age< -3 then continue end
		local name = m.name
		local shape = pencilShape(s,name)
		if not shape then continue end
		local pool = s.drawings[name]
		pool.used += 1
		local part = pool[pool.used]
		if not part then
			part = shape.part:Clone()
			part.Name,part.Color,part.Material = "Pencil-"..name,graphite,Enum.Material.SmoothPlastic
			part.Anchored,part.CanCollide,part.CanTouch,part.CanQuery,part.CastShadow = true,false,false,false,false
			part.Parent = s.anchor
			pool[pool.used] = part
		end
		local f = past(s,now-k*DURATION)
		-- Sample the rendered segment itself, including through tight turns.
		-- Rest the bottom of the sketch on it to keep hollow centres readable.
		local points = s.strokePoints[m.strand]
		local sample = k/duration*WIRE_ROWS
		local i = math.min(math.floor(sample),WIRE_ROWS-1)
		local contact = points[i]:Lerp(points[i+1],sample-i)
		local size = m.size*scale*(0.74+0.26*smooth(released/1.8))
		if name=="curl" then size *= 0.61 end
		local roll = 0.55*m.tilt+0.22*math.sin(21*k-2.35*elapsed)
		local upright = f.Rotation*spin*CFrame.Angles(0,0,roll)
		local at = contact+upright.UpVector*size*0.36
		local pose = CFrame.new(at)*upright*CFrame.Angles(-1.0+0.17*m.tilt,0,0.47*math.sin(m.time+4*k))
		local opacity = fade(at,k)*smooth(k/0.022)
		if not s.previewSpeed then opacity *= smooth((elapsed-k*DURATION)/0.07) end
		local pen = s.pens[m.strand]
		if age<0 then
			pen.nextTip = if shape.path then pose*(shape.path[1]*size) else at
			Thrift.hide(part)
		else
			if progress<1 then
				writeMark(s,pen,pose,shape.path,size,progress,opacity,f.Rotation*spin,if m.strand==1 then 1 else -1)
				if pen.active and shape.path and progress<DRAW_SHARE then opacity=0
				elseif not shape.path then opacity*=smooth(progress/DRAW_SHARE) end
			end
			Thrift.pose(part,pose,shape.unit*size,1-opacity)
		end
	end
	for _,pen in s.pens do
		if pen.part and not pen.active then Thrift.hide(pen.part) end
		for i=pen.used+1,#pen.ink do Thrift.hide(pen.ink[i]) end
	end
	for _,pool in s.drawings do
		for i=pool.used+1,#pool do Thrift.hide(pool[i]) end
	end
end

local function meteorPoint(s, now, k, angle, reach)
	local f = past(s, now-k*DURATION)
	local arc = (1-(1-k)^9)*(1-k)*1.36*reach*smooth(k/0.09)
	return f * (Vector3.new(math.cos(angle)*arc, math.sin(angle)*arc-1.7*k*k, 0)*s.lavaScale)
end

local function meteors(s, now, eye)
	local elapsed = now-s.start
	local count = 16
	for i = 1, count do
		local q = s.rocks[i]
		if not q then
			q = {
				crust = cinderPart(s, "Basalt", Enum.Material.Slate, coal, "WedgePart"),
				cap = cinderPart(s, "Crust", Enum.Material.Slate, Color3.fromRGB(76,39,26), "CornerWedgePart"),
				core = cinderPart(s, "Molten", Enum.Material.Neon, ember),
				flame = makeBeam(s, "Fire", ColorSequence.new(ember,Color3.fromRGB(255,119,16)), NumberSequence.new(1)),
			}
			q.core.Shape = Enum.PartType.Ball
			s.rocks[i] = q
		end
		local cycle = elapsed/2.65 + (i-1)/count + 0.016*math.sin(i*7)
		local k = cycle%1
		local seed = i*2.4 + math.floor(cycle)*1.71
		local reach = 4.55 + 0.95*math.sin(seed*3)
		local p = meteorPoint(s,now,k,seed,reach)
		local opacity = smooth(k/0.05)*(1-smooth((k-0.55)/0.36))
		if not s.previewSpeed then opacity *= smooth((elapsed-k*2.65)/0.08) end
		if eye then opacity *= smooth(((p-eye).Magnitude-5)/10) end
		if opacity < 0.005 then
			q.crust.Transparency, q.cap.Transparency, q.core.Transparency = 1, 1, 1
			hideStroke(q.flame)
			continue
		end
		local tail = meteorPoint(s,now,math.max(0,k-0.046),seed,reach)
		local size = (0.54+0.15*math.sin(seed*5))*(1-0.43*k)*s.lavaScale
		local pose = CFrame.new(p)*CFrame.Angles(seed+4*k,6*k,seed)
		-- Two broken pieces of crust leave the molten centre visible as the rock rolls.
		q.crust.Size = Vector3.new(0.82,0.61,0.99)*size
		q.cap.Size = Vector3.new(0.96,0.67,0.88)*size
		q.core.Size = Vector3.one*0.79*size
		q.crust.CFrame = pose*CFrame.new(0,-0.16*size,0)
		q.cap.CFrame = pose*CFrame.new(0,0.22*size,0)*CFrame.Angles(math.pi,0.47,0.12)
		q.core.CFrame = pose
		q.crust.Transparency, q.cap.Transparency, q.core.Transparency = 1-opacity, 1-opacity, 1-opacity
		stroke(q.flame,tail,p,0.01,size*0.70,1.35,1-opacity)
		if q.flame.beam then
			q.flame.beam.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(0.44,1-0.68*opacity), NumberSequenceKeypoint.new(1,1-opacity)})
		end
	end
end


local function buildSurface(s, first, last, foam)
	local service = game:GetService("AssetService")
	local mesh = assert(service:CreateEditableMesh(), "No editable mesh memory")
	if foam then
		s.foamMesh = mesh
		local ok, mask = pcall(foamMask, service)
		if ok then s.mask = mask end
	else
		s.mesh = mesh
		if s.palette or s.route or s.lavaScale then
			local ok, mask = pcall(if s.lavaScale then ashMask else paintMask, service)
			if ok then s.mask = mask end
		end
	end
	-- Each continuous surface has its own colour and opacity across the wake.
	for layer = first, last do
		local rows = {}
		s.slices[layer] = rows
		for i = 0, STATIONS do
			breathe()
			local row = { tint = {}, uv = {} }
			rows[i] = row
			for j, weight in profile do
				local tint = honey:Lerp(sun, weight)
				if s.palette then
					tint = s.palette[math.ceil(layer / 2)]
				elseif s.lavaScale then
					tint = ember:Lerp(gold,weight*(1-smooth(i/STATIONS/0.24)))
				elseif s.kind == "map" then
					tint = Color3.fromRGB(222,151,72):Lerp(Color3.fromRGB(255,224,158),weight)
				elseif s.kind == "blossom" then
					tint = rose:Lerp(blush, weight):Lerp(WHITE, smooth(i / STATIONS / 0.78))
				end
				row.tint[j] = mesh:AddColor(tint, 0)
				row[j] = mesh:AddVertex(Vector3.new(j - 5, layer, i))
				if s.mask then
					local uv = if s.route then Vector2.new((j-1)/8, i/STATIONS*2 + layer*0.26) else Vector2.new(0.05, 0.5)
					row.uv[j] = mesh:AddUV(uv)
				end
				local prev = rows[i - 1]
				if prev and j > 1 then
					local f = mesh:AddTriangle(prev[j-1], prev[j], row[j])
					mesh:SetFaceColors(f, {prev.tint[j-1], prev.tint[j], row.tint[j]})
					if s.mask then mesh:SetFaceUVs(f, {prev.uv[j-1], prev.uv[j], row.uv[j]}) end
					f = mesh:AddTriangle(prev[j-1], row[j], row[j-1])
					mesh:SetFaceColors(f, {prev.tint[j-1], row.tint[j], row.tint[j-1]})
					if s.mask then mesh:SetFaceUVs(f, {prev.uv[j-1], row.uv[j], row.uv[j-1]}) end
				end
			end
		end
	end
	if s.lavaScale then addBillows(s) end
	mesh = Compact(mesh) -- built: from here its points only move
	if s.dead then mesh:Destroy(); return end
	if foam then s.foamMesh = Thrift.sheet(mesh) else s.mesh = Thrift.sheet(mesh) end
	local part = service:CreateMeshPartAsync(Content.fromObject(mesh), {CollisionFidelity = Enum.CollisionFidelity.Box})
	if s.dead then part:Destroy(); return end
	part.Name = if s.kind == "map" then "Parchment" elseif s.kind == "sea" then "SeaWake" elseif s.kind == "blossom" then "PetalHaze" else "PollenPlume"
	part.Color = WHITE
	part.Material = if s.kind == "sea" then Enum.Material.SmoothPlastic else Enum.Material.Neon
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
	part.Transparency, part.DoubleSided = 0.12, true
	if foam then
		part.Name = "FoamCrests"
		if s.mask then part.TextureContent = Content.fromObject(s.mask) end
		part.Material = Enum.Material.Neon
		part.Color = Color3.fromRGB(180, 189, 193)
		s.foam = part
	else
		if s.palette then
			part.Name, part.Material, part.Transparency = "PaintMist", Enum.Material.SmoothPlastic, 0.03
			if s.mask then part.TextureContent = Content.fromObject(s.mask) end
		end
		if s.lavaScale then part.Name, part.Transparency = "VolcanicAsh", 0.08 end
		if s.route or s.lavaScale then
			-- Ash has baked diffuse shading. Suppress glossy reflections on the clouds.
			part.Material = if s.lavaScale then Enum.Material.Neon else Enum.Material.SmoothPlastic
			if s.mask then part.TextureContent = Content.fromObject(s.mask) end
		end
		s.volume = part
	end
	part.Parent = s.anchor
end

local function buildVolume(s)
	s.slices = {}
	if s.kind == "sea" then
		buildSurface(s, 4, 6, true)
		if not s.dead then buildSurface(s, 1, 3, false) end
	else
		buildSurface(s, 1, if s.route or s.lavaScale then 3 elseif s.palette then #s.palette * 2 else PLANES, false)
	end
end

-- Sample the same curved path for the surface and its slower pieces.
-- Deepen the existing leaf's central fold and widen its two faces slightly.
local leafScale = Vector3.new(1,2.55,1.16)
function Effects.leafUnit(unit)
	return unit*leafScale
end

-- One travelling gust carries neighbouring leaves and twigs together.
-- Its leading edge lifts them, then they roll sideways and settle.
local function gust(s,now,k)
	local phase = 2.65*(now-s.start)-6.4*k+s.phase
	local pulse = (0.5+0.5*math.cos(phase))^2
	local reach = smooth(k/0.22)*(0.55+0.68*k)
	local across = 2.25*math.sin(phase)+0.72*math.sin(phase*0.47)
	local lift = 2.15*pulse-0.65*k
	return Vector3.new(across,lift,0)*reach,pulse
end

function Effects.wakePoint(s, now, age)
	local f, growth = past(s, now - age)
	if s.kind == "sea" then
		local k = age / DURATION
		local lift = 0.16 * math.sin(22 * k - 4 * now) - 1.25 * k * k
		return f.Position + f.UpVector * lift, f, growth
	end
	if s.kind == "map" then
		local k = age / DURATION
		local scale = s.mapScale
		local sway = 3.1 * smooth(k/0.24) * math.sin(14*k - now*1.1)
		return f.Position + (f.RightVector*sway - f.UpVector*1.1*k)*scale, f, growth
	end
	if s.palette or s.lavaScale or s.kind == "path" then return f.Position, f, growth end -- (path: nothing drawn, only the flight path for riding pieces)
	if s.kind == "leaves" then
		local offset,pulse = gust(s,now,age/DURATION)
		return f*offset,f,growth,pulse
	end
	if s.kind == "blossom" then
		local k = age / DURATION
		local sway = 1.15 * k * math.sin(2.1 * now - 6 * k)
		return f.Position + f.RightVector * sway - f.UpVector * (0.8 * k * k), f, growth
	end
	return f.Position + Effects.wind(f, now - age) * age, f, growth
end

-- Three folded surfaces carry the water. Three narrower, broken crests
-- run along it. Their height and whiteness change together as the waves pass.
local function waterSection(s, i, frame, k, now, radius, fade)
	local phase = 27 * k - now * 4.5
	for layer, rows in s.slices do
		local row = rows[i]
		local foam = layer > 3
		local mesh = if foam then s.foamMesh else s.mesh
		local lane = (layer - 5) * 0.68
		local crest = lane * (0.78 + 0.26 * math.sin(phase * 0.7)) + 0.29 * math.sin(phase + layer * 2) + 0.13 * math.sin(phase * 1.7)
		for j = 1, #profile do
			local u = (j - 5) / 4
			local x = if foam then crest + u * 0.56 else u
			local roll = math.sin(phase + x * 4) + 0.45 * math.sin(1.9 * phase - x * 7)
			local y = 0.17 * x * x + 0.22 * roll
			local edge = 1 - u ^ 4
			local tint, opacity
			if foam then
				local buildup = smooth(0.56 + 0.32 * roll + 0.36 * math.sin(phase + layer * 3))
				local froth = edge * buildup
				y += 0.055 * edge + 0.19 * froth
				tint = aqua:Lerp(WHITE, 0.66 + 0.34 * froth)
				opacity = edge * (0.31 + 0.69 * buildup)
				if s.mask then
					-- Advect the pattern through each raised crest, stretching it
					-- as the wake spreads. Wrap the whole strip together.
					local v = k * (9 - 2 * k) - (now * 1.3 % 1) + layer * 0.31
					mesh:SetUV(row.uv[j], Vector2.new(0.5 + u * 0.49, v + 0.08 * roll))
				end
			else
				y -= (layer - 1) * 0.32 * edge
				local cap = smooth((roll - 0.48 + 0.26 * math.sin(phase * 3 + j)) * 1.4)
				local blue = smooth(math.abs(x) * 1.16 + k * 0.65)
				local water = sea:Lerp(ocean, blue):Lerp(aqua, (3 - layer) * 0.13)
				tint = water:Lerp(WHITE, cap)
				opacity = edge * (0.43 + 0.43 * cap)
			end
			mesh:SetColor(row.tint[j], tint)
			mesh:SetColorAlpha(row.tint[j], (if foam then fade ^ 0.65 else fade) * opacity)
			mesh:SetPosition(row[j], frame * Vector3.new(radius * x, radius * y, 0))
		end
	end
end

-- Walk the spiral around the parchment. Count distance around
-- bends so marks keep their spacing even when flight speed changes.
local function ink(s, now, eye)
	local path = s.route
	local scale = s.mapScale
	local pitch = 1.65 * scale
	local phase = (now - s.start) * 3.7
	local d = (phase % 1) * pitch
	local index = -math.floor(phase)
	local used = {dash = 0, cross = 0}
	for i = 1, STATIONS do
		local a, b = path[i-1], path[i]
		local delta = b.point - a.point
		local length = delta.Magnitude
		if length < 0.001 then continue end
		while d < length do
			local t = d / length
			local p = a.point + delta * t
			local up = a.up:Lerp(b.up, t)
			local cross = index % 6 == 0
			local key = if cross then "cross" else "dash"
			local pool = s.ink[key]
			used[key] += 1
			local part = pool[used[key]]
			local shape = s.shapes.x_mark
			if not part and (not cross or shape) then
				part = if cross then shape.part:Clone() else Instance.new("Part")
				part.Name = "Map-" .. key
				part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
				part.Material = Enum.Material.SmoothPlastic
				part.Color = if cross then Color3.fromRGB(241,46,23) else Color3.fromRGB(104,57,23)
				part.Parent = s.anchor
				pool[used[key]] = part
			end
			if part then
				local k = a.k + (b.k-a.k)*t
				local opacity = smooth(k*36) * (1-smooth((k-0.46)/0.54))
				if eye then opacity *= smooth(((p-eye).Magnitude-3)/6) end
				Thrift.pose(part, CFrame.lookAlong(p, -delta, up), (if cross then shape.unit*1.55 else Vector3.new(0.32,0.06,0.96))*scale, 1-opacity)
			end
			index += 1
			d += pitch
		end
		d -= length
	end
	for key, pool in s.ink do
		for i = used[key]+1, #pool do Thrift.hide(pool[i]) end
	end
end


local function volume(s, now, frame)
	if not s.volume and not s.lines then return end
	local duration = if s.previewSpeed then DURATION else math.min(DURATION, now - s.start)
	local eye = not s.previewSpeed and workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position
	if s.volume then
		s.volume.CFrame = frame
		if s.lavaScale then billows(s,now,frame,eye or s.previewEye) end
	end
	if s.foam then s.foam.CFrame = frame end
	local last, width, opacity, previousRight
	for i = 0, STATIONS do
		local age = duration * i / STATIONS
		local k = age / DURATION
		local centre, f, growth = Effects.wakePoint(s, now, age)
		local radius = growth * (0.32 + 1.17 * smooth(k * 5) + 1.52 * k)
		if s.kind == "sea" then radius = growth * (0.62 + 0.93 * smooth(k * 6) + 0.56 * k) end
		if s.kind == "blossom" then radius = growth * (0.45 + 1.47 * smooth(k * 5) + 1.65 * k) end
		if s.route then
			local scale = s.mapScale
			radius = (1.3 + 2.1*smooth(k*5) + k)*scale
			-- One continuous strip winds around the dust. Ease out from the
			-- nozzle and use its radial normal for both the dashes and the X.
			local angle = 2*math.pi*(1.35*k + (now-s.start)/10)
			local up = f.UpVector*math.cos(angle) + f.RightVector*math.sin(angle)
			local orbit = (0.17 + 1.05*smooth(k/0.18))*scale
			local row = s.route[i] or {}
			row.point, row.up, row.k = centre + up*orbit, up, k
			s.route[i] = row
		end
		if s.palette then radius = Effects.paintWidth(age)*growth end
		local fade = ((1 - k) ^ 1.35) * (1 - smooth((i / STATIONS - 0.88) / 0.12))
		-- Dissolve before the chase camera flies inside the wake.
		if eye then
			local near = smooth(((centre - eye).Magnitude - 4) / 12)
			-- Preserve the first few studs when inspecting the exhaust up close.
			if s.kind == "blossom" or s.palette then near = math.max(near, 1 - smooth(k / 0.14)) end
			fade *= near
		end
		if s.volume then
			local localFrame = frame:ToObjectSpace(CFrame.new(centre) * f.Rotation)
			if s.lavaScale then
				lavaSection(s,i,localFrame,k,now,fade)
				continue
			end
			if s.palette then
				paintSection(s, i, localFrame, k, now, radius, fade)
				continue
			end
			if s.kind == "sea" then
				waterSection(s, i, localFrame, k, now, radius, fade)
				continue
			end
			local twist = now * 1.8 - k * 5
			local offset = Vector3.new(math.cos(twist), math.sin(twist), 0) * (0.18 * radius)
			if s.route then offset = Vector3.new(0,-0.13*radius,0) end
			local view = eye and f:VectorToObjectSpace(eye - centre)
			for layer, rows in s.slices do
				local row = rows[i]
				local a = layer * math.pi / PLANES
				local x, y = math.cos(a), math.sin(a)
				local direction = Vector3.new(x, y, 0) * radius * (1.11 + 0.13 * math.cos(2 * (a - twist)))
				-- Suppress slices seen edge-on, especially looking down the wake.
				local facing = if view then math.abs(view.Y * x - view.X * y) / math.max(0.01, view.Magnitude) else 0.65
				local opacity = fade * 0.22 * smooth(facing / 0.48)
				if s.kind == "blossom" then
					opacity = fade * 0.15 * smooth(facing / 0.38)
				end
				if s.route then
					direction = Vector3.new(1, (layer-2)*0.19, 0)*radius
					opacity = fade*(if s.mask then 0.68 else 0.39)
				end
				for j, weight in profile do
					s.mesh:SetColorAlpha(row.tint[j], opacity * weight)
					s.mesh:SetPosition(row[j], localFrame * (offset + direction * ((j - 5) / 4)))
				end
			end
		elseif last and s.palette then
			for band, q in s.lines[i] do
				local lane = 2 * (band-1) / (#s.palette-1) - 1
				stroke(q, last + previousRight*width*lane, centre + f.RightVector*radius*lane, width*0.5, radius*0.5, 0.5, 1-fade)
				if q.beam then q.beam.Transparency = NumberSequence.new(1-opacity, 1-fade) end
			end
		elseif last then
			-- Devices without editable mesh access still get a connected wake.
			local q = s.lines[i]
			stroke(q, last, centre, width, radius, 0.6, 1 - fade * 0.45)
			if q.beam then q.beam.Transparency = NumberSequence.new(1 - opacity * 0.45, 1 - fade * 0.45) end
		end
		last, width, opacity, previousRight = centre, radius, fade, f.RightVector
	end
	if s.route then ink(s, now, eye) end
end

local function startVolume(s)
	local ok, err = pcall(buildVolume, s)
	if ok or s.dead then return end
	warn("Trail mesh unavailable, using connected strokes: " .. tostring(err))
	if s.mesh then s.mesh:Destroy(); s.mesh = nil end
	if s.foam then s.foam:Destroy(); s.foam = nil end
	if s.foamMesh then s.foamMesh:Destroy(); s.foamMesh = nil end
	s.slices, s.lines = nil, {}
	for i = 1, STATIONS do
		if s.palette then
			s.lines[i] = {}
			for band, tint in s.palette do
				s.lines[i][band] = makeBeam(s, "Paint", ColorSequence.new(tint), NumberSequence.new(1))
			end
			continue
		end
		local colors = if s.lavaScale then ColorSequence.new(lavaTint((i-1)/STATIONS,1),lavaTint(i/STATIONS,1)) elseif s.route then ColorSequence.new(Color3.fromRGB(255,211,142)) elseif s.kind == "sea" then ColorSequence.new(sea, ocean) elseif s.kind == "blossom" then ColorSequence.new(blush:Lerp(WHITE, smooth((i-1)/STATIONS/0.78)), blush:Lerp(WHITE, smooth(i/STATIONS/0.78))) else ColorSequence.new(sun, honey)
		s.lines[i] = makeBeam(s, s.kind, colors, NumberSequence.new(1))
	end
end

-- Assemble a few forked twigs from the same bars and folded leaves already
-- loaded for trails. Keep the stems and attached leaves together as they roll.
local function makeSprig(s,index)
	local pieces = {}
	local function attach(template,name,tint,size,pose)
		local part = template.part:Clone()
		part.Name,part.Color,part.Size = name,tint,size
		part.Material,part.Transparency = Enum.Material.SmoothPlastic,1
		part.Parent = s.anchor
		table.insert(pieces,{part=part,pose=pose,size=size})
	end
	local bark = Color3.fromRGB(121,79,42)
	local function stick(a,b,width)
		local d = b-a
		attach(s.shapes.bar,"Twig",bark,Vector3.new(d.Magnitude+width*0.4,width,width),
			CFrame.lookAlong((a+b)/2,d)*CFrame.Angles(0,math.pi/2,0))
	end
	local joint = Vector3.new(0.12,0,0)
	local tip = Vector3.new(0.89,0.13,0)
	local fork = Vector3.new(0.57,-0.36,0.15)
	stick(Vector3.new(-0.94,-0.08,0),joint,0.09)
	stick(joint,tip,0.066)
	stick(joint,fork,0.054)
	if index%2==1 then
		local leaf = s.shapes.leaf
		for j,base in {tip,fork,joint} do
			local direction = if j==1 then 0.35 elseif j==2 then -0.72 else 1.12
			local length = if j==1 then 0.94 else 0.74
			-- The imported stem is at the positive X end.
			local pose = CFrame.new(base)*CFrame.Angles(0,0,direction+math.pi)
				*CFrame.Angles(0.54+j*0.56,0,0)*CFrame.new(-length*0.45,0,0)
			attach(leaf,"SprigLeaf",Color3.fromRGB(82+18*j,147+15*j,41),Effects.leafUnit(leaf.unit)*length,pose)
		end
	end
	return pieces
end

-- Short, tapered streams travel at the speed of the gust crest. Sample
-- the same moving centre as the foliage so the air wraps through turns.
local airTint = ColorSequence.new(Color3.fromRGB(202,244,232),Color3.fromRGB(251,255,238))
local airFade = {}
for i=0,64 do airFade[i] = NumberSequence.new(1-i/64) end

local function airSegment(s,row,index,a,b,w0,w1,opacity)
	local pair = row[index]
	if opacity<0.012 or (b-a).Magnitude<0.002 then
		if pair then
			if pair.line then pair.line.Transparency=1
			else pair.core.Enabled,pair.haze.Enabled=false,false end
		end
		return
	end
	if not pair then
		pair = {}
		row[index] = pair
		if s.previewSpeed then
			-- ViewportFrames cannot show Beams.
			pair.line = cinderPart(s,"Wind",Enum.Material.SmoothPlastic,Color3.fromRGB(229,255,241))
		else
			local q = makeBeam(s,"Wind",airTint,airFade[0])
			pair.a,pair.b,pair.core = q.a,q.b,q.beam
			q.beam.LightEmission,q.beam.Segments = 0.12,1
			pair.haze = q.beam:Clone()
			pair.haze.Name,pair.haze.Parent = "WindMist",s.anchor
		end
	end
	if pair.line then
		local width = math.max(0.01,(w0+w1)/2)
		pair.line.Size = Vector3.new(width,width,(b-a).Magnitude)
		pair.line.CFrame = CFrame.lookAt((a+b)/2,b)
		pair.line.Transparency = 1-opacity
	else
		pair.a.WorldPosition,pair.b.WorldPosition = a,b
		pair.core.Width0,pair.core.Width1 = w0,w1
		pair.haze.Width0,pair.haze.Width1 = w0*5,w1*5
		pair.core.Transparency = airFade[math.round(64*opacity)]
		pair.haze.Transparency = airFade[math.round(10*opacity)]
		pair.core.Enabled,pair.haze.Enabled = true,true
	end
end

-- In flight all nine streams are one bending shape, flat strips turned to the camera: a bright line in the middle of a faint band. As 216
-- Beams, each told seven things a redraw, they were more than half of what this trail cost (2026-12-23).
local AIR_STREAMS,AIR_POINTS = 9,12
local function buildAir(s)
	local service = game:GetService("AssetService")
	local mesh = assert(service:CreateEditableMesh(),"No editable mesh memory")
	s.mesh = mesh
	local tint = Color3.fromRGB(226,250,235) -- (the middle of airTint)
	local rows = {}
	for i = 1,AIR_STREAMS do
		rows[i] = {}
		for j = 0,AIR_POINTS do
			breathe()
			local row = {line=mesh:AddColor(tint,0),band=mesh:AddColor(tint,0)}
			for c = 1,4 do row[c] = mesh:AddVertex(Vector3.new(c-2.5,i-5,j)) end
			local last = rows[i][j-1]
			for c = 1,if last then 3 else 0 do
				local a,b = if c==2 then last.line else last.band,if c==2 then row.line else row.band
				mesh:SetFaceColors(mesh:AddTriangle(last[c],last[c+1],row[c+1]),{a,a,b})
				mesh:SetFaceColors(mesh:AddTriangle(last[c],row[c+1],row[c]),{a,b,b})
			end
			rows[i][j] = row
		end
	end
	mesh = Compact(mesh) -- built: from here its points only move
	s.mesh = mesh
	local part = service:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
	if s.dead then part:Destroy(); mesh:Destroy(); s.mesh = nil; return end
	part.Name,part.Color,part.Material = "WindStreams",WHITE,Enum.Material.SmoothPlastic
	part.Anchored,part.CanCollide,part.CanTouch,part.CanQuery,part.CastShadow = true,false,false,false,false
	part.Transparency,part.DoubleSided,part.Parent = 0.02,true,s.anchor -- (not 0: its points fade one by one)
	s.mesh,s.airRows,s.volume = Thrift.sheet(mesh),rows,part
end
local function startAir(s)
	local ok,err = pcall(buildAir,s)
	if ok or s.dead then return end
	warn("Leaf Flutter's wind using beams: "..tostring(err))
	if s.mesh then s.mesh:Destroy(); s.mesh = nil end
	s.air = {}
end
-- One stream's strip through its points (world, width, opacity).
local function airStrip(s,rows,points,frame,eye)
	local mesh = s.mesh
	for j = 0,AIR_POINTS do
		local row,q = rows[j],points[j]
		local seen = q.opacity>=0.012
		-- (a quarter more than a Beam was given: Beams shine by themselves, this is lit by the room)
		local line,band = if seen then math.min(1.25*q.opacity,1) else 0,if seen then math.round(12.5*q.opacity)/64 else 0
		if line~=row.shown then
			row.shown = line
			mesh:SetColorAlpha(row.line,1-(1-line)*(1-band)) -- (the line was drawn over the band)
			mesh:SetColorAlpha(row.band,band)
		end
		if not seen and not row.was then continue end
		row.was = seen
		local along = points[math.min(j+1,AIR_POINTS)].at-points[math.max(j-1,0)].at
		local side = along:Cross(eye-q.at)
		side = if side.Magnitude>0.0001 then frame:VectorToObjectSpace(side.Unit*q.width/2) else Vector3.zero
		local at = frame:PointToObjectSpace(q.at)
		mesh:SetPosition(row[1],at-side*5)
		mesh:SetPosition(row[2],at-side)
		mesh:SetPosition(row[3],at+side)
		mesh:SetPosition(row[4],at+side*5)
	end
end

local strip = {}
for j = 0,AIR_POINTS do strip[j] = {} end
local function visibleGust(s,now,eye,frame)
	if not s.airRows and not s.air then return end -- being built
	local elapsed = now-s.start
	local scale = if s.previewSpeed then math.min(1,s.previewSpeed*DURATION/36) else 1
	for i=1,AIR_STREAMS do
		local row = s.air and s.air[i]
		if s.air and not row then row={} s.air[i]=row end
		local length = 0.17+0.13*(0.5+0.5*math.sin(i*4))
		local head = ((elapsed*2.65/6.4+i*1.27/9)%1.27)
		local previous,width,alpha
		for j=0,AIR_POINTS do
			local u = j/AIR_POINTS
			local k = head-length*(1-u)
			local t = math.clamp(k,0,1)
			local centre,f,_,pulse = Effects.wakePoint(s,now,t*DURATION)
			local angle = i*2.4+8*t-1.25*elapsed
			-- Some streamers curl back over themselves like little eddies.
			local curl = if i%3==0 then smooth((u-0.18)/0.74)*5.6 else 0
			local radius = (0.83+0.42*math.sin(i*2)+0.55*t)*smooth(t/0.09)
			local offset = Vector3.new(radius*math.cos(angle+curl),radius*math.sin(angle+curl),
				-1.12*math.sin(curl))
			local at = centre+f:VectorToWorldSpace(offset*scale)
			local taper = math.sin(math.pi*u)
			local w = scale*(0.095+0.047*math.cos(i*3)+0.052*pulse)*taper
			local opacity = (0.46+0.27*pulse)*smooth(t/0.05)*(1-smooth((t-0.69)/0.31))
			if not s.previewSpeed then
				opacity *= smooth((elapsed-t*DURATION)/0.1)*smooth(((eye-at).Magnitude-5)/10)
			end
			if not row then strip[j].at,strip[j].width,strip[j].opacity = at,w,opacity continue end
			if j>0 then airSegment(s,row,j,previous,at,width,w,(alpha+opacity)*0.5) end
			previous,width,alpha = at,w,opacity
		end
		if not row then airStrip(s,s.airRows[i],strip,frame,eye) end
	end
end

local function brush(s,now,eye)
	if not (s.shapes.leaf and s.shapes.bar) then return end
	local elapsed = now-s.start
	for i=1,6 do
		local pieces = s.sprigs[i]
		if not pieces then
			pieces = makeSprig(s,i)
			s.sprigs[i] = pieces
		end
		local life = 3.45+0.22*math.sin(i*7)
		local k = (elapsed/life+(i-1)/6+0.036*math.sin(i*11))%1
		local centre,f,growth,pulse = Effects.wakePoint(s,now,k*DURATION)
		local sway = Vector3.new(math.sin(i*4+3*k),0.45*math.cos(i*7+5*k)-1.3*k*k,0)
		local at = centre+f:VectorToWorldSpace(sway*smooth(k/0.18))
		local pose = CFrame.new(at)*f.Rotation*CFrame.Angles(0.4*math.sin(i+5*k),0.7*k,i*4+2.5*k+0.5*pulse)
		local opacity = smooth(k/0.045)*(1-smooth((k-0.72)/0.28))
		if not s.previewSpeed then
			opacity *= smooth((elapsed-life*k)/0.1)*smooth(((eye-at).Magnitude-5)/10)
		end
		local scale = (0.95+0.18*math.sin(i*5))*(growth or 1)*(1-0.24*k)
		-- Resize the whole sprig together only when the change is visible.
		local resize = not pieces.scale or math.abs(scale-pieces.scale)>0.05*pieces.scale
		if resize then pieces.scale = scale end
		for _,piece in ipairs(pieces) do
			if resize then piece.localPose = piece.pose.Rotation+piece.pose.Position*scale end
			Thrift.pose(piece.part,pose*piece.localPose,piece.size*pieces.scale,1-opacity)
		end
	end
end

function Effects.new(kind, folder, shapes, assets, now, previewSpeed, palette, plane)
	local anchor = Instance.new("Part")
	anchor.Name = "Trail-" .. kind
	anchor.Anchored, anchor.CanCollide, anchor.CanTouch, anchor.CanQuery, anchor.CastShadow = true, false, false, false, false
	anchor.Size, anchor.Transparency, anchor.Parent = Vector3.one, 1, folder
	local s = {
		kind = kind, anchor = anchor, shapes = shapes, assets = assets, history = {}, start = now, phase = random:NextNumber(0, 2.36), previewSpeed = previewSpeed,
		jaws = {}, spare = {}, sparks = {}, glints = {}, nextBurst = now + random:NextNumber(0, 0.52), nextLoad = now,
	}
	if palette then
		s.palette = {}
		for i, rgb in palette do s.palette[i] = Color3.fromRGB(rgb[1], rgb[2], rgb[3]) end
	end
	if kind == "rocket_smoke" then
		s.rocket = Rocket.new(anchor,plane or anchor)
		s.rocket.previewSpeed = previewSpeed
		s.rocket.cycleStart = now
		s.previous = now
	end
	if kind == "leaves" then
		s.sprigs = {}
		if previewSpeed then s.air = {} else task.spawn(startAir,s) end
	end
	if kind == "pencil" then
		s.pencilScale = if previewSpeed then math.min(1,previewSpeed*DURATION/38) else 1
		s.drawings = {star={},heart={},curl={}}
		s.marks,s.pencilSeed = {},random:NextInteger(1,100000000)
		s.strokePoints = {{},{}}
		s.pens = {{ink={}},{ink={}}}
		task.spawn(startWire,s)
	end
	if kind == "dye" then
		local pink,purple,teal,orange = table.unpack(s.palette)
		s.inks,s.palette,s.cells = {pink,purple,Color3.fromRGB(36,94,246),teal,Color3.fromRGB(255,219,27),orange},nil,{}
		task.spawn(startDye,s)
	end
	if kind == "map" then
		s.route, s.ink = {}, {dash = {}, cross = {}}
		s.mapScale = if previewSpeed then math.min(1, previewSpeed * DURATION / 39) else 1
	end
	if kind == "lava" or kind == "dragon_embers" then
		if kind == "lava" then s.rocks = {} end
		s.burnt = {}
		s.lavaScale = if previewSpeed then math.min(1, previewSpeed * DURATION / 39) else 1
	end
	if s.lavaScale or s.route or kind == "pollen" or kind == "sea" or kind == "blossom" or s.palette then task.spawn(startVolume, s) end
	return s
end

function Effects.step(s, now, frame, growth, previewEye)
	if s.previewSpeed then s.now, s.frame = now, frame
	else
		remember(s, now, frame, growth)
		if s.emitter then s.emitter.CFrame = frame end -- its particles and cards never wait
		if s.volume then s.volume.CFrame = frame end
		if s.foam then s.foam.CFrame = frame end
		if s.ride then s.ride(frame) end
		local camera = workspace.CurrentCamera
		if camera and not Effects.due(s, now, camera.CFrame, camera.FieldOfView, camera.ViewportSize) then
			if s.sprigs and s.seen then brush(s,now,camera.CFrame.Position) Thrift.flush() end -- (twigs move nearly as fast as the plane: every frame)
			return
		end
	end
	if s.rocket then
		Rocket.atOutlet(s.rocket,now,math.min(0.1,now-s.previous),frame,previewEye)
		s.previous = now
	elseif Mythical.supports(s.kind) then Mythical.step(s,now,frame)
	elseif s.kind == "shark_jet" then jaws(s, now)
	elseif s.kind == "grinding_sparks" then sparks(s, now)
	elseif s.kind == "cloak" then cloak(s, now)
	elseif s.sprigs then
		local camera = workspace.CurrentCamera
		local eye = previewEye or (camera and camera.CFrame.Position) or frame.Position+frame.ZVector*12
		visibleGust(s,now,eye,frame)
		brush(s,now,eye)
	elseif s.drawings then
		local camera = workspace.CurrentCamera
		pencil(s,now,frame,previewEye or (camera and camera.CFrame.Position) or frame.Position+frame.ZVector*12)
	elseif s.cells then
		local camera = workspace.CurrentCamera
		dye(s,now,frame,previewEye or (camera and camera.CFrame.Position) or frame.Position+frame.ZVector*12)
	elseif s.lavaScale then
		s.previewEye = previewEye
		volume(s,now,frame)
		if s.rocks then meteors(s,now,not s.previewSpeed and workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position) end
	elseif s.route or s.kind == "pollen" or s.kind == "sea" or s.kind == "blossom" or s.palette then volume(s, now, frame) end
	if s.volume then -- (built: before that the meshes are still plain ones)
		s.mesh:flush()
		if s.foamMesh then s.foamMesh:flush() end
	end
	Thrift.flush(s.previewSpeed)
end

-- A trail that is off for a while (its plane at the desk, folded, or far away in light mode) waits out of the world and starts its path
-- afresh: building one from nothing is a long frame (the volcano's 27 ms on Alan's PC, 2026-12-23). False: too new to keep, still being built.
function Effects.rest(s, now)
	if s.anchor.Parent and now - s.start < 8 then return false end -- (a crowd's builds wait for each other: Breathe)
	s.anchor.Parent = nil
	return true
end
function Effects.wake(s, folder)
	if s.anchor.Parent then return end
	table.clear(s.history)
	s.anchor.Parent = folder
end

function Effects.destroy(s)
	s.dead = true -- (what is still being built throws itself away; one only parked, Effects.rest, is finished and comes back)
	if s.closeSpirit then s.closeSpirit() end
	if s.rocket then Rocket.destroy(s.rocket) end
	s.anchor:Destroy()
	clearDyeMeshes(s)
	if s.mesh then s.mesh:Destroy() end
	if s.foamMesh then s.foamMesh:Destroy() end
	if s.wire then s.wire:Destroy() end
end

return Effects
