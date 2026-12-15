-- Run on the combined local Play server before joining. This checks the real
-- layout separate from the live round and never changes the server's map.
return function()
    assert(game.PlaceId==0 and game.RunService:IsStudio() and game.RunService:IsServer())
    local root=game.ReplicatedStorage.FlyFightPaper
    local room=workspace.Arena
    assert(not room:GetAttribute("LabStart") and room:FindFirstChild("Dry ice"))
    local ballot=require(root.Trial.RoomBallot)
    local rng=Random.new(2041)
    for _,three in {false,true} do
        local mask,covered,slates=nil,{},{}
        for _=1,1200 do
            local slate,draw=ballot.deal(rng,mask,three)
            assert(draw~=mask and draw>=1 and draw<=6)
            covered[draw]=true
            mask=draw
            local rooms={}
            for _,id in ballot.modes do rooms[ballot.resolve(slate,id)]=true end
            assert(rooms.Lab and rooms.Town and (rooms.Snow==true)==three)
            slates[slate.FFA..slate.TDM..slate.CONTROL]=true
            assert(not pcall(ballot.resolve,slate,"Town"))
        end
        for i=1,6 do assert(covered[i]) end
        local count=0
        for _ in slates do count+=1 end
        assert(count==6)
    end
    local window=require(root.Trial.FlightWindow)
    local rules=require(root.Shared.FlightRules)
    local control=require(root.Shared.MatchRules)
    local fog=game.HttpService:JSONDecode(room["Dry ice"].Airways.Value).top
    local cfg=require(root.Generated.Gameplay)
    for _,zone in cfg.rounds.control_zones do
        local c=Vector3.new(table.unpack(zone.center))
        local bottom=c-Vector3.yAxis*zone.half_height
        assert(bottom.Y-22>fog and control.inZone(bottom,zone),zone.name)
        assert(not control.inZone(bottom-Vector3.yAxis,zone))
        assert(not control.inZone(Vector3.new(c.X,fog,c.Z),zone))
    end
    assert(#workspace.SpeedPickups:GetChildren()==20)
    local flight=require(game.ServerScriptService.FlyFightPaper.FlightService)
    local rig=Instance.new("Model")
    rig:SetAttribute("State","FLYING")
    rig:SetAttribute("BoostMax",90)
    local hitCount=0
    local match={fans={},spitballs=function()return 0 end,onPickup=function()hitCount+=1 end}
    for _,marker in workspace.SpeedPickups:GetChildren() do
        local at,size=marker.Position,marker.Size
        local d=(if size.X==18 then Vector3.xAxis else Vector3.zAxis)*120
        assert(at.Y-size.Y/2>fog and rules.segmentHitsBox(at,size,at+d,at-d),marker.Name)
        assert(rules.segmentHitsBox(at,size,at-d,at+d))
        local outside=at+Vector3.yAxis*(size.Y/2+1)
        assert(not rules.segmentHitsBox(at,size,outside+d,outside-d))
        -- A detached copy exercises the game's real speed and recharge code.
        -- The check leaves the live pickup usable and grants no progress.
        for _,dir in {-1,1} do
            local token=marker:Clone()
            token:SetAttribute("ReadyAt",0)
            match.pickups={token}
            local now=workspace:GetServerTimeNow()
            local pos=at+d*dir
            local sample={model=rig,body={Position=pos,CFrame=CFrame.new(pos)},launchAt=now,pickupFrom=at-d*dir}
            rig:SetAttribute("Boost",0)
            flight.regionsFor(match,sample,now)
            assert(sample.pickupBonus>0 and sample.pickupUntil>now and rig:GetAttribute("Boost")>0)
            sample.pickupFrom=at-d*dir
            flight.regionsFor(match,sample,now+.1)
            token:Destroy()
        end
    end
    rig:Destroy()
    assert(hitCount==40,"double collection")
    local zero=Vector3.zero
    local speed=106*require(root.Generated.Gameplay).flight.lift_dive_max_speed_factor
    local velocity=Vector3.xAxis*speed
    local dummy=Instance.new("Model")
    local p={body={Position=zero},model=dummy,launchAt=12,checkAt=12,corrections=4,blink=true,seenPos=velocity*8}
    window.launch(p)
    assert(p.seenPos==zero and not p.blink and p.corrections==0)
    -- A late sample of regular flight, with a repeat read at 250 ms.
    -- The old clock credited only the second half of the movement.
    window.checked(p,12.25,true)
    p.checkAt=12.25
    local dt=window.elapsed(p,12.5)
    assert(dt==.5)
    assert(not rules.movementAllowed(zero,velocity*.5,velocity,.25,speed))
    assert(rules.movementAllowed(zero,velocity*.5,velocity,dt,speed))
    assert(not rules.movementAllowed(zero,velocity*2,velocity,dt,speed))
    assert(not rules.movementAllowed(zero,velocity*.5,velocity*5,dt,speed))
    p.checkAt=99
    assert(window.elapsed(p,99.25)==.5)
    window.checked(p,99.25,false)
    assert(dummy:GetAttribute("TrialPullbacks")==1)
    dummy:Destroy()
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
                assert(#signs==(town and 10 or 5) and #w.speed_pickups.spots==20)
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
    assert(not root.Trial:FindFirstChild("LabAwards"))
    local station=room.NeutralDesk1
    local found=0
    for _,part in room["Outer workstations"]:GetChildren() do
        if part.Name=="Worktop" and (part.Position-station.Position).Magnitude<24 then
            found+=1
            assert(part.Size.Z>=420 and part.Position.Y+part.Size.Y*.5==176)
        end
    end
    assert(found==1)
    for _,spec in {{"Fire extinguisher","Volcano table",176},{"V1 Star beaker","Shelf",178}} do
        local unit=room[spec[1]]
        box.FilterType=Enum.RaycastFilterType.Exclude
        box.FilterDescendantsInstances={unit}
        local base=math.huge
        for _,part in unit:GetChildren() do
            if not part:IsA("BasePart") then continue end
            assert(#workspace:GetPartsInPart(part,box)==0,part.Name.." intersects another model")
            local cf=part.CFrame
            local half=part.Size/2
            local ext=cf.RightVector:Abs()*half.X+cf.UpVector:Abs()*half.Y+cf.LookVector:Abs()*half.Z
            base=math.min(base,cf.Y-ext.Y)
        end
        assert(math.abs(base-spec[3])<.01)
        local origin=unit:GetBoundingBox().Position
        local hit=workspace:Raycast(V(origin.X,base+.1,origin.Z),-V(0,1,0),params)
        assert(hit and hit.Instance.Name==spec[2],spec[1].." unsupported")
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
    return "6 lab zones, 40 two-way pickups, 20 misses, flight timing, worktop and two supports, 2400 ballots, all 12 slates, 8 map settings swaps, 5 targets on solid surfaces, 3 clear vote lanes, 3 blocked dives rejected and 1 clear pursuit"
end
