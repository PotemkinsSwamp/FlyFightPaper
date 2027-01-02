-- The rebuilt boosters show their own boost tank (Alan 2026-12-06; numbers: Shared.BoosterSpin). The Propeller Booster's
-- propeller spins while its plane boosts, winds down to its resting pose and twirls backward on a top-up; its rubber band
-- is tight, medium or slack by how full the tank is. The Balloon Booster's balloon thins and shortens toward its top-back
-- point as the tank empties, its knot and clip riding up with its neck; near empty the limp balloon stands in, and a
-- top-up puffs it up. The Twin Bottle Rockets' soda sinks toward each bottle's bottom as the tank empties, the shoulder's
-- soda drawing back toward the body, and sloshes high on a top-up; while it boosts with soda in the tank both caps spray
-- soda (plain balls from a shared pool, riding with the plane: a burst, then half as thick). The Balloon's neck streams a
-- thin jet of pale air while it boosts, limp or not, and the Propeller's blade tips trail short white wind streaks at
-- speed (the same pooled balls, see-through). Each effect and its sound last as long as the boost works (Alan 2026-12-07);
-- the sound rides on the plane (Audio.ride). Like WeaponMotion, the welded original stays put (it
-- is what shots and crashes meet) and is hidden on this client while a local copy is drawn moved; under a shape skin the
-- copy follows the skin's moved booster.
-- A booster at rest with a full tank has no copies showing and moves nothing.
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Spin = require(Root.Shared.BoosterSpin)
local Deaths = require(script.Parent.PlaneDeaths)
local Audio = require(script.Parent.Audio)
local InView = require(Root.Shared.InView)

local SHOWN = { FLYING = true, TAKEOFF = true, LANDING = true }
local MOVES = { spin = true, band = true, tank = true, rider = true }
local Motion = {}
-- model -> { appearance, state, pieces = { piece }, spin = piece, band = piece, tank = piece, riders = { piece },
--            soda = { bottom, radius, inside, pieces = { piece } }, caps = the bottles' caps (a piece), neck = the balloon's
--            neck (a rider), gush / jet / streaks = { ball } while they show, sounding = its sound was on last frame }
-- piece: { original, template, spare = the booster's Spare folder, id, copies = {} }; a tank also: limp, anchor, neckDrop;
-- a soda piece also: anchor (the point it sinks to), neck (the shoulder's piece)
local planes = {}
local folder
local FAR = CFrame.new(0, 1e5, 0) -- where resting gush balls wait (moving a part is cheaper than hiding it)
local COLOURS = { soda = Color3.fromRGB(84, 196, 214), foam = Color3.fromRGB(236, 250, 250), air = Color3.new(1, 1, 1),
	gold = Color3.fromRGB(255, 196, 30), goldFoam = Color3.fromRGB(255, 232, 130) } -- (Gold Rush's golden ram: its bottles and their spray are all gold, Alan 2027-01-02)
local GUSH = { Spin.gushBalls(1), Spin.gushBalls(2) } -- the left cap's balls and the right cap's
local PUFFS = Spin.jetPatterns()
local resting = { soda = {}, foam = {}, air = {}, gold = {}, goldFoam = {} } -- balls not in use

-- An effect's ball: a plain part drawn as a ball that its mesh stretches (its Scale is the ball's size). Air balls
-- (the jet's puffs, the wind streaks) are also made see-through.
local function ball(kind)
	local part = table.remove(resting[kind])
	if part then return part end
	part = Instance.new("Part")
	part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, false, false, false, false
	part.Size, part.Material, part.Color = Vector3.one, Enum.Material.SmoothPlastic, COLOURS[kind]
	part:SetAttribute("Kind", kind)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType, mesh.Parent = Enum.MeshType.Sphere, part
	part.CFrame, part.Parent = FAR, folder
	return part
end

-- Hand the balls of entry[key] (the gush, the jet or the streaks) back to the pool.
local function rest(entry, key)
	for _, part in entry[key] or {} do
		part.CFrame = FAR
		table.insert(resting[part:GetAttribute("Kind")], part)
	end
	entry[key] = nil
end

-- A booster's sound rides on its plane: it starts when `on` turns true (not on a plane first seen with it on) and
-- fades out when `on` turns false.
local function sound(entry, model, name, on)
	on = on and true or false
	if on and entry.sounding == false then Audio.ride(name, model:FindFirstChild("Root"))
	elseif not on and entry.sounding then Audio.still(model:FindFirstChild("Root")) end
	entry.sounding = on
end

local function drop(entry)
	rest(entry, "gush"); rest(entry, "jet"); rest(entry, "streaks")
	for _, piece in entry.pieces do
		for _, copy in piece.copies do copy:Destroy() end
	end
end

local function track(model)
	local appearance = model:FindFirstChild("Appearance")
	local entry = planes[model]
	if entry and entry.appearance == appearance and not entry.stale then return entry end
	-- Its parts were swapped (a refold, the Crash Course's eraser): the old booster's sound ends with it, or it plays on for good (Alan
	-- 2026-12-30: "the boosting sound just kept playing"); `sounding` false: still boosting, so the new one starts its own.
	local was = entry
	if was then drop(was); sound(was, model, nil, false) end
	entry = { appearance = appearance, state = Spin.new(), pieces = {}, riders = {}, sounding = was and false }
	planes[model] = entry
	-- (parts put on in the air arrive after the box they are in: that booster stood still and made no sound; 2026-12-30)
	if was and was.late then was.late:Disconnect() end
	local made = entry
	if appearance then made.late = appearance.ChildAdded:Connect(function(part) if string.find(part.Name, "^Booster%-") then made.stale = true end end) end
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
		elseif role == "rider" then
			table.insert(entry.riders, piece)
			if string.match(part.Name, "%-neck$") then entry.neck = piece end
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
	local look = entry.gold and "gold" or still:GetAttribute("Skin")
	local copy = piece.copies[key]
	if not copy or piece.of ~= still or piece.look ~= look then
		for _, old in piece.copies do old:Destroy() end
		table.clear(piece.copies)
		copy = make(still)
		for _, child in copy:GetChildren() do if entry.gold or not child:IsA("SurfaceAppearance") then child:Destroy() end end
		if entry.gold then -- (a copy stands outside its plane, so the plane's gold does not reach it)
			copy.Material, copy.Color = Enum.Material.SmoothPlastic, COLOURS.gold
			if copy:IsA("MeshPart") then copy.TextureID = "" end
		end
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
		InView.look()
		for _, model in workspace.Planes:GetChildren() do
			if model:GetAttribute("Far") then -- (light mode drew it plain: its copies wait, hidden, for when it comes near)
				local away = planes[model]
				if away and not away.waiting then
					away.waiting = true
					rest(away, "gush"); rest(away, "jet"); rest(away, "streaks")
					sound(away, model, nil, false)
					for _, piece in away.pieces do for _, copy in piece.copies do copy.LocalTransparencyModifier = 1 end end
				end
				continue
			end
			local entry = track(model)
			entry.waiting = nil
			local gold = model:GetAttribute("Gold") == true
			if entry.gold ~= gold then entry.gold = gold; rest(entry, "gush") end
			if not (entry.spin or entry.tank or entry.soda) then continue end
			local hidden = Deaths.dying(model) or model:GetAttribute("InHand")
			local shown = SHOWN[model:GetAttribute("State")] and not hidden
			-- Out of view: clocks, levels and sounds run on, but nothing is drawn (the still booster stands, balls put away).
			local body = model:FindFirstChild("Root")
			local seen = not body or InView.sees(body.Position, 30)
			local boost, max = model:GetAttribute("Boost") or 0, model:GetAttribute("BoostMax") or 0
			if entry.spin then
				local boosting = shown and model:GetAttribute("Boosting") == true
				local angle = Spin.step(entry.state, dt, boosting, boost)
				sound(entry, model, "boostPropeller", boosting)
				-- The propeller turns about its own middle, along the plane.
				draw(entry, entry.spin, "spin", seen and shown and angle ~= 0 and CFrame.Angles(0, 0, angle) or nil, clone, hidden, parts, frames)
				-- The medium or slack band stands in for the tight one, as far from it as their models sit apart.
				local band, level = entry.band, shown and Spin.band(boost, max) or "tight"
				local spare = level ~= "tight" and band.spare and band.spare:FindFirstChild(band.id .. "-band-" .. level)
				local factor = band.original.Size.X / band.template.Size.X
				local offset = spare and band.template.CFrame:ToObjectSpace(spare.CFrame)
				draw(entry, band, level, seen and offset and offset.Rotation + offset.Position * factor or nil, function()
					local copy = spare:Clone()
					copy.Size *= factor
					return copy
				end, hidden, parts, frames)
				-- The wind streaks: two tapering lines of see-through balls that turn with the blades (a blade tip is
				-- the propeller's own up; a moment ago it was further back round its turn), their tails behind it.
				local strength = seen and shown and Spin.streaks(entry.state) or 0
				if strength > 0 then
					local spin, S = entry.spin, Spin.STREAKS
					local still = entry.appearance:FindFirstChild("Skin" .. spin.original.Name) or spin.original
					local frame = still.CFrame * CFrame.Angles(0, 0, angle)
					local k, radius = spin.original.Size.X / spin.template.Size.X / S.body, still.Size.Y / 2 * S.at
					local long = radius * math.rad(S.arc) / S.pieces * S.overlap
					if not entry.streaks then
						entry.streaks = {}
						for i = 1, 2 * S.pieces do entry.streaks[i] = ball("air") end
					end
					for blade = 0, 1 do
						for i = 1, S.pieces do
							local part = entry.streaks[blade * S.pieces + i]
							local behind, back, thick, solid = Spin.streakPiece(i)
							local turn = math.pi / 2 + blade * math.pi - behind
							local at = frame * Vector3.new(radius * math.cos(turn), radius * math.sin(turn), -back * k)
							local way = frame:VectorToWorldSpace(Vector3.new(-math.sin(turn), math.cos(turn), 0))
							part.Mesh.Scale, part.Transparency = Vector3.new(thick * k, thick * k, long), 1 - solid * strength
							table.insert(parts, part)
							table.insert(frames, CFrame.lookAt(at, at + way, frame.LookVector))
						end
					end
				elseif entry.streaks then rest(entry, "streaks") end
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
				local copy = draw(entry, tank, limp and "limp" or "full", seen and moved and relative or nil, make, hidden, parts, frames)
				local size = tank.original.Size * Vector3.new(fat, fat, long)
				if copy and not limp and copy.Size ~= size then copy.Size = size end
				-- The knot and the clip ride up with the balloon's neck (and stay up while it is limp).
				local rise = Vector3.new(0, tank.neckDrop * (1 - fat) * factor, 0)
				for _, rider in entry.riders do
					draw(entry, rider, "up", seen and moved and CFrame.new(rider.template.CFrame:VectorToObjectSpace(rise)) or nil, clone, hidden, parts, frames)
				end
				-- The air jet: see-through puffs out of the neck's back end, in the neck's own frame (a piece's look is
				-- the plane's back), shorter and thinner as the balloon thins; the limp one keeps the smallest.
				local boosting = shown and model:GetAttribute("Boosting") == true
				sound(entry, model, "boostBalloon", boosting)
				local puffs, neck = Spin.jet(entry.state, dt, boosting), entry.neck
				if neck and seen and shown and #puffs > 0 then
					local still = entry.appearance:FindFirstChild("Skin" .. neck.original.Name) or neck.original
					local frame = moved and still.CFrame * CFrame.new(neck.template.CFrame:VectorToObjectSpace(rise)) or still.CFrame
					local back, right, up, k = frame.LookVector, -frame.RightVector, frame.UpVector, factor / Spin.JET.body
					local mouth = frame.Position + back * (still.Size.Z / 2)
					entry.jet = entry.jet or {}
					for i, puff in puffs do
						local part = entry.jet[i]
						if not part then
							part = ball("air")
							entry.jet[i] = part
						end
						local pattern = PUFFS[puff.n]
						local out, wide, far, solid = Spin.jetPuff(pattern, puff.age, fat)
						local way = right * pattern.way.X + up * pattern.way.Y + back * pattern.way.Z
						local at = mouth + way * (out * k)
						part.Mesh.Scale, part.Transparency = Vector3.new(wide, wide, far) * k, 1 - solid
						table.insert(parts, part)
						table.insert(frames, CFrame.lookAt(at, at + way, up))
					end
					for i = #puffs + 1, #entry.jet do
						table.insert(parts, entry.jet[i])
						table.insert(frames, FAR)
					end
				elseif entry.jet then rest(entry, "jet") end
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
					local copy = draw(entry, piece, "level", seen and shown and level < 1 and relative or nil, clone, hidden, parts, frames)
					local size = piece.original.Size * scale
					if copy and copy.Size ~= size then copy.Size = size end
					if copy and dry then copy.LocalTransparencyModifier = 1 end
				end
				-- The spray: balls out of both caps' back ends, in the caps' own frame (a piece's look is the plane's back).
				local boosting = shown and model:GetAttribute("Boosting") == true
				if entry.caps then sound(entry, model, "boostBottles", boosting and share > 0) end
				local ages = entry.caps and not hidden and Spin.gush(entry.state, dt, boosting, share)
				if ages and seen then
					local caps = entry.caps
					local still = entry.appearance:FindFirstChild("Skin" .. caps.original.Name) or caps.original
					local frame, k = still.CFrame, caps.original.Size.X / caps.template.Size.X / Spin.GUSH.body
					local back, right, up = frame.LookVector, -frame.RightVector, frame.UpVector
					if not entry.gush then
						entry.gush = {}
						for side = 1, 2 do for _, spec in GUSH[side] do table.insert(entry.gush, ball(gold and (spec.foam and "goldFoam" or "gold") or spec.foam and "foam" or "soda")) end end
					end
					local n = 0
					for side = 1, 2 do
						local mouth = frame.Position + back * (still.Size.Z / 2) + right * ((side * 2 - 3) * (still.Size.X - still.Size.Y) / 2)
						for i, spec in GUSH[side] do
							n += 1
							local part = entry.gush[n]
							local out, fell, wide, long
							if ages[i] then out, fell, wide, long = Spin.gushBall(spec, ages[i]) end
							local way = right * spec.way.X + up * spec.way.Y + back * spec.way.Z
							local at = out and mouth + way * (out * k) - Vector3.yAxis * (fell * k)
							if out then part.Mesh.Scale = Vector3.new(wide, wide, long) * k end
							table.insert(parts, part)
							table.insert(frames, at and CFrame.lookAt(at, at + way, up) or FAR)
						end
					end
				elseif entry.gush then rest(entry, "gush") end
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
