local Run=game:GetService("RunService")
local Parts=game.ReplicatedStorage.FlyFightPaper.Assets.AircraftPieces
local Kit={}
local V,A,C=Vector3.new,CFrame.Angles,CFrame.new
local palette={{"f3f2e7","f6f5ed","1947a2"},{"e93c32","db302a","ffd336"},{"286df5","2666cb","e9f5ff"},{"903cd8","452570","70f7e2"}}
function Kit.plane(parent,style,size)
    local m=Instance.new("Model")
    m.Name="Showcase"
    local colors=palette[style]
    for _,name in {"body_standard","nose_0","wings_0","tail_0"} do
        local src=Parts[name]:Clone()
        for _,part in src:GetChildren() do
            if not part:IsA("BasePart") then continue end
            part:ClearAllChildren()
            part.Color=Color3.fromHex(colors[if part.Name:find("accent") then 3 elseif part.Name:sub(-1)=="L" then 1 else 2])
            part.Material=Enum.Material.SmoothPlastic
            part.CanTouch,part.CanQuery,part.CanCollide,part.Anchored=false,false,false,true
            part.Parent=m
        end
        src:Destroy()
    end
    m.WorldPivot=CFrame.identity
    m:ScaleTo(size/13.6)
    m.Parent=parent
    return m
end
function Kit.trail(m)
    local part=m:FindFirstChild("body-paper-L") or m:FindFirstChildWhichIsA("BasePart")
    local a=Instance.new("Attachment")
    a.CFrame=part.CFrame:ToObjectSpace(m:GetPivot()*C(0,.13,4.8))
    a.Parent=part
    local b=a:Clone()
    b.Position+=V(0,.53,0)
    b.Parent=part
    local t=Instance.new("Trail")
    t.Attachment0,t.Attachment1=a,b
    t.Lifetime=.56
    t.WidthScale=NumberSequence.new(1,0)
    t.Transparency=NumberSequence.new(.19,1)
    t.FaceCamera=true
    t.Parent=part
    return t
end
local root=game.ReplicatedStorage.FlyFightPaper
local Catalog=require(root.Shared.Catalog).new(require(root.Generated.Catalog),require(root.Generated.Gameplay))
local Aircraft=require(root.Shared.Aircraft)
local Looks=require(game.Players.LocalPlayer.PlayerScripts.FlyFightPaper.PlaneLooks)
local skins={"","dragon","origami_crane","crystal_jet"}
function Kit.display(parent,index,width,build,skin)
    local holder=Instance.new("Model")
    holder.Parent=parent
    holder.Name="ShowcaseDisplay"
    holder.WorldPivot=CFrame.identity
    local fallback=Kit.plane(holder,index,width)
    task.spawn(function()
        local loadout=build or Catalog:starterLoadout()
        local m=Instance.new("Model")
        m.WorldPivot=CFrame.identity
        m.Name="Showpiece"
        m.Parent=script
        local ok,done=pcall(function()
            if not Aircraft.build(m,loadout,Catalog,true) then return false end
            m:SetAttribute("OnShow",true)
            local chosen=skin or skins[index]
            if not chosen or chosen=='' then Aircraft.paint(m) else return Looks.dressPreview(m,chosen) end
            return true
        end)
        if not holder.Parent or not ok or not done then
            if not ok then warn("Exhibit",skins[index],done) end
            m:Destroy();return
        end
        -- Capture a single fitted pose. Animated skin controllers use full aircraft
        -- units and must not keep writing their offsets after a display is scaled.
        local snapshot=Instance.new("Model")
        snapshot.Name="Showpiece"
        snapshot:SetAttribute("Skin",m:GetAttribute("Skin"))
        for _,bit in m:GetDescendants() do
            if bit:IsA("BasePart") and bit.Transparency<1 and bit.LocalTransparencyModifier<1 then
                local copy=bit:Clone()
                for _,c in copy:GetDescendants() do
                    if c:IsA("JointInstance") or c:IsA("Constraint") or c:IsA("LuaSourceContainer") then c:Destroy() end
                end
                copy.Anchored=true;copy.CanQuery=false;copy.CanCollide=false;copy.CanTouch=false
                copy.Parent=snapshot
            end
        end
        m:Destroy()
        m=snapshot
        local box,size=m:GetBoundingBox()
        if size.X<.1 then m:Destroy();return end
        m.WorldPivot=CFrame.new(box.Position)
        m:ScaleTo(width/size.X)
        m:PivotTo(holder:GetPivot())
        m.Parent=holder
        fallback:Destroy()
    end)
    return holder
end
function Kit.flying(base,key,view,me)

    local function dart(style,span)
        local p=Kit.plane(view,style,span)
        Kit.trail(p)
        return p
    end
    local front=dart(2,13)
    local chase=dart(3,12)
    local loop=dart(4,12)
    local units=require(script.Parent.Locations).units[key]
    local p1=Kit.display(view,3,7.3*units)
    local p2=Kit.display(view,2,7.6*units)
    local shop=C(V(-33,0,41)*units)*A(0,math.rad(142),0)
    local hangar=C(V(-56,6.25,-3)*units)
    local menu=require(me.PlayerScripts.FlyFightPaper.MenuController)
    local pad,previous,previousSlot,previousSkin,nextBuild=nil,nil,nil,nil,0
    local function displayLoadout(now)
        if now<nextBuild then return end
        nextBuild=now+.35
        local profile,slot,build,skin,class=menu.clubBuild()
        if not profile or profile==previous and slot==previousSlot and skin==previousSkin then return end
        if class then build=Catalog:classLoadout(class,50) end
        if not build then return end
        previous,previousSlot,previousSkin=profile,slot,skin
        if pad then pad:Destroy() end
        pad=Kit.display(view,1,13.5*units,build,skin)
        pad.Name="HangarPreset"
        pad:SetAttribute("BuildKey",slot)
        pad:SetAttribute("SkinID",skin or "")
        pad:SetAttribute("BodyID",tostring(build.body))
    end
    local court=workspace["Club"..key].Duels
    local bands,rings={},{}
    for _,piece in court:GetChildren() do
        local ring=tonumber(piece.Name:match("^Ring(%d+)$"))
        if ring then rings[ring]={part=piece,rest=piece.Size} end
        if piece.Name=="Meter" then
            local point=(base:PointToObjectSpace(piece.Position)/units)
            table.insert(bands,{part=piece,x=point.X,z=point.Z,color=piece.Color})
        end
    end
    local tickAt=0
    local clock=workspace:GetServerTimeNow()
    local scope=if key=="Volcano" then -272 elseif key=="Desk" then -107 else -34
    local function pass(t,phase)
        local a=t*.73+phase
        local x=math.sin(a)
        local y=math.cos(a*2+.45*phase)
        local span=if key=="Bell" then 87 else 132
        return V(span*x,37+14*y+phase*7,scope+26*math.sin(2*a+.6))
    end
    local function intercept(t)
        if key=="Bell" then return V(17*math.sin(t*1.4),39+12*math.sin(t*.93),168*math.cos(t*.47)) end
        if key=="Desk" then return V(48,18+29*(1+math.cos(t*.51)),35+175*math.sin(t*.51)) end
        return V(44*math.sin(t),64+36*math.sin(t*.8),scope-82+72*math.cos(t*.64))
    end
    local function aim(dartModel,p,n,roll)
        dartModel:PivotTo(base*CFrame.lookAt(p,n)*A(0,0,roll))
    end
    local pellets={}
    for i=1,5 do
        local bolt=Instance.new("Part")
        bolt.Name="Flyby tracer";bolt.Anchored=true;bolt.Material=Enum.Material.Neon
        bolt.CanCollide=false;bolt.CanQuery=false;bolt.CanTouch=false;bolt.CastShadow=false
        bolt.Size=V(.29,.29,2.6);bolt.Color=Color3.fromRGB(255,199,84)
        bolt.Parent=view;pellets[i]=bolt
    end
    local ghost,anchor
    local function motion(now)
        local t=now-clock
        for i,b in pellets do
            local age=(t-i*.089)%3.1
            local u=age/.39
            b.Transparency=if u<=1 then .06 else 1
            if u<=1 then
                local shot=pass(t-age,-.45)
                local hit=pass(t-age+.39,0)+V(0,i-3,.8*i)
                local at=shot:Lerp(hit,u)
                b.CFrame=base*CFrame.lookAt(at,at+(hit-shot).Unit)
            end
        end
        aim(front,pass(t,0),pass(t+.03,0),.52*math.cos(t*1.46))
        aim(chase,pass(t,-.45),pass(t+.03,-.45),.65*math.cos(t*1.46-.9))
        aim(loop,intercept(t),intercept(t+.03),.47*math.sin(t*1.37))
        displayLoadout(now)
        if pad then pad:PivotTo(base*hangar*C(0,.16*units*math.sin(t*1.7),0)*A(.12,t*.54,.09)) end
        p1:PivotTo(base*shop*C(V(-10,6.25+.125*math.cos(t*2),4)*units)*A(.44,2.4+t*.6,-.24))
        p2:PivotTo(base*shop*C(V(10,6.25+.125*math.sin(t*2),4)*units)*A(.32,1.4-t*.63,.18))
        if now>tickAt then
            tickAt=now+.065
            local spots={}
            for _,p in game.Players:GetPlayers() do
                local spot=p:GetAttribute("CourtSpot")
                if spot and p:GetAttribute("PlaceView")==key then spots[spot]=p end
            end
            for n,r in rings do
                local pilot=spots[n]
                if pilot then
                    local counting=pilot:GetAttribute("CourtStart")
                    local pulse=.5+math.sin(t*(if counting then 11 else 5))*.5
                    r.part.Material=Enum.Material.Neon
                    r.part.Color=if counting then Color3.fromRGB(64,223,129) else Color3.fromRGB(239,153+math.floor(70*pulse),35)
                    r.part.Size=r.rest*V(1,1+.07*pulse,1+.07*pulse)
                    r.active=true
                elseif r.active then
                    r.part.Size=r.rest
                    r.part.Material=Enum.Material.SmoothPlastic
                    r.part.Color=Color3.fromRGB(255,250,241)
                    r.active=false
                end
            end
            for _,b in bands do
                local wave=math.max(0,math.cos(t*3+b.x*.35-b.z*.43))^5
                b.part.Color=b.color:Lerp(Color3.fromRGB(255,244,188),wave*.65)
            end
        end
        local role=me:GetAttribute("Controller")
        if not role or role=="Pilot" then
            if ghost then ghost:Destroy();ghost=nil end
            return
        end
        if not ghost then
            ghost=dart(me:GetAttribute("Plane"),11)
            ghost.Name=me.DisplayName.." (Auto)"
            local tag=Instance.new("BillboardGui")
            tag.Size=UDim2.fromOffset(190,34);tag.StudsOffset=V(0,4,0)
            tag.Adornee=ghost:FindFirstChildWhichIsA("BasePart")
            tag.MaxDistance=290
            local l=Instance.new("TextLabel")
            l.BackgroundTransparency=1;l.Size=UDim2.fromScale(1,1)
            l.Text=ghost.Name;l.TextColor3=Color3.new(1,1,1)
            l.Font=Enum.Font.GothamBold;l.TextScaled=true;l.TextStrokeTransparency=.2
            l.Parent=tag;tag.Parent=ghost
        end
        local skill=me:GetAttribute("RatingTier") or 1
        local age=now-(me:GetAttribute("FlightStart") or now)
        local function route(a)
            local phase=a*(.75+skill*.1)
            local z=if key=="Volcano" then -22 else -33
            return V(34*math.sin(phase),15+skill+5*math.cos(2*phase),z+10*math.sin(2*phase))
        end
        local cf=CFrame.lookAt(route(age),route(age+.02))*A(0,0,.16*skill*math.cos(age))
        local desk=C(V(-11,5,56)*units)
        if me:GetAttribute("Landing") then
            anchor=anchor or cf
            cf=anchor:Lerp(desk,math.clamp((now-(me:GetAttribute("LandingAt") or now))/1.5,0,1))
        else
            anchor=nil
            cf=desk:Lerp(cf,math.clamp(age/1.2,0,1))
        end
        ghost:PivotTo(base*cf)
    end
    return motion
end
function Kit.follow(plr,view,scale)
    local obj,cf,style
    return function(t,dt)
        local character=plr.Character
        local root=character and character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local chosen=plr:GetAttribute("Plane") or 1
        if chosen~=style then
            if obj then obj:Destroy() end
            obj=Kit.display(view,chosen,3.25*scale)
            style=chosen
        end
        local moving=math.min(1,root.AssemblyLinearVelocity.Magnitude/18)
        local target=root.CFrame*C(V(-6.9,5.28+.36*math.sin(t*2.7),1.05*moving-.41)*scale/2)*A(.21+.055*math.sin(t*2.5),-.51,.11*math.sin(t*2))
        if not cf or (target.Position-cf.Position).Magnitude>27 then cf=target end
        cf=cf:Lerp(target,1-math.exp(-dt*8))
        obj:PivotTo(cf)
    end
end
return Kit
