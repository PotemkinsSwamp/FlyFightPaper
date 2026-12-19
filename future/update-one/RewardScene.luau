-- A single local stage, separate from the TV and the live winner camera.
local root=game.ReplicatedStorage.FlyFightPaper
local run=game:GetService("RunService")
local cameraFolder=script.Parent
local Aircraft=require(root.Shared.Aircraft)
local catalog=require(root.Shared.Catalog).new(require(root.Generated.Catalog),require(root.Generated.Gameplay))
local builder=require(root.Shared.BuilderModel)
local winners=require(cameraFolder.WinnersCutscene)
local tv=winners.tv
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local Scene={}
local function cleanup(s)
    if s.closed then return end
    s.closed=true
    if s.link then s.link:Disconnect() end
    if s.act and s.act.stop and s.state then s.act.stop(s.state) end
    if s.track then s.track:Stop(0) s.track:Destroy() end
    if s.demo then s.demo.destroy(true) end
    if s.effect then s.effect:destroy() end
    s.viewport:Destroy()
end

local function rig(source,world)
    local m=source:Clone()
    m.Name="Pilot"
    for _,part in m:GetDescendants() do
        if part:IsA("LuaSourceContainer") or part:IsA("BillboardGui") or part.Name=="Collision" then part:Destroy()
        elseif part:IsA("Motor6D") or part:IsA("AnimationConstraint") then part.Transform=CFrame.identity
        elseif part:IsA("BasePart") then
            part.CanCollide,part.CanTouch,part.CanQuery,part.LocalTransparencyModifier=false,false,false,0
        end
    end
    m:ScaleTo(1)
    local hrp=m.HumanoidRootPart
    hrp.Anchored=true
    local human=m:FindFirstChildOfClass("Humanoid")
    human.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
    human.EvaluateStateMachine=false
    m:PivotTo(R(0,math.pi,0))
    m.Parent=world
    return m,human
end
-- Keep the desk, books, painted backdrop and every pilot in the same
-- WorldModel. The real Jack camera drops more than one pilot height.
local function classroom(world,h,art)
    local set=tv.room(world,Vector3.zero,Vector3.zAxis,h*tv.SHRINK).model
    set.Board.Color=Color3.fromRGB(57,89,70)
    local assets=require(root.Shared.UIAssets)
    local function scenery(name,uri,x,y,z,w,height)
        local board=Instance.new("Part")
        board.Anchored=true
        board.CanCollide,board.CanTouch,board.CanQuery=false,false,false
        board.Name=name
        board.Transparency=1
        board.Size=V(w*h,height*h,.02)
        board.CFrame=C(x*h,y*h,z*h)*R(0,math.pi,0)
        local paint=Instance.new("Decal")
        paint.Face=Enum.NormalId.Front
        paint.Texture=uri
        paint.Parent=board
        board.Parent=set
    end
    -- Left half of the actual Emotes room. Match the chalkboard to the
    -- camera aperture rather than stretching the print to the whole wall.
    local width=12.65
    local seam=1.56
    for i,id in {1,3} do
        scenery("Classroom",assets.emoteshop.room[id],width*.178,seam+(1.5-i)*width*2/3,-2.28,width,width*2/3+.004)
    end
    for _,side in {-1,1} do
        scenery("Star",assets.results.goldStar,side*1.46,2.14,-2.13,.48,.48)
    end
    scenery("ToyChest",art["Chest.png"],-1.58,.44,-.78,.88,.88)
    scenery("Castle",art["Castle.png"],1.59,.51,-.77,1.02,1.02)
end

-- Use the same cached personal avatar as the TV. No supporting cast or
-- other players' rigs are created for a reward preview.
local function podium(s,row)
    local runner=row.role=="runner_up"
    local jack=row.emote=="JackAttack"
    local deadline=os.clock()+7
    local source=tv.avatar()
    while not source and not s.closed and os.clock()<deadline do
        task.wait(.05)
        source=tv.source
    end
    if s.closed then return end
    local world=s.world
    local m,human=rig(assert(source,"No podium pilot"),world)
    run.Heartbeat:Wait()
    if s.closed then return end
    local minY,maxY=math.huge,-math.huge
    for _,p in m:GetChildren() do
        if p:IsA("BasePart") and p.Name~="HumanoidRootPart" then
            minY=math.min(minY,p.Position.Y-p.Size.Y*.5)
            maxY=math.max(maxY,p.Position.Y+p.Size.Y*.5)
        end
    end
    local h=maxY-minY
    local kit=table.clone(winners.kit)
    kit.Audio={play=function()end}
    kit.preview=true
    kit.runnerSound=function()end
    kit.seenFor=function()return 10.4 end
    local scale=kit.Avatars.standing_height_studs/h
    local slot=runner and 2 or 1
    local rise=tv.albumBooks(world,slot,Vector3.zero,scale)/scale
    local top=V(0,rise,0)
    m:PivotTo(m:GetPivot()+V(0,rise-minY,0))

    if jack then classroom(world,h,s.art) end
    local act=require(cameraFolder.emotes[row.emote])
    if s.closed then return end
    local animator=human:FindFirstChildOfClass("Animator") or Instance.new("Animator",human)
    local st=act.start(kit,{model=m,humanoid=human,animator=animator,cast=world,scale=scale,place=slot,top=top})
    s.act,s.state,s.track=act,st,st.track
    local cast={[slot]={spot=Vector3.zero,shift=Vector3.zero,scale=1}}
    local sitting=row.emote=="BearHug"
    local aim=top+V(row.emote=="YoYoPro" and -.08*h or 0,(sitting and .43 or .54)*h,0)
    local distance=if jack then 2.16 elseif sitting then 2.12 elseif row.emote=="RobotMode" then 2.78 elseif row.emote=="WindMeUp" then 2.64 else 2.45
    local steady=CFrame.lookAt(aim+V(0,(jack and .41 or .11)*h,h*distance),aim)
    if s.closed then
        if act.stop then act.stop(st) end
        st.track:Destroy()
        return
    end
    st.track.Looped=true
    st.track:AdjustSpeed(1)
    s.step=function()
        local t=st.track.TimePosition
        local fov=35
        local shot=steady
        if act.camera then
            shot=act.camera(st,steady,t,h)
            if row.emote=="JackAttack" then
                fov=act.fov(st,t)
                if s.last and t<s.last then
                    -- Reset the spring between plays, before the closed lid shows.
                    st.head.Transparency=1
                    for _,p in st.wires do p.Transparency=1 end
                    for _,p in st.paper do p.Transparency=1 end
                    st.done,st.origin,st.lens=nil,nil,nil
                end
                s.last=t
            end
        end
        s.cam.FieldOfView=fov
        s.cam.CFrame=shot
        act.step(st,t,shot,steady,cast,fov)
    end
end

local function plane(s,row)
    local world,cam=s.world,s.cam
    local model=Instance.new("Model")
    model.Name="PrizePlane"
    model.Parent=world
    local draft=builder.new(catalog,catalog:starterLoadout()).candidate
    assert(Aircraft.build(model,draft,catalog,true),"Plane unavailable")
    local fold=row.label=="Fold effect" or row.extraPaper
    local trail=row.bundle
    local skin=row.id
    if row.id=="toybox_rush_hour" then skin,trail="toybox_playmat",row.id end
    if not fold then
        local ok=require(cameraFolder.PlaneLooks).dressPreview(model,skin)
        if s.closed then return end
        assert(ok,"Skin unavailable")
    end
    if s.closed then return end
    if fold then
        local demo=require(cameraFolder.PlaneDeaths).binder(s.viewport,world,model,cam,row.id,"",game:GetService("HttpService"):JSONEncode(draft))
        if s.closed then demo.destroy(true) return end
        s.demo=demo
        local last=0
        s.step=function(t)
            if t-last>3.42 then demo.replay() last=t end
            demo.step()
        end
        return
    end
    local center,size=model:GetBoundingBox()
    local unit=math.max(size.X,size.Z)
    if trail then
        local preview=require(cameraFolder.HangarTrailPreview)
        if s.closed then return end
        s.effect=preview.new(world,model,trail)
    end
    cam.FieldOfView=36
    s.step=function(t,dt)
        -- Sweep from the nose around the wing to the matching wake.
        local angle=.75+.62*math.sin(.96*t-.52)
        local roll=.14*math.sin(t*1.83)
        local tilt=.93+.19*math.cos(t*1.16)
        local target=center.Position
        local distance=unit*1.91
        if s.effect then
            local first=row.id=="toybox_rush_hour"
            local show=if first then 1 else .5-.5*math.cos(t*1.15)
            local reach=s.effect.tail.Z+s.effect.length-target.Z
            target+=V(0,0,math.max(0,reach-size.Z*.5)*.45*show)
            angle=if first then -.96+.23*math.sin(.9*t) else 2.64-1.77*show
            tilt=.72-.27*show
            distance+=math.max(0,reach-unit*.31)*.87*show
        end
        cam.CFrame=C(target)*R(0,angle,0)*R(-tilt,0,0)*C(0,0,distance)*R(0,0,roll)
        if s.effect then s.effect:step(dt,cam) end
    end
end

function Scene.open(host,row,art,onReady)
    assert(not row.mystery)
    local viewport=Instance.new("ViewportFrame")
    viewport.Name="LivePrize"
    viewport.BackgroundTransparency=1
    viewport.Size=UDim2.fromScale(1,1)
    viewport.Ambient=Color3.fromRGB(186,186,194)
    viewport.LightColor=Color3.fromRGB(255,244,221)
    viewport.LightDirection=V(-.6,-1,-.75)
    viewport.Visible=false
    viewport.Parent=host
    viewport.ZIndex=3
    local cam=Instance.new("Camera",viewport)
    viewport.CurrentCamera=cam
    local s={art=art,viewport=viewport,cam=cam,world=Instance.new("WorldModel",viewport)}
    local function fail(err)
        if s.closed then return end
        warn("Reward preview",row.id,err)
        cleanup(s)
        onReady(false)
    end
    task.defer(function()
        if s.closed then return end
        local ok,err=pcall(if row.emote then podium else plane,s,row)
        if s.closed then return end
        if not ok then fail(err) return end
        local started,accum=os.clock(),0
        s.link=run.RenderStepped:Connect(function(dt)
            accum+=dt
            if accum<1/60 then return end
            local ok,err=pcall(s.step,os.clock()-started,accum)
            accum=0
            if not ok then fail(err) return end
            if not viewport.Visible then
                viewport.Visible=true
                onReady(true)
            end
        end)
    end)
    return function()cleanup(s)end
end
return Scene
