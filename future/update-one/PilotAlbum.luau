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
local function paper(p,asset,w,h)
    local shadow=image(p,"Shadow",asset,1,4,w,h)
    shadow.ImageColor3=Color3.fromRGB(54,27,14)
    shadow.ImageTransparency=.79
    return image(p,"Paper",asset,0,0,w,h)
end
local function description(state)
    local p=Card.pilot(player.UserId,player.DisplayName,state.level,state.prestige)
    p.choice=state.album
    return p
end

local photos={
    {"ProfileWithAwards.png","My profile",245,138,8,7,1920,1079},
    {"fold-cam-real-fold.jpg","Fold cam",325,123,52,5,1920,726},
    {"winners-laptop-shot.jpg","Podium",286,114,55,11,1568,624},
}
local function preview(p,mode,pilot,back)
    local photo=photos[mode]
    local w,h=photo[7],photo[8]
    local scene=frame(p,"Preview",(1920-w)/2,(1070-h)/2,w,h)
    image(scene,"Example",path..photo[1],0,0,w,h)
    if mode==2 then
        Card.draw(scene,pilot,781,594,358,60,true)
    else
        for i,x in {783,215,1352} do
            local content=i==1 and pilot or Card.pilot("sample"..i,i==2 and "SkyScout" or "SkyJam",12+i*5,0)
            local panel=frame(scene,"PreviewPlate"..i,x-167,524,334,98)
            Instance.new("UIScale",panel).Scale=334/458
            Card.plate(panel,content,({"1st","2nd","3rd"})[i],({82,60,54})[i],
                Art.mainmenu.strip[({"yellow","blue","red"})[i]],458)
        end
    end
    local b=button(p,"AlbumBack",777,932,366,94,back)
    paper(b,Art.mainmenu.strip.yellow,366,94)
    ink(b,"Back","Back to album",36,9,294,75,57)
end

function Album.new(cover,request,change)
    local first={1,1}
    local tab=1
    local view,content,state,mode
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
        draw()
    end
    local function choose(a,b)
        if busy or not active() or os.clock()<suppress then return end
        local value=Book.cards[a].key..":"..(b==0 and "none" or Book.stamps[b].key)
        if value==state.album then return end
        busy=true
        local currentView=view
        local ok,response=pcall(request,"album",state.rev,value)
        busy=false
        if currentView~=view or not active() then return end
        if ok and response and response.album then state=response end
        if state.album==value then
            if tab==1 then first[1]=a elseif b>0 then first[2]=b end
            draw()
        else
            draw("Switch to your level account to equip.")
        end
    end
    local function left(a,b,message)
        local title=frame(content,"Heading",224,120,647,121)
        title.Rotation=-2
        paper(title,Art.mainmenu.cardWhite,647,121)
        ink(title,"Heading","Pilot album",113,3,421,111,102,blue)
        for _,x in {26,535} do
            image(title,"Star",path.."gold-star.png",x,19,86,82,x==26 and -14 or 14)
        end
        Card.draw(content,description(state),186,292,695,186,false).Rotation=-1
        for i,titleText in {"Card","Stamp"} do
            local which=i==1 and a or b
            local model=(i==1 and Book.cards or Book.stamps)[which]
            local row=frame(content,"Equipped"..titleText,208,522+(i-1)*100,670,89)
            paper(row,Art.shop.itemSquare,670,89)
            local link=button(row,"Find"..titleText,0,0,i==1 and 670 or 480,89,function()
                tab=i
                if which>0 then first[i]=which end
                draw()
            end)
            ink(link,"Type",titleText,21,8,135,73,53,blue).TextXAlignment=Enum.TextXAlignment.Left
            ink(link,"Item",model and model.name or "No stamp",185,7,i==1 and 440 or 283,75,57).TextXAlignment=Enum.TextXAlignment.Left
            if i==2 and b>0 then
                local clear=button(row,"Remove",482,0,185,89,function() choose(a,0) end)
                ink(clear,"Clear","Remove",5,7,175,72,50,red)
            end
        end
        ink(content,"PreviewIn",message or "Preview in",197,733,682,68,56,message and red or blue)
        for i,photo in photos do
            local btt=button(content,photo[2],211+(i-1)*227,818,205,158,function()
                if i==1 then change(1) else mode=i draw() end
            end)
            btt.Rotation=({-2,1,-1})[i]
            paper(btt,path.."tab-cream.png",205,158)
            local ratio=1024/photo[7]
            local shot=image(btt,"Photo",path..photo[1],14,16,177,79)
            shot.ImageRectOffset=Vector2.new(photo[5]*photo[7]/photo[3],photo[6]*photo[8]/photo[4])*ratio
            shot.ImageRectSize=Vector2.new(177*photo[7]/photo[3],79*photo[8]/photo[4])*ratio
            image(btt,"Tape",path.."tape-label.png",40,-10,123,29,-3)
            ink(btt,"Caption",photo[2],9,98,187,54,46)
        end
    end
    local function right(a,b)
        for i,name in {"Pilot cards","Stamps"} do
            local bt=button(content,name,1035+(i-1)*368,89,350,105,function()
                tab=i
                draw()
            end)
            paper(bt,path..(tab==i and "tab-selected.png" or "tab.png"),350,105)
            ink(bt,"Caption",name,34,10,282,90,65)
        end
        for _,y in {199,898} do
            local divider=frame(content,"Rule",1026,y,732,3)
            divider.BackgroundTransparency=.76
            divider.BackgroundColor3=Color3.fromRGB(113,68,33)
        end
        local grid=frame(content,"Collection",1022,212,742,680)
        local list,cols,per,current,pages,from,to=layout()
        local dx,dy=742/cols,680/(per/cols)
        local w,h=math.floor(dx-19),math.floor(dy-16)
        local cards=tab==1
        for i=from,to do
            local item=list[i]
            local slot=i-from
            local selected=i==(cards and a or b)
            local tile=button(grid,"Choice"..i,(slot%cols)*dx+10,math.floor(slot/cols)*dy+8,w,h,function()
                choose(cards and i or a,cards and b or i)
            end)
            tile:SetAttribute("Equipped",selected)
            if cards or selected then
                local base=paper(tile,Art.shop.itemSquare,w,h)
                if selected then
                    base.ImageColor3=Color3.fromRGB(255,239,170)
                    local edge=frame(tile,"Edge",4,4,w-8,h-8)
                    local stroke=Instance.new("UIStroke")
                    stroke.Color,stroke.Thickness,stroke.Parent=green,3,edge
                    Instance.new("UICorner",edge).CornerRadius=UDim.new(0,10)
                end
            end
            local width=cards and w-32 or math.min(h-68,w-36)
            local height=cards and width/4 or width
            Card.sprite(tile,"Collectible",item,(w-width)/2,(h-height-48)/2,width,height)
            local adjust=cards and selected and 16 or 0
            ink(tile,"Caption",item.name,7,h-(per==6 and 69 or 56),w-14-adjust*2,52,per==6 and 48 or 44)
            if selected then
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
            local base=paper(bt,Art.mainmenu.cardWhite,217,81)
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
    function draw(message)
        if content then content:Destroy() end
        content=frame(view,"PilotAlbum",0,0,1920,1080)
        if mode then
            preview(content,mode,description(state),function() mode=nil draw() end)
            return
        end
        image(content,"Left",path.."binder-left.png",97,29,863,1022)
        image(content,"Right",path.."binder-right.png",960,29,863,1022)
        local a,b=Book.indices(state.album)
        left(a,b,message)
        right(a,b)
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
