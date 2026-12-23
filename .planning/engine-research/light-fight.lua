-- Play client: a close fight with light mode off and on (light-server.lua holds eleven planes in rings round one spot; the camera looks at them from
-- 165 studs). First as they came, then every plane in a heavy skin and trail, and with light mode the same without their trails: what would
-- lighter trails give? The answer is also in LocalPlayer's LightFight. About 80 s. 2026-12-23
local RS, S = game:GetService("RunService"), game:GetService("Stats")
local pl = game.Players.LocalPlayer
local MIDDLE = Vector3.new(0, 400, 350)
RS:BindToRenderStep("LightCam", Enum.RenderPriority.Last.Value - 50, function() workspace.CurrentCamera.CFrame = CFrame.lookAt(MIDDLE + Vector3.new(0, 45, -160), MIDDLE) end)
local MIX = { { "galaxy", "circuit_trace" }, { "dragon", "dragon_embers" }, { "origami_crane", "folded_petals" }, { "comic_book", "confetti" }, { "lava", "volcano" }, { "phantom", "spirit_wake" },
	{ "holographic", "rainbow_marker" }, { "pixel_invader", "pixel_burst" }, { "thunderstorm", "storm_sparks" }, { "circuit_board", "spray_paint" }, { "tie_dye", "music_notes" }, { "neon_grid", "stardust" } }
local own, trails = {}, "own"
local function dress()
	local i = 0
	for _, m in workspace.Planes:GetChildren() do
		if tonumber(m.Name) then continue end
		i += 1
		own[m] = own[m] or { m:GetAttribute("Skin"), m:GetAttribute("Trail") }
		local want = if trails == "own" then own[m] else MIX[(i - 1) % #MIX + 1]
		m:SetAttribute("Skin", want[1]); m:SetAttribute("Trail", if trails == "none" then nil else want[2])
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
local ok, err = pcall(function()
	for _ = 1, 2 do
		light(false); task.wait(1); run("1 as they came, off", 5)
		light(true); task.wait(1); run("2 as they came, on", 5)
	end
	report()
	trails = "heavy"; dress(); task.wait(6)
	for _ = 1, 2 do
		light(false); dress(); task.wait(1); run("3 all heavy, off", 5)
		light(true); dress(); task.wait(1); run("4 all heavy, on", 5)
		trails = "none"; dress(); task.wait(1.5); run("5 all heavy, on, no trails", 4)
		trails = "heavy"; dress(); task.wait(1.5)
	end
end)
if not ok then o[1] = "0 ERROR " .. tostring(err) end
return report()
