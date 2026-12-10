-- A Mythical's themed shot, for any skin whose gun says `shot` in config/skin-shapes.json. The same six beats, four looks:
-- fire (the Dragon; Alan's beats, 2026-12-09): (1) a flash of fire in the hatchling's mouth, (2) a small fireball the
-- size of the real shot, white-hot in the middle and orange outside, (3) a short flame tail thinning to nothing, (4) a
-- pop of sparks where it ends, (5) tiny black embers shed behind the fireball, carried forward at the firing plane's
-- speed (so they stay ahead of the mouths) and gone in a third of a second, (6) a small grey puff of smoke where a
-- fireball hits a plane or a wall (none when it only runs out of range).
-- petal (the Origami Crane; Alan's corrected beats, 2026-12-09: "it needs to be blue and white ... more flowery than
-- an actual explosion", after a first try in white and gold read as snowballs and an energy ball): (1) five small
-- petals flick out of the open flower's face and are gone in a sixth of a second (no glow ball), (2) one folded petal
-- as wide as the real shot, pale blue-white, point first, a small blue-white glint in its fold, twisting about its
-- flight line, (3) three smaller petals close behind running to the Crane's deep blue, (4) five little blue and white
-- petals burst and tumble where it ends, (5) paper slivers shed behind it, white and blue, not lit, carried like
-- the embers, (6) a small scatter of blue and white petal bits where it hits a plane or a wall. No gold
-- or orange anywhere. (The flower itself opens to fire: MythicalMotion.)
-- pixel (the Pixel Invader; Alan's yes to ten beats, 2026-12-09): (1) four small magenta squares jump out of the
-- cube's screen in a plus and blink off within a tenth of a second (no glow ball), (2) one square pixel as wide as the
-- real shot, white with a magenta edge, never spinning, (3) three smaller squares behind it in a dotted line with
-- clear gaps, each a deeper magenta, (4) four quarter-size squares step outward once where it ends and blink off,
-- (5) small flat magenta and white squares shed along its path, carried like the embers, blinking off after a third
-- of a second, (6) on a hit a square ring of eight steps outward twice, like an old arcade explosion. Magenta and
-- white only (cyan and yellow are its trail's); nothing fades, turns or splits: it blinks and steps. (The cube's
-- screen lights to fire: MythicalMotion.)
-- laser (the UFO; Alan's yes, 2026-12-09): green and white-green only, no rings (those are its trail's). (1) no
-- flash of its own: the ray gun's tip ball flares (MythicalMotion), (2) one straight dash as wide as the real shot
-- and about four times as long, white-hot middle, bright green edge, never wobbling, (3) two shorter, deeper-green
-- dashes behind it with clear gaps, (4) out of range it thins to a point and three tiny green sparks slide on ahead,
-- (5) thin green slivers shed along its path, lying along the flight line, carried like the embers, gone in a third
-- of a second, (6) on a hit only, six thin green needles flick outward and are gone in a fifth of a second: no smoke,
-- no ring.
-- The fire and the petals are 3D shapes; the specks and puffs are particles (Roblox's own, as the Eraser's smoke is).
-- On this screen only. The shot itself (path, speed, damage, hits) stays CombatEffects' and the server's: this only
-- draws over it. ponytail: the file keeps its first name; both looks live here because they share every beat.
local RunService = game:GetService("RunService")
local AssetService = game:GetService("AssetService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Generated = Root:WaitForChild("Generated")
local Shapes = require(Generated:WaitForChild("SkinShapes")).shapes

local FireShot = {}
local FAR = CFrame.new(0, 1e5, 0)
local WHITE_HOT, YELLOW = Color3.fromRGB(255, 250, 225), Color3.fromRGB(255, 214, 90)
local ORANGE, EMBER = Color3.fromRGB(255, 140, 40), Color3.fromRGB(235, 80, 20)
-- The Crane's own paper: white print on indigo. TINGE is the lead petal, MID and DEEP the ones behind it (strong
-- blues: see-through over the town's warm colours a pale blue went grey, seen in Play); GLINT is the light in the fold.
local PAPER, TINGE = Color3.fromRGB(250, 250, 255), Color3.fromRGB(206, 224, 255)
local MID, DEEP, GLINT = Color3.fromRGB(96, 142, 245), Color3.fromRGB(44, 78, 200), Color3.fromRGB(170, 210, 255)
-- The Pixel Invader's shot colours, off its gun cube's own picture: the screen's pink-white, its magenta, a deeper one.
local PIXEL, MAGENTA, PLUM = Color3.fromRGB(255, 235, 249), Color3.fromRGB(255, 30, 196), Color3.fromRGB(176, 0, 150)
-- The UFO's laser: white-hot, its lights' green, two deeper greens for the dashes behind.
local HOT, LASER, LASER_MID, LASER_DEEP = Color3.fromRGB(225, 255, 232), Color3.fromRGB(40, 255, 120), Color3.fromRGB(0, 205, 90), Color3.fromRGB(0, 150, 70)
local ROD_TURN = CFrame.Angles(0, math.pi / 2, 0) -- a cylinder is long along its own X: this lays it along a CFrame's front
local TAIL, SPARKS = 3, 6
local PETALS = 5 -- little petals in the flick at the flower and in the burst where a petal shot ends
local TWIST = 2 * 2 * math.pi -- the petal's twist about its flight line: two turns a second (Alan's to change)
local rng = Random.new()
local spare, sparePetals, spareBlocks, spareRods, brief = {}, {}, {}, {}, {} -- brief: flashes, sparks and burst petals, each living a fraction of a second
-- Alan's to change: a speck every EMBER_GAP studs of the shot's path, EMBER_SIZE studs wide.
local EMBER_GAP, EMBER_SIZE, EMBER_POOL = 6, 0.16, 160
local emberBudget = EMBER_POOL
local folder

local function fades(from, to, hold) -- a particle's see-through over its life
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, from), NumberSequenceKeypoint.new(hold, to), NumberSequenceKeypoint.new(1, 1) })
end

-- What differs between the looks' particles. Each look keeps its own emitters (specks, puffs): an emitter's colour
-- also recolours the particles it has already let go, so a Dragon and a Crane firing together must not share one.
local LOOKS = {
	fire = {
		flash = YELLOW,
		speck = { Color3.fromRGB(24, 20, 18) }, speckSize = 1, speckSquash = 0, -- black in any light
		puff = ColorSequence.new(Color3.fromRGB(70, 66, 62), Color3.fromRGB(150, 146, 140)),
		puffFade = fades(0.45, 0.65, 0.5), puffRise = 5, -- smoke drifts up
	},
	petal = {
		-- Paper slivers, white and the Crane's blues turn about, not lit. At a shot's speed the petal itself cannot be
		-- followed by eye: these are what show its line, so they are big enough to see (tiny ones left the shot
		-- invisible in flight; big lit white ones read as snowballs: "there needs to be tinges of blue").
		speck = { PAPER, MID, TINGE, DEEP }, speckSize = 2, speckSquash = 1,
	},
	-- Flat squares, magenta and white turn about: they do not turn, shrink or fade (`still`), they blink off.
	pixel = { speck = { MAGENTA, PIXEL }, speckSize = 2, speckSquash = 0, still = true },
	-- Thin lit slivers lying along the flight line (`along`): they do not turn or fall.
	laser = { speck = { LASER, HOT, LASER_MID }, speckSize = 1.5, speckSquash = 2.5, along = true },
}
local struck = {} -- where laser hits were just drawn: { at, time }, so a dash that hit does not also fade out ahead
for _, look in LOOKS do look.specks, look.speckTurn, look.puffs, look.puffTurn = {}, 0, {}, 0 end

-- The folded petal is the trails' own uploaded piece (config/trails.json meshes.petal): nothing new to upload.
-- petalUnit: its box when its long side is 1 stud; petalWide: its width as a share of its length; petalTurn: turns the
-- model so its long side lies along the flight line. Until it has loaded, a petal shot is not drawn (the weapon's own
-- shot shows instead).
local petalTemplate, petalUnit, petalWide, petalTurn
local PETAL_LEAD = 1 -- which end of the model's long side flies first: 1 or -1 (the narrow stem end leads)
task.spawn(function()
	local id = require(Generated:WaitForChild("Trails")).meshes.petal
	local ok, made = pcall(AssetService.CreateMeshPartAsync, AssetService, Content.fromUri("rbxassetid://" .. id), { CollisionFidelity = Enum.CollisionFidelity.Box })
	if not ok then warn("FireShot petal: " .. tostring(made)); return end
	made.Name, made.Material = "FireShotPetal", Enum.Material.SmoothPlastic
	made.Anchored, made.CanCollide, made.CanQuery, made.CanTouch, made.CastShadow = true, false, false, false, false
	local s = made.Size
	local sides = { s.X, s.Y, s.Z }
	table.sort(sides)
	petalUnit, petalWide = s / sides[3], sides[2] / sides[3]
	local long = if sides[3] == s.X then Vector3.xAxis elseif sides[3] == s.Y then Vector3.yAxis else Vector3.zAxis
	local flat = if sides[1] == s.X then Vector3.xAxis elseif sides[1] == s.Y then Vector3.yAxis else Vector3.zAxis
	-- the leading end to the flight line (a CFrame's front is -Z), thin side up
	local back = long * -PETAL_LEAD
	petalTurn = CFrame.fromMatrix(Vector3.zero, flat:Cross(back), flat, back):Inverse()
	petalTemplate = made
end)

local function shaped(pool, shape, color, transparency)
	local b = table.remove(pool)
	if not b then
		b = Instance.new("Part")
		b.Shape, b.Material = shape, Enum.Material.Neon
		b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch, b.CastShadow = true, false, false, false, false
		b.Parent = folder
	end
	b.Color, b.Transparency = color, transparency
	return b
end
local function ball(color, transparency) return shaped(spare, Enum.PartType.Ball, color, transparency) end
local function block(color, transparency) return shaped(spareBlocks, Enum.PartType.Block, color, transparency) end
local function rod(color, transparency) return shaped(spareRods, Enum.PartType.Cylinder, color, transparency) end -- a round bar
local function petal(color, transparency)
	local p = table.remove(sparePetals)
	if not p then
		p = petalTemplate:Clone()
		p.Parent = folder
	end
	p.Color, p.Transparency = color, transparency
	return p
end
local function free(part)
	part.CFrame = FAR
	table.insert(if part:IsA("MeshPart") then sparePetals elseif part.Shape == Enum.PartType.Block then spareBlocks elseif part.Shape == Enum.PartType.Cylinder then spareRods else spare, part)
end

-- One speck at `position` (a black ember, a white paper fleck). Roblox drops every particle an emitter is asked for in
-- a frame at the one spot the emitter is in when the frame is drawn, and a pellet flies 25 studs a frame: so a pool of
-- emitters, each used once a frame. ponytail: at most EMBER_POOL specks a frame over every themed shot; raise it if a
-- sky full of Dragons thins out.
-- velocity: the firing plane's. A speck left standing in the air is overtaken by the plane that shed it within a
-- tenth of a second and then hangs behind it (Alan, flying it: "why can I see the weapons shooting starting from
-- behind and not coming from the hatchlings"), so each speck is thrown forward at the plane's own speed: it keeps its
-- place ahead of the gun while it fades.
local function ember(look, position, velocity)
	if emberBudget <= 0 then return end
	emberBudget -= 1
	look.speckTurn = look.speckTurn % EMBER_POOL + 1
	local a = look.specks[look.speckTurn]
	if not a then
		a = Instance.new("Attachment")
		a.Name = "FireShotEmber"
		local e = Instance.new("ParticleEmitter")
		e.Name, e.Rate = "Embers", 0
		e.Texture = "rbxasset://textures/particles/SquareParticle.png"
		e.Color = ColorSequence.new(look.speck[look.speckTurn % #look.speck + 1])
		e.LightEmission, e.LightInfluence = 0, 0
		e.Lifetime, e.SpreadAngle, e.EmissionDirection = NumberRange.new(0.25, 0.4), Vector2.new(0.6, 0.6), Enum.NormalId.Front
		e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-240, 240)
		e.Acceleration = Vector3.new(0, -4, 0)
		e.Size = NumberSequence.new(EMBER_SIZE * look.speckSize, EMBER_SIZE * look.speckSize * 0.3)
		e.Squash = NumberSequence.new(look.speckSquash) -- over 0: a sliver, not a square
		e.Transparency = fades(0, 0, 0.6)
		if look.still then -- a pixel: upright, one size, there and then gone
			e.Rotation, e.RotSpeed, e.Acceleration = NumberRange.new(0), NumberRange.new(0), Vector3.zero
			e.Size, e.Transparency = NumberSequence.new(EMBER_SIZE * look.speckSize), fades(0, 0, 0.98)
		end
		if look.along then -- a laser's sliver: lit, long the way it flies, never turning or falling
			e.Orientation, e.SpreadAngle, e.LightEmission = Enum.ParticleOrientation.VelocityParallel, Vector2.zero, 1
			e.Rotation, e.RotSpeed, e.Acceleration = NumberRange.new(0), NumberRange.new(0), Vector3.zero
		end
		e.Parent = a
		a.Parent = workspace.Terrain
		look.specks[look.speckTurn] = a
	end
	local speed = velocity.Magnitude
	a.WorldCFrame = if speed > 1 then CFrame.lookAt(position, position + velocity) else CFrame.new(position)
	a.Embers.Speed = NumberRange.new(speed)
	a.Embers:Emit(1)
end

local start

-- Little petals thrown from `at`: the flick at the flower (root: they stay with that plane, `at` and `fly` in its own
-- frame), the burst where a shot ends, the bits where it hits.
local function scatter(count, at, long, speed, life, colors, root, around)
	for i = 1, count do
		local fly = rng:NextUnitVector()
		if around then -- a ring about the flight line, a little ahead of the flower's face
			local side = around:Cross(if math.abs(around.Y) < 0.9 then Vector3.yAxis else Vector3.xAxis).Unit
			local angle = (i + rng:NextNumber()) * 2 * math.pi / count
			fly = side * math.cos(angle) + around:Cross(side) * math.sin(angle) + around * 0.35
		end
		table.insert(brief, { part = petal(colors[i % #colors + 1], 0), born = os.clock(), life = life, size = long, unit = petalUnit,
			tumble = rng:NextUnitVector(), at = at, fly = fly * speed, root = root })
	end
end

-- Squares that step: `count` of them `size` wide round `at`, in the flat of `frame` (its right and up), stepping
-- `reach` outward in `jumps` jumps over `life`, then gone at once. Four are a plus; eight a square ring (corners and
-- sides). root: they stay with that plane (`at` and `frame` in its own frame).
local function steps(count, at, frame, size, reach, jumps, life, root)
	for i = 1, count do
		local angle = (i - 1) * 2 * math.pi / count
		local x, y = math.cos(angle), math.sin(angle)
		local square = math.max(math.abs(x), math.abs(y)) -- onto a square's edge: a ring of eight is square, not round
		local way = frame.RightVector * (x / square) + frame.UpVector * (y / square)
		table.insert(brief, { part = block(if i % 2 == 0 then PIXEL else MAGENTA, 0), born = os.clock(), life = life, size = size,
			at = at, fly = way * (reach / life), steps = jumps, turn = frame.Rotation, root = root })
	end
end

-- Thin green needles thrown from `at`, each lying the way it flies: `ways` are their directions.
local function needles(ways, at, long, wide, speed, life)
	for i, way in ways do
		table.insert(brief, { part = rod(if i % 2 == 0 then HOT else LASER, 0), born = os.clock(), life = life, size = 1,
			unit = Vector3.new(long, wide, wide), at = at, fly = way * speed, turn = CFrame.lookAt(Vector3.zero, way) * ROD_TURN })
	end
end

-- A small puff where a themed shot hit: grey smoke for fire, a scatter of blue and white petal bits for a petal, a
-- square ring stepping outward for a pixel (flat to the screen, so it reads as a square from anywhere), six thin green
-- needles for a laser.
-- size: the shot's width in studs. kind: the shot's look (what FireShot.themed gave).
function FireShot.smoke(position, size, kind)
	local look = LOOKS[kind]
	if not position or not look then return end
	if kind == "petal" then
		if not petalTemplate then return end
		start()
		scatter(if Root:GetAttribute("Quality") == "Low" then 3 else 6, position, size * 0.9, size * 9, 0.3, { PAPER, MID, DEEP })
		return
	elseif kind == "pixel" then
		start()
		steps(if Root:GetAttribute("Quality") == "Low" then 4 else 8, position, workspace.CurrentCamera.CFrame, size * 0.55, size * 2.4, 2, 0.24)
		return
	elseif kind == "laser" then
		start()
		local ways = {}
		for i = 1, if Root:GetAttribute("Quality") == "Low" then 3 else 6 do ways[i] = rng:NextUnitVector() end
		needles(ways, position, size * 1.6, size * 0.12, size * 12, 0.2)
		table.insert(struck, { at = position, time = os.clock() })
		return
	end
	look.puffTurn = look.puffTurn % 6 + 1
	local a = look.puffs[look.puffTurn]
	if not a then
		a = Instance.new("Attachment")
		a.Name = "FireShotSmoke"
		local e = Instance.new("ParticleEmitter")
		e.Name, e.Rate = "Smoke", 0
		e.Texture = "rbxasset://textures/particles/smoke_main.dds"
		e.Color, e.LightEmission = look.puff, 0
		e.Lifetime, e.Speed, e.SpreadAngle = NumberRange.new(0.4, 0.55), NumberRange.new(0.5, 2), Vector2.new(180, 180)
		e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-60, 60)
		e.Acceleration, e.Drag = Vector3.new(0, look.puffRise, 0), 3
		e.Transparency = look.puffFade
		e.Parent = a
		a.Parent = workspace.Terrain
		look.puffs[look.puffTurn] = a
	end
	a.WorldPosition = position
	a.Smoke.Size = NumberSequence.new(size * 0.8, size * 1.6) -- ends about one and a half shots wide
	a.Smoke:Emit(if Root:GetAttribute("Quality") == "Low" then 2 else 4)
end

function start()
	if folder then return end
	folder = Instance.new("Folder")
	folder.Name, folder.Parent = "FireShots", workspace
	RunService.RenderStepped:Connect(function()
		local now = os.clock()
		emberBudget = EMBER_POOL
		for i = #brief, 1, -1 do
			local q = brief[i]
			local k = (now - q.born) / q.life
			-- a flash or flick stays with the plane that fired; it goes if that plane does
			local moved = if q.fly then q.at + q.fly * (now - q.born) else q.at
			local at = if q.root then (q.root.Parent and q.root.CFrame:PointToWorldSpace(moved)) else moved
			if k >= 1 or not at then
				free(q.part); brief[i] = brief[#brief]; brief[#brief] = nil
			elseif q.steps then -- a pixel: one size, no fade, in jumps
				local jumped = q.at + q.fly * (q.life * math.ceil(k * q.steps) / q.steps)
				q.part.Size = Vector3.one * q.size
				q.part.CFrame = if q.root then q.root.CFrame * (CFrame.new(jumped) * q.turn) else CFrame.new(jumped) * q.turn
			else
				q.part.Size = (q.unit or Vector3.one) * q.size * (if q.root then 0.6 + 0.4 * k else 1 - 0.6 * k)
				q.part.Transparency = if q.root then 0.1 + 0.9 * k else k
				q.part.CFrame = if q.tumble then CFrame.new(at) * CFrame.fromAxisAngle(q.tumble, (now - q.born) * 22) else CFrame.new(at) * (q.turn or CFrame.identity)
			end
		end
	end)
end

-- Does this plane's skin draw its own shot? Its look ("fire", "petal", "pixel", "laser") or nil.
-- In Studio, the attribute DevShot on the game's root folder gives every plane that look: a shot can be flown before
-- its skin is in the game.
function FireShot.themed(plane): string?
	local skin = plane and plane:GetAttribute("Skin")
	local shape = skin and Shapes[skin]
	local kind = (plane and RunService:IsStudio() and Root:GetAttribute("DevShot")) or (shape and shape.gun and shape.gun.shot)
	return if LOOKS[kind] then kind else nil
end

-- kind: the look (from FireShot.themed). size: the real shot's width in studs. shooter: the firing plane's Root (the
-- flash stays with it). Nil when the look's model has not loaded yet: the weapon's own shot is drawn.
function FireShot.new(kind, size, shooter)
	if kind == "petal" and not petalTemplate then return nil end
	start()
	-- ponytail: one CFrame write a part, five parts a shot (three at Low quality). If several Dragons at once cost
	-- frames, move them with workspace:BulkMoveTo like WeaponMotion does.
	local low = Root:GetAttribute("Quality") == "Low"
	local fire = { kind = kind, look = LOOKS[kind], size = size, shooter = shooter, born = os.clock(), tail = {}, sparks = low and 0 or SPARKS }
	local count = low and 1 or TAIL
	if kind == "petal" then
		fire.shell = ball(GLINT, 0.15) -- the glint of light in the fold
		fire.core = petal(TINGE, 0)
		for i = 1, count do fire.tail[i] = petal(MID:Lerp(DEEP, (i - 1) / math.max(count - 1, 1)), 0.05 + 0.3 * i / count) end
		fire.sparks = low and 0 or PETALS
	elseif kind == "pixel" then
		fire.shell = block(MAGENTA, 0.35) -- the magenta edge round the white pixel
		fire.core = block(PIXEL, 0)
		for i = 1, count do fire.tail[i] = block(MAGENTA:Lerp(PLUM, (i - 1) / math.max(count - 1, 1)), 0) end
		fire.sparks = low and 0 or 4
	elseif kind == "laser" then
		fire.shell = rod(LASER, 0.3) -- the bright green edge round the white-hot middle
		fire.core = rod(HOT, 0)
		for i = 1, math.min(count, 2) do fire.tail[i] = rod(if i == 1 then LASER_MID else LASER_DEEP, 0.1) end
		fire.sparks = low and 0 or 3
	else
		fire.shell = ball(ORANGE, 0.35)
		fire.core = ball(WHITE_HOT, 0)
		for i = 1, count do fire.tail[i] = ball(YELLOW:Lerp(EMBER, i / count), 0.25 + 0.5 * i / count) end
	end
	fire.gap = if low then nil elseif Root:GetAttribute("Quality") == "Medium" then EMBER_GAP * 2 else EMBER_GAP
	return fire
end

-- Each frame: the shot's picture at the shot, its tail behind it along `look` (the way the shot is flying).
function FireShot.place(fire, position, look)
	local now = os.clock()
	local length = math.clamp(fire.size * 6, 2.5, 6)
	local grown = math.min(1, (now - fire.born) / 0.1) -- the tail grows out, so it never pokes back through the gun
	local count = #fire.tail
	if fire.kind == "petal" then
		local long = fire.size / petalWide -- as wide as the real shot
		local along = CFrame.lookAt(position, position + look)
		local angle = (now - fire.born) * TWIST
		fire.core.Size = petalUnit * long
		fire.core.CFrame = along * CFrame.Angles(0, 0, angle) * petalTurn
		fire.shell.Size = Vector3.one * fire.size * 0.34
		fire.shell.CFrame = CFrame.new(position)
		for i, b in fire.tail do
			local k = i / count
			b.Size = petalUnit * long * (0.8 - 0.4 * k)
			-- each follower a little behind in the twist, so the tail reads as a spiral of petals
			b.CFrame = (along - look * (length * k * grown)) * CFrame.Angles(0, 0, angle - 1.1 * k) * petalTurn
		end
	elseif fire.kind == "pixel" then
		local along = CFrame.lookAt(position, position + look) -- square to its flight line, never turning about it
		fire.along = along
		fire.core.Size, fire.core.CFrame = Vector3.one * fire.size * 0.74, along
		fire.shell.Size, fire.shell.CFrame = Vector3.one * fire.size, along
		for i, b in fire.tail do
			local k = i / count
			b.Size = Vector3.one * fire.size * (0.72 - 0.36 * k) -- smaller than the gaps between them: a dotted line
			b.CFrame = along - look * (length * k * grown)
		end
	elseif fire.kind == "laser" then
		-- Dashes on the flight line, nothing wobbling: the lead one four shots long, then a gap, a shorter one, a gap,
		-- a shorter one still. `length` is where the last one ends (the slivers are shed from there).
		local along = CFrame.lookAt(position, position + look) * ROD_TURN
		local w, lead = fire.size, fire.size * 4 * math.max(grown, 0.2)
		fire.way = look
		fire.core.Size, fire.core.CFrame = Vector3.new(lead, w * 0.5, w * 0.5), along - look * (lead / 2)
		fire.shell.Size, fire.shell.CFrame = Vector3.new(lead * 1.04, w, w), along - look * (lead / 2)
		local back = lead
		for i, b in fire.tail do
			local long = w * (2.6 - 0.8 * i) * grown
			back += w * 1.3 * grown -- a clear gap
			b.Size, b.CFrame = Vector3.new(math.max(long, 0.05), w * (0.85 - 0.2 * i), w * (0.85 - 0.2 * i)), along - look * (back + long / 2)
			back += long
		end
		length = back / math.max(grown, 0.01)
	else
		local d = fire.size * (0.92 + 0.16 * math.noise(now * 14, fire.born))
		fire.core.Size = Vector3.one * d * 0.7
		fire.core.CFrame = CFrame.new(position)
		fire.shell.Size = Vector3.one * d * 1.25
		fire.shell.CFrame = CFrame.new(position)
		for i, b in fire.tail do
			local k = i / count
			b.Size = Vector3.one * d * (1.05 - 0.7 * k)
			b.CFrame = CFrame.new(position - look * (length * k * grown))
		end
	end
	if fire.gap then -- specks: laid along the path the tail's end has flown since the last frame
		local tail = position - look * (length * grown)
		local flown = tail - (fire.shed or tail)
		local specks = math.floor(flown.Magnitude / fire.gap)
		if specks > 12 then -- a jump, not flight (a hitch, a homing shot's correction)
			fire.shed = tail
		else
			local root = fire.shooter
			local velocity = if root and root.Parent then root.AssemblyLinearVelocity else Vector3.zero
			for i = 1, specks do ember(fire.look, fire.shed + flown.Unit * (fire.gap * (i + rng:NextNumber(-0.4, 0.4))) + rng:NextUnitVector() * 0.4, velocity) end -- (loosely: not ruled dots)
			fire.shed = if specks > 0 then fire.shed + flown.Unit * (fire.gap * specks) else fire.shed or tail
		end
	end
	if not fire.flashed then
		fire.flashed = true
		local root = fire.shooter
		if root and root.Parent then
			local at = root.CFrame:PointToObjectSpace(position)
			if fire.kind == "petal" then -- petals shaken loose from the flower, not a burst of light
				scatter(if fire.sparks == 0 then 3 else PETALS, at, fire.size * 1.3, fire.size * 7, 0.16, { PAPER, MID }, root, root.CFrame:VectorToObjectSpace(look))
			elseif fire.kind == "pixel" then -- four squares jump out of the screen in a plus, and blink off
				steps(4, at, root.CFrame:ToObjectSpace(CFrame.lookAt(position, position + look)), fire.size * 0.4, fire.size * 1.1, 1, 0.1, root)
			elseif fire.kind ~= "laser" then -- (a laser's flash is the ray gun's own tip ball)
				table.insert(brief, { part = ball(fire.look.flash, 0.1), born = now, life = 0.1, size = fire.size * 2.2, root = root, at = at })
			end
		end
	end
end

-- The shot is over (it hit, or ran out of range): its picture goes, and sparks (or little petals) pop at `position`
-- if there is one.
function FireShot.release(fire, position)
	free(fire.core); free(fire.shell)
	for _, b in fire.tail do free(b) end
	if not position then return end
	if fire.kind == "pixel" then -- it breaks into four quarter-size squares that step outward once
		if fire.sparks > 0 then steps(4, position, fire.along or CFrame.new(position), fire.size * 0.5, fire.size * 1.2, 1, 0.14) end
		return
	elseif fire.kind == "laser" then
		local now = os.clock()
		for i = #struck, 1, -1 do -- it hit something just now and here: the needles are its end
			if now - struck[i].time > 0.3 then table.remove(struck, i) elseif (struck[i].at - position).Magnitude < 12 then return end
		end
		-- Out of range: the dash thins to a point, and three tiny sparks slide on ahead of it.
		local way = fire.way or Vector3.zAxis
		local turn = CFrame.lookAt(Vector3.zero, way) * ROD_TURN
		table.insert(brief, { part = rod(LASER, 0), born = now, life = 0.15, size = 1, unit = Vector3.new(fire.size * 3, fire.size * 0.6, fire.size * 0.6),
			at = position - way * (fire.size * 1.5), fly = way * (fire.size * 6), turn = turn })
		for i = 1, fire.sparks do
			table.insert(brief, { part = ball(if i == 2 then HOT else LASER, 0), born = now, life = 0.12 + 0.05 * i, size = fire.size * 0.22,
				at = position, fly = way * (fire.size * (14 + 10 * i)) })
		end
		return
	end
	for i = 1, fire.sparks do
		if fire.kind == "petal" then break end
		table.insert(brief, { part = ball(if i % 2 == 0 then YELLOW else ORANGE, 0), born = os.clock(), life = 0.25, size = fire.size * 0.45,
			at = position, fly = rng:NextUnitVector() * fire.size * 14 })
	end
	if fire.kind == "petal" and fire.sparks > 0 then scatter(fire.sparks, position, fire.size * 1.1, fire.size * 14, 0.25, { PAPER, MID }) end
end

return FireShot
