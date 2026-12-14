-- The combined FlightTest reuses the menu's corkboard and paper controls.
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
    ribbon.ScaleType=Enum.ScaleType.Stretch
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
    for pos=1,3 do
        local index=(group-1)*3+pos
        local row=goals.rows[index]
        local earned=awards.earned[row.id]
        local worn=awards.wear==row.id
        local card=UI.image(page,"Award_"..row.id,A.shop.itemSquare,161+(pos-1)*541,377,515,450)
        card.ScaleType=Enum.ScaleType.Stretch
        card.ImageColor3=earned and mint or cream
        UI.image(card,"Pin",A.hud.pinRed,239,9,37,37).ZIndex=4
        if career then
            careerCard(card,row,awards,word,earned)
        else
            UI.image(card,"Illustration",art[index],194,53,127,124).ScaleType=Enum.ScaleType.Fit
            word(card,row.title,43,181,429,61,55,nil,earned and green or blue)
            word(card,row.task,40,247,435,51,42)
        end
        if earned and not dev then
            if not seen[row.id] then
                if not career then word(card,"New!",332,68,132,63,48,nil,green) end
                seen[row.id]=true
            end
            strip(card,worn and "Remove title" or "Wear title",76,318,363,92,worn and "yellow" or "green",function()
                wear(worn and "" or row.id)
            end)
        elseif not career then
            local n=math.min(awards.counts[row.key] or 0,row.goal)
            word(card,earned and "Earned" or (n.." / "..row.goal),70,314,375,73,54,nil,earned and green or blue)
        end
    end
    local title=goals.title(awards.wear)
    local footer=if dev then "Switch to the level account to wear titles."
        elseif group>=7 then "Meet both goals in matches with opponents. Cosmetic art comes later."
        elseif career then "Match goals need opponents. Earn titles now. Decorations come later."
        elseif title~="" then "Wearing  "..title.."   /   Shown under your pilot name"
        else "Earn a title to wear under your pilot name."
    note(page,footer,194,854,1532,104,cream,45)
end
