-- Edit, through tools/studio_cli.py: every trail in the catalogue through the game's own trail code (PlaneTrails), eleven planes in the same trail
-- flying rings 165 studs from the camera, as in light-fight.lua. No Play. ms are for ONE trail in one frame: `frame` against empty frames just before
-- and after (script and engine), `script` our code alone. Lowest graphics level. About a minute. 2026-12-23
local RS = game:GetService("RunService")
local C = game.StarterPlayer.StarterPlayerScripts.FlyFightPaper
local Cfg = require(game.ReplicatedStorage.FlyFightPaper.Generated.Trails)
local MIDDLE, N = Vector3.new(0, 400, 350), 11
local ONLY, WARM = nil, 1 -- some trails by name, and seconds flown before timing (a big trail builds its shapes in the first two)
for _, d in { workspace:FindFirstChild("BenchPlanes"), C:FindFirstChild("TrailBench") } do d:Destroy() end -- (a run that broke off)
local before = {} for _, d in workspace.Terrain:GetChildren() do before[d] = true end
local planes = Instance.new("Folder") planes.Name = "BenchPlanes" planes.Archivable = false planes.Parent = workspace
-- _G.BenchOld set: the old versions, where the place holds a test copy that knows both (light-fight.lua).
-- (Fresh copies of all it needs: Edit keeps the first version of a module it ever ran.)
local bench = Instance.new("Folder") bench.Name = "TrailBench" bench.Archivable = false
for _, name in { "LegendaryTrailEffects", "MythicalTrailEffects", "RocketSmoke", "CompactMesh", "FinishedShape", "EffectThrift", "EffectSpares", "JoinedPieces", "OldTrails" } do local m = C:FindFirstChild(name) if m then m:Clone().Parent = bench end end
game.ReplicatedStorage.FlyFightPaper.Generated.JSONTypes:Clone().Parent = bench
local trails = game.ReplicatedStorage.FlyFightPaper.Generated.Trails:Clone() trails.Parent = bench
local copy = C.PlaneTrails:Clone()
local function swap(a, b) local at, to = copy.Source:find(a, 1, true) assert(at, "moved: " .. a) copy.Source = copy.Source:sub(1, at - 1) .. b .. copy.Source:sub(to + 1) end
swap('Root:WaitForChild("Generated"):WaitForChild("Trails")', "script.Parent.Trails")
swap('workspace:FindFirstChild("Planes")', 'workspace:FindFirstChild("BenchPlanes")')
swap("RunService.RenderStepped:Connect(step)", "PlaneTrails.step = step")
swap('dev and dev:GetAttribute("DevTrail")', "nil")
copy.Parent = bench bench.Parent = C
Cfg = require(trails)
local r = settings().Rendering local q, eq = r.QualityLevel, r.EditQualityLevel
r.QualityLevel, r.EditQualityLevel = Enum.QualityLevel.Level01, Enum.QualityLevel.Level01
local cam = workspace.CurrentCamera local home = cam.CFrame
cam.CFrame = CFrame.lookAt(MIDDLE + Vector3.new(0, 45, -160), MIDDLE)
local out, trailsFolder, first, last = {}, nil, 0, 0
local ok, why = pcall(function()
	local T = require(copy) T.start() trailsFolder = workspace:FindFirstChild("Trails")
	task.wait(2) -- the uploaded models
	local set = {}
	for i = 1, N do
		local m = Instance.new("Model") m.Name = "bench" .. i m:SetAttribute("State", "FLYING") m:SetAttribute("Speed", 105)
		local p = Instance.new("Part") p.Name = "Root" p.Anchored, p.Transparency, p.Size, p.Parent = true, 1, Vector3.new(14, 2, 15), m
		m.Parent = planes set[i] = p
	end
	local t0, script, n = os.clock(), 0, 0
	local function run(secs)
		local dts, last = {}, os.clock() script, n = 0, 0
		local stop = last + secs
		while os.clock() < stop do
			local dt = RS.Heartbeat:Wait()
			local now = os.clock() dts[#dts + 1] = (now - last) * 1000 last = now
			for i, p in set do
				local k = i - 1 local radius, height = 45 + (k % 4) * 24, (k % 3 - 1) * 32
				local a = k * 1.7 + (now - t0) * 105 / radius
				local at = MIDDLE + Vector3.new(math.cos(a) * radius, height, math.sin(a) * radius)
				p.CFrame = CFrame.lookAt(at, at + Vector3.new(-math.sin(a), 0, math.cos(a)))
			end
			local c = os.clock() T.step(dt) script += os.clock() - c n += 1
		end
		table.sort(dts) return dts[#dts // 2], script / n * 1000
	end
	local function wear(id) for _, p in set do p.Parent:SetAttribute("Trail", id) end end
	local names = {} for id in Cfg.trails do if not ONLY or table.find(ONLY, id) then names[#names + 1] = id end end table.sort(names, function(a, b) return a > b end)
	run(1) local empty, idle = run(1.2) first = empty
	for i, id in names do
		wear(id) run(WARM) local got, s = run(0.6)
		local parts = 0 for _, d in trailsFolder:GetDescendants() do if d:IsA("BasePart") and d.Transparency < 1 and d.Position.Y < 5e4 then parts += 1 end end
		out[#out + 1] = { id = id, got = got, script = (s - idle) / N, parts = parts / N, base = empty }
		if i % 8 == 0 or i == #names then wear(nil) run(1.2) local e = run(0.5) for j = #out, math.max(1, #out - 7), -1 do out[j].base = (empty + e) / 2 end empty = e end
	end
	last = empty
end)
cam.CFrame = home r.QualityLevel, r.EditQualityLevel = q, eq
planes:Destroy() bench:Destroy() if trailsFolder then trailsFolder:Destroy() end
for _, d in workspace.Terrain:GetChildren() do if not before[d] then d:Destroy() end end
table.sort(out, function(x, y) return x.got - x.base > y.got - y.base end)
local lines = { ok and "" or "ERR " .. tostring(why) }
for _, t in out do lines[#lines + 1] = ("%-16s %-15s frame %.2f, script %.2f, %4.0f pieces (fight of 11: %.1f ms)"):format(t.id, tostring(Cfg.trails[t.id].effect or "shared"), (t.got - t.base) / N, t.script, t.parts, t.got) end
return table.concat(lines, "\n") .. ("\nempty %.2f to %.2f ms"):format(first, last)
