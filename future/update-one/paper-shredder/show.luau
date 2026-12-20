-- Disposable Studio viewer. No match, profile or flight camera writes.
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsClient() and game.PlaceId==0)
local me=game.Players.LocalPlayer
local gui=me.PlayerGui
assert(not me:GetAttribute("InMatch") or gui:FindFirstChild("ShredderStudy"),"Return to the local main menu first")
local root=game.ReplicatedStorage.FlyFightPaper
local assets=game:GetService("AssetService")
local user=game:GetService("UserInputService")
local ui=require(me.PlayerScripts.FlyFightPaper.PaperUI)
local art=require(root.Shared.UIAssets)
local function rgb(hex) return Color3.fromHex(hex) end
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local feed=require(root.Trial.Shredder)
local data=feed.data
local printFor,pick,ink=feed.printFor,feed.pick,feed.ink
local shapes=require(root.Shared.SkinFit).shapes
local alignment,smooth=feed.alignment,feed.smooth
local function route(item,tick,center)
    feed.route(item,tick,center)
    item.sheet.CFrame=item.pose
end
local old=gui:FindFirstChild("ShredderStudy")
if old then old:Destroy() end
local layer=Instance.new("ScreenGui")
layer.Name="ShredderStudy"
layer.ScreenInsets=Enum.ScreenInsets.None
layer.DisplayOrder=300
layer.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
layer.ResetOnSpawn=false
local back=Instance.new("Frame",layer)
back.Active=true
back.Size=UDim2.fromScale(1,1)
back.BorderSizePixel=0
back.BackgroundColor3=Color3.new(1,1,1)
local sky=Instance.new("UIGradient",back)
sky.Rotation=80
sky.Color=ColorSequence.new(rgb("ECF6FF"),rgb("89B4D7"))
local window=Instance.new("ViewportFrame",back)
window.Name="Cutters"
window.Size=UDim2.fromScale(.756,1)
window.BackgroundTransparency=1
window.Ambient=rgb("B4BCCE")
window.LightColor=rgb("FFF2D7")
window.LightDirection=V(.47,-.83,-.3)
local world=Instance.new("WorldModel",window)
local cam=Instance.new("Camera",window)
window.CurrentCamera=cam
cam.FieldOfView=26
local links={}
local function listen(signal,fn)
    table.insert(links,signal:Connect(fn))
end
local t,halt,slow=0,false,false
local period,rate=feed.period,feed.rate
local double=true
local showScrap
local orbit=false
local yaw,pitch,distance,aim
local function camera(n)
    local view=data.views[n]
    yaw,pitch,distance=math.rad(view[1]),math.rad(view[2]),view[3]
    aim=V(view[4],view[5],view[6])
end
camera(2)
local function renderCamera()
    local size=window.AbsoluteSize
    local range=distance*math.max(1,1.79*size.Y/math.max(1,size.X))
    local rot=R(0,yaw,0)*R(-pitch,0,0)
    cam.CFrame=C(aim)*rot*C(0,0,range)
end
listen(user.InputBegan,function(key,taken)
    if taken then return end
    if key.UserInputType==Enum.UserInputType.MouseButton2 then orbit=key.Position end
end)
listen(user.InputEnded,function(key)
    if key.UserInputType==Enum.UserInputType.MouseButton2 then orbit=false end
end)
listen(user.InputChanged,function(key)
    if key.UserInputType==Enum.UserInputType.MouseWheel then
        distance=math.clamp(distance*.88^key.Position.Z,3.8,42)
    elseif orbit and key.UserInputType==Enum.UserInputType.MouseMovement then
        local delta=key.Position-orbit
        orbit=key.Position
        yaw-=delta.X*.007
        pitch=math.clamp(pitch+delta.Y*.007,-1.55,1.55)
    end
end)
local function panel(name,top)
    local p=Instance.new("Frame",back)
    p.Name=name
    p.AnchorPoint=Vector2.new(.5,top and 0 or 1)
    p.Position=UDim2.fromScale(.5,top and 0 or 1)
    p.Size=UDim2.fromOffset(2002,106)
    p.ZIndex=6
    p.BackgroundTransparency=1
    local scale=Instance.new("UIScale",p)
    local function resize()
        scale.Scale=math.min(back.AbsoluteSize.Y/1024,back.AbsoluteSize.X/2070)
    end
    listen(back:GetPropertyChangedSignal("AbsoluteSize"),resize)
    resize()
    return p
end
local top,bar=panel("Study",true),panel("Controls",false)
local title=ui.image(top,"Sheet",art.deskMenu.stripYellow,495,10,604,89,-.8)
local count=ui.image(top,"Count",art.hangar.card,1101,12,412,86,.7)
local function words(parent,value,w,size)
    local txt=ui.loud(ui.words(parent,"Title",value,0,0,w,86,size))
    txt.TextXAlignment=Enum.TextXAlignment.Center
    return txt
end
words(title,"Paper Shredder",604,54)
local stats=words(count,ui.commas(data.triangles).." triangles",412,41)
local function button(name,label,i,fn,style)
    return ui.button(bar,name,art.deskMenu[style or "stripBlue"],label,8+(i-1)*222,7,211,83,0,fn,39)
end
button("Wing","Wing",1,function()camera(1)end)
button("Detail","Rollers",2,function()camera(2)end)
button("Chase","Chase",3,function()camera(3)end)
button("Repeat","Next print",4,function()t=(math.floor(t/period)+1)*period halt=false bar.Pause.Label.Text="Pause" end,"stripGreen")
button("Slow","Slow motion",5,function()slow=not slow bar.Slow.Label.Text=if slow then "Normal" else "Slow motion" end,"stripYellow")
button("Pause","Pause",6,function()halt=not halt bar.Pause.Label.Text=if halt then "Resume" else "Pause" end,"stripYellow")
button("Count","Dart only",7,function()
    double=not double
    showScrap()
end)
button("Belly","Below",8,function()camera(4)end)
button("Close","Close",9,function()layer:Destroy()end,"stripRed")
local sample=Instance.new("Frame",back)
sample.Name="Output"
sample.BackgroundColor3=rgb("FAF7E7")
sample.Size=UDim2.fromScale(.231,.49)
sample.Position=UDim2.fromScale(.75,.257)
sample.BorderSizePixel=0
local corner=Instance.new("UICorner",sample)
corner.CornerRadius=UDim.new(.035,0)
local outline=Instance.new("UIStroke",sample)
outline.Color=rgb("395575")
outline.Thickness=2
local function caption(name,value,y,height)
    local text=ui.words(sample,name,value,0,0,300,43,32)
    text.TextColor3=rgb("203449")
    text.Size=UDim2.fromScale(.92,height)
    text.Position=UDim2.fromScale(.04,y)
    text.TextXAlignment=Enum.TextXAlignment.Center
    text.TextScaled=true
    return text
end
local inlet=caption("Source","",.04,.101)
local printName=caption("Skin","",.161,.128)
caption("Outlet","Tail print sample",.834,.115)
local stripView=Instance.new("ViewportFrame",sample)
stripView.Size=UDim2.fromScale(.944,.485)
stripView.Position=UDim2.fromScale(.028,.312)
stripView.BackgroundColor3=rgb("A6C6DF")
stripView.BorderSizePixel=0
stripView.Ambient=rgb("D4D9E6")
stripView.LightColor=rgb("FFF2D7")
stripView.LightDirection=V(0,-.64,-.77)
local output=Instance.new("WorldModel",stripView)
local cameraOut=Instance.new("Camera",stripView)
cameraOut.FieldOfView=32
local function fitOutput()
    cameraOut.CFrame=C(0,0,math.max(5,11.8*stripView.AbsoluteSize.Y/math.max(1,stripView.AbsoluteSize.X)))
end
stripView.CurrentCamera=cameraOut
listen(stripView:GetPropertyChangedSignal("AbsoluteSize"),fitOutput)
fitOutput()
local objects={}
local function build()
    for name,info in data.parts do
        if name=="Paper" or name=="Scrap" or name=="TrailSample" then continue end
        local p=assets:CreateMeshPartAsync(Content.fromUri(feed.library[name]),{CollisionFidelity=Enum.CollisionFidelity.Box})
        p.Name=name
        p.Anchored=true
        p.CanCollide=false p.CanQuery=false p.CanTouch=false
        p.CastShadow=false
        p.Size=V(unpack(info.size))
        p.CFrame=C(unpack(info.center))
        p.Color=Color3.new(1,1,1)
        p.Material=Enum.Material.SmoothPlastic
        p.TextureID=feed.stock
        p.Parent=world
        objects[name]=p
    end
    game:GetService("ContentProvider"):PreloadAsync({window})
end
local ok,reason=pcall(build)
if not ok then
    for _,link in links do link:Disconnect() end
    layer:Destroy()
    error(reason)
end
local dart,scrap,returns
local loaded,problem=pcall(function()
    dart=feed.loadPaper("Paper",world)
    scrap=feed.loadPaper("Scrap",world)
    returns=feed.loadPaper("TrailSample",output)
end)
if not loaded then
    for _,link in links do link:Disconnect() end
    if dart then dart.mesh:Destroy() end
    if scrap then scrap.mesh:Destroy() end
    layer:Destroy()
    error(problem)
end
local function cost()
    return data.triangles-(if double then 0 else data.parts.Scrap.triangles)
end
showScrap=function()
    bar.Count.Label.Text=if double then "Dart only" else "Add scraps"
    stats.Text=ui.commas(cost()).." triangles"
    scrap.sheet.Parent=if double then world else nil
end
-- A separate outlet swatch shows the matching strips without opening
-- the wing. These are printed spans from the same sheet as the feed.
local function showReturn(tick)
    local age=tick-feed.exitDelay
    local lifetime=period-feed.exitDelay
    local part=returns.sheet
    if age<=0 or age>=lifetime then part.Transparency=1 return end
    local mesh=returns.mesh
    for _,v in returns.points do
        local lane=math.floor(v.x+.03)
        local u=1-v.z
        local side=(v.x-lane-.42)*.28
        local d=math.max(0,age-.12*math.sin(lane*3.1)-.86*(1-u))
        local x=-3.04+d*(3.48+.14*math.sin(lane*4))
        local phase=lane*2.46+3.7*d-.85*age
        local amp=math.min(1,d*1.8)
        local y=(lane-4)*.048+amp*(.61*math.sin(phase)+.09*(lane-4))
        local z=.046*(lane-4)+.31*math.cos(phase)
        local twist=phase*.81+lane
        mesh:SetPosition(v.id,V(x,y+side*math.sin(twist),z+side*math.cos(twist)))
    end
    part.Transparency=math.max(1-smooth(age/.16),smooth((age-lifetime+.32)/.32))
end
local active
local lastStep=-1
local function motion(time)
    if time==lastStep then return end
    lastStep=time
    local spin=time*rate/.47
    objects.Front.CFrame=alignment*C(0,0,.42)*R(-spin,0,0)
    objects.Rear.CFrame=alignment*C(0,0,-.42)*R(spin+math.pi/8,0,0)
    local cycle=math.floor(time/period)
    if active~=cycle then
        active=cycle
        local planes=workspace:FindFirstChild("Planes")
        local print,demo=pick(planes and planes:GetChildren() or {},tostring(me.UserId),cycle)
        inlet.Text=if demo then "Sample print" else "Match print"
        printName.Text=print.name
        for _,item in {dart,scrap,returns} do ink(item,print) end
    end
    local tick=time%period
    route(dart,tick,({1,.5,1,.5})[cycle%4+1])
    if double then route(scrap,tick,-1.5) end
    showReturn(tick)
end
showScrap()
local checks
-- OPTIONAL_FEED_CHECKS
local probe=Instance.new("BindableFunction",layer)
probe.Name="Inspect"
probe.OnInvoke=function(view,at,speed)
    if view then camera(view) end
    if at then t=at end
    if speed then halt=speed==0 slow=speed>0 and speed<1 end
    bar.Pause.Label.Text=if halt then "Resume" else "Pause"
    bar.Slow.Label.Text=if slow then "Normal" else "Slow motion"
    return {time=t,triangles=cost(),vertices=#dart.points+#scrap.points,paper=#dart.mesh:GetFaces()}
end
local function cleanup()
    for _,link in links do link:Disconnect() end
    for _,item in {dart,scrap,returns} do item.sheet:Destroy() item.mesh:Destroy() end
end
layer.Destroying:Connect(cleanup)
motion(t)
renderCamera()
layer.Parent=gui
listen(run.RenderStepped,function(dt)
    if not halt then t+=math.min(dt,.13)*(if slow then .24 else 1) end
    motion(t)
    renderCamera()
end)
return {tostring(window.AbsoluteSize),cost(),#dart.points,#scrap.points,checks}
