-- Plays the other players' microphones, each as loud as the next wherever they sit (Roblox's own voice fades with
-- distance, and the desks are far apart). Who may hear whom is the server's (VoiceService): a microphone it keeps from
-- this player is silent here.
local Players = game:GetService("Players")
local VoiceOut = {}
local player = Players.LocalPlayer

function VoiceOut.start()
	local ok, speakers = pcall(Instance.new, "AudioDeviceOutput") -- (the PC version has none)
	if not ok then return end
	speakers.Name, speakers.Parent = "VoiceOut", workspace
	local function other(someone)
		if someone == player then return end -- never your own voice
		local function plug(device)
			if not device:IsA("AudioDeviceInput") then return end
			local wire = Instance.new("Wire")
			wire.SourceInstance, wire.TargetInstance, wire.Parent = device, speakers, device
		end
		for _, child in someone:GetChildren() do plug(child) end
		someone.ChildAdded:Connect(plug)
	end
	for _, someone in Players:GetPlayers() do other(someone) end
	Players.PlayerAdded:Connect(other)
end

return VoiceOut
