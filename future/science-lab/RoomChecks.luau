-- Run on the combined local Play server before joining. This checks the real
-- layout separate from the live round and never changes the server's map.
return function()
    assert(game.PlaceId==0 and game.RunService:IsStudio() and game.RunService:IsServer())
    local root=game.ReplicatedStorage.FlyFightPaper
    local room=workspace.Arena
    assert(not room:GetAttribute("LabStart") and room:FindFirstChild("Dry ice"))
    local ballot=require(root.Trial.RoomBallot)
    local mask,covered=nil,{}
    local rng=Random.new(2041)
    for _=1,1200 do
        local slate,draw=ballot.deal(rng,mask)
        assert(draw~=mask and draw>=1 and draw<=6)
        covered[draw]=true
        mask=draw
        local rooms={}
        for _,id in ballot.modes do rooms[ballot.resolve(slate,id)]=true end
        assert(rooms.Lab and rooms.Town)
        assert(not pcall(ballot.resolve,slate,"Town"))
    end
    for i=1,6 do assert(covered[i]) end
    local settings=require(root.Trial.MapSettings)
    local g=require(root.Generated.Gameplay)
    local w,signs,zones=g.world,g.world.paper_targets,g.rounds.control_zones
    -- Do this only in the Studio command VM. The room server runs separately.
    local function tests()
        for i=1,4 do
            for _,key in {"Town","Lab"} do
                settings.apply(key)
                local town=key=="Town"
                assert(g.world==w and w.paper_targets==signs and g.rounds.control_zones==zones)
                assert(#signs==(town and 10 or 5) and #w.speed_pickups.spots==(town and 20 or 6))
                assert(w.monorail.enabled==town and (#w.ducts.fans.spots>0)==town)
                assert((zones[1].name=="Volcano")==not town)
            end
        end
        assert(not pcall(settings.apply,"Unknown"))
    end
    local ok,reason=pcall(tests)
    settings.apply("Lab")
    assert(ok,reason)
    local box=OverlapParams.new()
    box.FilterType=Enum.RaycastFilterType.Include
    box.FilterDescendantsInstances={room}
    box.RespectCanCollide=true
    local params=RaycastParams.new()
    params.FilterType=box.FilterType
    params.FilterDescendantsInstances={room}
    params.RespectCanCollide=true
    local rules=require(root.Shared.CombatRules)
    local V=Vector3.new
    for _,row in signs do
        local cf=rules.paperTargetPose(row)
        assert(#workspace:GetPartBoundsInBox(cf,V(14,16,1),box)==0,row.design.." clips")
        for _,x in {-7,0,7} do
            local h=workspace:Raycast(cf.Position+cf.RightVector*x,-Vector3.yAxis*10,params)
            assert(h and math.abs(h.Position.Y-row.at[2])<.12,row.design.." unsupported")
        end
    end
    for _,row in g.rounds.vote_rings do
        local a=V(table.unpack(row.center))
        assert(#workspace:GetPartBoundsInBox(CFrame.lookAt(a,V(0,a.Y,0)),V(280,280,110),box)==0,row.mode)
    end
    local pilot=require(root.Shared.LabPilot)
    local b={mode="search",profile={duct_follow_chance=1},lastKnown=V(150,143,0),lastVelocity=V(120,0,0),random=Random.new(1)}
    local p={stats={health=120,lift=90,speed=125},body={CFrame=CFrame.lookAt(Vector3.zero,Vector3.xAxis)},
        model={GetAttribute=function(_,key) return key=="Health" and 120 or 80 end}}
    for blocked=1,4 do
        b.rollAt=nil
        local i=0
        local stub={routes={clear=function() i+=1 return i~=blocked end}}
        pilot.dip(stub,p,b,V(0,194,0),10)
        assert((b.dip~=nil)==(blocked==4),"blind dive")
    end
    return "1200 ballots, all 6 slates, 8 map settings swaps, 5 targets on solid surfaces, 3 clear vote lanes, 3 blocked dives rejected and 1 clear pursuit"
end
