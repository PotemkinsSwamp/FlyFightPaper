-- Play client: what each group costs in a live match. Fixed camera over the fight; each group is switched off and on in
-- turn, two rounds, so where the planes happen to be cancels out. Play only: everything here is thrown away with it.
-- HALVES and HALF split the groups over several runs of under a minute.
assert(game:GetService("RunService"):IsRunning(), "Play only")
local S, RS, L = game:GetService("Stats"), game:GetService("RunService"), game.Lighting
local pg = game.Players.LocalPlayer.PlayerGui
local cam = workspace.CurrentCamera
local function each(root, class, prop, off)
	local kept = {}
	return function(hidden)
		if hidden then
			table.clear(kept)
			for i, d in root:GetDescendants() do if d:IsA(class) and d[prop] ~= off then kept[d] = d[prop]; d[prop] = off end end
		else for d, v in kept do pcall(function() d[prop] = v end) end end
	end
end
local groups = {
	{ "nothing", function() end },
	{ "screen words and buttons (ScreenGui)", each(pg, "ScreenGui", "Enabled", false) },
	{ "signs in the world (Billboard/SurfaceGui)", (function() local a, b = each(workspace, "LayerCollector", "Enabled", false), each(pg, "SurfaceGui", "Enabled", false); return function(h) a(h); b(h) end end)() },
	{ "shadows", function(h) L.GlobalShadows = not h end },
	{ "screen effects (bloom, rays, grading)", each(L, "PostEffect", "Enabled", false) },
	{ "atmosphere", (function() local a = L:FindFirstChildOfClass("Atmosphere"); return function(h) if a then a.Parent = not h and L or nil end end end)() },
	{ "outlines (Highlight)", (function() local a, b = each(workspace, "Highlight", "Enabled", false), each(pg, "Highlight", "Enabled", false); return function(h) a(h); b(h) end end)() },
	{ "particles", each(workspace, "ParticleEmitter", "Enabled", false) },
	{ "ribbons and beams", (function() local a, b = each(workspace, "Trail", "Enabled", false), each(workspace, "Beam", "Enabled", false); return function(h) a(h); b(h) end end)() },
	{ "lamps (Point/SurfaceLight)", each(workspace, "Light", "Enabled", false) },
	{ "town decals", each(workspace.Arena, "Decal", "LocalTransparencyModifier", 1) },
	{ "rug", each(workspace.CityRug, "BasePart", "LocalTransparencyModifier", 1) },
	{ "planes' shadows", each(workspace.Planes, "BasePart", "CastShadow", false) },
	{ "town's shadows", each(workspace.Arena, "BasePart", "CastShadow", false) },
}
local keys = { "RenderCPUFrameTime", "RenderGPUFrameTime", "SceneDrawcallCount", "ShadowsDrawcallCount", "UI2DDrawcallCount", "UI3DDrawcallCount" }
local cams = { { Vector3.new(-900, 420, 700), Vector3.new(100, 200, -100) }, { Vector3.new(900, 420, -700), Vector3.new(-100, 200, 100) } }
local kind = cam.CameraType
RS:BindToRenderStep("ClaudeCam", 3000, function() local c = cams[1 + math.floor(os.clock() / 2) % 2]; cam.CFrame = CFrame.lookAt(c[1], c[2]) end)
local tot = {}
local ok, err = pcall(function()
	for round = 1, 2 do
		for i, g in groups do
			if i > 1 and i % HALVES ~= HALF then continue end
			g[2](true)
			task.wait(0.5)
			local t = tot[i] or { n = 0, s = 0 }; tot[i] = t
			local t0 = os.clock()
			while os.clock() - t0 < 3 do
				local dt = RS.RenderStepped:Wait()
				t.n += 1; t.s += dt
				for _, k in keys do local okk, v = pcall(function() return S[k] end); t[k] = (t[k] or 0) + (okk and v or 0) end
			end
			g[2](false)
			task.wait(0.3)
		end
	end
end)
RS:UnbindFromRenderStep("ClaudeCam")
local out = { ok and "" or "ERR " .. tostring(err) }
for i, g in groups do
	local t = tot[i]
	if t then table.insert(out, ("without %s: frame %.2f ms (%.0f a second), draw cpu %.2f, gpu %.2f, draws %.0f shadow %.0f ui %.0f/%.0f"):format(g[1], t.s / t.n * 1000, t.n / t.s, t[keys[1]] / t.n * 1000, t[keys[2]] / t.n * 1000, t[keys[3]] / t.n, t[keys[4]] / t.n, t[keys[5]] / t.n, t[keys[6]] / t.n)) end
end
return table.concat(out, "\n")
