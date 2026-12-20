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
local function careerCard(card,row,awards,word,earned)
    local ink=earned and green or blue
    word(card,row.title,38,row.fold and 30 or 42,439,62,53,nil,ink)
    local ribbon=UI.image(card,"Prize",A.mainmenu.cardWhite,37,row.fold and 94 or 114,441,row.fold and 88 or 62)
    ribbon.ScaleType=Enum.ScaleType.Crop
    ribbon.ImageColor3=Color3.fromHex("FFDF8B")
    if row.fold then
        word(ribbon,row.item.." skin",12,2,417,42,36,nil,Color3.fromHex("563114"))
        word(ribbon,"+ "..row.fold.." fold effect",12,43,417,40,33,nil,Color3.fromHex("563114"))
    else
        word(ribbon,(row.look and row.place.."  /  " or "Planned  /  ")..row.item,14,6,413,48,38,nil,Color3.fromHex("563114"))
    end
    if earned then
        word(card,"Title earned!",45,198,425,60,48,nil,green)
        word(card,row.fold and "Equip separately in Looks" or row.look and "Equip in Looks > "..row.place.."s" or "Cosmetic reserved",45,254,425,50,37)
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
local function bonusCard(card,row,awards,word,earned)
    local chest=row.bonus.chest
    local icon=chest and A.hangarShelf.chestPrints[chest].half.image or A.shop.iconPaperPile
    word(card,row.title,35,45,436,61,54,nil,earned and green or blue)
    local tab=require(script.Parent.PilotCard).paper(card,"Bonus","ticket",51,110,405,106)
    tab.ImageColor3=Color3.fromHex("FFDB76")
    UI.image(tab,"Prize",icon,24,16,79,74,-5).ScaleType=Enum.ScaleType.Fit
    word(tab,"+ "..goals.bonusText(row),106,14,274,78,43,nil,Color3.fromHex("503013"))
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
local function drawRow(holder,group,awards,word,strip,seen,wear,dev,unseen)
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
            if row.bonus then bonusCard(card,row,awards,word,earned) else careerCard(card,row,awards,word,earned) end
        else
            local symbol=UI.image(card,"Illustration",art[index] or A.results.goldStar,w/2-56,48,112,106,-7)
            symbol.ScaleType=Enum.ScaleType.Fit
            if mystery then
                symbol.ImageColor3=Color3.fromHex("203365")
                word(card,"?",w/2-32,63,64,76,68,nil,cream)
            end
            word(card,row.title,22,158,w-44,54,47,nil,earned and green or blue)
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
                if not career then word(card,"New!",w-97,54,70,48,35,nil,green) end
                table.insert(unseen,row.id)
            end
            strip(card,worn and "Remove title" or "Wear title",career and 76 or 26,career and 318 or 285,career and 363 or w-52,career and 92 or 81,worn and "yellow" or "green",function()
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
    local Card=require(script.Parent.PilotCard)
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
            drawRow(holder,chapter[1],awards,word,strip,seen,wear,dev,list)
        end
    end
    local at=first
    local function jump(n)
        if roll.AbsoluteCanvasSize.Y<=0 then return end
        local y=roll.AbsoluteCanvasSize.Y/#sections*(math.clamp(n,1,#sections)-1)
        roll.CanvasPosition=Vector2.new(0,y)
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
