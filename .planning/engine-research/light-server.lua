-- Play server, beside light-freeze.lua and light-fight.lua (2026-12-23). Its own long steps go to workspace's ServerLong. With workspace's
-- LightFight set (any time in the Play), the bots fly rings round one spot in open air over the town: a close fight that is the same
-- every time, with their real skins, trails and shots; nobody folds.
local RS = game:GetService("RunService")
if not workspace:GetAttribute("ServerLong") then
	workspace:SetAttribute("ServerLong", "-")
	RS.Heartbeat:Connect(function(dt) if dt > 0.15 then workspace:SetAttribute("ServerLong", workspace:GetAttribute("ServerLong") .. (" %.0f ms at %.2f;"):format(dt * 1000, workspace:GetServerTimeNow() % 1000)) end end)
end
if not workspace:GetAttribute("LightFight") then return "watching the server's steps" end
local MIDDLE, t0 = Vector3.new(0, 400, 350), os.clock()
local seat = {}
local function free() -- the lowest place no living plane has (bots are swapped for others at the start)
	local used = {}
	for m, k in seat do if m.Parent then used[k] = true else seat[m] = nil end end
	for k = 0, 11 do if not used[k] then return k end end
	return 0
end
local turn
turn = RS.Heartbeat:Connect(function()
	for _, m in workspace.Planes:GetChildren() do
		local body = m:FindFirstChild("Root")
		if m:GetAttribute("State") ~= "FLYING" or not body then continue end
		m:SetAttribute("Health", m:GetAttribute("MaxHealth"))
		if tonumber(m.Name) then continue end -- (Alan's own plane flies itself)
		seat[m] = seat[m] or free()
		local k = seat[m]
		local radius, height = 45 + (k % 4) * 24, (k % 3 - 1) * 32
		local a = k * 1.7 + (os.clock() - t0) * 105 / radius
		local at = MIDDLE + Vector3.new(math.cos(a) * radius, height, math.sin(a) * radius)
		local ahead = Vector3.new(-math.sin(a), 0, math.cos(a))
		body.CFrame = CFrame.lookAt(at, at + ahead)
		body.AssemblyLinearVelocity = ahead * 105
		body.AssemblyAngularVelocity = Vector3.zero
	end
end)
return "the ring flies"
