-- Studio's combined Update 1 rehearsal. Art has no baked-in names or counts.
local Players=game:GetService("Players")
local Input=game:GetService("UserInputService")
local Gui=game:GetService("GuiService")
local Run=game:GetService("RunService")
local Content=game:GetService("ContentProvider")
local me=Players.LocalPlayer
local root=game.ReplicatedStorage.FlyFightPaper
local rooms=require(root.Trial.RoomBallot)
local art=require(root.Shared.UIAssets)
local ui=require(script.Parent.PaperUI)
local sheet="rbxasset://textures/firstfold_vault_paper/DeskBallot.png"
local crops={
    FFA={36,34,465,500},TDM={530,34,468,500},CONTROL={1032,34,470,500},
    peg={1122,596,87,274},mark={1250,617,231,233},line={160,941,1220,29},
    winner={44,540,1034,382},
}
local modes={FFA="Free-for-all",TDM="Team dogfight",CONTROL="Airspace Control"}
local keys={[Enum.KeyCode.One]=1,[Enum.KeyCode.Two]=2,[Enum.KeyCode.Three]=3}
local Board={}
local function block(parent,class,name,x,y,w,h,z)
    local p=Instance.new(class)
    p.Name=name
    p.BackgroundTransparency=1
    p.BorderSizePixel=0
    p.Size=UDim2.fromOffset(w,h)
    p.AnchorPoint=Vector2.new(.5,.5)
    p.Position=UDim2.fromOffset(x,y)
    p.ZIndex=z or 1
    if class=="TextButton" then p.Text="" p.AutoButtonColor=false end
    p.Parent=parent
    return p
end
local function image(parent,name,key,x,y,w,h,z,angle)
    local p=block(parent,"ImageLabel",name,x,y,w,h,z)
    local rect=crops[key]
    if rect then
        -- The local content pipeline decodes this 1536-wide sheet at 1024.
        local function px(n) return math.round(n*1024/1536) end
        p.ImageRectOffset=Vector2.new(px(rect[1]),px(rect[2]))
        p.ImageRectSize=Vector2.new(px(rect[3]),px(rect[4]))
        p.Image=sheet
    else p.Image=key end
    p.Rotation=angle or 0
    return p
end
local function ink(parent,key,value,x,y,w,h,size,loud)
    local f=if loud then ui.words else ui.ink
    local label=f(parent,key,value,x-w/2,y-h/2,w,h,size)
    label.TextXAlignment=Enum.TextXAlignment.Center
    label.ZIndex=5
    return label
end
local function shadow(parent,key,x,y,w,h)
    local p=image(parent,"Shadow",key,x+5,y+9,w+2,h+2,1)
    p.ImageColor3=Color3.fromRGB(54,31,13)
    p.ImageTransparency=.56
end
local function card(parent,mode,i)
    local group=block(parent,"Frame",mode,(i-2)*514,if i==2 then 184 else 163,0,0,3)
    local button=block(group,"TextButton","Vote"..mode,0,249,460,498,2)
    shadow(button,mode,230,249,460,498)
    -- Leave a separate slot for the map without painting over either plane.
    local top=image(button,"Illustration",mode,230,118,460,236,2)
    local bottom=image(button,"Labels",mode,230,363,460,270,2)
    local full=top.ImageRectSize
    top.ImageRectSize=Vector2.new(full.X,math.round(full.Y*.608))
    bottom.ImageRectOffset+=Vector2.new(0,math.round(full.Y*.456))
    bottom.ImageRectSize=Vector2.new(full.X,full.Y-math.round(full.Y*.456))
    local tag=image(button,"MapPaper",art.ingame.tapeLabel,230,259,398,79,3,-1)
    local room=ink(tag,"Map","",199,39,338,64,50)
    local title=ink(button,"Mode",modes[mode],230,340,387,72,if i==3 then 55 else 60,true)
    title:SetAttribute("Loud",true)
    local count=ink(button,"Votes","",230,428,190,64,51)
    local mark=image(button,"YourVote","mark",388,76,108,108,6,6)
    mark.Visible=false
    local faces={}
    for n=1,3 do
        local border=block(button,"Frame","Voter"..n,75+(n-1)*49,426,63,63,n+2)
        border.BackgroundTransparency=0
        border.BackgroundColor3=Color3.fromRGB(255,247,229)
        Instance.new("UICorner",border).CornerRadius=UDim.new(1,0)
        local face=image(border,"Portrait","",31,31,55,55,1)
        Instance.new("UICorner",face).CornerRadius=UDim.new(1,0)
        border.Visible=false
        faces[n]=face
    end
    image(group,"Clothespin","peg",0,4,45,142,4)
    local tilt=({-2,.6,1.8})[i]
    local function refresh(s,mine)
        local num=s.voteTotals[mode] or 0
        local voters=s.voters and s.voters[mode] or {}
        local shown=math.min(3,#voters)
        local selected=mine==mode
        local tags={}
        if selected then table.insert(tags,me.UserId) end
        for _,id in voters do if id~=me.UserId then table.insert(tags,id) end end
        room.Text=rooms.names[s.rooms[mode]] or ""
        count.Text=tostring(num)..(if num==1 then " vote" else " votes")
        count.Position=UDim2.fromOffset(135+shown*27,397)
        for n,face in faces do
            local id=tags[n]
            face.Parent.Visible=n<=shown and id~=nil
            if id and n<=shown then
                face.Parent.Position=UDim2.fromOffset(148-shown*23+(n-1)*49,426)
                local url="rbxthumb://type=AvatarHeadShot&id="..math.max(1,id).."&w=150&h=150"
                if face.Image~=url then face.Image=url end
            end
        end
        if selected and not mark.Visible and not Gui.ReducedMotionEnabled then
            mark.Size=UDim2.fromOffset(155,155)
            mark:TweenSize(UDim2.fromOffset(108,108),Enum.EasingDirection.Out,Enum.EasingStyle.Back,.23,true)
        end
        mark.Visible=selected
    end
    return {group=group,button=button,refresh=refresh,tilt=tilt,mode=mode}
end
local function makeGui()
    local gui=Instance.new("ScreenGui")
    gui.Name="DeskBallot"
    gui.ScreenInsets=Enum.ScreenInsets.None
    gui.ResetOnSpawn=false
    gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder=7
    gui.Enabled=false
    gui.Parent=me.PlayerGui
    local shade=block(gui,"Frame","Shade",0,0,0,0)
    shade.Size=UDim2.fromScale(1,1)
    shade.Position=UDim2.fromScale(.5,.5)
    shade.BackgroundColor3=Color3.fromRGB(16,24,44)
    local base=block(gui,"Frame","Layout",0,0,0,0,2)
    local scale=Instance.new("UIScale")
    scale.Parent=base
    local rail=block(base,"Frame","Clothesline",0,0,0,0,2)
    local points={{-2900,-68},{-514,163},{0,184},{514,163},{2900,-68}}
    for i=1,4 do
        local a,b=points[i],points[i+1]
        local dx,dy=b[1]-a[1],b[2]-a[2]
        image(rail,"Twine","line",(a[1]+b[1])/2,(a[2]+b[2])/2,
            math.sqrt(dx*dx+dy*dy)+4,15,1,math.deg(math.atan2(dy,dx)))
    end
    local cards={}
    for i,mode in rooms.modes do cards[i]=card(rail,mode,i) end
    local header=block(base,"TextButton","Ticket",0,62,836,114,5)
    image(header,"Tape",art.ingame.tapeLabel,418,57,816,112)
    local caption=ink(header,"Caption","Vote for next round",343,58,571,84,56)
    image(header,"Clock",art.targets["alarm-clock"],645,56,61,61,4)
    local timer=ink(header,"Time","20s",724,57,116,80,54)
    local hide=block(base,"TextButton","Hide",621,55,246,103,6)
    image(hide,"Blue",art.deskMenu.stripBlue,123,52,229,86,1,1)
    ink(hide,"Label","Hide",123,51,198,70,51,true)
    local win=block(base,"Frame","Countdown",0,3,0,0,7)
    shadow(win,"winner",0,211,1150,423)
    image(win,"Banner","winner",0,211,1150,423,2)
    local title=ink(win,"Mode","",0,144,620,113,95,true)
    title:SetAttribute("Loud",true)
    local stamp=block(win,"Frame","Medallion",0,302,0,0,4)
    local pulse=Instance.new("UIScale")
    pulse.Parent=stamp
    local number=ink(stamp,"Number","3",0,0,108,110,100)
    local label=image(win,"Destination",art.ingame.tapeLabel,0,465,566,105,4,1)
    local dest=ink(label,"Map","",283,52,489,83,61)
    local blur=Instance.new("BlurEffect")
    blur.Name="DeskVoteBlur"
    blur.Enabled=false
    blur.Size=7
    blur.Parent=game.Lighting
    return {gui=gui,scale=scale,rail=rail,cards=cards,shade=shade,hide=hide,
        base=base,header=header,caption=caption,timer=timer,win=win,title=title,
        pulse=pulse,number=number,dest=dest,blur=blur}
end
function Board.start(getPlane,action)
    local view=makeGui()
    local snap,phase,autoAt,closing,openAt,blink
    local ready,pending,open=false,false,false
    local waitingFor,untilAt
    local function arm(value)
        ready=value
        root:SetAttribute("DeskReady",value or nil)
    end
    local function drop(show)
        autoAt=nil
        if open==show then return end
        open=show
        if open then openAt=os.clock() closing=nil
        else closing=os.clock() end
    end
    local function blocked()
        return root:GetAttribute("OverlayOpen") or root:GetAttribute("WinnersMoment")
            or root:GetAttribute("Cutscene") or root:GetAttribute("RoomTrip")
            or not me:GetAttribute("InMatch")
    end
    local function clear()
        pending=false
        root:SetAttribute("BellLaunch",nil)
        arm(false)
        root:SetAttribute("DeskBreak",nil)
        root:SetAttribute("LargeBallot",nil)
        root:SetAttribute("DeskVoteNote",nil)
        view.gui.Enabled=false
        view.blur.Enabled=false
    end
    local function deskAction(name,value)
        if root:GetAttribute("DeskBreak") then
            if name=="launch" and not blocked() and (phase=="VOTE" or phase=="COUNTDOWN") then
                arm(not ready)
            end
            return
        end
        if not root:GetAttribute("RoomTrip") then action(name,value) end
    end
    local function choose(i)
        if phase=="VOTE" and open and not blocked() then
            local mode=view.cards[i].mode
            if me:GetAttribute("Vote")==mode then drop(false)
            else root.RoundAction:FireServer("vote",mode) end
        end
    end
    for i,c in view.cards do
        c.button.Activated:Connect(function() choose(i) end)
    end
    local function fold()
        if phase=="VOTE" then drop(not open) end
    end
    view.hide.Activated:Connect(fold)
    view.header.Activated:Connect(fold)
    Input.InputBegan:Connect(function(input,used)
        if not used and not Input:GetFocusedTextBox() and keys[input.KeyCode] then choose(keys[input.KeyCode]) end
    end)
    local function refresh()
        if not snap or phase~="VOTE" or not snap.rooms then return end
        local mine=me:GetAttribute("Vote")
        for _,c in view.cards do c.refresh(snap,mine) end
        root:SetAttribute("DeskVoteNote",if mine then "Your vote: "..modes[mine] else nil)
    end
    me:GetAttributeChangedSignal("Vote"):Connect(function()
        if phase=="VOTE" and me:GetAttribute("Vote") then
            autoAt=os.clock()+.78
            refresh()
        end
    end)
    me:GetAttributeChangedSignal("InMatch"):Connect(function()
        if not me:GetAttribute("InMatch") then phase=nil clear() end
    end)
    root:GetAttributeChangedSignal("OverlayOpen"):Connect(function()
        if root:GetAttribute("OverlayOpen") then
            pending=false
            root:SetAttribute("BellLaunch",nil)
            arm(false)
            if phase=="VOTE" then drop(false) end
        end
    end)
    root.RoundView.OnClientEvent:Connect(function(s)
        if not me:GetAttribute("InMatch") then return end
        snap=s
        if phase~=s.phase then
            local prior=phase
            phase=s.phase
            if phase=="VOTE" then
                clear()
                root:SetAttribute("DeskBreak",true)
                open=false
                drop(true)
            elseif phase=="COUNTDOWN" then
                drop(false)
                root:SetAttribute("DeskBreak",true)
                root:SetAttribute("DeskVoteNote","Ready to launch at the bell?")
                blink=os.clock()
            elseif phase=="ACTIVE" then
                local launch=ready and (prior=="COUNTDOWN" or prior=="READY")
                clear()
                pending=launch
                root:SetAttribute("BellLaunch",launch or nil)
                waitingFor,untilAt=os.clock()+.12,os.clock()+14
            elseif phase~="READY" then
                clear()
            end
        end
        if phase=="VOTE" then
            refresh()
            view.timer.Text=math.clamp(math.ceil(s.phaseEndsAt-s.serverTime),0,20).."s"
        elseif phase=="COUNTDOWN" and not s.travel then
            view.title.Text=modes[root:GetAttribute("DevMode") or s.nextMode] or "Next round"
            view.dest.Text=rooms.names[s.nextRoom] or ""
            local digit=tostring(s.bell or 3)
            if digit~=view.number.Text then blink=os.clock() end
            view.number.Text=digit
        end
    end)
    local function render()
        local now=os.clock()
        if pending and now>=waitingFor then
            if now>=untilAt or root:GetAttribute("OverlayOpen") then pending=false root:SetAttribute("BellLaunch",nil)
            elseif not blocked() then
                local p=getPlane()
                if p and p.Parent and p:GetAttribute("State")=="DESK" and not p:GetAttribute("ServiceBusy") then
                    pending=false
                    action("launch")
                    task.delay(1.8,function()
                        if not pending then root:SetAttribute("BellLaunch",nil) end
                    end)
                end
            end
        end
        local vote=phase=="VOTE"
        local counting=phase=="COUNTDOWN" and not snap.travel
        if not (vote or counting) or blocked() then
            view.gui.Enabled=false
            view.blur.Enabled=false
            if root:GetAttribute("LargeBallot") then root:SetAttribute("LargeBallot",nil) end
            return
        end
        if autoAt and now>=autoAt then drop(false) end
        local phone=ui.isPhone()
        local size=workspace.CurrentCamera.ViewportSize
        local factor=if phone then math.min(size.X/1860,size.Y/960) else math.min(size.X/2490,size.Y/1200)
        local reduced=Gui.ReducedMotionEnabled
        view.scale.Scale=factor
        -- Keep the whole voting line clear of the photo and stats at 16:9.
        local center=size.X*.5
        if not phone and vote and (open or closing and now-closing<.37) then
            local left=28+625*math.min(size.X/1920,(size.Y-12)/1068)
            center=math.max(center,left+765*factor)
            center=math.min(center,size.X-778*factor)
        end
        view.base.Position=UDim2.fromOffset(center,4)
        view.gui.Enabled=true
        view.header.Visible=vote
        view.caption.Text=if open then "Vote for next round" elseif me:GetAttribute("Vote") then "Change vote" else "Vote now"
        view.hide.Visible=vote and open
        view.win.Visible=counting
        local age=now-(openAt or now)
        local leaving=if reduced or not closing then 1 else math.clamp((now-closing)/.37,0,1)
        local shown=if open then 1 else 1-leaving
        view.shade.Visible=phone and vote and open
        local large=phone and vote and open
        if root:GetAttribute("LargeBallot")~=large then root:SetAttribute("LargeBallot",large) end
        view.shade.BackgroundTransparency=.67
        view.blur.Enabled=phone and vote and open and not reduced
        view.rail.Visible=shown>0
        if shown>0 then
            local y=if open then 0 else -780*leaving^2
            if open and not reduced and age<.72 then
                local t=math.min(1,age/.72)-1
                y=780*(2.34*t^3+1.34*t^2)
            end
            view.rail.Position=UDim2.fromOffset(0,y)
            for i,c in view.cards do
                local t=math.max(0,age-.19-.045*i)
                local swing=if reduced or t>1.6 then 0 else (if i==2 then -1 else 1)*9*math.sin(13*t)*math.exp(-3.5*t)
                c.group.Rotation=c.tilt+swing
            end
        end
        if counting then
            local t=math.min(1,(now-blink)/.32)
            view.number.Rotation=-4
            view.pulse.Scale=if reduced then 1.84 else 1.84+.18*math.sin(t*math.pi)
            local slide=if reduced or not closing then 1 else math.min(1,(now-closing)/.52)
            view.win.Position=UDim2.fromOffset(0,3-610*(1-slide)^3)
        end
    end
    Run.RenderStepped:Connect(render)
    task.spawn(function() pcall(function() Content:PreloadAsync({sheet}) end) end)
    -- Exercise the same handlers without capturing desktop input in local Studio.
    if Run:IsStudio() and game.PlaceId==0 then
        local probe=Instance.new("BindableFunction")
        probe.Name="Try"
        probe.Parent=view.gui
        probe.OnInvoke=function(which)
            if which=="ready" then deskAction("launch")
            elseif which=="fold" then fold()
            elseif type(which)=="number" and view.cards[which] then choose(which) end
            return phase
        end
    end
    return deskAction
end
return Board
