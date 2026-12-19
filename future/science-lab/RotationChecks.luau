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
    -- Both sides of a transfer must still have the original direct children.
    local shelf=game.ReplicatedStorage.MapShelf
    local town=if lab then shelf.Town.Arena else room
    local science=if lab then room else shelf.Lab.Arena
    for _,where in {room,shelf.Town.Arena,shelf.Lab.Arena} do
        local groups=0
        for _,v in where:GetChildren() do
            assert(not v.Name:match("^Arriving_"),"unfinished room transfer")
            if v.Name=="CityToys" then groups+=1 end
        end
        assert(groups==(if where==town or where==science then 1 else 0),"wrong toys")
    end
    for _,shell in shelf:GetChildren() do
        if shell.Name:match("^Vacant_") then assert(#shell:GetChildren()==0,"stranded scenery") end
    end
    assert(town.CityToys:FindFirstChild("MonorailTrain"))
    assert(town.CityToys:FindFirstChild("desk-hangar"))
    assert(town.CityToys:FindFirstChild("car-taxi"))
    assert(#town.CityToys:GetChildren()>14000 and #town.Ducts:GetChildren()>2800)
    assert(#science["Clear tubes"]:GetChildren()>5800)
    assert((#workspace.CityRug:GetChildren()>0)==not lab)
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
    if run:IsServer() then
        local state=game.ServerStorage.MatchStatus:Invoke()
        assert(state.phase=="ACTIVE")
        local teams={["team:1"]=0,["team:2"]=0}
        for id in pilots do
            local p=assert(state.participants[id],"unbound plane "..id)
            assert(p.present and p.lifeId,"missing pilot life "..id)
            assert(workspace.Planes[id]:GetAttribute("Team")==(p.teamId or ""),"team label mismatch")
            if state.mode=="FFA" then
                assert(not p.teamId,"stale team")
            else
                teams[p.teamId]+=1
            end
        end
        if state.mode~="FFA" then assert(teams["team:1"]==6 and teams["team:2"]==6,"unbalanced transfer") end
    end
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
        -- Originals must be visible again in both the active and parked maps.
        local benches,trees,caps=0,0,0
        for _,p in town.CityToys:GetChildren() do
            if not p:IsA("BasePart") or p.Position.X>=-1470 then continue end
            assert(p.LocalTransparencyModifier==0,"hidden playground piece "..p.Name)
            if p.Name=="bench" then benches+=1 elseif p.Name:match("^tree%-") then trees+=1 end
        end
        assert(benches==3 and trees==46,"incomplete playground")
        local study=game.Players.LocalPlayer.PlayerScripts.SnowStudy
        local snowArt=winter or study:FindFirstChild("SnowDay")
        if snowArt and snowArt:GetAttribute("Ready") then
            for _,p in snowArt:GetChildren() do
                if p.Name:match("^Outside_tree") then
                    caps+=1
                    assert(p.LocalTransparencyModifier==0,"hidden snow cap")
                end
            end
            assert(caps==34,"incomplete tree snow")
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
