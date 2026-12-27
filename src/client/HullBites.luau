-- Bites out of the big skins (PaperBites does the rest; Alan 2026-12-24: "all the skins need to have the tearing effect"). A hull is one
-- mesh of 1,600 to 8,000 faces, so only the faces a bite touches are cut again: they are taken out of the mesh and what is left of
-- them put back. Points, seams and bones stay the skin's own, so the Dragon's and the Ninja's torn wings still beat.
-- The flat drawing the bites are placed on is the skin seen from above, in its own units: a = across, b = nose (low) to tail (high).
local AssetService = game:GetService("AssetService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Cut = require(Root.Shared.PaperCut)
local Shapes = require(Root.Shared.SkinFit).shapes
local Finished = require(script.Parent.FinishedShape)
local Hull = {}

local BITE, MIDDLE = 0.105, 0.075 -- how big a bite is against the skin's width, from its middle to its edge
local CORNER = 0.002
local CLOTH = { ninja = true } -- its tail end is a scarf: a bite there cuts the end off
local FACES = 1500 -- faces looked through before a breath, so no frame is long
local loaded = {} -- skin -> { book, pieces }, false while loading

-- Can this piece of skin `id` tear? (Not its guns, its lights in the air or its flames.)
function Hull.tears(id, name)
	local shape = Shapes[id]
	return shape and shape.pieces[name] ~= nil and name ~= shape.hitPiece and not name:match("^stone") and name ~= "flames"
end

-- (`fixed`: only to read it. It takes the room of its own faces; one that can change takes a whole share, and a client has about eight: the Mech's 13 pieces never fitted)
local function open(content, fixed) return assert(AssetService:CreateEditableMeshAsync(content, { FixedSize = fixed == true }), "no editable mesh memory") end

local function read(shape, name, part)
	local box, mesh = shape.pieces[name], open(part.MeshContent, true)
	local got = { mesh = part.MeshId, content = part.MeshContent, near = {}, triangles = {}, p = {}, at = {}, a = {}, b = {} } -- (at: on the drawing, with its height)
	got.v = mesh:BatchGetFaceAttributes(Enum.MeshAttribute.Vertex, mesh:GetFaces())
	local low, high = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, id in mesh:GetVertices() do
		local p = mesh:GetPosition(id)
		got.p[id] = p
		low, high = low:Min(p), high:Max(p)
	end
	got.low, got.high = low, high
	local from, to = Vector3.new(table.unpack(box.min)), Vector3.new(table.unpack(box.max))
	local grow, middle = (to - from) / (high - low):Max(Vector3.one * 1e-3), (low + high) / 2
	for id, p in got.p do
		local at = (from + to) / 2 + (p - middle) * grow
		got.at[id], got.a[id], got.b[id] = at, at.X, at.Z
	end
	got.bones = #mesh:GetBones() > 0
	return got, mesh
end

-- Where skin `id` can lose a piece, and its meshes made ready for it. `parts`: piece name -> the part that wears it, whole. Waits.
function Hull.load(id, parts)
	while loaded[id] == false do task.wait() end
	if loaded[id] then return loaded[id] end
	loaded[id] = false
	local open_ = {}
	local ok, result = pcall(function()
		local shape, pieces = Shapes[id], {}
		for name, part in parts do
			pieces[name], open_[name] = read(shape, name, part)
			task.wait()
		end
		-- Where the skin starts and ends along one line, over all its pieces.
		local function reach(at, across)
			local low, high
			for _, got in pieces do
				local u, w = if across then got.b else got.a, if across then got.a else got.b
				for i, f in got.v do
					for k = 1, 3 do
						local p, q = f[k], f[k % 3 + 1]
						if (u[p] - at) * (u[q] - at) <= 0 and u[p] ~= u[q] then
							local x = w[p] + (w[q] - w[p]) * (at - u[p]) / (u[q] - u[p])
							low, high = math.min(low or x, x), math.max(high or x, x)
						end
					end
					if i % FACES == 0 then task.wait() end
				end
			end
			return low, high
		end
		local wide, front, back = 0, math.huge, -math.huge
		for _, got in pieces do
			for p, a in got.a do wide, front, back = math.max(wide, a), math.min(front, got.b[p]), math.max(back, got.b[p]) end
		end
		local long, book = back - front, {}
		local function add(a, b, radius)
			local key = #book + 1
			book[key] = { bite = Cut.bite(a, b, radius, Random.new(key * 31 + 7)), key = key }
		end
		for _, side in { -1, 1 } do
			for _, spot in { { 0.52, 1 }, { 0.36, 2 }, { 0.76, 2 } } do
				local low, high = reach(side * spot[1] * wide)
				if low then add(side * spot[1] * wide, if spot[2] == 1 then low else high, math.min(BITE * 2 * wide, (high - low) * 0.36)) end
			end
			local low, high = reach(side * 0.95 * wide)
			if low then add(side * 0.98 * wide, (low + high) / 2, BITE * 2 * wide) end
			for _, spot in { if side < 0 then 0.17 else 0.24, if side < 0 then 0.86 else 0.92 } do -- beside the nose, beside the tail
				if CLOTH[id] and spot > 0.5 then continue end
				local left, right = reach(front + spot * long, true)
				if left then add(if side < 0 then left else right, front + spot * long, math.min(BITE * 1.6 * wide, (right - left) * 0.36)) end
			end
		end
		add(0, front + 0.6 * long, MIDDLE * 2 * wide)
		-- Nothing may come loose, even with every spot gone.
		local cubes, bites = Cut.cubes(0.2), {} -- (coarse: a skin's shells that sit against each other, a hair apart, are one)
		for _, got in pieces do
			for i, f in got.v do
				Cut.fill(cubes, got.at[f[1]], got.at[f[2]], got.at[f[3]])
				if i % 500 == 0 then task.wait() end
			end
		end
		for i, one in book do bites[i] = one.bite end
		Cut.hold(cubes, bites, task.wait)
		-- The faces each bite touches.
		for name, got in pieces do
			local mesh, wanted, list = open_[name], {}, {}
			for i, f in got.v do
				local a1, a2, a3, b1, b2, b3 = got.a[f[1]], got.a[f[2]], got.a[f[3]], got.b[f[1]], got.b[f[2]], got.b[f[3]]
				local lowA, highA, lowB, highB = math.min(a1, a2, a3), math.max(a1, a2, a3), math.min(b1, b2, b3), math.max(b1, b2, b3)
				for _, one in book do
					local bite = one.bite
					if lowA < bite.a + bite.radius and highA > bite.a - bite.radius and lowB < bite.b + bite.radius and highB > bite.b - bite.radius then
						got.near[one.key] = got.near[one.key] or {}
						table.insert(got.near[one.key], i)
						if not wanted[i] then wanted[i] = true; table.insert(list, i) end
					end
				end
				if i % FACES == 0 then task.wait() end
			end
			local faces, ids = mesh:GetFaces(), {}
			for k, i in list do ids[k] = faces[i] end
			if #ids > 0 then
				local uvs, normals = mesh:BatchGetFaceAttributes(Enum.MeshAttribute.UV, ids), mesh:BatchGetFaceAttributes(Enum.MeshAttribute.Normal, ids)
				for k, i in list do
					local triangle = { steep = Cut.steep(got.at[got.v[i][1]], got.at[got.v[i][2]], got.at[got.v[i][3]], Vector3.yAxis) }
					for c = 1, 3 do
						local at = got.v[i][c]
						triangle[c] = { root = at, p = got.p[at], uv = mesh:GetUV(uvs[k][c]) or Vector2.zero, n = mesh:GetNormal(normals[k][c]) or Vector3.yAxis, a = got.a[at], b = got.b[at] }
					end
					got.triangles[i] = triangle
					if k % FACES == 0 then task.wait() end
				end
			end
			got.a, got.b, got.p, got.at = nil, nil, nil, nil
		end
		return { book = book, pieces = pieces }
	end)
	for _, mesh in open_ do mesh:Destroy() end
	if not ok then warn("HullBites " .. id .. ": " .. tostring(result)) end
	loaded[id] = ok and result or nil -- (the room for shapes was full: this plane flies whole, and the next one tries again)
	return loaded[id] or { book = {}, pieces = {} }
end

-- The book for one plane: without the spots its guns hang from, or a gun would be left in the air.
function Hull.clear(id, book, look)
	local name = if look:FindFirstChild("Skin-body") then "body" else "whole"
	local hull, box = look:FindFirstChild("Skin-" .. name), Shapes[id].pieces[name]
	if not hull then return book end
	local from, to = Vector3.new(table.unpack(box.min)), Vector3.new(table.unpack(box.max))
	local free = {}
	for _, one in book do
		local bite, hangs = one.bite, false
		for _, gun in look:GetChildren() do
			if not gun:IsA("BasePart") or gun:GetAttribute("SkinHidden") or not (gun.Name:match("^SkinMount") or gun.Name:lower():match("gun%d")) then continue end
			local at = hull.CFrame:PointToObjectSpace(gun.Position) / hull.Size * (to - from) + (from + to) / 2
			if (at.X - bite.a) ^ 2 + (at.Z - bite.b) ^ 2 < (bite.radius * 1.1) ^ 2 then hangs = true; break end
		end
		if not hangs then table.insert(free, one) end
	end
	return free
end

-- The triangles one bite takes off a piece.
function Hull.off(got, bite)
	local near = {}
	for k, i in got.near[bite.key] do near[k] = got.triangles[i] end
	local _, off = Cut.tear(near, bite.bite)
	return off
end

-- `list` of triangles into an open mesh; a corner that is one of its own points keeps it, a new one takes the bones of the one it came from.
local function add(mesh, got, list)
	local spots, uvs, normals, from, count = {}, {}, {}, {}, 0
	for _, t in list do
		for _, c in ipairs(t) do
			count += 1
			spots[count], uvs[count], normals[count], from[count] = c.p, c.uv, c.n, c.root
		end
	end
	for _, at in { got.low, got.high } do -- specks that hold its box at its old size
		local inward = if at == got.low then CORNER else -CORNER
		for _, p in { at, at + Vector3.new(inward, 0, 0), at + Vector3.new(0, 0, inward) } do
			count += 1
			spots[count], uvs[count], normals[count], from[count] = p, Vector2.zero, Vector3.yAxis, got.v[1][1]
		end
	end
	local points = mesh:BatchAdd(Enum.MeshAttribute.Vertex, spots)
	local uv, normal = mesh:BatchAdd(Enum.MeshAttribute.UV, uvs), mesh:BatchAdd(Enum.MeshAttribute.Normal, normals)
	if got.bones then
		for i, point in points do
			mesh:SetVertexBones(point, mesh:GetVertexBones(from[i]))
			mesh:SetVertexBoneWeights(point, mesh:GetVertexBoneWeights(from[i]))
		end
	end
	local faces, faceUv, faceNormal = {}, {}, {}
	for i = 1, count, 3 do
		local k = (i + 2) / 3
		faces[k], faceUv[k], faceNormal[k] = { points[i], points[i + 1], points[i + 2] }, { uv[i], uv[i + 1], uv[i + 2] }, { normal[i], normal[i + 1], normal[i + 2] }
	end
	local ids = mesh:BatchAdd(Enum.MeshAttribute.Face, faces)
	mesh:BatchSetFaceAttributes(ids, faceUv)
	mesh:BatchSetFaceAttributes(ids, faceNormal)
	mesh:RemoveUnused()
end

-- The piece with these bites out of it, and the triangles of its white rim (or, for a skin with bones, the rim itself). Waits.
function Hull.cut(got, bites)
	local seen, stays, rim = {}, {}, {}
	for _, bite in bites do
		for _, i in got.near[bite.key] do
			if not seen[i] then seen[i] = true; table.insert(stays, got.triangles[i]) end
		end
	end
	for i, bite in bites do
		if i > 1 then task.wait() end
		local white
		rim = Cut.tear(rim, bite.bite)
		stays, _, white = Cut.tear(stays, bite.bite)
		table.move(white, 1, #white, #rim + 1, rim)
	end
	local rest = {}
	for i, f in got.v do if not seen[i] then rest[f[1]], rest[f[2]], rest[f[3]] = true, true, true end end
	stays, rim = Cut.tidy(stays, rim, function(c) return not c.torn and rest[c.root] end, 0.03) -- (flecks only: a whole shell can sit against the next without sharing a point)
	local mesh = open(got.content)
	local faces = mesh:GetFaces()
	for i in seen do mesh:RemoveFace(faces[i]) end
	add(mesh, got, stays)
	local paper = Finished(mesh)
	if not got.bones then return paper, rim end
	local bare = open(got.content)
	for i, face in bare:GetFaces() do
		bare:RemoveFace(face)
		if i % FACES == 0 then task.wait() end
	end
	add(bare, got, rim)
	return paper, nil, Finished(bare)
end

return Hull
