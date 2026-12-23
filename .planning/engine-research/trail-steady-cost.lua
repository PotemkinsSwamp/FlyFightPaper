-- Edit, through tools/studio_cli.py: what each big trail costs while it flies, and what redrawing it only 15 times a second would save.
-- Four of a kind in rings 165 studs from the camera, stepped 60 times a second as in a game; ms are for ONE trail in one frame of a game at
-- 60, script and engine together, on Alan's PC at Roblox's lowest level. About 65 s. 2026-12-23
local RS = game:GetService("RunService")
local Root = game.ReplicatedStorage.FlyFightPaper
local C = game.StarterPlayer.StarterPlayerScripts.FlyFightPaper
local Cfg = require(Root.Generated.Trails)
local AS = game:GetService("AssetService")
local slow = C.LegendaryTrailEffects:Clone() slow.Name = "LTEslow" slow.Archivable = false
local a, n = slow.Source:gsub("local wait = if not seen then UNSEEN elseif queued then [^\n]+", "local wait = if not seen then UNSEEN else 1 / 15")
assert(n == 1, "the redraw rule moved") slow.Source = a slow.Parent = C
local Real, Slow = require(C.LegendaryTrailEffects), require(slow)
local shapes = {}
for model, id in Cfg.meshes do if type(id) == "number" and id > 0 then pcall(function() local p = AS:CreateMeshPartAsync(Content.fromUri("rbxassetid://" .. id)) p.Anchored = true local s = p.Size local m = math.max(s.X, s.Y, s.Z) shapes[model] = { part = p, unit = s / m, long = "Z" } end) end end
for _, m in { "ball", "square", "soft" } do local p = Instance.new("Part") p.Anchored = true p.Size = Vector3.one shapes[m] = shapes[m] or { part = p, unit = Vector3.one, long = "X" } end
local f = Instance.new("Folder") f.Name = "TrailCost" f.Archivable = false f.Parent = workspace.CurrentCamera
local kinds, names = {}, {}
for id, t in Cfg.trails do if t.effect and not kinds[t.effect] then kinds[t.effect] = { id, t } names[#names + 1] = t.effect end end
table.sort(names)
local r = settings().Rendering local q, eq = r.QualityLevel, r.EditQualityLevel
r.QualityLevel, r.EditQualityLevel = Enum.QualityLevel.Level01, Enum.QualityLevel.Level01
local cam = workspace.CurrentCamera local home = cam.CFrame
local MIDDLE = Vector3.new(0, 400, 350)
cam.CFrame = CFrame.lookAt(MIDDLE + Vector3.new(0, 45, -160), MIDDLE)
task.wait(1)
local bases = {}
local function measure(secs, each) local t0, k, nextTick = os.clock(), 0, os.clock() while os.clock() - t0 < secs do if each and os.clock() >= nextTick then nextTick = math.max(nextTick + 1 / 60, os.clock() - 1 / 60) each() end RS.Heartbeat:Wait() k += 1 end return (os.clock() - t0) / k * 1000 end
local out = {}
local function one(L, kind, base)
	local v, set = kinds[kind], {}
	local start, script, steps, err = os.clock(), 0, 0, nil
	for i = 1, 4 do
		local plane = Instance.new("Model") local p = Instance.new("Part") p.Name = "Root" p.Anchored = true p.Transparency = 1 p.Size = Vector3.new(14, 2, 15) p.Parent = plane plane.Parent = f
		set[i] = { plane = plane, root = p, s = L.new(kind, f, shapes, Root:FindFirstChild("Assets"), os.clock(), nil, kind == "paint" and v[2].pieces[1].colors or v[2].colors, plane) }
	end
	local function each()
		for i, e in set do
			local radius = 45 + i * 18 local ang = i * 1.7 + (os.clock() - start) * 105 / radius
			local at = MIDDLE + Vector3.new(math.cos(ang) * radius, (i % 3 - 1) * 32, math.sin(ang) * radius)
			local cf = CFrame.lookAt(at, at + Vector3.new(-math.sin(ang), 0, math.cos(ang)))
			e.root.CFrame = cf
			local c = os.clock() local ok, why = pcall(L.step, e.s, os.clock(), cf * CFrame.new(0, 0, 8), 1) script += os.clock() - c if not ok then err = tostring(why):sub(1, 60) end
		end
		steps += 1
	end
	measure(0.75, each) script, steps = 0, 0
	local got = measure(0.75, each)
	local parts = 0 for _, d in f:GetDescendants() do if d:IsA("BasePart") and d.Transparency < 1 then parts += 1 end end
	for _, e in set do pcall(L.destroy, e.s) e.plane:Destroy() end
	return (got - base) / got * 1000 / 60 / 4, script / steps * 1000 / 4, parts / 4, err
end
local ok, why = pcall(function()
	local base = measure(1.5)
	for i, kind in names do
		if i % 6 == 0 then task.wait(0.2) base = (base + measure(0.6)) / 2 end
		local r1, s1, p1, e1 = one(Real, kind, base) task.wait(0.05)
		local r2, s2, _, e2 = one(Slow, kind, base) task.wait(0.05)
		out[#out + 1] = { r1, ("%-14s %-16s now %.2f ms (script %.2f, %d parts), at 15 a second %.2f (script %.2f) %s"):format(kind, kinds[kind][1], r1, s1, p1, r2, s2, e1 or e2 or "") }
	end
	out[#out + 1] = { -99, ("empty frame %.2f ms"):format(base) }
end)
cam.CFrame = home r.QualityLevel, r.EditQualityLevel = q, eq
f:Destroy() slow:Destroy() for _, s in shapes do s.part:Destroy() end
table.sort(out, function(x, y) return x[1] > y[1] end)
local lines = { ok and "" or "ERR " .. tostring(why) } for _, l in out do lines[#lines + 1] = l[2] end
return table.concat(lines, "\n") .. "\nlevels " .. tostring(r.QualityLevel) .. " " .. tostring(r.EditQualityLevel) .. ", copy gone " .. tostring(C:FindFirstChild("LTEslow") == nil)
