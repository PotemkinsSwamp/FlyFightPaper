local Show={}
local R=game:GetService("ReplicatedStorage")
local assets=R.FlightClub
local locations=require(assets.Locations)
local kit=require(assets.Motion)
local V=Vector3.new
local font=Font.new("rbxasset://fonts/families/Kalam.json",Enum.FontWeight.Bold)
local ui=require(R.FlyFightPaper.Shared.UIAssets)
local icons={
    plane=ui.mainmenu.plane, star=ui.results.goldStar, drawing1=ui.mainmenu.drawing1,
    drawing2=ui.mainmenu.drawing2, clipboard=ui.ingame.clipboard, pencil=ui.settings.pencil,
    check=ui.settings.check, gift=ui.shop.iconGiftBox, paper=ui.shop.iconPaperSmall,
    wrench=ui.deskMenu.wrench, ticket=ui.shop.tabTicket, clock=ui.shop.tabClock,
    ruler=ui.settings.ruler,
}
local function mount(p,key)
    local panel=Instance.new("SurfaceGui")
    panel.Face=Enum.NormalId.Back
    panel.LightInfluence=.08
    panel.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud
    panel.PixelsPerStud=math.clamp(290/math.max(p.Size.X,p.Size.Y),10,44)
    panel.MaxDistance=if p.Size.X<6 then 155 else 360
    local picture=Instance.new("ImageLabel")
    picture.BackgroundTransparency=1
    picture.Size=UDim2.fromScale(1,1)
    picture.Image=assert(icons[key],"Unknown club art "..key)
    picture.ScaleType=Enum.ScaleType.Fit
    picture.Parent=panel
    panel.Parent=p
end
local function ink(p,c,name,reverse,large)
    local panel=Instance.new("SurfaceGui")
    panel.Face=if reverse then Enum.NormalId.Front else Enum.NormalId.Back
    panel.LightInfluence=0
    panel.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud
    panel.PixelsPerStud=if large then 71/p.Size.Y elseif #name==1 then 14 else 16
    local l=Instance.new("TextLabel")
    l.Size=UDim2.fromScale(.96,.98)
    l.Position=UDim2.fromScale(.02,.055)
    l.FontFace=font
    if name=="1v1" or name=="2v2" then
        l.Font=Enum.Font.FredokaOne
        l.Position=UDim2.fromScale(.02,0)
    end
    if #name==1 then
        l.Font=Enum.Font.FredokaOne
        l.Size=UDim2.fromScale(1.0,.92)
        l.Position=UDim2.fromScale(0,.01)
    end
    if large then
        -- TextScaled caps its font size regardless of the physical sign size.
        panel.ClipsDescendants=false
        l.Size=UDim2.fromScale(.98,1.30)
        l.Position=UDim2.fromScale(.01,-.071)
    end
    l.Text=name
    l.TextScaled=true
    l.BackgroundTransparency=1
    l.TextColor3=Color3.fromHex(c)
    local outline=Instance.new("UIStroke")
    outline.Thickness=if large then 1.32 elseif #name==1 then .86 else .58
    outline.Color=l.TextColor3
    outline.Parent=l
    l.Parent=panel
    panel.Parent=p
end
local function seat(me,scene,origin)
    local ch=me.Character
    if not ch or not ch.Parent then return end
    local original=ch.Archivable
    ch.Archivable=true
    local body=ch:Clone()
    ch.Archivable=original
    if not body then return end
    for _,obj in body:GetDescendants() do
        if obj:IsA("LuaSourceContainer") or obj:IsA("Sound") or obj:IsA("Animator") or obj:IsA("Tool") then obj:Destroy()
        elseif obj:IsA("BasePart") then
            obj.CanCollide,obj.CanTouch,obj.CanQuery=false,false,false
            obj.LocalTransparencyModifier=0
            obj.Anchored=obj.Name=="HumanoidRootPart"
        elseif obj:IsA("Motor6D") then
            obj.Transform=CFrame.identity
            if obj.Name:find("Hip") then obj.C0=CFrame.Angles(0,0,0)*obj.C0*CFrame.Angles(1.45,0,0)
            elseif obj.Name:find("Knee") then obj.C0*=CFrame.Angles(-1.4,0,0)
            elseif obj.Name:find("Shoulder") then obj.C0*=CFrame.Angles(1.12,0,0) end
        end
    end
    body.Name=me.DisplayName
    local hum=body:FindFirstChildOfClass("Humanoid")
    if hum then hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None;hum.EvaluateStateMachine=false end
    body:PivotTo(origin*CFrame.new(Vector3.new(-11,3.025,60)*locations.units[me:GetAttribute("PlaceView")]))
    body.Parent=scene
    return body
end
local material={
    ["FFP Cloth"]={"Valance","Awning","Flag","Pennant","Flags","Banner"},
    ["FFP Wood"]={"Post","Pillar","Side rail","Side post","Edge","Corner","Bench legs","Beam","Header","Stem","Countertop","Tripod","Crossbrace","Plank","Sign leg","Post","Stand","Support","Easel","Frame"},
    ["FFP Cardboard"]={"Rib","Trim","Arch","Cabinet","Roof","Liner","Lining","Wall","Display base","Mat","Band","Border","Plinth","Shelf","Back","Cork","Plank","Deck edge"},
    ["FFP Cardboard Smooth"]={"Counter","Casing","Round","Tool","Awning Back","Corner","Brace","Parcel","Side binding","Peg","Stock","Curved lid"},
    ["FFP Paper"]={"Paper","Crosswalk","Walk","Lane","Dash","Station apron","Craft mat","Ticket","Tape","Sign rim","Binding","Ribbon"},
    ["FFP Wax"]={"Pencil seat","Rail","Post cap","Crayon"},
}
local surfaces={}
for variant,names in material do
    local src=game.MaterialService:FindFirstChild(variant)
    if src then for _,name in names do surfaces[name]=src end end
end
local function prepare(scene)
    if scene:GetAttribute("Dressed") then return end
    scene:SetAttribute("Dressed",true)
    for _,part in scene:GetDescendants() do
        local side,c,name=part.Name:match("^(%a+)|(%x+)|(.+)$")
        if c then ink(part,c,name,side=="Back",side=="Title") end
        local key=part.Name:match("^Decal|(%w+)$")
        if key then mount(part,key) end
        if part:IsA("BasePart") and part.Material~=Enum.Material.Neon then
            local skin=if c then game.MaterialService:FindFirstChild("FFP Paper") else surfaces[part.Name]
            if skin then part.Material=skin.BaseMaterial;part.MaterialVariant=skin.Name end
        end
        if part.Name=="Stamp|star" then
            local stamp=Instance.new("SurfaceGui")
            stamp.Face=if part.Parent.Name=="Stock" then Enum.NormalId.Back else Enum.NormalId.Front
            local art=Instance.new("ImageLabel")
            art.BackgroundTransparency=1;art.Size=UDim2.fromScale(1,1)
            art.Image="rbxassetid://120331771075457";art.Parent=stamp
            stamp.Parent=part
        end
        if (part.Name=="Bead" or part.Name=="Round") and part:IsA("BasePart") and part.Material==Enum.Material.Neon then
            local light=Instance.new("PointLight")
            light.Color=Color3.fromRGB(255,173,82)
            light.Range=if part.Name=="Bead" then 40 else 10
            light.Brightness=if part.Name=="Bead" then .57 else .26
            light.Parent=part
        end
    end
end
local view,flight,chair,companions,current
local liners={}
local function tunnel(open)
    for v,old in liners do if v.Parent then v.LocalTransparencyModifier=old end end
    table.clear(liners)
    if not open then return end
    local mountain=workspace.Arena:WaitForChild("Volcano",5)
    if not mountain then return end
    for _,p in mountain:GetChildren() do
        if p.Name=="Arched liner" or p.Name=="Tunnel liner" or p.Name=="Arch backing" then
            liners[p]=p.LocalTransparencyModifier
            p.LocalTransparencyModifier=1
        end
    end
end
local people,waitAt
local function fill(id,t)
    if t<waitAt then return end
    waitAt=t+.25
    local templates=assets:FindFirstChild("Visitors")
    if not templates then return end
    local scale=locations.units[id]
    local base=locations[id]
    local points={{-33,20,143,0},{0,0,0,0},{0,0,0,0},{0,0,0,0},{-5,if id=="Volcano" then -108 elseif id=="Bell" then -75 else -57,8,0},{-39,1,69,0}}
    -- Spectators stay off the waiting circles. Only real visitors count.
    for j,q in {V(-21.56,0,-4),V(21.5,0,1),V(21.5,0,9)} do
        local pt=locations.courts*q
        points[j+1]={pt.X,pt.Z,if j==1 then 128 else -52,0}
    end
    for _,template in templates:GetChildren() do
        local i=tonumber(template.Name)
        if people[i] then continue end
        local v=template:Clone()
        local a=points[i]
        v:ScaleTo(v:GetScale()*scale/2)
        local pose=base*CFrame.new(a[1]*scale,v:GetAttribute("Ground")*scale/2+.05+a[4]*scale,a[2]*scale)*CFrame.Angles(0,math.rad(a[3]),0)
        v:PivotTo(pose)
        local joints={}
        for _,j in v:GetDescendants() do
            if j:IsA("Motor6D") and (j.Name=="Neck" or j.Name:find("Shoulder")) then
                joints[j]=j.C0
            end
        end
        v.Parent=view
        people[i]={body=v,joints=joints,pose=pose,scale=scale,wing=kit.plane(view,if i%2==1 then 2 else 3,2.2*scale)}
        break
    end
end
local function animateGuests(t)
    for i,r in people do
        local a=t*1.9+i
        local lift=.29*math.sin(a)
        r.wing:PivotTo(r.pose*CFrame.new(V(-4.2,3+lift,-1)*r.scale/2)*CFrame.Angles(.22,.22*math.sin(a*.4),.15*math.cos(a)))
        for joint,offset in r.joints do
            if joint.Name=="Neck" then
                joint.C0=offset*CFrame.Angles(.08*math.cos(a*.77),.24*math.sin(a*.52),0)
            else
                local wave=(i==5 or i==1) and joint.Name=="RightShoulder" and (a%15)<4
                local k=if wave then math.sin(math.pi*(a%15)/4) else 0
                joint.C0=offset*CFrame.Angles(.14+lift*.4+1.86*k,0,k*(.54+.21*math.sin(a*7)))
            end
        end
    end
end
function Show.leave()
    current=nil
    flight=nil
    tunnel(false)
    if view then view:Destroy();view=nil end
end
function Show.enter(me,id)
    Show.leave()
    local scene=workspace:WaitForChild("Club"..id,8)
    if not scene or me:GetAttribute("PlaceView")~=id or not me:GetAttribute("ClubVisit") then return end
    prepare(scene)
    tunnel(id=="Volcano")
    current=id
    view=Instance.new("Folder")
    view.Name="Airshow"
    view.Parent=workspace
    flight=kit.flying(locations[id],id,view,me)
    companions={}
    people={};waitAt=0
    chair=nil
end
function Show.step(me,now,dt)
    if not view or not flight then return end
    local id=current
    if not id then return end
    flight(now)
    fill(id,now)
    animateGuests(now)
    for _,p in game.Players:GetPlayers() do
        if p:GetAttribute("PlaceView")==id then
            if not companions[p] then
                local bin=Instance.new("Folder")
                bin.Parent=view
                companions[p]={bin,kit.follow(p,bin,locations.units[id])}
            end
            companions[p][2](now,dt)
        end
    end
    for p,pair in companions do
        if not p.Parent or p:GetAttribute("PlaceView")~=id then
            pair[1]:Destroy();companions[p]=nil
        end
    end
    if me:GetAttribute("Controller")~="Pilot" then
        if not chair then chair=seat(me,view,locations[id]) end
    elseif chair then chair:Destroy();chair=nil end
end
return Show
