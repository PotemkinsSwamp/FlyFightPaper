-- The cardboard blimp as this screen draws it (docs/systems/day-modes.md, "The blimp"; pictures .planning/blimp/4 and 5): in through the
-- window, round over the town, coming apart, and at the end a balloon let go. Only a look, worked out from the clock and from what DayView
-- says is left of it (BlimpBody has its way and its places; the server uses the same). Nothing exists and nothing runs on any other day.
-- The model is ReplicatedStorage.FlyFightPaper.Assets.BlimpParts, one MeshPart each at its place in the blimp's own space; without it plain
-- parts stand in, so the mode can be played before the upload.
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Body = require(Root.Shared.BlimpBody)
local Rules = require(Root.Shared.BlimpRules)
local Rooms = require(Root.Shared.Rooms)
local Audio = require(script.Parent.Audio)
local DayState = require(script.Parent.DayState)
local Light = require(script.Parent.LightMode)
local N = Rules.NUMBERS
local V = Vector3.new

local BlimpWorld = {}

local WEAPON = 46 -- studs long: a gun's weapon, the plane's own model made bigger. ponytail: by eye from picture 5; set it in Play
local WEAPON_UP = 4 -- studs over the axle it tilts about
local PAN, TILT = math.rad(80), math.rad(40) -- how far a mount turns each way
local TURN = math.rad(70) -- a second: a plane close by outflies it
local LOOK_EVERY = 0.2 -- seconds between looks for a plane to turn to
local SPIN, SPIN_BROKEN = 14, 4 -- turns of a propeller, radians a second: whole, nearly broken
local GRAVITY, FALL_MOST = 45, 95 -- cardboard comes down slower than a stone
local LIES = 1.5 -- seconds a fallen part lies in the town before it is gone
local SHAKE = 1.6 -- studs: the balloon, badly torn
local LOOSE, HANGS = 0.66, 0.33 -- a plate with this share left has come loose, and hangs by its tape
local SMOKES = 0.5 -- a gun or motor with this share left smokes
local HOLES, HOLES_LOW = 9, 3 -- torn holes a plate shows at most
local KICK = 9 -- studs a gun jumps back as it fires
local WHIZZ = 9 -- seconds the balloon whizzes round the room; then the skin drops
local ROUND = 330 -- studs: how wide it whizzes
local DROP = 3 -- seconds the skin takes to come down
local TOWER = V(0, 512, 0) -- where the skin comes to lie: over the bell tower's tip (529 studs up)
local SWIRL = "rbxassetid://85637394548007" -- the fans' wind (FanWind)

-- What stands in for a part of the model: size, its place, colour, and egg-shaped or not.
local KRAFT, DARK, GREY = Color3.fromRGB(186, 135, 86), Color3.fromRGB(150, 104, 64), Color3.fromRGB(120, 124, 130)
local BLUE, RED, PURPLE = Color3.fromRGB(40, 90, 210), Color3.fromRGB(205, 45, 45), Color3.fromRGB(150, 40, 190)
local WOOD, TAPE = Color3.fromRGB(214, 165, 92), Color3.fromRGB(226, 205, 160)
local STAND_IN = {
	shell = { V(128, 130, 372), CFrame.new(0, 1, -13), KRAFT, true }, balloon = { V(123, 126, 366), CFrame.new(0, 1, -13), PURPLE, true },
	burst = { V(85, 6, 240), CFrame.identity, PURPLE }, fins = { V(4, 143, 60), CFrame.new(0, 24, 160), KRAFT },
	motor = { V(24, 24, 60), CFrame.new(0, 48, 168), GREY }, prop = { V(8, 52, 5), CFrame.new(0, 52, 200), WOOD },
	mountFoot = { V(46, 8, 52), CFrame.new(-75.3, -17, -108), DARK }, mountRoll = { V(23, 5.4, 21.5), CFrame.new(-80.3, -9.2, -108), TAPE },
	mountFork = { V(5, 16.5, 21.5), CFrame.new(-80.3, 0.9, -108), WOOD }, mountHolder = { V(13, 10, 15), CFrame.new(-80.3, 5, -108), BLUE },
}
for i = 1, N.plates do
	local at = Body.PLACES["plate" .. i].Position
	STAND_IN["plate" .. i] = { V(8, 58, 118), CFrame.new(at) * CFrame.Angles(0, 0, math.rad((at.X * at.Y > 0) and 45 or -45)), i == 2 and BLUE or i == 4 and RED or KRAFT }
end

local folder, loop, low, hinge
local fixed = {} -- { part, rel }: what only moves with the blimp
local plates, guns, props = {}, {}, {} -- by the part's name
local balloon, skin, skinTurn -- the balloon and, at the very end, the empty skin
local inside = {} -- the frame and the balloon: drawn once there is a hole to see them through
local falling = {} -- { parts, rels, cf, speed, turn, floor, gone }
local winds = {} -- { base, rel, emitter, plate or prop }
local gone = {} -- part -> it has come off, on this screen
local moving, places = {}, {}
local lost, loose, last, lookAt, frame = 0, 0, nil, 0, 0

local function move(part, cf) table.insert(moving, part); table.insert(places, cf) end

-- LAYING IT OUT --------------------------------------------------------------------------------------------------------------------------

local function dress(part, parent)
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow, part.Massless = true, false, false, false, false, true
	part.Parent = parent
	return part
end
-- A copy of one of the model's parts and its place in the blimp's space.
local function piece(name, parent)
	local models = Root:WaitForChild("Assets"):FindFirstChild("BlimpParts")
	local model = models and (models:FindFirstChild(name) or models:FindFirstChild((string.gsub(name, "^light_", "")))) -- (no lighter copy: the part itself)
	if model then
		local part = model:Clone()
		return dress(part, parent), model.CFrame
	end
	if string.sub(name, 1, 6) == "light_" then name = string.sub(name, 7) end
	local spec = STAND_IN[name]
	if not spec then return nil end -- (the frame: nothing stands in for it)
	local part = Instance.new("Part")
	part.Name, part.Size, part.Color, part.Material = name, spec[1], spec[3], Enum.Material.SmoothPlastic
	part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if spec[4] then Instance.new("SpecialMesh", part).MeshType = Enum.MeshType.Sphere end
	return dress(part, parent), spec[2]
end
local function fix(name, parent)
	local part, rel = piece(name, parent)
	if part then table.insert(fixed, { part = part, rel = rel }) end
	return part
end
-- Where a gun or propeller sits: the model's own attribute when it has one.
local function placeOf(name)
	local models = Root:WaitForChild("Assets"):FindFirstChild("BlimpParts")
	local own = models and models:GetAttribute(name)
	return typeof(own) == "CFrame" and own or Body.PLACES[name]
end

-- A gun: the mount (modelled at gun1) and the weapon on it. Four turning parts and a foot; low keeps the foot and the weapon's body.
local function newGun(i)
	local gun = { place = placeOf("gun" .. i), foot = {}, roll = {}, tilt = {}, pan = 0, up = 0, kick = 0, goPan = 0, goUp = 0, weapon = N.weapons[(i - 1) % #N.weapons + 1] }
	local first = placeOf("gun1")
	local function add(name, list)
		local part, rel = piece(name, folder)
		if part then table.insert(list, { part = part, rel = first:ToObjectSpace(rel) }) end
	end
	add("mountFoot", gun.foot)
	if not low then
		add("mountRoll", gun.roll);add("mountFork", gun.roll);add("mountHolder", gun.tilt)
	end
	local assets = Root:FindFirstChild("Assets")
	local pieces = assets and assets:FindFirstChild("AircraftPieces")
	local launcher = pieces and pieces:FindFirstChild("launcher_" .. gun.weapon.id)
	local least, most = V(1, 1, 1) * math.huge, V(1, 1, 1) * -math.huge
	local list = {}
	for _, model in launcher and launcher:GetChildren() or {} do
		if model:IsA("MeshPart") and (not low or model.Name == "body") then
			table.insert(list, model)
			local half = model.CFrame.Rotation:VectorToWorldSpace(model.Size) / 2
			half = V(math.abs(half.X), math.abs(half.Y), math.abs(half.Z)) -- (they are turned by quarter turns only)
			least, most = least:Min(model.Position - half), most:Max(model.Position + half)
		end
	end
	-- The weapon looks along its -Z, the gun along its -X.
	local seat = CFrame.new(0, Body.AXLE + WEAPON_UP, 0) * CFrame.Angles(0, math.pi / 2, 0)
	for _, model in list do
		local part = model:Clone()
		local scale = WEAPON / (most.Z - least.Z)
		part.Size = model.Size * scale
		table.insert(gun.tilt, { part = dress(part, folder), rel = seat * CFrame.new((model.Position - (least + most) / 2) * scale) * model.CFrame.Rotation })
	end
	return gun
end

local function newWind(rel, reach, rate)
	local base = Instance.new("Part")
	base.Name, base.Size, base.Transparency = "Wind", V(30, 30, 1), 1
	dress(base, folder)
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Rate, e.LightInfluence, e.Enabled = SWIRL, rate, 0.1, false
	e.EmissionDirection, e.Orientation = Enum.NormalId.Front, Enum.ParticleOrientation.VelocityParallel
	e.Speed, e.Lifetime = NumberRange.new(110, 140), NumberRange.new(reach / 140, reach / 110)
	e.Size = NumberSequence.new(12, 26)
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.25), NumberSequenceKeypoint.new(1, 1) })
	e.Parent = base
	local wind = { base = base, rel = rel, emitter = e }
	table.insert(winds, wind)
	return wind
end
local function clearWinds()
	for _, wind in winds do wind.base:Destroy() end
	table.clear(winds)
end

-- The edge a plate hangs from once it is loose: where, and which way it swings out.
function hinge(i)
	local at = Body.PLACES["plate" .. i].Position
	local out = V(at.X, at.Y, 0).Unit
	local up = V(-out.Y, out.X, 0) * (out.X >= 0 and 1 or -1)
	return { at = CFrame.new(at + up * 26), turn = -up.X * 26 * out.Y + up.Y * 26 * out.X > 0 and 1 or -1 }
end

local function build()
	low = Light.on()
	folder = Instance.new("Folder")
	folder.Name = "Blimp"
	local light = low and "light_" or ""
	fix(light .. "shell", folder)
	if not low then
		fix("fins", folder)
		inside[1] = fix("frame", nil)
	end
	local part, rel = piece("balloon", nil)
	balloon = { part = part, rel = rel, size = part.Size }
	table.insert(inside, part)
	for i = 1, N.plates do
		local plate, at = piece(light .. "plate" .. i, folder)
		plates["plate" .. i] = { part = plate, rel = at, hinge = hinge(i), open = 0, holes = 0 }
	end
	for i = 1, N.guns do guns["gun" .. i] = newGun(i) end
	local first = placeOf("prop1")
	for i = 1, 2 do
		local place = placeOf("prop" .. i)
		local motor, at = piece("motor", folder)
		table.insert(fixed, { part = motor, rel = place * first:ToObjectSpace(at) })
		local blades, on = piece("prop", folder)
		props["prop" .. i] = { part = blades, motor = motor, place = place, rel = first:ToObjectSpace(on), angle = i }
	end
	if not low then
		for i = 1, 2 do newWind(placeOf("prop" .. i) * CFrame.Angles(0, math.pi, 0), 300, 9).name = "prop" .. i end
	end
	folder.Parent = workspace
end

-- COMING APART ------------------------------------------------------------------------------------------------------------------------------

-- These parts leave the blimp together. Low: they are simply gone.
local function drop(list, out)
	if low then
		for _, each in list do each.part:Destroy() end
		return
	end
	local cf = list[1].part.CFrame
	local body = { parts = {}, rels = {}, cf = cf, speed = out * 22 + V(0, 8, 0), turn = V(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 3 }
	for i, each in list do body.parts[i], body.rels[i] = each.part, cf:ToObjectSpace(each.part.CFrame) end
	local params = RaycastParams.new()
	params.FilterType, params.RespectCanCollide, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, true, Rooms.solid()
	local hit = Rooms.raycast(cf.Position, V(0, -700, 0), params)
	body.floor = hit and hit.Position.Y + 4 or 4
	table.insert(falling, body)
end
local function fall(dt)
	for i = #falling, 1, -1 do
		local body = falling[i]
		if body.gone then
			body.gone -= dt
			if body.gone <= 0 then
				for _, part in body.parts do part:Destroy() end
				table.remove(falling, i)
			end
			continue
		end
		body.speed = V(body.speed.X, math.max(body.speed.Y - GRAVITY * dt, -FALL_MOST), body.speed.Z)
		local at = body.cf.Position + body.speed * dt
		if at.Y <= body.floor then at, body.gone = V(at.X, body.floor, at.Z), LIES end
		body.cf = CFrame.new(at) * CFrame.Angles(body.turn.X * dt, body.turn.Y * dt, body.turn.Z * dt) * body.cf.Rotation
		for k, part in body.parts do move(part, body.cf * body.rels[k]) end
	end
end

-- `quiet`: it was off before this screen drew it (joined late): no fall.
local function off(name, quiet)
	if gone[name] then return end
	gone[name] = true
	local list = {}
	if plates[name] then
		list[1] = plates[name];plates[name] = nil
		for _, part in inside do part.Parent = folder end -- (a hole: now there is something to see behind it)
		local i = tonumber(string.sub(name, 6))
		local at = Body.PLACES[name].Position
		if not low then newWind(CFrame.lookAt(at, at + Body.jetWay(i)), 170, 14).jet = i end
	elseif guns[name] then
		for _, group in { guns[name].foot, guns[name].roll, guns[name].tilt } do table.move(group, 1, #group, #list + 1, list) end
		guns[name] = nil
	elseif props[name] then
		list[1] = props[name];props[name] = nil
		for i = #winds, 1, -1 do if winds[i].name == name then winds[i].base:Destroy();table.remove(winds, i) end end
	end
	if #list == 0 then return end
	if quiet then
		for _, each in list do each.part:Destroy() end
		return
	end
	local place = Body.PLACES[name].Position
	local hull = Body.pose(workspace:GetServerTimeNow() - last.startedAt, lost, loose)
	Audio.play("card_rip", hull * place, 1200)
	drop(list, hull:VectorToWorldSpace(place.Z > 190 and V(0, 0, 1) or V(math.sign(place.X), 0, 0)))
end

-- SHOT AT --------------------------------------------------------------------------------------------------------------------------------------

local HOLE, FLAP = Color3.fromRGB(66, 44, 28), Color3.fromRGB(205, 150, 95)
local function bit(size, cf, color, host)
	local part = Instance.new("Part")
	part.Size, part.Color, part.Material, part.CFrame = size, color, Enum.Material.SmoothPlastic, cf
	dress(part, folder)
	part.Anchored = false
	local weld = Instance.new("WeldConstraint")
	weld.Part0, weld.Part1, weld.Parent = host, part, part
	return part
end
local only = RaycastParams.new()
only.FilterType = Enum.RaycastFilterType.Include
-- A hole torn into the plate where the shot went in: dark, ragged, its cardboard bent out at the edge.
local function tear(plate, position, damage)
	if plate.holes >= (low and HOLES_LOW or HOLES) then return end
	local hull = Body.pose(workspace:GetServerTimeNow() - last.startedAt, lost, loose)
	local p = hull:PointToObjectSpace(position)
	local out = hull:VectorToWorldSpace(V(p.X, p.Y, 0).Unit)
	plate.part.CanQuery, only.FilterDescendantsInstances = true, { plate.part }
	local hit = workspace:Raycast(position + out * 30, -out * 60, only)
	plate.part.CanQuery = false
	if not hit then return end
	plate.holes += 1
	local wide = math.clamp(6 + damage / 4, 6, 14)
	local flat = CFrame.lookAt(hit.Position, hit.Position + hit.Normal) * CFrame.Angles(0, 0, math.random() * 6)
	for i = 0, low and 0 or 2 do
		bit(V(wide * (1 - i * 0.15), wide * (0.55 + i * 0.1), 0.5), flat * CFrame.Angles(0, 0, i * 1.05), HOLE, plate.part)
	end
	if low then return end
	for i = 0, 1 do
		bit(V(wide * 0.5, wide * 0.4, 0.3), flat * CFrame.Angles(0, 0, 0.5 + i * 2.6) * CFrame.new(0, wide * 0.42, -0.6) * CFrame.Angles(0.7, 0, 0), FLAP, plate.part)
	end
end

-- Somebody's shot landed on it (CombatEffects).
function BlimpWorld.hit(event)
	local plate = folder and plates[event.part]
	if plate then tear(plate, event.position, event.damage) end
end
-- Gun `slot` fired (CombatEffects).
function BlimpWorld.fired(slot)
	local gun = folder and guns["gun" .. slot]
	if gun then gun.kick = 1 end
end

-- A part worse than it was: a plate loses a piece and comes looser, a gun or a motor smokes.
local function worn(name, share)
	local plate, other = plates[name], guns[name] or props[name]
	if plate then
		local stage = share <= HANGS and 2 or share <= LOOSE and 1 or 0
		if stage > (plate.stage or 0) and not low then
			local chunk = Instance.new("Part")
			chunk.Size, chunk.Color, chunk.Material, chunk.CFrame = V(20, 13, 1), FLAP, Enum.Material.SmoothPlastic, plate.part.CFrame
			dress(chunk, folder)
			drop({ { part = chunk } }, (plate.part.Position - Body.pose(workspace:GetServerTimeNow() - last.startedAt, lost, loose).Position).Unit)
			Audio.play("card_tear1", plate.part.Position, 700)
		end
		plate.stage = stage
	elseif other and share <= SMOKES and not other.smoke and not low then
		local host = other.foot and other.foot[1].part or other.motor
		local smoke = Instance.new("ParticleEmitter")
		smoke.Texture, smoke.Color = "rbxasset://textures/particles/smoke_main.dds", ColorSequence.new(Color3.fromRGB(92, 88, 84))
		smoke.Lifetime, smoke.Speed, smoke.Rate = NumberRange.new(1.2, 2), NumberRange.new(14, 26), 7
		smoke.EmissionDirection, smoke.SpreadAngle = Enum.NormalId.Top, Vector2.new(25, 25)
		smoke.Size = NumberSequence.new(8, 26)
		smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1) })
		smoke.Parent = host
		other.smoke = smoke
	end
end

-- It bursts: the cardboard comes down, the balloon is off.
local function burst(quiet)
	if gone.balloon then return end
	gone.balloon = true
	if fixed[1] then Audio.still(fixed[1].part) end -- (the motors)
	clearWinds()
	for name in table.clone(plates) do off(name, quiet) end
	for name in table.clone(guns) do off(name, quiet) end
	for name in table.clone(props) do off(name, quiet) end
	for _, each in fixed do
		if quiet or not each.part.Parent then each.part:Destroy() else drop({ each }, Vector3.zero) end
	end
	table.clear(fixed);table.clear(inside)
	balloon.part.Parent = folder
end

-- EVERY FRAME ---------------------------------------------------------------------------------------------------------------------------------

-- Which way each gun should look: at the nearest plane in front of it that its weapon reaches, as the server picks them.
local function aim(hull)
	local planes = workspace.Planes:GetChildren()
	for _, gun in guns do
		local from, near, best = hull * gun.place * CFrame.new(0, Body.AXLE, 0), math.huge, nil
		for _, plane in planes do
			local body = plane:FindFirstChild("Root")
			if body and plane:GetAttribute("State") == "FLYING" then
				local way = from:PointToObjectSpace(body.Position)
				local far = way.Magnitude
				if way.X < 0 and far < near and far <= gun.weapon.to then near, best = far, way end
			end
		end
		gun.goPan = best and math.clamp(math.atan2(best.Z, -best.X), -PAN, PAN) or 0
		gun.goUp = best and math.clamp(math.atan2(best.Y, math.sqrt(best.X * best.X + best.Z * best.Z)), -TILT, TILT) or 0
	end
end
local AXLE, UNDER = CFrame.new(0, Body.AXLE, 0), CFrame.new(0, -Body.AXLE, 0)

-- The balloon let go: where it is and how much air is left, `since` seconds after the bang. By the clock, so every screen sees the same.
local function whizz(from, since)
	local share = math.clamp(since / WHIZZ, 0, 1)
	local middle = from.Position:Lerp(TOWER + V(0, 40, 0), share * share)
	local wide = ROUND * math.sin(math.pi * share) * (1 - share * 0.5)
	local turn = since * 2.6 + math.sin(since * 1.9) * 1.2
	local at = middle + V(math.cos(turn) * wide, math.sin(since * 3.1) * 70 * math.sin(math.pi * share), math.sin(turn) * wide)
	return V(math.clamp(at.X, -1250, 1250), math.clamp(at.Y, 330, 570), math.clamp(at.Z, -950, 950)), 1 - 0.7 * share
end

-- Where it is at `seconds` from the start: on its way, or flying off when it has won.
local function pose(seconds)
	if last.phase ~= "FIGHT" and not last.burstAt then return Body.wonPose(math.max(seconds - N.endAt, 0), lost, loose), true end
	return Body.pose(seconds, lost, loose)
end
-- For the film of its win (BlimpWins): where it is now, and its motors' loudness (0 to 1; quieter with each propeller gone).
function BlimpWorld.place() return folder and pose(workspace:GetServerTimeNow() - last.startedAt) end
function BlimpWorld.motor(level)
	local tail = folder and not gone.balloon and fixed[1] and fixed[1].part
	if tail then Audio.blimpMotor(tail, level * ((props.prop1 and 0.5 or 0) + (props.prop2 and 0.5 or 0))) end
end

local function step(dt)
	frame += 1
	local seconds = workspace:GetServerTimeNow() - last.startedAt
	lost, loose = Body.follow(lost, last.lost, dt), Body.follow(loose, Body.loose(last.health.balloon or 1), dt)
	table.clear(moving);table.clear(places)
	fall(dt)
	if gone.balloon then
		local since = seconds - last.burstAt
		if since < WHIZZ then
			local from = Body.pose(last.burstAt, lost, loose)
			local at, air = whizz(from, since)
			local ahead = whizz(from, since + 0.05)
			balloon.part.Size = balloon.size * air
			move(balloon.part, CFrame.lookAt(at, (ahead - at).Magnitude > 0.01 and ahead or at + V(0, -1, 0.01)) * CFrame.Angles(0, 0, since * 5) * balloon.rel.Rotation)
		elseif not skin then
			balloon.part:Destroy()
			local part, rel = piece("burst", folder)
			skin, skinTurn = part, rel.Rotation
		end
		if skin then
			local down = math.clamp((since - WHIZZ) / DROP, 0, 1)
			move(skin, CFrame.new(TOWER + V(0, 40 * (1 - down * down), 0)) * CFrame.Angles(0, 0.4 + (1 - down) * 2, 0.15 * math.sin(down * 9) * (1 - down)) * skinTurn)
		end
	elseif not low or frame % 2 == 0 or last.phase ~= "FIGHT" then -- (a slow device moves it every second frame: it drifts 12 studs a second)
		if low and last.phase == "FIGHT" then dt *= 2 end
		local hull = pose(seconds)
		if seconds >= lookAt or seconds < lookAt - 1 then lookAt = seconds + LOOK_EVERY;aim(hull) end
		for _, each in fixed do if each.part.Parent then move(each.part, hull * each.rel) end end
		for _, each in plates do
			-- Loose: it swings out from its upper edge; hanging, it flaps.
			local goal = each.stage == 2 and 0.42 + 0.1 * math.sin(seconds * 4 + each.rel.Z) or each.stage == 1 and 0.14 or 0
			each.open += (goal - each.open) * math.min(1, dt * 5)
			move(each.part, each.open < 0.001 and hull * each.rel
				or hull * each.hinge.at * CFrame.Angles(0, 0, each.hinge.turn * each.open) * each.hinge.at:ToObjectSpace(each.rel))
		end
		if balloon.part.Parent then
			local shake = loose > 0 and CFrame.new(math.sin(seconds * 31) * SHAKE * loose, math.sin(seconds * 37 + 1) * SHAKE * loose, math.sin(seconds * 29 + 2) * SHAKE * loose) or CFrame.identity
			move(balloon.part, hull * shake * balloon.rel)
		end
		for _, gun in guns do
			gun.pan += math.clamp(gun.goPan - gun.pan, -TURN * dt, TURN * dt)
			gun.up += math.clamp(gun.goUp - gun.up, -TURN * dt, TURN * dt)
			local base = hull * gun.place
			local turned = base * CFrame.Angles(0, gun.pan, 0)
			gun.kick = math.max(0, gun.kick - dt * 4)
			local tilted = turned * AXLE * CFrame.Angles(0, 0, -gun.up) * CFrame.new(KICK * gun.kick, 0, 0) * UNDER
			for _, each in gun.foot do move(each.part, base * each.rel) end
			for _, each in gun.roll do move(each.part, turned * each.rel) end
			for _, each in gun.tilt do move(each.part, tilted * each.rel) end
		end
		for name, prop in props do
			prop.angle = (prop.angle + dt * (SPIN_BROKEN + (SPIN - SPIN_BROKEN) * (last.health[name] or 1))) % (2 * math.pi)
			move(prop.part, hull * prop.place * CFrame.Angles(0, 0, prop.angle) * prop.rel)
		end
		for _, wind in winds do
			move(wind.base, hull * wind.rel)
			local on = wind.jet == nil or Body.jet(wind.jet, seconds)
			if wind.emitter.Enabled ~= on then wind.emitter.Enabled = on end
		end
	end
	if #moving > 0 then workspace:BulkMoveTo(moving, places, Enum.BulkMoveMode.FireCFrameChanged) end
end

-- ON AND OFF -----------------------------------------------------------------------------------------------------------------------------------

local function stop()
	if not folder then return end
	loop:Disconnect()
	folder:Destroy()
	for _, part in inside do part:Destroy() end -- (not under `folder` while there is no hole)
	if balloon then balloon.part:Destroy() end
	for _, list in { fixed, plates, guns, props, inside, falling, winds, gone, moving, places } do table.clear(list) end
	folder, loop, balloon, skin, last = nil, nil, nil, nil, nil
end

local function hear()
	local view = DayState.view
	if not view or view.mode ~= "BLIMP" then return stop() end
	if folder and (low ~= Light.on() or math.abs(view.startedAt - last.startedAt) > 60) then stop() end -- (light mode came or went; another match)
	local new = not folder
	last = view
	if new then
		build()
		lost, loose, lookAt = view.lost, Body.loose(view.health.balloon or 1), 0
	end
	for part, share in view.health do
		if share <= 0 and part ~= "balloon" then off(part, new) elseif part ~= "balloon" then worn(part, share) end
	end
	if view.burstAt and (view.phase == "BURST" or view.phase == "OVER") then burst(new) end -- (not when it has won)
	if new then loop = RunService.RenderStepped:Connect(step) end
end

function BlimpWorld.start()
	DayState.changed.Event:Connect(hear)
	hear()
end

return BlimpWorld
