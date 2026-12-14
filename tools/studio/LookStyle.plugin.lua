-- Studio plugin for Dev > Room > "Look" (RoomLook.luau): a game script may not change Lighting.LightingStyle, a
-- plugin may. In a Studio Play it copies the player's "LookStyle" attribute (Realistic in a match, Soft otherwise)
-- into Lighting. Install: copy this file into %LOCALAPPDATA%\Roblox\Plugins (tools/studio/install_look_style.ps1).
local RunService = game:GetService("RunService")
if not (RunService:IsRunning() and RunService:IsClient()) then return end
local Players = game:GetService("Players")
while not Players.LocalPlayer do Players:GetPropertyChangedSignal("LocalPlayer"):Wait() end
local player = Players.LocalPlayer
local function sync()
	local style = player:GetAttribute("LookStyle")
	if style then game:GetService("Lighting").LightingStyle = Enum.LightingStyle[style] end
end
player:GetAttributeChangedSignal("LookStyle"):Connect(sync)
sync()
