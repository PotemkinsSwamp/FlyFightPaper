-- Play client: which long frames belong to light mode, and which are there without it? Joins, flies on the autopilot, 20 s with it off (the
-- control), 30 on, 4 off, 8 on. Every frame over 25 ms with where in the frame it went and what changed in it. The answer is also in
-- LocalPlayer's LightFreeze (a long freeze cuts execute_luau off). Run light-server.lua's first half before it. About 80 s. 2026-12-23
local RS, S = game:GetService("RunService"), game:GetService("Stats")
local pl = game.Players.LocalPlayer
local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper", 20)
local t0 = os.clock()
local act, fl = Root:WaitForChild("RoundAction", 20), Root:WaitForChild("FlightAction", 20)
repeat task.wait(0.5) until workspace:FindFirstChild("FarPlanes") or os.clock() - t0 > 40
act:FireServer("mapReady"); task.wait(1); act:FireServer("join")
local mine
repeat task.wait(0.5); mine = workspace.Planes:FindFirstChild(tostring(pl.UserId)) until (mine and mine:GetAttribute("State")) or os.clock() - t0 > 60
pl:SetAttribute("DevAutopilot", "loop"); task.wait(1); fl:FireServer("mixedBots")
repeat fl:FireServer("launch"); task.wait(1) until mine:GetAttribute("State") == "FLYING" or os.clock() - t0 > 75

local events, cons = {}, {}
local function note(text) events[#events + 1] = text end
local function on(signal, f) cons[#cons + 1] = signal:Connect(f) end
local added, removed, gui = 0, 0, 0
on(workspace.DescendantAdded, function() added += 1 end)
on(workspace.DescendantRemoving, function() removed += 1 end)
on(pl.PlayerGui.DescendantAdded, function() gui += 1 end)
on(workspace.ChildAdded, function(c) note("+" .. c.Name) end)
on(workspace.ChildRemoved, function(c) note("-" .. c.Name) end)
on(workspace:GetAttributeChangedSignal("SoundsLoaded"), function() note("sounds loaded") end)
local function ahead(g) if g.Name == "SkinsAhead" then note("skins ahead begins"); on(g.ChildAdded, function() note("a skin ahead +") end); on(g.ChildRemoved, function() note("a skin ahead -") end) end end
on(pl.PlayerGui.ChildAdded, ahead)
for _, g in pl.PlayerGui:GetChildren() do ahead(g) end
local function watch(m)
	on(m:GetAttributeChangedSignal("Far"), function() note(m:GetAttribute("Far") and "plain" or "whole") end)
	on(m:GetAttributeChangedSignal("State"), function() note(tostring(m:GetAttribute("Trail")) .. " " .. tostring(m:GetAttribute("State"))) end)
end
for _, m in workspace.Planes:GetChildren() do watch(m) end
on(workspace.Planes.ChildAdded, watch)
on(game:GetService("LogService").MessageOut, function(text) note("log: " .. string.sub(text, 1, 60)) end)
-- the longest wait between two points of the frame
local last, lastName, gap, gapName = os.clock(), "?", 0, "?"
local function point(name) return function() local now = os.clock(); if now - last > gap then gap, gapName = now - last, lastName .. ">" .. name end last, lastName = now, name end end
on(RS.PreRender, point("render")); on(RS.PreAnimation, point("anim")); on(RS.PreSimulation, point("sim")); on(RS.PostSimulation, point("done"))

local o = { "flying after " .. math.round(os.clock() - t0) .. " s; sounds " .. tostring(workspace:GetAttribute("SoundsLoaded")) .. ", skins ahead " .. tostring(pl.PlayerGui:FindFirstChild("SkinsAhead") ~= nil) }
local mem = S:GetTotalMemoryUsageMb()
local function run(name, secs)
	local start, dts, long, all = os.clock(), {}, {}, {}
	local seen = #events
	while os.clock() - start < secs do
		added, removed, gui, gap = 0, 0, 0, 0
		local e = #events
		local dt = RS.RenderStepped:Wait() * 1000
		dts[#dts + 1] = dt
		if dt > 25 then
			local m = S:GetTotalMemoryUsageMb()
			long[#long + 1] = ("  %.0f ms at %.1f s (server clock %.2f): %.0f ms in %s; +%d -%d pieces, +%d screen, %+.0f MB, events: %s"):format(dt, os.clock() - start, workspace:GetServerTimeNow() % 1000, gap * 1000, gapName, added, removed, gui, m - mem,
				table.concat(events, ", ", math.max(e - 1, 1), math.min(#events, e + 8)))
			mem = m
		end
	end
	table.sort(dts)
	local sum = 0 for _, x in dts do sum += x end
	for i = seen + 1, #events do if string.find(events[i], "ahead") or string.find(events[i], "LightTown") or string.find(events[i], "MatchLook") or string.find(events[i], "sounds") then all[#all + 1] = events[i] end end
	o[#o + 1] = ("%s: average %.2f, middle %.2f, slow 5%% %.2f, slowest 1%% %.1f, worst %.0f; %d over 25 ms, %d over 40\n%s\n  seen: %s"):format(name, sum / #dts, dts[#dts // 2], dts[math.ceil(#dts * 0.95)], dts[math.ceil(#dts * 0.99)], dts[#dts], #long,
		#dts - (function() local n = 0 for _, x in dts do if x <= 40 then n += 1 end end return n end)(), table.concat(long, "\n", 1, math.min(#long, 14)), table.concat(all, ", "))
	pl:SetAttribute("LightFreeze", table.concat(o, "\n"))
end
run("off", 20)
pl:SetAttribute("DevLight", true); run("on", 30)
pl:SetAttribute("DevLight", nil); run("off again", 4)
pl:SetAttribute("DevLight", true); run("on again", 8)
for _, c in cons do c:Disconnect() end
return table.concat(o, "\n")
