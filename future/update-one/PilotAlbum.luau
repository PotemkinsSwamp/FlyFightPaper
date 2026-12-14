-- A fixed left page and a collection leaf sized to the screen.
local root=game.ReplicatedStorage.FlyFightPaper
local UI=require(script.Parent.PaperUI)
local Art=require(root.Shared.UIAssets)
local Book=require(root.Trial.PilotCollection)
local Card=require(script.Parent.PilotCard)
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
    b.Activated:Connect(fn)
    return b
end
local function description(state)
    local p=Card.pilot(player.UserId,player.DisplayName,state.level,state.prestige)
    p.choice=state.album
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
    local first={1,1}
    local tab=1
    local view,content,state,mode,scenes,dispose,tryCard,tryStamp
    local busy,held,suppress,lastWheel=false,nil,0,0
    local background=image(cover,"AlbumDesk",path.."Desk.png",0,0,1,1)
    background.Position=UDim2.fromScale(.5,.5)
    background.Size=UDim2.fromScale(1,1)
    background.ScaleType=Enum.ScaleType.Crop
    background.Visible=false
    cover.Sheet.ZIndex=2
    local function active()
        return view and view.Parent and cover.Visible and background.Visible
    end
    local function close()
        background.Visible=false
        if dispose then dispose() dispose=nil end
        tryCard,tryStamp=nil,nil
        held,mode,view=nil,nil,nil
    end
    local function layout()
        local small=UI.isPhone() or cover.AbsoluteSize.X<1100 or cover.AbsoluteSize.Y<650
        local list=tab==1 and Book.cards or Book.stamps
        local cols=tab==1 and 2 or 3
        local per=if small then 6 elseif tab==1 then 8 else 9
        local current,pages,from,to=Book.page(#list,per,first[tab])
        return list,cols,per,current,pages,from,to
    end
    local draw
    local function turn(dir)
        if not active() or mode then return end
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
            draw("Switch to your level account to equip.")
        end
    end
    local function left(a,b,message)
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
        local caption=(mode==1 and "Fold cam" or "Podium")..((tryCard or tryStamp) and "   /   Try on" or "   /   Preview")
        local heading=frame(stage,"Scene",57,53,481,82)
        sheet(heading,"strip",481,82)
        ink(heading,"Mode",caption,18,5,445,72,50)
        action(content,"AlbumBack","< Back to album",679,923,562,95,function() mode=nil draw() end)
    end
    local function right(a,b)
        local ownA,ownB=Book.indices(state.album)
        for i,name in {"Pilot cards","Stamps"} do
            local bt=button(content,name,1035+(i-1)*368,15,350,136,function()
                if tab==i then return end
                local direction=tab-i
                tab=i
                draw(nil,direction)
            end)
            image(bt,"Tab",path..(tab==i and "tab-selected.png" or "tab.png"),0,0,350,136)
            ink(bt,"Caption",name,34,13,282,80,62)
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
                choose(i)
            end)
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
            local base=sheet(bt,"strip",217,81)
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
        if which then tab=which end
        background.Visible=true
        parent.Destroying:Once(function() if parent==view then close() end end)
        draw()
    end
    local function identity(parent,s)
        close()
        local b=button(parent,"EditPilotCard",187,232,452,113,function() change(10) end)
        Card.draw(b,description(s),0,0,452,113,false)
    end
    return {open=open,close=close,identity=identity}
end
return Album
