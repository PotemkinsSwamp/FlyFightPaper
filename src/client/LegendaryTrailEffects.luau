-- Continuous Legendary effects use the recent flight path of the plane wearing them.
-- Work stays on this client. All pieces for one plane disappear together when it lands or changes trails.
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
	if #h > 2 and h[2].time < now - 0.85 then table.remove(h, 1) end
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
local honey = Color3.fromRGB(235, 132, 25)
local sun = Color3.fromRGB(255, 209, 88)
local function buildPollen(s)
	local service = game:GetService("AssetService")
	local mesh = assert(service:CreateEditableMesh(), "No editable mesh memory")
	s.mesh, s.slices = mesh, {}
	-- Intersecting longitudinal slices fill the wake in 3D. Interpolate opacity
	-- across every slice down to zero on both sides, so no shell has a hard edge.
	for layer = 1, PLANES do
		local rows = {}
		s.slices[layer] = rows
		for i = 0, STATIONS do
			local row = { tint = {} }
			rows[i] = row
			for j, weight in profile do
				row.tint[j] = mesh:AddColor(honey:Lerp(sun, weight), 0)
				row[j] = mesh:AddVertex(Vector3.new(j - 5, layer, i))
				local prev = rows[i - 1]
				if prev and j > 1 then
					local f = mesh:AddTriangle(prev[j-1], prev[j], row[j])
					mesh:SetFaceColors(f, {prev.tint[j-1], prev.tint[j], row.tint[j]})
					f = mesh:AddTriangle(prev[j-1], row[j], row[j-1])
					mesh:SetFaceColors(f, {prev.tint[j-1], row.tint[j], row.tint[j-1]})
				end
			end
		end
	end
	local part = service:CreateMeshPartAsync(Content.fromObject(mesh), {CollisionFidelity = Enum.CollisionFidelity.Box})
	if not s.anchor.Parent then part:Destroy(); return end
	part.Name, part.Color, part.Material = "PollenPlume", WHITE, Enum.Material.Neon
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = true, false, false, false, false
	part.Transparency, part.DoubleSided = 0.12, true
	part.Parent, s.volume = s.anchor, part
end

-- Use the same point on the curved wake for the volume and the slower flowers.
function Effects.pollenPoint(s, now, age)
	local f, growth = past(s, now - age)
	return f.Position + Effects.wind(f, now - age) * age, f, growth
end

local function pollen(s, now, frame)
	if not s.volume and not s.lines then return end
	local duration = if s.previewSpeed then DURATION else math.min(DURATION, now - s.start)
	local eye = not s.previewSpeed and workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position
	if eye and (frame.Position - eye).Magnitude > 180 then
		if now < (s.nextBend or 0) then return end
		s.nextBend = now + 1 / 20
	end
	if s.volume then s.volume.CFrame = frame end
	local last, width, opacity
	for i = 0, STATIONS do
		local age = duration * i / STATIONS
		local k = age / DURATION
		local centre, f, growth = Effects.pollenPoint(s, now, age)
		local radius = growth * (0.32 + 1.17 * smooth(k * 5) + 1.52 * k)
		local fade = ((1 - k) ^ 1.35) * (1 - smooth((i / STATIONS - 0.88) / 0.12))
		-- Dissolve before the chase camera flies inside the wake.
		if eye then fade *= smooth(((centre - eye).Magnitude - 4) / 12) end
		if s.volume then
			local localFrame = frame:ToObjectSpace(CFrame.new(centre) * f.Rotation)
			local twist = now * 1.8 - k * 5
			local offset = Vector3.new(math.cos(twist), math.sin(twist), 0) * (0.18 * radius)
			local view = eye and f:VectorToObjectSpace(eye - centre)
			for layer, rows in s.slices do
				local row = rows[i]
				local a = layer * math.pi / PLANES
				local x, y = math.cos(a), math.sin(a)
				local direction = Vector3.new(x, y, 0) * radius * (1.11 + 0.13 * math.cos(2 * (a - twist)))
				-- Suppress slices seen edge-on, especially looking down the wake.
				local facing = if view then math.abs(view.Y * x - view.X * y) / math.max(0.01, view.Magnitude) else 0.65
				local opacity = fade * 0.22 * smooth(facing / 0.48)
				for j, weight in profile do
					s.mesh:SetColorAlpha(row.tint[j], opacity * weight)
					s.mesh:SetPosition(row[j], localFrame * (offset + direction * ((j - 5) / 4)))
				end
			end
		elseif last then
			-- Devices without editable mesh access still get a connected wake.
			local q = s.lines[i]
			stroke(q, last, centre, width, radius, 0.6, 1 - fade * 0.45)
			if q.beam then q.beam.Transparency = NumberSequence.new(1 - opacity * 0.45, 1 - fade * 0.45) end
		end
		last, width, opacity = centre, radius, fade
	end
end

local function startPollen(s)
	local ok, err = pcall(buildPollen, s)
	if ok or not s.anchor.Parent then return end
	warn("Pollen mesh unavailable, using connected strokes: " .. tostring(err))
	if s.mesh then s.mesh:Destroy(); s.mesh = nil end
	s.slices, s.lines = nil, {}
	for i = 1, STATIONS do
		s.lines[i] = makeBeam(s, "Pollen", ColorSequence.new(sun, honey), NumberSequence.new(1))
	end
end

function Effects.new(kind, folder, shapes, assets, now, previewSpeed)
	local anchor = Instance.new("Part")
	anchor.Name = "Trail-" .. kind
	anchor.Anchored, anchor.CanCollide, anchor.CanTouch, anchor.CanQuery, anchor.CastShadow = true, false, false, false, false
	anchor.Size, anchor.Transparency, anchor.Parent = Vector3.one, 1, folder
	local s = {
		kind = kind, anchor = anchor, shapes = shapes, assets = assets, history = {}, start = now, phase = random:NextNumber(0, 2.36), previewSpeed = previewSpeed,
		jaws = {}, spare = {}, sparks = {}, glints = {}, nextBurst = now + random:NextNumber(0, 0.52), nextLoad = now,
	}
	if kind == "pollen" then task.spawn(startPollen, s) end
	return s
end

function Effects.step(s, now, frame, growth)
	if s.previewSpeed then s.now, s.frame = now, frame else remember(s, now, frame, growth) end
	if s.kind == "shark_jet" then jaws(s, now)
	elseif s.kind == "grinding_sparks" then sparks(s, now)
	elseif s.kind == "cloak" then cloak(s, now)
	elseif s.kind == "pollen" then pollen(s, now, frame) end
end

function Effects.destroy(s)
	s.anchor:Destroy()
	if s.mesh then s.mesh:Destroy() end
end

return Effects
