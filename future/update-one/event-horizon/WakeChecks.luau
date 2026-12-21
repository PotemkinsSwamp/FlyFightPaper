-- Client test against the actual bound skin and trail. No player state changes.
return function()
    assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
    local source=game.ReplicatedStorage.FlyFightPaper.Trial.EventHorizon
    local skin,trail=require(source),require(source.GravityWell)
    local model=Instance.new("Model")
    local anchor=Instance.new("Part",model)
    local function check()
        model:SetAttribute("NovaStreak",8)
        model:SetAttribute("Skin","skin_nova")
        skin.attach(model,{origin=CFrame.identity,k=1},function(part,frame)
            part.Parent=model
            return {C0=frame}
        end,false)
        assert(not skin.awakening(model),"streamed in charged")
        local s={anchor=anchor,start=os.clock()-3,history={},pixelsPerStud=10}
        local origin=CFrame.new(0,4000,0)
        for i=44,0,-1 do table.insert(s.history,{frame=origin*CFrame.new(0,0,i)}) end
        trail.start(s,model)
        local count=0
        for _,p in anchor:GetChildren() do
            if p:IsA("BasePart") then
                assert(not p.CanCollide and not p.CanTouch and not p.CanQuery)
                if p.Name=="World" then count+=1 end
            end
        end
        assert(count==4)
        local function set(n)
            model:SetAttribute("NovaStreak",n)
            game:GetService("RunService").Heartbeat:Wait()
            return skin.awakening(model)
        end
        assert(not set(7))
        local event=assert(set(8))
        assert(set(9)==event,"repeated burst")
        local function sample(age)
            s.drawGravity(event+age,origin)
            local far,ring=0,0
            for _,p in anchor:GetChildren() do
                if p.Name=="World" then far=math.max(far,(p.Position-anchor.Position).Magnitude) end
                if p.Name=="Rebound" and p.Transparency<1 then ring=math.max(ring,(p.Position-anchor.Position).Magnitude) end
            end
            return far,ring
        end
        assert(sample(0)>28 and sample(1.4)<.01)
        sample(1.57)
        assert(anchor.Ignition.Transparency<.01)
        local _,first=sample(1.95)
        local _,last=sample(2.93)
        assert(first>6 and first<13 and last>31)
        assert(sample(6.5)>30)
        model:SetAttribute("Skin","skin_crown")
        assert(not set(0))
        event=assert(set(8))
        local far,ring=sample(1.57)
        assert(far>25 and ring==0 and anchor.Ignition.Transparency==1,"unpaired wake")
        local _,late=sample(2.32)
        assert(late==0)
        return true
    end
    local ok,err=pcall(check)
    skin.clear(model)
    model:Destroy()
    assert(ok,tostring(err))
    return true
end
