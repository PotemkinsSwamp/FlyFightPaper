-- Edit, through tools/studio_cli.py: what ONE redraw of each big trail costs our script (ms), one plane 100 studs off, no Play. In a crowd the game
-- redraws about two of them a frame, however many there are (LegendaryTrailEffects, due), so this times two is what a full fight pays. 2026-12-23
local C = game.StarterPlayer.StarterPlayerScripts.FlyFightPaper
local AS = game:GetService("AssetService")
local bench = Instance.new("Folder") bench.Name = "TrailBench" bench.Archivable = false
for _, name in { "LegendaryTrailEffects", "MythicalTrailEffects", "RocketSmoke", "CompactMesh", "FinishedShape", "EffectThrift" } do C[name]:Clone().Parent = bench end
bench.Parent = C
local Cfg = require(game.ReplicatedStorage.FlyFightPaper.Generated.Trails)
local shapes = {}
for model, id in Cfg.meshes do if type(id) == "number" and id > 0 then task.spawn(pcall, function() local p = AS:CreateMeshPartAsync(Content.fromUri("rbxassetid://" .. id)) p.Anchored = true local s = p.Size local m = math.max(s.X, s.Y, s.Z) shapes[model] = { part = p, unit = s / m, long = "Z" } end) end end
for _, m in { "ball", "square", "soft", "bar" } do local p = Instance.new("Part") p.Anchored = true p.Size = Vector3.one shapes[m] = shapes[m] or { part = p, unit = Vector3.one, long = "X" } end
task.wait(1.5)
local f = Instance.new("Folder") f.Name = "TrailCost" f.Archivable = false f.Parent = workspace.CurrentCamera
local out = {}
local ok, why = pcall(function()
	local E = require(bench.LegendaryTrailEffects)
	local seen = {}
	for id, t in Cfg.trails do
		if not t.effect or seen[t.effect] or t.effect == "path" then continue end
		seen[t.effect] = true
		local plane = Instance.new("Model") local root = Instance.new("Part") root.Name = "Root" root.Anchored = true root.Transparency = 1 root.Parent = plane plane.Parent = f
		local s = E.new(t.effect, f, shapes, game.ReplicatedStorage.FlyFightPaper:FindFirstChild("Assets"), 0, nil, t.effect == "paint" and t.pieces[1].colors or t.colors, plane)
		local eye, now = workspace.CurrentCamera.CFrame, 0
		local function step() now += 1 / 60 local cf = eye * CFrame.new(60 * math.sin(now), 5, -100) * CFrame.Angles(0, now, 0) root.CFrame = cf s.nextPose = 0 local c = os.clock() E.step(s, now, cf, 1) return os.clock() - c end
		for _ = 1, 90 do step() if _ % 3 == 0 then task.wait() end end
		local sum = 0 for i = 1, 60 do sum += step() if i % 10 == 0 then task.wait() end end
		out[#out + 1] = { t.effect, sum / 60 * 1000, id }
		E.destroy(s) plane:Destroy()
	end
end)
f:Destroy() bench:Destroy() for _, s in shapes do s.part:Destroy() end
table.sort(out, function(a, b) return a[2] > b[2] end)
local lines = { ok and "" or tostring(why) } for _, l in out do lines[#lines + 1] = ("%-16s %-16s %.2f"):format(l[3], l[1], l[2]) end
return table.concat(lines, "\n")
