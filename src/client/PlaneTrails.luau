-- Trails drawn on each player's own screen only (skins plan, "Trails: how it works"): the server marks a plane with a
-- Trail attribute; each row of config/trails.json is drawn here, out of the tail, while the plane flies. Soft smoke,
-- sparkle dust and flat squares are Roblox particles (flat cards that face you are what particles are, and Roblox ships
-- all three pictures); stars, notes, bubbles, cubes and the rest are real small parts moved here every frame (no
-- physics, nothing on the server).
local AssetService = game:GetService("AssetService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Config = require(Root:WaitForChild("Generated"):WaitForChild("Trails"))
local SkinFit = require(Root:WaitForChild("Shared"):WaitForChild("SkinFit"))
local Legendary = require(script.Parent.LegendaryTrailEffects)
local Joined = require(script.Parent.JoinedPieces)
local spares = require(script.Parent.EffectSpares).new()
local PlaneTrails = {}
-- Studio only: the player attribute DevTrail (the "Dev: trail" button, or a test) puts one trail on every plane here.
local dev = RunService:IsStudio() and Players.LocalPlayer

-- Particle pieces: Roblox's own pictures, nothing uploaded.
local PICTURE = { soft = "rbxasset://textures/particles/smoke_main.dds", spark = "rbxasset://textures/particles/sparkles_main.dds", square = "rbxasset://textures/particles/SquareParticle.png" }
-- How each look takes the room's light as a particle: smoke is lit by the room and by lightning, a glint is its own light.
local LIT = { soft = { emission = 0.3, influence = 0.8, clear = 0.2 }, glow = { emission = 1, influence = 0, clear = 0 }, paper = { emission = 0, influence = 1, clear = 0 },
	fire = { emission = 1, influence = 0, clear = 0.1 } } -- fire is its own light: never shaded by the room
-- Part pieces: plain shapes made here (size at 1 stud; true = a ball), or the uploaded models in the config's `meshes`.
local PLAIN = { flake = Vector3.new(1, 0.07, 0.6), strip = Vector3.new(1, 0.02, 0.36), cube = Vector3.one, bar = Vector3.new(1, 0.045, 0.045), chip = Vector3.new(1, 0.22, 0.6), ball = true,
	tix = Vector3.new(1, 0.5, 0.03) } -- a Tix ticket: the free Creator Store model "TIX" (777737698: a yellow brick, the old Tix picture on its front) made thin, the picture on both sides (start)
local TIX_PICTURE = "rbxassetid://53709155"
local MATERIAL = { foil = Enum.Material.Foil, glow = Enum.Material.Neon, matte = Enum.Material.Fabric, paper = Enum.Material.SmoothPlastic, bright = Enum.Material.SmoothPlastic, glass = Enum.Material.SmoothPlastic, steel = Enum.Material.Metal, incandescent = Enum.Material.Neon }
local CLEAR, SHINE = { glass = 0.38 }, { glass = 0.25 } -- a goo bubble is see-through and shiny
PlaneTrails.pictures, PlaneTrails.lit, PlaneTrails.plain, PlaneTrails.materials = PICTURE, LIT, PLAIN, MATERIAL
-- An uploaded model lies flat: Blender's up arrives as +Z and its +X as -X (read off the note's vertices in Studio,
-- 2026-11-16: its head sits at -Z). This stands it up for `upright` pieces.
local STAND = CFrame.Angles(-math.pi / 2, 0, 0)
local FAR = CFrame.new(0, 1e5, 0) -- where resting and blinked-off parts wait (moving a part is cheaper than hiding it)
local STEP = 0.08 -- ponytail: a part is resized only when its size has changed by this share (resizing is the costly call); 0 if steps ever show
local DETAIL_RANGE = 140 -- beyond the player's chase view and a full second of ordinary flight
local HANG_RANGE = 90 -- from here a piece that hangs where it was left (not riding the path) is moved 24 to 30 times a second: it creeps a pixel or two
local DETAILED_MESH = { wavelet = true, droplet = true, ninja_star = true, forked_flame = true, tread_shred = true }
local WHITE = Color3.new(1, 1, 1)
local rng = Random.new()

-- Distance until the next coin, measured in average spacings. The weighted
-- mean is one, so bursts and pauses keep the same long-run amount of gold.
function PlaneTrails.goldGap(random)
	local roll = random:NextNumber()
	if roll < .48 then return random:NextNumber(.12,.38) end
	if roll < .84 then return random:NextNumber(.55,1.45) end
	return random:NextNumber(2,4.5)
end
local folder
local worn = {} -- plane -> { id, holder, rows = { { spec, emitters | model, owed } }, last (the tail a frame ago), g }
local live, spare, shapes = {}, {}, {} -- flying parts; resting parts by model; model -> { part, unit, long }
local clumps = {} -- pieces flying joined (JoinedPieces)
local movers, frames = {}, {}
local itemSpecs = setmetatable({}, { __mode = "k" }) -- a collection row -> the same row once for each of its items

-- The share of its full size a piece has at share k of its life: it grows out of the tail, then shrinks (or swells).
function PlaneTrails.sizeAt(spec, k)
	local grow = if spec.model == "coin" then 0.035 elseif spec.wind or spec.flutter or spec.paint then 0.045 elseif spec.model == "wavelet" then 0.055 else Config.grow_in
	return math.min(k / grow, 1) * (1 + (spec.shrink - 1) * math.max(0, (k - grow) / (1 - grow)) ^ 1.5)
end
-- How much bigger a trail is at this speed against the build's own.
function PlaneTrails.growth(speed, normal)
	return 1 + (Config.fast_growth - 1) * math.clamp((speed / normal - 1) / (Config.fast_at - 1), 0, 1)
end
-- A particle's size over its life. A twinkling one flickers: every other point is small.
function PlaneTrails.sizes(spec, g)
	local mid, range = (spec.size[1] + spec.size[2]) / 2 * g, (spec.size[2] - spec.size[1]) / 2 * g
	local points = {}
	for i = 0, 19 do
		local k = i / 19
		local share = PlaneTrails.sizeAt(spec, k) * ((spec.twinkle and i % 2 == 1) and 0.35 or 1)
		points[i + 1] = NumberSequenceKeypoint.new(k, mid * share, range * share)
	end
	return NumberSequence.new(points)
end
local function color(c) return Color3.fromRGB(c[1], c[2], c[3]) end
-- A rainbow piece's colour over its life: through the list `rainbow` times, ending where it began.
function PlaneTrails.rainbow(spec, cool)
	if cool then
		local points = {}
		for i, c in spec.colors do points[i] = ColorSequenceKeypoint.new((i - 1) / (#spec.colors - 1), color(c)) end
		return ColorSequence.new(points)
	end
	local runs = math.max(1, math.floor(tonumber(spec.rainbow) or 1))
	local count = #spec.colors * runs
	assert(count <= 19, "a rainbow has at most 19 colour steps") -- Roblox takes 20 points
	local points = {}
	for i = 0, count do points[i + 1] = ColorSequenceKeypoint.new(i / count, color(spec.colors[i % #spec.colors + 1])) end
	return ColorSequence.new(points)
end
-- A jumping piece's sideways place: one of five (-1 to 1), a new one 8 times a second, the same all through that eighth.
function PlaneTrails.snap(seed, now)
	return math.floor((math.sin(math.floor(now * 8) * 12.9898 + seed) * 43758.5453) % 1 * 5) / 2 - 1
end

local function emitter(spec, tint, holder)
	local lit = LIT[spec.look]
	local spin = spec.spin or 0
	local e = Instance.new("ParticleEmitter")
	e.Enabled, e.Texture, e.Color = false, PICTURE[spec.model], tint
	e.Lifetime, e.Speed, e.SpreadAngle = NumberRange.new(spec.life[1], spec.life[2]), NumberRange.new(0, spec.drift or 0), Vector2.new(180, 180)
	e.Rotation, e.RotSpeed = NumberRange.new(0, spin > 0 and 360 or 0), NumberRange.new(-spin, spin) -- no spin: a square stays square
	e.Acceleration, e.LightEmission, e.LightInfluence = Vector3.new(0, spec.rise or 0, 0), lit.emission, lit.influence
	if spec.wind then
		e.EmissionDirection = Enum.NormalId.Front
		e.SpreadAngle = Vector2.new(12, 12)
		e.Speed = NumberRange.new(Legendary.windSpeed - spec.drift, Legendary.windSpeed + spec.drift)
	end
	local gone = spec.vanish or 0
	e.Transparency = gone > 0 and NumberSequence.new({ NumberSequenceKeypoint.new(0, lit.clear), NumberSequenceKeypoint.new(1 - gone, lit.clear), NumberSequenceKeypoint.new(1, 1) })
		or NumberSequence.new(lit.clear)
	e.Size = PlaneTrails.sizes(spec, 1)
	e.Parent = holder
	return e
end

local function stopEffect(w)
	if w.effect then Legendary.destroy(w.effect); w.effect = nil end
end
-- Off for now (at its desk, folded, far off in light mode): kept, as making a big one again at every take-off is a long frame.
local function pauseEffect(w, now)
	if w.effect and not Legendary.rest(w.effect, now) then stopEffect(w) end
	w.last = nil
end

local function dress(plane, id)
	local old = worn[plane]
	if old then
		stopEffect(old)
		task.delay(Config.life + 0.5, old.holder.Destroy, old.holder)
		if old.track then task.delay(Config.life + 0.5, old.track.Destroy, old.track) end
	end
	worn[plane] = nil
	local trail = Config.trails[id]
	if not trail then return end
	local holder = Instance.new("Attachment")
	holder.Name, holder.Parent = "Trail", workspace.Terrain
	local track
	local rows = {}
	for i, spec in trail.pieces do
		local row = { spec = spec, owed = 0 }
		if PICTURE[spec.model] then
			row.emitters = {}
			if spec.rainbow then row.emitters[1] = emitter(spec, PlaneTrails.rainbow(spec, id == "backfire"), holder)
			else for j, c in spec.colors do row.emitters[j] = emitter(spec, ColorSequence.new(color(c)), holder) end end
			if spec.pattern == "tracks" then
				track = track or Instance.new("Attachment")
				track.Name, track.Parent = "TrailRight", workspace.Terrain
				row.other = {}
				for j, e in row.emitters do row.other[j] = e:Clone(); row.other[j].Parent = track end
			end
		end
		rows[i] = row
	end
	worn[plane] = { id = id, trail = trail, holder = holder, track = track, rows = rows, g = 1 }
end

local function take(spec)
	local shape = shapes[spec.model]
	if not shape then return end -- its model has not loaded (or is not uploaded yet)
	local part = spares:take(spare[spec.model])
	if not part then
		part = shape.part:Clone()
		if spec.light then
			local lamp = Instance.new("PointLight")
			lamp.Brightness, lamp.Range, lamp.Shadows, lamp.Color, lamp.Parent = spec.light / 1500, 18, false, color(spec.colors[1]), part
		end
		part.CFrame, part.Parent = FAR, folder
	end
	return part, shape
end

-- A turn that lays a part's long side along dir.
local function along(dir, long)
	local look = CFrame.lookAlong(Vector3.zero, dir)
	return long == "X" and look * CFrame.Angles(0, math.pi / 2, 0) or long == "Y" and look * CFrame.Angles(math.pi / 2, 0, 0) or look
end
-- Square to the plane as it is now, the piece's long side along the path, across it or up (`axes`: how often each).
local function grid(frame, axes)
	local along, across, upward = 5, 3, 2
	if axes then along, across, upward = axes[1], axes[2], axes[3] end
	local pick = rng:NextNumber() * (along + across + upward)
	local turn = pick < along and frame * CFrame.Angles(0, math.pi / 2, 0) or pick < along + across and frame or frame * CFrame.Angles(0, 0, math.pi / 2)
	return turn * CFrame.Angles(rng:NextInteger(0, 3) * math.pi / 2, 0, 0)
end

-- A collection row (`items`, `show`: the Noob Blade's old Roblox things; Alan 2026-12-11): one of its items that is not
-- out already (`out`: model -> true) and whose model has loaded, as a row of its own; nil when there is none.
function PlaneTrails.pickItem(spec, out)
	local specs = itemSpecs[spec]
	if not specs then
		specs = {}
		for i, name in spec.items do specs[i] = table.clone(spec); specs[i].model = name end
		itemSpecs[spec] = specs
	end
	local free = {}
	for _, item in specs do if not out[item.model] and shapes[item.model] then table.insert(free, item) end end
	return free[rng:NextInteger(1, math.max(#free, 1))]
end

-- For pieces carried along a recorded path, life measures how far back
-- they travel in seconds of flight. Slower drift takes longer to get there.
function PlaneTrails.lifetime(spec, pathAge)
	return pathAge / (spec.travel or 1)
end

-- Both the world and the binder render the same part meshes, orientation and movement.
PlaneTrails.meshShapes = shapes
function PlaneTrails.newPiece(spec, part, shape, at, frame, now, size)
	local right, nose = frame.RightVector, frame.LookVector
	part.Material = MATERIAL[spec.look]
	local tint = if spec.finish then 1 else rng:NextInteger(1, #spec.colors)
	part.Color = if spec.finish then WHITE else color(spec.colors[tint])
	if spec.model == "droplet" then
		-- The water atlas hides paint colour. Restore it when a pooled drop returns to water.
		local texture = if spec.paint then "" else shape.part.TextureID
		if part.TextureID ~= texture then part.TextureID = texture end
	end
	part.Transparency, part.Reflectance = CLEAR[spec.look] or 0, SHINE[spec.look] or 0
	local q = { part = part, model = spec.model, spec = spec, unit = shape.unit, born = now, life = PlaneTrails.lifetime(spec, rng:NextNumber(spec.life[1], spec.life[2])), at = at,
		vel = rng:NextUnitVector() * rng:NextNumber(0, spec.drift or 0), shown = 0, right = right, nose = nose, seed = rng:NextNumber(0, 1000),
		size = size } -- more small ones than big
	if spec.model == "leaf" then
		q.unit = Legendary.leafUnit(shape.unit)
		q.green,q.turnsGold = part.Color,rng:NextNumber()<0.17
	end
	if spec.paint then
		q.lane = 2 * (tint - 1) / (#spec.colors - 1) - 1
	end
	if spec.sprayLift then q.vel += frame.UpVector * rng:NextNumber(spec.sprayLift[1], spec.sprayLift[2]) end
	if spec.model == "tix" then q.faces = part:GetChildren() end -- (a part's see-through does not reach its pictures)
	if spec.flutter then
		q.turn = frame.Rotation
		q.spin = math.rad(spec.spin) * rng:NextNumber(0.7, 1.3)
	elseif spec.model == "coin" then
		q.turn, q.gold = frame.Rotation, part.Color
		local glint = part:FindFirstChild("RimGlint")
		if not glint then
			glint = Instance.new("BillboardGui")
			glint.Name, glint.LightInfluence, glint.MaxDistance = "RimGlint", 0, 170
		glint.Brightness, glint.Enabled = 4, false
			local star = Instance.new("ImageLabel")
			star.Name, star.BackgroundTransparency, star.Size = "Star", 1, UDim2.fromScale(1, 1)
			star.Image, star.ImageColor3, star.Parent = PICTURE.spark, Color3.fromRGB(255, 249, 191), glint
			glint.Parent = part
		end
		q.glint = glint
		q.start = rng:NextNumber(0.8, 1.55)
		q.spin = math.rad(spec.spin) * rng:NextNumber(0.84, 1.1) * (if rng:NextInteger(0, 1) == 0 then -1 else 1)
	elseif spec.model == "wavelet" then
		q.turn = frame.Rotation
	elseif spec.model == "ninja_star" then
		q.turn, q.start = frame.Rotation, rng:NextNumber(0, math.pi * 2)
		q.spin = math.rad(spec.spin) * rng:NextNumber(0.5, 1) * (if rng:NextInteger(0, 1) == 0 then -1 else 1)
	elseif spec.align == "grid" then q.turn = grid(frame.Rotation, spec.axes)
	elseif spec.level then -- flies nose-first, right way up, banked a little (a model's nose, Blender +X, is its -X here)
		local dir = (nose + rng:NextUnitVector() * 0.45).Unit
		q.turn = CFrame.lookAlong(Vector3.zero, dir) * CFrame.Angles(0, -math.pi / 2, 0) * CFrame.Angles(rng:NextNumber(-0.6, 0.6), 0, 0)
	elseif spec.align then
		local dir = (nose + rng:NextUnitVector() * 0.45).Unit
		if spec.model == "forked_flame" then
			-- Its +X points into the nozzle, the longer forked edges point aft.
			q.turn = CFrame.fromAxisAngle(dir, rng:NextNumber(0, 2 * math.pi)) * CFrame.lookAlong(Vector3.zero, dir) * CFrame.Angles(0, math.pi / 2, 0)
		else
			q.turn = CFrame.fromAxisAngle(dir, rng:NextNumber(0, 2 * math.pi)) * along(dir, shape.long)
		end
	else
		q.axis, q.start = rng:NextUnitVector(), rng:NextNumber(0, 2 * math.pi)
		q.spin = math.rad(spec.spin or 0) * rng:NextNumber(0.5, 1) * (rng:NextInteger(0, 1) * 2 - 1)
		if spec.upright then q.lean = STAND * CFrame.Angles(rng:NextNumber(-0.25, 0.25), 0, 0) end -- stands up, turning like a sign
	end
	return q
end

function PlaneTrails.birthOffset(spec)
	local a, reach = rng:NextNumber(0, 2 * math.pi), spec.spread * math.sqrt(rng:NextNumber())
	local across, above = math.cos(a) * reach, math.sin(a) * reach
	local other = false
	if spec.pattern == "tracks" then
		other = rng:NextInteger(0, 1) == 1
		across = (if other then 1.23 else -1.23) + across * 0.36
		above = above * 0.50 - 0.48
	end
	if spec.lattice then across, above = math.round(across / spec.lattice) * spec.lattice, math.round(above / spec.lattice) * spec.lattice end -- on a grid: pieces line up
	return across, above, other
end

PlaneTrails.wind = Legendary.wind

local function plain(part) part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow, part.Name = true, false, false, false, false, "Trail-clump" end
-- A row's ready-made clumps (JoinedPieces); nil: its pieces fly loose.
local function book(spec)
	local shape = spec.join and shapes[spec.model]
	return shape and Joined.book(spec, shape.unit, spec.model == "ball", PlaneTrails.sizeAt, MATERIAL[spec.look], plain) or nil
end
-- Where a clump is `age` seconds old: riding the path, or hanging where it came out, falling and blown along.
function PlaneTrails.clumpPose(q, now, age)
	local spec = q.spec
	if q.wake then
		local centre, frame = Legendary.wakePoint(q.wake, now, age * spec.travel)
		return frame.Rotation * q.roll + centre
	end
	local mean = math.max(0, age - spec.join / spec.rate / 2) -- (its pieces' middle age)
	return q.turn + (q.at + q.vel * age + Vector3.new(0, 0.5 * (spec.rise or 0) * mean * mean, 0))
end
local function dropPage(q)
	local leaf = q.leaf
	if not leaf then return end
	table.insert(leaf.free, q.part)
	q.leaf, q.part = nil, nil
end
-- Moves every clump on: a new shape every 24th of a second, all of them gathered into the frame's one move.
local function stepClumps(now, eye, look, n)
	for i = #clumps, 1, -1 do
		local q = clumps[i]
		local age = now - q.born
		local gone = age >= q.book.life or q.wake and not q.wake.anchor.Parent
		local leaf = not gone and Joined.page(q.book, q.kind, math.max(age, 0))
		if leaf ~= (q.leaf or false) then
			if q.part then n += 1; movers[n], frames[n] = q.part, FAR end
			dropPage(q)
			if leaf then
				local part = spares:take(leaf.free)
				if not part then part = leaf.part:Clone(); part.Parent = folder end
				local size = leaf.full * q.scale
				if part.Size ~= size then part.Size = size end
				q.leaf, q.part, q.nextPose = leaf, part, nil
			end
		end
		if gone then clumps[i] = clumps[#clumps]; clumps[#clumps] = nil; continue end
		if not q.part or q.nextPose and now < q.nextPose then continue end
		local cf = PlaneTrails.clumpPose(q, now, age)
		-- (one that hangs far off waits for its next shape)
		q.nextPose = if not eye then nil elseif (cf.Position - eye):Dot(look) < -20 then now + 1 / 5
			elseif not q.wake and (cf.Position - eye).Magnitude > HANG_RANGE then now + 1 else nil
		n += 1; movers[n], frames[n] = q.part, cf
	end
	return n
end

local function emit(w, root, tail, dt, eye, focalPixels)
	local shift = tail - w.last
	local far = shift.Magnitude
	if far > 60 then return end -- put somewhere new (a respawn), not flown there
	local normal = math.max(1, root.Parent:GetAttribute("Speed") or 105)
	local g = PlaneTrails.growth(far / math.max(dt, 1e-3), normal)
	local right, up = root.CFrame.RightVector, root.CFrame.UpVector
	local resize = math.abs(g - w.g) > 0.04
	if resize then w.g = g end
	local now = os.clock()
	local pixelsPerStud
	if eye and (w.trail.tail or w.trail.effect == "pollen" or w.trail.effect == "sea") then
		local distance = (tail - eye).Magnitude
		if distance > DETAIL_RANGE then pixelsPerStud = focalPixels / distance end
	end
	for _, row in w.rows do
		local spec = row.spec
		if spec.items then -- a collection: `show` of them in the trail at a time, never two the same; as one fades the next comes out
			row.out = row.out or {}
			local out = 0
			for _ in row.out do out += 1 end
			local pick = out < spec.show and now >= (row.nextItem or 0) and PlaneTrails.pickItem(spec, row.out)
			if pick then
				local part, shape = take(pick)
				local across, above = PlaneTrails.birthOffset(pick)
				local q = PlaneTrails.newPiece(pick, part, shape, tail + right * across + up * above, root.CFrame, now, rng:NextNumber(pick.size[1], pick.size[2]) * g)
				q.out, row.out[pick.model] = row.out, true
				if pick.travel then q.wake, q.offset = w.effect, Vector3.new(across, above, 0) end
				row.nextItem = now + PlaneTrails.lifetime(pick, (pick.life[1] + pick.life[2]) / 2) / spec.show -- evenly spaced down the trail
				table.insert(live, q)
			end
			continue
		end
		if resize and row.emitters then
			local sizes = PlaneTrails.sizes(spec, g)
			for _, e in row.emitters do e.Size = sizes end
			if row.other then for _, e in row.other do e.Size = sizes end end
		end
		local count = spec.rate * far / normal -- as many a stud at any speed, so the spacing stays even
		local ready = book(spec)
		if ready then
			row.clumps = (row.clumps or 0) + count / spec.join
			while row.clumps >= 1 do
				row.clumps -= 1
				local t = 1 - math.min(1, row.clumps * spec.join / count) -- evenly along the path
				local born = now - dt * (1 - t)
				local roll = CFrame.Angles(0, 0, rng:NextNumber(0, 2 * math.pi))
				local vel = if spec.wind then PlaneTrails.wind(root.CFrame, born) else Vector3.zero
				if spec.sprayLift then vel += up * (spec.sprayLift[1] + spec.sprayLift[2]) / 2 end
				-- (in tenths, so that a shape is rarely resized)
				local wide, long = math.round(w.g * 10) / 10, math.round(normal / Joined.speed * 10) / 10
				table.insert(clumps, { book = ready, kind = rng:NextInteger(1, Joined.kinds), spec = spec, born = born, at = w.last + shift * t, vel = vel,
					roll = roll, turn = root.CFrame.Rotation * roll, scale = Vector3.new(wide, wide, long), wake = spec.travel and w.effect })
			end
			continue
		end
		if pixelsPerStud and (spec.wind or w.trail.effect == "sea") and (spec.model == "ball" or spec.model == "square") then
			-- Thin distant dust once individual grains are smaller than a pixel.
			count *= math.clamp(spec.size[2] * pixelsPerStud, 0.08, 1)
		elseif pixelsPerStud and DETAILED_MESH[spec.model] and spec.model ~= "droplet" then
			-- Distant adjacent pieces occupy the same few pixels. Keep a sequence of distinct pieces.
			local spacing = normal / spec.rate * pixelsPerStud
			count *= math.clamp(spacing / 5, 0.35, 1)
		end
		row.owed += count
		if pixelsPerStud and spec.look == "fire" and row.emitters and #row.emitters == 1 and row.owed >= 2
			and (far * 0.5 + spec.spread) * pixelsPerStud < 0.8 then
			-- All births this frame land within a pixel of the midpoint. Emit the same particles in one native call.
			local batch = math.floor(row.owed)
			row.owed -= batch
			w.holder.WorldPosition = w.last + shift * 0.5
			row.emitters[1]:Emit(batch)
		end
		local gold = w.trail.effect == "dragon_embers" and spec.model == "coin"
		row.gap = row.gap or (if gold then PlaneTrails.goldGap(rng) else 1)
		while row.owed >= row.gap do
			row.owed -= row.gap
			if gold then row.gap = PlaneTrails.goldGap(rng) end
			local across, above, other = PlaneTrails.birthOffset(spec)
			-- Place births along the path even when a slow frame spans several pieces.
			local t = if spec.wind or spec.travel or w.trail.effect == "sea" then 1 - row.owed / count else rng:NextNumber()
			local at = w.last + shift * t + right * across + up * above
			local wind = spec.wind and PlaneTrails.wind(root.CFrame, now - dt * (1 - t))
			if row.emitters then
				local emitters = if other then row.other else row.emitters
				local holder = if other then w.track else w.holder
				local e = emitters[rng:NextInteger(1, #emitters)]
				if wind then
					holder.WorldCFrame = CFrame.lookAlong(at, wind, root.CFrame.LookVector)
				else
					holder.WorldPosition = at
				end
				e:Emit(1)
			else
				local size = (spec.size[1] + (spec.size[2] - spec.size[1]) * rng:NextNumber() ^ 2) * g
				if pixelsPerStud and spec.model == "droplet" and size * pixelsPerStud < 1 then continue end
				local part, shape = take(spec)
				if not part then row.owed %= 1; break end
				local q = PlaneTrails.newPiece(spec, part, shape, at, root.CFrame, now, size)
				if spec.travel then
					q.wake, q.offset = w.effect, Vector3.new(across, above, 0)
					q.born = now - dt * (1 - t)
				elseif wind then q.vel += wind end
				table.insert(live, q)
			end
		end
	end
end

-- All continuous trails start at the visible outlet, including on printed planes.
local function usesOutlet(trail)
	return trail.effect and trail.effect ~= "cloak" and trail.effect ~= "shark_jet" and trail.effect ~= "grinding_sparks"
end

-- Plane-local nozzle position used when inspecting or flying a shaped plane.
function PlaneTrails.exhaust(trail, appearance, skin, body, frame)
	local shaped = skin and SkinFit.shapes[skin]
	local offset
	local matches = trail.tail ~= nil and (skin == trail.preview_skin or (skin == "shark_jet" and trail.preview_skin == "shark"))
	if matches and body and shaped and (shaped.hitPiece or shaped.even) then
		local box = shaped.pieces.body or shaped.pieces.whole -- (whole: a craft of one piece, the Noob Blade)
		local span = 8.4 -- every whole skin was built 8.4 studs nose to tail (the Ninja's scarf trails past that)
		local mid = Vector3.new(box.min[1]+box.max[1], box.min[2]+box.max[2], box.min[3]+box.max[3]) * 0.5
		local exhaust = Vector3.new(0, trail.tail[1], trail.tail[2]) * span
		local scale = body.Size.Z / (box.max[3] - box.min[3])
		offset = frame:PointToObjectSpace(body.CFrame * ((exhaust - mid) * scale))
	elseif appearance then
		local outline = SkinFit.outline(appearance, frame)
		if outline then
			local length = outline.zT - outline.zN
			-- The printed plane outlet sits at wing height under the fin.
			-- Start just inside the lip so the plume meets the opening in turns.
			if usesOutlet(trail) and not shaped then
				return Vector3.new(0, outline.wy - length * 0.0025, outline.zT - length * 0.012)
			end
			offset = if matches then Vector3.new(0, outline.wy + length * trail.tail[1], (outline.zT + outline.zN) / 2 + length * trail.tail[2])
				else Vector3.new(0, outline.wy, outline.zT)
		end
	end
	return offset
end

local function tailOffset(w, plane, root, now)
	local trail = w.trail
	if not trail.tail and not usesOutlet(trail) then return Vector3.new(0, 0, root.Size.Z / 2) end
	-- Refit after the build or skin changes, and retry briefly if the appearance is still streaming in.
	if w.measureAt and now < w.measureAt then return w.offset end
	local appearance = plane:FindFirstChild("Appearance")
	local skin = plane:GetAttribute("Skin")
	local body = appearance and (appearance:FindFirstChild("Skin-body") or appearance:FindFirstChild("Skin-whole"))
	local build = appearance and appearance:GetAttribute("Build")
	w.measureAt = now + 0.35
	if w.offset and appearance == w.appearance and build == w.build and skin == w.skin and body == w.body and w.measured then return w.offset end
	local offset = PlaneTrails.exhaust(trail, appearance, skin, body, root.CFrame)
	w.body, w.build, w.appearance, w.skin, w.measured = body, build, appearance, skin, offset ~= nil
	w.offset = offset or Vector3.new(0, 0, root.Size.Z / 2)
	return w.offset
end

local function wakeTransparency(q, at, eye, k, fade)
	local near = 1
	if eye and not (q.wake and q.wake.previewSpeed) then
		near = math.clamp(((eye - at).Magnitude - 5) / 10, 0, 1)
	end
	return 1 - near * math.clamp((1 - k) / fade, 0, 1)
end

-- A piece's see-through, written in steps (the dearest write there is); clear and solid are always written.
local function see(part, alpha)
	local was = part.Transparency
	if alpha ~= was and (alpha == 0 or alpha == 1 or was == 1 or math.abs(alpha - was) >= 0.04) then part.Transparency = alpha end
end

function PlaneTrails.piecePose(q, now, age, k, eye)
	local spec = q.spec
	if spec.flash and not (k < 0.3 or (k > 0.42 and k < 0.7)) then return FAR end
	local size = math.max(q.size * PlaneTrails.sizeAt(spec, k), 0.02)
	if math.abs(size - q.shown) > STEP * q.shown then q.shown = size; q.part.Size = q.unit * size end
	-- Slow pieces follow the recorded turns. On landing they drift from their last positions.
	if q.wake and q.wake.anchor.Parent then
		local dragonGold = spec.model == "coin" and q.wake.kind == "dragon_embers"
		local speed = if dragonGold then 0.95 + 0.24 * math.sin(q.seed * 13) else 1
		local centre, frame, _, pulse = Legendary.wakePoint(q.wake, now, age * spec.travel * speed)
		local offset = q.offset
		if spec.swirl then -- caught in a vortex (Alan 2026-12-11): circles the path, `swirl` turns a second, never down the middle
			local r = math.max(offset.Magnitude, 0.01)
			offset = CFrame.Angles(0, 0, age * 2 * math.pi * spec.swirl) * (offset * ((spec.spread + r) / (2 * r)))
		end
		if spec.paint then
			local width = Legendary.paintWidth(age * spec.travel)
			q.turn = frame.Rotation * CFrame.Angles(0, -math.pi/2, 0) * CFrame.Angles(0, 0, -0.25 - 0.65*k)
			q.at = centre + frame:VectorToWorldSpace(q.offset + Vector3.new(q.lane * width * (1 + 0.7*k), 0, 0))
		elseif spec.model == "leaf" then
			local wind = pulse or 0
			local wave = q.seed+age*q.spin*2.4
			local scatter = q.offset*(0.36+1.25*k)
			local flutter = Vector3.new(math.sin(wave),0.55*math.cos(wave*1.7),0)
			q.at = centre+frame:VectorToWorldSpace(scatter+flutter*(0.17+0.38*k))
			q.turn = frame.Rotation*CFrame.Angles(0.65*wind,0.38*math.sin(wave),0.93*wind)
		elseif spec.flutter then
			q.turn = frame.Rotation
			local wave = q.seed + age * q.spin * 3
			local sway = Vector3.new(0.48 * math.sin(wave), 0.19 * math.sin(2 * wave), 0)
			q.at = centre + frame:VectorToWorldSpace((offset + sway) * (0.28 + 1.45 * math.sqrt(k)))
		elseif dragonGold then
			-- Break through either shoulder of the fire, crest, then fall past the embers.
			q.turn = frame.Rotation
			local side = if math.sin(q.seed) < 0 then -1 else 1
			-- Sample once per coin through its seed. Never jitter the path between frames.
			local launch = 5.2 + 2.8 * math.sin(q.seed * 11)
			local spread = (2.95 + 1.30 * math.cos(q.seed * 7)) * (1 - math.exp(-launch * k))
			local lift = 2.1 + 1.95 * math.sin(q.seed * 5)
			local drop = 2.4 + 1.25 * math.cos(q.seed * 17)
			local height = lift * 4 * k * (1 - k) - drop * k * k
			q.at = centre + frame:VectorToWorldSpace(q.offset + Vector3.new(side * spread, height, 0))
		elseif spec.model == "coin" then
			q.turn = frame.Rotation
			local lift = 0.67 + 0.37 * math.sin(age * 2.6 + q.seed)
			q.at = centre + frame:VectorToWorldSpace(Vector3.new(q.offset.X, lift + q.offset.Y * 0.32, 0))
		else
			q.at = centre + frame:VectorToWorldSpace(offset) * (0.42 + k)
		end
	end
	local at = q.at + q.vel * age + Vector3.new(0, 0.5 * (spec.rise or 0) * age * age, 0)
	if spec.run then at -= q.nose * (spec.run * age) end -- races back along the path, like a light along a wire
	if spec.jump then at += q.right * (spec.jump * PlaneTrails.snap(q.seed, now)) end
	local turn
	if spec.flutter then
		if q.turnsGold then
			local u = math.clamp((k-0.53)/0.24,0,1)
			q.part.Color = q.green:Lerp(Color3.fromRGB(255,218,48),u*u*(3-2*u))
		end
		local wave = q.seed + age * q.spin * 3
		-- A ticket only rocks: turned over, its word cannot be read (Alan 2026-12-11: "you can't tell what it is").
		turn = q.turn * CFrame.Angles(0, 0, if q.faces then 0.35 * math.sin(q.seed + age * q.spin) else q.seed + age * q.spin)
			* CFrame.Angles(0.83 + 0.72 * math.sin(wave), 0.52 * math.cos(wave), 0)
		see(q.part, wakeTransparency(q, at, eye, k, 0.24))
		if q.faces then for _, face in q.faces do see(face, q.part.Transparency) end end
	elseif spec.model == "coin" then
		-- The uploaded coin is thin along Y. Tilt its face through the light
		-- and keep the flash tied to the turning surface, even from the side.
		local angle = q.start + age * q.spin
		turn = q.turn * CFrame.Angles(0, 0, q.seed) * CFrame.Angles(angle, 0, age * 0.42)
		local view = if eye then eye - at else q.turn.ZVector
		local light = Vector3.new(-0.38, 0.84, 0.39)
		local sight = if view.Magnitude > 0.001 then view.Unit else q.turn.ZVector
		local half = sight + light
		local shine = if half.Magnitude > 0.001 then math.abs(turn.UpVector:Dot(half.Unit)) ^ 12 else 0
		local face = math.abs(turn.UpVector:Dot(sight))
		shine = math.max(shine, 0.86 * face ^ 14)
		if shine ~= q.shine then -- (mostly 0 for many frames together)
			q.shine = shine
			q.part.Color = q.gold:Lerp(Color3.fromRGB(255, 252, 193), shine)
			q.part.Reflectance = 0.045 + 0.24 * shine
		end
		see(q.part, wakeTransparency(q, at, eye, k, 0.22))
		local flash = math.min(1, 1.6 * shine) * (1 - q.part.Transparency)
		q.glint.Enabled = flash > 0.05
		if q.glint.Enabled then
			local rim = light - turn.UpVector * turn.UpVector:Dot(light)
			local side = if rim.Magnitude > 0.001 then rim.Unit else turn.RightVector
			q.glint.StudsOffsetWorldSpace = (side * 0.45 + sight * 0.13) * size
			q.glint.Size = UDim2.fromScale(size * 1.6, size * 1.6)
			q.glint.Star.ImageTransparency = 1 - flash
		end
	elseif spec.model == "wavelet" then
		local bank = 0.30 * math.sin(q.born * 7 + age * 4) + 2.1 * math.sin(q.born * 4 - age * 5)
		turn = q.turn * CFrame.Angles(0, 0, -bank)
	elseif spec.model == "ninja_star" then
		local spin = q.start + q.spin * age
		turn = q.turn * CFrame.Angles(0, 0.28 + 0.98 * math.sin(spin), 0) * STAND * CFrame.Angles(0, spin, 0)
		local view = eye and eye - at
		local shine = if view and view.Magnitude > 0.01 then math.abs(turn.UpVector:Dot(view.Unit)) ^ 6 else 0
		q.part.Reflectance = 0.12 + 0.38 * shine
	elseif spec.finish == "flame" then
		turn = q.turn
		q.part.Color = Color3.new(1, 1 - 0.41 * k, 1 - 0.63 * k)
	else
		turn = q.turn or (q.lean and CFrame.Angles(0, q.start + q.spin * age, 0) * q.lean) or CFrame.fromAxisAngle(q.axis, q.start + q.spin * age)
	end
	if spec.paint then see(q.part, wakeTransparency(q, at, eye, k, 0.25)) end
	if spec.finish and spec.vanish and q.wake then
		see(q.part, wakeTransparency(q, at, eye, k, spec.vanish)) -- (a riding piece also clears as it passes the camera)
	elseif spec.finish and spec.vanish and k > 1 - spec.vanish then
		see(q.part, (k - 1 + spec.vanish) / spec.vanish)
	end
	return CFrame.new(at) * turn
end

local function step(dt)
	local planes = workspace:FindFirstChild("Planes")
	for plane in worn do if not planes or plane.Parent ~= planes then dress(plane, nil) end end
	local forced = dev and dev:GetAttribute("DevTrail")
	local now = os.clock()
	local camera = workspace.CurrentCamera
	local eye, look = camera and camera.CFrame.Position, camera and camera.CFrame.LookVector
	local focalPixels = camera and camera.ViewportSize.Y * 0.5 / math.tan(math.rad(camera.FieldOfView) * 0.5)
	-- A headless or not-yet-sized viewport has no useful pixel scale.
	if not focalPixels or focalPixels < 2 then eye = nil end
	for _, plane in (if planes then planes:GetChildren() else {}) do
		local id = forced or plane:GetAttribute("Trail")
		id = Config.trails[id] and id or nil
		local w = worn[plane]
		if (w and w.id) ~= id then dress(plane, id); w = worn[plane] end
		local root = w and plane:FindFirstChild("Root")
		if root and plane:GetAttribute("State") == "FLYING" and not plane:GetAttribute("InHand") and not plane:GetAttribute("Far") then -- (InHand: LaunchThrow; Far: LightMode)
			local tail = root.CFrame * tailOffset(w, plane, root, now)
			if w.last and ((tail - w.last).Magnitude > 60 or dt > 0.3) then
				pauseEffect(w, now)
			end
			if w.last then emit(w, root, tail, dt, eye, focalPixels) end
			if w.trail.effect then
				w.effect = w.effect or Legendary.new(w.trail.effect, folder, shapes, Root:FindFirstChild("Assets"), now, nil, w.trail.effect == "paint" and w.trail.pieces[1].colors or w.trail.colors, plane)
				Legendary.wake(w.effect, folder)
				Legendary.step(w.effect, now, CFrame.new(tail) * root.CFrame.Rotation, w.g)
			end
			w.last = tail
		elseif w then pauseEffect(w, now) end
	end
	local n = 0
	table.clear(movers); table.clear(frames)
	for i = #live, 1, -1 do
		local q = live[i]
		local age = now - q.born
		local k = age / q.life
		-- Distant poses can be held briefly, and those behind you longer. Continue to age them in real time and retire them
		-- on the exact frame.
		if k < 1 and eye then
			local offset = q.at - eye
			local squared = offset:Dot(offset)
			local behind = offset:Dot(look) < -20
			if behind or squared > DETAIL_RANGE * DETAIL_RANGE then
				if q.nextPose and now < q.nextPose then continue end
				q.nextPose = now + (if behind then 1 / 5 elseif squared > 300 * 300 then 1 / 18 else 1 / 32)
			elseif not q.wake and squared > HANG_RANGE * HANG_RANGE then
				if q.nextPose and now < q.nextPose then continue end
				q.nextPose = now + 1 / 30
			else
				q.nextPose = nil
			end
		end
		n += 1; movers[n] = q.part
		if k >= 1 then
			frames[n] = FAR
			table.insert(spare[q.model], q.part)
			if q.out then q.out[q.model] = nil end
			live[i] = live[#live]; live[#live] = nil
		else
			frames[n] = PlaneTrails.piecePose(q, now, age, k, eye)
		end
	end
	n = stepClumps(now, eye, look, n)
	if n > 0 then workspace:BulkMoveTo(movers, frames, Enum.BulkMoveMode.FireCFrameChanged) end
	spares:step(now) -- only after the final move of parts returned this frame
end

local function shape(model, part)
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow, part.Name = true, false, false, false, false, "Trail-" .. model
	local size = part.Size
	local longest = math.max(size.X, size.Y, size.Z)
	shapes[model] = { part = part, unit = size / longest, long = longest == size.X and "X" or longest == size.Y and "Y" or "Z" }
	spare[model] = {}
end

function PlaneTrails.start()
	if folder then return end
	folder = Instance.new("Folder")
	folder.Name, folder.Parent = "Trails", workspace
	for model, size in PLAIN do
		local part = Instance.new("Part")
		if size == true then part.Shape, part.Size = Enum.PartType.Ball, Vector3.one else part.Size = size end
		if model == "tix" then
			for _, side in { Enum.NormalId.Front, Enum.NormalId.Back } do
				local face = Instance.new("Decal")
				face.Face, face.Texture, face.Parent = side, TIX_PICTURE, part
			end
		end
		shape(model, part)
	end
	for model, id in Config.meshes do
		if type(id) == "number" and id > 0 then
			task.spawn(function()
				local ok, made = pcall(AssetService.CreateMeshPartAsync, AssetService, Content.fromUri("rbxassetid://" .. id), { CollisionFidelity = Enum.CollisionFidelity.Box })
				if ok then
					local texture = Config.meshTextures and Config.meshTextures[model]
					if texture then made.TextureID = "rbxassetid://" .. texture end
					shape(model, made)
				else warn("PlaneTrails " .. model .. ": " .. tostring(made)) end
			end)
		end
	end
	RunService.RenderStepped:Connect(step)
end

return PlaneTrails
