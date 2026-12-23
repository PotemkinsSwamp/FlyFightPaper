-- Play client at Roblox's level 1 (settings().Rendering.QualityLevel set in Edit first), flying on DevAutopilot among 11 bots: light mode off,
-- on, and on with the hidden pieces taken out as well (does hiding save as much as taking out?). About 55 s. Then checks that every plane
-- near the camera is whole and in one piece, and every far one plain. 2026-12-23
local S, RS = game:GetService("Stats"), game:GetService("RunService")
local pl = game.Players.LocalPlayer
local Root = game.ReplicatedStorage.FlyFightPaper
local taken = {}
local function out(on)
	if on then for _, n in { "ClassroomDecor", "Ducts", "Schoolyard", "CityToys" } do local d = workspace.Arena:FindFirstChild(n); if d then taken[d] = d.Parent; d.Parent = nil end end
	else for d, p in taken do d.Parent = p end table.clear(taken) end
end
local function light(on) pl:SetAttribute("DevLight", on or nil) end
local ways = {
	{ "off", function() light(false) end, function() end },
	{ "light", function() light(true) end, function() end },
	{ "light, pieces out", function() light(true); task.wait(1); out(true) end, function() out(false) end },
}
local me = tostring(pl.UserId)
local function mine() return workspace.Planes:FindFirstChild(me) end
local tot, bad, counts = {}, {}, {}
local function look(tag)
	local eye, far, near = workspace.CurrentCamera.CFrame.Position, 0, 0
	for _, m in workspace.Planes:GetChildren() do
		local r, a = m:FindFirstChild("Root"), m:FindFirstChild("Appearance")
		if r and m.Name ~= me and m:GetAttribute("State") == "FLYING" then
			if m:GetAttribute("Far") then far += 1; if a then bad[tag .. ": a far plane still has its parts"] = true end
			else near += 1
				if not a then bad[tag .. ": a near plane has no parts"] = true else
					for _, p in a:GetChildren() do if p:IsA("BasePart") and (p.Position - r.Position).Magnitude > 25 then bad[tag .. ": " .. m.Name .. " " .. p.Name .. (" is %.0f studs from its plane"):format((p.Position - r.Position).Magnitude)] = true end end
				end
				if tag ~= "off" and (r.Position - eye).Magnitude > 345 then bad[tag .. ": not plain at " .. math.round((r.Position - eye).Magnitude)] = true end
			end
		end
	end
	local c = counts[tag] or { 0, 0, 0 }; counts[tag] = c; c[1] += far; c[2] += near; c[3] += 1
end
local ok, err = pcall(function()
	for _ = 1, 3 do for i, w in ways do
		w[2](); task.wait(i == 1 and 1 or 2)
		local t = tot[i] or {}; tot[i] = t
		local t0, n = os.clock(), 0
		while os.clock() - t0 < 3.6 do
			local dt = RS.RenderStepped:Wait()
			local p = mine()
			if p and p:GetAttribute("State") == "FLYING" then t[#t + 1] = { dt * 1000, S.RenderCPUFrameTime * 1000, S.SceneDrawcallCount, S.SceneTriangleCount } end
			n += 1; if n % 40 == 0 then look(w[1]) end
		end
		w[3]()
	end end
end)
out(false); light(false)
local o = { ok and "" or "ERR " .. tostring(err) }
for i, w in ways do
	local t = tot[i]
	if t and #t > 10 then
		local a, sums = {}, { 0, 0, 0, 0 }
		for _, x in t do a[#a + 1] = x[1]; for k = 1, 4 do sums[k] += x[k] end end
		table.sort(a)
		local c = counts[w[1]] or { 0, 0, 1 }
		o[#o + 1] = ("%s: average %.2f ms, middle %.2f, slow 5%% %.2f, render %.2f, draws %.0f, triangles %.0fk (%d frames; others flying: %.1f far, %.1f near)"):format(w[1], sums[1] / #t, a[math.ceil(#a / 2)], a[math.ceil(#a * 0.95)], sums[2] / #t, sums[3] / #t, sums[4] / #t / 1000, #t, c[1] / c[3], c[2] / c[3])
	end
end
for k in bad do o[#o + 1] = "BAD " .. k end
return table.concat(o, "\n")
