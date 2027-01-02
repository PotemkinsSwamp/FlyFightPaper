local run=game:GetService("RunService")
if not run:IsStudio() or game.PlaceId~=0 then return end
local me=game.Players.LocalPlayer
local club=game.ReplicatedStorage:WaitForChild("FlightClub")
local remote=club:WaitForChild("Tour")
local spots=require(club.Locations)
while not me:GetAttribute("WalkthroughReady") do task.wait(.1) end
local show=require(club.Show)
local input=game:GetService("UserInputService")
local screen=Instance.new("ScreenGui")
screen.Name="FlightClubPreview";screen.ResetOnSpawn=false
screen.DisplayOrder=490
screen.Parent=me:WaitForChild("PlayerGui")
local row=Instance.new("Frame")
row.Name="Destinations";row.AnchorPoint=Vector2.new(.5,0)
row.Position=UDim2.new(.5,0,0,6)
row.Size=UDim2.fromOffset(922,52)
row.BackgroundTransparency=1;row.Parent=screen
local scale=Instance.new("UIScale")
scale.Parent=row
local buttons={}
local blue=Color3.fromRGB(30,59,91)
local yellow=Color3.fromRGB(255,210,61)
local cream=Color3.fromRGB(255,249,223)
local font=Font.new("rbxasset://fonts/families/Kalam.json",Enum.FontWeight.Bold)
local label=Instance.new("TextLabel")
local function labelStyle(b)
    b.BackgroundColor3=blue;b.TextColor3=cream;b.FontFace=font;b.TextSize=22
    local corner=Instance.new("UICorner")
    corner.CornerRadius=UDim.new(0,8);corner.Parent=b
    local line=Instance.new("UIStroke")
    line.Color=Color3.fromRGB(23,31,48);line.Thickness=2
    line.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;line.Parent=b
end
local function update()
    local key=me:GetAttribute("PlaceView")
    local auto=me:GetAttribute("Controller")~="Pilot"
    for name,b in buttons do
        local on=name==key or (name=="Auto" and auto)
        b.Paper.Image=if on then "rbxassetid://107829360251744" else "rbxassetid://101822327681119"
        b.Title.TextColor3=if on then blue else cream
        b.Title.UIStroke.Color=if on then cream else blue
        b.TextColor3=if on then blue else cream
    end
    local tier=me:GetAttribute("RatingTier") or 1
    buttons.Skill.Text=({"Rookie","Regular","Veteran","Ace"})[tier]
    buttons.Auto.Text=if me:GetAttribute("Landing") then "Landing" elseif auto then "Recall" else "Autopilot"
    buttons.Plane.Text=if auto then "Locked" else "Plane"
    label.Visible=auto
    label.Text=string.format("%s  (Auto)    /    Bot folds  %d    /    Your folds  %d",me.DisplayName,me:GetAttribute("DemoBotFolds") or 0,me:GetAttribute("DemoPilotFolds") or 0)
end
local visible=true
local leaving=false
local function leave()
    if leaving then return end
    leaving=true
    me:SetAttribute("ClubWalking",false)
    show.leave()
    remote:FireServer("Leave")
end
-- Let the local character release its own seat before the server relocates it.
local movingSeat=false
local function travel(key)
    if movingSeat then return end
    local ch=me.Character
    local h=ch and ch:FindFirstChildOfClass("Humanoid")
    if h and h.Sit and (spots.plaza[key] or typeof(spots[key])=="CFrame") then
        movingSeat=true
        h.Sit=false
        h.Jump=true
        h:ChangeState(Enum.HumanoidStateType.Jumping)
        task.wait(.24)
        movingSeat=false
        if leaving or ch~=me.Character then return end
    end
    remote:FireServer(key)
end
local function activate(key)
    if key=="Original" then leave();return end
    if key=="Hide" then
        visible=not visible
        for name,b in buttons do b.Visible=visible or name=="Hide" end
        buttons.Hide.Text=if visible then "Hide" else "Show"
        if visible then update() end
        return
    end
    travel(key)
end
local x=0
for _,item in {{"Desk","1  Desk",107},{"Bell","2  Bell tower",154},{"Volcano","3  Volcano",141},{"Plane","Plane",91},{"Skill","Regular",104},{"Auto","Autopilot",118},{"Original","Game",86},{"Hide","Hide",72}} do
    local b=Instance.new("TextButton")
    b.Name,b.Text=item[1],item[2];labelStyle(b)
    b.Position=UDim2.fromOffset(x,0);b.Size=UDim2.fromOffset(item[3],48)
    b.Parent=row;buttons[item[1]]=b
    b.Activated:Connect(function() activate(item[1]) end)
    b.BackgroundTransparency=1
    local paper=Instance.new("ImageLabel")
    paper.Name="Paper";paper.BackgroundTransparency=1;paper.Size=UDim2.fromScale(1,1)
    paper.ZIndex=1;paper.Image="rbxassetid://101822327681119";paper.Parent=b
    local title=Instance.new("TextLabel")
    title.Name="Title";title.BackgroundTransparency=1;title.FontFace=font
    title.ZIndex=2;title.Size=UDim2.fromScale(.87,.89);title.Position=UDim2.fromScale(.065,.11)
    title.Text=b.Text;title.TextColor3=cream;title.TextSize=20;title.Parent=b
    b.TextTransparency=1
    b:GetPropertyChangedSignal("Text"):Connect(function() title.Text=b.Text end)
    local stroke=b:FindFirstChildOfClass("UIStroke")
    if stroke then stroke:Destroy() end
    local outline=Instance.new("UIStroke");outline.Color=Color3.fromRGB(27,26,29);outline.Thickness=1.55;outline.Parent=title
    x+=item[3]+7
end
labelStyle(label);label.Position=UDim2.fromOffset(130,56);label.Size=UDim2.fromOffset(569,42);label.TextScaled=true;label.Parent=row
local routes={One="Desk",Two="Bell",Three="Volcano",P="Plane",K="Skill",T="Auto",H="Hide"}
input.InputBegan:Connect(function(k,used)
    if not screen.Enabled or used or input:GetFocusedTextBox() then return end
    local key=routes[k.KeyCode.Name]
    if key then activate(key) end
end)
local function size()
    scale.Scale=math.min(1,(workspace.CurrentCamera.ViewportSize.X-38)/922)
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(size)
size()
for _,att in {"RatingTier","DemoBotFolds","Controller","Landing","PlaceView"} do
    me:GetAttributeChangedSignal(att):Connect(update)
end

local counter=0
local function arrive()
    local id=me:GetAttribute("PlaceView")
    if not id or leaving or not me:GetAttribute("ClubVisit") then return end
    counter+=1
    local current=counter
    task.wait(.1)
    if current~=counter then return end
    show.enter(me,id)
    update()
    task.defer(function()
        local ch=me.Character or me.CharacterAdded:Wait()
        local root=ch:WaitForChild("HumanoidRootPart",8)
        if not root or current~=counter then return end
        local cam=workspace.CurrentCamera
        cam.FieldOfView=72
        cam.CameraType=Enum.CameraType.Custom
        cam.CameraSubject=ch:FindFirstChildOfClass("Humanoid")
        local dist=spots.units[id]*(if id=="Desk" then 35 else 40)
        me.CameraMaxZoomDistance=dist;me.CameraMinZoomDistance=dist
        for j=1,9 do
            run.RenderStepped:Wait()
            if current~=counter then return end
            cam.CFrame=CFrame.lookAt(root.Position+spots[id]:VectorToWorldSpace(Vector3.new(0,spots.units[id]*8.5,dist-1)),root.Position+spots[id]:VectorToWorldSpace(Vector3.new(0,4,-18)))
        end
        me.CameraMinZoomDistance=3;me.CameraMaxZoomDistance=140
    end)
end
local tour=Instance.new("TextButton")
local hud=Instance.new("ScreenGui")
hud.ResetOnSpawn=false;hud.Name="ClubEntry";hud.DisplayOrder=488;hud.Parent=me.PlayerGui
labelStyle(tour);tour.Text="Flight Club";tour.AnchorPoint=Vector2.new(1,1)
tour.Size=UDim2.fromOffset(155,48);tour.Position=UDim2.new(1,-24,1,-63);tour.Visible=false;tour.Parent=hud
local directory=Instance.new("Frame")
directory.Name="Shortcuts"
directory.Size=UDim2.fromOffset(188,474)
directory.Position=UDim2.new(0,12,.5,18)
directory.AnchorPoint=Vector2.new(0,.5)
directory.BackgroundTransparency=1;directory.Parent=screen
local linkScale=Instance.new("UIScale")
linkScale.Parent=directory
local function refit()
    linkScale.Scale=math.clamp((workspace.CurrentCamera.ViewportSize.Y-152)/474,.51,1.18)
end
refit()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(refit)
local function link(name,id,n,col,open)
    local btn=Instance.new("ImageButton")
    btn.Image="rbxassetid://"..col
    btn.BackgroundTransparency=1
    btn.Size=UDim2.fromOffset(186,51)
    btn.Position=UDim2.fromOffset(0,n*58)
    btn.Name=name
    btn.Rotation=if n%2==0 then -1 else 1
    btn.Parent=directory
    local icon=Instance.new("ImageLabel")
    icon.BackgroundTransparency=1
    icon.Size=UDim2.fromOffset(36,36);icon.Position=UDim2.fromOffset(19,8)
    icon.Image="rbxassetid://"..id;icon.ScaleType=Enum.ScaleType.Fit;icon.Parent=btn
    local words=Instance.new("TextLabel")
    words.FontFace=font;words.TextColor3=Color3.fromRGB(36,23,16)
    words.TextSize=25;words.Text=name
    words.BackgroundTransparency=1
    words.Position=UDim2.fromOffset(51,4);words.Size=UDim2.fromOffset(119,47)
    words.Parent=btn
    local stroke=Instance.new("UIStroke");stroke.Color=cream;stroke.Thickness=1.9;stroke.Parent=words
    btn.Activated:Connect(function()
        if open=="Play" then
            leave()
            task.delay(.4,function()game.ReplicatedStorage.FlyFightPaper.RoundAction:FireServer("join")end)
        else
            travel(name)
        end
    end)
end
link("Shop",86378458829477,0,81270758839816)
link("Duels",118655728797714,1,84891639571797)
link("Hangar",71820830658282,2,127387145271610)
link("Training",118655728797714,3,102293582971435)
link("Rewards",87776816300043,4,127387145271610)
link("Missions",120331771075457,5,102293582971435)
link("Overlook",118655728797714,6,127387145271610)
link("Play",118655728797714,7,81270758839816,"Play")
-- Only choosing a lesson ends the visit. Back just closes the existing board.
local training=me.PlayerGui:WaitForChild("TrainingBoard")
local cover=training:WaitForChild("Cover")
local function openTraining()
    if leaving or cover.Visible then return end
    require(me.PlayerScripts.FlyFightPaper.Tutorial).choose(leave)
end
local function stop()
    local stopName=me:GetAttribute("LastStop")
    local id=me:GetAttribute("PlaceView")
    local flipped=stopName=="Missions" or stopName=="Rewards"
    local dir=spots[id].LookVector*(if flipped then -1 else 1)
    if spots.plaza[stopName] then
        dir=(spots[id]*CFrame.Angles(0,math.rad(spots.plaza[stopName][3]),0)).LookVector
    end
    local cam=workspace.CurrentCamera
    me.CameraMaxZoomDistance=16*spots.units[id]
    for i=1,7 do
        run.RenderStepped:Wait()
        if not me.Character then return end
        local at=me.Character:GetPivot().Position
        cam.CFrame=CFrame.lookAt(at+(-dir*11.5+Vector3.new(0,5,0))*spots.units[id],at+(dir*6+Vector3.new(0,1.5,0))*spots.units[id])
    end
    if stopName=="Training" then openTraining();return end
    if stopName=="Duels" and not leaving then
        require(me.PlayerScripts.FlyFightPaper.DuelMenu).open()
        return
    end
    local page=({Shop="shop",Hangar="hangar",Missions="missions",Rewards="playtime"})[stopName]
    if page and not leaving then require(me.PlayerScripts.FlyFightPaper.MenuController).show(page,page=="missions" or page=="playtime") end
end
me:GetAttributeChangedSignal("NewStop"):Connect(stop)
local prompt,lookingThroughScope=require(club.Stations).bind(me,screen,openTraining)
local function enter()
    if me:GetAttribute("InMatch") then return end
    leaving=false
    me:SetAttribute("ClubWalking",true)
    remote:FireServer(me:GetAttribute("PlaceView") or "Volcano")
end
tour.Activated:Connect(enter)
me:GetAttributeChangedSignal("Arrival"):Connect(arrive)
local suppressed={}
local last=0
local walkZoom=false
me:GetAttributeChangedSignal("Arrival"):Connect(function() walkZoom=false end)
screen.Enabled=false
local function restore()
    for gui in suppressed do if gui.Parent then gui.Enabled=true end end
    table.clear(suppressed)
end
local function tick(dt)
    local match=me:GetAttribute("InMatch")
    if not leaving and match then leave() end
    local home=me:GetAttribute("ClubScreen")=="home" and not match
    if not leaving and game.ReplicatedStorage.FlyFightPaper:GetAttribute("Duel") then leave() end
    if not leaving and home and me.PlayerGui:FindFirstChild("DuelMenu") then
        screen.Enabled=false
        return
    end
    local on=not leaving and home
    tour.Visible=leaving and home
    screen.Enabled=on and not cover.Visible
    directory.Visible=on and visible
    if not on then restore();return end
    for _,gui in me.PlayerGui:GetChildren() do
        -- PaperUI waits for the invisible Warm layer to draw each missing picture.
        if gui:IsA("ScreenGui") and gui.Enabled and gui~=screen and gui~=hud and gui~=training
            and gui.Name~="Warm" and gui.Name~="TouchGui" and gui.Name~="Chat" then
            suppressed[gui]=true;gui.Enabled=false
        end
    end
    local id=me:GetAttribute("PlaceView")
    if id and me.Character and me:GetAttribute("ClubVisit") then
        -- The underlying game may reclaim the camera after a trip or a cutscene.
        -- Only the walker owns it here. Never interfere with a menu or a telescope.
        local cam=workspace.CurrentCamera
        if not lookingThroughScope() and cam.CameraType~=Enum.CameraType.Custom then
            local pilot=me.Character:FindFirstChildOfClass("Humanoid")
            if pilot then
                cam.CameraSubject=pilot
                cam.CameraType=Enum.CameraType.Custom
            end
        end
        show.step(me,workspace:GetServerTimeNow(),dt)
        do
            local h=me.Character:FindFirstChildOfClass("Humanoid")
            if h and (h.Sit or h.MoveDirection.Magnitude>.1) then walkZoom=true end
            if h and me:GetAttribute("CourtSpot") then walkZoom=true end
            if walkZoom and h and me.CameraMinZoomDistance<4 then
                -- Bring the entry panorama in to walking distance before a stall fills the view.
                local zoom=me.CameraMaxZoomDistance
                local limit=spots.units[id]*(if h.Sit then 10.5 elseif me:GetAttribute("CourtSpot") then 11.5 else 20)
                if zoom>limit then me.CameraMaxZoomDistance=math.max(limit,math.min(zoom,68)-65*dt)
                elseif zoom<limit and not h.Sit then me.CameraMaxZoomDistance=limit end
            end
        end
        if not visible then label.Visible=false end
        if os.clock()-last>.1 then
            last=os.clock()
            prompt(spots[id]:PointToObjectSpace(me.Character:GetPivot().Position)/spots.units[id],id,visible)
        end
    end
end
run:BindToRenderStep("Walkabout",Enum.RenderPriority.Last.Value+9,tick)
enter()
