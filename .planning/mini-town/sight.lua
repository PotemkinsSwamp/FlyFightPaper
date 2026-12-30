-- How much of the other pilot's way out can you see while you leave your own hangar? Rays on the built map, seen things only.
-- Run in FFP Test's Studio (Edit): it builds the map 9,000 studs away, measures and takes it down. Good: a few in a hundred at most.
local S = game.ServerScriptService.FlyFightPaper.SmallTown:Clone(); S.Parent = game.ServerScriptService.FlyFightPaper
local M = game.ReplicatedStorage.FlyFightPaper.Shared.SmallMaps
local fresh = M:Clone(); fresh.Parent = M.Parent -- (Studio keeps the first copy it read)
for k, v in require(fresh) do require(M)[k] = v end
fresh:Destroy()
local build = require(S).build
S:Destroy()
local out = {}
for _, NAME in { "fanCircle", "townSquare", "riverRun", "theGates" } do
local a = build(NAME, Vector3.new(9000, 0, 0), 9, workspace.Arena, workspace.CityRug)
table.insert(out, NAME)
a.model.Parent = workspace
task.wait(0.5)
local rp = RaycastParams.new(); rp.FilterType = Enum.RaycastFilterType.Include
local seen = {}
for _, p in a.model:GetDescendants() do if p:IsA("BasePart") and p.Transparency < 0.5 and p.Name ~= "WindowGlass" and p.Name ~= "landing-ring" and p.Name ~= "desk-hangar" then p.CanQuery = true; table.insert(seen, p) end end
rp.FilterDescendantsInstances = seen
local function way(desk)
	local home = CFrame.new(desk.Position + Vector3.new(0, 9, 0)) * CFrame.Angles(0, desk.Name:find("North") and math.pi or 0, 0) * CFrame.new(0, 0, 69)
	local list = {}
	for s = 0, 5, 0.5 do
		list[s] = {}
		local far, drift, rise = 40 * math.min(s, 1) + 95 * math.max(0, s - 1), math.max(0, s - 1) * 45, math.max(0, s - 1) * 35
		for x = -1, 1 do for y = 0, 2 do table.insert(list[s], (home * CFrame.new(x * drift, y * rise, -far)).Position) end end
	end
	return list
end
for i = 1, #a.desks do for j = i + 1, #a.desks do
	local A, B = a.desks[i], a.desks[j]
	if A.Name:sub(1, 9) ~= B.Name:sub(1, 9) then
		local one, two, line = way(A), way(B), {}
		for s = 0, 5, 0.5 do
			local c, k = 0, 0
			for _, p in one[s] do for _, q in two[s] do k += 1; if not workspace:Raycast(p, q - p, rp) then c += 1 end end end
			table.insert(line, string.format("%.1fs %d%%", s, 100 * c / k))
		end
		table.insert(out, A.Name .. "/" .. B.Name .. "  " .. table.concat(line, "  "))
	end
end end
-- Two pilots anywhere in the room, by how high they fly: how often do they see each other?
local cf, size, R = a.boundsCF, a.boundsSize, Random.new(1)
for _, h in { { 60, 200 }, { 200, 320 }, { 320, 480 } } do
	local c = 0
	for _ = 1, 1500 do
		local function at() return cf * Vector3.new(R:NextNumber(-0.42, 0.42) * size.X, R:NextNumber(h[1], h[2]) - size.Y / 2, R:NextNumber(-0.35, 0.35) * size.Z) end
		local p, q = at(), at()
		if not workspace:Raycast(p, q - p, rp) then c += 1 end
	end
	table.insert(out, string.format("height %d to %d: see each other %d%%", h[1], h[2], c / 15))
end
table.insert(out, "pieces " .. #a.model:GetDescendants())
a.model:Destroy()
end
return table.concat(out, "\n")
