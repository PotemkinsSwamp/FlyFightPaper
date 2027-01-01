-- The light town: one merged, low-detail copy of the room and the town for slow devices (light mode,
-- docs/decisions/2026-12-22-weak-devices-may-look-plainer.md). Run in Studio's Edit through tools/studio_cli.py. It reads the
-- real pieces, changes none of them, and puts the copy in workspace.LightTown (Archivable off: never saved).
-- _G.LIGHT = { min, max } (two Vector3s) builds only the pieces standing in that box; nil builds everything.
-- Every face is flat-coloured by its corners' colours; only pictures (rug, posters) use the one shared picture.
local AS = game:GetService("AssetService")
local V, floor, abs = Vector3.new, math.floor, math.abs
local arena = workspace.Arena
local BOX = _G.LIGHT
local FAR = _G.LIGHT_FAR -- true: the plainest copy, for the slowest phones
local LEAST_AREA = FAR and 30 or 5 -- square studs: a piece whose biggest side is smaller is left out
local THIN = FAR and 4 or 1.3 -- studs: the edge faces of a plate thinner than this are left out (a pane shows its front only)
local PER_MESH = 9000 -- faces of up to 4 corners in one mesh (Roblox: 20,000 triangles, 60,000 corners)
local CELLS = { ["street-lamp"] = 9, ["tree-bushy"] = 4, ["tree-lollipop"] = 4, ["tree-pine"] = 5, ["car-hatchback"] = 5, ["car-sedan"] = 5, ["car-taxi"] = 5, ["car-van"] = 5, ["runway-light"] = 2, ["landing-ring"] = 16, ["monorail-pylon"] = 8, ["monorail-beam"] = 3, ["desk-hangar"] = 12, ["desk-runway-droop"] = 30, ["paper-chain"] = 34, ["paper-bunting"] = 90, ["ceiling-ring"] = 14 }
if FAR then
	for name, cells in { ["street-lamp"] = 9, ["tree-bushy"] = 2, ["tree-lollipop"] = 2, ["tree-pine"] = 3, ["car-hatchback"] = 3, ["car-sedan"] = 3, ["car-taxi"] = 3, ["car-van"] = 3, ["landing-ring"] = 16, ["desk-hangar"] = 14, ["school-desk"] = 26, ["school-chair"] = 14, ["paper-chain"] = 20, ["paper-bunting"] = 44, ["classroom-bookshelf"] = 18, ["ceiling-ring"] = 11 } do CELLS[name] = cells end
end
local BOXED = { ["monorail-beam"] = V(1, 1, 1), ["monorail-pylon"] = V(0.35, 1, 0.35) } -- long thin shapes: a plain box, this share of its size
local SMALL = { DustBunny = true, DuctCrease = true, ["runway-light-tip"] = true, cone = true, ducks = true, ["runway-light"] = FAR } -- left out: nobody misses them
-- These stay as they are: they move, or they are drawn by something the copy can't read.
local REAL = { ["floor-fan-blades"] = true, Seconds = true, Minutes = true, Hours = true, MonorailTrain = true }

-- A desk with its things is its own piece (one shape for every pupil's desk, one for the neutral ones): the real one shows up close,
-- where the launch throw opens the hangar's doors, and the copy only from far away (LightMode).
local DESK = { ["school-desk"] = true, ["school-chair"] = true, ["desk-hangar"] = true, ["desk-runway-droop"] = true, ["landing-ring"] = true, ["runway-light"] = true, ["runway-light-tip"] = true }

local clock, started = os.clock(), os.clock()
local function breathe() if os.clock() - clock > 0.05 then task.wait(); clock = os.clock() end end

-- 1. the pieces
local pieces, took, kit = {}, {}, {} -- `took`: the real pieces light mode hides, because the copy shows them (or they are too small to miss)
local function take(list)
	for _, d in list do
		if FAR and DESK[d.Name] then table.insert(kit, d); continue end
		local drawn = d:FindFirstChildWhichIsA("DataModelMesh")
		if d:IsA("BasePart") and d.Transparency < 0.6 and not REAL[d.Name] and not d:IsA("PartOperation") and not (drawn and drawn:IsA("FileMesh") and drawn.MeshId ~= "") then
			local p = d.Position
			if not BOX or (p.X > BOX[1].X and p.X < BOX[2].X and p.Z > BOX[1].Z and p.Z < BOX[2].Z) or d.Name:find("Wall") or d.Name == "Floor" or d.Name:find("WindowFrame") or d.Name:find("^Chalkboard") or d.Name == "Ceiling" then
				table.insert(pieces, d); table.insert(took, d)
			end
		end
	end
end
take(arena:GetChildren())
take(arena.CityToys:GetChildren())
take(arena.ClassroomDecor:GetDescendants())
take(arena.Ducts:GetDescendants())

-- 2. colours: a material's picture tints the piece's own colour, so the copy takes that picture's average
local pictures = {}
local function picture(uri)
	if pictures[uri] == nil then
		local ok, image = pcall(function() return AS:CreateEditableImageAsync(Content.fromUri(uri)) end)
		pictures[uri] = ok and { size = image.Size, pixels = image:ReadPixelsBuffer(Vector2.zero, image.Size) } or false
		if ok then image:Destroy() end
	end
	return pictures[uri]
end
local function pixel(p, u, v)
	local w, h = p.size.X, p.size.Y
	local x, y = floor(u % 1 * w), floor(v % 1 * h)
	local i = (y * w + x) * 4
	return buffer.readu8(p.pixels, i), buffer.readu8(p.pixels, i + 1), buffer.readu8(p.pixels, i + 2)
end
local tints = {}
for _, m in game:GetService("MaterialService"):GetDescendants() do
	if m:IsA("MaterialVariant") and m.ColorMap ~= "" then
		local p = picture(m.ColorMap)
		if p then
			local r, g, b = 0, 0, 0
			for i = 0, 255 do local x, y, z = pixel(p, (i % 16 + 0.5) / 16, (floor(i / 16) + 0.5) / 16); r += x; g += y; b += z end
			tints[m.Name] = Color3.new(r / 65280, g / 65280, b / 65280)
		end
	end
end
local function colourOf(d)
	local c, t = d.Color, tints[d.MaterialVariant]
	return t and Color3.new(c.R * t.R, c.G * t.G, c.B * t.B) or c
end

-- 3. the pictures: the whole rug on one, everything on the walls on another (one each, 1,024 wide), kept between runs
local WALL = Color3.fromRGB(230, 221, 197) -- (the wall as light mode draws it: measured in Play, 2027-01-01)
-- p's picture, averaged down into the box x, y, w, h of `into`; see-through shows the wall. `edge`: this many pixels more all round, each like
-- the one beside it, over the sheet's own edges too: an empty gap drew a thin line round every cut-out picture (2027-01-01).
local function sample(p, x, y, w, h, into, wide, edge)
	for j0 = -edge, h - 1 + edge do for i0 = -edge, w - 1 + edge do
		local i, j = math.clamp(i0, 0, w - 1), math.clamp(j0, 0, h - 1)
		local r, g, b = 0, 0, 0
		for k = 0, 8 do
			local sx, sy = floor((i + (k % 3 + 0.5) / 3) / w * p.size.X), floor((j + (floor(k / 3) + 0.5) / 3) / h * p.size.Y)
			local at = (sy * p.size.X + sx) * 4
			local a = buffer.readu8(p.pixels, at + 3) / 255
			r += buffer.readu8(p.pixels, at) * a + WALL.R * 255 * (1 - a)
			g += buffer.readu8(p.pixels, at + 1) * a + WALL.G * 255 * (1 - a)
			b += buffer.readu8(p.pixels, at + 2) * a + WALL.B * 255 * (1 - a)
		end
		buffer.writeu32(into, ((y + j0) % wide * wide + (x + i0) % wide) * 4, 0xFF000000 + floor(b / 9) * 65536 + floor(g / 9) * 256 + floor(r / 9))
	end end
	breathe()
end
local TILE = 51 -- pixels for one 100-stud tile of the rug: 20 x 14 tiles
local rug, posters = {}, {}
for _, d in workspace.CityRug:GetDescendants() do
	if d:IsA("BasePart") then table.insert(took, d) end
	if d:IsA("MeshPart") then table.insert(rug, d) end
end
for _, d in arena.ClassroomDecor:GetDescendants() do
	if d:IsA("Decal") and d.Parent:IsA("Part") and d.Parent.Size.Y >= 60 then table.insert(posters, d); table.insert(took, d) end
end
table.sort(posters, function(a, b) return a.Parent.Size.Y > b.Parent.Size.Y end)
local SCALE, x0, y0, row = 0.95, 0, 0, 0 -- pixels a stud on the walls; shelves, tallest first
for i, d in posters do
	local s = d.Parent.Size
	local w, h = floor(s.X * SCALE), floor(s.Y * SCALE)
	if x0 + w > 1024 then x0, y0, row = 0, y0 + row + 2, 0 end
	posters[i] = { d = d, x = x0, y = y0, w = w, h = h }
	x0 += w + 2; row = math.max(row, h)
end
-- Kept between runs, and made 50 seconds' worth at a time: run again until it says the town is built.
local kept = _G.LIGHT_PICTURES or { rug = buffer.create(1024 * 1024 * 4), posters = buffer.create(1024 * 1024 * 4), done = {} }
_G.LIGHT_PICTURES = kept
local jobs, left = {}, 0
for _, d in rug do
	table.insert(jobs, { d.Name, d:FindFirstChildOfClass("SurfaceAppearance").ColorMap, floor((d.Position.X + 1000) / 100) * TILE, floor((d.Position.Z + 700) / 100) * TILE, TILE, TILE, kept.rug })
end
for _, q in posters do
	if q.y + q.h <= 1024 then table.insert(jobs, { q.d.Parent.Name .. q.x, q.d.Texture, q.x, q.y, q.w, q.h, kept.posters, 1 }) end
end
local running = 0
for _, job in jobs do
	if not kept.done[job[1]] then
		if os.clock() - started > 45 then left += 1; continue end
		while running >= 8 do task.wait() end
		running += 1
		task.spawn(function()
			local p = picture(job[2])
			if p then sample(p, job[3], job[4], job[5], job[6], job[7], 1024, job[8] or 0) end
			pictures[job[2]] = nil -- (4 MB each)
			kept.done[job[1]] = true
			running -= 1
		end)
	end
end
while running > 0 do task.wait() end
if left > 0 then return ("pictures: %d of %d still to do, run again (%.0f s)"):format(left, #jobs, os.clock() - started) end

-- 4. what hides what: a face of a block pressed against another block is never seen
local GRID, grid = 48, {}
local function key(x, y, z) return x * 73856093 + y * 19349663 + z * 83492791 end
local blocks = {}
for _, d in pieces do
	if d.ClassName == "Part" and d.Shape == Enum.PartType.Block and d.Transparency == 0 and math.min(d.Size.X, d.Size.Y, d.Size.Z) >= THIN and not d:FindFirstChildWhichIsA("DataModelMesh") then
		local b = { cf = d.CFrame, half = d.Size / 2, d = d }
		blocks[d] = b
		local e = V(0, 0, 0)
		local r, u, l = d.CFrame.RightVector, d.CFrame.UpVector, d.CFrame.LookVector
		local s = b.half
		e = V(abs(r.X) * s.X + abs(u.X) * s.Y + abs(l.X) * s.Z, abs(r.Y) * s.X + abs(u.Y) * s.Y + abs(l.Y) * s.Z, abs(r.Z) * s.X + abs(u.Z) * s.Y + abs(l.Z) * s.Z)
		local lo, hi = (d.Position - e) / GRID, (d.Position + e) / GRID
		for x = floor(lo.X), floor(hi.X) do for y = floor(lo.Y), floor(hi.Y) do for z = floor(lo.Z), floor(hi.Z) do
			local k = key(x, y, z)
			grid[k] = grid[k] or {}
			table.insert(grid[k], b)
		end end end
	end
	breathe()
end
local function covered(point, own)
	for _, b in grid[key(floor(point.X / GRID), floor(point.Y / GRID), floor(point.Z / GRID))] or {} do
		if b.d ~= own then
			local p, h = b.cf:PointToObjectSpace(point), b.half
			if abs(p.X) < h.X and abs(p.Y) < h.Y and abs(p.Z) < h.Z then return true end
		end
	end
	return false
end

-- the faces: { corners (3 or 4, counter-clockwise from outside), colour }
local faces = {}
local function face(own, colour, ...)
	local c = { ... }
	local n = (c[2] - c[1]):Cross(c[3] - c[1])
	if n.Magnitude < 1e-4 then return end
	n = n.Unit
	local mid = Vector3.zero
	for _, p in c do mid += p end
	mid /= #c
	if n.Y < -0.9 and mid.Y < 1.5 then return end -- (the underside of what stands on the ground)
	local hidden = own ~= nil and covered(mid + n * 0.06, own)
	for _, p in c do hidden = hidden and covered(p:Lerp(mid, 0.06) + n * 0.06, own) end
	if hidden and #c == 4 then -- (a wall with windows and corner posts on it still shows in between: look every 4 studs)
		local across, up = math.clamp(math.ceil((c[2] - c[1]).Magnitude / 4), 2, 40), math.clamp(math.ceil((c[4] - c[1]).Magnitude / 4), 2, 40)
		for i = 0, across do for j = 0, up do
			if hidden then
				local a, b = 0.03 + 0.94 * i / across, 0.03 + 0.94 * j / up
				hidden = covered(c[1]:Lerp(c[2], a):Lerp(c[4]:Lerp(c[3], a), b) + n * 0.06, own)
			end
		end end
	end
	if hidden then return end
	table.insert(faces, { c, colour, n, own })
end
local SIDES = { { V(1, 0, 0), V(0, 1, 0), V(0, 0, 1) }, { V(0, 1, 0), V(0, 0, 1), V(1, 0, 0) }, { V(0, 0, 1), V(1, 0, 0), V(0, 1, 0) } }
local function block(d, colour, share)
	local cf, h = d.CFrame, d.Size / 2 * (share or 1)
	local sorted = { d.Size.X, d.Size.Y, d.Size.Z }
	table.sort(sorted)
	for _, s in SIDES do
		local n, a, b = s[1] * h, s[2] * h, s[3] * h
		local short = math.min(a.Magnitude, b.Magnitude) * 2
		if not (short < THIN and sorted[2] > THIN * 2) then -- (not the thin edge of a plate)
			for sign = -1, 1, 2 do
				local o, a2 = n * sign, a * sign
				face(d, colour, cf * (o - a2 - b), cf * (o + a2 - b), cf * (o + a2 + b), cf * (o - a2 + b))
			end
		end
	end
end
local function cylinder(d, colour)
	local cf, h = d.CFrame, d.Size / 2
	local r = math.min(h.Y, h.Z)
	local n = r > 30 and (FAR and 10 or 16) or r > 8 and (FAR and 6 or 10) or r > 2 and not FAR and 6 or 4
	local ring = {}
	for i = 0, n - 1 do local a = (i + 0.5) / n * 2 * math.pi; ring[i] = V(0, math.cos(a) * r, math.sin(a) * r) end
	local x = V(h.X, 0, 0)
	if h.X * 2 >= THIN then
		for i = 0, n - 1 do local p, q = ring[i], ring[(i + 1) % n]; face(nil, colour, cf * (p - x), cf * (q - x), cf * (q + x), cf * (p + x)) end
	end
	for i = 1, r > 2.5 and n - 2 or 0, 2 do -- the two ends, as quads (a wire's are never seen)
		local a, b, c, e = ring[0], ring[i], ring[i + 1], ring[math.min(i + 2, n - 1)]
		face(d, colour, cf * (a + x), cf * (b + x), cf * (c + x), cf * (e + x))
		face(d, colour, cf * (e - x), cf * (c - x), cf * (b - x), cf * (a - x))
	end
end
local function ball(d, colour, stretch, plain)
	local r, c = math.min(d.Size.X, d.Size.Y, d.Size.Z) / 2, d.Position
	local reach = stretch and d.Size / 2 * stretch or V(r, r, r)
	local across, up = r > 20 and (FAR and 9 or 12) or FAR and 5 or 7, r > 20 and (FAR and 6 or 8) or FAR and 3 or 5
	if plain then across, up = 5, 2 end
	local function at(i, j) local a, b = i / across * 2 * math.pi, j / up * math.pi; return c + d.CFrame:VectorToWorldSpace(V(math.sin(b) * math.cos(a), math.cos(b), math.sin(b) * math.sin(a)) * reach) end
	for j = 0, up - 1 do for i = 0, across - 1 do
		if j == 0 then face(nil, colour, at(0, 0), at(i + 1, 1), at(i, 1))
		elseif j == up - 1 then face(nil, colour, at(i, j), at(i + 1, j), at(0, up))
		else face(nil, colour, at(i, j), at(i + 1, j), at(i + 1, j + 1), at(i, j + 1)) end
	end end
end
local function wedge(d, colour)
	local cf, h = d.CFrame, d.Size / 2
	local function p(x, y, z) return cf * V(x * h.X, y * h.Y, z * h.Z) end
	if d.Size.X >= THIN then -- (thinner, it is half of a flat triangle: only its two sides are seen)
		face(d, colour, p(-1, -1, 1), p(1, -1, 1), p(1, 1, 1), p(-1, 1, 1)) -- the tall back
		face(d, colour, p(-1, -1, -1), p(1, -1, -1), p(1, -1, 1), p(-1, -1, 1)) -- the bottom
		face(d, colour, p(1, -1, -1), p(-1, -1, -1), p(-1, 1, 1), p(1, 1, 1)) -- the slope
	end
	face(d, colour, p(1, -1, 1), p(1, -1, -1), p(1, 1, 1))
	face(d, colour, p(-1, -1, -1), p(-1, -1, 1), p(-1, 1, 1))
end
local function cornerWedge(d, colour)
	local cf, h = d.CFrame, d.Size / 2
	local function p(x, y, z) return cf * V(x * h.X, y * h.Y, z * h.Z) end
	local top, a, b, c, e = p(1, 1, -1), p(1, -1, -1), p(-1, -1, -1), p(-1, -1, 1), p(1, -1, 1)
	face(d, colour, top, a, b); face(d, colour, top, b, c); face(d, colour, top, c, e); face(d, colour, top, e, a)
end
-- An uploaded shape: its corners gathered into a coarse grid, each face keeping its picture's colour there.
_G.LIGHT_SHAPES = _G.LIGHT_SHAPES or {} -- (kept between runs: reading the shapes is the slow part)
local shapes = _G.LIGHT_SHAPES
local function shape(d)
	local map = d:FindFirstChildOfClass("SurfaceAppearance")
	map = map and map.ColorMap or d.TextureID
	local id = d.MeshId .. "|" .. map .. "|3|" .. (CELLS[d.Name] or FAR and "far" or 0)
	if shapes[id] ~= nil then return shapes[id] end
	shapes[id] = false
	local ok, em = pcall(function() return AS:CreateEditableMeshAsync(Content.fromUri(d.MeshId)) end)
	if not ok then warn("LightTown: no shape for " .. d.Name); return false end
	local size, p = d.MeshSize, map ~= "" and picture(map) or nil
	local step = math.max(size.X, size.Y, size.Z) / (CELLS[d.Name] or (FAR and 0.5 or 1) * (7 + math.clamp(math.max(d.Size.X, d.Size.Y, d.Size.Z) / 20, 0, 9)))
	local sx, sy, sz = math.max(0.01, math.min(step, size.X)), math.max(0.01, math.min(step, size.Y)), math.max(0.01, math.min(step, size.Z)) -- (a thin side keeps its two faces)
	local cells, where, many = {}, {}, 0
	for _, v in em:GetVertices() do
		local at = em:GetPosition(v)
		local k = ("%d,%d,%d"):format(floor(at.X / sx + 0.5), floor(at.Y / sy + 0.5), floor(at.Z / sz + 0.5))
		local c = cells[k]
		if not c then many += 1; c = { sum = Vector3.zero, n = 0, id = many } end
		cells[k] = c; c.sum += at; c.n += 1; where[v] = c
	end
	local got, list = {}, {}
	for i, f in em:GetFaces() do
		local vs, uvs = em:GetFaceVertices(f), em:GetFaceUVs(f)
		local a, b, c = where[vs[1]], where[vs[2]], where[vs[3]]
		if a ~= b and b ~= c and a ~= c then
			local pa, pb, pc = em:GetPosition(vs[1]), em:GetPosition(vs[2]), em:GetPosition(vs[3])
			local area = (pb - pa):Cross(pc - pa).Magnitude + 1e-6
			local r, g, bl = 255, 255, 255
			if p then
				r, g, bl = 0, 0, 0
				local ua, ub, uc = em:GetUV(uvs[1]), em:GetUV(uvs[2]), em:GetUV(uvs[3])
				for _, w in { { 0.34, 0.33, 0.33 }, { 0.7, 0.15, 0.15 }, { 0.15, 0.7, 0.15 }, { 0.15, 0.15, 0.7 } } do
					local uv = ua * w[1] + ub * w[2] + uc * w[3]
					local x, y, z = pixel(p, uv.X, uv.Y)
					r += x / 4; g += y / 4; bl += z / 4
				end
			end
			local n = (pb - pa):Cross(pc - pa)
			-- the same three corners, turned the same way round (a thin sheet's top and underside stay two faces, each with its colour)
			local x, y, z = a.id, b.id, c.id
			local k = x < y and x < z and x .. "," .. y .. "," .. z or y < z and y .. "," .. z .. "," .. x or z .. "," .. x .. "," .. y
			local t = got[k]
			if not t then t = { a, b, c, r = 0, g = 0, b = 0, w = 0, n = Vector3.zero }; got[k] = t; table.insert(list, t) end
			t.r += r * area; t.g += g * area; t.b += bl * area; t.w += area; t.n += n
		end
		if i % 400 == 0 then breathe() end
	end
	em:Destroy()
	local made = { size = size }
	for _, t in list do
		local a, b, c = t[1].sum / t[1].n, t[2].sum / t[2].n, t[3].sum / t[3].n
		if (b - a):Cross(c - a):Dot(t.n) < 0 then b, c = c, b end
		table.insert(made, { a, b, c, Color3.new(t.r / t.w / 255, t.g / t.w / 255, t.b / t.w / 255) })
	end
	shapes[id] = made
	return made
end
local mark, unread = os.clock() - started, {}
local count = {}
local function draw(list) for _, d in list do
	if SMALL[d.Name] then continue end
	local s = d.Size
	local before = #faces
	local big = math.max(s.X * s.Y, s.Y * s.Z, s.X * s.Z)
	if BOXED[d.Name] then block(d, Color3.fromRGB(150, 153, 158), BOXED[d.Name])
	elseif FAR and d.Name:find("^tree%-") then -- a trunk and a round crown, in the crown's own colour
		local m, r, g, b, n = shape(d), 0, 0, 0, 0
		for _, t in ipairs(m or {}) do if t[1].Y + t[2].Y + t[3].Y > 0 then r += t[4].R; g += t[4].G; b += t[4].B; n += 1 end end
		local pine = d.Name == "tree-pine"
		local tall, wide = pine and 0.85 or 0.64, pine and 0.8 or 0.95
		ball({ Size = V(s.X * wide, s.Y * tall, s.Z * wide), Position = d.CFrame * V(0, s.Y * (1 - tall) / 2, 0), CFrame = d.CFrame }, n > 0 and Color3.new(r / n, g / n, b / n) or Color3.fromRGB(70, 150, 50), V(1, 1, 1), s.X < 60) -- (a giant's crown stays round)
		block({ Size = V(s.X * 0.13, s.Y * 0.5, s.X * 0.13), CFrame = d.CFrame * CFrame.new(0, -s.Y * 0.25, 0) }, Color3.fromRGB(120, 78, 44))
	elseif FAR and d.Name == "street-lamp" then -- three sides of post and a lit head (the grid left only specks of it in the air)
		local m, foot, n = shape(d), Vector3.zero, 0
		for _, t in ipairs(m or {}) do for i = 1, 3 do if t[i].Y < 0 then foot += t[i]; n += 1 end end end
		foot = n > 0 and foot / n * (s / m.size) * V(1, 0, 1) or Vector3.zero
		local green, ring = Color3.fromRGB(28, 110, 62), {}
		for i = 0, 2 do local a = i / 3 * math.pi * 2; ring[i] = foot + V(math.cos(a), 0, -math.sin(a)) * 0.8 end
		for i = 0, 2 do local q, w, up = ring[i], ring[(i + 1) % 3], V(0, s.Y / 2, 0); face(nil, green, d.CFrame * (q - up), d.CFrame * (w - up), d.CFrame * (w + up), d.CFrame * (q + up)) end
		block({ Size = V(3.6, 4, 3.6), CFrame = d.CFrame * CFrame.new(-foot + V(0, s.Y * 0.4, 0)) }, Color3.fromRGB(246, 214, 120))
	elseif FAR and d.Name:find("^car%-") then -- two blocks, the upper one all window, under a roof (Alan 2026-12-26: seen from the air, on the ground)
		local r, g, b, n = 0, 0, 0, 0
		for _, t in ipairs(shape(d) or {}) do -- its paint: the bright faces that look up, not its tyres and windows
			local up, c = (t[2] - t[1]):Cross(t[3] - t[1]), t[4]
			if up.Y > up.Magnitude * 0.5 and math.max(c.R, c.G, c.B) > 0.45 then r += c.R * up.Y; g += c.G * up.Y; b += c.B * up.Y; n += up.Y end
		end
		local paint, van, cf = n > 0 and Color3.new(r / n, g / n, b / n) or Color3.fromRGB(220, 60, 50), d.Name == "car-van", d.CFrame
		local along = s.X > s.Z and V(1, 0, 0) or V(0, 0, 1)
		local wide = V(1, 0, 1) - along
		local function size(a, up, w) return along * s * a + V(0, s.Y * up, 0) + wide * s * w end
		block({ Size = size(0.98, 0.42, 0.9), CFrame = cf * CFrame.new(0, -s.Y * 0.2, 0) }, paint)
		block({ Size = size(van and 0.8 or 0.52, 0.45, 0.8), CFrame = cf * CFrame.new(0, s.Y * 0.23, 0) }, van and paint or Color3.fromRGB(48, 50, 56))
		if not van then
			local h, o = size(0.52, 0, 0.82) / 2, V(0, s.Y * 0.46, 0)
			local a, w = along * h, wide * h
			local q = { cf * (o - a - w), cf * (o - a + w), cf * (o + a + w), cf * (o + a - w) }
			if (q[2] - q[1]):Cross(q[3] - q[1]).Y < 0 then q[2], q[4] = q[4], q[2] end
			face(nil, paint, q[1], q[2], q[3], q[4])
		end
	elseif d:IsA("MeshPart") then
		local m = shape(d)
		if not m then unread[d] = true; count["(kept real) " .. d.Name] = 0 end -- (someone else's shape: Roblox won't let us read it)
		if m and not m.flat then -- (a simple shape's flat side gets one colour, not one for each of its triangles)
			m.flat = true
			if #m <= 80 then
				local sides, of = {}, {}
				for i, t in ipairs(m) do
					local n = (t[2] - t[1]):Cross(t[3] - t[1])
					local w = n.Magnitude + 1e-6
					n /= w
					local k = ("%.1f,%.1f,%.1f,%d"):format(n.X + 0.001, n.Y + 0.001, n.Z + 0.001, floor(n:Dot(t[1]) / 20 + 0.5))
					local q = sides[k] or { r = 0, g = 0, b = 0, w = 0 }
					sides[k], of[i] = q, q
					q.r += t[4].R * w; q.g += t[4].G * w; q.b += t[4].B * w; q.w += w
				end
				for i, t in ipairs(m) do local q = of[i]; t[4] = Color3.new(q.r / q.w, q.g / q.w, q.b / q.w) end
			end
		end
		if m then
			local k, own = d.Size / m.size, d:FindFirstChildOfClass("SurfaceAppearance") == nil and colourOf(d) or nil
			for _, t in ipairs(m) do face(nil, own or t[4], d.CFrame * (t[1] * k), d.CFrame * (t[2] * k), d.CFrame * (t[3] * k)) end
			if d.Name == "school-desk" then -- (its legs are too thin for the grid)
				for i = 0, 3 do block({ Size = V(9, s.Y * 0.9, 9), CFrame = d.CFrame * CFrame.new((i % 2 - 0.5) * s.X * 0.86, -s.Y * 0.05, (i // 2 - 0.5) * s.Z * 0.8) }, Color3.fromRGB(88, 106, 118)) end
			end
		end
	elseif big >= LEAST_AREA then
		local colour = colourOf(d)
		local mesh = d:FindFirstChildWhichIsA("DataModelMesh")
		if mesh and mesh:IsA("SpecialMesh") and (mesh.MeshType == Enum.MeshType.Sphere or mesh.MeshType == Enum.MeshType.Head) then ball(d, colour, mesh.Scale)
		elseif d:IsA("WedgePart") then wedge(d, colour)
		elseif d:IsA("CornerWedgePart") then cornerWedge(d, colour)
		elseif d:IsA("Part") then
			if d.Shape == Enum.PartType.Cylinder then cylinder(d, colour) elseif d.Shape == Enum.PartType.Ball then ball(d, colour) else block(d, colour) end
		end
	end
	local name = _G.LIGHT_COUNT == "kind" and d.Name:match("/(.+)$") or d.Name:match("^(.-)/") or d.Name
	count[name] = (count[name] or 0) + #faces - before
	breathe()
end end
draw(pieces)
local desks, shapesOf = {}, {} -- every desk's { spot, kind }; kind -> its faces, from the first desk of that kind
for _, d in kit do
	if d.Name == "school-desk" then
		local out = -d.Position * V(1, 0, 1) -- into the room, straight from its wall
		out = abs(d.Position.Z) > 700 and V(0, 0, math.sign(out.Z)) or V(math.sign(out.X), 0, 0)
		local kind, spot = out.X == 0 and "desk" or "neutral", CFrame.lookAlong(d.Position, out)
		table.insert(desks, { spot = spot, kind = kind })
		if not shapesOf[kind] then
			local own, town_ = {}, faces
			for _, k in kit do local at = spot:PointToObjectSpace(k.Position); if abs(at.X) < 200 and abs(at.Z) < 330 then table.insert(own, k) end end
			faces = {}
			draw(own)
			for _, f in faces do for i, p in f[1] do f[1][i] = spot:PointToObjectSpace(p) end; f[3] = spot:VectorToObjectSpace(f[3]) end
			shapesOf[kind], faces = faces, town_
		end
	end
end

local shaped = os.clock() - started
-- 5. where the pictures hang
for _, d in workspace.CityRug:GetDescendants() do if d:IsA("Part") then block(d, colourOf(d)) end end
-- the schoolyard's hedge outside the window wall (x -1,404): round green bushes, so a window shows more than sky
local function outside(colour, ...) local c = { ... }; table.insert(faces, { c, colour, V(1, 0, 0), nil, true }) end
for i = -11, 11 do
	local z, green = i * 90, Color3.fromRGB(58 + i * 37 % 30, 130 + i * 53 % 34, 44 + i * 29 % 20)
	local top, wide = 330 + i * 41 % 60, 62 + i * 17 % 18
	outside(green, V(-1436, 205, z - 46), V(-1436, top, z - 46), V(-1436, top, z + 46), V(-1436, 205, z + 46))
	local ring = {}
	for k = 0, 5 do local a = k / 5 * math.pi; ring[k] = V(-1434, top + math.sin(a) * wide * 1.2, z - math.cos(a) * wide) end
	for _, q in { { 0, 1, 2, 3 }, { 0, 3, 4, 5 } } do outside(green, ring[q[1]], ring[q[2]], ring[q[3]], ring[q[4]]) end
end
local pictured = { rug = {}, posters = {}, board = {} } -- { four corners, their places in the picture, which way it faces }
table.insert(pictured.rug, { { V(-1000, 0.6, -700), V(-1000, 0.6, 700), V(1000, 0.6, 700), V(1000, 0.6, -700) },
	{ Vector2.new(0, 0), Vector2.new(0, 14 * TILE / 1024), Vector2.new(20 * TILE / 1024, 14 * TILE / 1024), Vector2.new(20 * TILE / 1024, 0) }, V(0, 1, 0) })
for _, q in posters do
	local part = q.d.Parent
	local cf, h = part.CFrame, part.Size / 2
	local out = q.d.Face == Enum.NormalId.Back and 1 or -1 -- a Front picture is read looking along +Z of its part
	local function at(sx, sy) return cf * V(sx * h.X * out, sy * h.Y, out * (h.Z + 0.3)) end
	local a, b, c, e = q.x / 1024, q.y / 1024, (q.x + q.w) / 1024, (q.y + q.h) / 1024
	table.insert(pictured.posters, { { at(-1, 1), at(-1, -1), at(1, -1), at(1, 1) }, { Vector2.new(a, b), Vector2.new(a, e), Vector2.new(c, e), Vector2.new(c, b) }, cf:VectorToWorldSpace(V(0, 0, out)) })
end

-- The leaderboard's far writing (tools/light_board.py), in the rug picture's empty strip, on the board's own green
local face_ = game:GetService("CollectionService"):GetTagged("ChalkLeaderboard")[1]
if _G.LIGHT_BOARD and face_ then
	local B, green, most = _G.LIGHT_BOARD, Color3.fromRGB(17, 64, 40), 0
	local m = shape(face_)
	for _, t in ipairs(m or {}) do local w = (t[2] - t[1]):Cross(t[3] - t[1]).Magnitude; if w > most then most, green = w, t[4] end end
	local letters, x, y = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ", 0, 0
	local top = 718
	for letter, many in B.runs:gmatch("(%a)(%d*)") do
		local k, c = letters:find(letter, 1, true) - 2, green
		if k >= 0 then local ink = B.inks[floor(k / 7) + 1]; c = green:Lerp(Color3.fromRGB(ink[1], ink[2], ink[3]), (k % 7 + 1) / 7) end
		local v = 0xFF000000 + floor(c.B * 255) * 65536 + floor(c.G * 255) * 256 + floor(c.R * 255)
		for _ = 1, many == "" and 1 or tonumber(many) do
			buffer.writeu32(kept.rug, ((top + y) * 1024 + x) * 4, v)
			x += 1; if x == B.w then x, y = 0, y + 1 end
		end
	end
	local h, cf = face_.Size / 2, face_.CFrame
	local function at(sx, sy) return cf * V(sx * h.X, sy * h.Y, h.Z + 0.4) end
	local a, b, c, e = 1 / 1024, (top + 1) / 1024, (B.w - 1) / 1024, (top + B.h - 1) / 1024
	table.insert(pictured.board, { { at(-1, 1), at(-1, -1), at(1, -1), at(1, 1) }, { Vector2.new(a, b), Vector2.new(a, e), Vector2.new(c, e), Vector2.new(c, b) }, cf:VectorToWorldSpace(V(0, 0, 1)) })
end

-- 6. the meshes. Sorted by who owns them, so walls and town never share one: a mesh is drawn while its nearest edge is.
local old = workspace:FindFirstChild("LightTown")
if old then old:Destroy() end
local folder = Instance.new("Folder")
folder.Name, folder.Archivable = "LightTown", false
local triangles, meshes = 0, 0
local made = {} -- { name, mesh, frame, size, picture }: what tools/studio/light_upload.lua uploads
local function mesh(name, cf, half, fill) -- `half`: the box is held open this far, so that its nearest edge is near
	local em = AS:CreateEditableMesh()
	fill(em, function(p) return em:AddVertex(cf:PointToObjectSpace(p)) end, function(n) return em:AddNormal(cf:VectorToObjectSpace(n)) end)
	for _, at in { -half, half } do -- (two specks too small to see)
		em:AddTriangle(em:AddVertex(at), em:AddVertex(at + V(0, 0.01, 0)), em:AddVertex(at + V(0.01, 0, 0)))
	end
	local part = AS:CreateMeshPartAsync(Content.fromObject(em), { CollisionFidelity = Enum.CollisionFidelity.Box })
	part.Name, part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.Archivable = name, true, false, false, false, false
	part.Material, part.Color, part.CastShadow, part.CFrame, part.Parent = Enum.Material.SmoothPlastic, Color3.new(1, 1, 1), false, cf, folder
	meshes += 1
	table.insert(made, { name = name, mesh = em, cf = cf, size = part.Size, part = part })
	return part
end
local function build(list, name, cf, half)
	for from = 1, #list, PER_MESH do
		mesh(name, cf, half, function(em, vertex, normal)
			local colours, normals = {}, {}
			for i = from, math.min(#list, from + PER_MESH - 1) do
				local c, col, n = list[i][1], list[i][2], list[i][3]
				local ck, nk = col:ToHex(), ("%.2f,%.2f,%.2f"):format(n.X, n.Y, n.Z)
				colours[ck] = colours[ck] or em:AddColor(col, 1)
				normals[nk] = normals[nk] or normal(n)
				local ids = {}
				for j, p in c do ids[j] = vertex(p) end
				for j = 3, #ids do
					local t = em:AddTriangle(ids[1], ids[j - 1], ids[j])
					em:SetFaceColors(t, { colours[ck], colours[ck], colours[ck] })
					em:SetFaceNormals(t, { normals[nk], normals[nk], normals[nk] })
					triangles += 1
				end
				breathe()
			end
		end)
	end
end
-- The town fits in one box of 2,040 studs, near from anywhere in the room (2,808 x 2,208). The room's own shell doesn't. Roblox measures
-- to a piece's upright box, and a box turned 45 degrees has one 2,890 wide: eight of those, each within 470 studs of every corner.
local HALF, REACH = V(1022, 326, 1022), 1440
local SPOTS = { { 425, 645 }, { -425, 645 }, { 425, -645 }, { -425, -645 }, { 520, 0 }, { -520, 0 }, { 0, 800 }, { 0, -800 } }
local function spotOf(corners)
	for i, c in SPOTS do
		local fits = true
		for _, p in corners do fits = fits and abs(p.X - c[1]) + abs(p.Z - c[2]) <= REACH end
		if fits then return i end
	end
	return nil
end
local function spotCFrame(i) return CFrame.new(SPOTS[i][1], 314, SPOTS[i][2]) * CFrame.Angles(0, math.pi / 4, 0) end
local TOWN = CFrame.new(0, 314, 0)
local groups, gone, town = {}, 0, {}
local function sort(f)
	local out, beyond = false, false
	for _, p in f[1] do out = out or abs(p.X) > 1018 or abs(p.Z) > 1018; beyond = beyond or abs(p.X) > 1412 or abs(p.Z) > 1112 or p.Y > 640 or p.Y < -12 end
	if beyond and not f[5] then gone += 1; return end -- (behind the walls or above the ceiling)
	if not out then table.insert(town, f); return end
	local i = spotOf(f[1])
	if i then groups[i] = groups[i] or {}; table.insert(groups[i], f); return end
	local c = f[1] -- too long for one box: cut in two across its longer way
	assert(#c == 4, "LightTown: a long triangle")
	if (c[2] - c[1]).Magnitude > (c[4] - c[1]).Magnitude then
		local a, b = (c[1] + c[2]) / 2, (c[4] + c[3]) / 2
		sort({ { c[1], a, b, c[4] }, f[2], f[3], nil, f[5] }); sort({ { a, c[2], c[3], b }, f[2], f[3], nil, f[5] })
	else
		local a, b = (c[1] + c[4]) / 2, (c[2] + c[3]) / 2
		sort({ { c[1], c[2], b, a }, f[2], f[3], nil, f[5] }); sort({ { a, b, c[3], c[4] }, f[2], f[3], nil, f[5] })
	end
end
for _, f in faces do sort(f) end
build(town, "Town", TOWN, V(1020, 326, 1020))
for i, list in groups do build(list, "Room", spotCFrame(i), HALF) end
-- The desks: one mesh a kind, standing round 0, 0, 0 and held open the same way; the rest of its kind are copies of the part.
local first = {}
for kind, list in shapesOf do
	build(list, kind, CFrame.Angles(0, math.pi / 4, 0), HALF)
	first[kind] = made[#made]
	first[kind].desks = {}
end
for _, d in desks do
	local m = first[d.kind]
	table.insert(m.desks, d.spot)
	m.part.Archivable = true -- (a copy can only be made of an Archivable part)
	local part = #m.desks == 1 and m.part or m.part:Clone()
	m.part.Archivable, part.Archivable = false, false
	part.CFrame, part.Parent = d.spot * m.cf, folder
end
local images = {}
local function hang(name, cf, half, list, picture_)
	local part = mesh(name, cf, half, function(em, vertex, normal)
		for _, q in list do
			local n, vs, us = normal(q[3]), {}, {}
			for i = 1, 4 do vs[i] = vertex(q[1][i]); us[i] = em:AddUV(q[2][i]) end
			for j = 3, 4 do
				local t = em:AddTriangle(vs[1], vs[j - 1], vs[j])
				em:SetFaceUVs(t, { us[1], us[j - 1], us[j] }); em:SetFaceNormals(t, { n, n, n })
				triangles += 1
			end
		end
	end)
	picture_ = picture_ or name
	if not images[picture_] then
		images[picture_] = AS:CreateEditableImage({ Size = Vector2.new(1024, 1024) })
		images[picture_]:WritePixelsBuffer(Vector2.zero, Vector2.new(1024, 1024), kept[picture_])
	end
	part.TextureContent = Content.fromObject(images[picture_])
	made[#made].picture = picture_
end
hang("rug", TOWN, V(1020, 326, 1020), pictured.rug)
local walls = {}
for _, q in pictured.posters do local i = spotOf(q[1]); walls[i] = walls[i] or {}; table.insert(walls[i], q) end
for i, list in walls do hang("posters", spotCFrame(i), HALF, list) end
if #pictured.board > 0 then hang("board", spotCFrame(8), HALF, pictured.board, "rug") end -- its own piece: hidden while the real writing shows
-- One far-off paper plane, 16 studs across, pointing along -Z, white (its colour is the part's): the same open box keeps it drawn from
-- 1,000 studs and more at Roblox's lowest level, where a real plane stops at 500.
local plane = mesh("plane", CFrame.new(0, -5000, 0), V(1020, 1020, 1020), function(em, _, _)
	local function side(a, b, c) -- both sides of a sheet
		local x, y, z = em:AddVertex(a), em:AddVertex(b), em:AddVertex(c)
		em:AddTriangle(x, y, z); em:AddTriangle(x, z, y)
	end
	local nose = V(0, 0, -10)
	for s = -1, 1, 2 do side(nose, V(8 * s, 1, 8), V(s, 0, 8)); side(nose, V(0, -4, 8), V(s, 0, 8)) end
end)
plane.LocalTransparencyModifier = 1
_G.LIGHT_MADE, _G.LIGHT_IMAGES = made, images
local hide = {}
for _, d in took do
	if not unread[d] then
		table.insert(hide, d)
		for _, k in d:GetChildren() do if k:IsA("Decal") then table.insert(hide, k) end end -- (a hidden piece's stickers are drawn all the same: 2,000 draw calls)
	end
end
_G.LIGHT_TOOK = hide
folder.Parent = workspace
local top = {}
for k, v in count do table.insert(top, { v, k }) end
table.sort(top, function(a, b) return a[1] > b[1] end)
local lines = { ("pieces %d, faces %d (" .. gone .. " out of the room left out), triangles %d, meshes %d, %.0f s"):format(#pieces, #faces, triangles, meshes, os.clock() - started) .. (" (pieces from %.0f, meshes from %.0f)"):format(mark, shaped) }
for k, v in count do if v == 0 and k:find("^%(kept") then table.insert(lines, k) end end
for i = 1, math.min(30, #top) do table.insert(lines, top[i][2] .. " " .. top[i][1]) end
for _, p in folder:GetChildren() do table.insert(lines, p.Name .. " " .. tostring(p.Size)) end
return table.concat(lines, "\n")
