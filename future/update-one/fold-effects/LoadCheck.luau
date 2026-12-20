-- Launch with check.py in the isolated ThreeMaps Play client. No remotes or inventory changes.
assert(game.PlaceId==0 and RunService:IsStudio() and RunService:IsClient())
local world=workspace.Planes
local me=tostring(game.Players.LocalPlayer.UserId)
-- A respawning bot briefly removes its model. Wait for a whole starting roster.
local deadline=os.clock()+6
while #world:GetChildren()~=12 and os.clock()<deadline do task.wait(.1) end
local pilot=world:FindFirstChild(me)
assert(pilot and pilot:GetAttribute("State")=="DESK" and #world:GetChildren()==12,
    string.format("Use a full match at the desk (saw %d planes, %s)",#world:GetChildren(),pilot and pilot:GetAttribute("State") or "absent"))
local stats=game:GetService("Stats")
local report={planes=#world:GetChildren(),room=workspace:GetAttribute("ActiveRoom"),waves={}}
local function sample()
    local function read(tag) return math.round(stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag[tag])*100)/100 end
    return {total=math.round(stats:GetTotalMemoryUsageMb()*100)/100,parts=read("BaseParts"),objects=read("Instances"),lua=read("LuaHeap"),n=stats.InstanceCount}
end
local scene=Instance.new("Folder")
scene.Name="FoldBench"
scene.Parent=workspace
local models=Instance.new("Folder",scene)
folder=Instance.new("Folder",scene)
solid.FilterDescendantsInstances={workspace.Arena}
local id=if benchRoyal then "royal_stamp" elseif benchShredder then "cut_to_pieces" elseif benchOof then "oof" elseif benchSnare then "soul_snare" elseif benchCrystal then "crystallized" elseif benchUfo then "moofo" elseif benchPixel then "pixel_panic" elseif benchCrane then "blossom_break" elseif benchDragon then "dragonfire" elseif benchMint then "toybox_mint_condition" elseif benchJack then "toybox_jack_in_the_box" else "toybox_stuffing_burst"
report.effect=id
local function run()
    local roster={}
    -- The test VM has its own trail cache. Share the same mesh IDs as flight.
    if benchSnare or benchCrystal or benchUfo or benchDragon or benchCrane then
        local mesh=require(script.Parent.PlaneTrails).meshShapes
        local names=if benchSnare then {"beam_ring","spirit_wisp","forked_flame","spirit_soul"} elseif benchCrystal then {"crystal_chip"} elseif benchUfo then {"beam_ring"} elseif benchCrane then {"petal"} else {"coin"}
        for _,name in names do
            if mesh[name] then continue end
            local id=require(Root.Generated.Trails).meshes[name]
            local part=game:GetService("AssetService"):CreateMeshPartAsync(Content.fromUri("rbxassetid://"..id))
            part.Anchored,part.CanCollide,part.CanQuery,part.CanTouch=true,false,false,false
            if benchCrystal then part.TextureID="rbxassetid://"..require(Root.Generated.Trails).meshTextures[name] end
            local s=part.Size
            mesh[name]={part=part,unit=s/math.max(s.X,s.Y,s.Z)}
            scene.Destroying:Connect(function()
                if mesh[name] and mesh[name].part==part then mesh[name]=nil end
                part:Destroy()
            end)
        end
    end
    local cam=workspace.CurrentCamera.CFrame
    for i=1,12 do
        -- Same starter appearances in both runs. No changes to live pilots or match credit.
        local m=Instance.new("Model")
        m.Name=if i==12 then me else "test"..i
        local base=Instance.new("Part")
        base.Name="Root"
        base.Transparency=1
        base.Anchored,base.CanCollide,base.CanQuery,base.CanTouch=true,false,false,false
        base.Parent=m
        base.CFrame=pilot.Root.CFrame
        m.PrimaryPart=base
        local copy=Instance.new("Folder")
        copy.Name="Appearance"
        copy.Parent=m
        if benchMint then
            -- Build a clean kit even when the live dev account is wearing a custom shape.
            m:SetAttribute("LoadoutData",pilot:GetAttribute("LoadoutData"))
            for _,part in pilot.Appearance:GetChildren() do
                if part:IsA("BasePart") and not part:GetAttribute("SkinPiece") and not part.Name:match("^Skin") then
                    local p=part:Clone()
                    for _,d in p:GetChildren() do
                        if d:IsA("JointInstance") or d:IsA("WeldConstraint") then d:Destroy() end
                    end
                    p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery=true,false,false,false
                    p.LocalTransparencyModifier=0
                    p:SetAttribute("SkinHidden",nil)
                    p.Parent=copy
                end
            end
        else
            for _,part in pieces(pilot) do part.Parent=copy end
        end
        m:PivotTo(CFrame.new((cam*CFrame.new((i%4-2)*7,0,47+math.floor(i/4)*5)).Position))
        if benchPlush then
            m.Parent=models
            m:SetAttribute("Skin","toybox_cursed_plush")
            assert(require(script.Parent.SkinShapes).wear(m,"toybox_cursed_plush"))
        end
        report.source=#copy:GetChildren()
        m:SetAttribute("FoldEquipped",id)
        m:SetAttribute("FoldFinish",id)
        m.Parent=models
        roster[i]=m
    end
    local function peak()
        local out=sample()
        local count=0
        for _,p in folder:GetDescendants() do if p:IsA("BasePart") then count+=1 end end
        out.visible=count
        return out
    end
    -- Simulated IDs only. Test how much of a 50-item catalog is instantiated.
    -- The placeholders do not carry art, and do not represent 12 different memory budgets.
    local probe=benchCatalog()
    for i,m in roster do m:SetAttribute("FoldEquipped","fixture"..i) end
    Folds.scan(models,true,os.clock())
    assert(probe.loaded==12)
    Folds.scan(models,true,os.clock())
    assert(probe.loaded==12)
    for _,m in roster do m:SetAttribute("FoldEquipped","fixture1") end
    Folds.scan(models,true,os.clock()+4)
    assert(probe.loaded==1)
    Folds.scan(models,false,os.clock()+5)
    assert(probe.loaded==0)
    report.variants=probe.starts
    for _,m in roster do m:SetAttribute("FoldEquipped",id) end
    Folds.scan(models,true,os.clock())
    task.wait(1.5)
    if benchRoyal then
        -- Start one stud inside a wall with another wall at the side.
        local m=roster[12]
        local eye=workspace.CurrentCamera.CFrame.Position
        local basis=CFrame.lookAt(m.Root.Position,eye)
        local function wall(offset,size)
            local p=Instance.new("Part")
            p.Transparency,p.Anchored,p.Size,p.CFrame=1,true,size,basis*offset
            p.Parent=scene
            return p
        end
        local back=wall(CFrame.new(0,0,1),Vector3.new(90,90,4))
        local side=wall(CFrame.new(3,0,0),Vector3.new(2,90,90))
        solid.FilterDescendantsInstances={back,side}
        local query=OverlapParams.new()
        query.FilterType=Enum.RaycastFilterType.Include
        query.FilterDescendantsInstances={back,side}
        play(m,"weapon")
        Folds.flush()
        local v=Folds.peek(m)
        report.shift=math.round((v.stage.Position-m.Root.Position).Magnitude*100)/100
        assert(report.shift>1 and v.stage.UpVector:Dot((eye-v.stage.Position).Unit)>.24,"board faces away")
        for _,t in {.32,.87,1.13,1.36,2.04} do
            Folds.step(v.start+t)
            for _,p in v.bits do
                if p.Name~="StampShard" and p.Transparency<.95 then
                    assert(#workspace:GetPartBoundsInBox(p.CFrame,p.Size,query)==0,"stamp inside wall: "..p.Name)
                end
            end
        end
        Folds.step(v.start+2.7)
        assert(m:GetAttribute("FoldVisualDone"))
        back:Destroy()
        side:Destroy()
        solid.FilterDescendantsInstances={workspace.Arena}
        started[m]=nil
    end
    if benchSnare then
        local m=roster[12]
        local desk=Instance.new("Part",scene)
        desk.Anchored=true
        desk.Transparency=1
        desk.Size=Vector3.new(100,1,100)
        desk.Position=m.Root.Position-Vector3.yAxis*1.5
        solid.FilterDescendantsInstances={desk}
        play(m,"weapon")
        Folds.flush()
        local v=Folds.peek(m)
        Folds.step(v.start+.52)
        assert(v.ship and v.chains[1].links[5].Transparency==1)
        Folds.step(v.start+.72)
        for _,leg in v.chains do
            local tip=leg.links[#leg.links]
            assert(tip.Transparency<.1 and tip.Position.Y>v.ship:GetPivot().Y,"Missed chain snap")
        end
        Folds.step(v.start+.99)
        local held=v.ship:GetPivot().Position
        Folds.step(v.start+1.32)
        local mouth=v.stage.Position.Y-7.05*v.s
        report.smoothWall=v.wall~=nil
        report.deskGap=v.pit.Position.Y-v.pit.Size.X/2-desk.Position.Y-.5
        assert(report.deskGap>0 and report.deskGap<3,"Rift below desk or hovering too high")
        assert(mouth-v.pit.Position.Y>4 and (v.wall or v.rims[1]).Size.X>v.pit.Size.Y*2,"Flat portal")
        local inside,outside=false,false
        for _,soul in v.souls do
            if soul.Transparency<.97 then
                if soul.Position.Y<mouth then inside=true else outside=true end
            end
        end
        assert(inside and outside,"Souls must escape through the lip")
        for _,leg in v.chains do
            local low,high=leg.links[1],leg.links[#leg.links]
            assert(low.Position.Y<mouth-3 and high.Position.Y>v.ship:GetPivot().Y,"Unattached chain")
            assert(math.abs(low.CFrame.UpVector:Dot(leg.links[2].CFrame.UpVector))<.3,"Parallel links")
        end
        Folds.step(v.start+1.75)
        assert((v.ship:GetPivot().Position-held).Magnitude<.06*v.s,"Drifting during the hold")
        Folds.step(v.start+1.85)
        assert(held.Y-v.ship:GetPivot().Y>2*v.s,"Slow pull")
        Folds.step(v.start+1.95)
        assert(v.ship and v.ship:GetPivot().Y<mouth,"Did not enter portal")
        Folds.step(v.start+2.09)
        assert(not v.ship and v.pit.Transparency<.2)
        Folds.step(v.start+2.5)
        assert(v.pit.Transparency==1 and v.ripple.Transparency<1)
        Folds.step(v.start+2.8)
        assert(m:GetAttribute("FoldVisualDone"))
        desk:Destroy()
        solid.FilterDescendantsInstances={workspace.Arena}
        started[m]=nil
    end
    if benchUfo then
        -- Isolate a ceiling two studs above the plane, then evaluate the
        -- actual cow across its hover, bank and getaway.
        local ceiling=Instance.new("Part")
        ceiling.Anchored=true
        ceiling.Transparency=1
        ceiling.Size=Vector3.new(100,1,100)
        ceiling.Position=roster[12].Root.Position+Vector3.yAxis*2.5
        ceiling.Parent=scene
        solid.FilterDescendantsInstances={ceiling}
        local m=roster[12]
        play(m,"weapon")
        Folds.flush()
        local rig=Folds.peek(m)
        local high=-1e6
        for i=0,126 do
            Folds.step(rig.start+i*.02)
            for _,entry in rig.cow do
                local p=entry[1]
                if p.Transparency>.99 then continue end
                local cf=p.CFrame
                local d=p.Size
                high=math.max(high,p.Position.Y+(math.abs(cf.XVector.Y)*d.X+math.abs(cf.YVector.Y)*d.Y+math.abs(cf.ZVector.Y)*d.Z)*.5)
            end
        end
        report.ceilingGap=ceiling.Position.Y-.5-high
        assert(report.ceilingGap>=0 and report.ceilingGap<8,"Cow ceiling check failed")
        Folds.step(rig.start+3)
        ceiling:Destroy()
        solid.FilterDescendantsInstances={workspace.Arena}
    end
    report.warm=sample()
    local function finishes()
        local count=0
        for _,item in game:GetService("MaterialService"):GetChildren() do
            if item.Name:match("^JackPaint") then count+=1 end
        end
        return count
    end
    local shared=finishes()
    assert(report.source>0)
    local low=benchLow or Root:GetAttribute("Quality")=="Low"
    report.reduced=low
    for wave=1,3 do
        local res={before=sample()}
        roster[11]:SetAttribute("FoldOwner",me)
        local t=os.clock()
        for _,m in roster do
            m:SetAttribute("FoldVisualDone",nil)
            m:SetAttribute("FoldVisualStart",nil)
            play(m,"weapon")
        end
        Folds.flush()
        local elapsed=os.clock()-t
        if benchJack or benchMint then
            for _,item in folder:GetDescendants() do
                assert(not item.Name:find("Mount") and not item.Name:find("Skin%-Paw"),"Weapon in costume")
                if item:IsA("BasePart") then
                    assert(item.Anchored and not (item.CanTouch or item.CanQuery or item.CanCollide))
                end
            end
        end
        res.startMs=math.round(elapsed*1000)
        res.peak=peak()
        res.budget=Folds.inspect()
        assert(res.budget.full==(low and 0 or 1) and res.budget.active==(low and 2 or 3) and res.budget.loaded==1)
        res.own=roster[12]:GetAttribute("FoldVisualStart")~=nil
        assert(res.own and roster[11]:GetAttribute("FoldVisualStart")~=nil,"Both local roles must win priority")
        local frames,ms=0,0
        repeat
            RunService.Heartbeat:Wait()
            local now=os.clock()
            step(1/60)
            ms+=os.clock()-now
            frames+=1
            if benchRoyal and now-t>1.21 and not res.verified then
                local count=0
                for _,group in folder:GetChildren() do
                    if group.Name~="RoyalStamp" then continue end
                    local cells=0
                    for _,p in group:GetChildren() do
                        if p:IsA("BasePart") then
                            assert(p.Anchored and not (p.CanTouch or p.CanQuery or p.CanCollide))
                            if p.Name=="StampSquare" and p.Transparency<1 then cells+=1 end
                        end
                    end
                    assert(cells==25 and group.StampQueen1.Transparency<1)
                    assert(group.StampQueen1:FindFirstChild("Lacquer"))
                    count+=1
                end
                assert(count==res.budget.active)
                res.verified=true
            end
            if benchShredder and now-t>.84 and not res.verified then
                local count,gears=0,0
                for _,group in folder:GetChildren() do
                    if group.Name~="CutToPieces" then continue end
                    local drums,stock=0,0
                    for _,p in group:GetChildren() do
                        if not p:IsA("BasePart") then continue end
                        assert(p.Anchored and not (p.CanQuery or p.CanCollide or p.CanTouch))
                        if p.Name:match("^Shear") and p.Name~="ShearPlate" then
                            drums+=1
                            if p:IsA("MeshPart") then gears+=1 end
                        elseif p.Name=="TornStock" and p.Transparency<1 then stock+=1 end
                    end
                    assert(drums==2 and stock>1, "Missing cutters or shredded paper")
                    count+=1
                end
                assert(count==res.budget.active and gears==(low and 0 or 2))
                res.verified=count
            end
            if benchOof and now-t>.77 and not res.verified then
                local count=0
                for _,g in folder:GetChildren() do
                    if g.Name~="Oof" then continue end
                    local total,panels,rider,arms,head=0,0,0,0,0
                    local lo,hi=Vector3.one*1e6,-Vector3.one*1e6
                    for _,part in g:GetChildren() do
                        assert(part:IsA("BasePart") and part.Anchored and not (part.CanCollide or part.CanTouch or part.CanQuery))
                        assert(not part.Name:match("gun") and not part.Name:match("Mount"))
                        if part.Name:match("^LoosePanel") then
                            panels+=1
                            assert(part:FindFirstChildOfClass("SurfaceAppearance") or part.TextureID~="","Lost skin")
                        end
                        if part.Name:match("^Skin%-rider%-") then rider+=1 end
                        if part.Name:match("^Skin%-rider%-arm") then arms+=1 end
                        if part.Name=="Skin-rider-head" then head+=1 end
                        lo=lo:Min(part.Position)
                        hi=hi:Max(part.Position)
                        total+=1
                    end
                    if pilot:GetAttribute("Skin")=="noob_blade" and not benchPlush then
                        assert(head==1 and arms==2 and rider==6 and panels==6,"Missing painted sword or duplicate Noob")
                    end
                    assert(total>=4 and (hi-lo).Magnitude>6,"Plane did not separate")
                    count+=1
                end
                assert(count==res.budget.active)
                res.verified=count
            end
            if benchSnare and now-t>1.20 and not res.verified then
                local total=0
                for _,g in folder:GetChildren() do
                    if g.Name~="SoulSnare" then continue end
                    local links=0
                    assert(g:FindFirstChild("Captive") and (g:FindFirstChild("Whirlpool") or g:FindFirstChild("Vortex")))
                    assert(g:FindFirstChild("EscapingSoul"),"No Spirit Wake souls")
                    for _,p in g:GetDescendants() do
                        if not p:IsA("BasePart") then continue end
                        assert(p.Anchored and not (p.CanQuery or p.CanCollide or p.CanTouch))
                        if p.Name=="Shackle" and p.Transparency<.99 then links+=1 end
                    end
                    assert(links>=40,"Chains missing")
                    total+=1
                end
                assert(total==res.budget.active)
                res.verified=total
            end
            if benchUfo and now-t>1.16 and not res.verified then
                local n=0
                local stock=Root.Assets.TrailCow:GetChildren()
                local eyes=0
                for _,d in stock do
                    assert(d.Name~="Front eye","Duplicate pupils in shared cow")
                    if d.Name=="Eye" then eyes+=1 end
                end
                assert(eyes==2,"Check the two corner eyes")
                for _,group in folder:GetChildren() do
                    if group.Name~="MooFO" then continue end
                    local size,center
                    local count=0
                    for i,src in stock do
                        local p=assert(group:FindFirstChild("TrailCow"..i))
                        assert(p.ClassName==src.ClassName and p.Color==src.Color and p.Material==src.Material)
                        assert(p.Anchored and not (p.CanTouch or p.CanQuery or p.CanCollide))
                        local k=p.Size.X/src.Size.X
                        local offset=CFrame.new(src.Position*k)*src.CFrame.Rotation
                        size=size or k
                        center=center or p.CFrame*offset:Inverse()
                        assert(math.abs(k-size)<.01 and (p.Position-(center*offset).Position).Magnitude<.007)
                        count+=1
                    end
                    assert(count==#stock and count>0 and group.Passenger:GetScale()<.9)
                    local beam=assert(group.Emitter:FindFirstChildOfClass("Beam"))
                    local dir=beam.Attachment1.WorldPosition-beam.Attachment0.WorldPosition
                    assert(beam.Enabled and dir.Y<0 and dir.Magnitude<19)
                    assert((beam.Attachment0.WorldPosition-center.Position).Magnitude<size*.25)
                    n+=1
                end
                assert(n==res.budget.active)
                res.verified=n
            end
            if benchUfo and now-t>2 and now-t<2.1 then
                for _,group in folder:GetChildren() do
                    if group.Name=="MooFO" then
                        assert(not group:FindFirstChild("Passenger"))
                        assert(not group.Emitter:FindFirstChildOfClass("Beam").Enabled)
                    end
                end
            end
            if benchCrystal and now-t>1.28 and not res.frozen then
                local count=0
                for _,g in folder:GetChildren() do
                    if g.Name~="Crystallized" then continue end
                    local gems,lines=0,0
                    for _,part in g:GetChildren() do
                        if part:IsA("BasePart") then
                            assert(part.Anchored and not (part.CanCollide or part.CanQuery or part.CanTouch))
                            if part.Name=="GemShard" and part.Transparency<.2 then
                                assert(part.TextureID~="")
                                gems+=1
                            elseif part.Name=="GemFault" and part.Transparency<.2 then lines+=1 end
                        end
                    end
                    assert(gems>=10 and lines>=8,"Missing pre-break plate or fracture")
                    count+=1
                end
                res.frozen=count
                assert(res.frozen==res.budget.active)
            end
            if benchCrystal and now-t>1.91 and not res.verified then
                local n=0
                for _,g in folder:GetChildren() do
                    if g.Name~="Crystallized" then continue end
                    local lo,hi=Vector3.one*1e6,-Vector3.one*1e6
                    for _,p in g:GetChildren() do
                        if not p:IsA("BasePart") or p.Transparency>.8 then continue end
                        assert(p.Name=="GemShard","Hull or crack still present after break")
                        lo,hi=lo:Min(p.Position),hi:Max(p.Position)
                    end
                    local dim=hi-lo
                    assert(math.min(dim.X,dim.Y,dim.Z)>3,"Flat projectile spread")
                    n+=1
                end
                assert(n==res.budget.active)
                res.verified=n
            end
            if benchPixel and now-t>1.15 and not res.verified then
                local n=0
                for _,group in folder:GetChildren() do
                    if group.Name~="PixelPanic" then continue end
                    local blocks,inks=0,{}
                    local mn,mx=Vector3.one*1e6,-Vector3.one*1e6
                    for _,p in group:GetChildren() do
                        if not p:IsA("BasePart") then continue end
                        assert(p.Anchored and not (p.CanTouch or p.CanQuery or p.CanCollide))
                        if p.Name=="PixelCell" and p.Transparency<.8 then
                            assert(p.Shape==Enum.PartType.Block and p.Size.X==p.Size.Y and p.Size.Y==p.Size.Z)
                            blocks+=1
                            inks[p.Color]=true
                            mn,mx=mn:Min(p.Position),mx:Max(p.Position)
                        end
                    end
                    local colors=0
                    for _ in inks do colors+=1 end
                    local cells=group:GetAttribute("Pixels")
                    local dims=mx-mn
                    assert(colors>=4 and cells>12 and cells<=112 and blocks>cells and blocks<=168,"Missing pixel split or palette")
                    assert(math.min(dims.X,dims.Y,dims.Z)>6,"Pixel burst must spread in depth")
                    n+=1
                end
                assert(n==res.budget.active)
                res.verified=n
            end
            if benchCrane and now-t>1.1 and not res.verified then
                local n=0
                for _,group in folder:GetChildren() do
                    if group.Name~="BlossomBreak" then continue end
                    local flowers,leaves=0,0
                    for _,part in group:GetChildren() do
                        if part:IsA("BasePart") then
                            assert(part.Anchored and not (part.CanTouch or part.CanQuery or part.CanCollide))
                            if part.Name=="CraneBloom" and part.Transparency<.3 then flowers+=1 end
                            if part.Name=="SakuraLeaf" and part.Transparency<.3 then leaves+=1 end
                        end
                    end
                    assert(group:FindFirstChild("CraneBud") and flowers>=10 and leaves>=12)
                    n+=1
                end
                assert(n==res.budget.active)
                res.verified=n
            end
            if benchDragon and now-t>.8 and not res.verified then
                local sceneCount=0
                for _,group in folder:GetChildren() do
                    if group.Name=="Dragonfire" then
                        local coins=0
                        for _,part in group:GetChildren() do
                            if part:IsA("BasePart") then
                                assert(part.Anchored and not (part.CanTouch or part.CanQuery or part.CanCollide))
                                if part.Name=="DragonGold" and part.Transparency<.5 then coins+=1 end
                            end
                        end
                        assert(coins>=11 and group:FindFirstChild("DragonFlash"),"Expected the shared trail mesh and fire")
                        sceneCount+=1
                    end
                end
                assert(sceneCount==res.budget.active)
                res.verified=sceneCount
            end
            if benchMint and now-t>1.84 and not res.verified then
                local num=0
                for _,group in folder:GetChildren() do
                    if group.Name=="MintCondition" then
                        assert(group.Blister and group.Stock and group.Folded and group.Pilot)
                        assert(group.Folded.Transparency==0 and group.Blister.Transparency<.05)
                        assert(group:GetAttribute("Span")<=11.041 and group:GetAttribute("Depth")<=6.52)
                        num+=1
                    end
                end
                assert(num==res.budget.active,"A Mint presentation was incomplete")
                res.verified=num
            end
            if frames%5==0 then
                for k,num in peak() do res.peak[k]=math.max(res.peak[k],num) end
            end
        until os.clock()-t>3.04
        if benchOof then assert(res.verified and not workspace.CurrentCamera:FindFirstChild("OofFlash")) end
        if benchSnare then assert(res.verified and not workspace.CurrentCamera:FindFirstChild("Haunting")) end
        if benchRoyal or benchShredder or benchMint or benchDragon or benchCrane or benchPixel or benchUfo or benchCrystal then assert(res.verified) end
        if benchCrystal then assert(res.frozen and not workspace.CurrentCamera:FindFirstChild("CrystalFlash")) end
        if benchUfo then assert(not workspace.CurrentCamera:FindFirstChild("TractorLight")) end
        if benchPixel then assert(not workspace.CurrentCamera:FindFirstChild("PixelLight")) end
        if benchCrane then assert(not workspace.CurrentCamera:FindFirstChild("BlossomLight")) end
        if benchDragon then assert(not workspace.CurrentCamera:FindFirstChild("DragonHeat")) end
        res.frames=frames
        res.tickUs=math.round(ms*1e6/frames)
        res.after=peak()
        res.done=roster[12]:GetAttribute("FoldVisualDone")
        res.pool=Folds.inspect().pooled
        assert(res.peak.visible<=400 and res.after.visible==0 and res.done and res.pool<=244)
        table.insert(report.waves,res)
        task.wait(.45)
    end
    -- Remove the final wearer while the last burst is still playing.
    local last=roster[12]
    last:SetAttribute("FoldVisualDone",nil)
    play(last,"weapon")
    Folds.flush()
    Folds.scan(models,false,os.clock())
    assert(Folds.inspect().active==1 and Folds.inspect().loaded==1)
    Folds.step(os.clock()+4)
    assert(last:GetAttribute("FoldVisualDone"))
    report.retained=Folds.inspect()
    Folds.scan(models,false,os.clock())
    report.empty=Folds.inspect()
    assert(report.empty.pooled==0 and report.empty.loaded==0)
    if benchJack and game:GetService("MaterialService"):FindFirstChild("FFP Wood") then
        assert(finishes()<shared,"Jack finish retained after release")
    end
    report.finish=sample()
    report.endCount=#world:GetChildren()
    assert(report.endCount==12,"Lobby changed during the test")
end
local ok,err=pcall(run)
scene:Destroy()
Deaths.Stuffing.clearBench()
assert(ok,err)
return report
