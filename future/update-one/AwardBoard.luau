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
return function(page,awards,selected,go,word,strip,note,newGroups,seen,wear)
    local group=selected or 1
    local dev=game.Players.LocalPlayer:GetAttribute("DevAll")
    strip(page,"My profile",163,114,363,99,"blue",function() go(1) end)
    note(page,"Achievements",602,110,716,108,cream,74)
    note(page,awards.total.." / "..#goals.rows.." titles",1377,120,362,88,cream,47)
    for i,name in goals.groups do
        strip(page,name,163+(i-1)*401,246,389,100,i==group and "yellow" or newGroups[i] and "green" or "blue",function() go(9,i) end)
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
        UI.image(card,"Illustration",art[index],194,53,127,124).ScaleType=Enum.ScaleType.Fit
        word(card,row.title,43,181,429,61,55,nil,earned and green or blue)
        word(card,row.task,40,247,435,51,42)
        if earned and not dev then
            if not seen[row.id] then
                word(card,"New!",332,68,132,63,48,nil,green)
                seen[row.id]=true
            end
            strip(card,worn and "Remove title" or "Wear title",76,318,363,92,worn and "yellow" or "green",function()
                wear(worn and "" or row.id)
            end)
        else
            local n=math.min(awards.counts[row.key] or 0,row.goal)
            word(card,earned and "Earned" or (n.." / "..row.goal),70,314,375,73,54,nil,earned and green or blue)
        end
    end
    local title=goals.title(awards.wear)
    local footer=if dev then "Switch to the level account to wear titles."
        elseif title~="" then "Wearing  "..title.."   /   Shown under your pilot name"
        else "Earn a title to wear under your pilot name."
    note(page,footer,321,863,1278,93,cream,45)
end
