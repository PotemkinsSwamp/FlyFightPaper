-- Planes tear as they are shot (Alan 2026-12-22, his drawing .planning/hit-feedback; "Every tenth"): for each tenth of health lost a
-- bite comes out of the paper, at a spot picked by chance for that life, and that same scrap flutters off. Looks only, on this screen:
-- the crash shapes are the plane's Colliders, untouched. The plane's own pieces are cut here from the meshes they wear (PaperCut),
-- skin and all, so nothing is uploaded and a painted skin tears too. The big skins (their own hulls) don't tear yet.
-- A cut is made once for each piece and set of bites, then shared by every plane; one is made at a time.
local AssetService = game:GetService("AssetService")
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Cut = require(Root.Shared.PaperCut)
local Finished = require(script.Parent.FinishedShape)
local Bites = {}

local REACH = 500 -- studs from the camera: further off nobody sees a hole
local LOOK = 0.1 -- seconds between looks at everyone's health
local PAPER = Color3.fromRGB(246, 243, 230)
local FALL, SCRAP_LIFE = 9, 1.8 -- studs a second a scrap sinks; seconds it is seen
local WING, MIDDLE, NOSE, TAIL = 1.45, 1.05, 0.8, 0.75 -- how big a bite is (studs on the drawn plane, 14 across), from its middle to its edge
local CORNER = 0.002 -- (the specks that hold a cut piece's box at its old size)

Bites.onBite = nil -- function(plane): a bite just came off it

local SLOTS = { wings = true, body = true, nose = true, tail = true }
local sheets = {} -- mesh id -> { triangles = as PaperCut takes them, low, high }, false while loading
local books = {} -- a plane's build -> its bites { slots, a, b, bite, key }
local KEEP = 160 -- cut pieces kept for the next plane torn the same way; the oldest go (a plane wearing one keeps it)
local made, madeOrder = {}, {} -- mesh id | bites -> { paper, rim }, false while cutting
local scraps = {} -- mesh id | bite -> { part, at }
local worn = setmetatable({}, { __mode = "k" }) -- plane -> { look, life, order, count, pieces = { [part] = { mesh, size, whole, key, rim } } }
local falling = {}
local folder

local function template(name)
	local pieces = Root:FindFirstChild("Assets") and Root.Assets:FindFirstChild("AircraftPieces")
	return pieces and pieces:FindFirstChild(name, true)
end

-- One mesh's triangles, each corner with its place on the flat drawing. Waits for the mesh.
local function sheet(mesh, content, name, slot)
	while sheets[mesh] == false do task.wait() end
	if sheets[mesh] then return sheets[mesh] end
	local stand = template(name)
	if not stand then return nil end
	sheets[mesh] = false
	local ok, got = pcall(function()
		local source = AssetService:CreateEditableMeshAsync(content, { FixedSize = true })
		local faces = source:GetFaces()
		local corners = source:BatchGetFaceAttributes(Enum.MeshAttribute.Vertex, faces)
		local uvs = source:BatchGetFaceAttributes(Enum.MeshAttribute.UV, faces)
		local normals = source:BatchGetFaceAttributes(Enum.MeshAttribute.Normal, faces)
		local low, high = Vector3.one * math.huge, -Vector3.one * math.huge
		for _, id in source:GetVertices() do
			local p = source:GetPosition(id)
			low, high = low:Min(p), high:Max(p)
		end
		local grow = stand.Size / (high - low):Max(Vector3.one * 1e-3)
		local triangles = {}
		for i in faces do
			local triangle = {}
			for k = 1, 3 do
				local p = source:GetPosition(corners[i][k])
				local spot = stand.CFrame * ((p - (low + high) / 2) * grow)
				triangle[k] = { p = p, uv = source:GetUV(uvs[i][k]) or Vector2.zero, n = source:GetNormal(normals[i][k]) or Vector3.yAxis,
					a = if slot == "tail" then spot.Z else spot.X, b = if slot == "tail" then spot.Y else spot.Z }
			end
			triangles[i] = triangle
		end
		source:Destroy()
		return { triangles = triangles, low = low, high = high }
	end)
	if not ok then warn("PaperBites " .. name .. ": " .. tostring(got)) end
	sheets[mesh] = ok and got or { triangles = {} } -- (not read, say with no memory left: that piece stays whole)
	return sheets[mesh]
end

-- The spots a plane of this build can lose: on each wing one at the front, two at the back and the tip, one through the middle, one on
-- each side of the nose, two on the tail. More than the nine that go, and none so deep that two would cut a wing off.
local function bookOf(build)
	while books[build] == false do task.wait() end
	if books[build] then return books[build] end
	books[build] = false
	local part = string.split(build, "|")
	local body, nose, wings, tail = part[1], part[2], part[3], part[4]
	for slot, id in { wings = wings, nose = nose, tail = tail } do -- (all asked for at once)
		local set = id and template(id)
		for _, child in set and set:GetChildren() or {} do
			if child:IsA("MeshPart") then task.spawn(sheet, child.MeshId, child.MeshContent, child.Name, slot) end
		end
	end
	local function paper(slot, id)
		local set, all = template(id), {}
		for _, child in set and set:GetChildren() or {} do
			if child:IsA("MeshPart") and (child:GetAttribute("Region") == "paper" or child:GetAttribute("Region") == "cardboard") then
				local got = sheet(child.MeshId, child.MeshContent, child.Name, slot)
				if got then table.insert(all, { child = child, triangles = got.triangles }) end
			end
		end
		return all
	end
	local list = {}
	local function add(slots, a, b, radius)
		local key = #list + 1
		list[key] = { slots = slots, bite = Cut.bite(a, b, radius, Random.new(key * 31 + 7)), key = key }
	end
	for _, w in paper("wings", wings) do
		if w.child:GetAttribute("Region") ~= "paper" then continue end
		local side = math.sign(w.child.Position.X)
		local across = w.child.Size.X
		for _, spot in { { 0.5, 1 }, { 0.36, 2 }, { 0.74, 2 } } do
			local a = side * spot[1] * across
			local front, back = Cut.reach(w.triangles, a)
			if front then add({ wings = true }, a, if spot[2] == 1 then front else back, math.min(WING, (back - front) * 0.36)) end
		end
		local front, back = Cut.reach(w.triangles, side * 0.97 * across)
		if front then add({ wings = true }, side * across, front + (back - front) * 0.7, WING) end
	end
	add({ wings = true, body = true }, 0, 0.6, MIDDLE)
	for _, n in paper("nose", nose) do
		local middle = n.child.Position.Z
		local low, high = Cut.reach(n.triangles, middle, true)
		if low then add({ nose = true }, if n.child.Position.X < 0 then low else high, middle, NOSE) end
	end
	local fins = paper("tail", tail)
	if fins[1] then
		local fin = fins[1].child
		local high = fin.Position.Y + fin.Size.Y / 2
		local _, back = Cut.reach(fins[1].triangles, high - fin.Size.Y * 0.2, true)
		if back then add({ tail = true }, back, high - fin.Size.Y * 0.12, TAIL) end
		local front = Cut.reach(fins[1].triangles, high - fin.Size.Y * 0.5, true)
		if front then add({ tail = true }, front, high - fin.Size.Y * 0.5, TAIL * 0.85) end
	end
	books[build] = list
	return list
end

-- A finished part from triangles. `box`: its low and high corners are kept (specks there), so it wears another part's Size and place;
-- else it is centred on itself. `back`: more triangles, seen from behind (the paper's white inside).
local function shape(triangles, box, back)
	local spots, uvs, normals, count = {}, {}, {}, 0
	local function corner(p, uv, n) count += 1; spots[count], uvs[count], normals[count] = p, uv, n end
	for _, t in triangles do for _, c in t do corner(c.p, c.uv, c.n) end end
	for _, t in back or {} do for k = 3, 1, -1 do corner(t[k].p, t[k].uv, -t[k].n) end end
	if count == 0 then return nil end
	local low, high = Vector3.one * math.huge, -Vector3.one * math.huge
	if box then
		low, high = box.low, box.high
		for _, at in { low, high } do
			local inward = if at == low then CORNER else -CORNER
			corner(at, Vector2.zero, Vector3.yAxis); corner(at + Vector3.new(inward, 0, 0), Vector2.zero, Vector3.yAxis); corner(at + Vector3.new(0, 0, inward), Vector2.zero, Vector3.yAxis)
		end
	else
		for _, p in spots do low, high = low:Min(p), high:Max(p) end
	end
	local middle = (low + high) / 2
	for i, p in spots do spots[i] = p - middle end
	local mesh = assert(AssetService:CreateEditableMesh(), "no editable mesh memory")
	local vertex = mesh:BatchAdd(Enum.MeshAttribute.Vertex, spots)
	local uv = mesh:BatchAdd(Enum.MeshAttribute.UV, uvs)
	local normal = mesh:BatchAdd(Enum.MeshAttribute.Normal, normals)
	local faces, faceUv, faceNormal = {}, {}, {}
	for i = 1, count, 3 do
		local k = (i + 2) / 3
		faces[k], faceUv[k], faceNormal[k] = { vertex[i], vertex[i + 1], vertex[i + 2] }, { uv[i], uv[i + 1], uv[i + 2] }, { normal[i], normal[i + 1], normal[i + 2] }
	end
	local ids = mesh:BatchAdd(Enum.MeshAttribute.Face, faces)
	mesh:BatchSetFaceAttributes(ids, faceUv)
	mesh:BatchSetFaceAttributes(ids, faceNormal)
	local part = Finished(mesh)
	part.CanCollide, part.CanTouch, part.CanQuery, part.Massless = false, false, false, true
	return part, middle
end

local function hits(got, slot, bite) -- could this bite touch this mesh?
	if not bite.slots[slot] then return false end
	local b = bite.bite
	if not got.box then
		local box = { math.huge, -math.huge, math.huge, -math.huge }
		for _, t in got.triangles do for _, c in t do box = { math.min(box[1], c.a), math.max(box[2], c.a), math.min(box[3], c.b), math.max(box[4], c.b) } end end
		got.box = box
	end
	return b.a + b.radius > got.box[1] and b.a - b.radius < got.box[2] and b.b + b.radius > got.box[3] and b.b - b.radius < got.box[4]
end

-- The piece with these bites out of it, and the white torn rim (with the paper's white inside, seen through the holes). `from`: the
-- triangles this plane's piece was cut to before, so only the new bites are torn; also returns where it got to. A bite a frame.
local function cut(got, bites, key, plain, from)
	while made[key] == false do task.wait() end
	if made[key] then return made[key] end
	made[key] = false
	local upTo
	local ok, result = pcall(function()
		local stays, rim, had = got.triangles, {}, {}
		if from then stays, rim, had = from.stays, from.rim, from.had end
		upTo = { had = {} }
		for i, bite in bites do
			upTo.had[bite.key] = true
			if had[bite.key] then continue end
			if i > 1 then task.wait() end
			local white
			rim = Cut.tear(rim, bite.bite)
			stays, _, white = Cut.tear(stays, bite.bite)
			table.move(white, 1, #white, #rim + 1, rim)
		end
		stays, rim = Cut.tidy(stays, rim)
		upTo.stays, upTo.rim = stays, rim
		if #stays == 0 then return nil end
		local paper = shape(stays, got)
		if plain then return { paper = paper } end
		local edge = shape(rim, got, stays)
		edge.Name, edge.Color, edge.Material = "TornEdge", PAPER, Enum.Material.SmoothPlastic
		return { paper = paper, rim = edge }
	end)
	if not ok then warn("PaperBites cut: " .. tostring(result)) end
	made[key] = ok and result or nil
	if made[key] then table.insert(madeOrder, key) end
	if #madeOrder > KEEP then made[table.remove(madeOrder, 1)] = nil end
	return ok and result or nil, ok and upTo or nil
end

-- The scrap itself, printed like the piece it came from, left behind to sink and tumble.
local function drop(part, mesh, got, bite, velocity)
	local key = mesh .. "|" .. bite.key
	if scraps[key] == nil then
		scraps[key] = false
		local _, off = Cut.tear(got.triangles, bite.bite)
		local ok, made_, at = pcall(shape, off)
		if ok and made_ then scraps[key] = { part = made_, at = at - (got.low + got.high) / 2, size = made_.Size } end
	end
	local scrap = scraps[key]
	if not scrap or not part.Parent then return end
	local grow = part.Size / (got.high - got.low):Max(Vector3.one * 1e-3)
	local one = scrap.part:Clone()
	one.Name, one.Anchored, one.CastShadow, one.Color, one.Material = "PaperScrap", true, false, part.Color, part.Material
	one.Size = scrap.size * grow
	one.CFrame = part.CFrame * CFrame.new(scrap.at * grow)
	local look = part:FindFirstChildOfClass("SurfaceAppearance")
	if look then look:Clone().Parent = one end
	one.Parent = folder
	table.insert(falling, { part = one, at = one.CFrame, size = one.Size, born = os.clock(), phase = math.random() * 6, velocity = velocity * 0.25,
		spin = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 9 })
end

local function mend(state)
	for part, piece in state.pieces do
		if piece.rim then piece.rim:Destroy() end
		if piece.key and part.Parent and piece.whole then
			part:ApplyMesh(piece.whole)
			part.Size = piece.size
		end
	end
	table.clear(state.pieces)
end

-- Gives every piece of the plane the bites it should show now. Runs on its own thread, one plane at a time.
local function dress(plane, state, count)
	local look = state.look
	local book = bookOf(look:GetAttribute("Build") or "")
	if #book == 0 then state.shown = count return end
	state.order = state.order or Cut.order(book, state.seed)
	local fresh, gone = {}, {}
	for i = 1, math.min(count, #state.order) do
		gone[state.order[i].key] = state.order[i]
		if i > state.shown then fresh[state.order[i].key] = true end
	end
	local root = plane:FindFirstChild("Root")
	for _, part in look:GetChildren() do
		if plane.Parent == nil or look.Parent == nil then return end
		local slot, name = string.match(part.Name, "^([^-]+)%-(.+)$")
		if not (part:IsA("MeshPart") and SLOTS[slot]) then continue end
		local piece = state.pieces[part]
		if piece and piece.key and part.MeshId ~= "" then piece = nil end -- (another skin was put on it since: its new mesh is whole)
		if not piece then
			local old = state.pieces[part]
			if old and old.rim then old.rim:Destroy() end
			if part.MeshId == "" then continue end
			local whole = part:Clone()
			whole:ClearAllChildren()
			piece = { mesh = part.MeshId, content = part.MeshContent, size = part.Size, whole = whole }
			state.pieces[part] = piece
		end
		local got = sheet(piece.mesh, piece.content, name, slot)
		if not got then continue end
		local bites, keys = {}, {}
		for key, bite in gone do if hits(got, slot, bite) then table.insert(bites, bite) end end
		table.sort(bites, function(x, y) return x.key < y.key end)
		for i, bite in bites do keys[i] = bite.key end
		local key = #bites > 0 and piece.mesh .. "|" .. table.concat(keys, ",") or nil
		if key == piece.key then continue end
		local from = piece.cut
		for had in from and from.had or {} do if not gone[had] then from = nil; break end end -- (mended since: from the whole piece)
		local torn, upTo
		if key then torn, upTo = cut(got, bites, key, part:GetAttribute("Region") == "sticker", from) end -- (a sticker shows the wing's own rim)
		if part.Parent ~= look or key and not torn then continue end
		if piece.rim then piece.rim:Destroy(); piece.rim = nil end
		part:ApplyMesh(torn and torn.paper or piece.whole)
		part.Size = piece.size
		piece.key, piece.cut = key, upTo
		if torn and torn.rim then
			local rim = torn.rim:Clone()
			rim:SetAttribute("TornEdge", true)
			rim.Size, rim.CFrame, rim.Anchored, rim.LocalTransparencyModifier = part.Size, part.CFrame, part.Anchored, part.LocalTransparencyModifier
			rim.Parent = look
			if root and not part.Anchored then
				local weld = Instance.new("WeldConstraint")
				weld.Part0, weld.Part1, weld.Parent = root, rim, rim
			end
			piece.rim = rim
		end
		if part:GetAttribute("Region") ~= "sticker" and part.Transparency < 1 then
			for _, bite in bites do
				if fresh[bite.key] then drop(part, piece.mesh, got, bite, root and root.AssemblyLinearVelocity or Vector3.zero) end
			end
		end
	end
	if count > state.shown and Bites.onBite then Bites.onBite(plane) end
	state.shown = count
end

local function shareOf(plane)
	return (plane:GetAttribute("Health") or 1) / math.max(1, plane:GetAttribute("MaxHealth") or 1)
end
local function big(look) -- its paper hides under a whole-shape skin
	for _, part in look:GetChildren() do if part:GetAttribute("SkinHidden") then return true end end
	return false
end

-- Reads a plane's meshes before anybody hurts it, so its first bite comes at once.
local warmed = setmetatable({}, { __mode = "k" })
local function warm(parts)
	warmed[parts] = true
	task.spawn(bookOf, parts:GetAttribute("Build") or "")
	task.delay(3, function() -- (its skin is on by then)
		for _, part in parts:GetChildren() do
			local slot, name = string.match(part.Name, "^([^-]+)%-(.+)$")
			if part:IsA("MeshPart") and SLOTS[slot] and part.MeshId ~= "" and not part:GetAttribute("SkinHidden") then
				sheet(part.MeshId, part.MeshContent, name, slot)
				task.wait()
			end
		end
	end)
end

local queue, working = {}, false
local function work()
	if working then return end
	working = true
	while #queue > 0 do
		local plane = table.remove(queue, 1)
		local state = worn[plane]
		if state then
			state.waiting = false
			if plane.Parent and state.look.Parent == plane then
				local ok, why = pcall(dress, plane, state, state.count)
				if not ok then state.shown = state.count; warn("PaperBites: " .. tostring(why)) end -- (not tried again until the next bite)
			end
		end
		task.wait()
	end
	working = false
end

local clock = 0
local function look(dt)
	clock += dt
	if clock < LOOK then return end
	clock = 0
	local eye = workspace.CurrentCamera.CFrame.Position
	for _, plane in workspace.Planes:GetChildren() do
		local parts, root = plane:FindFirstChild("Appearance"), plane:FindFirstChild("Root")
		if not (parts and root) or plane:GetAttribute("State") == "DESTROYED" then continue end -- (its pieces fall as they are)
		if not warmed[parts] and (root.Position - eye).Magnitude < REACH then warm(parts) end
		local state, life = worn[plane], plane:GetAttribute("Life")
		if state and state.look ~= parts then state = nil end -- (rebuilt whole)
		local count = Root:GetAttribute("DevTorn") or Cut.count(shareOf(plane))
		if state and state.life ~= life then mend(state); state = nil end
		if not state then
			if count == 0 then worn[plane] = nil; continue end
			local seed = tonumber(life) or 0
			for i = 1, #plane.Name do seed = (seed * 31 + string.byte(plane.Name, i)) % 2 ^ 31 end
			state = { look = parts, life = life, seed = seed, count = 0, shown = 0, pieces = {} }
			worn[plane] = state
		end
		if count == state.count and state.shown == count or (root.Position - eye).Magnitude > REACH then continue end
		if big(parts) then count = 0 end
		state.count = count
		if count ~= state.shown and not state.waiting then
			state.waiting = true
			table.insert(queue, plane)
			task.spawn(work)
		end
	end
end

local function flutter(dt)
	for i = #falling, 1, -1 do
		local bit = falling[i]
		local age = os.clock() - bit.born
		if age > SCRAP_LIFE then bit.part:Destroy(); table.remove(falling, i); continue end
		bit.velocity *= math.exp(-2.5 * dt)
		local sway = Vector3.new(math.sin(age * 5 + bit.phase), 0, math.cos(age * 4 + bit.phase)) * 4
		bit.at = CFrame.new(bit.at.Position + (bit.velocity + sway - Vector3.yAxis * FALL * math.min(1, age * 3)) * dt)
			* bit.at.Rotation * CFrame.Angles(bit.spin.X * dt, bit.spin.Y * dt, bit.spin.Z * dt)
		bit.part.CFrame = bit.at
		bit.part.Transparency = math.clamp((age - SCRAP_LIFE + 0.4) / 0.4, 0, 1)
	end
end

function Bites.start()
	folder = Instance.new("Folder")
	folder.Name, folder.Parent = "PaperScraps", workspace
	RunService.Heartbeat:Connect(look)
	RunService.RenderStepped:Connect(flutter)
end
Bites.test = { dress = dress, book = bookOf, order = Cut.order } -- (Studio previews)

return Bites
