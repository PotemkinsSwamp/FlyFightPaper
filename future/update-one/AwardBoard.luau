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
    local function meter(y,taskName,key,target)
        local done=math.min(awards.counts[key] or 0,target)
        local tint=done==target and green or blue
        word(card,taskName,32,y,451,46,40)
        local track=UI.image(card,"Track",A.hangar.bar.empty,54,y+61,209,23)
        track.ScaleType=Enum.ScaleType.Stretch
        if done>0 then
            local fill=UI.image(card,"Progress",done==target and A.hangar.bar.green or A.hangar.bar.blue,54,y+61,209*done/target,23)
            fill.ScaleType=Enum.ScaleType.Stretch
        end
        word(card,count(done).." / "..count(target),270,y+47,193,49,41,nil,tint)
    end
    meter(row.stat and 188 or 242,row.task,row.key,row.goal)
    if row.stat then meter(303,row.feat,row.stat,row.times) end
end
return function(page,awards,selected,go,word,strip,note,newGroups,seen,wear)
    local group=selected or 1
    local career=group>4
    local dev=game.Players.LocalPlayer:GetAttribute("DevAll")
    strip(page,"My profile",163,114,317,99,"blue",function() go(1) end)
    for tier,name in {"Starter titles","Career goals"} do
        local active=(tier==2)==career
        local first=tier==1 and 1 or 5
        local fresh
        for i=first,first+3 do if newGroups[i] then fresh=i break end end
        strip(page,name,513+(tier-1)*434,114,423,99,active and "yellow" or fresh and "green" or "blue",function()
            go(9,fresh or first)
        end)
    end
    note(page,awards.total.." / "..#goals.rows.." titles",1405,119,349,88,cream,47)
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
