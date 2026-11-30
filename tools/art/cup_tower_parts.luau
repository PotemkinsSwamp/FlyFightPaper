--!nocheck
-- Parts-rebuild pilot 3 (2026-11-30): the stacking-cup tower from ONE sloped cup shape used five times (each cup's
-- own width and height) + plain parts for windows, door and steps, instead of 5 meshes with their own painted
-- pictures (16 files -> 1). Paste into Studio's command bar (Edit) or run through execute_luau.
-- Builds Workspace.PilotCompare.NewCupTower at PLACE. Sizes are today's (tools/art/blocks.py stacking_cup_tower()).
-- Blender (x, y, z) -> here (x, z, -y): the door faces +Z, ground at Y = 0.
-- CUP_MESH = "" makes the cup in memory (EditableMesh: a Studio-only preview, nothing uploaded); otherwise the
-- uploaded shape (Alan approved both pilots and the upload, 2026-11-30).
local PLACE = CFrame.new(3800, 0.6, 0)
local CUP_MESH = "rbxassetid://89358057168661" -- assets/models/stacking-cup-tower/cup-shape.upload.json (model 129830107689940)

local AS = game:GetService("AssetService")

-- Cup profile (blocks.py), reference cup R 37 / top 30 / height 46; the other cups are this shape stretched.
local R0, T0, H0 = 37, 30, 46
local function profile()
	local p = { { R0 - 1, 0 } }
	for i = 0, 12 do
		local a = -math.pi / 2 + i * math.pi / 12
		table.insert(p, { R0 - 1 + 2.2 * math.cos(a), 2.7 + 2.2 * math.sin(a) }) -- the rolled lip
	end
	table.insert(p, { R0 - 1.6, 5.2 }); table.insert(p, { T0 + 0.3, H0 - 1 }); table.insert(p, { T0, H0 })
	return p
end
local function cupTemplate()
	local opt = { CollisionFidelity = Enum.CollisionFidelity.Hull }
	if CUP_MESH ~= "" then return AS:CreateMeshPartAsync(Content.fromUri(CUP_MESH), opt) end
	local em, N = AS:CreateEditableMesh(), 72
	local prof, rings = profile(), {}
	table.insert(prof, 15, prof[14]) -- same point twice: lip and wall don't share normals (no dark crease)
	for j, pt in ipairs(prof) do
		rings[j] = {}
		for i = 0, N - 1 do
			local a = i * 2 * math.pi / N
			rings[j][i] = em:AddVertex(Vector3.new(pt[1] * math.cos(a), pt[2] - H0 / 2, pt[1] * math.sin(a)))
		end
	end
	for j = 1, #prof - 1 do -- smooth sides: shared vertices
		if j == 14 then continue end
		for i = 0, N - 1 do
			local k = (i + 1) % N
			em:AddTriangle(rings[j][i], rings[j + 1][i], rings[j + 1][k])
			em:AddTriangle(rings[j][i], rings[j + 1][k], rings[j][k])
		end
	end
	for _, cap in ipairs({ { #prof, H0 / 2, 1 }, { 1, -H0 / 2, -1 } }) do -- flat top and bottom: their own vertices
		local r = prof[cap[1]][1]
		local c = em:AddVertex(Vector3.new(0, cap[2], 0))
		local ring = {}
		for i = 0, N - 1 do local a = i * 2 * math.pi / N; ring[i] = em:AddVertex(Vector3.new(r * math.cos(a), cap[2], r * math.sin(a))) end
		for i = 0, N - 1 do
			local k = (i + 1) % N
			if cap[3] > 0 then em:AddTriangle(c, ring[k], ring[i]) else em:AddTriangle(c, ring[i], ring[k]) end
		end
	end
	return AS:CreateMeshPartAsync(Content.fromObject(em), opt)
end

-- Colours: blocks.py paints, nudged so they read like today's pieces on screen in town (Edit, classroom light)
local BLUE = Color3.fromRGB(13, 82, 198)
local CUPS = { -- main radius, top radius (today's; the one shape's top is 0.81 of the main), height, colour
	{ 50, 42, 60, BLUE }, { 43, 36.5, 50, Color3.fromRGB(38, 163, 61) },
	{ 37, 30, 46, Color3.fromRGB(243, 194, 20) }, { 31, 24, 40, Color3.fromRGB(216, 36, 27) },
	{ 25, 19.5, 34, BLUE },
}
local CREAM, GLASS = Color3.fromRGB(227, 209, 162), Color3.fromRGB(10, 38, 90)
local DOOR, KNOB = Color3.fromRGB(198, 37, 28), Color3.fromRGB(230, 185, 40)
local STEP_LOW, STEP_HIGH = KNOB, DOOR

local holder = workspace:FindFirstChild("PilotCompare") or Instance.new("Model")
holder.Name = "PilotCompare"; holder.Parent = workspace
local old = holder:FindFirstChild("NewCupTower"); if old then old:Destroy() end
local root = Instance.new("Model"); root.Name = "NewCupTower"

local function part(parent, name, size, cf, color, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.Size = size; p.CFrame = PLACE * cf; p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent
	return p
end

-- A flat piece lying on cup c's sloped wall: centred `x` studs round from `deg` (0 = front, 90 = +X), `z` up from
-- the cup's base, `out` studs off the wall; split into `segs` strips so it follows the curve.
local cup = {}
local function onCup(m, name, c, deg, x, z, w, h, out, thick, color, segs)
	local q = cup[c]
	local zr = z / q.sy
	local r = q.sx * ((R0 - 1.6) + (T0 + 0.3 - R0 + 1.6) * math.clamp((zr - 5.2) / (H0 - 6.2), 0, 1))
	local phi = math.atan(q.sx * (R0 - 1.6 - T0 - 0.3) / (H0 - 6.2) / q.sy) -- the wall leans in by this
	segs = segs or 1
	for s = 1, segs do
		local extra = segs > 1 and 0.25 or 0
		local cx = x - w / 2 + (s - 0.5) * w / segs
		if segs > 1 and s == 1 then cx += extra / 2 elseif segs > 1 and s == segs then cx -= extra / 2 end
		local th = math.rad(deg) + cx / r
		local n0 = Vector3.new(math.sin(th), 0, math.cos(th))
		local right = Vector3.new(math.cos(th), 0, -math.sin(th))
		local up = Vector3.yAxis * math.cos(phi) - n0 * math.sin(phi)
		local nrm = n0 * math.cos(phi) + Vector3.yAxis * math.sin(phi)
		local pos = Vector3.new(0, q.base + z, 0) + n0 * r + nrm * out
		part(m, name, Vector3.new(w / segs + extra, h, thick), CFrame.fromMatrix(pos, right, up, nrm), color)
	end
end

-- window without bars: recessed glass, raised cream frame (blocks.py gw)
local function window(m, c, deg, z, w, h)
	local t = math.max(1, math.min(w, h) * 0.105)
	onCup(m, "Pane", c, deg, 0, z, w - 2 * t + 0.6, h - 2 * t + 0.6, 0.32, 0.35, GLASS, 3) -- tucks under the frame
	for _, p in ipairs(m:GetChildren()) do if p.Name == "Pane" then p.Reflectance = 0.12 end end
	for _, s in ipairs({ -1, 1 }) do
		onCup(m, "Frame", c, deg, s * (w - t) / 2, z, t, h, 0.95, 1.5, CREAM)
		onCup(m, "Frame", c, deg, 0, z + s * (h - t) / 2, w, t, 0.95, 1.5, CREAM, 5)
	end
end

local template = cupTemplate()
local base = 0
for i, d in ipairs(CUPS) do
	local R, _, H, col = d[1], d[2], d[3], d[4]
	cup[i] = { base = base, sx = R / R0, sy = H / H0 }
	local m = Instance.new("Model"); m.Name = "Cup" .. i; m.Parent = root
	local p = template:Clone()
	p.Name = "Cup"; p.Anchored = true; p.Color = col; p.Material = Enum.Material.SmoothPlastic
	p.Size = Vector3.new(2 * (R0 + 1.2) * cup[i].sx, H, 2 * (R0 + 1.2) * cup[i].sx)
	p.CFrame = PLACE * CFrame.new(0, base + H / 2, 0)
	p.Parent = m
	local mid = H * 0.53
	for _, deg in ipairs(i == 1 and { -40, 40, 140, 220 } or { 0, 90, 180, 270 }) do
		window(m, i, deg, mid, i == 1 and 22 or 17, i == 1 and 26 or 21)
	end
	if i == 1 then -- door (no raised panels), knob, two toy steps
		onCup(m, "Door", 1, 0, 0, 4 + 30.5 / 2, 17.5, 30.5, 0.4, 0.65, DOOR, 3)
		for _, s in ipairs({ -1, 1 }) do onCup(m, "Jamb", 1, 0, s * 9.45, 4 + 31.9 / 2, 1.4, 31.9, 0.85, 1.8, CREAM) end
		onCup(m, "Lintel", 1, 0, 0, 4 + 30.5 + 0.7, 17.5, 1.4, 0.85, 1.8, CREAM, 3)
		onCup(m, "Knob", 1, 0, 5.25, 4 + 30.5 / 2, 2.28, 2.28, 1.45, 2.28, KNOB)
		local k = m:FindFirstChild("Knob"); k.Shape = Enum.PartType.Ball
		part(m, "Step", Vector3.new(26, 4.2, 10.4), CFrame.new(0, 2.1, 51.5), STEP_LOW)
		part(m, "Step", Vector3.new(23, 4.2, 9), CFrame.new(0, 6.3, 50.5), STEP_HIGH)
	end
	base += H
end
template:Destroy()

root.Parent = holder
local n = 0
for _, p in ipairs(root:GetDescendants()) do if p:IsA("BasePart") then n += 1 end end
return "NewCupTower parts: " .. n
