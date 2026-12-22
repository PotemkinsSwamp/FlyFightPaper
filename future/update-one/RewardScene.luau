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
-- Keep all scenery in the lens's world, including during Jack's fall.
local function classroom(world,h)
    local set=tv.room(world,Vector3.zero,Vector3.zAxis,h*tv.SHRINK).model
    set.Board.Color=Color3.fromRGB(21,18,15)
    set.Desk.Color=Color3.fromRGB(39,29,21)
    set.Tray.Transparency=1
    -- Classroom City moves between the shelf and Workspace on a map change.
    local shelf=game.ReplicatedStorage:FindFirstChild("MapShelf")
    local town=shelf and shelf:FindFirstChild("Town")
    local arena=town and town:FindFirstChild("Arena") or workspace:FindFirstChild("Arena")
    local face=arena and arena:FindFirstChild("ChalkboardCylinderPart1")
    if face then
        local scale=h*6.4/face.Size.X
        local offset=V(0,h*1.29,-2.15*h)
        for _,source in arena:GetChildren() do
            if source:IsA("MeshPart") and source.Name:match("^Chalkboard") then
                local part=source:Clone()
                part.Size=source.Size*scale
                part.CFrame=C(offset+(source.Position-face.Position)*scale)*source.CFrame.Rotation
                part.Color=source.Color:Lerp(Color3.new(),.77)
                part.CanCollide,part.CanTouch,part.CanQuery=false,false,false
                part.Parent=set
            end
        end
    end
    tv.previewLight(set,h)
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

    classroom(world,h)
    local act=require(cameraFolder.emotes[row.emote])
    if s.closed then return end
    local animator=human:FindFirstChildOfClass("Animator") or Instance.new("Animator",human)
    local st=act.start(kit,{model=m,humanoid=human,animator=animator,cast=world,scale=scale,place=slot,top=top})
    s.act,s.state,s.track=act,st,st.track
    local cast={[slot]={spot=Vector3.zero,shift=Vector3.zero,scale=1}}
    local sitting=row.emote=="BearHug"
    local aim=top+V(row.emote=="YoYoPro" and -.08*h or 0,(sitting and .29 or (runner and .42 or .345))*h,0)
    local distance=if jack then 2.38 elseif sitting then 2.1 elseif row.emote=="RobotMode" then 2.72 elseif row.emote=="WindMeUp" then 2.62 else 2.42
    local steady=CFrame.lookAt(aim+V(0,(jack and .41 or .228)*h,h*distance),aim)
    if s.closed then
        if act.stop then act.stop(st) end
        st.track:Destroy()
        return
    end
    st.track.Looped=true
    st.track:AdjustSpeed(1)
    s.step=function()
        local t=st.track.TimePosition
        local fov=43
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
            -- Leave a margin below the near corner of the chessboard.
            if row.career and row.id=="royal_stamp" then cam.FieldOfView=46 end
        end
        return
    end
    local motion=not game:GetService("GuiService").ReducedMotionEnabled and require(cameraFolder.SkinShapes).toyPreview(model,skin)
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
        if motion then motion(t) end
        if row.career and s.effect then
            -- A broadside view gives the plume the full width of the photo.
            -- Scraps settle much earlier than the two long spectral trails.
            local short=trail=="trail_ink"
            local length=if short then 16 else s.effect.length
            local nose=center.Position.Z-size.Z*.5
            local extent=s.effect.tail.Z+length-nose
            target=V(0,center.Position.Y-.7,nose+.49*extent)
            angle=-1.52+.17*math.sin(.84*t)
            roll=.075+.046*math.sin(1.05*t)
            tilt=.58+.13*math.cos(.93*t)
            distance=math.max(unit*1.69,extent*1.02)
            if trail=="trail_crown" then
                -- Show the queen, the nozzle and the last tumbling piece together.
                -- The tail is narrower than the other two career wakes.
                distance=extent*.92
                angle=-1.54+.09*math.sin(.84*t)
                tilt=.68+.09*math.cos(.93*t)
            end
        elseif row.career then
            angle=t*.57+1.74
            tilt=.81+.23*math.cos(1.04*t)
            distance=unit*1.71
        elseif s.effect then
            local first=row.id=="toybox_rush_hour"
            local show=if first then 1 else .5-.5*math.cos(t*1.15)
            local reach=s.effect.tail.Z+s.effect.length-target.Z
            target+=V(0,0,math.max(0,reach-size.Z*.5)*.45*show)
            -- Hold a front quarter view through the wind-up and first bite.
            -- Pull back for the wake, then ease back to the toy.
            if motion then
                local cycle=if skin=="toybox_wind_up_rex" then 11 else 15
                local progress=math.clamp((t%cycle-3.2)/(cycle-3.2),0,1)
                show=math.sin(progress*math.pi)^2
                target=center.Position+V(0,0,math.max(0,reach-size.Z*.5)*.46*show)
                angle=2.49+.16*math.sin(1.52*t)-1.62*show
                tilt=.52+.13*math.cos(t*1.4)-.14*show
                distance=unit*1.48+math.max(0,reach-unit*.22)*.72*show
            else
                angle=if first then -.96+.23*math.sin(.9*t) else 2.64-1.77*show
                tilt=.72-.27*show
                distance+=math.max(0,reach-unit*.31)*.87*show
            end
        end
        cam.CFrame=C(target)*R(0,angle,0)*R(-tilt,0,0)*C(0,0,distance)*R(0,0,roll)
        if s.effect then s.effect:step(dt,cam) end
    end
end

function Scene.open(host,row,onReady)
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
    local s={viewport=viewport,cam=cam,world=Instance.new("WorldModel",viewport)}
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
