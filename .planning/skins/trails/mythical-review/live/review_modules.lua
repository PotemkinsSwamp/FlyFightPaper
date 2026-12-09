local root=game.ReplicatedStorage.FlyFightPaper
assert(not _G.BeeGameRenderer,"Restart Play to clear the earlier preview")
if not require(root.Generated.Trails).trails[_G.PXTest.trail] then
 local f=Instance.new("Folder")
 f.Name="TrailReviewModules"
 f.Parent=game.Players.LocalPlayer.PlayerScripts
 _G.PXTest.modules=f
end
