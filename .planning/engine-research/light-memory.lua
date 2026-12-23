-- Play client: what kind of memory changes across a freeze (over 0.4 s)? Runs by itself; read LocalPlayer's LightMemory. 2026-12-23
local RS, S = game:GetService("RunService"), game:GetService("Stats")
local pl = game.Players.LocalPlayer
pl:SetAttribute("LightMemory", "-")
local tags = Enum.DeveloperMemoryTag:GetEnumItems()
local function read() local t = { S:GetTotalMemoryUsageMb(), S.SceneDrawcallCount, S.SceneTriangleCount, S.InstanceCount } for _, tag in tags do t[tag.Name] = S:GetMemoryUsageMbForTag(tag) end return t end
local before, at = read(), os.clock()
RS.RenderStepped:Connect(function(dt)
	if dt > 0.4 then
		local now, o = read(), {}
		for k, v in now do if math.abs(v - before[k]) > (type(k) == "string" and 2 or 0) then o[#o + 1] = ("%s %.0f->%.0f"):format(tostring(k), before[k], v) end end
		pl:SetAttribute("LightMemory", pl:GetAttribute("LightMemory") .. ("\n%.0f ms at %.2f, light %s: %s"):format(dt * 1000, workspace:GetServerTimeNow() % 1000, tostring(game.ReplicatedStorage.FlyFightPaper:GetAttribute("LightMode")), table.concat(o, "; ")))
		before, at = now, os.clock()
	elseif os.clock() - at > 0.5 then before, at = read(), os.clock() end
end)
return "watching memory"
