-- A Mythical's themed shot, for any skin whose gun says `shot` in config/skin-shapes.json. The same six beats, two looks:
-- fire (the Dragon; Alan's beats, 2026-12-09): (1) a flash of fire in the hatchling's mouth, (2) a small fireball the
-- size of the real shot, white-hot in the middle and orange outside, (3) a short flame tail thinning to nothing, (4) a
-- pop of sparks where it ends, (5) tiny black embers shed behind the fireball, carried forward at the firing plane's
-- speed (so they stay ahead of the mouths) and gone in a third of a second, (6) a small grey puff of smoke where a
-- fireball hits a plane or a wall (none when it only runs out of range).
-- petal (the Origami Crane; his yes to the beats, 2026-12-09): (1) the bloom's gold centre blinks, (2) one folded white
-- paper petal as wide as the real shot, point first, a gold bead of light in its fold, twisting about its flight line,
-- (3) three smaller petals close behind, each smaller and more see-through, pale blue at the end, (4) five little
-- petals burst and tumble where it ends, (5) tiny white paper flecks shed behind it, carried like the embers, (6) a
-- small puff of gold pollen where it hits a plane or a wall.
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
-- PALE_BLUE is stronger than it sounds: see-through over the town's warm colours a paler blue went grey (seen in Play).
local PAPER, PALE_BLUE, GOLD = Color3.fromRGB(250, 250, 255), Color3.fromRGB(80, 145, 255), Color3.fromRGB(255, 176, 40)
local TAIL, SPARKS = 3, 6
local PETALS = 5 -- little petals in the burst where a petal shot ends
local TWIST = 2 * 2 * math.pi -- the petal's twist about its flight line: two turns a second (Alan's to change)
local rng = Random.new()
local spare, sparePetals, brief = {}, {}, {} -- brief: flashes, sparks and burst petals, each living a fraction of a second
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
		speck = Color3.fromRGB(24, 20, 18), speckGlow = 0, speckSize = 1, -- black in any light
		puff = ColorSequence.new(Color3.fromRGB(70, 66, 62), Color3.fromRGB(150, 146, 140)), puffGlow = 0,
		puffFade = fades(0.45, 0.65, 0.5), puffRise = 5, puffSize = 1, -- smoke drifts up
	},
	petal = {
		flash = GOLD,
		-- White on the classroom's pale walls is faint (seen in Play): the flecks are bigger and lit, and with the gold
		-- bead they are what shows the shot's line at speed.
		speck = PAPER, speckGlow = 1, speckSize = 1.6,
		puff = ColorSequence.new(Color3.fromRGB(255, 200, 70), Color3.fromRGB(255, 234, 160)), puffGlow = 0.6,
		puffFade = fades(0.3, 0.6, 0.5), puffRise = 1, puffSize = 0.8, -- pollen hangs
	},
}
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

local function ball(color, transparency)
	local b = table.remove(spare)
	if not b then
		b = Instance.new("Part")
		b.Shape, b.Material = Enum.PartType.Ball, Enum.Material.Neon
		b.Anchored, b.CanCollide, b.CanQuery, b.CanTouch, b.CastShadow = true, false, false, false, false
		b.Parent = folder
	end
	b.Color, b.Transparency = color, transparency
	return b
end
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
	table.insert(if part:IsA("MeshPart") then sparePetals else spare, part)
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
		e.Color = ColorSequence.new(look.speck)
		e.LightEmission, e.LightInfluence = look.speckGlow, 0
		e.Lifetime, e.SpreadAngle, e.EmissionDirection = NumberRange.new(0.25, 0.4), Vector2.new(0.6, 0.6), Enum.NormalId.Front
		e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-240, 240)
		e.Acceleration = Vector3.new(0, -4, 0)
		e.Size = NumberSequence.new(EMBER_SIZE * look.speckSize, EMBER_SIZE * look.speckSize * 0.3)
		e.Transparency = fades(0, 0, 0.6)
		e.Parent = a
		a.Parent = workspace.Terrain
		look.specks[look.speckTurn] = a
	end
	local speed = velocity.Magnitude
	a.WorldCFrame = if speed > 1 then CFrame.lookAt(position, position + velocity) else CFrame.new(position)
	a.Embers.Speed = NumberRange.new(speed)
	a.Embers:Emit(1)
end

-- A small puff where a themed shot hit: grey smoke for fire, gold pollen for a petal. size: the shot's width in
-- studs. kind: the shot's look (what FireShot.themed gave).
function FireShot.smoke(position, size, kind)
	local look = LOOKS[kind]
	if not position or not look then return end
	look.puffTurn = look.puffTurn % 6 + 1
	local a = look.puffs[look.puffTurn]
	if not a then
		a = Instance.new("Attachment")
		a.Name = "FireShotSmoke"
		local e = Instance.new("ParticleEmitter")
		e.Name, e.Rate = "Smoke", 0
		e.Texture = "rbxasset://textures/particles/smoke_main.dds"
		e.Color, e.LightEmission = look.puff, look.puffGlow
		e.Lifetime, e.Speed, e.SpreadAngle = NumberRange.new(0.4, 0.55), NumberRange.new(0.5, 2), Vector2.new(180, 180)
		e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-60, 60)
		e.Acceleration, e.Drag = Vector3.new(0, look.puffRise, 0), 3
		e.Transparency = look.puffFade
		e.Parent = a
		a.Parent = workspace.Terrain
		look.puffs[look.puffTurn] = a
	end
	a.WorldPosition = position
	size *= look.puffSize
	a.Smoke.Size = NumberSequence.new(size * 0.8, size * 1.6) -- ends about one and a half shots wide
	a.Smoke:Emit(if Root:GetAttribute("Quality") == "Low" then 2 else 4)
end

local function start()
	if folder then return end
	folder = Instance.new("Folder")
	folder.Name, folder.Parent = "FireShots", workspace
	RunService.RenderStepped:Connect(function()
		local now = os.clock()
		emberBudget = EMBER_POOL
		for i = #brief, 1, -1 do
			local q = brief[i]
			local k = (now - q.born) / q.life
			-- a flash stays in the gun of the plane that fired; it goes if that plane does
			local at = if q.root then (q.root.Parent and q.root.CFrame:PointToWorldSpace(q.at)) else q.at + q.fly * (now - q.born)
			if k >= 1 or not at then
				free(q.part); brief[i] = brief[#brief]; brief[#brief] = nil
			else
				q.part.Size = (q.unit or Vector3.one) * q.size * (if q.root then 0.6 + 0.4 * k else 1 - 0.6 * k)
				q.part.Transparency = if q.root then 0.1 + 0.9 * k else k
				q.part.CFrame = if q.tumble then CFrame.new(at) * CFrame.fromAxisAngle(q.tumble, (now - q.born) * 22) else CFrame.new(at)
			end
		end
	end)
end

-- Does this plane's skin draw its own shot? Its look ("fire", "petal") or nil.
function FireShot.themed(plane): string?
	local skin = plane and plane:GetAttribute("Skin")
	local shape = skin and Shapes[skin]
	local kind = shape and shape.gun and shape.gun.shot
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
		fire.shell = ball(GOLD, 0) -- the bead of light in the fold
		fire.core = petal(PAPER, 0)
		for i = 1, count do fire.tail[i] = petal(PAPER:Lerp(PALE_BLUE, i / count), 0.1 + 0.4 * i / count) end
		fire.sparks = low and 0 or PETALS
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
		fire.shell.Size = Vector3.one * fire.size * 0.6
		fire.shell.CFrame = CFrame.new(position)
		for i, b in fire.tail do
			local k = i / count
			b.Size = petalUnit * long * (0.8 - 0.4 * k)
			-- each follower a little behind in the twist, so the tail reads as a spiral of petals
			b.CFrame = (along - look * (length * k * grown)) * CFrame.Angles(0, 0, angle - 1.1 * k) * petalTurn
		end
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
			table.insert(brief, { part = ball(fire.look.flash, 0.1), born = now, life = 0.1, size = fire.size * 2.2, root = root,
				at = root.CFrame:PointToObjectSpace(position) })
		end
	end
end

-- The shot is over (it hit, or ran out of range): its picture goes, and sparks (or little petals) pop at `position`
-- if there is one.
function FireShot.release(fire, position)
	free(fire.core); free(fire.shell)
	for _, b in fire.tail do free(b) end
	if not position then return end
	for i = 1, fire.sparks do
		local q = { born = os.clock(), life = 0.25, at = position, fly = rng:NextUnitVector() * fire.size * 14 }
		if fire.kind == "petal" then
			q.part, q.size, q.unit, q.tumble = petal(if i % 2 == 0 then PAPER else PAPER:Lerp(PALE_BLUE, 0.5), 0), fire.size * 1.1, petalUnit, rng:NextUnitVector()
		else
			q.part, q.size = ball(if i % 2 == 0 then YELLOW else ORANGE, 0), fire.size * 0.45
		end
		table.insert(brief, q)
	end
end

return FireShot
