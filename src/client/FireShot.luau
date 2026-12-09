-- The Dragon's themed shot (Alan's four beats, 2026-12-09), for any skin whose gun says shot = "fire" in
-- config/skin-shapes.json: (1) a flash of fire in the hatchling's mouth, (2) a small fireball the size of the real
-- shot, white-hot in the middle and orange outside, (3) a short flame tail thinning to nothing, (4) a pop of sparks
-- where it ends. Added the same day, after he flew it: (5) tiny black embers shed behind the fireball, carried
-- forward at the firing plane's speed (so they stay ahead of the mouths) and gone in a third of a second, (6) a small grey puff of smoke where a fireball hits a plane or a
-- wall (none when it only runs out of range). The fire is 3D glowing shapes; the embers and smoke are particles
-- (Roblox's own, as the Eraser's smoke is). On this screen only. The shot itself (path, speed, damage, hits) stays
-- CombatEffects' and the server's: this only draws over it.
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Shapes = require(Root:WaitForChild("Generated"):WaitForChild("SkinShapes")).shapes

local FireShot = {}
local FAR = CFrame.new(0, 1e5, 0)
local WHITE_HOT, YELLOW = Color3.fromRGB(255, 250, 225), Color3.fromRGB(255, 214, 90)
local ORANGE, EMBER = Color3.fromRGB(255, 140, 40), Color3.fromRGB(235, 80, 20)
local TAIL, SPARKS = 3, 6
local rng = Random.new()
local spare, brief = {}, {} -- brief: mouth flashes and sparks, each living a fraction of a second
-- Alan's to change: a speck every EMBER_GAP studs of the fireball's path, EMBER_SIZE studs wide.
local EMBER_GAP, EMBER_SIZE, EMBER_POOL = 6, 0.16, 160
local embers, emberTurn, emberBudget = {}, 0, EMBER_POOL
local puffs, puffTurn = {}, 0 -- a few smoke emitters taken in turn, as CombatEffects' bursts are
local folder

local function fades(from, to, hold) -- a particle's see-through over its life
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, from), NumberSequenceKeypoint.new(hold, to), NumberSequenceKeypoint.new(1, 1) })
end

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
local function free(b) b.CFrame = FAR; table.insert(spare, b) end

-- One black speck at `position`. Roblox drops every particle an emitter is asked for in a frame at the one spot the
-- emitter is in when the frame is drawn, and a pellet flies 25 studs a frame: so a pool of emitters, each used once a
-- frame. ponytail: at most EMBER_POOL specks a frame over every fire shot; raise it if a sky full of Dragons thins out.
-- velocity: the firing plane's. A speck left standing in the air is overtaken by the plane that shed it within a
-- tenth of a second and then hangs behind it (Alan, flying it: "why can I see the weapons shooting starting from
-- behind and not coming from the hatchlings"), so each speck is thrown forward at the plane's own speed: it keeps its
-- place ahead of the mouth while it fades.
local function ember(position, velocity)
	if emberBudget <= 0 then return end
	emberBudget -= 1
	emberTurn = emberTurn % EMBER_POOL + 1
	local a = embers[emberTurn]
	if not a then
		a = Instance.new("Attachment")
		a.Name = "FireShotEmber"
		local e = Instance.new("ParticleEmitter")
		e.Name, e.Rate = "Embers", 0
		e.Texture = "rbxasset://textures/particles/SquareParticle.png"
		e.Color = ColorSequence.new(Color3.fromRGB(24, 20, 18))
		e.LightEmission, e.LightInfluence = 0, 0 -- black in any light
		e.Lifetime, e.SpreadAngle, e.EmissionDirection = NumberRange.new(0.25, 0.4), Vector2.new(0.6, 0.6), Enum.NormalId.Front
		e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-240, 240)
		e.Acceleration = Vector3.new(0, -4, 0)
		e.Size = NumberSequence.new(EMBER_SIZE, EMBER_SIZE * 0.3)
		e.Transparency = fades(0, 0, 0.6)
		e.Parent = a
		a.Parent = workspace.Terrain
		embers[emberTurn] = a
	end
	local speed = velocity.Magnitude
	a.WorldCFrame = if speed > 1 then CFrame.lookAt(position, position + velocity) else CFrame.new(position)
	a.Embers.Speed = NumberRange.new(speed)
	a.Embers:Emit(1)
end

-- A small grey puff where a fireball hit. size: the shot's width in studs.
function FireShot.smoke(position, size)
	if not position then return end
	puffTurn = puffTurn % 6 + 1
	local a = puffs[puffTurn]
	if not a then
		a = Instance.new("Attachment")
		a.Name = "FireShotSmoke"
		local e = Instance.new("ParticleEmitter")
		e.Name, e.Rate = "Smoke", 0
		e.Texture = "rbxasset://textures/particles/smoke_main.dds"
		e.Color = ColorSequence.new(Color3.fromRGB(70, 66, 62), Color3.fromRGB(150, 146, 140))
		e.LightEmission = 0
		e.Lifetime, e.Speed, e.SpreadAngle = NumberRange.new(0.4, 0.55), NumberRange.new(0.5, 2), Vector2.new(180, 180)
		e.Rotation, e.RotSpeed = NumberRange.new(0, 360), NumberRange.new(-60, 60)
		e.Acceleration, e.Drag = Vector3.new(0, 5, 0), 3 -- it drifts up
		e.Transparency = fades(0.45, 0.65, 0.5)
		e.Parent = a
		a.Parent = workspace.Terrain
		puffs[puffTurn] = a
	end
	a.WorldPosition = position
	a.Smoke.Size = NumberSequence.new(size * 0.8, size * 1.6) -- ends about one and a half fireballs wide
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
			-- a flash stays in the mouth of the plane that fired; it goes if that plane does
			local at = if q.root then (q.root.Parent and q.root.CFrame:PointToWorldSpace(q.at)) else q.at + q.fly * (now - q.born)
			if k >= 1 or not at then
				free(q.part); brief[i] = brief[#brief]; brief[#brief] = nil
			else
				q.part.Size = Vector3.one * q.size * (if q.root then 0.6 + 0.4 * k else 1 - 0.6 * k)
				q.part.Transparency = if q.root then 0.1 + 0.9 * k else k
				q.part.CFrame = CFrame.new(at)
			end
		end
	end)
end

-- Does this plane's skin shoot fire?
function FireShot.themed(plane)
	local skin = plane and plane:GetAttribute("Skin")
	local shape = skin and Shapes[skin]
	return shape ~= nil and shape.gun ~= nil and shape.gun.shot == "fire"
end

-- size: the real shot's width in studs. shooter: the firing plane's Root (the mouth flash stays with it).
function FireShot.new(size, shooter)
	start()
	-- ponytail: one CFrame write a part, five parts a shot (three at Low quality). If several Dragons at once cost
	-- frames, move them with workspace:BulkMoveTo like WeaponMotion does.
	local low = Root:GetAttribute("Quality") == "Low"
	local fire = { size = size, shooter = shooter, born = os.clock(), tail = {}, sparks = low and 0 or SPARKS }
	fire.shell = ball(ORANGE, 0.35)
	fire.core = ball(WHITE_HOT, 0)
	local count = low and 1 or TAIL
	for i = 1, count do fire.tail[i] = ball(YELLOW:Lerp(EMBER, i / count), 0.25 + 0.5 * i / count) end
	fire.gap = if low then nil elseif Root:GetAttribute("Quality") == "Medium" then EMBER_GAP * 2 else EMBER_GAP
	return fire
end

-- Each frame: the fireball at the shot, its tail behind it along `look` (the way the shot is flying).
function FireShot.place(fire, position, look)
	local now = os.clock()
	local d = fire.size * (0.92 + 0.16 * math.noise(now * 14, fire.born))
	fire.core.Size = Vector3.one * d * 0.7
	fire.core.CFrame = CFrame.new(position)
	fire.shell.Size = Vector3.one * d * 1.25
	fire.shell.CFrame = CFrame.new(position)
	local length = math.clamp(fire.size * 6, 2.5, 6)
	local grown = math.min(1, (now - fire.born) / 0.1) -- the tail grows out, so it never pokes back through the hatchling
	local count = #fire.tail
	for i, b in fire.tail do
		local k = i / count
		b.Size = Vector3.one * d * (1.05 - 0.7 * k)
		b.CFrame = CFrame.new(position - look * (length * k * grown))
	end
	if fire.gap then -- embers: laid along the path the tail's end has flown since the last frame
		local tail = position - look * (length * grown)
		local flown = tail - (fire.shed or tail)
		local count = math.floor(flown.Magnitude / fire.gap)
		if count > 12 then -- a jump, not flight (a hitch, a homing shot's correction)
			fire.shed = tail
		else
			local root = fire.shooter
			local velocity = if root and root.Parent then root.AssemblyLinearVelocity else Vector3.zero
			for i = 1, count do ember(fire.shed + flown.Unit * (fire.gap * (i + rng:NextNumber(-0.4, 0.4))) + rng:NextUnitVector() * 0.4, velocity) end -- (loosely: not ruled dots)
			fire.shed = if count > 0 then fire.shed + flown.Unit * (fire.gap * count) else fire.shed or tail
		end
	end
	if not fire.flashed then
		fire.flashed = true
		local root = fire.shooter
		if root and root.Parent then
			table.insert(brief, { part = ball(YELLOW, 0.1), born = now, life = 0.1, size = fire.size * 2.2, root = root,
				at = root.CFrame:PointToObjectSpace(position) })
		end
	end
end

-- The shot is over (it hit, or ran out of range): the fire goes, and sparks pop at `position` if there is one.
function FireShot.release(fire, position)
	free(fire.core); free(fire.shell)
	for _, b in fire.tail do free(b) end
	if not position then return end
	for i = 1, fire.sparks do
		table.insert(brief, { part = ball(if i % 2 == 0 then YELLOW else ORANGE, 0), born = os.clock(), life = 0.25,
			size = fire.size * 0.45, at = position, fly = rng:NextUnitVector() * fire.size * 14 })
	end
end

return FireShot
