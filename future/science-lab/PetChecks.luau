-- Local Play server only. Disposable flights, real map queries and pet decision loop.
return function()
    assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio() and game:GetService("RunService"):IsServer())
    local shared=game.ReplicatedStorage.FlyFightPaper.Shared
    local trial=shared.LabGerbil:Clone()
    trial.Parent=shared
    local Pet=require(trial)
    trial:Destroy()
    Pet.start(workspace.Arena)
    local Route=require(shared.LabRoute)
    local arena=workspace.Arena
    local net=Route.new(game.HttpService:JSONDecode(arena["Dry ice"].Airways.Value))
    -- Diagram numbers are stable even when the pathfinder sorts nodes by X.
    local moved=Vector3.new(-1300,146,-600)
    local oldMouth=Vector3.new(450,146,900)
    local fog=require(shared.LabFog)
    assert(fog.insideTube(moved-Vector3.yAxis*44))
    assert(not fog.insideTube(oldMouth-Vector3.yAxis*44))
    local found=false
    for _,port in net.ports do
        if port.p==moved then found=true end
        assert(port.p~=oldMouth)
    end
    assert(found,"Missing opening 2 at the chalkboard/window corner")
    local routes={}
    local jumps=0
    for seed=1,30 do
        local plan=Route.plan(net,seed*5.392)
        local visited,route={},""
        local home=0
        local old
        for _,s in plan do
            if s.mode=="Watch" then
                assert(not visited[s.index])
                visited[s.index]=true
                route..=tostring(s.index)
            elseif s.mode=="Rest" then
                assert(math.abs(s.start-home)<.01)
                assert(math.min(480,s.finish)-s.start>=29.99)
                home+=150
            end
        end
        assert(#route==5 and home==600)
        routes[route]=true
        for n=0,480*30 do
            local cf=Route.pose(net,plan,n/30)
            assert(cf.X==cf.X)
            if old then
                jumps=math.max(jumps,(cf.Position-old.Position).Magnitude)
                assert(cf.LookVector:Dot(old.LookVector)>.88,"abrupt turn at "..n/30)
            end
            old=cf
        end
    end
    local count=0
    for _ in routes do count+=1 end
    assert(count>=8 and jumps<10)
    local old=arena:GetAttribute("LabStart")
    local hint=arena:GetAttribute("GerbilMove")
    assert(not old,"Run before joining a match")
    local cases=0
    local function cross(tube,speed,protected,level,frequency,dodge)
        cases+=1
        local epoch=workspace:GetServerTimeNow()-cases
        local plan=Route.plan(net,epoch)
        local t=plan[4].start+2
        if tube then
            -- Locate the straight just past the cage elbow, independent of trip speed.
            t=plan[3].start
            repeat t+=.01 until Route.pose(net,plan,t).Z<=894
        end
        local cf=Route.pose(net,plan,t)
        local direction=tube and -cf.LookVector or Vector3.xAxis
        local start=cf.Position-direction*44+Vector3.yAxis*11
        local plane={body={Position=start,AssemblyLinearVelocity=direction*speed},model=Instance.new("Model")}
        plane.model:SetAttribute("Health",120)
        local flight={hits=0}
        function flight:protected()return protected end
        function flight:damage(p,amt,cause,ignore,how)
            assert(amt==120 and cause=="collision" and not ignore and how.kind=="labGerbil")
            self.hits+=1
            return amt
        end
        arena:SetAttribute("LabStart",epoch)
        for n=0,frequency do
            plane.body.Position=start+direction*speed*n/frequency
            if dodge then
                plane.body.Position+=Vector3.zAxis*math.max(0,(n/frequency-.08)*60)
            end
            Pet.step(flight,plane,1/frequency,level,tube,epoch+t+n/frequency)
        end
        plane.model:Destroy()
        assert(flight.hits==((speed<=108 and level=="FLYING" and not protected and not dodge) and 1 or 0),
            "wrong catch "..tostring(start).." "..tostring(tube).." "..speed.." "..frequency.." "..flight.hits)
    end
    local mood=arena:GetAttribute("GerbilMood")
    local ok,why=pcall(function()
        local epoch=workspace:GetServerTimeNow()-4
        arena:SetAttribute("LabStart",epoch)
        local cf=Route.pose(net,Route.plan(net,epoch),4)
        local a=cf.Position+Vector3.yAxis*55
        local d=-Vector3.yAxis*65
        assert(not Pet.react(a+Vector3.xAxis*34,d,1,epoch+4))
        assert(not Pet.react(a,d,1,epoch+4,nil,.18))
        assert(Pet.react(a,d,1,epoch+4))
        assert(arena:GetAttribute("GerbilMood").Y==1)
        assert(Pet.react(a,d,1,epoch+4.2))
        assert(arena:GetAttribute("GerbilMood").Y==2)
        assert(Pet.react(a,d,1,epoch+4.35))
        assert(arena:GetAttribute("GerbilMood").Y==2)
        assert(Pet.react(a,d,1,epoch+8))
        assert(arena:GetAttribute("GerbilMood").Y==1)
        local wall=arena.Habitat:FindFirstChild("Wall")
        assert(wall)
        local behind=cf.Position+Vector3.zAxis*42
        assert(Pet.react(behind,-Vector3.zAxis*3,1,epoch+8.2,{Instance=wall,Position=behind,Distance=1}))
        assert(not Pet.react(behind,-Vector3.zAxis*3,1,epoch+8.2,{Instance=arena.Habitat:FindFirstChild("Litter"),Position=behind,Distance=1}))
        for _,tube in {false,true} do
            for _,fps in {20,60,120} do
                cross(tube,62,false,"FLYING",fps)
                cross(tube,108,false,"FLYING",fps)
                if not tube then cross(false,108,false,"FLYING",fps,true) end
                cross(tube,145,false,"FLYING",fps)
                cross(tube,62,true,"FLYING",fps)
                cross(tube,62,false,"DESK",fps)
            end
        end
    end)
    arena:SetAttribute("LabStart",old)
    arena:SetAttribute("GerbilMove",hint)
    arena:SetAttribute("GerbilMood",mood)
    assert(ok,why)
    return {rounds=30,distinct=count,largestStep=jumps,passes=cases}
end
