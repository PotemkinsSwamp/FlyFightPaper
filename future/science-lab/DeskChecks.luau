-- Run in a 12-plane ThreeMaps rehearsal with the voting papers down.
return function()
    local run=game:GetService("RunService")
    assert(run:IsStudio() and game.PlaceId==0)
    local root=game.ReplicatedStorage.FlyFightPaper
    assert(require(root.Generated.Gameplay).rounds.vote_seconds==20)
    local pilots=workspace.Planes:GetChildren()
    assert(#pilots==12,"wait for every desk")
    local spots={}
    for _,p in pilots do
        assert(p:GetAttribute("State")=="DESK" and p.Root.Anchored)
        assert(not p:GetAttribute("ServiceBusy") and not p:GetAttribute("Held"))
        assert(p:GetAttribute("Health")==p:GetAttribute("MaxHealth"))
        for _,point in spots do assert((point-p.Root.Position).Magnitude>10,"shared desk") end
        table.insert(spots,p.Root.Position)
    end
    if run:IsServer() then
        local s=game.ServerStorage.MatchStatus:Invoke()
        assert(s.phase=="VOTE" and s.phaseEndsAt-s.now<=20)
        for id,mode in s.votes do
            assert(s.participants[id].controllerType=="human")
            assert(table.find(require(root.Trial.RoomBallot).modes,mode))
        end
    else
        local gui=game.Players.LocalPlayer.PlayerGui
        local layout=gui.DeskBallot.Layout
        assert(gui.DeskBallot.Enabled and gui.DeskHangar.Cover.Visible)
        assert(not gui.MatchInfo.Enabled and not gui.RoundEnd.Cover.Visible)
        local seen={}
        for _,mode in require(root.Trial.RoomBallot).modes do
            local card=layout.Clothesline[mode]["Vote"..mode]
            assert(card.Illustration.IsLoaded and card.Labels.IsLoaded)
            local name=card.MapPaper.Map.Text
            assert(name~="" and not seen[name],"duplicate destination")
            seen[name]=true
            for _,label in {card.MapPaper.Map,card.Mode,card.Votes} do
                assert(label.TextBounds.X<=label.AbsoluteSize.X and label.TextBounds.Y<=label.AbsoluteSize.Y,label.Name.." overflow")
            end
        end
    end
    return "12 separate healthy desks and ballot checks passed"
end
