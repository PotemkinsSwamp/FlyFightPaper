-- After the Bell, an offline sticker book with a shared stage for both tracks.
local root=game.ReplicatedStorage.FlyFightPaper
local Pass=require(root.Trial.FlightPass)
local remote=root.Trial:WaitForChild("PassRequest")
local A=require(root.Shared.UIAssets)
local UI=require(script.Parent.PaperUI)
local player=game.Players.LocalPlayer
local blue=Color3.fromHex("203D75")
local green=Color3.fromHex("12553E")
local brick=Color3.fromHex("893622")
local cream=Color3.fromHex("FFF6DB")
local gold=Color3.fromHex("FFE49C")
local mint=Color3.fromHex("CCF3E1")
local white=Color3.fromHex("F2F7FF")
local function num(n)
    return (tostring(n):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))
end
local function paper(parent,id,x,y,w,h,tint,wide)
    local card=UI.image(parent,id,wide and A.mainmenu.cardWhite or A.shop.itemSquare,x,y,w,h)
    card.ImageColor3=tint or cream
    card.ScaleType=Enum.ScaleType.Stretch
    return card
end
local function text(parent,value,x,y,w,h,size,color)
    local label=UI.ink(parent,"Ink",value,x,y,w,h,size)
    label.TextColor3=color or UI.INK
    label.UIStroke.Color=label.TextColor3
    UI.fitWords(label,w)
    return label
end
local function button(parent,id,caption,tint,x,y,w,h,callback)
    return UI.button(parent,id,A.mainmenu.strip[tint],caption,x,y,w,h,0,callback,math.floor(h*.57),true)
end
local function art(parent,row,x,y,w,h)
    local image
    if row.kind=="paper" then
        image=row.amount>=400 and A.shop.iconPaperBox or row.amount>=200 and A.shop.iconPaperPile or A.shop.iconPaperSmall
    elseif row.kind=="boost" then
        image=row.id=="xp" and A.shop.iconClockStar or A.shop.iconClockPaper
    elseif row.kind=="chest" then
        image=A.hangarShelf.chestPrints[row.id].half.image
    elseif row.label:find("trail") and not row.bundle then image=A.shop.sparkle
    elseif row.label:find("skin") or row.bundle then image=A.mainmenu.plane
    elseif row.label=="Title" then image=A.results.goldStar
    elseif row.label=="Emote" then image=A.mainmenu.smiley
    elseif row.label:find("effect") then image=A.shop.burstNew
    else image=A.shop.iconGiftBox end
    return UI.image(parent,"Sticker",image,x,y,w,h)
end

return function(gui,home,chests)
    local cover,sheet=UI.screen(gui,"FlightPass",A.mainmenu.bg)
    local self={frame=cover}
    local data,body,mode,item,track,first,busy,notice
    local draw,send
    local function go(to)
        mode=to
        notice=nil
        draw()
    end
    local function blocked()
        if player:GetAttribute("DevAll") then return "Switch to the level account to test rewards." end
        if player:GetAttribute("InMatch") then return "Leave the match to use test controls." end
    end
    local function jump(n)
        first=1+math.floor((math.clamp(n,1,50)-1)/5)*5
    end
    local function openShelf(id)
        chests(id or (data.stock.golden_star>0 and "golden_star" or "paper"))
    end
    local function note(value,x,y,w,h,tint,size,ink)
        local card=paper(body,"Note",x,y,w,h,tint,true)
        text(card,value,18,3,w-36,h-6,size or 42,ink)
        return card
    end
    local function nav(id,title,tint,x,y,w,h,callback)
        return button(body,id,title,tint,x,y,w,h,function() if not busy then callback() end end)
    end
    local function header()
        nav("PassBack",mode=="book" and "Back" or "Rewards","blue",160,117,310,91,function()
            if mode=="book" then home() else go("book") end
        end)
        note("Flight Pass   /   After the Bell",493,104,937,116,cream,69,blue)
        note(data.day<=42 and "Day "..data.day.." of 42" or data.day<=49 and "Break time" or "Season over",
            1453,120,308,86,gold,49)
    end
    local function slot(n,t,x,y)
        local row=Pass.rows[n][t]
        local got=n<=(t==1 and data.free or data.paid)
        local card=paper(body,"Slot"..n.."_"..t,x,y,245,214,got and mint or t==1 and white or gold)
        art(card,row,64,15,117,96)
        if got then UI.image(card,"Check",A.settings.check,183,16,42,42) end
        text(card,row.name,17,110,211,50,44,t==1 and blue or brick)
        text(card,row.label,17,158,211,40,34)
        local hit=Instance.new("TextButton")
        hit.Name=(t==1 and "Free" or "Premium")..n
        hit.Size=UDim2.fromScale(1,1)
        hit.BackgroundTransparency=1
        hit.Text=""
        hit.ZIndex=15
        hit.Parent=card
        hit.Activated:Connect(function()
            if busy then return end
            item,track=n,t
            go("detail")
        end)
    end
    local function book()
        local stage=data.stage
        local closed=data.day>42
        local summary=if closed then "Season closed   /   You keep your rewards"
            elseif stage==50 then "Stage 50 complete!    "..num(data.xp).." pass XP"
            else "Stage "..stage.."    /    "..num(data.xp-Pass.threshold[stage]).." of "..num(Pass.threshold[stage+1]-Pass.threshold[stage]).." XP to Stage "..(stage+1)
        note(summary,162,234,934,82,white,46,blue)
        nav("Rules","How to earn","green",1111,231,329,88,function() go("rules") end)
        nav("Wallet","My prizes","blue",1454,231,307,88,function() go("wallet") end)
        note("Stages",163,335,284,60,cream,37)
        local free=paper(body,"FreeTrack",161,407,287,214,mint)
        text(free,"Free",17,27,253,78,70,green)
        text(free,"Everyone",15,110,257,55,45)
        local premium=paper(body,"PremiumTrack",161,633,287,214,gold)
        text(premium,"Premium",16,16,255,66,51,brick)
        if data.premium or closed then
            text(premium,data.premium and "Active" or "Closed",21,103,245,68,50,green)
        else
            text(premium,"No charge",15,81,257,42,35)
            button(premium,"PremiumInfo","Try Premium","green",17,126,253,70,function() go("premium") end)
        end
        for k=0,4 do
            local n,x=first+k,466+k*262
            local stageCard=note("Stage "..n,x,335,245,60,n<=stage and mint or n==stage+1 and gold or cream,37,n<=stage and green or blue)
            if n==stage+1 and not closed then UI.image(stageCard,"Pin",A.hud.pinRed,13,13,28,28) end
            slot(n,1,x,407)
            slot(n,2,x,633)
        end
        nav("Previous","Previous","blue",160,876,289,93,function() first=first==1 and 46 or first-5 go("book") end)
        nav("TestTools","FlightTest","red",466,876,306,93,function() go("tools") end)
        nav("Chests","Chests","green",787,876,291,93,function() openShelf() end)
        nav("Current","My stage","yellow",1094,876,340,93,function() jump(math.max(1,data.stage)) go("book") end)
        nav("Next","Next","blue",1450,876,311,93,function() first=first==46 and 1 or first+5 go("book") end)
    end
    local function panel(title)
        local card=paper(body,"Page",291,250,1338,610,cream)
        text(card,title,60,47,1218,91,72,blue)
        return function(i,msg,tint)
            text(card,msg,80,143+64*(i-1),1178,60,47,tint)
        end
    end
    local function center(id,title,tint,fn)
        nav(id,title,tint,639,717,642,100,fn)
    end
    local function detail()
        local row=Pass.rows[item][track]
        local got=item<=(track==1 and data.free or data.paid)
        local card=paper(body,"Detail",372,256,1176,612,track==1 and white or gold)
        text(card,(track==1 and "Free" or "Premium").."   /   Stage "..item,45,44,1086,67,56,blue)
        art(card,row,463,117,250,164)
        text(card,row.name,45,291,1086,76,67,brick)
        text(card,row.label.."    /    "..num(Pass.threshold[item]).." pass XP",55,370,1066,55,45)
        local msg=if row.kind=="look" and row.id~="pass_ace" then
                (got and "Reserved. " or "").."Season artwork is coming later."
            elseif row.kind=="chest" then "Choose skins or trails at the chest shelf."
            elseif row.kind=="boost" then "Saved until you start it in My prizes."
            elseif row.kind=="paper" then "Added automatically to your Paper."
            else "Wear this title under your pilot name."
        text(card,msg,52,432,1072,54,44)
        if got and row.kind=="chest" then
            nav("ViewChest","Go to chest shelf","green",680,749,560,86,function() openShelf(row.id) end)
        elseif got and (row.kind=="boost" or row.id=="pass_ace") then
            nav("UseReward","My prizes","green",680,749,560,86,function() go("wallet") end)
        elseif not got and track==2 and not data.premium and data.day<=42 then
            nav("PreviewPremium","Try Premium free","green",680,749,560,86,function() go("premium") end)
        else
            text(card,got and "Earned" or data.day>42 and "Season closed" or "Reach Stage "..item,
                100,498,976,61,48,got and green or brick)
        end
    end
    local function tools()
        local line=panel("FlightTest shortcuts")
        line(1,blocked() or "Skip ahead and collect rewards for this Play session.")
        line(2,"Stage "..data.stage.."   /   "..num(data.xp).." pass XP   /   Day "..data.day,blue)
        if blocked() or data.day>42 then
            line(4,"Stop Play to reset the test pilot.",brick)
            return
        end
        local function shortcut(id,title,x,y,enabled)
            if enabled then
                nav("Test_"..id,title,"blue",x,y,387,90,function() send(id) end)
            else
                note(title.." done",x,y,387,90,mint,39,green)
            end
        end
        shortcut("match","Test match",367,545,data.stage<50)
        shortcut("next","Next stage",767,545,data.stage<50)
        shortcut("day","Next day",1167,545,data.day<42)
        shortcut("half","Stage 25",367,661,data.stage<25)
        shortcut("gold","Stage 48",767,661,data.stage<48)
        shortcut("finish","Stage 50",1167,661,data.stage<50)
        nav("EndReview","Preview season end","red",635,885,650,90,function() go("end") end)
    end
    local function wallet()
        local line=panel("My prizes")
        line(1,num(data.paper).." Paper in wallet    /    "..num(data.xp).." pass XP")
        line(2,"Saved boosts     "..data.bank.paper.." min Paper     "..data.bank.xp.." min pilot XP",blue)
        line(3,"Chests    "..data.stock.paper.." Paper    "..data.stock.sticker.." Sticker    "..data.stock.blue_ribbon.." Blue Ribbon    "..data.stock.golden_star.." Golden Star")
        local owned=0
        for _ in data.items do owned+=1 end
        line(4,owned.." season items earned. New artwork is reserved.",green)
        line(5,blocked() or notice or "Tap a saved boost to start up to 15 minutes.")
        if not blocked() then
            if data.bank.paper>0 then nav("UsePaper","Start 2x Paper","green",366,730,395,87,function() send("usePaper") end) end
            if data.bank.xp>0 then nav("UseXP","Start 2x pilot XP","green",772,730,395,87,function() send("useXP") end) end
            if data.items.pass_ace then
                nav("WearTitle",data.worn and "Remove title" or "Wear title","blue",1178,730,380,87,function() send(data.worn and "remove" or "wear") end)
            end
        end
        nav("ChestShelf","Chest shelf","yellow",685,882,550,97,function() openShelf() end)
    end
    local function premium()
        local line=panel("Try Premium")
        line(1,"Free in FlightTest. No Robux or purchase prompt.",green)
        line(2,"Get both rows through Stage 50 as you play.")
        line(3,data.stage==0 and "Both tracks start together at Stage 1." or "Receive "..data.stage.." past Premium rewards right away.",blue)
        line(4,"Stage 48 includes a Golden Star chest with random loot.")
        line(5,blocked() or "This test reserves the new cosmetics until the art is ready.")
        if not blocked() then center("GetPremium","Activate for free","green",function() send("premium") end) end
    end
    function draw()
        if body then body:Destroy() end
        body=Instance.new("Frame")
        body.Name="Book"
        body.BackgroundTransparency=1
        body.Size=UDim2.fromScale(1,1)
        body.Parent=sheet
        header()
        if mode=="book" then book()
        elseif mode=="tools" then tools()
        elseif mode=="detail" then detail()
        elseif mode=="wallet" then wallet()
        elseif mode=="premium" then premium()
        elseif mode=="end" then
            local line=panel("Skip to the week off?")
            line(1,"This closes the pass for the rest of this Play session.")
            line(2,"You keep every reward you already earned.",green)
            line(3,"Restart Play for a fresh pilot and season.")
            center("EndSeason","Start the break","red",function() send("end") end)
        elseif mode=="receipt" then
            local line=panel(notice or "Rewards added")
            line(1,data.last,green)
            line(2,"Stage "..data.stage.."    /    "..num(data.xp).." pass XP")
            line(3,num(data.paper).." Paper in your wallet")
            line(4,data.stock.golden_star>0 and "Golden Star chest ready at the chest shelf!" or "Find saved boosts and items in My prizes.",blue)
            center("Continue","See rewards","green",function() go("book") end)
        else
            local line=panel("How to earn pass XP")
            line(1,"First completed match each day    +600 XP",green)
            line(2,"Each later completed match    +200 XP")
            line(3,"Daily mission    +250 XP      Weekly mission    +1,000 XP")
            line(4,"Six weeks to play, then a week off. Rewards arrive automatically.")
            line(5,"Pilot XP and Prestige never change your pass.",blue)
            center("SeeTest","Try test progress","blue",function() go("tools") end)
        end
    end
    function send(command)
        if busy then return end
        busy=true
        local before=data
        local ok,nextState=pcall(remote.InvokeServer,remote,command,data.rev)
        busy=false
        if not ok or not nextState or nextState.rev==before.rev then
            if ok and nextState then data=nextState end
            go("book")
            return
        end
        data=nextState
        if mode=="wallet" then notice=data.last
        else
            jump(data.stage)
            mode="receipt"
            notice=if command=="premium" then "Premium active!" elseif command=="end" then "Season closed"
                elseif command=="day" then "New test day" else "+"..num(data.lastXP).." pass XP"
        end
        draw()
    end
    function self.open()
        data=remote:InvokeServer("read")
        if not data then return end
        jump(math.max(1,data.stage))
        go("book")
    end
    function self.update() end
    player:GetAttributeChangedSignal("PassRevision"):Connect(function()
        if not cover.Visible or busy or not data then return end
        local ok,s=pcall(remote.InvokeServer,remote,"read")
        if ok and s and not busy and cover.Visible and s.rev>data.rev then
            data=s
            draw()
        end
    end)
    return self
end
