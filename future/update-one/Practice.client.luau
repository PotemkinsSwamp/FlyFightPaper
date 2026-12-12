local Run=game:GetService("RunService")
assert(Run:IsStudio() and game.PlaceId==0)
local player=game.Players.LocalPlayer
local root=game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local endpoint=assert(root:WaitForChild("Preview",15),"Preview self-checks did not pass")
pcall(function() game.StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All,false) end)
local function invoke(action,revision)
    return endpoint:InvokeServer(action,revision)
end
for _,name in {"PaperUI","ProfileCard","ScreenFit","LevelBar","ProfileView","PrestigeFrame","PrestigeBoard"} do
    script.Parent:WaitForChild(name)
end
local show=require(script.Parent.ProfileView)
local view=show(player:WaitForChild("PlayerGui"),invoke,true)
-- Local review controls use the same actions as the practice page.
local preview=Instance.new("BindableFunction")
preview.Name="Review"
preview.OnInvoke=function(action)
    if type(action)=="number" then view.show(action)
    elseif type(action)=="string" and action:match("^rank%d+$") then view.show(3,tonumber(action:sub(5)))
    elseif action=="short" then view.reviewHold(.4)
    elseif action=="confirm" then view.reviewHold(2.4)
    elseif action=="reset" or action=="round" or action=="cap" then view.action(action) end
end
preview.Parent=script
