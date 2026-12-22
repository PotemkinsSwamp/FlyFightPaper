-- A fixed left page and a collection leaf sized to the screen.
local root=game.ReplicatedStorage.FlyFightPaper
local UI=require(script.Parent.PaperUI)
local Art=require(root.Shared.UIAssets)
local Book=require(root.Trial.PilotCollection)
local Card=require(script.Parent.PilotCard)
local Titles=require(root.Trial.PassTitles)
local Awards=require(root.Trial.Achievements)
local Input=game:GetService("UserInputService")
local player=game.Players.LocalPlayer
local frame,image,ink=Card.frame,Card.image,Card.ink
local path=Card.path
local blue=Color3.fromRGB(28,49,85)
local green=Color3.fromRGB(12,113,75)
local red=Color3.fromRGB(145,41,25)
local Album={}

local function button(parent,id,x,y,w,h,fn)
    local b=Instance.new("TextButton")
    b.Name=id
    b.Text=""
    b.BackgroundTransparency=1
    b.Position=UDim2.fromOffset(x,y)
    b.Size=UDim2.fromOffset(w,h)
    b.Parent=parent
    if id=="EditPilotCard" or id=="EditPilotTitle" then b.ZIndex=3 end
    b.Activated:Connect(fn)
    return b
end
local function description(state)
    local p=Card.pilot(player.UserId,player.DisplayName,state.level,state.prestige)
    p.choice=state.album
    p.title=Awards.title(state.wornTitle)
    return p
end

local Scenes=require(script.Parent.PilotScenes)
local Tween=game:GetService("TweenService")
local function sheet(p,kind,w,h)
    return Card.paper(p,"Paper",kind,0,0,w,h)
end
local function action(p,id,text,x,y,w,h,callback)
    local bt=button(p,id,x,y,w,h,callback)
    sheet(bt,"strip",w,h)
    ink(bt,"Caption",text,10,4,w-20,h-8,h*.74,blue)
    return bt
end
local function flip(page,direction)
    if game:GetService("GuiService").ReducedMotionEnabled then return end
    local pageX=direction==1 and 1746 or 1016
    local leaf=frame(page,"Leaf",pageX,149,730,743)
    leaf.ZIndex=8
    leaf.ClipsDescendants=true
    leaf.AnchorPoint=Vector2.new(direction==1 and 1 or 0,0)
    local paper=Card.paper(leaf,"Turn","mount",0,0,730,743)
    paper.ImageColor3=Color3.fromRGB(255,247,227)
    local gradient=Instance.new("UIGradient")
    gradient.Color=ColorSequence.new(Color3.new(.74,.65,.54),Color3.new(1,1,1))
    gradient.Rotation=direction==1 and 0 or 180
    gradient.Parent=paper
    Tween:Create(leaf,TweenInfo.new(.24,Enum.EasingStyle.Quad,Enum.EasingDirection.InOut),
        {Size=UDim2.fromOffset(0,743)}):Play()
    task.delay(.26,function() leaf:Destroy() end)
end

function Album.new(cover,request,change)
    local first={1,1,1}
    local tab=1
    local titles,focused
    local view,content,state,mode,scenes,dispose,tryCard,tryStamp
    local busy,held,suppress,lastWheel=false,nil,0,0
    local opened=false
    local function active()
        return view and view.Parent and cover.Visible and opened
    end
    local function close()
        opened=false
        if dispose then dispose() dispose=nil end
        tryCard,tryStamp=nil,nil
        focused=nil
        held,mode,view=nil,nil,nil
    end
    local function layout()
        local small=UI.isPhone() or cover.AbsoluteSize.X<1100 or cover.AbsoluteSize.Y<650
        local list=if tab==3 then titles elseif tab==1 then Book.cards else Book.stamps
        local cols=if tab==3 then 1 elseif tab==1 then 2 else 3
        local per=if tab==3 then (small and 5 or 6) elseif small then 6 elseif tab==1 then 8 else 9
        local current,pages,from,to=Book.page(#list,per,first[tab])
        return list,cols,per,current,pages,from,to
    end
    local draw
    local function turn(dir)
        if not active() or mode or busy then return end
        local _,_,per,current,pages=layout()
        local target=math.clamp(current+dir,1,pages)
        if target==current then return end
        first[tab]=(target-1)*per+1
        draw(nil,dir)
    end
    local function selected()
        local a,b=Book.indices(state.album)
        return tryCard or a,tryStamp or b
    end
    local function pilot()
        local p=description(state)
        local a,b=selected()
        p.choice=Book.cards[a].key..":"..(b==0 and "none" or Book.stamps[b].key)
        if focused then p.title=titles[focused].name end
        return p
    end
    local function choose(i)
        if busy or not active() or os.clock()<suppress then return end
        if i==0 and tryStamp then tryStamp=nil draw() return end
        local choosing=if i==0 then 2 else tab
        local item=(choosing==1 and Book.cards or Book.stamps)[i]
        if i>0 then first[choosing]=i end
        if item and not state.albumOwned[item.id] then
            if choosing==1 then tryCard=i else tryStamp=i end
            draw()
            return
        end
        local a,b=Book.indices(state.album)
        if choosing==1 then a=i tryCard=nil else b=i tryStamp=nil end
        local value=Book.cards[a].key..":"..(b==0 and "none" or Book.stamps[b].key)
        if value==state.album then draw() return end
        busy=true
        local currentView=view
        local ok,response=pcall(request,"album",state.rev,value)
        busy=false
        if currentView~=view or not active() then return end
        if ok and response and response.album then state=response end
        if state.album==value then
            draw()
        else
            draw("Could not change your card. Try again.")
        end
    end
    local function wear()
        if busy or not active() or not focused then return end
        local id=titles[focused].id
        if not state.titleOwned[id] then return end
        local target=if id==state.wornTitle then "" else id
        local currentView=view
        busy=true
        local ok,s=pcall(request,"wear",state.rev,target)
        busy=false
        if currentView~=view or not active() then return end
        if ok and s and s.awards then state=s end
        if state.wornTitle~=target then
            draw("Could not change title. Try again.")
            return
        end
        if target=="" then focused=nil end
        draw()
    end
    local function titleLeft(a,b,message)
        local head=frame(content,"Heading",212,165,640,68)
        head.Rotation=-1
        sheet(head,"strip",640,68)
        ink(head,"Heading","Pilot album",91,0,458,68,66,blue)
        for _,x in {32,552} do image(head,"Star",path.."gold-star.png",x,6,56,56,-9) end
        local p=pilot()
        Card.draw(content,p,190,282,686,179,false).Rotation=-1
        local entry=focused and titles[focused]
        local worn=entry and entry.id==state.wornTitle
        local owned=entry and state.titleOwned[entry.id]
        local labels={Book.cards[a].name,b==0 and "No stamp" or Book.stamps[b].name,p.title~="" and p.title or "No title"}
        for i,name in {"Card","Stamp","Title"} do
            local row=button(content,"Find"..name,205,504+(i-1)*91,657,72,function()
                if i==3 then
                    if focused then first[3]=focused draw() end
                else
                    tab=i
                    first[i]=math.max(1,i==1 and a or b)
                    draw(nil,1)
                end
            end)
            sheet(row,"strip",657,69)
            ink(row,"Type",name,25,4,143,60,51,blue).TextXAlignment=Enum.TextXAlignment.Left
            ink(row,"Item",labels[i],187,4,433,60,51).TextXAlignment=Enum.TextXAlignment.Left
        end
        local info=message or (entry and entry.source or "Select a title to try it on")
        if entry and not owned and not message then info="Locked   /   "..info end
        if worn and not message then info="Wearing   /   "..info end
        local hint=ink(content,"Requirement",info,191,772,683,95,41,not message and owned and green or blue)
        hint.TextWrapped=true
        local function control(id,label,x,w,tint,callback)
            local bt=button(content,id,x,884,w,112,callback)
            UI.image(bt,"Pinned",Art.mainmenu.strip[tint],0,0,w,112)
            ink(bt,"Caption",label,32,17,w-64,78,55)
        end
        control("Back","Back",183,256,"blue",function() change(1) end)
        if owned then
            control("WearTitle",worn and "Remove title" or "Wear title",455,421,worn and "yellow" or "green",wear)
        elseif entry or tryCard or tryStamp then
            control("ShowWorn","Show equipped",455,421,"yellow",function()
                tryCard,tryStamp,focused=nil,nil,nil
                for i,t in titles do if t.id==state.wornTitle then first[3],focused=i,i end end
                draw()
            end)
        else
            control("Goals","Achievements",455,421,"green",function() change(9) end)
        end
    end
    local function left(a,b,message)
        if tab==3 then titleLeft(a,b,message) return end
        action(content,"Back","< Back",188,156,179,80,function() change(1) end)
        local title=frame(content,"Heading",392,124,481,138)
        title.Rotation=-1
        sheet(title,"ticket",481,138)
        ink(title,"Heading","Pilot album",87,23,307,85,75,blue)
        for _,x in {37,392} do
            image(title,"Star",path.."gold-star.png",x,40,52,51,x==37 and -14 or 14)
        end
        Card.draw(content,pilot(),187,278,690,181,false).Rotation=-1
        for i,titleText in {"Card","Stamp"} do
            local which=i==1 and a or b
            local model=(i==1 and Book.cards or Book.stamps)[which]
            local row=frame(content,"Equipped"..titleText,198,474+(i-1)*105,674,94)
            sheet(row,"strip",674,94)
            local link=button(row,"Find"..titleText,0,0,i==1 and 674 or 501,94,function()
                tab=i
                if which>0 then first[i]=which end
                draw()
            end)
            ink(link,"Type",titleText,19,13,119,66,48,blue).TextXAlignment=Enum.TextXAlignment.Left
            ink(link,"Item",model and model.name or "No stamp",159,4,333,49,47).TextXAlignment=Enum.TextXAlignment.Left
            local origin="Choose a stamp"
            local locked=model and not state.albumOwned[model.id]
            if model then
                origin=model.source
                if model.goal then
                    local rule=model.rule
                    local done=math.min(state.awards.counts[rule.key] or 0,rule.goal)
                    origin=locked and (done.."/"..rule.goal.."   "..rule.task) or ("Earned   /   "..rule.title)
                end
                if model.discovery then
                    origin=(locked and "Earn " or "Earned   /   ")..model.source
                end
                if locked and model.pass then origin="Locked  /  "..origin end
            end
            ink(link,"Source",origin,159,49,i==1 and 494 or 340,38,31,locked and red or blue).TextXAlignment=Enum.TextXAlignment.Left
            if i==2 and b>0 then
                local clear=button(row,"Remove",507,0,159,94,function() choose(0) end)
                ink(clear,"Clear",tryStamp and "Undo" or "Remove",5,7,149,73,49,red)
            end
        end
        if tryCard or tryStamp then
            action(content,"ResetTry","Preview only   /   Show equipped",241,691,586,69,function()
                tryCard,tryStamp=nil,nil
                draw()
            end)
        else
            ink(content,"PreviewIn",message or "Preview in",190,682,682,72,56,message and red or blue)
        end
        for i,name in {"Fold cam","Podium"} do
            local btt=button(content,name,198+(i-1)*349,782,324,195,function() mode=i draw() end)
            sheet(btt,"mount",324,195)
            scenes[i].mount(btt,13,10,298,127,false)
            ink(btt,"Caption",name,9,139,306,50,45)
        end
    end
    local function preview()
        local p=pilot()
        local stage=frame(content,"Preview",140,77,1640,830)
        stage.BackgroundColor3=Color3.fromRGB(255,244,212)
        stage.BackgroundTransparency=0
        scenes[mode].mount(stage,35,27,1570,777,true)
        if mode==1 then
            Card.draw(stage,p,505,630,630,138,true)
        else
            local panel=frame(stage,"Winner",515,581,610,200)
            Instance.new("UIScale",panel).Scale=610/458
            Card.plate(panel,p,"1st",nil,Art.mainmenu.strip.yellow,458)
        end
        local caption=(mode==1 and "Fold cam" or "Podium")..((tryCard or tryStamp or p.title~=Awards.title(state.wornTitle)) and "   /   Try on" or "   /   Preview")
        local heading=frame(stage,"Scene",57,53,481,82)
        sheet(heading,"strip",481,82)
        ink(heading,"Mode",caption,18,5,445,72,50)
        action(content,"AlbumBack","< Back to album",679,923,562,95,function() mode=nil draw() end)
    end
    local function titleTile(tile,item,i,w,h)
        local locked=not state.titleOwned[item.id]
        local worn=item.id==state.wornTitle
        tile:SetAttribute("TitleId",item.id)
        tile:SetAttribute("Equipped",worn)
        tile:SetAttribute("Locked",locked)
        local paper=Card.paper(tile,"Paper","strip",7,(h-74)/2,w-14,74)
        if i==focused then paper.ImageColor3=Color3.fromRGB(165,248,192) end
        if not Titles.picture(tile,item.name,56,(h-90)/2,w-172,90) then
            if item.id=="wings" then UI.image(tile,"Plane",Art.mainmenu.plane,76,(h-66)/2,77,66) end
            ink(tile,"Name",item.name,147,0,w-289,h,58)
        end
        image(tile,"Tape",path.."tape-label.png",w/2-49,h/2-51,98,29,-4)
        if worn then
            UI.image(tile,"Wearing",Art.trainingboard.tick,w-87,h/2-28,55,55)
        elseif locked then
            local function block(id,x,y,sx,sy,r,tint)
                local f=frame(tile,id,x,y,sx,sy)
                f.BackgroundTransparency=0
                f.BackgroundColor3=tint
                f.BorderSizePixel=0
                Instance.new("UICorner",f).CornerRadius=UDim.new(0,r)
                return f
            end
            local arch=block("Lock",w-71,h/2-22,25,33,13,blue)
            arch.BackgroundTransparency=1
            local stroke=Instance.new("UIStroke",arch)
            stroke.Color,stroke.Thickness=blue,4
            block("Rim",w-81,h/2-5,45,35,7,blue)
            block("Brass",w-77,h/2-1,37,27,4,Color3.fromRGB(255,195,39))
            block("Keyhole",w-63,h/2+6,9,13,5,blue)
        end
    end
    local function right(a,b)
        local ownA,ownB=Book.indices(state.album)
        for i,name in {"Pilot cards","Stamps","Titles"} do
            local w=if i==1 then 294 else 218
            local bt=button(content,name,({1021,1314,1533})[i],tab==i and 15 or 23,w,107,function()
                if tab==i or busy then return end
                local direction=tab-i
                tab=i
                draw(nil,math.sign(direction))
            end)
            image(bt,"Tab",path..(tab==i and "tab-selected.png" or "tab.png"),0,0,w,112)
            ink(bt,"Caption",name,21,14,w-42,61,49)
        end
        image(content,"Right",path.."binder-right.png",960,88,863,964)
        for _,y in {898} do
            local divider=frame(content,"Rule",1026,y,732,3)
            divider.BackgroundTransparency=.76
            divider.BackgroundColor3=Color3.fromRGB(113,68,33)
        end
        local grid=frame(content,"Collection",1022,149,742,743)
        local list,cols,per,current,pages,from,to=layout()
        local dx,dy=742/cols,743/(per/cols)
        local w,h=math.floor(dx-19),math.floor(dy-16)
        local cards=tab==1
        for i=from,to do
            local item=list[i]
            local slot=i-from
            local selected=i==(cards and a or b)
            local tile=button(grid,"Choice"..i,(slot%cols)*dx+10,math.floor(slot/cols)*dy+8,w,h,function()
                if tab==3 then
                    if not busy and os.clock()>=suppress then focused=i first[3]=i draw() end
                    return
                end
                choose(i)
            end)
            if tab==3 then titleTile(tile,item,i,w,h) continue end
            local locked=not state.albumOwned[item.id]
            tile:SetAttribute("Equipped",i==(cards and ownA or ownB))
            tile:SetAttribute("Locked",locked)
            if cards or selected then
                local base=sheet(tile,"mount",w,h)
                if selected then
                    base.ImageColor3=Color3.fromRGB(255,239,170)
                    local edge=frame(tile,"Edge",4,4,w-8,h-8)
                    local stroke=Instance.new("UIStroke")
                    stroke.Color,stroke.Thickness,stroke.Parent=locked and blue or green,3,edge
                    Instance.new("UICorner",edge).CornerRadius=UDim.new(0,10)
                end
            end
            local width=cards and w-32 or math.min(h-68,w-36)
            local height=cards and width/4 or width
            Card.sprite(tile,"Collectible",item,(w-width)/2,(h-height-48)/2,width,height)
            local adjust=cards and selected and 16 or 0
            ink(tile,"Caption",item.name,7,h-(per==6 and 69 or 56),w-14-adjust*2,52,per==6 and 48 or 44)
            if locked then
                local badge=frame(tile,"Source",w-83,7,77,37)
                local label=sheet(badge,"strip",77,37)
                label.ImageColor3=item.pass and Color3.fromRGB(255,223,121) or Color3.fromRGB(159,225,255)
                ink(badge,"How",item.pass and "Pass" or "Goal",3,1,71,35,30,blue)
            elseif selected then
                local tick=frame(tile,"Selected",w-43,cards and h-43 or 10,34,34)
                tick.BackgroundColor3,tick.BackgroundTransparency=green,0
                Instance.new("UICorner",tick).CornerRadius=UDim.new(.5,0)
                for index,r in {{9,19,12,42},{19,14,21,-51}} do
                    local line=frame(tick,"Stroke"..index,r[1]-r[3]/2,r[2]-2,r[3],5)
                    line.Rotation=r[4]
                    line.BackgroundTransparency=0
                    line.BackgroundColor3=Color3.new(1,1,1)
                end
            end
        end
        for _,direction in {-1,1} do
            local prev=direction<0
            local enabled=if prev then current>1 else current<pages
            local bt=button(content,prev and "Prev" or "Next",prev and 1034 or 1531,912,217,81,function() turn(direction) end)
            local base=sheet(bt,"mount",217,81)
            local words=ink(bt,"Caption",prev and "<  Prev" or "Next  >",10,6,197,69,54)
            if not enabled then
                bt.Selectable=false
                base.ImageTransparency=.4
                words.TextTransparency=.48
                words.UIStroke.Transparency=.55
            end
        end
        ink(content,"Page","Page "..current.." of "..pages,1255,903,274,58,51,blue)
        ink(content,"Range",from.." to "..to.." of "..#list,1255,956,274,44,39)
    end
    function draw(message,direction)
        for _,scene in scenes do scene.view.Parent=nil end
        if content then content:Destroy() end
        content=frame(view,"PilotAlbum",0,0,1920,1080)
        if mode then
            preview()
            return
        end
        image(content,"Left",path.."binder-left.png",97,88,863,964)
        local a,b=selected()
        left(a,b,message)
        right(a,b)
        if direction then flip(content,direction) end
    end
    local function inside(point)
        if not active() or mode then return false end
        local area=content:FindFirstChild("Collection")
        if not area then return false end
        local d=Vector2.new(point.X,point.Y)-area.AbsolutePosition
        return d.X>=0 and d.Y>=0 and d.X<=area.AbsoluteSize.X and d.Y<=area.AbsoluteSize.Y
    end
    local start
    Input.InputBegan:Connect(function(e,processed)
        if not active() or Input:GetFocusedTextBox() then return end
        if e.UserInputType==Enum.UserInputType.Touch or e.UserInputType==Enum.UserInputType.MouseButton1 then
            if inside(e.Position) then held=e start=e.Position end
        elseif not processed then
            if e.KeyCode==Enum.KeyCode.Right or e.KeyCode==Enum.KeyCode.PageDown then turn(1)
            elseif e.KeyCode==Enum.KeyCode.Left or e.KeyCode==Enum.KeyCode.PageUp then turn(-1) end
        end
    end)
    Input.InputChanged:Connect(function(e)
        if e.UserInputType==Enum.UserInputType.MouseWheel and inside(e.Position) and os.clock()-lastWheel>.22 then
            lastWheel=os.clock()
            turn(e.Position.Z<0 and 1 or -1)
        elseif held and (held==e or (held.UserInputType==Enum.UserInputType.MouseButton1 and e.UserInputType==Enum.UserInputType.MouseMovement)) then
            local delta=e.Position-start
            if delta.Magnitude>12 then suppress=os.clock()+.18 end
        end
    end)
    Input.InputEnded:Connect(function(e)
        if held~=e then return end
        held=nil
        local delta=start-e.Position
        local d=math.abs(delta.X)>math.abs(delta.Y) and delta.X or delta.Y
        if math.abs(d)>25 then
            suppress=os.clock()+.18
            turn(d>0 and 1 or -1)
        end
    end)
    cover:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        if active() then draw() end
    end)
    local function open(parent,s,which)
        if dispose then dispose() end
        scenes,dispose=Scenes.new(s)
        view,state,mode=parent,s,nil
        titles=Book.titles(state.titleOwned)
        focused=nil
        for i,t in titles do if t.id==state.wornTitle then focused=i first[3]=i end end
        tab=which or 1
        opened=true
        parent.Destroying:Once(function() if parent==view then close() end end)
        draw()
    end
    local function identity(parent,card)
        local x,y=card.Position.X.Offset,card.Position.Y.Offset
        local scale=card.UIScale.Scale
        local width=card.Size.X.Offset*scale
        button(parent,"EditPilotCard",x,y,width,141*scale,function() change(10,1) end)
        button(parent,"EditPilotTitle",x,y+141*scale,width,75*scale,function() change(10,3) end)
    end
    return {open=open,close=close,identity=identity}
end
return Album
