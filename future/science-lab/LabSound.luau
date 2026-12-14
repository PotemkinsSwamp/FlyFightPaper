-- Share the game's sound pool and volume control. Never play every rock in a storm.
local Sound={}
local audio
local after={}
function Sound.play(name,at,range,gap)
    if not game:GetService("RunService"):IsClient() then return end
    local camera=workspace.CurrentCamera
    if not camera or at and (at-camera.CFrame.Position).Magnitude>range then return end
    local now=os.clock()
    if now<(after[name] or 0) then return end
    after[name]=now+gap
    if not audio then
        local scripts=game.Players.LocalPlayer:FindFirstChild("PlayerScripts")
        local folder=scripts and scripts:FindFirstChild("FlyFightPaper")
        if not folder or not folder:FindFirstChild("Audio") then return end
        audio=require(folder.Audio)
    end
    audio.play(name,at,range,"Laboratory")
end
return Sound
