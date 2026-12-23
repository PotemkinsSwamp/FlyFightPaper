-- Play client: close fights with light mode off and on (light-server.lua holds eleven planes in rings round one spot; the camera looks at them from
-- 165 studs). Joins and waits for the ring first, then: the planes as they came;
-- every plane in a heavy skin and trail (one mix, the same on every day this ran), and without trails; the three trails made lighter on
-- 2026-12-23, old against new; then all eleven in one trail at a time. Runs by itself, the answer goes to LightFight. About 2.5 min. 2026-12-23
-- Old against new needs the old trail files in PlaneTrails' folder OldTrails and a PlaneTrails that picks them by DevOldTrails (a test copy, never in src).
local RS, S = game:GetService("RunService"), game:GetService("Stats")
local pl = game.Players.LocalPlayer
local MIDDLE = Vector3.new(0, 400, 350)
local MIX = { { "galaxy", "circuit_trace" }, { "dragon", "dragon_embers" }, { "origami_crane", "folded_petals" }, { "comic_book", "confetti" }, { "lava", "volcano" }, { "phantom", "spirit_wake" },
	{ "holographic", "rainbow_marker" }, { "pixel_invader", "pixel_burst" }, { "thunderstorm", "storm_sparks" }, { "circuit_board", "spray_paint" }, { "tie_dye", "music_notes" }, { "neon_grid", "stardust" } }
local THREE = { "rocket_smoke", "doodle_line", "pixel_burst" }
local own, trails = {}, "own" -- trails: own, heavy, three, none, or one trail's name for all
local function dress()
	local i = 0
	for _, m in workspace.Planes:GetChildren() do
		if tonumber(m.Name) then continue end
		i += 1
		own[m] = own[m] or { m:GetAttribute("Skin"), m:GetAttribute("Trail") }
		local want = if trails == "own" then own[m] else MIX[(i - 1) % #MIX + 1]
		m:SetAttribute("Skin", want[1])
		m:SetAttribute("Trail", if trails == "none" then nil elseif trails == "three" then THREE[i % 3 + 1] elseif trails == "own" or trails == "heavy" then want[2] else trails)
	end
end
local function light(on) -- and wait until the room has changed
	pl:SetAttribute("DevLight", on or nil)
	local t = os.clock()
	repeat RS.Heartbeat:Wait() until (workspace:FindFirstChild("LightTown") ~= nil) == on and (workspace:FindFirstChild("MatchLook") == nil) == on or os.clock() - t > 8
	return os.clock() - t
end
local tot, o = {}, {}
local function run(name, secs)
	local t = tot[name] or { dt = {}, near = 0, far = 0, looks = 0, draws = 0, tris = 0 }
	tot[name] = t
	local start = os.clock()
	while os.clock() - start < secs do
		t.dt[#t.dt + 1] = RS.RenderStepped:Wait() * 1000
		if #t.dt % 40 == 0 then
			t.looks += 1; t.draws += S.SceneDrawcallCount; t.tris += S.SceneTriangleCount / 1000
			for _, m in workspace.Planes:GetChildren() do
				local r = m:FindFirstChild("Root")
				if r and m:GetAttribute("State") == "FLYING" and not tonumber(m.Name) then if (r.Position - workspace.CurrentCamera.CFrame.Position).Magnitude < 300 then t.near += 1 else t.far += 1 end end
			end
		end
	end
end
local function report()
	local lines = table.clone(o)
	for name, t in tot do
		local a = table.clone(t.dt) table.sort(a)
		local sum = 0 for _, x in a do sum += x end
		lines[#lines + 1] = ("%s: average %.2f, middle %.2f, slow 5%% %.2f, slowest 1%% %.1f, worst %.0f (%d frames; %.1f planes near, %.1f far, draws %.0f, triangles %.0fk)"):format(name, sum / #a, a[#a // 2], a[math.ceil(#a * 0.95)], a[math.ceil(#a * 0.99)], a[#a], #a, t.near / t.looks, t.far / t.looks, t.draws / t.looks, t.tris / t.looks)
	end
	table.sort(lines)
	pl:SetAttribute("LightFight", table.concat(lines, "\n"))
	return table.concat(lines, "\n")
end
local function wear(which, old) -- take the trails off first, so that each is built by the version asked for
	trails = "none"; dress(); task.wait(0.4)
	pl:SetAttribute("DevOldTrails", old or nil)
	trails = which; dress()
end
local function fight()
	for _ = 1, 2 do
		light(false); task.wait(1); run("1 as they came, off", 3)
		light(true); task.wait(1); run("2 as they came, on", 3)
	end
	report()
	trails = "heavy"; dress(); task.wait(6)
	for _ = 1, 2 do
		light(false); dress(); task.wait(1); run("3 all heavy, off", 5)
		light(true); dress(); task.wait(1); run("4 all heavy, on", 5)
		trails = "none"; dress(); task.wait(1.5); run("5 all heavy, on, no trails", 4)
		trails = "heavy"; dress(); task.wait(1.5)
	end
	report()
	for _ = 1, 2 do
		wear("three", true); task.wait(2.5); run("6 the three, on, old", 4)
		wear("three"); task.wait(3.5); run("7 the three, on, new", 4)
	end
	report()
	for _, id in { "none", "circuit_trace", "folded_petals", "confetti", "rainbow_marker", "none", "storm_sparks", "music_notes", "stardust", "shard_dust", "spirit_wake", "none" } do
		wear(id); task.wait(1.6); run(if id == "none" then "8 none" else "8 " .. id, 2)
	end
end
task.spawn(function()
	local t0 = os.clock()
	local ok, err = pcall(function()
		local Root = game.ReplicatedStorage:WaitForChild("FlyFightPaper", 20)
		local act, fl = Root:WaitForChild("RoundAction", 20), Root:WaitForChild("FlightAction", 20)
		repeat task.wait(0.5) until workspace:FindFirstChild("FarPlanes") or os.clock() - t0 > 40
		act:FireServer("mapReady"); task.wait(1); act:FireServer("join")
		local mine
		repeat task.wait(0.5); mine = workspace.Planes:FindFirstChild(tostring(pl.UserId)) until (mine and mine:GetAttribute("State")) or os.clock() - t0 > 60
		pl:SetAttribute("DevAutopilot", "loop"); task.wait(1); fl:FireServer("mixedBots")
		repeat fl:FireServer("launch"); task.wait(1) until mine:GetAttribute("State") == "FLYING" or os.clock() - t0 > 75
		local function ring()
			local n = 0
			for _, m in workspace.Planes:GetChildren() do local r = m:FindFirstChild("Root") if r and not tonumber(m.Name) and (r.Position - MIDDLE).Magnitude < 180 then n += 1 end end
			return n
		end
		repeat task.wait(0.5) until ring() >= 11 or os.clock() - t0 > 100
		pl:SetAttribute("LightFight", ring() .. " in the ring")
		task.wait(2)
		RS:BindToRenderStep("LightCam", Enum.RenderPriority.Last.Value - 50, function() workspace.CurrentCamera.CFrame = CFrame.lookAt(MIDDLE + Vector3.new(0, 45, -160), MIDDLE) end)
		fight()
	end)
	o[1] = if ok then "0 done" else "0 ERROR " .. tostring(err)
	o[1] ..= (" after %.0f s"):format(os.clock() - t0)
	report()
end)
return "started"
