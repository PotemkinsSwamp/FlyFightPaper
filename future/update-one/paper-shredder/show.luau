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
local period,rate=4.15,1.18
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
button("Repeat","Next feed",4,function()t=(math.floor(t/period)+1)*period halt=false bar.Pause.Label.Text="Pause" end,"stripGreen")
button("Slow","Slow motion",5,function()slow=not slow bar.Slow.Label.Text=if slow then "Normal" else "Slow motion" end,"stripYellow")
button("Pause","Pause",6,function()halt=not halt bar.Pause.Label.Text=if halt then "Resume" else "Pause" end,"stripYellow")
button("Count","One feed",7,function()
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
-- Resolve only public plane attributes. Lock a print for the whole feed,
-- including the delay between the blades and the separate tail preview.
local Looks=require(root.Shared.LooksRules)
local shapes=require(root.Shared.SkinFit).shapes
local function printFor(skin,team)
    local look=skin and Looks.item(skin)
    local shape=skin and shapes[skin]
    local print=look and look.picture
    local image=print or (shape and shape.pictures and shape.pictures.color) or data.shaped[skin]
    if image and image~="" then
        local uri=tostring(image)
        if uri:match("^%d+$") then uri="rbxassetid://"..uri end
        return {id=skin,texture=uri,name=look and look.name or skin,atlas=not print}
    end
    local name=if team=="team:1" then "Red" elseif team=="team:2" then "Blue" else "Red & blue"
    return {id=name,texture=folder.."stock.png",name=name,team=team or ""}
end
local samples={{false,"team:1"},{false,"team:2"},{"tie_dye"},{"toybox_playmat"},{false,""},{"jungle_camo"},{"hazard_stripes"}}
local function pick(planes,selfKey,cycle)
    local choices={}
    for _,plane in planes do
        if plane.Name~=selfKey and plane:GetAttribute("State")=="FLYING" and not plane:GetAttribute("InHand") then
            table.insert(choices,plane)
        end
    end
    if #choices>0 then
        table.sort(choices,function(a,b) return a.Name<b.Name end)
        local distinct,seen={},{}
        for _,plane in choices do
            local style=printFor(plane:GetAttribute("Skin"),plane:GetAttribute("Team"))
            if not seen[style.id] then
                seen[style.id]=true
                table.insert(distinct,style)
            end
        end
        return distinct[cycle%#distinct+1],false
    end
    local row=samples[cycle%#samples+1]
    return printFor(row[1],row[2]),true
end
local function ink(item,print)
    if item.ink==print.id then return end
    item.ink=print.id
    for id,p in item.paperUV do
        local x,y=p.X*1024,p.Y*1024
        local accent=y>750
        if accent then y=(y-772)/.32 end
        if print.team then
            local blue=print.team=="team:2" or (print.team~="team:1" and x>=365.634)
            x=(if blue then 422 else 282)+(x-365.634)*7.4/40.42
            y=917+(y-400.25)*10/40.42
            if accent then x,y=944,890 end
        elseif print.atlas then
            -- A shaped skin's own material, sampled as printed paper.
            x,y=512+(x-365.634)*.76,512+(y-400.25)*.76
        end
        item.mesh:SetUV(id,Vector2.new(x/1024,y/1024))
    end
    item.sheet.TextureID=print.texture
    item.sheet:SetAttribute("Print",print.id)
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
    sheet.DoubleSided=true
    sheet.Parent=if name=='TrailSample' then output else world
    local paperUV={}
    for _,id in mesh:GetUVs() do paperUV[id]=mesh:GetUV(id) end
    local bend={}
    local paperCenter=V(unpack(data.parts[name].center))
    for _,id in mesh:GetVertices() do
        local pt=mesh:GetPosition(id)+paperCenter
        local edge=math.abs(pt.X)
        local sign=if pt.X>0 then 1 else -1
        local bite=if edge<.125 or (edge>.375 and edge<.625) then 0 elseif edge<.375 then sign else -sign
        table.insert(bend,{id=id,x=pt.X,h=pt.Y,z=pt.Z,cut=bite})
    end
    return {mesh=mesh,sheet=sheet,points=bend,paperUV=paperUV}
end
local dart,scrap,returns
local loaded,problem=pcall(function()
    dart=loadPaper("Paper")
    scrap=loadPaper("Scrap")
    returns=loadPaper("TrailSample")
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
local function route(item,tick,center)
    local enter=1-smooth(tick/.92)
    local feed=math.max(0,tick-1.34)*rate-math.max(0,1.34-tick)*.78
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
    item.sheet.Transparency=math.max(1-smooth(tick/.3),smooth((tick-3.89)/.25))
end
-- A separate outlet swatch shows the matching strips without opening
-- the wing. These are printed spans from the same sheet as the feed.
local function showReturn(tick)
    local age=tick-1.61
    local part=returns.sheet
    if age<=0 or age>=2.41 then part.Transparency=1 return end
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
    part.Transparency=math.max(1-smooth(age/.16),smooth((age-2.09)/.32))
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
        inlet.Text=if demo then "Demo feed" else "Match feed"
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
