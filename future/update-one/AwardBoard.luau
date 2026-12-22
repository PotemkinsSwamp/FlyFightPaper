-- Achievement sheets sit on the wide foldout in the FlightTest pilot journal.
local root=game.ReplicatedStorage.FlyFightPaper
local A=require(root.Shared.UIAssets)
local UI=require(script.Parent.PaperUI)
local J=require(script.Parent.PrestigeBoard).Journal
local goals=require(root.Trial.Achievements)
local blue,green=Color3.fromHex("21437A"),Color3.fromHex("135938")
local cream=Color3.fromHex("FFF4D9")
local art={
    A.mainmenu.plane,A.mainmenu.smiley,A.shop.iconClockStar,
    A.settings.check,A.results.goldStar,A.mainmenu.plane,
    A.shop.iconGiftBox,A.shop.iconClockPaper,A.shop.iconGiftBag,
    A.shop.iconGiftBox,A.settings.pencil,A.results.goldStar,
}
local function count(value)
    return (tostring(value):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))
end
-- Use the same nine prints as Looks. Only the open page owns a live scene.
local Card=require(script.Parent.PilotCard)
local effects={ink="cut_to_pieces",crown="royal_stamp",nova="singularity"}
local sets={}
for _,goal in goals.rows do
    if goal.look then
        local key=goal.prize:match("^%a+_(%w+)$")
        if effects[key] then
            local set=sets[key] or {}
            sets[key]=set
            if goal.fold then
                set[1]={id=goal.prize,name=goal.item,kind="Skin",goal=goal}
                set[3]={id=effects[key],name=goal.fold,kind="Fold effect",goal=goal}
            else
                set[2]={id=goal.prize,name=goal.item,kind="Trail",goal=goal}
            end
        end
    end
end
local function printArt(parent,id,x,y,w,h)
    local asset,offset,size=require(script.Parent.HangarCustomize).foldPrint(id)
    local picture=UI.image(parent,"Print",assert(asset,id),x,y,w,h)
    picture.ImageRectOffset,picture.ImageRectSize=offset,size
    return picture
end
local goalsPair

local function viewer(parent,list,awards,word,strip)
    local stage,stop,current,owner
    local function clear()
        current=nil
        if stop then stop() stop=nil end
        if stage then stage:Destroy() stage=nil end
    end
    local function close()
        clear()
        list.Visible=true
        if owner and owner.Parent and game.GuiService.SelectedObject then game.GuiService.SelectedObject=owner end
        owner=nil
    end
    local cover=parent:FindFirstAncestor("Cover")
    local watch=cover:GetPropertyChangedSignal("Visible"):Connect(function()
        if stage and not cover.Visible then close() end
    end)
    parent.Destroying:Connect(function() watch:Disconnect() clear() end)
    local function open(set,index,button)
        clear()
        owner=button
        list.Visible=false
        stage=Card.frame(parent,"RewardSet",0,0,1920,1080)
        local back=strip(stage,"Back",164,118,306,104,"blue",close)
        J.loud(stage,set[1].name.." set",515,112,1142,101,67,blue)
        local mount=J.panel(stage,"PhotoMount",190,223,988,644,1)
        local edge=Card.frame(mount,"InkBorder",24,47,939,491)
        edge.BackgroundColor3=Color3.fromRGB(35,33,46)
        edge.BackgroundTransparency=0
        edge.BorderSizePixel=0
        local window=Card.frame(edge,"Window",6,6,927,479)
        window.ClipsDescendants=true
        UI.flightBackdrop(window,"FlightLab",0,0,927,479)
        local caption=word(mount,"",47,545,923,64,48,nil,blue)
        local ticket=Card.frame(stage,"Source",164,880,1585,87)
        local detail=word(ticket,"",64,6,1457,73,43,nil,blue)
        local buttons={}
        local activePage=stage
        local function play(i)
            if stage~=activePage then return end
            if stop then stop() stop=nil end
            if current then current:Destroy() end
            local host=Card.frame(window,"LiveScene",0,0,927,479)
            current=host
            local item=set[i]
            local g=item.goal
            local earned=awards.earned[g.id]
            for k,b in buttons do J.tint(b,if k==i then Color3.fromHex("FFDD79") else cream) end
            caption.Text=item.name
            local rule
            if g.key=="careerFolds" then
                rule="Fold "..count(g.goal).." planes and get "..(if g.stat=="tenFolds" then "10" else "15").."+ folds in "..g.times.." matches."
            elseif g.key=="careerWins" then
                rule="Win "..count(g.goal).." matches, including "..g.times.." free-for-alls."
            else
                rule="Finish "..count(g.goal).." matches and get "..(if g.stat=="streakFive" then "a 5" else "an 8").."-fold streak in "..g.times.." of them."
            end
            detail.Text=if earned then "Earned with "..g.title.."   /   Equip in Looks" else g.title.."   /   "..rule
            local still=printArt(host,item.id,164,90,600,300)
            local row={label=item.kind,id=item.id,career=true}
            if i==2 then row.id=set[1].id row.bundle=item.id end
            local scene=require(script.Parent.RewardScene)
            if host~=current then return end
            stop=scene.open(host,row,function(ok)
                if host~=current then return end
                still.Visible=not ok
                if not ok then caption.Text=item.name.."   /   Preview unavailable" end
            end)
        end
        for k,item in set do
            local b=Instance.new("ImageButton")
            b.Name="View"..k
            b.BackgroundTransparency=1
            b.Position=UDim2.fromOffset(1204,234+(k-1)*213)
            b.Size=UDim2.fromOffset(524,191)
            J.tileButton(b)
            b.Parent=stage
            buttons[k]=b
            printArt(b,item.id,23,46,210,105)
            word(b,item.kind,232,34,270,50,39,nil,blue)
            word(b,item.name,225,86,280,65,49)
            b.Activated:Connect(function() play(k) end)
        end
        if game.GuiService.SelectedObject then game.GuiService.SelectedObject=back end
        play(index)
    end
    return open
end

local function lookCard(card,row,awards,word,strip,earned,open)
    local set=sets[row.prize:match("^%a+_(%w+)$")]
    local skin=row.fold~=nil
    J.loud(card,row.title,24,32,447,60,47)
    if skin then
        printArt(card,row.prize,36,105,210,105)
        printArt(card,set[3].id,261,105,210,105)
        word(card,row.item,29,225,211,48,34)
        word(card,row.fold,253,225,211,48,34)
    else
        printArt(card,row.prize,116,94,260,130)
        word(card,row.item,30,224,437,52,36)
    end
    if earned then
        word(card,"Earned!  Equip in Looks",35,297,425,61,38,nil,green)
    else
        goalsPair(card,row,awards,281)
    end
    local b
    b=strip(card,"Preview",earned and 27 or 96,399,earned and 202 or 305,101,"blue",function()
        open(set,if skin then 1 else 2,b)
    end)
    b.Name="Preview_"..row.id
end

local book=require(root.Trial.PilotCollection)
local rewards={A.mainmenu.plane,A.shop.iconPassPaper,A.results.goldStar,A.mainmenu.plane,A.settings.pencil,A.results.goldStar}
local accents={{1,3,2,4,1},{1,2,3,4,1},{5,2,1,4},{3,1,2,5},{1,5,3},{4,2,1},{2,3,4},{2,3,4},
    [15]={1,3,4},[16]={1,5,4}}
goalsPair=function(card,row,awards,y)
    for i,r in {{row.task,row.key,row.goal},{row.feat,row.stat,row.times}} do
        local n=math.min(awards.counts[r[2]] or 0,r[3])
        local top=y+(i-1)*57
        J.ink(card,r[1],40,top,277,52,33,nil,Enum.TextXAlignment.Left)
        J.ink(card,n==r[3] and "Done!" or count(n).." / "..count(r[3]),319,top,134,52,34,n==r[3] and green or blue,Enum.TextXAlignment.Right)
        local line=Card.frame(card,"Ruled line",39,top+51,415,2)
        line.BorderSizePixel=0
        line.BackgroundTransparency=.7
        line.BackgroundColor3=blue
    end
end

local function prizeArt(card,row,w,y)
    local order=row.albumPrizes
    local banner=order[1]:sub(1,5)=="card_"
    local width=banner and math.min(w-52,364) or 132
    local height=banner and width/4 or width
    local center=y-(order[2] and 24 or 0)
    Card.sprite(card,"AwardArt1",book.displays[order[1]],(w-width)/2,center-height/2,width,height)
    if order[2] then
        Card.sprite(card,"AwardArt2",book.displays[order[2]],w-130,y+3,86,86,8)
    end
end
local function bonusCard(card,row,awards,w)
    J.loud(card,row.title,31,24,w-62,70,53)
    if row.albumPrizes then
        prizeArt(card,row,w,157)
        J.ink(card,book.prizeNames(row).." + "..goals.bonusText(row),35,218,w-70,50,38,blue)
    else
        J.disk(card,row.bonus.chest and A.shop.iconGiftBox or A.shop.iconPassPaper,w/2,155,135)
        J.ink(card,goals.bonusText(row),35,222,w-70,55,43,blue)
    end
    goalsPair(card,row,awards,288)
end

-- Both lists share one scrolling layout, with lower controls outside the canvas.
local chapters={
    {1,"Starter titles","Flying"},{2,"Starter titles","Matches"},
    {3,"Starter titles","Collecting"},{4,"Starter titles","Milestones"},
    {15,"Bonus rewards","Exploration"},{16,"Bonus rewards","Competition"},
    {5,"Career goals",goals.groups[5]},{6,"Career goals",goals.groups[6]},
    {7,"Career goals","Trails"},{8,"Career goals","Skins"},
}
-- TextScaled inside a UIScale can enlarge a short objective past the title
-- on phones. Keep the same pen size and balance longer clues at a word break.
local function objective(card,text,w,y,compact)
    local width=w-(compact and 66 or 81)
    local function write(value,top)
        local l=J.ink(card,value,(w-width)/2,top,width,43,compact and 31 or 34)
        l.Name="Task"
        l.UIStroke.Thickness=.46
    end
    local best
    if #text>(compact and 13 or 22) then
        for pos in text:gmatch("() ") do
            if not best or math.abs(pos-#text/2)<math.abs(best-#text/2) then best=pos end
        end
    end
    if best then
        write(text:sub(1,best-1),y)
        write(text:sub(best+1),y+38)
    else
        write(text,y+16)
    end
end
local function drawRow(holder,group,awards,word,strip,seen,wear,dev,unseen,open)
    local entries={}
    for i,row in goals.rows do
        if row.group==group then table.insert(entries,i) end
    end
    local pitch=1586/#entries
    local w=pitch-(#entries>3 and 22 or 32)
    local tight=#entries>3
    for pos,index in entries do
        local row=goals.rows[index]
        local earned=awards.earned[row.id]
        local worn=awards.wear==row.id
        local n=accents[group][pos]
        local card=J.panel(holder,"Award_"..row.id,(pos-.5)*pitch-w/2,141,w,513,n,
            row.hint and Color3.fromHex("E3F5FF") or nil,({-.94,.52,-.69,.88,-.6})[pos])
        if row.look then
            lookCard(card,row,awards,word,strip,earned,open)
        elseif row.bonus and not row.hint then
            bonusCard(card,row,awards,w)
        else
            local size=tight and 159 or 214
            if row.albumPrizes then
                prizeArt(card,row,w,121)
            else
                J.badge(card,rewards[index-12] or art[index],w/2,33,size,n)
            end
            local y=tight and 204 or 254
            J.loud(card,row.title,30,y,w-60,67,tight and 40 or 54)
            local task=row.hint and not earned and row.hint or row.task
            if row.prize then task=count(row.goal).." "..string.lower(task) end
            objective(card,task,w,y+63,tight)
            if row.hint then
                J.ink(card,"+ "..goals.bonusText(row),28,y+147,w-56,46,32,blue)
            end
            if earned then
                J.check(card,w-(tight and 59 or 85),35,tight and 35 or 52)
            else
                J.progress(card,math.min(awards.counts[row.key] or 0,row.goal),row.goal,w,391,n)
            end
        end
        if earned then
            if not dev and not seen[row.id] then
                if not row.look and not row.bonus then word(card,"New!",23,32,tight and 69 or 94,46,32,nil,green) end
                table.insert(unseen,row.id)
            end
            local bw=math.min(w-40,365)
            local x=(w-bw)/2
            if row.look then x,bw=240,231 end
            strip(card,worn and "Remove title" or "Wear title",x,399,bw,101,worn and "yellow" or "green",function()
                wear(worn and "" or row.id,group)
            end)
        end
    end
end

local function drawAlbum(holder,section,awards,entries,Card,word,note)
    local n=#section.items
    for i,row in section.items do
        local item=assert(entries[row.id],row.id)
        local got=awards.earned[row.id]
        local x=793+(i-(n+1)/2)*527
        local accent=({1,3,4})[i]
        local card=J.panel(holder,"Album_"..row.id,x-247,136,494,454,accent,nil,({-1,.55,-.7})[i])
        local isCard=string.find(row.id,"album_card_",1,true)
        local w=isCard and 414 or 117
        Card.sprite(card,"Prize",item,(494-w)/2,92-(isCard and w/8 or w/2),w,isCard and w/4 or w)
        J.loud(card,row.title,30,161,434,62,48)
        J.ink(card,item.name..(isCard and " card" or " stamp"),27,222,440,50,38,blue)
        objective(card,row.task,494,267,false)
        local done=math.min(awards.counts[row.key] or 0,row.goal)
        if got then
            local seal=Card.frame(card,"Earned",161,362,172,55)
            seal.Rotation=-4
            local border=Instance.new("UIStroke")
            border.Thickness=2 border.Color=green border.Parent=seal
            Instance.new("UICorner",seal).CornerRadius=UDim.new(0,6)
            J.ink(seal,"Earned",4,0,164,54,39,green)
        else
            J.progress(card,done,row.goal,494,343,accent)
        end
    end
    local footer="Your album progress stays through every season and Prestige."
    if section.group=="Explorer" then
        local found={}
        for i,name in goals.vents do if awards.counts["vent"..i] then table.insert(found,name) end end
        footer=#found>0 and ("Found in the vents   ·   "..table.concat(found,", ")) or "Look inside the ceiling vents in Classroom City."
    elseif section.group=="Space" then
        local found={}
        for i,name in {"Far left","Left","Middle","Right","Far right"} do
            if awards.counts["lab"..i] then table.insert(found,name) end
        end
        footer=#found>0 and ("Lab planets   ·   "..table.concat(found,", ")) or "Fly close to the planets. The two on the ends swing!"
    end
    note(holder,footer,66,592,1454,88,cream,36)
end

return function(page,awards,selected,go,word,strip,note,newGroups,seen,wear)
    word,strip,note=J.word,J.button,J.note
    local body=page
    page=Card.frame(body,"GoalList",0,0,1920,1080)
    local open=viewer(body,page,awards,word,strip)
    local group=selected or 1
    local album=group=="album"
    local dev=game.Players.LocalPlayer:GetAttribute("DevAll")
    local fresh
    for _,chapter in chapters do
        if newGroups[chapter[1]] then fresh=chapter[1] break end
    end
    J.book(body,album and 2 or 1,function(n,detail)
        go(n,if detail==1 then fresh or 1 else detail)
    end)
    local sections=chapters
    local entries={}
    if album then
        local book=require(root.Trial.PilotCollection)
        local total=0
        for _,list in {book.cards,book.stamps} do
            for _,item in list do
                if item.goal then
                    entries[item.goal]=item
                    if awards.earned[item.goal] then total+=1 end
                end
            end
        end
        sections=goals.albumRows(goals.album)
        J.top(page,go,total.." of "..#goals.album.." earned")
    else
        J.top(page,go,awards.total.." of "..#goals.rows.." titles")
    end
    local rowHeight=690
    local roll=Instance.new("ScrollingFrame")
    roll.Name=album and "AlbumList" or "TitleList"
    roll.BackgroundTransparency=1
    roll.BorderSizePixel=0
    roll.Position=UDim2.fromOffset(178,166)
    roll.Size=UDim2.fromOffset(1605,rowHeight)
    roll.CanvasSize=UDim2.fromOffset(0,rowHeight*#sections)
    roll.ScrollBarThickness=9
    roll.ScrollBarImageColor3=blue
    roll.ScrollingDirection=Enum.ScrollingDirection.Y
    roll.ElasticBehavior=Enum.ElasticBehavior.Never
    roll.Parent=page
    local first=1
    local unread={}
    for i,chapter in sections do
        if not album and chapter[1]==group then first=i end
        local holder=Card.frame(roll,"Section_"..(album and i or chapter[1]),0,(i-1)*rowHeight,1586,rowHeight)
        J.header(holder,album and "Album goals" or chapter[2],album and chapter.label or chapter[3],i-1)
        if album then
            J.sketch(holder,1387,53,94,i+2)
        end
        local list={}
        unread[i]=list
        if album then
            drawAlbum(holder,chapter,awards,entries,Card,word,note)
        else
            drawRow(holder,chapter[1],awards,word,strip,seen,wear,dev,list,open)
        end
    end
    local at=first
    local function jump(n)
        if roll.AbsoluteCanvasSize.Y<=0 then return end
        local y=roll.AbsoluteCanvasSize.Y/#sections*(math.clamp(n,1,#sections)-1)
        roll.CanvasPosition=Vector2.new(0,y)
    end
    if not album then
        for i,chapter in chapters do
            local section=roll["Section_"..chapter[1]]
            local target=if i==10 then 9 else 10
            strip(section,if i==10 then "Trails" else "Skin sets",1290,22,267,96,"green",function() jump(target) end)
        end
    end
    local prev=strip(page,"< Up",190,871,339,116,"blue",function() jump(at-1) end)
    J.ink(page,"Row",550,888,112,72,43,blue)
    J.fit(page,"Circle",A.results.redRing,666,879,105,86,-7)
    local pageLabel=J.ink(page,"",671,884,94,75,47,Color3.fromHex("AD3026"))
    J.ink(page,"of "..#sections,773,888,126,72,43,blue)
    local _,caption=strip(page,"Jump",951,862,412,135,"green",function()
        if album then jump(at<#sections and #sections or 1) return end
        jump(if at<5 then 5 elseif at<7 then 7 else 1)
    end)
    local nextRow=strip(page,"Down >",1399,871,339,116,"blue",function() jump(at+1) end)
    local function update()
        if not roll.Parent or roll.AbsoluteCanvasSize.Y<=0 then return end
        local pos=roll.CanvasPosition.Y/roll.AbsoluteCanvasSize.Y*#sections
        at=math.clamp(math.floor(pos+.5)+1,1,#sections)
        if math.abs(pos-at+1)<.34 then
            for _,id in unread[at] do seen[id]=true end
        end
        pageLabel.Text=tostring(at)
        caption.Text=if album then (if at<#sections then "To bottom" else "Back to top") elseif at<5 then "To rewards" elseif at<7 then "To career" else "Back to top"
        prev.ImageTransparency=at==1 and .58 or 0
        nextRow.ImageTransparency=at==#sections and .58 or 0
        roll:SetAttribute("Row",at)
    end
    task.defer(function()
        if not roll.Parent then return end
        jump(first)
        update()
        roll:GetPropertyChangedSignal("CanvasPosition"):Connect(update)
        roll:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(function() jump(at) end)
    end)
end
