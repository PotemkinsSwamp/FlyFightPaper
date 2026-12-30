-- Planes tear as they are shot (Alan 2026-12-22, his drawing .planning/hit-feedback; "Every tenth"): for each tenth of health lost a
-- bite comes out of the paper, at a spot picked by chance for that life, and that same scrap flutters off. Looks only, on this screen:
-- the crash shapes are the plane's Colliders, untouched. The plane's own pieces are cut here from the meshes they wear (PaperCut; the
-- big skins' hulls: HullBites), skin and all, so nothing is uploaded.
-- A cut is made once for each piece and set of bites, then shared by every plane. Each plane's next bite is made ahead, so it comes off
-- on the frame its health drops, with its sound (HitFeel).
-- At the desk the pieces come back one by one: Bites.mender, for DeskCare.
local AssetService = game:GetService("AssetService")
local RunService = game:GetService("RunService")
local Root = game:GetService("ReplicatedStorage"):WaitForChild("FlyFightPaper")
local Cut = require(Root.Shared.PaperCut)
local Aircraft = require(Root.Shared.Aircraft)
local Bent = {} -- mesh id -> a bent piece (its part's condition, PlaneLooks): its centre and size, not today's
for _, one in require(Root.Generated.PartConditions).pieces do Bent[string.format("%d", one.mesh)] = one end
local Finished = require(script.Parent.FinishedShape)
local Hull = require(script.Parent.HullBites)
local HullMotion = require(script.Parent.HullMotion)
local Cloth = require(script.Parent.FittedMotion)
local Bites = {}

local REACH = 500 -- studs from the camera: further off nobody sees a hole
local LOOK = 0.1 -- seconds between looks at everyone's health
local PAPER = Color3.fromRGB(246, 243, 230)
local FALL, SCRAP_LIFE = 9, 1.8 -- studs a second a scrap sinks; seconds it is seen
local WING, MIDDLE, NOSE, TAIL = 1.45, 1.05, 0.8, 0.75 -- how big a bite is (studs on the drawn plane, 14 across), from its middle to its edge
local CORNER = 0.002 -- (the specks that hold a cut piece's box at its old size)

Bites.onBite = nil -- function(plane): a bite just came off it

local Shapes = require(Root.Shared.SkinFit).shapes
local SLOTS = { wings = true, body = true, nose = true, tail = true }
local sheets = {} -- mesh id -> { triangles = as PaperCut takes them, low, high }, false while loading
local books = {} -- a plane's build -> its bites { slots, a, b, bite, key }
local KEEP = 160 -- cut pieces kept for the next plane torn the same way; the oldest go (a plane wearing one keeps it)
local made, madeOrder = {}, {} -- mesh id | bites -> { paper, rim }, false while cutting
local scraps = {} -- mesh id | bite -> { part, at }
-- plane -> { look, life, skin (a big one's id), order, shown (bites out of it now), pieces = { [part] = { mesh, content, size, whole, got,
-- key (its bites now), rim } } }
local worn = setmetatable({}, { __mode = "k" })
local bending = setmetatable({}, { __mode = "k" }) -- a rim with bones -> { { its bone, the plane's } }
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
	local stand, bent = template(name), Bent[string.match(mesh, "%d+") or ""]
	if not stand then return nil end
	if bent then stand = { CFrame = stand.CFrame.Rotation + Vector3.new(table.unpack(bent.centre)), Size = Vector3.new(table.unpack(bent.size)) } end
	sheets[mesh] = false
	local ok, got = pcall(function()
		local source = AssetService:CreateEditableMeshAsync(content, { FixedSize = true })
		local faces = source:GetFaces()
		local corners = source:BatchGetFaceAttributes(Enum.MeshAttribute.Vertex, faces)
		local uvs = source:BatchGetFaceAttributes(Enum.MeshAttribute.UV, faces)
		local normals = source:BatchGetFaceAttributes(Enum.MeshAttribute.Normal, faces)
		local paint = bent and source:BatchGetFaceAttributes(Enum.MeshAttribute.Color, faces) -- (one grey a triangle)
		local low, high = Vector3.one * math.huge, -Vector3.one * math.huge
		for _, id in source:GetVertices() do
			local p = source:GetPosition(id)
			low, high = low:Min(p), high:Max(p)
		end
		local grow = stand.Size / (high - low):Max(Vector3.one * 1e-3)
		local triangles = {}
		for i in faces do
			local triangle, stood = {}, {}
			for k = 1, 3 do
				local p = source:GetPosition(corners[i][k])
				local spot = stand.CFrame * ((p - (low + high) / 2) * grow)
				stood[k] = spot
				triangle[k] = { p = p, uv = source:GetUV(uvs[i][k]) or Vector2.zero, n = source:GetNormal(normals[i][k]) or Vector3.yAxis,
					a = if slot == "tail" then spot.Z else spot.X, b = if slot == "tail" then spot.Y else spot.Z }
			end
			triangle.steep = Cut.steep(stood[1], stood[2], stood[3], if slot == "tail" then Vector3.xAxis else Vector3.yAxis)
			if paint then triangle.shade = math.round(source:GetColor(paint[i][1]).R * 50) / 50 end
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
	for _, t in triangles do for _, c in ipairs(t) do corner(c.p, c.uv, c.n) end end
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
	if triangles[1] and triangles[1].shade then -- (its front only: the white inside and the box's specks stay plain)
		local greys, paint = {}, {}
		for k in faces do
			local shade = triangles[k] and triangles[k].shade or 1
			greys[shade] = greys[shade] or mesh:AddColor(Color3.new(shade, shade, shade), 1)
			paint[k] = { greys[shade], greys[shade], greys[shade] }
		end
		mesh:BatchSetFaceAttributes(ids, paint)
	end
	local part = Finished(mesh)
	part.CanCollide, part.CanTouch, part.CanQuery, part.Massless = false, false, false, true
	return part, middle
end

local function hits(got, slot, bite) -- could this bite touch this mesh?
	if got.near then return got.near[bite.key] ~= nil end -- (a big skin's hull)
	if not bite.slots[slot] then return false end
	local b = bite.bite
	if not got.box then
		local box = { math.huge, -math.huge, math.huge, -math.huge }
		for _, t in got.triangles do for _, c in ipairs(t) do box = { math.min(box[1], c.a), math.max(box[2], c.a), math.min(box[3], c.b), math.max(box[4], c.b) } end end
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
		if got.near then
			local paper, white, rim = Hull.cut(got, bites)
			rim = rim or #white > 0 and shape(white, got) or nil
			if rim then rim.Name, rim.Color, rim.Material = "TornEdge", PAPER, Enum.Material.SmoothPlastic end
			return { paper = paper, rim = rim }
		end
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
		local edge = shape(rim, got, table.move(rim, 1, #rim, #stays + 1, table.clone(stays))) -- (the rim from behind too: it is drawn from one side, wearRim)
		edge.Name, edge.Color, edge.Material = "TornEdge", PAPER, Enum.Material.SmoothPlastic
		return { paper = paper, rim = edge }
	end)
	if not ok then warn("PaperBites cut: " .. tostring(result)) end
	made[key] = ok and result or nil
	if made[key] then table.insert(madeOrder, key) end
	if #madeOrder > KEEP then made[table.remove(madeOrder, 1)] = nil end
	return ok and result or nil, ok and upTo or nil
end

-- The scrap itself, printed like the piece it came from, in its place on `part`; kept, so it is made once.
local function scrapOf(mesh, got, bite)
	local key = mesh .. "|" .. bite.key
	if scraps[key] == nil then
		scraps[key] = false
		local off
		if got.near then off = Hull.off(got, bite) else _, off = Cut.tear(got.triangles, bite.bite) end
		local ok, part, at = pcall(shape, off)
		if ok and part then scraps[key] = { part = part, at = at - (got.low + got.high) / 2, size = part.Size } end
	end
	return scraps[key]
end
local function pieceOff(part, piece, bite)
	local scrap = scrapOf(piece.mesh, piece.got, bite)
	if not scrap or not part.Parent then return nil end
	local grow = part.Size / (piece.got.high - piece.got.low):Max(Vector3.one * 1e-3)
	local one = scrap.part:Clone()
	one.Name, one.Anchored, one.CastShadow, one.Color, one.Material, one.DoubleSided = "PaperScrap", true, false, part.Color, part.Material, true
	one.Size = scrap.size * grow
	one.CFrame = part.CFrame * CFrame.new(scrap.at * grow)
	local look = part:FindFirstChildOfClass("SurfaceAppearance")
	if look then look:Clone().Parent = one end
	one.Parent = folder
	return one
end
local function drop(part, piece, bite, velocity)
	local one = pieceOff(part, piece, bite)
	if not one then return end
	table.insert(falling, { part = one, at = one.CFrame, born = os.clock(), phase = math.random() * 6, velocity = velocity * 0.25,
		spin = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 9 })
end

-- The big skin over a plane's paper, if it wears one and all its pieces are on (its own pieces are "Skin-<name>"; the paper hides). Not while
-- they still go on, or the last skin's are still there: what is read then is kept for that skin, and it would never tear again.
local function hullOf(plane, look)
	local id = plane:GetAttribute("Skin")
	if not (id and Shapes[id]) then return nil end
	for name in Shapes[id].pieces do
		if not Hull.tears(id, name) then continue end
		local part = look:FindFirstChild("Skin-" .. name)
		if not part or part:GetAttribute("SkinPiece") ~= id then return nil end
	end
	return id
end
-- The part's place in the plane when it can tear: its slot, its piece's name.
local function placeOf(state, part)
	if not part:IsA("MeshPart") then return nil end
	if state.skin then
		local name = part:GetAttribute("SkinPiece") and string.match(part.Name, "^Skin%-(.+)$")
		return name and Hull.tears(state.skin, name) and "hull" or nil, name
	end
	local slot, name = string.match(part.Name, "^([^-]+)%-(.+)$")
	return SLOTS[slot] and slot or nil, name
end
-- What this plane's part is made of, whole; nil when it can't tear (or wears a mesh of its own making).
local function pieceOf(state, part, slot, name)
	local piece = state.pieces[part]
	if piece and not (piece.key and part.MeshId ~= "") then return piece end -- (else another skin was put on it since: its new mesh is whole)
	if piece and piece.rim then piece.rim:Destroy() end
	state.pieces[part] = nil
	if slot == "hull" then HullMotion.still(part) end
	local given = Cloth.painted(part) or part
	if given.MeshId == "" then return nil end
	local whole = given:Clone()
	whole:ClearAllChildren()
	piece = { mesh = given.MeshId, content = given.MeshContent, size = part.Size, whole = whole }
	if slot ~= "hull" then piece.got = sheet(piece.mesh, piece.content, name, slot) elseif state.hull then piece.got = state.hull.pieces[name] end
	if slot ~= "hull" and not piece.got then return nil end
	state.pieces[part] = piece
	return piece
end
-- The plane's spots in this life's order, its pieces known. Waits the first time a build or a skin is met.
local function ready(state)
	if state.order then return end
	if state.skin then
		local parts, wholes = {}, {} -- (read from the whole copies: a skin that moves bends its own mesh meanwhile, or loses it as the plane goes)
		for _, part in Aircraft.pieces(state.look) do
			local slot, name = placeOf(state, part)
			local piece = slot and pieceOf(state, part, slot, name)
			if piece then parts[name], wholes[name] = part, piece.whole end
		end
		local all = Hull.load(state.skin, wholes)
		state.hull = all
		for name, part in parts do
			if state.pieces[part] then state.pieces[part].got = all.pieces[name] end
		end
		state.order = Cut.order(Hull.clear(state.skin, all.book, state.look), state.seed)
	else
		state.order = Cut.order(bookOf(state.look:GetAttribute("Build") or ""), state.seed)
	end
end
-- The bites of the first `count` that touch this piece, and their name.
local function bitesOn(state, piece, slot, count)
	local bites, keys = {}, {}
	for i = 1, math.min(count, #state.order) do
		if hits(piece.got, slot, state.order[i]) then table.insert(bites, state.order[i]) end
	end
	table.sort(bites, function(x, y) return x.key < y.key end)
	for i, bite in bites do keys[i] = bite.key end
	return bites, #bites > 0 and piece.mesh .. "|" .. table.concat(keys, ",") or nil
end

local function wearRim(state, part, piece, torn, made)
	if piece.rim then piece.rim:Destroy(); piece.rim = nil end
	if not (torn and torn.rim) then return end
	local rim = made or torn.rim:Clone()
	rim.Name = "TornEdge-" .. part.Name
	rim:SetAttribute("TornEdge", true)
	rim:SetAttribute("SkinPiece", true) -- (PlaneLooks takes any other new part for a rebuilt plane and puts the whole skin on again)
	rim.Size, rim.CFrame, rim.Anchored, rim.LocalTransparencyModifier = part.Size, part.CFrame, part.Anchored, part.LocalTransparencyModifier
	-- A plain plane's holds the whole paper's white inside, in the very place of the coloured paper: drawn from both sides, a phone showed that
	-- one and the plane went white (Alan, 2026-12-24). A big skin's is only the rim, so both sides may show.
	rim.DoubleSided = state.skin ~= nil
	local mine = {}
	for _, child in part:GetChildren() do
		if not child:IsA("Bone") then continue end
		local copy = child:Clone()
		copy.Parent = rim
		table.insert(mine, { copy, child })
		local theirs = child:GetDescendants()
		for i, bone in copy:GetDescendants() do table.insert(mine, { bone, theirs[i] }) end
	end
	if #mine > 0 then bending[rim] = mine end
	rim.Parent = state.look
	if not part.Anchored then
		local weld = Instance.new("WeldConstraint")
		weld.Part0, weld.Part1, weld.Parent = part, rim, rim
	end
	piece.rim = rim
end

-- The part with this cut on it (nil: whole again) and its white edge. At once, but for cloth that moves (the Pirate's, the Phantom's).
local function put(state, part, piece, torn, hull)
	local paper, rim = if torn then torn.paper else piece.whole, nil
	if Cloth.painted(part) then
		rim = torn and torn.rim and torn.rim:Clone() or nil
		if not Cloth.swap(part, paper, rim) then return end
	else
		if hull then HullMotion.still(part) end
		part:ApplyMesh(paper)
	end
	part.Size, part.DoubleSided = piece.size, torn ~= nil and hull
	wearRim(state, part, piece, torn, rim)
end

-- The plane with its first `count` bites out of it. At once when they were made ahead. `fall`: the new ones flutter off.
local function show(state, count, fall)
	for _, part in Aircraft.pieces(state.look) do
		local slot, name = placeOf(state, part)
		local piece = slot and pieceOf(state, part, slot, name)
		if not (piece and piece.got) then continue end
		local bites, key = bitesOn(state, piece, slot, count)
		if key == piece.key then continue end
		local from = piece.cut
		for had in from and from.had or {} do
			if not table.find(bites, state.byKey[had]) then from = nil; break end -- (mended since: from the whole piece)
		end
		local torn, upTo
		if key then torn, upTo = cut(piece.got, bites, key, part:GetAttribute("Region") == "sticker", from) end -- (a sticker shows the wing's own rim)
		if not part:IsDescendantOf(state.look) or key and not torn then continue end
		put(state, part, piece, torn, slot == "hull")
		if not part:IsDescendantOf(state.look) then continue end
		piece.key, piece.cut = key, upTo
		if fall and part:GetAttribute("Region") ~= "sticker" and part.Transparency < 1 then
			for i = state.shown + 1, math.min(count, #state.order) do
				if table.find(bites, state.order[i]) then drop(part, piece, state.order[i], fall) end
			end
		end
	end
	state.shown = count
end
-- The same, made but not worn: the next bite.
local function ahead(state, count)
	for _, part in Aircraft.pieces(state.look) do
		local slot, name = placeOf(state, part)
		local piece = slot and pieceOf(state, part, slot, name)
		if not (piece and piece.got) or not hits(piece.got, slot, state.order[count]) then continue end
		local bites, key = bitesOn(state, piece, slot, count)
		cut(piece.got, bites, key, part:GetAttribute("Region") == "sticker", piece.cut)
		if part:GetAttribute("Region") ~= "sticker" then scrapOf(piece.mesh, piece.got, state.order[count]) end
	end
	state.made = count
end
local function start(state)
	ready(state)
	if not state.byKey then
		state.byKey = {}
		for _, bite in state.order do state.byKey[bite.key] = bite end
	end
end
local function whole(state) -- the paper as it was
	for part, piece in state.pieces do
		if piece.rim then piece.rim:Destroy() end
		if piece.key and part.Parent then
			piece.rim = nil
			task.spawn(put, state, part, piece, nil, state.skin ~= nil)
		end
	end
	table.clear(state.pieces)
	state.shown = 0
end

local function shareOf(plane)
	return (plane:GetAttribute("Health") or 1) / math.max(1, plane:GetAttribute("OriginalHealth") or plane:GetAttribute("MaxHealth") or 1) -- (what the air can't heal any more stays torn until the desk)
end
local function attempt(state, what, ...)
	local ok, why = pcall(what, ...)
	if not ok then
		if state.look.Parent then warn("PaperBites: " .. tostring(why)) end
		state.failed = true -- (this plane stays as it is until its next life)
	end
	return ok
end

local queue, working = {}, false
local function work() -- next bites, one plane at a time
	if working then return end
	working = true
	while #queue > 0 do
		local state = table.remove(queue, 1)
		state.queued = false
		if state.look.Parent and not state.failed then
			attempt(state, function()
				start(state)
				if state.shown < math.min(9, #state.order) then ahead(state, state.shown + 1) end
				state.made = state.shown + 1
			end)
		end
		task.wait()
	end
	working = false
end

local function check(plane)
	local look, root = plane:FindFirstChild("Appearance"), plane:FindFirstChild("Root")
	if not (look and root) or plane:GetAttribute("State") == "DESTROYED" then return end -- (its pieces fall as they are)
	local state, life, skin = worn[plane], plane:GetAttribute("Life"), hullOf(plane, look)
	if state and (state.look ~= look or state.skin ~= skin) then -- rebuilt, or another skin: that is whole
		for _, piece in state.pieces do if piece.rim then piece.rim:Destroy() end end
		state = nil
	end
	if state and state.life ~= life and not state.busy then
		if state.shown > 0 then whole(state) end
		state = nil
	end
	if (root.Position - workspace.CurrentCamera.CFrame.Position).Magnitude > REACH then return end
	if not state then
		local seed = tonumber(life) or 0
		for i = 1, #plane.Name do seed = (seed * 31 + string.byte(plane.Name, i)) % 2 ^ 31 end
		state = { look = look, life = life, skin = skin, seed = seed, shown = 0, pieces = {}, born = os.clock() }
		worn[plane] = state
	end
	if state.busy or state.failed then return end
	local count = Root:GetAttribute("DevTorn") or Cut.count(shareOf(plane))
	if count ~= state.shown then
		state.busy = true
		task.spawn(function()
			attempt(state, function()
				start(state)
				local more = count > state.shown
				if #state.order > 0 then show(state, count, more and root.AssemblyLinearVelocity or nil) else state.shown = count end
				if more and Bites.onBite and #state.order > 0 then Bites.onBite(plane) end
			end)
			state.busy = false
		end)
	end
	if not state.busy and not state.queued and state.made ~= state.shown + 1 and os.clock() - state.born > 3 then -- (its skin is on by then)
		state.queued = true
		table.insert(queue, state)
		task.spawn(work)
	end
end

local clock, heard = 0, setmetatable({}, { __mode = "k" })
local function look(dt)
	clock += dt
	if clock < LOOK then return end
	clock = 0
	for _, plane in workspace.Planes:GetChildren() do
		if not heard[plane] then
			heard[plane] = true
			plane:GetAttributeChangedSignal("Health"):Connect(function() check(plane) end)
		end
		check(plane)
	end
end

-- The desk's repair. `copy` is a copy of the torn plane's drawn parts (LaunchThrow.planeCopy) that plays the scene; nil when nothing is
-- torn. mender.count: how many bites are out of it. mender.scraps(i): the pieces of bite i, in their places on the copy, new each time;
-- then the middle of the piece the biggest came from, and whether that is the upright tail. mender.close(i): that bite's paper is whole
-- again (the last one torn first); mender.left(): how many are still open. mender.follow(): the torn edges go where the copy went.
function Bites.mender(plane, copy)
	local state = worn[plane]
	if not state or state.shown == 0 or not state.byKey or #state.order == 0 then return nil end
	local mine = { look = copy, skin = state.skin, order = state.order, byKey = state.byKey, shown = state.shown, pieces = {} }
	for part, piece in state.pieces do
		local twin = copy:FindFirstChild(part.Name)
		if twin then
			mine.pieces[twin] = { mesh = piece.mesh, content = piece.content, size = piece.size, whole = piece.whole, got = piece.got, key = piece.key,
				rim = piece.rim and copy:FindFirstChild(piece.rim.Name) or nil }
		end
	end
	local mender = { count = math.min(state.shown, #state.order) }
	function mender.scraps(i)
		local list, big, home = {}, -1, nil
		for part, piece in mine.pieces do
			if piece.got and part:GetAttribute("Region") ~= "sticker" and hits(piece.got, piece.got.near and "hull" or string.match(part.Name, "^[^-]+"), mine.order[i]) then
				local one = pieceOff(part, piece, mine.order[i])
				if one then
					table.insert(list, one)
					if one.Size.Magnitude > big then
						big, home = one.Size.Magnitude, part.Position
						list[1], list[#list] = one, list[1]
					end
				end
			end
		end
		return list, home, mine.order[i].slots ~= nil and mine.order[i].slots.tail == true
	end
	local want, closing = mine.shown, false
	function mender.close(i)
		want = math.min(want, i - 1)
		if closing then return end
		closing = true
		while mine.shown > want and copy.Parent and attempt(mine, show, mine, want) do end
		closing = false
	end
	function mender.left() return mine.shown end
	function mender.follow() for part, piece in mine.pieces do if piece.rim then piece.rim.CFrame = part.CFrame end end end
	-- Every step made before it is needed.
	task.spawn(function()
		for i = mender.count - 1, 1, -1 do
			for part, piece in mine.pieces do
				if not (copy.Parent and piece.got) then continue end
				local bites, key = bitesOn(mine, piece, piece.got.near and "hull" or string.match(part.Name, "^[^-]+"), i)
				if key and not made[key] then attempt(mine, cut, piece.got, bites, key, part:GetAttribute("Region") == "sticker") end
			end
		end
	end)
	return mender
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

local function bend()
	for rim, bones in bending do
		if not rim.Parent then bending[rim] = nil; continue end
		for _, pair in bones do pair[1].CFrame, pair[1].Transform = pair[2].CFrame, pair[2].Transform end
	end
end

function Bites.start()
	folder = Instance.new("Folder")
	folder.Name, folder.Parent = "PaperScraps", workspace
	RunService.Heartbeat:Connect(look)
	RunService.RenderStepped:Connect(function(dt) flutter(dt); bend() end)
end
-- For a picture: this plane, standing still, with `count` bites out of it (Studio's editor).
function Bites.pose(plane, count, seed)
	local look = plane.Appearance
	local state = { look = look, skin = hullOf(plane, look), seed = seed, shown = count, pieces = {} }
	start(state)
	show(state, count)
	return state
end

return Bites
