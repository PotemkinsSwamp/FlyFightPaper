-- The Dragon's themed shot (Alan's four beats, 2026-12-09), for any skin whose gun says shot = "fire" in
-- config/skin-shapes.json: (1) a flash of fire in the hatchling's mouth, (2) a small fireball the size of the real
-- shot, white-hot in the middle and orange outside, (3) a short flame tail thinning to nothing, (4) a pop of sparks
-- where it ends. All 3D glowing shapes, on this screen only. The shot itself (path, speed, damage, hits) stays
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
local folder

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

local function start()
	if folder then return end
	folder = Instance.new("Folder")
	folder.Name, folder.Parent = "FireShots", workspace
	RunService.RenderStepped:Connect(function()
		local now = os.clock()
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
