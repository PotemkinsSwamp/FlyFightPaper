-- (halves of seconds as rows, for fit.py) The worst whole seconds of a real match and what filled them (Play CLIENT, after join; flies my plane like drops.lua).
-- PROFILE: also keeps a MicroProfiler recording of the slowest seconds in _G.MP, and two usual ones (mpread.lua reads them).
local SECS, PROFILE = 100, false
local RS, P, S = game:GetService("RunService"), game:GetService("Players").LocalPlayer, game:GetService("Stats")
local Root = game.ReplicatedStorage.FlyFightPaper
local C if PROFILE then local L = require("@rbx/LibMP") C = L.Control C:SetFrameLimit(150) C:EnableProfiler(true) C:EnableCapture(true) C:ShowUI(true) task.wait(.3) C:ShowUI(false) _G.MP = {} end
local K = { cpu = "RenderCPUFrameTime", gpu = "RenderGPUFrameTime", draw = "SceneDrawcallCount", tri = "SceneTriangleCount", stri = "ShadowsTriangleCount", moving = "MovingPrimitivesCount", ui = "UI2DDrawcallCount" }
local ev, cons, planes = {}, {}, workspace.Planes
local function note(k) ev[k] = (ev[k] or 0) + 1 end
local function key(o, root, sign) local p, last, below = o, nil, nil while p and p ~= root do below = last last = p p = p.Parent end note(sign .. (last and last.Name:gsub("%d%d%d+", "#") or "?") .. (below and "/" .. below.Name:gsub("%d%d%d+", "#"):gsub("roster:%d+", "bot") or "")) end
for _, r in { { workspace, "" }, { P.PlayerGui, "gui " } } do
	table.insert(cons, r[1].DescendantAdded:Connect(function(o) key(o, r[1], "+" .. r[2]) end)) table.insert(cons, r[1].DescendantRemoving:Connect(function(o) key(o, r[1], "-" .. r[2]) end))
end
local sec, list, t0, all, quiet, med = nil, {}, os.clock(), {}, 0, 8
local function me() return planes:FindFirstChild(tostring(P.UserId)) end
local function fresh(t) local s = { at = t, n = 0, ms = 0, max = 0, st = {} } for k in K do s[k] = 0 end return s end
sec = fresh(0) table.insert(cons, RS.PreRender:Connect(function(dt)
	local t = os.clock() - t0 if t < quiet then ev = {} sec = fresh(t) return end
	sec.n += 1 sec.ms += dt * 1000 sec.max = math.max(sec.max, dt * 1000)
	for k, v in K do sec[k] += S[v] end
	if sec.ms >= 500 then
		local p, cam = me(), workspace.CurrentCamera
		sec.state = p and tostring(p:GetAttribute("State")) or "none" local near, seen = {}, 0
		for _, q in planes:GetChildren() do local d = (q:GetPivot().Position - cam.CFrame.Position).Magnitude local _, on = cam:WorldToViewportPoint(q:GetPivot().Position)
			if on and q:GetAttribute("State") == "FLYING" then seen += 1 if d < 300 then table.insert(near, (q == p and "ME" or tostring(q:GetAttribute("Trail"))) .. "@" .. math.floor(d)) end end end
		sec.near, sec.seen, sec.ev = table.concat(near, " "), seen, ev ev = {} table.insert(list, sec) local avg = sec.ms / sec.n table.insert(all, avg)
		local c = table.clone(all) table.sort(c) med = c[math.ceil(#c / 2)]
		if PROFILE and #all > 5 then local slow = avg > med * 1.35 _G.MPn = _G.MPn or {}
			local kind = slow and "slow" or (avg < med * 1.08 and avg > med * .92) and "usual" local have = 0 for _, m in _G.MP do if m.kind == kind then have += 1 end end
			if kind and have < (slow and 7 or 2) then quiet = t + 1.5 local tag = ("%s %.1f ms at %.0fs me %s seen %d near %s"):format(kind, avg, t, sec.state, seen, sec.near)
				task.defer(function() table.insert(_G.MP, { kind = kind, tag = tag, flying = seen, stat = "", buf = C:CaptureToBufferSync() }) end) end end
		sec = fresh(t)
	end
end))
local last = 0
while os.clock() - t0 < SECS do
	local p = me() local st = p and p:GetAttribute("State")
	if st == "DESK" and os.clock() - last > 2.5 then last = os.clock() Root.FlightAction:FireServer("launch") end
	if st == "FLYING" then if P:GetAttribute("DevAutopilot") ~= "loop" then P:SetAttribute("DevAutopilot", "loop") end elseif P:GetAttribute("DevAutopilot") then P:SetAttribute("DevAutopilot", nil) end
	task.wait(.25)
end
for _, c in cons do c:Disconnect() end if C then C:EnableProfiler(false) end
local by = {} for _, s in list do local b = by[s.state] or { 0, 0, 0 } by[s.state] = b b[1] += 1 b[2] += s.ms b[3] += s.n end
local out = { ("%d seconds, median %.1f ms"):format(#list, med) } for k, b in by do table.insert(out, ("  %s: %d s, %.1f ms"):format(k, b[1], b[2] / b[3])) end
local function n(s, pat, ...) local t = 0 for k, v in s.ev do for _, p in { pat, ... } do if k:find(p) then t += v break end end end return t end
out = { "ms,max,cpu,gpu,draw,tri,stri,moving,ui,seen,state,shotin,shotout,feed,deathin,deathout,planein,planeout,trailin,trailout,ahead,foldcam,dome,booster,weapon,firein" }
for _, s in list do table.insert(out, table.concat({ ("%.2f"):format(s.ms / s.n), ("%.1f"):format(s.max), ("%.2f"):format(s.cpu / s.n * 1000), ("%.2f"):format(s.gpu / s.n * 1000), math.floor(s.draw / s.n), math.floor(s.tri / s.n / 1000), math.floor(s.stri / s.n / 1000), math.floor(s.moving / s.n), math.floor(s.ui / s.n), s.seen, s.state,
	n(s, "^%+CombatEffects/Shot"), n(s, "^%-CombatEffects/Shot"), n(s, "KillFeed"), n(s, "^%+PlaneDeaths"), n(s, "^%-PlaneDeaths"), n(s, "^%+Planes"), n(s, "^%-Planes"), n(s, "^%+Trails"), n(s, "^%-Trails"), n(s, "SkinsAhead"), n(s, "FoldCam"), n(s, "ProtectionDome"), n(s, "BoosterMotion"), n(s, "WeaponMotion"), n(s, "^%+FireShots") }, ",")) end
return table.concat(out, "\n")
