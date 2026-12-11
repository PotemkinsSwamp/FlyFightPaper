-- Client, full room: put each trail on every plane in turn; report what drew, what warned, and the free growable meshes.
local A = game:GetService("AssetService")
local player = game.Players.LocalPlayer
local TRAILS = _G.RoomTrails or { "spirit_wake", "dye_swirl", "doodle_line", "rocket_smoke" }
local warns = {}
local conn = game:GetService("LogService").MessageOut:Connect(function(msg, kind)
	if kind ~= Enum.MessageType.MessageOutput and kind ~= Enum.MessageType.MessageInfo and #warns < 10 then table.insert(warns, msg:sub(1, 150)) end
end)
local function free()
	local made = {}
	for i = 1, 40 do
		local ok, m = pcall(function() return A:CreateEditableMesh() end)
		if not ok or not m then break end
		table.insert(made, m)
	end
	local n = #made
	for _, m in made do m:Destroy() end
	return n
end
local out = {}
for _, trail in TRAILS do
	player:SetAttribute("DevTrail", trail)
	task.wait(7)
	local names, planes = {}, 0
	for _, d in workspace:GetDescendants() do
		if d:IsA("MeshPart") and d.Transparency < 1 and d:FindFirstAncestor("Trails") then names[d.Name] = (names[d.Name] or 0) + 1 end
	end
	local list = {}
	for name, n in names do table.insert(list, name .. " x" .. n) end
	table.sort(list)
	table.insert(out, ("%s: free %d | %s"):format(trail, free(), table.concat(list, ", "):sub(1, 260)))
end
conn:Disconnect()
return table.concat(out, "\n") .. "\nwarnings/errors (" .. #warns .. "): " .. table.concat(warns, " || ")
