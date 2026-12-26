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
-- laser (the UFO; Alan's second version, 2026-12-09, after the first one's dashes read as green paper pellets):
-- green and white-green only. (1) no flash of its own: a green orb sits on the ray gun's tip while it fires
-- (MythicalMotion), (2) a glowing green ball as wide as the real shot, white-green in the middle, one thin bright green
-- ring round it, square to its flight line and twice its width, (3) fainter rings left on its path, shrinking and
-- gone in a quarter second (about two in sight behind it: the ball alone is too fast to see), (4) out of range the
-- ball shrinks to nothing while its ring widens and fades, (5) on a hit a green ball swells to three shots wide in a
-- tenth of a second with a ring spreading from it, then snaps back to a point: a third of a second in all, (6) no
-- specks. The ring is the Beam Rings trail's own model.
-- shard (the Crystal Jet; Alan's yes to six beats, 2026-12-10): the jewel's blues and cyan only. (1, 2: the jewel's
-- face glows and flares: MythicalMotion.) (3) four or five thin crystal splinters flick outward from the face, no glow
-- ball, (4) one long flat-sided shard as wide as the real shot, point first, deep blue and a little see-through with a
-- cyan-lit core inside, slowly rolling, (5) short thin cyan glints on its path that fade fast, no chips or dust (those
-- are its trail's), (6) on a hit it shatters into five or six angular pieces gone in a third of a second; out of
-- range it cracks in two and fades. The shard is the Shard Dust trail's chip model, drawn long and thin.
-- wisp (the Phantom; Alan's yes to six beats, 2026-12-10): the lantern flame's greens running to the shroud's teal.
-- (1, 2: the lantern's flame flickers and flares: MythicalMotion.) (3) a small lick of green flame out of the front
-- pane, (4) a spirit wisp: a small flame head, pale in the middle, and a thin tail that wavers side to side, no face,
-- (5) a few tiny green embers that drift up and fade in a third of a second, no smoke (that is its trail's), (6) on a
-- hit green plasma is left on the spot, spreading and fading, with a quick curl of green flame rising from it (no
-- paper shreds); out of range it thins out and fades. The wisp is the Spirit
-- Wake trail's own model.
-- old (the Noob Blade; Alan's yes to the table of ten, 2026-12-11): old Roblox, a look a weapon, each the real tool's
-- own shot as its script makes it (read from Classic Brickbattle Weapons 17145671024): plain plastic parts, no flash,
-- sparks or specks. See OLD below. The Pencil's rocket ends in Roblox's own Explosion (the old round one).
-- The fire and the petals are 3D shapes; the specks and puffs are particles (Roblox's own, as the Eraser's smoke is).
-- On this screen only. The shot itself (path, speed, damage, hits) stays CombatEffects' and the server's: this only
-- draws over it. ponytail: the file keeps its first name; both looks live here because they share every beat.
local RunService = game:GetService("RunService")
local AssetService = game:GetService("AssetService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Generated = Root:WaitForChild("Generated")
local Shapes = require(Generated:WaitForChild("SkinShapes")).shapes
local InView = require(Root:WaitForChild("Shared"):WaitForChild("InView"))

local FireShot = {}
local spares = require(script.Parent.EffectSpares).new()
local FAR = CFrame.new(0, 1e5, 0)
local WHITE_HOT, YELLOW = Color3.fromRGB(255, 250, 225), Color3.fromRGB(255, 214, 90)
local ORANGE, EMBER = Color3.fromRGB(255, 140, 40), Color3.fromRGB(235, 80, 20)
-- The Crane's own paper: white print on indigo. TINGE is the lead petal, MID and DEEP the ones behind it (strong
-- blues: see-through over the town's warm colours a pale blue went grey, seen in Play); GLINT is the light in the fold.
local PAPER, TINGE = Color3.fromRGB(250, 250, 255), Color3.fromRGB(206, 224, 255)
local MID, DEEP, GLINT = Color3.fromRGB(96, 142, 245), Color3.fromRGB(44, 78, 200), Color3.fromRGB(170, 210, 255)
-- The Pixel Invader's shot colours, off its gun cube's own picture: the screen's pink-white, its magenta, a deeper one.
local PIXEL, MAGENTA, PLUM = Color3.fromRGB(255, 235, 249), Color3.fromRGB(255, 30, 196), Color3.fromRGB(176, 0, 150)
-- The UFO's laser: its white-green middle, its lights' green.
local HOT, LASER = Color3.fromRGB(225, 255, 232), Color3.fromRGB(40, 255, 120)
-- The Crystal Jet's shard, off its jewel's own picture: its deep blue, the cyan light in it, a lighter blue for its glints.
local SAPPHIRE, CYAN, SKY = Color3.fromRGB(30, 84, 245), Color3.fromRGB(40, 240, 255), Color3.fromRGB(70, 150, 255)
-- The Phantom's wisp, off its lantern's flame: the pale middle, the flame's green, the shroud's teal at the tail's end.
local GHOST, SPIRIT, TEAL, LIME = Color3.fromRGB(236, 255, 205), Color3.fromRGB(96, 240, 76), Color3.fromRGB(22, 150, 124), Color3.fromRGB(150, 255, 110)
local SHARD_THIN = 0.3 -- the shard's width as a share of its length (Alan's to change)
local SHARD_ROLL = 2.5 -- its roll about its flight line, radians a second: slow enough to see a face catch the light
local WAVER, WAVER_BEATS, WAVER_SWING = 0.55, 16, 0.22 -- the wisp: how far its thread's end swings (in shot widths), how fast (radians a second), how far its body swings from its head (radians)
local RING_TURN = CFrame.Angles(math.pi / 2, 0, 0) -- the ring's hole is along its own Y: this lays it along a CFrame's front
local RING_THIN = 0.06 -- the ring's depth along the flight line, as a share of its width (Alan's to change)
local TAIL, SPARKS = 3, 6
local PETALS = 5 -- little petals in the flick at the flower and in the burst where a petal shot ends
local TWIST = 2 * 2 * math.pi -- the petal's twist about its flight line: two turns a second (Alan's to change)
local rng = Random.new()
local spare, sparePetals, spareBlocks, spareRings, spareShards, spareWisps, brief = {}, {}, {}, {}, {}, {}, {} -- brief: flashes, sparks and burst petals, each living a fraction of a second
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
	laser = {}, -- no specks: it leaves rings
	-- Glints: thin slivers of cyan and blue, gone in a sixth of a second (light off a facet, not dust). lit: how much
	-- they glow; at full glow they went white over the town's warm colours (seen in Play), and so did the wisp's embers.
	shard = { speck = { CYAN, SKY }, speckSize = 1.6, speckSquash = 2.5, lit = 0.25, life = NumberRange.new(0.12, 0.18) },
	-- Tiny green embers that drift up; where it hits, a curl of green flame that rises.
	wisp = {
		speck = { SPIRIT, LIME }, speckSize = 0.9, speckSquash = 0, lit = 0.25, rise = 7,
		puff = ColorSequence.new(GHOST, SPIRIT), puffFade = fades(0.2, 0.5, 0.4), puffRise = 16, puffLit = 1,
	},
}
-- The Noob Blade's ten shots, by weapon. colors: BrickColor names, taken in turn. unit: a brick's size in shot widths
-- (none: a ball, `wide` shot widths across); a long one (z over 2) flies front first and grows out of the gun.
-- Paper Pellet: the tube's balls, in the tube's order. Popper: tiny bricks off the trowel, tumbling. Staple: the red
-- Hyperlaser's bolt, short. Thumbtack: the Slingshot's grey pellet. Spitball: a paintball in the Paintball Gun's own
-- seven colours; where it hits it leaves that gun's flat splat. Rubber Band: flat plates, spinning. Paperclip: one long
-- thin blue bolt. Crayon: the Superball. Eraser and Pencil: the Rocket Launcher's bright blue 1 x 1 x 4 rocket, small
-- and big; the Pencil's ends in an Explosion. Sizes past the real things' are Claude's, Alan's to change.
local V = Vector3.new
local OLD = {
	pellet = { colors = { "Bright yellow", "Bright red", "Bright blue", "Bright green" } },
	popper = { colors = { "Bright red", "Bright yellow", "Bright blue", "Bright green", "White" }, unit = V(0.75, 0.75, 0.75), tumble = 14 },
	staple = { colors = { "Really red" }, unit = V(0.4, 0.4, 5), neon = true },
	thumbtack = { colors = { "Grey" }, wide = 0.9 },
	spitball = { colors = { "Light blue", "Br. yellowish green", "Bright red", "Bright yellow", "Bright blue", "Br. yellowish orange", "Bright violet" }, splat = true },
	rubber = { colors = { "Bright red", "Bright blue", "Bright green", "White" }, unit = V(1.6, 0.25, 1.6), spin = 20 },
	paperclip = { colors = { "Toothpaste" }, unit = V(0.3, 0.3, 24), neon = true },
	crayon = { colors = { "Bright red" }, shine = 0.2 },
	eraser = { colors = { "Bright blue" }, unit = V(0.6, 0.6, 2.4) },
	pencil = { colors = { "Bright blue" }, unit = V(0.85, 0.85, 3.4), boom = true },
}
for weapon, old in OLD do LOOKS["old_" .. weapon] = { old = old } end
local struck = {} -- where laser hits were just drawn: { at, time }, so a ball that hit does not also fade out there
for _, look in LOOKS do look.specks, look.speckTurn, look.puffs, look.puffTurn = {}, 0, {}, 0 end

-- The folded petal is the trails' own uploaded piece (config/trails.json meshes.petal): nothing new to upload.
-- petalUnit: its box when its long side is 1 stud; petalWide: its width as a share of its length; petalTurn: turns the
-- model so its long side lies along the flight line. Until it has loaded, a petal shot is not drawn (the weapon's own
-- shot shows instead).
-- The laser's ring is the Beam Rings trail's (meshes.beam_ring), the same way.
-- The shard is the Shard Dust trail's chip (meshes.crystal_chip), drawn SHARD_THIN as wide as it is long, its pointed
-- end first; untextured, so its colour is the part's own.
local petalTemplate, petalUnit, petalWide, petalTurn, ringTemplate
local shardTemplate, shardUnit, shardTurn
-- The wisp is the Spirit Wake trail's (meshes.spirit_wisp): a tadpole of a shape, its blunt head first, its curled
-- tail behind; lit green all over, so its outline is what reads.
local wispTemplate, wispUnit, wispWide, wispTurn
local PETAL_LEAD = 1 -- which end of the model's long side flies first: 1 or -1 (the narrow stem end leads)
local SHARD_LEAD = 1 -- the chip's pointed end
local WISP_LEAD = -1 -- the wisp's head (its tail curls at the other end)
local function loaded(mesh, name, material)
	local id = require(Generated:WaitForChild("Trails")).meshes[mesh]
	local ok, made = pcall(AssetService.CreateMeshPartAsync, AssetService, Content.fromUri("rbxassetid://" .. id), { CollisionFidelity = Enum.CollisionFidelity.Box })
	if not ok then warn("FireShot " .. mesh .. ": " .. tostring(made)); return nil end
	made.Name, made.Material = name, material
	made.Anchored, made.CanCollide, made.CanQuery, made.CanTouch, made.CastShadow = true, false, false, false, false
	return made
end
task.spawn(function() ringTemplate = loaded("beam_ring", "FireShotRing", Enum.Material.Neon) end)
-- A model flown long side first: its box when its long side is 1 stud, its width as a share of its length, and the
-- turn that lays its long side along the flight line (lead: which end flies first, 1 or -1).
local function lengthwise(mesh, name, material, lead)
	local made = loaded(mesh, name, material)
	if not made then return nil end
	local s = made.Size
	local sides = { s.X, s.Y, s.Z }
	table.sort(sides)
	local long = if sides[3] == s.X then Vector3.xAxis elseif sides[3] == s.Y then Vector3.yAxis else Vector3.zAxis
	local flat = if sides[1] == s.X then Vector3.xAxis elseif sides[1] == s.Y then Vector3.yAxis else Vector3.zAxis
	-- the leading end to the flight line (a CFrame's front is -Z), thin side up
	local back = long * -lead
	return made, s / sides[3], sides[2] / sides[3], CFrame.fromMatrix(Vector3.zero, flat:Cross(back), flat, back):Inverse(), long
end
task.spawn(function()
	local made, unit, wide, turn = lengthwise("petal", "FireShotPetal", Enum.Material.SmoothPlastic, PETAL_LEAD)
	if made then petalUnit, petalWide, petalTurn, petalTemplate = unit, wide, turn, made end
end)
task.spawn(function()
	local made, unit, wide, turn, long = lengthwise("crystal_chip", "FireShotShard", Enum.Material.SmoothPlastic, SHARD_LEAD)
	if not made then return end
	made.TextureID = "" -- (the chip's own picture is the trail's; the shard is one clear blue)
	-- squeezed across its length: its wider cross side SHARD_THIN of its length, its faces kept flat
	shardUnit = unit * (long + (Vector3.one - long) * (SHARD_THIN / wide))
	shardTurn, shardTemplate = turn, made
end)
task.spawn(function()
	local made, unit, wide, turn = lengthwise("spirit_wisp", "FireShotWisp", Enum.Material.Neon, WISP_LEAD)
	if made then wispUnit, wispWide, wispTurn, wispTemplate = unit, wide, turn, made end
end)

local function shaped(pool, shape, color, transparency, plastic, shine) -- plastic, shine: an old Roblox shot (else it glows)
	local b = spares:take(pool)
	if not b then
		b = Instance.new("Part")
		b.Shape = shape
		b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch, b.CastShadow = true, false, false, false, false
		b.Parent = folder
	end
	b.Color, b.Transparency = color, transparency
	b.Material, b.Reflectance = if plastic then Enum.Material.Plastic else Enum.Material.Neon, shine or 0
	return b
end
local function ball(...) return shaped(spare, Enum.PartType.Ball, ...) end
local function block(...) return shaped(spareBlocks, Enum.PartType.Block, ...) end
local function meshed(pool, template, color, transparency)
	local p = spares:take(pool)
	if not p then
		p = template:Clone()
		p.Parent = folder
	end
	p.Color, p.Transparency = color, transparency
	return p
end
local function petal(color, transparency) return meshed(sparePetals, petalTemplate, color, transparency) end
local function ring(color, transparency) return meshed(spareRings, ringTemplate, color, transparency) end
local function shard(color, transparency, lit) -- lit: the light inside it
	local p = meshed(spareShards, shardTemplate, color, transparency)
	p.Material = if lit then Enum.Material.Neon else Enum.Material.SmoothPlastic
	return p
end
local function wisp(color, transparency) return meshed(spareWisps, wispTemplate, color, transparency) end
local function free(part)
	part.CFrame = FAR
	table.insert(if part.Name == "FireShotRing" then spareRings elseif part.Name == "FireShotShard" then spareShards elseif part.Name == "FireShotWisp" then spareWisps
		elseif part:IsA("MeshPart") then sparePetals elseif part.Shape == Enum.PartType.Block then spareBlocks else spare, part)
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
		e.LightEmission, e.LightInfluence = look.lit or 0, 0
		e.Lifetime, e.SpreadAngle, e.EmissionDirection = look.life or NumberRange.new(0.25, 0.4), Vector2.new(0.6, 0.6), Enum.NormalId.Front
		e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-240, 240)
		e.Acceleration = Vector3.new(0, look.rise or -4, 0)
		e.Size = NumberSequence.new(EMBER_SIZE * look.speckSize, EMBER_SIZE * look.speckSize * 0.3)
		e.Squash = NumberSequence.new(look.speckSquash) -- over 0: a sliver, not a square
		e.Transparency = fades(0, 0, 0.6)
		if look.still then -- a pixel: upright, one size, there and then gone
			e.Rotation, e.RotSpeed, e.Acceleration = NumberRange.new(0), NumberRange.new(0), Vector3.zero
			e.Size, e.Transparency = NumberSequence.new(EMBER_SIZE * look.speckSize), fades(0, 0, 0.98)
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
-- frame), the burst where a shot ends, the bits where it hits. shards: crystal splinters in place of petals.
local function scatter(count, at, long, speed, life, colors, root, around, shards)
	for i = 1, count do
		local fly = rng:NextUnitVector()
		if around then -- a ring about the flight line, a little ahead of the flower's face
			local side = around:Cross(if math.abs(around.Y) < 0.9 then Vector3.yAxis else Vector3.xAxis).Unit
			local angle = (i + rng:NextNumber()) * 2 * math.pi / count
			fly = side * math.cos(angle) + around:Cross(side) * math.sin(angle) + around * 0.35
		end
		local color = colors[i % #colors + 1]
		table.insert(brief, { part = if shards then shard(color, 0.15) else petal(color, 0), born = os.clock(), life = life, size = long, unit = if shards then shardUnit else petalUnit,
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

-- A green ring left standing at `at`, square to `way`: `wide` across, reaching `grow` times that as it fades from
-- `faint` (how see-through it starts) to nothing over `life`.
local function hoop(at, way, wide, grow, faint, life)
	table.insert(brief, { part = ring(LASER, faint), born = os.clock(), life = life, size = wide, unit = Vector3.new(1, RING_THIN, 1),
		at = at, turn = CFrame.lookAt(Vector3.zero, way) * RING_TURN, grow = grow, faint = faint })
end

-- A small puff where a themed shot hit: grey smoke for fire, a scatter of blue and white petal bits for a petal, a
-- square ring stepping outward for a pixel (flat to the screen, so it reads as a square from anywhere); for a laser
-- a green ball that swells and snaps back to a point, a ring spreading from it (flat to the screen too).
-- size: the shot's width in studs. kind: the shot's look (what FireShot.themed gave). Returns true when the look
-- stands in for the game's own paper burst on a wall (the wisp: a spirit leaves plasma, not paper).
function FireShot.smoke(position, size, kind)
	local look = LOOKS[kind]
	if not position or not look then return end
	if look.old then
		if look.old.boom then -- Roblox's own old explosion: looks only (no push, no broken joints, no crater)
			local explosion = Instance.new("Explosion")
			explosion.BlastPressure, explosion.BlastRadius, explosion.DestroyJointRadiusPercent = 0, 0, 0
			explosion.ExplosionType, explosion.Position = Enum.ExplosionType.NoCraters, position
			explosion.Parent = workspace
			task.delay(3, explosion.Destroy, explosion)
			require(script.Parent.Audio).play("old_boom", position)
		elseif look.old.splat then -- the Paintball Gun's flat splat (1 x 0.4 x 1 in its script), left where it hit for a moment
			start()
			local colors = look.old.colors
			table.insert(brief, { part = block(BrickColor.new(colors[rng:NextInteger(1, #colors)]).Color, 0, true), born = os.clock(), life = 1.2,
				size = size * 1.4, unit = V(1, 0.4, 1), at = position, grow = 1, hold = 0.7 })
		end
		return
	end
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
		if not ringTemplate then return end
		start()
		local now = os.clock()
		table.insert(brief, { part = ball(LASER, 0.3), born = now, life = 0.33, size = size, at = position, pulse = true, faint = 0.3 })
		if Root:GetAttribute("Quality") ~= "Low" then -- its white-green middle
			table.insert(brief, { part = ball(HOT, 0), born = now, life = 0.33, size = size * 0.55, at = position, pulse = true, faint = 0 })
		end
		hoop(position, workspace.CurrentCamera.CFrame.LookVector, size, 5, 0.1, 0.33)
		table.insert(struck, { at = position, time = now })
		return
	elseif kind == "shard" then -- it shatters: angular pieces fly out and are gone in a third of a second
		if not shardTemplate then return end
		start()
		scatter(if Root:GetAttribute("Quality") == "Low" then 3 else 6, position, size * 1.3, size * 9, 0.33, { SAPPHIRE, CYAN, SAPPHIRE }, nil, nil, true)
		return
	elseif kind == "wisp" then
		-- Plasma left where it hit (Alan, on flying it: the wall hit showed the game's paper shreds; "it needs to look
		-- more like ... plasma left behind, because it's like you're shooting the soul of the plane"): a green glow that
		-- stays on the spot, spreads and fades over most of a second, its pale middle going first, small blobs of it
		-- drifting off and up. The curl of green flame below rises out of it.
		start()
		local now = os.clock()
		table.insert(brief, { part = ball(SPIRIT, 0.25), born = now, life = 0.9, size = size * 1.3, at = position, grow = 2.1, faint = 0.25 })
		table.insert(brief, { part = ball(LIME, 0.1), born = now, life = 0.45, size = size * 0.8, at = position, grow = 1.4, faint = 0.1 }) -- (its pale middle: the flame's palest green went white here, seen in Play)
		for i = 1, if Root:GetAttribute("Quality") == "Low" then 0 else 3 do
			table.insert(brief, { part = ball(if i == 1 then LIME else SPIRIT, 0.2), born = now, life = 0.6 + 0.1 * i, size = size * 0.55, at = position,
				fly = rng:NextUnitVector() * size * 1.6 + Vector3.new(0, size * 1.8, 0), faint = 0.2 })
		end
	end
	look.puffTurn = look.puffTurn % 6 + 1
	local a = look.puffs[look.puffTurn]
	if not a then
		a = Instance.new("Attachment")
		a.Name = "FireShotSmoke"
		local e = Instance.new("ParticleEmitter")
		e.Name, e.Rate = "Smoke", 0
		e.Texture = "rbxasset://textures/particles/smoke_main.dds"
		e.Color, e.LightEmission = look.puff, look.puffLit or 0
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
	return kind == "wisp" -- true: this look is the whole hit; the game's paper burst on a wall is not drawn with it
end

-- Every piece's move this frame, sent in one call by flush() (one call for all costs less than half of one each).
local moving, places = {}, {}
local function move(part, cf) table.insert(moving, part); table.insert(places, cf) end
function FireShot.flush()
	if #moving == 0 then return end
	workspace:BulkMoveTo(moving, places, Enum.BulkMoveMode.FireCFrameChanged)
	table.clear(moving); table.clear(places)
end

function start()
	if folder then return end
	folder = Instance.new("Folder")
	folder.Name, folder.Parent = "FireShots", workspace
	RunService.RenderStepped:Connect(function()
		local now = os.clock()
		spares:step(now)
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
				move(q.part, if q.root then q.root.CFrame * (CFrame.new(jumped) * q.turn) else CFrame.new(jumped) * q.turn)
			else
				-- pulse (a laser's hit): to three times its size in the first 0.3 of its life, then back to a point, faster
				-- and faster. grow: to that many times its size. Else a flash at the gun grows a little, a spark shrinks.
				local swell = if q.pulse then (if k < 0.3 then 1 + 2 * math.sin(k / 0.3 * math.pi / 2) else 3 * (1 - ((k - 0.3) / 0.7) ^ 2))
					elseif q.grow then 1 + (q.grow - 1) * k elseif q.root then 0.6 + 0.4 * k else 1 - 0.6 * k
				local faint = q.faint or 0
				q.part.Size = (q.unit or Vector3.one) * q.size * swell
				q.part.Transparency = if q.pulse then faint elseif q.root then 0.1 + 0.9 * k
					elseif q.hold then math.max(0, (k - q.hold) / (1 - q.hold)) -- (a splat: there, then fading)
					else faint + (1 - faint) * k
				move(q.part, if q.tumble then CFrame.new(at) * CFrame.fromAxisAngle(q.tumble, (now - q.born) * 22) else CFrame.new(at) * (q.turn or CFrame.identity))
			end
		end
	end)
end

-- Does this plane's skin draw its own shot? Its look ("fire", "petal", "pixel", "laser") or nil. A skin whose shot is
-- "old" (the Noob Blade) has a look a weapon, "old_pellet" and so on: nil when `weapon` (its id) is not given.
-- In Studio, the attribute DevShot on the game's root folder gives every plane that look: a shot can be flown before
-- its skin is in the game.
function FireShot.themed(plane, weapon): string?
	local skin = plane and plane:GetAttribute("Skin")
	local shape = skin and Shapes[skin]
	local kind = (plane and RunService:IsStudio() and Root:GetAttribute("DevShot")) or (shape and shape.gun and shape.gun.shot)
	if kind == "old" then kind = weapon and "old_" .. weapon end
	return if LOOKS[kind] then kind else nil
end

-- kind: the look (from FireShot.themed). size: the real shot's width in studs. shooter: the firing plane's Root (the
-- flash stays with it). Nil when the look's model has not loaded yet: the weapon's own shot is drawn.
function FireShot.new(kind, size, shooter)
	if (kind == "petal" and not petalTemplate) or (kind == "laser" and not ringTemplate) or (kind == "shard" and not shardTemplate) or (kind == "wisp" and not wispTemplate) then return nil end
	start()
	local low = Root:GetAttribute("Quality") == "Low"
	local fire = { kind = kind, look = LOOKS[kind], size = size, shooter = shooter, born = os.clock(), tail = {}, sparks = low and 0 or SPARKS }
	local count = low and 1 or TAIL
	local old = fire.look.old
	if old then -- one plain part; no flash at the gun, no sparks where it ends
		old.turn = (old.turn or 0) % #old.colors + 1
		local color = BrickColor.new(old.colors[old.turn]).Color
		fire.core = if old.unit then block(color, 0, not old.neon) else ball(color, 0, true, old.shine)
		fire.flashed, fire.sparks = true, 0
		return fire
	end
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
		fire.shell = ball(LASER, 0.3) -- the green glow round the white-green middle
		fire.core = ball(HOT, 0)
		fire.tail[1] = ring(LASER, 0) -- the ring round it
		-- Alan's to change: seconds between the rings it leaves on its path (each lasts a quarter second)
		fire.leave = if low then nil elseif Root:GetAttribute("Quality") == "Medium" then 0.25 else 0.125
	elseif kind == "shard" then
		fire.shell = shard(CYAN, 0, true) -- the light inside it
		fire.core = shard(SAPPHIRE, 0.2)
		fire.sparks = low and 0 or 2
	elseif kind == "wisp" then
		fire.shell = ball(GHOST, 0) -- the pale middle of its head
		fire.core = wisp(SPIRIT, 0.05)
		count = low and 0 or 3 -- a thread of small flames past its curled tail, running to the shroud's teal
		for i = 1, count do fire.tail[i] = ball(SPIRIT:Lerp(TEAL, i / count), 0.3 + 0.5 * i / count) end
		fire.sparks = 0
	else
		fire.shell = ball(ORANGE, 0.35)
		fire.core = ball(WHITE_HOT, 0)
		for i = 1, count do fire.tail[i] = ball(YELLOW:Lerp(EMBER, i / count), 0.25 + 0.5 * i / count) end
	end
	fire.gap = if low or kind == "laser" then nil elseif Root:GetAttribute("Quality") == "Medium" then EMBER_GAP * 2 else EMBER_GAP
	return fire
end

-- Each frame: the shot's picture at the shot, its tail behind it along `look` (the way the shot is flying).
function FireShot.place(fire, position, look)
	local now = os.clock()
	local length = math.clamp(fire.size * 6, 2.5, 6)
	local grown = math.min(1, (now - fire.born) / 0.1) -- the tail grows out, so it never pokes back through the gun
	local count = #fire.tail
	local old = fire.look.old
	-- A shot out of view sheds no specks, and its flicker holds (sized once, so it is never a stray size).
	InView.look()
	local seen = InView.sees(position, 20)
	local flicker = seen or not fire.sized
	fire.sized = true
	if old and old.unit then
		local unit, along = old.unit * fire.size, CFrame.lookAt(position, position + look)
		if old.unit.Z > 2 then -- a bolt or a rocket: its front at the shot, growing out so it never pokes back through the gun
			local long = math.max(unit.Z * grown, 0.05)
			fire.core.Size = V(unit.X, unit.Y, long)
			move(fire.core, along * CFrame.new(0, 0, long / 2))
		else -- a plate spins flat, a tiny brick tumbles
			local t = now - fire.born
			fire.core.Size = unit
			move(fire.core, along * (if old.spin then CFrame.Angles(0, t * old.spin, 0) else CFrame.fromAxisAngle(V(0.6, 0.64, 0.48), t * old.tumble)))
		end
	elseif old then
		fire.core.Size = Vector3.one * fire.size * (old.wide or 1)
		move(fire.core, CFrame.new(position))
	elseif fire.kind == "petal" then
		local long = fire.size / petalWide -- as wide as the real shot
		local along = CFrame.lookAt(position, position + look)
		local angle = (now - fire.born) * TWIST
		fire.core.Size = petalUnit * long
		move(fire.core, along * CFrame.Angles(0, 0, angle) * petalTurn)
		fire.shell.Size = Vector3.one * fire.size * 0.34
		move(fire.shell, CFrame.new(position))
		for i, b in fire.tail do
			local k = i / count
			b.Size = petalUnit * long * (0.8 - 0.4 * k)
			-- each follower a little behind in the twist, so the tail reads as a spiral of petals
			move(b, (along - look * (length * k * grown)) * CFrame.Angles(0, 0, angle - 1.1 * k) * petalTurn)
		end
	elseif fire.kind == "pixel" then
		local along = CFrame.lookAt(position, position + look) -- square to its flight line, never turning about it
		fire.along = along
		fire.core.Size = Vector3.one * fire.size * 0.74
		move(fire.core, along)
		fire.shell.Size = Vector3.one * fire.size
		move(fire.shell, along)
		for i, b in fire.tail do
			local k = i / count
			b.Size = Vector3.one * fire.size * (0.72 - 0.36 * k) -- smaller than the gaps between them: a dotted line
			move(b, along - look * (length * k * grown))
		end
	elseif fire.kind == "laser" then
		local w = fire.size
		fire.way = look
		fire.core.Size = Vector3.one * w * 0.6
		move(fire.core, CFrame.new(position))
		fire.shell.Size = Vector3.one * w
		move(fire.shell, CFrame.new(position))
		fire.tail[1].Size = Vector3.new(2 * w, 2 * w * RING_THIN, 2 * w)
		move(fire.tail[1], CFrame.lookAt(position, position + look) * RING_TURN)
		-- The rings it leaves: the first a moment after it left the gun, so none stands in the firing plane.
		if fire.leave and now - (fire.left or fire.born) >= fire.leave then
			fire.left = now
			hoop(position, look, 2 * w, 0.4, 0.5, 0.25)
		end
	elseif fire.kind == "shard" then
		local long = fire.size / SHARD_THIN -- as wide as the real shot
		local at = CFrame.lookAt(position, position + look) * CFrame.Angles(0, 0, (now - fire.born) * SHARD_ROLL) * shardTurn
		fire.core.Size = shardUnit * long
		move(fire.core, at)
		fire.shell.Size = shardUnit * long * 0.5
		move(fire.shell, at)
	elseif fire.kind == "wisp" then
		local long = fire.size / wispWide -- as wide as the real shot
		local beat = (now - fire.born) * WAVER_BEATS
		local along = CFrame.lookAt(position, position + look)
		-- its head leads at the shot; its body swings from the head, side to side
		if flicker then fire.core.Size = wispUnit * long * (0.94 + 0.12 * math.noise(now * 14, fire.born)) end
		move(fire.core, along * CFrame.Angles(0, math.sin(beat) * WAVER_SWING, 0) * CFrame.new(0, 0, long / 2) * wispTurn)
		fire.shell.Size = Vector3.one * fire.size * 0.42
		move(fire.shell, along * CFrame.new(0, 0, long * 0.22))
		for i, b in fire.tail do
			local k = i / count
			b.Size = Vector3.one * fire.size * (0.4 - 0.28 * k) -- thinning to a thread
			-- each a little later in the swing and swinging wider: the thread snakes behind the body
			move(b, along * CFrame.new(math.sin(beat - 0.9 - 1.2 * k) * WAVER * fire.size * (0.6 + k), 0, long * (0.95 + 0.5 * k * grown)))
		end
	else
		local d = fire.size * (0.92 + 0.16 * math.noise(now * 14, fire.born))
		if flicker then fire.core.Size = Vector3.one * d * 0.7 end
		move(fire.core, CFrame.new(position))
		if flicker then fire.shell.Size = Vector3.one * d * 1.25 end
		move(fire.shell, CFrame.new(position))
		for i, b in fire.tail do
			local k = i / count
			if flicker then b.Size = Vector3.one * d * (1.05 - 0.7 * k) end
			move(b, CFrame.new(position - look * (length * k * grown)))
		end
	end
	if not seen then fire.shed = nil -- (seen again, the specks start from where it is then)
	elseif fire.gap then -- specks: laid along the path the tail's end has flown since the last frame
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
			elseif fire.kind == "shard" then -- thin splinters flick outward from the jewel's face
				scatter(if fire.sparks == 0 then 3 else 5, at, fire.size * 1.5, fire.size * 7, 0.16, { CYAN, SAPPHIRE }, root, root.CFrame:VectorToObjectSpace(look), true)
			elseif fire.kind == "wisp" then -- a lick of flame out of the front pane: three small flames, the first thrown furthest
				local ahead = root.CFrame:VectorToObjectSpace(look)
				for i = 1, 3 do
					table.insert(brief, { part = ball(if i == 1 then GHOST else SPIRIT, 0.1), born = now, life = 0.14, size = fire.size * (0.5 + 0.25 * i), root = root,
						at = at, fly = ahead * (fire.size * (16 - 4 * i)) })
				end
			elseif fire.kind ~= "laser" then -- (a laser's flash is the orb on the ray gun's tip: MythicalMotion)
				table.insert(brief, { part = ball(fire.look.flash, 0.1), born = now, life = 0.1, size = fire.size * 2.2, root = root, at = at })
			end
		end
	end
end

-- The shot is over (it hit, or ran out of range): its picture goes, and sparks (or little petals) pop at `position`
-- if there is one.
function FireShot.release(fire, position)
	free(fire.core)
	if fire.look.old then return end -- an old Roblox shot is just gone (where it hit: FireShot.smoke)
	free(fire.shell)
	for _, b in fire.tail do free(b) end
	if not position then return end
	if fire.kind == "pixel" then -- it breaks into four quarter-size squares that step outward once
		if fire.sparks > 0 then steps(4, position, fire.along or CFrame.new(position), fire.size * 0.5, fire.size * 1.2, 1, 0.14) end
		return
	elseif fire.kind == "laser" then
		local now = os.clock()
		for i = #struck, 1, -1 do -- it hit something just now and here: the swelling ball is its end
			if now - struck[i].time > 0.3 then table.remove(struck, i) elseif (struck[i].at - position).Magnitude < 12 then return end
		end
		-- Out of range: the ball shrinks to nothing while its ring widens and fades.
		table.insert(brief, { part = ball(LASER, 0.3), born = now, life = 0.2, size = fire.size, at = position, grow = 0, faint = 0.3 })
		hoop(position, fire.way or Vector3.zAxis, fire.size * 2, 2.5, 0.2, 0.2)
		return
	elseif fire.kind == "shard" then -- it cracks in two and fades (on a hit FireShot.smoke shatters it besides)
		if fire.sparks > 0 then scatter(2, position, fire.size * 1.8, fire.size * 3, 0.3, { SAPPHIRE, CYAN }, nil, nil, true) end
		return
	elseif fire.kind == "wisp" then -- it thins out and fades
		table.insert(brief, { part = ball(SPIRIT, 0.3), born = os.clock(), life = 0.25, size = fire.size, at = position, faint = 0.3 })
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
