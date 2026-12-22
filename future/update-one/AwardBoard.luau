-- Achievement sheets sit on the wide foldout in the FlightTest pilot journal.
local root=game.ReplicatedStorage.FlyFightPaper
local A=require(root.Shared.UIAssets)
local UI=require(script.Parent.PaperUI)
local goals=require(root.Trial.Achievements)
local blue,green=Color3.fromHex("21437A"),Color3.fromHex("135938")
local cream,mint=Color3.fromHex("FFF4D9"),Color3.fromHex("D7F5DB")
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
local function progress(parent,row,awards,word,y,x,w,sz)
    for i,r in {{row.task,row.key,row.goal},{row.feat,row.stat,row.times}} do
        local n=math.min(awards.counts[r[2]] or 0,r[3])
        local at=y+(i-1)*(sz+7)
        word(parent,r[1],x,at,w*.62,sz+5,sz,Enum.TextXAlignment.Left)
        word(parent,if n==r[3] then "Done!" else count(n).." / "..count(r[3]),x+w*.63,at,w*.37,sz+5,sz,Enum.TextXAlignment.Right,if n==r[3] then green else blue)
    end
end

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
        local title=Card.paper(stage,"Title","strip",494,116,1256,105)
        word(title,set[1].name.." set",61,9,1134,83,62,nil,blue)
        -- Reuse the sliced Flight Pass photo paper so the deckled edge stays crisp.
        local mount=UI.image(stage,"PhotoMount","rbxassetid://102994302314911",161,230,1017,644)
        mount.ScaleType=Enum.ScaleType.Slice
        mount.SliceCenter=Rect.new(48,64,422,364)
        mount.SliceScale=.8
        local edge=Card.frame(mount,"InkBorder",39,47,939,491)
        edge.BackgroundColor3=Color3.fromRGB(35,33,46)
        edge.BackgroundTransparency=0
        edge.BorderSizePixel=0
        local window=Card.frame(edge,"Window",6,6,927,479)
        window.ClipsDescendants=true
        UI.flightBackdrop(window,"FlightLab",0,0,927,479)
        UI.image(mount,"Pin",A.hud.pinRed,481,8,54,52)
        local caption=word(mount,"",47,545,923,64,48,nil,blue)
        local ticket=Card.paper(stage,"Source","strip",164,880,1585,87)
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
            for k,b in buttons do b.ImageColor3=if k==i then Color3.fromHex("FFDD79") else cream end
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
            b.Image=A.mainmenu.cardWhite
            b.ScaleType=Enum.ScaleType.Crop
            b.Position=UDim2.fromOffset(1204,244+(k-1)*213)
            b.Size=UDim2.fromOffset(550,197)
            b.Parent=stage
            buttons[k]=b
            printArt(b,item.id,23,46,210,105)
            word(b,item.kind,237,34,291,50,39,nil,blue)
            word(b,item.name,229,86,304,65,49)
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
    word(card,row.title,31,39,445,56,49,nil,earned and green or blue)
    if skin then
        printArt(card,row.prize,36,99,210,105)
        printArt(card,set[3].id,261,99,210,105)
        word(card,row.item,21,204,236,43,36)
        word(card,row.fold,255,204,230,43,36)
    else
        printArt(card,row.prize,144,96,220,110)
        word(card,row.item,30,204,447,43,39)
    end
    if earned then
        word(card,"Earned!  Equip in Looks",35,262,437,61,38,nil,green)
    else
        progress(card,row,awards,word,251,36,435,35)
    end
    local b
    b=strip(card,"Preview",earned and 27 or 102,345,earned and 206 or 305,77,"blue",function()
        open(set,if skin then 1 else 2,b)
    end)
    b.Name="Preview_"..row.id
end

local function careerCard(card,row,awards,word,earned)
    word(card,row.title,38,42,439,62,53,nil,earned and green or blue)
    local ribbon=UI.image(card,"Prize",A.mainmenu.cardWhite,37,114,441,62)
    ribbon.ScaleType=Enum.ScaleType.Crop
    ribbon.ImageColor3=Color3.fromHex("FFDF8B")
    word(ribbon,"Planned  /  "..row.item,14,6,413,48,38,nil,Color3.fromHex("563114"))
    if earned then
        word(card,"Title earned!",45,198,425,60,48,nil,green)
        word(card,"Cosmetic reserved",45,254,425,50,37)
        return
    end
    local function requirement(y,taskName,key,target)
        local done=math.min(awards.counts[key] or 0,target)
        local text=count(done).." / "..count(target)
        if done==target then text=text.."   Done!" end
        word(card,taskName,32,y,451,47,41)
        word(card,text,40,y+46,435,56,49,nil,done==target and green or blue)
    end
    requirement(row.stat and 188 or 242,row.task,row.key,row.goal)
    if row.stat then requirement(303,row.feat,row.stat,row.times) end
end
local book=require(root.Trial.PilotCollection)
local function prizeArt(card,row,w,y)
    local order=row.albumPrizes
    local scale=math.min((w-46)/(if #order==2 then 395 elseif order[1]:sub(1,5)=="card_" then 330 else 210),1.12)
    local cw=if order[1]:sub(1,5)=="card_" then 230 else 98
    local left=(w-(cw+(#order-1)*80+94)*scale)*.5
    for i,suffix in order do
        local width=if i==1 then cw else 78
        local height=if width>100 then width/4 else width
        Card.sprite(card,"AwardArt"..i,book.displays[suffix],left,y-height*.5*scale,width*scale,height*scale)
        left+=(width+2)*scale
    end
    local image=A.hangarShelf.chestPrints[row.bonus.chest].half.image
    UI.image(card,"Chest",image,left+8*scale,y-38*scale,84*scale,76*scale,-4)
end
local function bonusCard(card,row,awards,word,earned)
    local chest=row.bonus.chest
    local icon=chest and A.hangarShelf.chestPrints[chest].half.image or A.shop.iconPaperPile
    word(card,row.title,35,45,436,61,54,nil,earned and green or blue)
    if row.albumPrizes then
        prizeArt(card,row,508,141)
        word(card,book.prizeNames(row).." + "..goals.bonusText(row),31,185,446,41,35,nil,blue)
    else
    local tab=require(script.Parent.PilotCard).paper(card,"Bonus","ticket",51,110,405,106)
    tab.ImageColor3=Color3.fromHex("FFDB76")
    UI.image(tab,"Prize",icon,24,16,79,74,-5).ScaleType=Enum.ScaleType.Fit
    word(tab,"+ "..goals.bonusText(row),106,14,274,78,43,nil,Color3.fromHex("503013"))
    end
    if earned then
        word(card,"Reward collected!",32,230,440,73,45,nil,green)
        return
    end
    for i,goal in {{row.task,row.key,row.goal},{row.feat,row.stat,row.times}} do
        local n=math.min(awards.counts[goal[2]] or 0,goal[3])
        local progress=n.." / "..goal[3]
        if row.linked and n==goal[3] then progress="Earned!" end
        local y=229+(i-1)*86
        word(card,goal[1],23,y,462,37,37)
        word(card,progress,40,y+36,427,45,42,nil,n==goal[3] and green or blue)
    end
end

-- Both lists share one scrolling layout, with lower controls outside the canvas.
local chapters={
    {1,"Starter titles","Flying"},{2,"Starter titles","Matches"},
    {3,"Starter titles","Collecting"},{4,"Starter titles","Milestones"},
    {15,"Bonus rewards","Exploration"},{16,"Bonus rewards","Competition"},
    {5,"Career goals","Desk"},{6,"Career goals","Hangar"},
    {7,"Career goals","Trails"},{8,"Career goals","Skins"},
}
local function drawRow(holder,group,awards,word,strip,seen,wear,dev,unseen,open)
    local career=group>4
    local entries={}
    for i,row in goals.rows do
        if row.group==group then table.insert(entries,i) end
    end
    local pitch=1600/#entries
    local w=pitch-26
    for pos,index in entries do
        local row=goals.rows[index]
        local earned=awards.earned[row.id]
        local worn=awards.wear==row.id
        local card=UI.image(holder,"Award_"..row.id,A.shop.itemSquare,8+(pos-1)*pitch,career and 120 or 145,w,career and 450 or 400)
        card.ScaleType=Enum.ScaleType.Stretch
        local mystery=row.hint and not earned
        card.ImageColor3=earned and mint or (mystery and Color3.fromHex("BCDFFA") or cream)
        UI.image(card,"Pin",A.hud.pinRed,w/2-19,9,37,37).ZIndex=4
        if career then
            if row.look then lookCard(card,row,awards,word,strip,earned,open)
            elseif row.bonus then bonusCard(card,row,awards,word,earned) else careerCard(card,row,awards,word,earned) end
        else
            if row.albumPrizes then
                prizeArt(card,row,w,91)
                word(card,"+ "..goals.bonusText(row),18,138,w-36,35,31,nil,green)
            else
            local symbol=UI.image(card,"Illustration",art[index] or A.results.goldStar,w/2-56,48,112,106,-7)
            symbol.ScaleType=Enum.ScaleType.Fit
            if mystery then
                symbol.ImageColor3=Color3.fromHex("203365")
                word(card,"?",w/2-32,63,64,76,68,nil,cream)
            end
            end
            word(card,row.title,22,row.albumPrizes and 174 or 158,w-44,row.albumPrizes and 45 or 54,44,nil,earned and green or blue)
            word(card,mystery and row.hint or row.task,21,217,w-42,49,38)
            if mystery then
                local fraction=math.min(1,(awards.counts[row.key] or 0)/row.goal)
                local track=Instance.new("Frame")
                track.Name="Progress"
                track.Size=UDim2.fromOffset(w-90,11)
                track.Position=UDim2.fromOffset(45,278)
                track.BorderSizePixel=0
                track.BackgroundColor3=Color3.fromHex("789BC0")
                Instance.new("UICorner",track).CornerRadius=UDim.new(1,0)
                track.Parent=card
                local fill=track:Clone()
                fill.Name="Found"
                fill.Size=UDim2.fromScale(fraction,1)
                fill.Position=UDim2.new()
                fill.BackgroundColor3=blue
                fill.Parent=track
            end
        end
        if earned then
            if not dev and not seen[row.id] then
                if not career and not row.albumPrizes then word(card,"New!",w-97,54,70,48,35,nil,green) end
                table.insert(unseen,row.id)
            end
            local x,y,bw,bh=26,285,w-52,81
            if row.look then x,y,bw,bh=235,345,248,77
            elseif career then x,y,bw,bh=76,318,363,92 end
            strip(card,worn and "Remove title" or "Wear title",x,y,bw,bh,worn and "yellow" or "green",function()
                wear(worn and "" or row.id,group)
            end)
        elseif not career then
            local n=math.min(awards.counts[row.key] or 0,row.goal)
            word(card,earned and "Earned" or (n.." / "..row.goal),32,298,w-64,61,49,nil,earned and green or blue)
        end
    end
end

local function drawAlbum(holder,section,awards,entries,Card,word,note)
    local n=#section.items
    for i,row in section.items do
        local item=assert(entries[row.id],row.id)
        local got=awards.earned[row.id]
        local x=793+(i-(n+1)/2)*539
        local card=UI.image(holder,"Album_"..row.id,A.shop.itemSquare,x-239,118,478,387)
        card.ScaleType=Enum.ScaleType.Stretch
        card.ImageColor3=got and mint or cream
        UI.image(card,"Pin",A.hud.pinRed,221,7,36,36).ZIndex=4
        word(card,row.title,25,42,428,53,47,nil,got and green or blue)
        local isCard=string.find(row.id,"album_card_",1,true)
        local w=isCard and 355 or 94
        Card.sprite(card,"Prize",item,(478-w)/2,99,w,94)
        word(card,item.name..(isCard and " card" or " stamp"),27,195,424,45,39)
        word(card,row.task,28,245,422,48,38)
        local done=math.min(awards.counts[row.key] or 0,row.goal)
        word(card,got and "Earned" or done.." / "..row.goal,35,295,408,63,52,nil,got and green or blue)
    end
    local footer="Your album progress stays through every season and Prestige."
    if section.group=="Explorer" then
        local found={}
        for i,name in goals.vents do if awards.counts["vent"..i] then table.insert(found,name) end end
        footer=#found>0 and ("Found   /   "..table.concat(found,"   /   ")) or "Look inside the ceiling vents in Classroom City."
    elseif section.group=="Space" then
        local found={}
        for i,name in {"Far left","Left","Middle","Right","Far right"} do
            if awards.counts["lab"..i] then table.insert(found,name) end
        end
        footer=#found>0 and ("Lab planets   /   "..table.concat(found,"   /   ")) or "Fly close to the planets. The two on the ends swing!"
    end
    note(holder,footer,93,515,1400,74,cream,38)
end

return function(page,awards,selected,go,word,strip,note,newGroups,seen,wear)
    local body=page
    page=Card.frame(body,"GoalList",0,0,1920,1080)
    local open=viewer(body,page,awards,word,strip)
    local group=selected or 1
    local album=group=="album"
    local dev=game.Players.LocalPlayer:GetAttribute("DevAll")
    strip(page,"My profile",163,114,356,99,"blue",function() go(1) end)
    local fresh
    for _,chapter in chapters do
        if newGroups[chapter[1]] then fresh=chapter[1] break end
    end
    strip(page,"Titles",537,114,400,99,not album and "yellow" or fresh and "green" or "blue",function()
        go(9,fresh or 1)
    end)
    strip(page,"Album goals",956,114,398,99,album and "yellow" or "blue",function()
        go(9,"album")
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
        note(page,total.." / "..#goals.album.." earned",1373,119,380,88,cream,44)
    else
        note(page,awards.total.." / "..#goals.rows.." titles",1373,119,380,88,cream,45)
    end
    local roll=Instance.new("ScrollingFrame")
    roll.Name=album and "AlbumList" or "TitleList"
    roll.BackgroundTransparency=1
    roll.BorderSizePixel=0
    roll.Position=UDim2.fromOffset(162,233)
    roll.Size=UDim2.fromOffset(1605,600)
    roll.CanvasSize=UDim2.fromOffset(0,600*#sections)
    roll.ScrollBarThickness=9
    roll.ScrollBarImageColor3=blue
    roll.ScrollingDirection=Enum.ScrollingDirection.Y
    roll.ElasticBehavior=Enum.ElasticBehavior.Never
    roll.Parent=page
    local first=1
    local unread={}
    for i,chapter in sections do
        if not album and chapter[1]==group then first=i end
        local holder=Card.frame(roll,"Section_"..(album and i or chapter[1]),0,(i-1)*600,1586,600)
        local banner=Card.paper(holder,"Heading","strip",323,8,940,99)
        banner.ImageColor3=not album and chapter[1]>14 and Color3.fromHex("FFE498") or cream
        local heading=album and ("Album goals   /   "..chapter.label) or chapter[2].."   /   "..chapter[3]
        word(banner,heading,55,9,830,80,50,nil,blue)
        UI.image(banner,"LeftPin",A.hud.pinRed,10,19,43,43)
        UI.image(banner,"RightPin",A.hud.pinRed,887,19,43,43)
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
            strip(section,if i==10 then "Trails" else "Skin sets",1285,8,292,95,"green",function() jump(target) end)
        end
    end
    local prev=strip(page,"< Up",162,852,352,103,"blue",function() jump(at-1) end)
    local pageLabel=note(page,"",530,856,387,94,cream,43)
    local _,caption=strip(page,"Jump",933,852,450,103,"green",function()
        if album then jump(at<#sections and #sections or 1) return end
        jump(if at<5 then 5 elseif at<7 then 7 else 1)
    end)
    local nextRow=strip(page,"Down >",1399,852,352,103,"blue",function() jump(at+1) end)
    local function update()
        if not roll.Parent or roll.AbsoluteCanvasSize.Y<=0 then return end
        local pos=roll.CanvasPosition.Y/roll.AbsoluteCanvasSize.Y*#sections
        at=math.clamp(math.floor(pos+.5)+1,1,#sections)
        if math.abs(pos-at+1)<.34 then
            for _,id in unread[at] do seen[id]=true end
        end
        pageLabel.Text="Row "..at.." of "..#sections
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
