-- Client: wear the Phantom and Spirit Wake, then join a match.
local player = game.Players.LocalPlayer
local root = game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local deadline = os.clock() + 20
repeat task.wait(0.2) until player:GetAttribute("Dev") == true or os.clock() > deadline
root.RoundAction:FireServer("devSkin", "phantom")
player:SetAttribute("DevTrail", "spirit_wake")
task.wait(0.5)
if not player:GetAttribute("InMatch") then root.RoundAction:FireServer("join") end
task.wait(3)
local notes = {}
for _, g in player.PlayerGui:GetDescendants() do
	if g.Name:find("RewardNotice") then table.insert(notes, g:GetFullName()) end
end
return ("Dev=%s DevSkin=%s InMatch=%s notices=%d"):format(tostring(player:GetAttribute("Dev")), tostring(player:GetAttribute("DevSkin")), tostring(player:GetAttribute("InMatch")), #notes)
