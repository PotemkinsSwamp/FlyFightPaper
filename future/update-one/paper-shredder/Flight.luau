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

local track,ribbons,clearPath=feed.motion(shell)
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
    clearPath()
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
        track(mouth,dt,scale)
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
