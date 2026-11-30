--!nocheck
-- Town rebuild: copies today's building (pieces named NAME/...) to a compare spot (door facing +Z, its Blender origin
-- at PLACE) and ray-scans ONE wall (ONLY) a ray per stud. Run once per wall (front first: it makes the copy), each
-- through tools/studio_cli.py with FULL=1 into a text file; read the files with town_depth.py / town_features.py.
-- NAME, CX, CZ, YAW: the building and its centre and yaw in assets/rug/replan-v4.json.
local NAME, CX, CZ, YAW = "clock-tower", 490.7, -179.4, -90
local PLACE = CFrame.new(3000, 0.6, 0)
local STEP = 1
local ONLY = "front" -- one face per run (the result is capped near 100 KB)
local B = CFrame.new(CX, 0.6, CZ) * CFrame.Angles(0, -math.rad(YAW) + math.pi, 0)
local holder = workspace:FindFirstChild("PilotCompare") or Instance.new("Model")
holder.Name = "PilotCompare"; holder.Parent = workspace
local old = holder:FindFirstChild("Old-" .. NAME)
local fresh = ONLY == "front"
if old and fresh then old:Destroy() end
if fresh then old = Instance.new("Model"); old.Name = "Old-" .. NAME end
for _, p in fresh and workspace.Arena.CityToys:GetChildren() or {} do
	if p:IsA("BasePart") and p.Name:sub(1, #NAME + 1) == NAME .. "/" and not p:GetAttribute("Rebuilt") then
		local q = p:Clone(); q.CFrame = PLACE * B:Inverse() * p.CFrame; q.Parent = old
	end
end
old.Parent = holder
local cf, size = old:GetBoundingBox()
local lo, hi = cf.Position - size / 2 - PLACE.Position, cf.Position + size / 2 - PLACE.Position
local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include; rp.FilterDescendantsInstances = { old }
local out = { string.format("bounds %.1f %.1f %.1f %.1f %.1f %.1f", lo.X, lo.Y, lo.Z, hi.X, hi.Y, hi.Z) }
-- faces: name, ray direction, u axis; depth = distance from the bounding plane (-1 = miss)
local faces = { { "front", Vector3.new(0, 0, -1), Vector3.xAxis, hi.Z }, { "back", Vector3.new(0, 0, 1), -Vector3.xAxis, -lo.Z },
	{ "right", Vector3.new(-1, 0, 0), -Vector3.zAxis, hi.X }, { "left", Vector3.new(1, 0, 0), Vector3.zAxis, -lo.X } }
for _, f in faces do
	if f[1] ~= ONLY then continue end
	local dir, u = f[2], f[3]
	local umin = (u.X ~= 0) and (u.X > 0 and lo.X or -hi.X) or (u.Z > 0 and lo.Z or -hi.Z)
	local umax = (u.X ~= 0) and (u.X > 0 and hi.X or -lo.X) or (u.Z > 0 and hi.Z or -lo.Z)
	table.insert(out, string.format("face %s %.1f %.1f %.1f %.1f", f[1], umin, umax, lo.Y, hi.Y))
	for y = hi.Y - STEP / 2, lo.Y, -STEP do
		local row = {}
		for s = umin + STEP / 2, umax, STEP do
			local start = PLACE.Position + u * s + Vector3.new(0, y, 0) - dir * (f[4] + 5)
			local hit = workspace:Raycast(start, dir * 400, rp)
			table.insert(row, hit and string.char(33 + math.clamp(math.round(((hit.Position - start).Magnitude - 5) * 2), 0, 92)) or "~")
		end
		table.insert(out, table.concat(row))
	end
	task.wait()
end
return table.concat(out, "\n")
