-- waits until step WANT has flown 8 s with my plane in the air, then hands over to mpcap
local p
for _ = 1, 160 do
	local at = tostring(workspace:GetAttribute("ClaudeAt"))
	p = workspace.Planes:FindFirstChild(tostring(game.Players.LocalPlayer.UserId))
	if string.find(at, "^WANT") and p and p:GetAttribute("State") == "FLYING" then break end
	task.wait(0.25)
end
task.wait(WAITS)
