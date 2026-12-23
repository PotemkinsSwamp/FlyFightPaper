-- A trail's small balls and sparks, flown in clumps: a row of config/trails.json with `join` = how many go in one. On their own a big
-- trail's 240 loose pieces had to be moved and resized every frame, which was nearly all it cost (Coin Spray 4.5 ms a frame on Alan's PC,
-- 2026-12-23). A clump is `join` pieces born one after the other; it is built once at every 24th of a second of its life, and in flight one
-- shape takes the last one's place while the whole clump rides the path, falls and is blown along. The same sizes, colours, lives, spread,
-- drift and spin as loose pieces (PlaneTrails.newPiece, piecePose); those fly until the shapes are built, and where they can't be.
local AssetService = game:GetService("AssetService")
local Finished = require(script.Parent.FinishedShape)
local Joined = {}

local PAGES, KINDS = 24, 2 -- shapes a second of a clump's life; different clumps of a row (each flies rolled its own way round)
local SPEED = 105 -- studs a second the clumps are built for; a plane with another speed of its own stretches them a little
local building = false -- one row at a time: a shape still being built needs one of the client's few growable meshes
local books = {} -- row -> its shapes, or false while they are being built (and for good if they can't be)

-- Where a clump's pieces are `age` seconds after its first one came out: each(at, size, turn, colour's number). The clump's zero is where
-- that first one would be if it had only ridden the path and fallen; the later ones came out further on (-Z).
function Joined.pieces(spec, kind, age, sizeAt, each)
	local dice = Random.new(kind * 7919 + spec.rate)
	for i = 0, spec.join - 1 do
		local later = (i + dice:NextNumber()) / spec.rate
		local a, reach = dice:NextNumber(0, 2 * math.pi), spec.spread * math.sqrt(dice:NextNumber())
		local drift = dice:NextUnitVector() * dice:NextNumber(0, spec.drift or 0)
		local lift = if spec.sprayLift then (spec.sprayLift[2] - spec.sprayLift[1]) * dice:NextNumber(-0.5, 0.5) else 0
		local up = dice:NextNumber(0, 2 * math.pi) -- (a clump is rolled, so its own up may be any way)
		local life = dice:NextNumber(spec.life[1], spec.life[2]) / (spec.travel or 1)
		local size = spec.size[1] + (spec.size[2] - spec.size[1]) * dice:NextNumber() ^ 2 -- more small ones than big
		local tint = dice:NextInteger(1, #spec.colors)
		local axis, start = dice:NextUnitVector(), dice:NextNumber(0, 2 * math.pi)
		local spin = math.rad(spec.spin or 0) * dice:NextNumber(0.5, 1) * (dice:NextInteger(0, 1) * 2 - 1)
		local own = age - later
		local k = own / life
		if own < 0 or k >= 1 then continue end
		local out = Vector3.new(math.cos(a) * reach, math.sin(a) * reach, 0)
		if spec.travel then out *= 0.42 + k end
		each(out + (drift + Vector3.new(math.cos(up), math.sin(up), 0) * lift) * own - Vector3.zAxis * (later * (spec.travel or 1) * SPEED),
			math.max(size * sizeAt(spec, k), 0.02), CFrame.fromAxisAngle(axis, start + spin * own), tint)
	end
end

-- One piece's corners, their way out (for its shading) and its faces, one stud big. A ball is eight-sided: these are a few pixels wide.
local function solid(unit, round)
	local at, faces = {}, {}
	if not round then
		for x = -1, 1, 2 do for y = -1, 1, 2 do for z = -1, 1, 2 do table.insert(at, Vector3.new(x, y, z) * unit / 2) end end end
		for _, q in { { 1, 2, 4, 3 }, { 5, 7, 8, 6 }, { 1, 5, 6, 2 }, { 3, 4, 8, 7 }, { 1, 3, 7, 5 }, { 2, 6, 8, 4 } } do
			table.insert(faces, { q[1], q[2], q[3] }); table.insert(faces, { q[1], q[3], q[4] })
		end
		return at, faces
	end
	local sides, bands = 8, 5
	at[1], at[2] = Vector3.yAxis / 2, -Vector3.yAxis / 2
	local function id(b, j) return 2 + (b - 1) * sides + j % sides + 1 end
	for b = 1, bands - 1 do
		for j = 0, sides - 1 do
			local up, turn = b / bands * math.pi, j / sides * 2 * math.pi
			table.insert(at, Vector3.new(math.sin(up) * math.cos(turn), math.cos(up), math.sin(up) * math.sin(turn)) / 2)
		end
	end
	for j = 0, sides - 1 do
		table.insert(faces, { 1, id(1, j + 1), id(1, j) }); table.insert(faces, { 2, id(bands - 1, j), id(bands - 1, j + 1) })
		for b = 2, bands - 1 do
			table.insert(faces, { id(b - 1, j), id(b - 1, j + 1), id(b, j + 1) }); table.insert(faces, { id(b - 1, j), id(b, j + 1), id(b, j) })
		end
	end
	return at, faces
end

local function page(spec, kind, age, sizeAt, corners, sides, round, material, setup)
	local at, ways, colors, faces, inks, normals = {}, {}, {}, {}, {}, {}
	Joined.pieces(spec, kind, age, sizeAt, function(middle, size, turn, tint)
		local first = #at
		local rgb = spec.colors[tint]
		table.insert(colors, Color3.fromRGB(rgb[1], rgb[2], rgb[3]))
		for _, c in corners do
			table.insert(at, middle + turn:VectorToWorldSpace(c) * size)
			if round then table.insert(ways, c.Unit) end
		end
		for _, f in sides do
			table.insert(faces, { f[1] + first, f[2] + first, f[3] + first })
			table.insert(inks, #colors)
		end
	end)
	if #at == 0 then return nil end
	local mesh = assert(AssetService:CreateEditableMesh(), "no editable mesh memory")
	local corner = mesh:BatchAdd(Enum.MeshAttribute.Vertex, at)
	local clear = table.create(#colors, 1)
	local ink = mesh:BatchAdd(Enum.MeshAttribute.Color, colors, clear)
	local way = if round then mesh:BatchAdd(Enum.MeshAttribute.Normal, ways) else nil
	for i, f in faces do
		inks[i] = { ink[inks[i]], ink[inks[i]], ink[inks[i]] }
		if way then normals[i] = { way[f[1]], way[f[2]], way[f[3]] } end
		faces[i] = { corner[f[1]], corner[f[2]], corner[f[3]] }
	end
	local made = mesh:BatchAdd(Enum.MeshAttribute.Face, faces)
	mesh:BatchSetFaceAttributes(made, inks)
	if way then mesh:BatchSetFaceAttributes(made, normals) end
	local part = Finished(mesh)
	part.Color, part.Material = Color3.new(1, 1, 1), material -- (white: its own colour dims the ones painted on it)
	setup(part)
	return { part = part, full = part.Size, free = {} }
end

-- A row's shapes, or nil: not asked to be joined, not built yet, or no room for them.
function Joined.book(spec, unit, round, sizeAt, material, setup)
	if not spec.join then return nil end
	if books[spec] ~= nil then return books[spec] or nil end
	books[spec] = false
	task.spawn(function()
		while building do task.wait() end
		building = true
		local ok, why = pcall(function()
			local corners, sides = solid(unit, round)
			local life = spec.life[2] / (spec.travel or 1) + spec.join / spec.rate
			local book = { life = life, kinds = {} }
			for kind = 1, KINDS do
				local pages = {}
				for p = 1, math.ceil(life * PAGES) do
					pages[p] = page(spec, kind, (p - 0.5) / PAGES, sizeAt, corners, sides, round, material, setup) or false
				end
				book.kinds[kind] = pages
			end
			books[spec] = book
		end)
		building = false
		if not ok then warn("Trail pieces fly loose: " .. tostring(why)) end
	end)
	return nil
end

-- The shape of a clump this old (false: nothing of it to see).
function Joined.page(book, kind, age) return book.kinds[kind][math.floor(age * PAGES) + 1] or false end
Joined.kinds, Joined.speed = KINDS, SPEED

return Joined
