local root=game.ReplicatedStorage.FlyFightPaper
assert(not _G.BeeGameRenderer,"Restart Play to clear the earlier preview")
if not require(root.Generated.Trails).trails.pollen_bloom then
 local f=Instance.new("Folder")
 f.Name="TrailReviewModules"
 f.Parent=game.Players.LocalPlayer.PlayerScripts
 _G.PXTest.modules=f
end
