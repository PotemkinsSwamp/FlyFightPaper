-- Player-facing Flight Pass. All prices use the isolated Studio checkout.
local root=game.ReplicatedStorage.FlyFightPaper
local Pass=require(root.Trial.FlightPass)
local remote=root.Trial:WaitForChild("PassRequest")
local UI=require(script.Parent.PaperUI)
local Track=require(script.Parent.PassTrack)
local A=require(root.Shared.UIAssets)
local player=game.Players.LocalPlayer
local prefix="rbxasset://textures/firstfold_vault_paper/Flight"
local cream,gold,mint=Color3.fromHex("FFF2D8"),Color3.fromHex("FFDB78"),Color3.fromHex("BAF3D6")
local function num(n) return UI.commas(n) end
local function image(parent,id,asset,x,y,w,h,angle)
    local uri=asset:find("://",1,true) and asset or prefix..asset..".png"
    return UI.image(parent,id,uri,x,y,w,h,angle or 0)
end
local function text(parent,value,x,y,w,h,size,loud)
    local label=UI.words(parent,"Words",value,x,y,w,h,size)
    label.TextXAlignment=Enum.TextXAlignment.Center
    if loud then UI.loud(label) end
    UI.fitWords(label,w)
    return label
end
local function sheet(parent,id,x,y,w,h,tint,angle)
    local p=image(parent,id,A.shop.itemSquare,x,y,w,h,angle)
    p.ImageColor3=tint or cream
    p.ScaleType=Enum.ScaleType.Stretch
    return p
end
local function art(parent,row,x,y,w,h)
    if row.label=="Pilot card" or row.label=="Stamp" or row.label=="Card + stamp" then
        local book=require(root.Trial.PilotCollection)
        local isCard=row.label~="Stamp"
        for _,v in (isCard and book.cards or book.stamps) do
            if v.id==row.id then
                local width=isCard and w or math.min(w,h)
                local height=isCard and w/4 or width
                local card=require(script.Parent.PilotCard)
                local pic=card.sprite(parent,"Sticker",v,x+(w-width)/2,y+(h-height)/2,width,height)
                if row.bundle then
                    local size=math.min(w*.39,h*.78)
                    for _,stamp in book.stamps do
                        if stamp.id==row.bundle then
                            card.sprite(parent,"BundleStamp",stamp,x+w-size*.93,y+(h-size)/2,size,size,6)
                        end
                    end
                end
                return pic
            end
        end
    end
    local icon
    if row.kind=="paper" then
        icon=row.amount>=400 and A.shop.iconPaperBox or row.amount>=200 and A.shop.iconPaperPile or A.shop.iconPaperSmall
    elseif row.kind=="boost" then icon=row.id=="xp" and A.shop.iconClockStar or A.shop.iconClockPaper
    elseif row.kind=="chest" then icon=A.hangarShelf.chestPrints[row.id].half.image
    elseif row.label:find("trail") and not row.bundle then icon=A.shop.sparkle
    elseif row.label:find("skin") or row.bundle then icon=A.mainmenu.plane
    elseif row.label=="Title" then icon=A.results.goldStar
    elseif row.label=="Emote" then icon=A.mainmenu.smiley
    elseif row.label:find("effect") then icon=A.shop.burstNew
    else icon=A.shop.iconGiftBox end
    local base=image(parent,"Sticker",icon,x,y,w,h)
    if row.bundle then image(parent,"Star",A.results.goldStar,x+w*.69,y+h*.6,w*.35,h*.4,-8) end
    return base
end
return function(gui,home,chests)
    local cover,sheetFrame=UI.screen(gui,"FlightPass",{})
    local page=Instance.new("Frame")
    page.Name="Notebook"
    page.Size=UDim2.fromOffset(1920,1080)
    page.AnchorPoint=Vector2.new(.5,.5)
    page.Position=UDim2.fromScale(.5,.5)
    page.BackgroundTransparency=1
    Instance.new("UIScale",page)
    page.Parent=sheetFrame
    require(script.Parent.ToyboxScene)(cover,page,A.mainmenu.plane,prefix)
    image(page,"Book","Book",0,0,1920,1080)
    local self={frame=cover}
    local data,body,mode,item,track,offset,busy,notice
    local draw,send
    local function go(to)
        mode=to
        notice=nil
        draw()
    end
    local function focus(n)
        offset=math.max(0,n-3)
    end
    local function shelf(id)
        chests(id or (data.stock.golden_star>0 and "golden_star" or "paper"))
    end
    local function blocked()
        if player:GetAttribute("DevAll") then return "Switch to the level account first." end
        if player:GetAttribute("InMatch") then return "Return to the main menu first." end
    end
    local function nav(id,title,tint,x,y,w,h,callback)
        return UI.button(body,id,A.mainmenu.strip[tint],title,x,y,w,h,0,function()
            if not busy then callback() end
        end,math.floor(h*.57),true)
    end
    local function paid(id,caption,price,x,y,w,h,size,callback)
        return UI.robuxButton(body,id,x,y,w,h,caption,num(price),size,function()
            if not busy then callback() end
        end)
    end
    local function slip(id,words,x,y,w,h,color,size,angle)
        local c=sheet(body,id,x,y,w,h,color,angle)
        text(c,words,20,1,w-40,h-3,size,true)
        return c
    end
    local function header()
        image(body,"PassLogo","Logo",370,6,833,173)
        nav("PassBack",mode=="book" and "Back" or "Rewards","blue",64,42,292,105,function()
            if mode=="book" then home() else go("book") end
        end)
        local name=sheet(body,"Season",1230,28,603,128,cream,1)
        image(name,"Star",A.results.goldStar,26,28,67,67,-9)
        text(name,"Toybox Takeover",104,6,460,64,51,true)
        text(name,data.day<=42 and "Day "..data.day.." of 42" or data.day<=49 and "Season break" or "Season over",98,69,469,47,39)
    end
    local function book()
        local stage=data.stage
        local closed=data.day>42
        local earned=Pass.threshold[stage]
        local summary=if closed then "Season closed" elseif stage==50 then "All 50 stages complete!"
            else num(data.xp-earned).." / "..num(Pass.threshold[stage+1]-earned).." XP to Stage "..(stage+1)
        text(body,summary,148,199,651,82,53,true)
        nav("Rules","How to earn","blue",837,194,306,93,function()go("rules")end)
        nav("Wallet","My prizes","blue",1164,194,290,93,function()go("wallet")end)
        nav("Chests","Chests","yellow",1479,194,321,93,function()shelf()end)
        local move=Track(body,data,offset,text,image,art,function(n,t)
            item,track=n,t
            go("detail")
        end,function(x) offset=x end)
        local function label(id,caption,sub,asset,y)
            local panel=image(body,id,asset,172,y,218,198)
            text(panel,caption,14,46,190,68,53,true)
            text(panel,sub,17,112,184,48,36)
        end
        label("FreeTrack","Free","Everyone","Free",312)
        label("GoldTrack","Premium",data.premium and "Active" or closed and "Closed" or "Locked","Plus",596)
        for _,dir in {-1,1} do
            local arrow=nav(dir<0 and "Previous" or "Next",dir<0 and "<" or ">","blue",
                dir<0 and 184 or 284,519,94,77,function() move(dir*3) end)
            arrow.Image=A.hangar.cardSquare
            arrow.ImageColor3=Color3.fromHex("76BDEB")
            arrow.ScaleType=Enum.ScaleType.Stretch
        end
        if closed then
            slip("Closed","The season is over. Your prizes are yours to keep.",300,893,1310,124,cream,55,0)
            return
        end
        if data.premium then
            slip("Active","Premium active",78,910,457,109,mint,48,-1)
        else
            paid("BuyPremium","Buy Premium",Pass.premiumPrice,58,889,525,134,49,function()go("premium")end)
        end
        local prompt=sheet(body,"Benefits",614,887,715,147,cream,-.6)
        image(prompt,"Tape",A.ingame.tapeLabel,252,-7,207,28,-3)
        text(prompt,data.premium and "Both rows are yours" or "Get past Premium prizes too!",26,25,663,58,48,true)
        local caption=if data.premium then "New rewards arrive as you play."
            elseif stage==0 then "Unlock both rows as you play."
            elseif stage==1 then "Collect the Stage 1 Premium reward."
            else "Collect Premium rewards for Stages 1 to "..stage.."."
        text(prompt,caption,21,81,673,49,37)
        local offer=Pass.skip(data)
        if offer then
            paid("BuyStages","+"..offer.amount.." Stage"..(offer.amount==1 and "" or "s"),offer.price,1360,890,485,132,49,function()go("skip")end)
        else
            slip("Complete","Stage 50 reached!",1355,906,488,106,gold,49,1)
        end
    end
    local function panel(title,tint)
        local backing=sheet(body,"Backing",267,199,1385,626,tint or gold,-.7)
        local card=sheet(body,"Page",287,210,1346,600,cream,.4)
        for _,x in {74,1079} do image(card,"Tape",A.ingame.tapeLabel,x,10,190,28,x<100 and -13 or 13) end
        text(card,title,75,46,1196,82,67,true)
        return function(i,msg,loud)
            text(card,msg,76,130+63*(i-1),1194,60,48,loud)
        end
    end
    local function center(id,title,tint,fn)
        nav(id,title,tint,644,673,632,99,fn)
    end
    local function detail()
        local row=Pass.rows[item][track]
        local got=item<=(track==1 and data.free or data.paid)
        local card=sheet(body,"Detail",377,203,1166,617,track==1 and mint or gold)
        image(card,"Tape",A.ingame.tapeLabel,422,-8,300,45,-3)
        text(card,(track==1 and "Free" or "Premium").."   /   Stage "..item,45,34,1076,67,59,true)
        art(card,row,456,109,254,161)
        text(card,row.name,40,279,1086,78,67,true)
        text(card,row.label.."    /    "..num(Pass.threshold[item]).." pass XP",55,363,1056,53,44)
        local msg=if row.label=="Pilot card" or row.label=="Stamp" or row.label=="Card + stamp" then
                (got and "Earned   /   " or "").."My profile   /   Pilot album"
            elseif item==Pass.bonusStage and track==1 then "Bonus title   /   "..Pass.bonusTitle
            elseif row.kind=="look" and row.id~="pass_ace" then
                (got and "Earned   /   " or "").."Season exclusive"
            elseif row.kind=="chest" then "Choose skins or trails at the chest shelf."
            elseif row.kind=="boost" then "Saved until you start it in My prizes."
            elseif row.kind=="paper" then "Added automatically to your Paper."
            else "Wear this title under your pilot name."
        text(card,msg,47,427,1072,53,43)
        if got and row.kind=="chest" then
            nav("ViewChest","Go to chest shelf","green",679,694,562,91,function()shelf(row.id)end)
        elseif got and (row.kind=="boost" or row.id=="pass_ace") then
            nav("UseReward","My prizes","green",679,694,562,91,function()go("wallet")end)
        elseif not got and track==2 and not data.premium and data.day<=42 then
            paid("PreviewPremium","Buy Premium",Pass.premiumPrice,682,690,556,94,42,function()go("premium")end)
        else
            text(card,got and "Earned" or data.day>42 and "Season closed" or "Reach Stage "..item,100,500,966,60,48,true)
        end
    end
    local function wallet()
        local line=panel("My prizes",mint)
        line(1,num(data.paper).." Paper in wallet    /    "..num(data.xp).." pass XP",true)
        line(2,"Boosts    "..data.bank.paper.." min Paper    "..data.bank.xp.." min pilot XP")
        line(3,"Chests    "..data.stock.paper.." Paper    "..data.stock.sticker.." Sticker    "..data.stock.blue_ribbon.." Blue Ribbon    "..data.stock.golden_star.." Golden Star")
        local owned=0
        for _ in data.items do owned+=1 end
        line(4,owned.." season items earned",true)
        line(5,blocked() or notice or "Tap a saved boost to start up to 15 minutes.")
        if not blocked() then
            if data.bank.paper>0 then nav("UsePaper","Start 2x Paper","green",365,684,384,84,function()send("usePaper")end) end
            if data.bank.xp>0 then nav("UseXP","Start 2x pilot XP","green",769,684,390,84,function()send("useXP")end) end
            if data.items.pass_ace then
                nav("WearTitle",data.worn and "Remove title" or "Wear title","blue",1176,684,375,84,function()send(data.worn and "remove" or "wear")end)
            end
        end
        nav("ChestShelf","Chest shelf","yellow",685,896,550,105,function()shelf()end)
    end
    local function checkout()
        local upgrade=mode=="premium"
        local offer=Pass.skip(data)
        if not upgrade and not offer then go("book") return end
        local line=panel(upgrade and "Unlock Premium" or ("Advance to Stage "..offer.to))
        if upgrade then
            line(1,"Collect the Premium row for this season.",true)
            line(2,if data.stage==0 then "Earn both rows as you reach each stage." elseif data.stage==1 then "Collect the first Premium prize now." else "Get all "..data.stage.." past Premium rewards immediately.")
            line(3,"Keep your current stage and pass XP.")
            line(4,"Stage 48 includes a Golden Star chest with random loot.")
        else
            line(1,"Stage "..data.stage.."   to   Stage "..offer.to,true)
            line(2,data.premium and "Get both rows for the stages you skip." or "Get Free rewards now. Premium is sold separately.")
            line(3,offer.to==50 and "This is the last purchase. Only remaining progress is priced." or "Later stages cost more. You keep your progress toward the next stage.")
            line(4,data.premium and data.stage<48 and offer.to>=48 and "Stage 48 includes a Golden Star chest with random loot." or "Your pilot level stays the same.")
        end
        line(5,blocked() or "FlightTest preview. You will not be charged.",true)
        if not blocked() then
            paid("Confirm","Confirm",upgrade and Pass.premiumPrice or offer.price,656,675,608,100,46,function()
                send(upgrade and "premium" or "skip")
            end)
        end
        nav("Cancel","Cancel","red",739,901,442,100,function()go("book")end)
    end
    function draw()
        if body then body:Destroy() end
        body=Instance.new("Frame")
        body.Name="PassContent"
        body.BackgroundTransparency=1
        body.Size=UDim2.fromScale(1,1)
        body.ZIndex=2
        body.Parent=page
        header()
        if mode=="book" then book()
        elseif mode=="detail" then detail()
        elseif mode=="wallet" then wallet()
        elseif mode=="premium" or mode=="skip" then checkout()
        elseif mode=="receipt" then
            local line=panel(notice or "Rewards added")
            line(1,data.last,true)
            line(2,"Stage "..data.stage.."    /    "..num(data.xp).." pass XP")
            line(3,num(data.paper).." Paper in your wallet")
            line(4,data.stock.golden_star>0 and "Golden Star chest ready at the chest shelf!" or "Saved boosts and items are in My prizes.")
            center("Continue","See rewards","green",function()go("book")end)
        else
            local line=panel("How to earn pass XP")
            line(1,"First completed match each day    +600 XP",true)
            line(2,"Each later completed match    +200 XP")
            line(3,"Daily mission    +250 XP      Weekly mission    +1,000 XP")
            line(4,"Six weeks to play. Earned rewards are added automatically.")
            line(5,"Pilot XP and Prestige never change your pass.")
            center("Current","Find my stage","blue",function()focus(data.stage) go("book")end)
        end
    end
    function send(command)
        if busy then return end
        busy=true
        local ok,s=pcall(remote.InvokeServer,remote,command,data.rev)
        busy=false
        if not ok or not s or not s.applied then
            if ok and s then data=s end
            go("book")
            return
        end
        data=s
        if mode=="wallet" then notice=data.last
        else
            focus(data.stage)
            mode="receipt"
            notice=command=="premium" and "Premium active!" or "Stages unlocked!"
        end
        draw()
    end
    function self.open()
        data=remote:InvokeServer("read")
        if not data then return end
        focus(data.stage)
        go("book")
    end
    function self.update() end
    local savedDev
    cover:GetPropertyChangedSignal("Visible"):Connect(function()
        local dev=gui:FindFirstChild("DevMenu")
        if not dev then return end
        if cover.Visible then savedDev=dev.Enabled dev.Enabled=false
        elseif savedDev~=nil then dev.Enabled=savedDev savedDev=nil end
    end)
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
