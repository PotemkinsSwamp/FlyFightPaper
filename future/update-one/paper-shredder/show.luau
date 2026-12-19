-- Disposable Studio viewer. No match, profile or flight camera writes.
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsClient() and game.PlaceId==0)
local me=game.Players.LocalPlayer
assert(not me:GetAttribute("InMatch"),"Return to the local main menu first")
local gui=me.PlayerGui
local root=game.ReplicatedStorage.FlyFightPaper
local assets=game:GetService("AssetService")
local user=game:GetService("UserInputService")
local ui=require(me.PlayerScripts.FlyFightPaper.PaperUI)
local art=require(root.Shared.UIAssets)
local function rgb(hex) return Color3.fromHex(hex) end
local V,C,R=Vector3.new,CFrame.new,CFrame.Angles
local folder="STUDY_FOLDER/"
local data=game:GetService("HttpService"):JSONDecode([==[STUDY_INDEX]==])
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
window.Size=UDim2.fromScale(1,1)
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
local double=true
local showScrap
local orbit=false
local yaw,pitch,distance,aim
local function camera(n)
    local view=data.views[n]
    yaw,pitch,distance=math.rad(view[1]),math.rad(view[2]),view[3]
    aim=V(view[4],view[5],view[6])
end
camera(1)
local function renderCamera()
    local size=window.AbsoluteSize
    local range=distance*math.max(1,1.92*size.Y/math.max(1,size.X))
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
button("Repeat","Feed",4,function()t=0 halt=false bar.Pause.Label.Text="Pause" end,"stripGreen")
button("Slow","Slow motion",5,function()slow=not slow bar.Slow.Label.Text=if slow then "Normal" else "Slow motion" end,"stripYellow")
button("Pause","Pause",6,function()halt=not halt bar.Pause.Label.Text=if halt then "Resume" else "Pause" end,"stripYellow")
button("Count","One feed",7,function()
    double=not double
    showScrap()
end)
button("Belly","Below",8,function()camera(4)end)
button("Close","Close",9,function()layer:Destroy()end,"stripRed")
local objects={}
local function build()
    for name,info in data.parts do
        if name=="Paper" or name=="Scrap" then continue end
        local p=assets:CreateMeshPartAsync(Content.fromUri(folder..name..".mesh"),{CollisionFidelity=Enum.CollisionFidelity.Box})
        p.Name=name
        p.Anchored=true
        p.CanCollide=false p.CanQuery=false p.CanTouch=false
        p.CastShadow=false
        p.Size=V(unpack(info.size))
        p.CFrame=C(unpack(info.center))
        p.Color=Color3.new(1,1,1)
        p.Material=Enum.Material.SmoothPlastic
        p.TextureID=folder.."stock.png"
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
-- One phase drives the teeth and both optional feeds, even at low FPS.
local function loadPaper(name)
    local mesh=assert(assets:CreateEditableMeshAsync(Content.fromUri(folder..name..".mesh"),{FixedSize=false}),"Paper mesh unavailable")
    for _,id in mesh:GetNormals() do mesh:ResetNormal(id) end
    local sheet=assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
    sheet.Name=name
    sheet.TextureID=folder.."stock.png"
    sheet.Material=Enum.Material.SmoothPlastic
    sheet.CanCollide=false sheet.CanTouch=false sheet.CanQuery=false sheet.Anchored=true
    sheet.Color=Color3.new(1,1,1)
    sheet.Parent=world
    local bend={}
    local paperCenter=V(unpack(data.parts[name].center))
    for _,id in mesh:GetVertices() do
        local pt=mesh:GetPosition(id)+paperCenter
        local edge=math.abs(pt.X)
        local sign=if pt.X>0 then 1 else -1
        local bite=if edge<.125 or (edge>.375 and edge<.625) then 0 elseif edge<.375 then sign else -sign
        table.insert(bend,{id=id,x=pt.X,h=pt.Y,z=pt.Z,cut=bite})
    end
    return {mesh=mesh,sheet=sheet,points=bend}
end
local dart,scrap
local loaded,problem=pcall(function()
    dart=loadPaper("Paper")
    scrap=loadPaper("Scrap")
end)
if not loaded then
    for _,link in links do link:Disconnect() end
    if dart then dart.mesh:Destroy() end
    layer:Destroy()
    error(problem)
end
local function cost()
    return data.triangles-(if double then 0 else data.parts.Scrap.triangles)
end
showScrap=function()
    bar.Count.Label.Text=if double then "One feed" else "Two feeds"
    stats.Text=ui.commas(cost()).." triangles"
    scrap.sheet.Parent=if double then world else nil
end
local axle=-.317
local alignment=C(0,axle,0)*R(0,0,.092)
local cutRadius=.49
local contact=math.asin(.42/cutRadius)
local meet=axle+cutRadius*math.cos(contact)
local ramp=.36
local function smooth(x)
    x=math.clamp(x,0,1)
    return x*x*(3-2*x)
end
local period,rate=3.68,1.18
local function route(item,tick,center)
    local enter=1-smooth(tick/.92)
    local feed=(tick-.94)*rate
    local mesh=item.mesh
    local approach=if center<0 then .63 else ramp
    local contactLength=(contact-approach)*cutRadius
    for _,v in item.points do
        local s=v.z-feed
        local x,y,z=v.x,0,0
        if s>=0 then
            local a=contact-math.min(s,contactLength)/cutRadius
            local d=math.max(0,s-contactLength)
            local h=smooth(s/.54)*v.h
            y=axle+(cutRadius+h)*math.cos(a)+d*math.sin(approach)
            z=.42-(cutRadius+h)*math.sin(a)+d*math.cos(approach)
            y+=enter*(.44+v.z*.22)
            x-=enter*(.30+v.z*.17)
        else
            local d=-s
            local bend=math.min(math.pi*.5,math.max(0,d-.61)/.28)
            local travel=math.max(0,d-.61-.28*math.pi*.5)
            -- Turn inward below the blades, into the sealed return channel.
            -- Retire each length as it passes the internal transfer point.
            y=meet-math.min(d,.61)-.28*math.sin(bend)
            z=v.cut*(if center%1==0 then .084 else -.084)*smooth(d/.18)
            z-=.28*(1-math.cos(bend))+math.min(.48,travel)*.87
            x+=math.min(.48,travel)*.49
        end
        mesh:SetPosition(v.id,V(x,y,z))
    end
    item.sheet.CFrame=alignment*C(center,-axle,0)
    item.sheet.Transparency=math.max(1-smooth(tick/.3),smooth((tick-3.35)/.25))
end
local lastStep=-1
local function motion(time)
    if time==lastStep then return end
    lastStep=time
    local spin=time*rate/.47
    objects.Front.CFrame=alignment*C(0,0,.42)*R(-spin,0,0)
    objects.Rear.CFrame=alignment*C(0,0,-.42)*R(spin+math.pi/8,0,0)
    route(dart,time%period,({1,.5,1.5,.5})[math.floor(time/period)%4+1])
    if double then route(scrap,(time+.24)%period,-1.5) end
end
showScrap()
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
    for _,item in {dart,scrap} do item.sheet:Destroy() item.mesh:Destroy() end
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
return {tostring(window.AbsoluteSize),cost(),#dart.points,#scrap.points}
