-- The rebuilt boosters show their own boost tank (Alan 2026-12-06; numbers: Shared.BoosterSpin). The Propeller Booster's
-- propeller spins while its plane boosts, winds down to its resting pose and twirls backward on a top-up; its rubber band
-- is tight, medium or slack by how full the tank is. The Balloon Booster's balloon thins and shortens toward its top-back
-- point as the tank empties, its knot and clip riding up with its neck; near empty the limp balloon stands in, and a
-- top-up puffs it up. The Twin Bottle Rockets' soda sinks toward each bottle's bottom as the tank empties, the shoulder's
-- soda drawing back toward the body, and sloshes high on a top-up; when a boost starts both caps gush soda (plain balls
-- from a shared pool, riding with the plane, gone in half a second). Like WeaponMotion, the welded original stays put (it
-- is what shots and crashes meet) and is hidden on this client while a local copy is drawn moved; under a shape skin the
-- copy follows the skin's moved booster.
-- A booster at rest with a full tank has no copies showing and moves nothing.
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Spin = require(Root.Shared.BoosterSpin)
local Deaths = require(script.Parent.PlaneDeaths)

local SHOWN = { FLYING = true, TAKEOFF = true, LANDING = true }
local MOVES = { spin = true, band = true, tank = true, rider = true }
local Motion = {}
-- model -> { appearance, state, pieces = { piece }, spin = piece, band = piece, tank = piece, riders = { piece },
--            soda = { bottom, radius, inside, pieces = { piece } }, caps = the bottles' caps (a piece), gush = { ball } }
-- piece: { original, template, spare = the booster's Spare folder, id, copies = {} }; a tank also: limp, anchor, neckDrop;
-- a soda piece also: anchor (the point it sinks to), neck (the shoulder's piece)
local planes = {}
local folder
local FAR = CFrame.new(0, 1e5, 0) -- where resting gush balls wait (moving a part is cheaper than hiding it)
local SODA, FOAM = Color3.fromRGB(84, 196, 214), Color3.fromRGB(236, 250, 250)
local GUSH = { Spin.gushBalls(1), Spin.gushBalls(2) } -- the left cap's balls and the right cap's
local resting = { [true] = {}, [false] = {} } -- gush balls not in use, foam and soda

-- A gush ball: a plain part drawn as a ball that its mesh stretches (its Scale is the ball's size).
local function ball(foam)
	local part = table.remove(resting[foam])
	if part then return part end
	part = Instance.new("Part")
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	part.Size, part.Material, part.Color = Vector3.one, Enum.Material.SmoothPlastic, foam and FOAM or SODA
	part:SetAttribute("Foam", foam)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType, mesh.Parent = Enum.MeshType.Sphere, part
	part.CFrame, part.Parent = FAR, folder
	return part
end

local function rest(entry)
	for _, part in entry.gush or {} do
		part.CFrame = FAR
		table.insert(resting[part:GetAttribute("Foam")], part)
	end
	entry.gush = nil
end

local function drop(entry)
	rest(entry)
	for _, piece in entry.pieces do
		for _, copy in piece.copies do copy:Destroy() end
	end
end

local function track(model)
	local appearance = model:FindFirstChild("Appearance")
	local entry = planes[model]
	if entry and entry.appearance == appearance then return entry end
	if entry then drop(entry) end
	entry = { appearance = appearance, state = Spin.new(), pieces = {}, riders = {} }
	planes[model] = entry
	local library = Root.Assets:FindFirstChild("AircraftPieces")
	for _, part in appearance and library and appearance:GetChildren() or {} do
		local id = string.match(part.Name, "^Booster%-(boost_%a+)%-")
		local booster = id and library:FindFirstChild(id)
		local template = booster and booster:FindFirstChild(string.sub(part.Name, 9))
		local role = template and template:GetAttribute("Role")
		if template and string.match(part.Name, "%-caps$") and booster:GetAttribute("Soda") then entry.caps = { original = part, template = template } end
		if not MOVES[role] then continue end
		local piece = { original = part, template = template, spare = booster:FindFirstChild(id .. "-spare"), id = id, copies = {} }
		table.insert(entry.pieces, piece)
		local soda = role == "tank" and string.split(booster:GetAttribute("Soda") or "", ",")
		if soda and #soda == 4 then -- the bottles' four soda pieces
			entry.soda = entry.soda or { bottom = tonumber(soda[1]), radius = tonumber(soda[2]), inside = tonumber(soda[3]), pieces = {} }
			piece.neck = template:GetAttribute("Neck") ~= nil
			piece.anchor = Vector3.new(template.Position.X, entry.soda.bottom, piece.neck and tonumber(soda[4]) or template.Position.Z)
			table.insert(entry.soda.pieces, piece)
		elseif role == "rider" then table.insert(entry.riders, piece)
		else entry[role] = piece end
		if role == "tank" and entry.tank == piece then
			local x, y, z = string.match(booster:GetAttribute("Anchor") or "", "([^,]+),([^,]+),([^,]+)")
			piece.anchor, piece.neckDrop = x and Vector3.new(tonumber(x), tonumber(y), tonumber(z)), tonumber(booster:GetAttribute("NeckDrop"))
			for _, spare in piece.spare and piece.spare:GetChildren() or {} do
				if spare:GetAttribute("Role") == "limp" then piece.limp = spare end
			end
		end
	end
	if not (entry.spin and entry.band) then entry.spin, entry.band = nil, nil end
	if entry.tank and not (entry.tank.anchor and entry.tank.neckDrop and entry.tank.limp) then entry.tank = nil end
	return entry
end

-- Show `piece` moved by `relative` from where its still part sits (nil: the still part itself shows). `make` builds the
-- local copy named `key` from the still part. The still part: the skin's moved copy under a shape skin, else the original.
-- Hands back the copy it drew.
local function draw(entry, piece, key, relative, make, hidden, parts, frames)
	local still = entry.appearance:FindFirstChild("Skin" .. piece.original.Name) or piece.original
	for name, copy in piece.copies do
		if name ~= key or not relative then copy.LocalTransparencyModifier = 1 end
	end
	if not relative then
		-- Put back what this module hid, once the plane itself shows again (not mid-death or in the launch hand).
		if piece.hid and not hidden then piece.hid = false; still.LocalTransparencyModifier = 0 end
		return nil
	end
	-- A copy wears what its still part wore when it was made: a skin put on or taken off since means a new copy.
	local look = still:GetAttribute("Skin")
	local copy = piece.copies[key]
	if not copy or piece.of ~= still or piece.look ~= look then
		for _, old in piece.copies do old:Destroy() end
		table.clear(piece.copies)
		copy = make(still)
		for _, child in copy:GetChildren() do if not child:IsA("SurfaceAppearance") then child:Destroy() end end
		copy.Anchored, copy.CanCollide, copy.CanQuery, copy.CanTouch, copy.Parent = true, false, false, false, folder
		piece.copies[key], piece.of, piece.look = copy, still, look
	end
	piece.hid = true
	still.LocalTransparencyModifier, copy.LocalTransparencyModifier = 1, 0
	table.insert(parts, copy)
	table.insert(frames, still.CFrame * relative)
	return copy
end

local function clone(still) return still:Clone() end

function Motion.start()
	folder = Instance.new("Folder")
	folder.Name = "BoosterMotion"
	folder.Parent = workspace
	local parts, frames = {}, {}
	RunService.RenderStepped:Connect(function(dt)
		table.clear(parts); table.clear(frames)
		for _, model in workspace.Planes:GetChildren() do
			local entry = track(model)
			if not (entry.spin or entry.tank or entry.soda) then continue end
			local hidden = Deaths.dying(model) or model:GetAttribute("InHand")
			local shown = SHOWN[model:GetAttribute("State")] and not hidden
			local boost, max = model:GetAttribute("Boost") or 0, model:GetAttribute("BoostMax") or 0
			if entry.spin then
				local angle = Spin.step(entry.state, dt, shown and model:GetAttribute("Boosting") == true, boost)
				-- The propeller turns about its own middle, along the plane.
				draw(entry, entry.spin, "spin", shown and angle ~= 0 and CFrame.Angles(0, 0, angle) or nil, clone, hidden, parts, frames)
				-- The medium or slack band stands in for the tight one, as far from it as their models sit apart.
				local band, level = entry.band, shown and Spin.band(boost, max) or "tight"
				local spare = level ~= "tight" and band.spare and band.spare:FindFirstChild(band.id .. "-band-" .. level)
				local factor = band.original.Size.X / band.template.Size.X
				local offset = spare and band.template.CFrame:ToObjectSpace(spare.CFrame)
				draw(entry, band, level, offset and offset.Rotation + offset.Position * factor or nil, function()
					local copy = spare:Clone()
					copy.Size *= factor
					return copy
				end, hidden, parts, frames)
			end
			local tank = entry.tank
			if tank then
				local air, bulge = Spin.air(entry.state, dt, max > 0 and boost / max or 1)
				local long, fat, limp = Spin.balloon(air)
				if not limp then long, fat = long * bulge, fat * bulge end
				local moved = shown and (limp or long ~= 1)
				local factor = tank.original.Size.X / tank.template.Size.X
				-- The booster's pieces sit a half turn about the plane's up: a size keeps its axes, an offset is turned.
				local relative, make = nil, clone
				if limp then -- as far from the full balloon as their models sit apart
					local offset = tank.template.CFrame:ToObjectSpace(tank.limp.CFrame)
					relative = offset.Rotation + offset.Position * factor
					make = function()
						local copy = tank.limp:Clone()
						copy.Size *= factor
						return copy
					end
				else -- squeezed toward its top-back point
					local toAnchor = (tank.anchor - tank.template.Position) * factor
					relative = CFrame.new(tank.template.CFrame:VectorToObjectSpace(toAnchor * (Vector3.one - Vector3.new(fat, fat, long))))
				end
				local copy = draw(entry, tank, limp and "limp" or "full", moved and relative or nil, make, hidden, parts, frames)
				local size = tank.original.Size * Vector3.new(fat, fat, long)
				if copy and not limp and copy.Size ~= size then copy.Size = size end
				-- The knot and the clip ride up with the balloon's neck (and stay up while it is limp).
				local rise = Vector3.new(0, tank.neckDrop * (1 - fat) * factor, 0)
				for _, rider in entry.riders do
					draw(entry, rider, "up", moved and CFrame.new(rider.template.CFrame:VectorToObjectSpace(rise)) or nil, clone, hidden, parts, frames)
				end
			end
			local soda = entry.soda
			if soda then
				local share = max > 0 and boost / max or 1
				local _, slosh = Spin.air(entry.state, dt, share)
				local level, wide = Spin.soda(soda, share, slosh)
				local dry = level <= Spin.DRY
				for _, piece in soda.pieces do
					-- Squashed toward its lowest line (the shoulder's piece also toward the body), as the balloon is toward its anchor.
					local factor = piece.original.Size.X / piece.template.Size.X
					local scale = Vector3.new(wide, math.max(level, Spin.DRY), piece.neck and math.max(level, Spin.DRY) or 1)
					local toAnchor = (piece.anchor - piece.template.Position) * factor
					local relative = CFrame.new(piece.template.CFrame:VectorToObjectSpace(toAnchor * (Vector3.one - scale)))
					local copy = draw(entry, piece, "level", shown and level < 1 and relative or nil, clone, hidden, parts, frames)
					local size = piece.original.Size * scale
					if copy and copy.Size ~= size then copy.Size = size end
					if copy and dry then copy.LocalTransparencyModifier = 1 end
				end
				-- The gush: balls out of both caps' back ends, in the caps' own frame (a piece's look is the plane's back).
				local t = entry.caps and not hidden and Spin.gush(entry.state, dt, shown and model:GetAttribute("Boosting") == true, share)
				if t then
					local caps = entry.caps
					local still = entry.appearance:FindFirstChild("Skin" .. caps.original.Name) or caps.original
					local frame, k = still.CFrame, caps.original.Size.X / caps.template.Size.X / Spin.GUSH.body
					local back, right, up = frame.LookVector, -frame.RightVector, frame.UpVector
					if not entry.gush then
						entry.gush = {}
						for side = 1, 2 do for _, spec in GUSH[side] do table.insert(entry.gush, ball(spec.foam)) end end
					end
					local n = 0
					for side = 1, 2 do
						local mouth = frame.Position + back * (still.Size.Z / 2) + right * ((side * 2 - 3) * (still.Size.X - still.Size.Y) / 2)
						for _, spec in GUSH[side] do
							n += 1
							local part = entry.gush[n]
							local out, fell, wide, long = Spin.gushBall(spec, t)
							local way = right * spec.way.X + up * spec.way.Y + back * spec.way.Z
							local at = out and mouth + way * (out * k) - Vector3.yAxis * (fell * k)
							if out then part.Mesh.Scale = Vector3.new(wide, wide, long) * k end
							table.insert(parts, part)
							table.insert(frames, at and CFrame.lookAt(at, at + way) or FAR)
						end
					end
				elseif entry.gush then rest(entry) end
			end
		end
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end)
	workspace.Planes.ChildRemoved:Connect(function(model)
		local entry = planes[model]
		if entry then drop(entry) end
		planes[model] = nil
	end)
end

return Motion
