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
    local group=block(parent,"Frame",mode,(i-2)*500,if i==2 then 183 else 151,0,0,3)
    local button=block(group,"TextButton","Vote"..mode,0,270,450,540,2)
    -- The existing crayon drawing and gold strip stay together at their
    -- native proportions. Extend only the blank voter margin below them.
    shadow(button,mode,225,270,450,540)
    local top=image(button,"Illustration",mode,225,194,450,388,2)
    local bottom=image(button,"Labels",mode,225,464,450,152,2)
    local full=top.ImageRectSize
    local cut=math.round(full.Y*.806)
    top.ImageRectSize=Vector2.new(full.X,cut)
    bottom.ImageRectOffset+=Vector2.new(0,cut)
    bottom.ImageRectSize=Vector2.new(full.X,full.Y-cut)
    local tag=block(button,"Frame","MapPaper",225,330,344,72,3)
    local room=ink(tag,"Map","",172,36,330,65,61,true)
    ui.loud(room)
    ui.fitWords(room,321)
    local title=ink(button,"Mode",modes[mode],225,404,352,62,52)
    ui.fitWords(title,344)
    local count=ink(button,"Votes","",225,465,180,55,44)
    local mark=image(button,"YourVote","mark",375,83,111,111,7,8)
    mark.Visible=false
    local faces={}
    for n=1,3 do
        local border=block(button,"Frame","Voter"..n,0,464,56,56,3+n)
        border.BackgroundTransparency=0
        border.BackgroundColor3=Color3.fromRGB(255,250,235)
        Instance.new("UICorner",border).CornerRadius=UDim.new(1,0)
        local edge=Instance.new("UIStroke",border)
        edge.Color=Color3.fromRGB(97,71,46)
        edge.Thickness=2
        local face=image(border,"Portrait","",28,28,50,50,1)
        Instance.new("UICorner",face).CornerRadius=UDim.new(1,0)
        border.Visible=false
        faces[n]=face
    end
    -- Let the paper swing about the wire, never the center of the drawing.
    image(group,"Clothespin","peg",0,3,50,156,4)
    local tilt=({-2.6,.9,2.4})[i]
    local function refresh(s,mine)
        local num=s.voteTotals[mode] or 0
        local voters=s.voters and s.voters[mode] or {}
        local selected=mine==mode
        local tags={}
        if selected then table.insert(tags,me.UserId) end
        for _,id in voters do
            if id~=me.UserId and #tags<3 then table.insert(tags,id) end
        end
        local shown=#tags
        room.Text=rooms.names[s.rooms[mode]] or ""
        count.Text=tostring(num)..(if num==1 then " vote" else " votes")
        local offset=if shown>0 then 40+(shown-1)*21 else 0
        count.Position=UDim2.fromOffset(135+offset,437)
        for n,face in faces do
            local id=tags[n]
            face.Parent.Visible=id~=nil
            if id then
                face.Parent.Position=UDim2.fromOffset(143-(shown-1)*21+(n-1)*42,464)
                local url="rbxthumb://type=AvatarHeadShot&id="..math.max(1,id).."&w=150&h=150"
                if face.Image~=url then face.Image=url end
            end
        end
        if selected and not mark.Visible and not Gui.ReducedMotionEnabled then
            mark.Size=UDim2.fromOffset(166,166)
            mark:TweenSize(UDim2.fromOffset(111,111),Enum.EasingDirection.Out,Enum.EasingStyle.Back,.23,true)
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
    local points={{-3000,62},{-1000,115},{-500,151},{0,183},{500,151},{1000,115},{3000,62}}
    for i=1,#points-1 do
        local a,b=points[i],points[i+1]
        local dx,dy=b[1]-a[1],b[2]-a[2]
        local length=math.sqrt(dx*dx+dy*dy)
        local pieces=math.ceil(length/820)
        for j=1,pieces do
            local t=(j-.5)/pieces
            image(rail,"Twine","line",a[1]+dx*t,a[2]+dy*t,length/pieces+5,18,1,math.deg(math.atan2(dy,dx)))
        end
    end
    local cards={}
    for i,mode in rooms.modes do cards[i]=card(rail,mode,i) end

    -- Pin the clock to the same ticket in both states. Closing the line
    -- leaves a receipt for the vote, with a direct way to change it.
    local header=block(base,"TextButton","Ticket",0,61,820,128,5)
    local paper=image(header,"Paper",art.deskMenu.stripYellow,296,59,588,115,1,-1)
    image(header,"Pin",art.hud.pinRed,35,35,45,45,4)
    local caption=ink(header,"Caption","Next round",300,59,500,90,70,true)
    ui.loud(caption)
    ui.fitWords(caption,475)
    image(header,"ClockPaper",art.hangar.card,700,59,228,112,2,2)
    image(header,"Clock",art.targets["alarm-clock"],644,58,76,76,4,-9)
    local timer=ink(header,"Time","20s",740,58,110,80,62)
    local hide=block(base,"TextButton","Hide",643,54,226,124,6)
    image(hide,"Blue",art.deskMenu.stripBlue,113,60,207,82,1,1)
    ui.loud(ink(hide,"Label","Hide",113,60,176,69,53,true))

    local receipt=block(base,"Frame","Receipt",0,185,0,0,4)
    image(receipt,"Paper",art.hangar.card,0,0,644,171,1,1)
    image(receipt,"Tick","mark",-240,-1,85,85,2,-8)
    local picked=ink(receipt,"Choice","",16,-30,413,66,54,true)
    ui.loud(picked)
    local rule=ink(receipt,"Mode","",16,29,413,58,46)
    local queue=block(gui,"TextButton","Ready",0,0,470,136,5)
    local buttonScale=Instance.new("UIScale",queue)
    local backing=image(queue,"Paper",art.deskMenu.stripGreen,235,68,449,116,1,-1)
    local queueText=ink(queue,"Action","Ready",235,68,380,93,65,true)
    ui.loud(queueText)
    local win=block(base,"Frame","Countdown",0,3,0,0,7)
    shadow(win,"winner",0,223,1190,440)
    image(win,"Banner","winner",0,223,1190,440,2)
    local dest=ink(win,"Map","",0,105,584,100,84,true)
    ui.loud(dest)
    ui.fitWords(dest,551)
    local title=ink(win,"Mode","",0,185,560,69,57)
    local stamp=block(win,"Frame","Medallion",0,315,0,0,4)
    local pulse=Instance.new("UIScale",stamp)
    local number=ink(stamp,"Number","3",0,0,108,110,100)
    local blur=Instance.new("BlurEffect")
    blur.Name="DeskVoteBlur"
    blur.Enabled=false
    blur.Size=6
    blur.Parent=game.Lighting
    return {gui=gui,scale=scale,rail=rail,cards=cards,shade=shade,hide=hide,
        base=base,header=header,caption=caption,timer=timer,win=win,title=title,
        receipt=receipt,picked=picked,rule=rule,queue=queue,buttonScale=buttonScale,
        backing=backing,queueText=queueText,paper=paper,
        pulse=pulse,number=number,dest=dest,blur=blur}
end
function Board.start(getPlane,action)
    local view=makeGui()
    local snap,phase,autoAt,closing,openAt,blink
    local ready,pending,open=false,false,false
    local firstDrop=false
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
        return root:GetAttribute("PitStopOpen") or root:GetAttribute("OverlayOpen") or root:GetAttribute("WinnersMoment")
            or root:GetAttribute("Cutscene") or root:GetAttribute("RoomTrip")
            or not me:GetAttribute("InMatch")
    end
    local function clear()
        pending=false
        firstDrop=false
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
            if name=="launch" and not blocked() and (phase=="VOTE" or phase=="COUNTDOWN" and not snap.travel) then
                arm(not ready)
            end
            return
        end
        if not root:GetAttribute("RoomTrip") then action(name,value) end
    end
    view.queue.Activated:Connect(function() deskAction("launch") end)
    local function choose(i)
        if phase=="VOTE" and open and not blocked() and (Gui.ReducedMotionEnabled or os.clock()-openAt>.22) then
            local mode=view.cards[i].mode
            if me:GetAttribute("Vote")==mode then drop(false)
            else root.RoundAction:FireServer("vote",mode) end
        end
    end
    for i,c in view.cards do
        c.button.Activated:Connect(function() choose(i) end)
    end
    local function fold()
        if phase=="VOTE" and not blocked() then drop(not open) end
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
        view.picked.Text=rooms.names[snap.rooms[mine]] or ""
        view.rule.Text=modes[mine] or ""
        root:SetAttribute("DeskVoteNote",if mine then "Your vote: "..modes[mine] else nil)
    end
    me:GetAttributeChangedSignal("Vote"):Connect(function()
        if phase=="VOTE" and me:GetAttribute("Vote") then
            autoAt=os.clock()+1.04
            refresh()
        end
    end)
    me:GetAttributeChangedSignal("InMatch"):Connect(function()
        if not me:GetAttribute("InMatch") then phase=nil clear() end
    end)
    local function coverDesk()
        if root:GetAttribute("OverlayOpen") or root:GetAttribute("PitStopOpen") then
            pending=false
            root:SetAttribute("BellLaunch",nil)
            arm(false)
            if phase=="VOTE" then drop(false) end
        end
    end
    root:GetAttributeChangedSignal("OverlayOpen"):Connect(coverDesk)
    root:GetAttributeChangedSignal("PitStopOpen"):Connect(coverDesk)
    root.RoundView.OnClientEvent:Connect(function(s)
        if not me:GetAttribute("InMatch") then return end
        snap=s
        if phase~=s.phase then
            local prior=phase
            phase=s.phase
            if phase=="VOTE" then
                clear()
                closing=nil
                root:SetAttribute("DeskBreak",true)
                open=false
                -- The report can still own the screen when the vote arrives.
                -- Start the rope animation on the first visible frame.
                firstDrop=true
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
        if vote and firstDrop then
            firstDrop=false
            drop(true)
        elseif autoAt and now>=autoAt then drop(false) end
        local phone=ui.isPhone()
        local size=view.gui.AbsoluteSize
        local factor=if phone then math.min(size.X/1960,size.Y/1120) else math.min(size.X/2310,size.Y/1240)
        local reduced=Gui.ReducedMotionEnabled
        view.scale.Scale=factor
        view.base.Position=UDim2.fromOffset(size.X*.5,phone and 6 or 9)
        view.gui.Enabled=true
        -- The same hit area stays in reach when a vote retracts or changes.
        local selected=me:GetAttribute("Vote")
        view.header.Visible=vote
        view.caption.Text=if open then "Vote for next round" elseif selected then "Change vote" else "Vote now"
        view.paper.Image=if open then art.deskMenu.stripYellow else art.deskMenu.stripBlue
        view.hide.Visible=vote and open
        view.win.Visible=counting
        view.queue.Visible=vote or counting
        local k=if phone then math.min(size.X/1550,size.Y/964) else math.min(size.X/1920,size.Y/1130)
        view.buttonScale.Scale=k
        view.queue.Position=UDim2.fromOffset(size.X*.5,size.Y-82*k-6)
        view.backing.Image=if ready then art.deskMenu.stripRed else art.deskMenu.stripGreen
        view.queueText.Text=if ready then "Cancel launch" else "Ready to fly"
        local age=now-(openAt or now)
        local leaving=if reduced or not closing then 1 else math.clamp((now-closing)/.32,0,1)
        local shown=if open then 1 else 1-leaving
        view.receipt.Visible=vote and shown==0 and selected~=nil
        view.shade.Visible=vote and open
        local large=phone and vote and open
        if root:GetAttribute("LargeBallot")~=large then root:SetAttribute("LargeBallot",large) end
        view.shade.BackgroundTransparency=if phone then .71 else .82
        view.blur.Enabled=vote and open and not reduced
        view.rail.Visible=shown>0
        if shown>0 then
            local y=if open then 0 else -790*leaving^2
            if open and not reduced and age<.6 then
                local t=math.min(1,age/.6)-1
                y=790*(2.27*t^3+1.27*t^2)
            end
            view.rail.Position=UDim2.fromOffset(0,y)
            for i,c in view.cards do
                local t=math.max(0,age-.12-.05*i)
                local swing=if reduced or t>1.6 then 0 else (if i==2 then -1 else 1)*7*math.sin(14*t)*math.exp(-3.7*t)
                c.group.Rotation=c.tilt+swing
            end
        end
        if counting then
            local t=math.min(1,(now-blink)/.32)
            view.number.Rotation=-4
            view.pulse.Scale=if reduced then 1.72 else 1.72+.22*math.sin(t*math.pi)
            local slide=if reduced or not closing then 1 else math.clamp((now-closing-.19)/.35,0,1)
            view.win.Position=UDim2.fromOffset(0,3-540*(1-slide)^3)
        end
    end
    Run.RenderStepped:Connect(render)
    task.spawn(function() pcall(function() Content:PreloadAsync({sheet,art.hangar.card,art.deskMenu.stripBlue,art.deskMenu.stripGreen,art.deskMenu.stripRed,art.deskMenu.stripYellow,art.hud.pinRed,art.targets["alarm-clock"]}) end) end)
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
