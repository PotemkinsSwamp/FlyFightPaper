-- FlightTest local fitting room. Nothing here writes the pilot profile,
-- changes a hitbox or asks the server to equip an unreleased skin.
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsClient() and game.PlaceId==0)
local me=game.Players.LocalPlayer
local mine=tostring(me.UserId)
local assets=game:GetService("AssetService")
local gameRoot=game.ReplicatedStorage.FlyFightPaper
local feed=require(gameRoot.Trial.Shredder)
local fit=require(gameRoot.Shared.SkinFit)
local hull=feed.data.hull
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local key="PaperShredderFlight"
local function requested()
    local shell=me:GetAttribute("ShredderTrial")==true
    local paper=me:GetAttribute("ShredderPaper")
    return shell,if paper==nil then shell else paper
end
local function start(shell,paper)
local model=Instance.new("Model")
model.Name=key
model:SetAttribute("Shell",shell)
model:SetAttribute("PaperTrail",paper)
local deform={}
local function sheet(name)
    local item=feed.loadPaper(name,model)
    table.insert(deform,item)
    item.sheet.CastShadow=false
    item.sheet.Transparency=1
    return item
end
local function solid(name,uri,size)
    local p=assets:CreateMeshPartAsync(Content.fromUri(uri),{CollisionFidelity=Enum.CollisionFidelity.Box})
    p.Size=V(unpack(size))
    p.Name=name
    p.Anchored=true
    p.CanCollide=false p.CanTouch=false p.CanQuery=false
    feed.finish(p)
    p.Material=Enum.Material.SmoothPlastic
    p.Color=Color3.new(1,1,1)
    p.Parent=model
    return p
end
local sides={}
local body
local function build()
    if shell then body=solid("Hull",feed.library.Hull,hull.size) end
    for i,side in {-1,1} do
        local mirror=side==1
        if not shell then
            -- No machine and no previous print to hold while the paper changes.
            local plume=sheet("TrailSample")
            plume.sheet.TextureID=""
            plume.sheet.Color=Color3.fromRGB(249,246,235)
            plume.sheet:SetAttribute("Print","Plain")
            sides[i]={side=side,plume=plume}
            continue
        end
        local function part(n)
            local id=if mirror then "Mirror"..n else n
            return solid(id,feed.library[id],feed.data.parts[n].size)
        end
        local a=math.rad(29.5)
        local xaxis=V(-math.sin(a),0,-side*math.cos(a))
        local basis=CFrame.fromMatrix(V(side*3.2,0,8.13),xaxis,V(0,1,0))
        local center=feed.data.parts.Wing.center
        sides[i]={wing=part("Wing"),front=part("Front"),rear=part("Rear"),
            mirror=mirror,side=side,basis=basis,home=C(-side*center[1],center[2],center[3]),
            axis=C(0,-.317,0)*R(0,0,-side*.092),dart=sheet("Paper"),scrap=sheet("Scrap"),
            plume=paper and sheet("TrailSample"),previous=paper and sheet("TrailSample")}
    end
end
local ok,err=pcall(build)
local function dispose()
    for _,item in deform do item.mesh:Destroy() end
end
if not ok then dispose() model:Destroy() error(err) end
local saved={}
local plane,appearance,frame,scale,outline,lastBuild
local function restore()
    for p,old in saved do if p.Parent then p.LocalTransparencyModifier=old end end
    table.clear(saved)
    if plane and plane.Parent then plane:SetAttribute("ShredderOutlet",nil) end
end
local target=workspace:WaitForChild("Planes")
local function cover()
    for _,p in appearance:GetChildren() do
        if p:IsA("BasePart") then
            local slot=p.Name:match("^(%a+)")
            if slot=="nose" or slot=="wings" or slot=="body" or slot=="tail" or slot=="boost" or slot=="booster" or p:GetAttribute("TeamSticker") or (p:GetAttribute("SkinPiece") and not p.Name:find("Mount")) then
                if saved[p]==nil then saved[p]=p.LocalTransparencyModifier end
                p.LocalTransparencyModifier=1
            end
        end
    end
end

-- A short, distance-sampled outlet history. Transport each cross-section
-- down the actual flight path, including bank and changes of heading.
local path={}
local poses={}
local function track(cf,dt)
    if not path[1] or dt>.23 or (path[1].Position-cf.Position).Magnitude>27*scale then
        table.clear(path)
    end
    if not path[1] or (cf.Position-path[1].Position).Magnitude>.48*scale then
        table.insert(path,1,cf)
        if #path>70 then path[71]=nil end
    end
    local inverse=cf:Inverse()
    local prev=cf
    local walked,index=0,1
    for j=0,22 do
        local wanted=scale*j*1.04
        while path[index] and walked+(prev.Position-path[index].Position).Magnitude<=wanted do
            walked+=(prev.Position-path[index].Position).Magnitude
            prev=path[index]
            index+=1
        end
        local nextCF=path[index]
        local pose=if nextCF then prev:Lerp(nextCF,(wanted-walked)/math.max(.00001,(prev.Position-nextCF.Position).Magnitude))
            else prev*C(0,0,wanted-walked)
        poses[j]=inverse*pose
    end
end
local function ribbons(side,time,mouth,old)
    local item=if old then side.previous else side.plume
    local advance=if side.changed then (time-side.changed)*17 else 24
    if old and advance>=22 then item.sheet.Transparency=1 return end
    local mesh=item.mesh
    local sign=side.side
    item.sheet.CFrame=mouth
    item.sheet.Transparency=0
    for _,v in item.points do
        local lane=math.floor(v.x+.03)
        local width=v.x-lane-.42
        local u=v.z
        local seed=lane*2.39996+sign*.82
        local wave=time*6.35+seed
        local reach=13.3+3.7*math.sin(seed)+1.1*math.cos(wave*.57)
        local d=u*reach
        local cut=1-feed.smooth((u-.74)*3.9)
        local flake=not shell or lane==1 or lane==4 or lane==7
        local drift=0
        if flake then
            -- Plain paper breaks into loose, independently tumbling fragments.
            local age=(time*(.73+.15*math.sin(seed))+.317*lane+.12*sign)%1
            local length=if shell then .83+.71*math.cos(seed*.8) else 1.85+.62*math.cos(seed)
            d=age*18+(u-.5)*length
            drift=age*(if lane==1 then -2.32 elseif lane==7 then 2.32 else sign*1.56)
            cut=feed.smooth(age*9)*(1-feed.smooth((age-.77)*4.4))*(.75+.22*math.sin(u*16+seed))
        end
        if not shell then
            local edge=if lane%2==0 then u else 1-u
            cut*=1.6*(.09+.91*math.min(edge*1.45,1))*(1-.35*feed.smooth((edge-.82)/.18))
        else
            -- A material change travels down the stream rather than
            -- recoloring strips that have already cleared the tail.
            local fresh=feed.smooth((advance-d+.72)/1.44)
            cut*=if old then 1-fresh else fresh
        end
        local amp=math.min(1,math.max(0,d)*.29)
        local curl=(.64+.15*math.cos(seed))*d-wave*.89
        local offset=(lane-4)*.246+sign*.042
        local x=offset*(1+amp*.52)+amp*(.72*math.cos(curl*.82)+.44*math.sin(seed+.31*d))+drift
        local y=sign*.154+.08*math.sin(seed)+amp*(.69*math.sin(curl)+.47*math.cos(seed+.39*d))-.042*d
        if not shell then y+=.19*(1-math.abs(2*u-1))*math.cos(seed+wave) end
        local turn=.22*math.sin(seed)+amp*(1.26*math.sin(curl*.78)+.68*math.cos(seed))
        if flake then turn+=time*6+seed y+=drift*.43 end
        local w=width*(.396+amp*.18)*cut
        local z=math.max(-.22,d-.21)
        local k=math.max(0,math.floor(z/1.04))
        local p=V((x+w*math.cos(turn))*scale,(y+w*math.sin(turn))*scale,math.min(0,z)*scale)
        local bend=poses[k]:Lerp(poses[k+1],math.max(0,z/1.04-k))
        mesh:SetPosition(v.id,bend*p)
    end
end
local originalSize={}
for _,p in model:GetChildren() do originalSize[p]=p.Size end
local function resize()
    scale=math.clamp(math.min((outline.zT-outline.zN)/hull.length,outline.xo/8.19),.68,1.25)
    for p,size in originalSize do p.Size=size*scale end
    for _,s in sides do
        if s.plume then s.plume.sheet.Size=originalSize[s.plume.sheet] end
        if s.previous then s.previous.sheet.Size=originalSize[s.previous.sheet] end
    end
    model:SetAttribute("Scale",scale)
end
local function localAt(cf)
    return C(cf.Position*scale)*cf.Rotation
end
local used=0
local function setFeed(s,time)
    local i=math.floor(time/feed.period)
    local tick=time%feed.period
    if s.cycle~=i then
        s.cycle=i
        local choice,demo=feed.pick(target:GetChildren(),mine,i*2+(if s.mirror then 1 else 0))
        if demo then choice=feed.printFor(nil,if s.mirror then "team:2" else "team:1") end
        s.current=choice
        feed.ink(s.dart,choice)
        feed.ink(s.scrap,choice)
        if paper and not s.exit then s.exit=choice feed.ink(s.plume,choice) end
    end
    if paper and tick>=feed.exitDelay and s.exit.id~=s.current.id then
        s.previous,s.plume=s.plume,s.previous
        s.changed=time
        s.exit=s.current
        feed.ink(s.plume,s.exit)
    end
    feed.route(s.dart,tick,if i%2==0 then 1 else .5,s.mirror)
    feed.route(s.scrap,tick,-1.5,s.mirror)
end
local function place(s,time)
    local ref=frame*localAt(s.basis)
    local angle=time*feed.rate/.47
    s.wing.CFrame=ref*localAt(s.home)
    s.front.CFrame=ref*localAt(s.axis*C(0,0,.42))*R(-angle,0,0)
    s.rear.CFrame=ref*localAt(s.axis*C(0,0,-.42))*R(angle+math.pi/8,0,0)
    s.dart.sheet.CFrame=ref*localAt(s.dart.pose)
    s.scrap.sheet.CFrame=ref*localAt(s.scrap.pose)
end
local elapsed,work,frames=0,0,0
local emitting=false
local function stopTrail()
    if not emitting then return end
    emitting=false
    table.clear(path)
    for _,s in sides do
        s.plume.sheet.Transparency=1
        if s.previous then s.previous.sheet.Transparency=1 end
        s.changed=nil
    end
end
local visible=true
local function show(value)
    if visible==value then return end
    visible=value
    for p in originalSize do p.LocalTransparencyModifier=if value then 0 else 1 end
end
local function render(dt)
    local begin=os.clock()
    local now=target:FindFirstChild(mine)
    local root=now and now:FindFirstChild("Root")
    local look=now and now:FindFirstChild("Appearance")
    local state=now and now:GetAttribute("State")
    if not root or not look or (state~="DESK" and state~="FLYING" and state~="TAKEOFF") then
        if plane then restore() plane=nil end
        show(false)
        stopTrail()
        return
    end
    if now~=plane or look~=appearance or lastBuild~=look:GetAttribute("Build") or not outline then
        restore()
        plane,appearance=now,look
        lastBuild=look:GetAttribute("Build")
        outline=fit.outline(look,root.CFrame)
        if not outline then show(false) return end
        resize()
        stopTrail()
        if paper then plane:SetAttribute("ShredderOutlet",true) end
        for _,s in sides do s.cycle=nil end
    end
    show(true)
    if shell and (used==0 or elapsed%0.2<dt) then cover() end
    local flying=state=="FLYING" and not plane:GetAttribute("InHand")
    elapsed+=math.min(dt,.10)
    local mount=root.CFrame
    local stage=workspace:FindFirstChild("LaunchThrow")
    local copy=stage and stage:FindFirstChild("LaunchThrowPlane")
    if shell and copy and copy.PrimaryPart and plane:GetAttribute("InHand") then
        -- The throw uses a cinematic stand-in. Follow its real hand path.
        mount=copy.PrimaryPart.CFrame
        for _,p in copy:GetChildren() do
            if p:IsA("BasePart") and not p.Name:match("^Mount") then
                p.LocalTransparencyModifier=1
            end
        end
    end
    local mouth
    if shell then
        frame=mount*C(0,outline.wy,(outline.zN+outline.zT-hull.length*scale)/2)
        body.CFrame=frame*C(V(unpack(hull.center))*scale)
        mouth=frame*C(V(unpack(hull.outlet))*scale)
    else
        mouth=mount*C(0,outline.wy,outline.zT)
    end
    if not flying then
        stopTrail()
        if not shell then return end
    end
    used+=dt
    local interval=if flying then 1/30 else 1/20
    local tick=used>=interval or (flying and paper and not emitting)
    if tick then used=used%interval end
    if tick and flying and paper then
        track(mouth,dt)
        emitting=true
    end
    for i,s in sides do
        local time=elapsed+(i-1)*feed.period*.5
        if shell then
            if tick or not s.cycle then setFeed(s,time) end
            place(s,time)
        end
        if not emitting then continue end
        if tick then
            ribbons(s,time,mouth,false)
            if s.previous then ribbons(s,time,mouth,true) end
        else
            s.plume.sheet.CFrame=mouth
            if s.previous then s.previous.sheet.CFrame=mouth end
        end
    end
    work+=os.clock()-begin
    frames+=1
    if frames==45 then
        model:SetAttribute("UpdateMs",math.round(work*100000/frames)/100)
        frames,work=0,0
    end
end
local stopped=false
local function release()
    if stopped then return end
    stopped=true
    run:UnbindFromRenderStep(key)
    restore()
    dispose()
end
local wantHull,wantTrail=requested()
if wantHull~=shell or wantTrail~=paper then dispose() model:Destroy() return end
model.Destroying:Connect(release)
show(false)
model.Parent=workspace
run:BindToRenderStep(key,Enum.RenderPriority.Last.Value-3,render)
return function() release() model:Destroy() end
end
local busy,stop=false,nil
local function update()
    if busy then return end
    busy=true
    while true do
        local shell,paper=requested()
        if stop then stop() stop=nil end
        if not shell and not paper then break end
        local worked,close=pcall(start,shell,paper)
        if not worked then warn("Shredder trial: "..tostring(close)) break end
        stop=close
        local wanted,trail=requested()
        if wanted==shell and trail==paper then break end
    end
    busy=false
end
me:GetAttributeChangedSignal("ShredderTrial"):Connect(update)
me:GetAttributeChangedSignal("ShredderPaper"):Connect(update)
task.defer(update)
return true
