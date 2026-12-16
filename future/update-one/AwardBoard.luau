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
    word(card,row.title,38,42,439,62,53,nil,ink)
    local ribbon=UI.image(card,"Prize",A.mainmenu.cardWhite,37,114,441,62)
    ribbon.ScaleType=Enum.ScaleType.Crop
    ribbon.ImageColor3=Color3.fromHex("FFDF8B")
    word(ribbon,row.item.."  /  "..row.place,14,6,413,48,38,nil,Color3.fromHex("563114"))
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
return function(page,awards,selected,go,word,strip,note,newGroups,seen,wear)
    local group=selected or 1
    local album=group>8
    local career=group>4 and not album
    local dev=game.Players.LocalPlayer:GetAttribute("DevAll")
    strip(page,"My profile",163,114,317,99,"blue",function() go(1) end)
    for tier,name in {"Starter titles","Career goals","Album goals"} do
        local first=1+(tier-1)*4
        local active=album and tier==3 or group>=first and group<first+4
        local fresh
        for i=first,first+3 do if newGroups[i] then fresh=i break end end
        strip(page,name,497+(tier-1)*312,114,304,99,active and "yellow" or fresh and "green" or "blue",function()
            go(9,fresh or first)
        end)
    end
    if album then
        local book=require(root.Trial.PilotCollection)
        local Card=require(script.Parent.PilotCard)
        local entries={}
        local total=0
        for _,list in {book.cards,book.stamps} do
            for _,item in list do
                if item.goal then
                    entries[item.goal]=item
                    if awards.earned[item.goal] then total+=1 end
                end
            end
        end
        note(page,total.." / "..#goals.album.." earned",1445,119,306,88,cream,44)
        for i,name in goals.albumGroups do
            strip(page,name,163+(i-1)*267,246,258,100,i+8==group and "yellow" or "blue",function() go(9,i+8) end)
        end
        local start=(group-9)*3
        local n=math.min(3,#goals.album-start)
        for pos=1,n do
            local row=goals.album[start+pos]
            local item=entries[row.id]
            local got=awards.earned[row.id]
            local card=UI.image(page,"Album_"..row.id,A.shop.itemSquare,161+(3-n)*270+(pos-1)*541,377,515,450)
            card.ScaleType=Enum.ScaleType.Stretch
            card.ImageColor3=got and mint or cream
            UI.image(card,"Pin",A.hud.pinRed,239,9,37,37).ZIndex=4
            word(card,row.title,35,51,445,58,50,nil,got and green or blue)
            local isCard=string.find(row.id,"album_card_",1,true)
            local w=isCard and 395 or 102
            Card.sprite(card,"Prize",item,(515-w)/2,117,w,102)
            word(card,item.name..(isCard and " card" or " stamp"),33,225,449,50,42)
            word(card,row.task,31,282,453,54,41)
            local done=math.min(awards.counts[row.key] or 0,row.goal)
            word(card,got and "Earned" or done.." / "..row.goal,45,339,425,71,56,nil,got and green or blue)
        end
        local footer="Your album progress stays through every season and Prestige."
        if group==10 then
            local found={}
            for i,name in goals.vents do if awards.counts["vent"..i] then table.insert(found,name) end end
            footer=#found>0 and ("Found   /   "..table.concat(found,"   /   ")) or "Look inside the ceiling vents in Classroom City."
        elseif group==11 then
            local found={}
            for i,name in {"Far left","Left","Middle","Right","Far right"} do
                if awards.counts["lab"..i] then table.insert(found,name) end
            end
            footer=#found>0 and ("Lab planets   /   "..table.concat(found,"   /   ")) or "Fly close to the planets. The two on the ends swing!"
        end
        note(page,footer,194,854,1532,104,cream,45)
        return
    end
    note(page,awards.total.." / "..#goals.rows.." titles",1445,119,306,88,cream,47)
    for i=1,4 do
        local target=i+(career and 4 or 0)
        strip(page,goals.groups[target],163+(i-1)*401,246,389,100,target==group and "yellow" or newGroups[target] and "green" or "blue",function() go(9,target) end)
    end
    local entries={}
    for i,row in goals.rows do
        if row.group==group then table.insert(entries,i) end
    end
    local pitch=1623/#entries
    local w=pitch-26
    for pos,index in entries do
        local row=goals.rows[index]
        local earned=awards.earned[row.id]
        local worn=awards.wear==row.id
        local card=UI.image(page,"Award_"..row.id,A.shop.itemSquare,161+(pos-1)*pitch,career and 377 or 402,w,career and 450 or 400)
        card.ScaleType=Enum.ScaleType.Stretch
        local mystery=row.hint and not earned
        card.ImageColor3=earned and mint or (mystery and Color3.fromHex("BCDFFA") or cream)
        UI.image(card,"Pin",A.hud.pinRed,w/2-19,9,37,37).ZIndex=4
        if career then
            careerCard(card,row,awards,word,earned)
        else
            local symbol=UI.image(card,"Illustration",art[index] or A.results.goldStar,w/2-56,48,112,106,-7)
            symbol.ScaleType=Enum.ScaleType.Fit
            if mystery then
                symbol.ImageColor3=Color3.fromHex("203365")
                word(card,"?",w/2-32,63,64,76,68,nil,cream)
            end
            word(card,mystery and "Hidden title" or row.title,22,158,w-44,54,47,nil,earned and green or blue)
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
                seen[row.id]=true
            end
            strip(card,worn and "Remove title" or "Wear title",career and 76 or 26,career and 318 or 285,career and 363 or w-52,career and 92 or 81,worn and "yellow" or "green",function()
                wear(worn and "" or row.id)
            end)
        elseif not career then
            local n=math.min(awards.counts[row.key] or 0,row.goal)
            word(card,earned and "Earned" or (n.." / "..row.goal),32,298,w-64,61,49,nil,earned and green or blue)
        end
    end
    local title=goals.title(awards.wear)
    local footer=if dev then "All titles available on this test account."
        elseif group>=7 then "Meet both goals in matches with opponents. Cosmetic art comes later."
        elseif career then "Match goals need opponents. Earn titles now. Decorations come later."
        elseif title~="" then "Wearing  "..title.."   /   Shown under your pilot name"
        else "Blue cards hold secrets. Follow the hints to reveal a title."
    note(page,footer,194,854,1532,104,cream,45)
end
