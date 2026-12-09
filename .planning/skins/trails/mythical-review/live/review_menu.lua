-- Compatibility for a private Play session started before the menu update.
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsRunning() and run:IsServer())
local player,other=table.unpack(game.Players:GetPlayers())
assert(player and not other and player:GetAttribute("Dev"))
local s=Instance.new("LocalScript")
s.Name="ReviewMenuLoader"
local m=Instance.new("ModuleScript")
m.Name="ReviewDevTools"
-- MENU_SOURCE
m.Parent=s
s.Source=[=[
 local p=game.Players.LocalPlayer
 local old=p.PlayerGui:WaitForChild("DevMenu")
 if old:GetAttribute("NamedSkinPicker") then return end
 local m=script:WaitForChild("ReviewDevTools"):Clone()
 m.Parent=p.PlayerScripts.FlyFightPaper
 require(m).menu("Looks")
 old:Destroy()
]=]
s.Parent=player.PlayerGui
return "OK"
