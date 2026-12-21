-- Draw calls and render time at fixed viewpoints, then with one group at a time hidden (LocalTransparencyModifier:
-- never saved, never sent). Works in Edit and in the Play client. Restores everything it touches.
local cam = workspace.CurrentCamera
local S, RS = game:GetService("Stats"), game:GetService("RunService")
local V = Vector3.new
local spots = {
	{ "overview", V(0, 590, 1080), V(0, 40, -150) },
	{ "low avenue", V(-20, 45, 620), V(-20, 60, -350) },
	{ "flying height", V(-1000, 320, -750), V(200, 150, 100) },
	{ "flying height 2", V(1000, 320, 650), V(-100, 120, -100) },
	{ "above roofs", V(-300, 260, 200), V(400, 60, -500) },
	{ "window side", V(-950, 300, 950), V(-1404, 330, -250) },
}
local oldC, oldT = cam.CFrame, cam.CameraType
cam.CameraType = Enum.CameraType.Scriptable
local function measure()
	local r = {}
	for i, s in spots do
		cam.CFrame = CFrame.lookAt(s[2], s[3])
		for _ = 1, 25 do RS.Heartbeat:Wait() end
		local n, cpu, gpu = 0, 0, 0
		for _ = 1, 40 do RS.Heartbeat:Wait(); n += 1; cpu += S.RenderCPUFrameTime; gpu += S.RenderGPUFrameTime end
		r[i] = { S.SceneDrawcallCount, S.SceneTriangleCount, S.ShadowsDrawcallCount, cpu / n * 1000, gpu / n * 1000, S.ShadowsTriangleCount }
	end
	return r
end
local arena, rug = workspace:FindFirstChild("Arena"), workspace:FindFirstChild("CityRug")
local g = { rug = {}, decals = {}, mesh = {}, parts = {}, small = {}, lights = {} }
for _, d in rug and rug:GetDescendants() or {} do if d:IsA("BasePart") and d.Transparency < 1 then table.insert(g.rug, d) end end
for _, d in arena:GetDescendants() do
	if d:IsA("Decal") then table.insert(g.decals, d)
	elseif d:IsA("BasePart") and d.Transparency < 1 then
		table.insert(d:IsA("MeshPart") and g.mesh or g.parts, d)
		if d.Size.Magnitude < 6 then table.insert(g.small, d) end
	end
end
local function hide(list, v) for i, d in list do d.LocalTransparencyModifier = v; if i % 4000 == 0 then task.wait() end end end
local out = {}
local function row(name, r)
	local t = {}
	for i, s in spots do local x = r[i]; table.insert(t, ("%s: draws %d (+shadow %d) tris %.2fM/%.2fM cpu %.2f gpu %.2f"):format(s[1], x[1], x[3], x[2] / 1e6, x[6] / 1e6, x[4], x[5])) end
	table.insert(out, name .. "\n   " .. table.concat(t, "\n   "))
end
local ok, err = pcall(function()
	row("ALL", measure())
	for _, k in { "rug", "decals", "small", "mesh", "parts" } do
		hide(g[k], 1); task.wait(0.5)
		row(("WITHOUT %s (%d)"):format(k, #g[k]), measure())
		hide(g[k], 0)
	end
	task.wait(0.5)
	row("ALL again", measure())
end)
for _, k in g do hide(k, 0) end
cam.CameraType = oldT; cam.CFrame = oldC
return (ok and "" or "ERR " .. tostring(err) .. "\n") .. table.concat(out, "\n")
