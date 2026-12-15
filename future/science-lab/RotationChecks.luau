-- Local Studio only. Sample the active match after desks and avatars load.
-- Run independently on server and client, including after each room change.
return function(expected)
    local run=game:GetService("RunService")
    assert(run:IsStudio() and game.PlaceId==0)
    local root=game.ReplicatedStorage.FlyFightPaper
    local room=workspace.Arena
    local snow,lab=expected=="Snow",expected=="Lab"
    assert(workspace:GetAttribute("ActiveRoom")==expected)
    assert(workspace:GetAttribute("ActiveMap")==(if lab then "Lab" else "Town"))
    assert((root:GetAttribute("SnowRound")~=nil)==snow)
    assert((room:GetAttribute("LabStart")~=nil)==lab)
    assert((room:FindFirstChild("PondGiant")~=nil)==snow)
    assert((room:FindFirstChild("SnowIce")~=nil)==snow)
    assert((room:FindFirstChild("Volcano")~=nil)==lab)
    -- Both rooms store desk and chair parts in CityToys. Only City has the train.
    local toys=assert(room:FindFirstChild("CityToys"))
    assert((toys:FindFirstChild("MonorailTrain")~=nil)==not lab)
    assert((toys:FindFirstChild("fountain")~=nil)==not lab)
    if not lab then
        assert(not room:GetAttribute("CloudUntil") and not room:GetAttribute("EruptionAt"))
    end
    local pilots,students={},{}
    for _,p in workspace.Planes:GetChildren() do
        assert(not pilots[p.Name],"duplicate pilot")
        pilots[p.Name]=true
        if not snow then assert((p:GetAttribute("SnowLoss") or 0)==0) end
    end
    local count=0
    for _,kid in room:GetChildren() do
        if not kid:GetAttribute("SeatedAvatar") then continue end
        local id=kid:GetAttribute("PilotId")
        assert(id and not students[id],"duplicate student")
        students[id]=true
        count+=1
    end
    assert(#workspace.SpeedPickups:GetChildren()==20)
    assert(#workspace.Planes:GetChildren()==12 and count==12,"wait for full roster")
    if run:IsClient() then
        local winter=workspace:FindFirstChild("SnowDay")
        local heaters=workspace:FindFirstChild("SnowHeaters")
        assert(game.Lighting.SnowDayLight.Enabled==snow)
        assert((winter~=nil)==snow and (heaters~=nil)==snow)
        if snow then
            assert(winter:GetAttribute("Ready") and #heaters:GetChildren()==4)
            -- Detached chips share this folder briefly. Only count intact groups.
            local groups={}
            for _,v in winter.HangingIce:GetChildren() do
                if v:IsA("Model") then
                    assert(not groups[v.Name],"duplicate ice group")
                    groups[v.Name]=true
                else assert(v:IsA("MeshPart"),"unexpected ice visual") end
            end
            for _,v in root.IceRoutes:GetChildren() do
                assert(groups[v.Name],"missing ice group "..v.Name)
                groups[v.Name]=nil
            end
            assert(not next(groups),"extra ice group")
        end
        assert(not root:GetAttribute("RoomTrip"))
        local gui=game.Players.LocalPlayer.PlayerGui["Change classrooms"]
        assert(not gui.Enabled and not gui:FindFirstChild("Window flight"))
        assert(not workspace.CurrentCamera:FindFirstChild("ClassroomFlyover"))
        assert(not workspace.CurrentCamera:FindFirstChild("Passing wind"))
        assert(not workspace.CurrentCamera:FindFirstChild("Weather change"))
        assert(not workspace.CurrentCamera:FindFirstChild("Winter light"))
        assert(game.Lighting:FindFirstChildWhichIsA("Sky"))
        assert(math.abs(game.Lighting.ClockTime-12.7)<.01 and math.abs(game.Lighting.GeographicLatitude-15)<.01)
    end
    return expected.." passed"
end
