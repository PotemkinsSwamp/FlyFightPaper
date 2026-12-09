-- Play only. Use the same temporary override as Studio's Dev skin picker.
assert(game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsRunning())
local player,other=table.unpack(game.Players:GetPlayers())
assert(player and not other)
local s=Instance.new("LocalScript")
s.Name="MotionReview"
s.Source=[=[
 local p=game.Players.LocalPlayer
 local looks=require(p.PlayerScripts.FlyFightPaper.PlaneLooks)
 local action=game.ReplicatedStorage.FlyFightPaper.RoundAction
 local event=Instance.new("BindableEvent")
 event.Name="ReviewHull"
 event.Event:Connect(function(id)
  looks.setDevSkin(id)
  action:FireServer("devSkin",id)
 end)
 event.Parent=p.PlayerScripts
]=]
s.Parent=player.PlayerGui
return "OK"
