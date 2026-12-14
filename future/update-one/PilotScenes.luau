-- Temporary WorldModels. Reuse the aircraft builder, avatar and book stacks.
-- Only the two small cameras run in the album. Enlarging a view reparents it.
local root=game.ReplicatedStorage.FlyFightPaper
local gameplay=require(root.Generated.Gameplay)
local catalog=require(root.Shared.Catalog).new(require(root.Generated.Catalog),gameplay)
local aircraft=require(root.Shared.Aircraft)
local builder=require(root.Shared.BuilderModel)
local looks=require(script.Parent.PlaneLooks)
local trails=require(script.Parent.HangarTrailPreview)
local tv=require(script.Parent.WinnersCutscene).tv
local card=require(script.Parent.PilotCard)
local run=game:GetService("RunService")
local input=game:GetService("UserInputService")
local player=game.Players.LocalPlayer
local Scenes={}

local function stacks(world,slot,at,height)
    local shrink=gameplay.avatar_display.standing_height_studs/height
    local rise=tv.albumBooks(world,slot,at,shrink)
    return rise/shrink
end

-- Borrow real map props. Clone only visible static pieces and only once per opening.
local function prop(world,labName,townName,base,height,angle)
    local arena=workspace:FindFirstChild("Arena")
    local district=arena and arena:FindFirstChild("CityToys")
    local src=arena and (arena:FindFirstChild(labName) or (district and district:FindFirstChild(townName)))
    if not src then return end
    local m=Instance.new("Model")
    m.Name=src.Name
    for _,part in (src:IsA("BasePart") and {src} or src:GetDescendants()) do
        if not part:IsA("BasePart") or part.Transparency==1 then continue end
        local c=part:Clone()
        for _,obj in c:GetChildren() do
            if not obj:IsA("SurfaceAppearance") and not obj:IsA("DataModelMesh") and not obj:IsA("Decal") then obj:Destroy() end
        end
        c.Anchored=true
        c.Parent=m
    end
    if not m:FindFirstChildWhichIsA("BasePart") then m:Destroy() return end
    local _,sz=m:GetBoundingBox()
    m:ScaleTo(height/math.max(.01,sz.Y))
    m:PivotTo(CFrame.new(base+Vector3.yAxis*height*.5)*CFrame.Angles(0,angle,0))
    m.Parent=world
end
local function planeScene(s,state)
    local class=player:GetAttribute("SelectedClass")
    local loadout=class and catalog:classLoadout(class,50) or state.albumLoadout
    local model=Instance.new("Model")
    model.Name="SelectedPlane"
    model.Parent=s.world
    assert(aircraft.build(model,builder.new(catalog,loadout).candidate,catalog,true))
    local skin=looks.devSkin
    if skin==nil then skin=state.albumSkin end
    if skin and skin~="" then looks.dressPreview(model,skin) end
    if s.closed then return end
    local bounds,span=model:GetBoundingBox()
    local size=math.max(span.X,span.Z,1)
    local target=bounds.Position
    local floor=target-Vector3.yAxis*size*.57
    tv.room(s.world,floor,Vector3.zAxis,size*tv.SHRINK)
    stacks(s.world,2,floor+Vector3.new(-1.48,0,.42)*size,size*1.62)
    stacks(s.world,1,floor+Vector3.new(.74,0,-1.42)*size,size*1.55)
    prop(s.world,"S4 Element blocks","playground",floor+Vector3.new(-1.6,0,-.48)*size,size*1.24,.87)
    prop(s.world,"S6 Pencil cup","tree-bushy",floor+Vector3.new(-.31,0,-1.45)*size,size*1.61,.32)
    local trail=state.albumTrail
    if trail and trail~="" then s.effect=trails.new(s.world,model,trail) end
    s.step=function(t,dt)
        local angle=.72+math.sin(t*.62)*.34+s.yaw
        local pitch=.32+.08*math.sin(t*1.1)
        local pivot=target-Vector3.yAxis*size*(s.large and .115 or .025)
        s.cam.CFrame=CFrame.lookAt(pivot+Vector3.new(math.sin(angle),pitch,math.cos(angle))*size*1.52,pivot)
            *CFrame.Angles(0,0,.046*math.sin(t*.95))
        if s.effect then s.effect:step(dt,s.cam) end
    end
end
local function podiumScene(s)
    local deadline=os.clock()+10
    local source=tv.avatar()
    while not source and not s.closed and os.clock()<deadline do
        task.wait(.1)
        source=tv.source
    end
    if s.closed then return end
    local model=assert(source,"Avatar unavailable"):Clone()
    model.Name="Winner"
    model:ScaleTo(1)
    model:PivotTo(CFrame.Angles(0,math.pi,0))
    model.Parent=s.world
    run.Heartbeat:Wait()
    if s.closed then return end
    local minY,maxY=math.huge,-math.huge
    for _,child in model:GetChildren() do
        if child:IsA("BasePart") and child.Name~="HumanoidRootPart" then
            minY=math.min(minY,child.Position.Y-child.Size.Y*.5)
            maxY=math.max(maxY,child.Position.Y+child.Size.Y*.5)
        end
    end
    local height=maxY-minY
    local origin=Vector3.zero
    tv.room(s.world,origin,Vector3.zAxis,height*tv.SHRINK)
    prop(s.world,"S1 Horseshoe magnet","fountain",Vector3.new(1.82,0,-1.27)*height,height*.93,-.72)
    prop(s.world,"S6 Pencil cup","tree-bushy",Vector3.new(-1.95,0,-1.26)*height,height*1.69,.3)
    local rise=stacks(s.world,1,origin,height)
    for i,x in {-1.24,1.24} do
        stacks(s.world,i+1,Vector3.new(x*height,0,0),height)
    end
    model:PivotTo(model:GetPivot()+Vector3.yAxis*(rise-minY))
    local human=model:FindFirstChildOfClass("Humanoid")
    if human then
        human.EvaluateStateMachine=false
        human.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
    end
    local animator=human and human:FindFirstChildOfClass("Animator")
    local id=tv.pose("GoodGame")
    if animator and id then
        local animation=Instance.new("Animation")
        animation.AnimationId=id
        animation.Parent=model
        local ok,track=pcall(animator.LoadAnimation,animator,animation)
        if ok and not s.closed then
            s.track=track
            track.Looped=true
            track:Play(.18,1,.76)
        end
    end
    s.step=function(t)
        local left,right=model:FindFirstChild("LeftFoot"),model:FindFirstChild("RightFoot")
        -- The emote changes the root height after the rig is placed.
        if left and right then
            local y=math.min(left.Position.Y-left.Size.Y*.5,right.Position.Y-right.Size.Y*.5)
            if math.abs(y-rise)>.004 then model:PivotTo(model:GetPivot()+Vector3.yAxis*(rise-y)) end
        end
        local angle=s.yaw*.4+.14*math.sin(t*.72)
        local target=Vector3.yAxis*(rise+height*(s.large and .24 or .41))
        s.cam.CFrame=CFrame.lookAt(target+Vector3.new(math.sin(angle),.11,math.cos(angle))*height*(s.large and 3.56 or 2.84),target)
    end
end
local function make(kind,state)
    local v=Instance.new("ViewportFrame")
    v.Name=kind
    v.Ambient=Color3.fromRGB(173,174,187)
    v.LightColor=Color3.fromRGB(255,245,227)
    v.LightDirection=Vector3.new(-.48,-1,-.65)
    v.BorderSizePixel=0
    v.BackgroundColor3=Color3.fromRGB(47,82,66)
    local world=Instance.new("WorldModel",v)
    local camera=Instance.new("Camera",v)
    camera.FieldOfView=39
    v.CurrentCamera=camera
    local s={view=v,world=world,cam=camera,yaw=0}
    local elapsed=0
    local status=card.ink(v,"Loading","Loading",0,0,200,42,36,Color3.new(1,1,1))
    status.Size=UDim2.fromScale(1,1)
    local spin=run.RenderStepped:Connect(function(dt)
        if not s.step or not v.Parent then return end
        elapsed+=dt
        if elapsed<(s.large and 1/60 or 1/18) then return end
        local t=game:GetService("GuiService").ReducedMotionEnabled and 0 or os.clock()
        s.step(t,elapsed)
        elapsed=0
    end)
    function s.mount(host,x,y,w,h,large)
        s.large=large
        v.Size=UDim2.fromOffset(w,h)
        v.Position=UDim2.fromOffset(x,y)
        v.Parent=host
        if not s.started then
            s.started=true
            task.defer(function()
                if s.closed then return end
                local ok,err=pcall(kind=="FoldScene" and planeScene or podiumScene,s,state)
                if s.closed then return end
                if ok then status:Destroy() else
                    status.Text="Preview unavailable"
                    warn(kind,err)
                end
            end)
        end
    end
    function s.destroy()
        s.closed=true
        spin:Disconnect()
        if s.track then s.track:Stop() end
        if s.effect then s.effect:destroy() end
        v:Destroy()
    end
    return s
end
function Scenes.new(state)
    local list={make("FoldScene",state),make("PodiumScene",state)}
    local drag,x
    local start=input.InputBegan:Connect(function(e)
        if e.UserInputType~=Enum.UserInputType.MouseButton1 and e.UserInputType~=Enum.UserInputType.Touch then return end
        for _,s in list do
            if s.large and s.view.Parent then
                local p=e.Position
                local d=Vector2.new(p.X,p.Y)-s.view.AbsolutePosition
                if d.X>0 and d.Y>0 and d.X<s.view.AbsoluteSize.X and d.Y<s.view.AbsoluteSize.Y then
                    drag,x=e,p.X
                end
            end
        end
    end)
    local move=input.InputChanged:Connect(function(e)
        if drag and (e==drag or e.UserInputType==Enum.UserInputType.MouseMovement) then
            for _,s in list do
                if s.large and s.view.Parent then
                    s.yaw=math.clamp(s.yaw-(e.Position.X-x)*3/s.view.AbsoluteSize.X,-1.58,1.58)
                end
            end
            x=e.Position.X
        end
    end)
    local finish=input.InputEnded:Connect(function(e) if drag==e then drag=nil end end)
    return list,function()
        start:Disconnect() move:Disconnect() finish:Disconnect()
        for _,s in list do s.destroy() end
    end
end
return Scenes
