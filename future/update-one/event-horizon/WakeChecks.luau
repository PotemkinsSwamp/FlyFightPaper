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
        model:SetAttribute("NovaCombo",1)
        skin.attach(model,{origin=CFrame.identity,k=1},function(part,frame)
            part.Parent=model
            return {C0=frame}
        end,false)
        assert(not skin.awakening(model),"streamed in charged")
        local s={anchor=anchor,start=os.clock()-3,history={},pixelsPerStud=10}
        local origin=CFrame.new(0,4000,0)
        for i=44,0,-1 do table.insert(s.history,{frame=origin*CFrame.new(0,0,i)}) end
        trail.start(s,model)
        local count,bodies=0,{}
        for _,p in anchor:GetChildren() do
            if p:IsA("BasePart") then
                assert(not p.CanCollide and not p.CanTouch and not p.CanQuery)
                if p.Name=="World" then
                    count+=1
                    bodies[p:GetAttribute("Body")]=p
                end
            end
        end
        assert(count==4 and bodies.Luna and bodies.Giant and bodies.Saturn and bodies.Ember)
        assert(bodies.Luna.Shape==Enum.PartType.Ball and anchor:FindFirstChild("Crater"))
        assert(bodies.Giant.Mesh.MeshId~=bodies.Saturn.Mesh.MeshId)
        assert(not anchor:FindFirstChild("Clouds") and anchor:FindFirstChild("Moon"))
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
        assert(sample(0)>28)
        local function plumeVisible(host,eye)
            local segments,ink=0,0
            for _,v in host:GetDescendants() do
                assert(not v:IsA("Beam") and not v:IsA("ParticleEmitter"),"strands or timed smoke")
                if v:IsA("Decal") and v.Parent.Name=="Nebula" and v.Transparency<1 then
                    local cf=v.Parent.CFrame
                    assert(cf.RightVector:Cross(cf.UpVector):Dot(cf.ZVector)>.99,"inside out")
                    assert(cf.LookVector:Dot((eye-cf.Position).Unit)>.99,"plume faces away")
                    segments+=1
                    ink+=1-v.Transparency
                end
            end
            assert(segments>16 and ink>14,"thin plume")
            return ink
        end
        plumeVisible(anchor,workspace.CurrentCamera.CFrame.Position)
        local view={anchor=Instance.new("Part",model),start=s.start,pixelsPerStud=10,previewSpeed=31}
        trail.start(view,nil)
        local function inspect(pos)
            view.previewEye=CFrame.lookAt(pos,origin.Position)
            view.drawGravity(event,origin,function(_,time) return origin*CFrame.new(0,0,(event-time)*31) end)
            return plumeVisible(view.anchor,pos)
        end
        assert(inspect(origin*Vector3.new(42,8,18))==inspect(origin*Vector3.new(0,7,38)))
        assert(sample(1.4)<.01)
        sample(1.57)
        assert(anchor.Ignition.Transparency<.01)
        local _,first=sample(1.95)
        local _,last=sample(2.93)
        assert(first>6 and first<13 and last>31)
        assert(sample(6.5)>30)
        assert(not set(0))
        assert(not set(2))
        local function combo(value)
            model:SetAttribute("NovaCombo",value)
            game:GetService("RunService").Heartbeat:Wait()
            return skin.awakening(model)
        end
        event=assert(combo(2))
        assert(model:GetAttribute("NovaStreak")==2 and sample(1.4)<.01)
        assert(set(3)==event and combo(3)==event,"a rapid score cut the recall short")
        local _,wave=sample(2.32)
        assert(wave>15)
        assert(set(8)==event,"eighth during an existing recall must keep one wave")
        assert(not set(0))
        assert(not set(7))
        event=assert(set(8))
        assert(combo(4)==event,"simultaneous combo and eighth fold")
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
