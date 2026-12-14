-- Run on the solo FlightTest server before joining. No persistent changes.
return function()
    assert(game.PlaceId==0 and game.RunService:IsStudio() and game.RunService:IsServer())
    local a=workspace.Arena
    assert(not a:GetAttribute("LabStart"))
    local shared=game.ReplicatedStorage.FlyFightPaper.Shared
    local cloud=require(shared.LabCloud)
    local notice=require(shared.LabWarning)
    local fog=require(shared.LabFog)
    local service=require(game.ServerScriptService.FlyFightPaper.CombatService)
    local V=Vector3.new
    local now=workspace:GetServerTimeNow()
    local can=a["Fire extinguisher"]
    local tank=can.Tank
    local active=now-28
    local function checks()
        for _,at in {60,300} do
            local begin=at-4
            assert(not notice.remaining(begin-.01,begin,4))
            for i=0,3 do
                assert(math.ceil(notice.remaining(begin+i+.43,begin,4))==4-i)
            end
            assert(not notice.remaining(at,begin,4))
            assert(not notice.remaining(at+.2,begin,4))
        end
        assert(not notice.remaining(0,nil,4))
        assert(not cloud.contact(tank,now))
        a:SetAttribute("LabStart",active)
        task.wait()
        assert(not cloud.contact(a.Blackboard.Slate,now))
        service.chalkHit({},tank,now)
        local center=a:GetAttribute("CloudAt")
        assert(center and a:GetAttribute("CloudUntil")==now+42 and a:GetAttribute("CloudReadyAt")==now+75)
        local finish=now+42
        for t=0,30 do assert(cloud.strength(finish,now+t)==1) end
        assert(cloud.strength(finish,now+36)==.5)
        for t=31,42 do assert(cloud.strength(finish,now+t)<cloud.strength(finish,now+t-1)) end
        assert(cloud.strength(finish,finish)==0 and cloud.strength(nil,now)==0)
        assert(cloud.inside(center))
        assert(cloud.inside(V(-580,322,-470)) and cloud.inside(V(-700,310,-515)))
        for _,axis in {V(800,0,0),V(0,350,0),V(0,0,550)} do
            assert(cloud.inside(center+axis*.995) and not cloud.inside(center+axis*1.01))
            assert(cloud.blocks(center-axis*2,center+axis*2))
            assert(cloud.blocks(center,center+axis*2))
        end
        local hangars=0
        for _,part in a.CityToys:GetChildren() do
            if part.Name=="desk-hangar" then
                hangars+=1
                for x=-1,1 do for y=-1,1 do for z=-1,1 do
                    assert(not cloud.inside(part.CFrame*(part.Size*V(x,y,z)/2)),"covered hangar")
                end end end
            end
        end
        assert(not cloud.blocks(center+V(-900,354,0),center+V(900,354,0)))
        assert(not cloud.blocks(V(-940,230,-840),V(930,230,-840)))
        assert(hangars==16,"missing hangar checks")
        local d=V(-1300,102,-600)
        assert(fog.insideTube(d) and not cloud.blocks(d,d-Vector3.yAxis*12))
        assert(cloud.blocks(d,V(450,100,900)))
        assert(not cloud.contact(tank,now+74.99))
        a:SetAttribute("CloudUntil",workspace:GetServerTimeNow()+1)
        assert(not cloud.inside(center+V(145,0,0)))
        a:SetAttribute("CloudUntil",now-1)
        assert(not cloud.inside(center))
        assert(cloud.contact(tank,now+75))
    end
    local ok,why=pcall(checks)
    a:SetAttribute("LabStart",nil)
    task.wait(.15)
    assert(ok,why)
    assert(not a:GetAttribute("CloudReadyAt") and not a:GetAttribute("CloudUntil"))
    return "Both countdowns, late entry, cover, fog, tube, shrink, cooldown and reset passed"
end
