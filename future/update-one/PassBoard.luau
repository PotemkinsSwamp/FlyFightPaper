-- Player-facing Flight Pass. All prices use the isolated Studio checkout.
local root=game.ReplicatedStorage.FlyFightPaper
local Titles=require(root.Trial.PassTitles)
local Card=require(script.Parent.PilotCard)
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
-- Emote prints are keyed by act so a reward can move between stages.
local emoteCell={BearHug=0,YoYoPro=1,RobotMode=2,WindMeUp=3,JackAttack=4}
local emoteSheet="rbxasset://textures/flighttest_preview/EmoteProps.png"
local function art(parent,row,x,y,w,h)
    local cell=emoteCell[row.emote]
    if cell then
        local size=math.min(w,h)
        local print=image(parent,"EmotePrint",emoteSheet,x+(w-size)/2,y+(h-size)/2,size,size)
        print.ImageRectSize=Vector2.new(200,200)
        print.ImageRectOffset=Vector2.new(200*cell,0)
        return print
    end
    if row.label=="Fold effect" or row.extraPaper then
        local uri,offset,cell=require(script.Parent.HangarCustomize).foldPrint(row.id)
        if uri then
            local width=math.min(w*1.25,h*2)
            local pic=image(parent,"Sticker",uri,x+(w-width)/2,y+(h-width*.5)/2,width,width*.5)
            pic.ImageRectOffset,pic.ImageRectSize=offset,cell
            pic.ScaleType=Enum.ScaleType.Fit
            return pic
        end
    end
    local folder=if row.mystery then "CursedPlush" else ({toybox_playmat="Playmat",toybox_rush_hour="RushHour",toybox_wind_up_rex="WindUpRex/Stamped",toybox_cursed_plush="CursedPlush"})[row.id]
    if folder then
        local s=math.min(w,h)
        local uri="rbxasset://textures/firstfold_vault_paper/"..folder.."/Icon.png"
        if row.mystery then
            local shadow=Instance.new("ImageLabel")
            shadow.Name="Mystery"
            shadow.BackgroundTransparency=1
            shadow.Position=UDim2.fromOffset(x+(w-s)/2,y+(h-s)/2)
            shadow.Size=UDim2.fromOffset(s,s)
            shadow.ImageColor3=Color3.new(0,0,0)
            shadow.Image=uri
            shadow.Parent=parent
            return shadow
        end
        return image(parent,"Sticker",uri,x+(w-s)/2,y+(h-s)/2,s,s)
    end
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
    if row.kind=="both" then
        image(parent,"PaperClock",A.shop.iconClockPaper,x,y+h*.05,w*.63,h*.86,-8)
        return image(parent,"PilotClock",A.shop.iconClockStar,x+w*.4,y+h*.05,w*.63,h*.86,8)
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
    elseif row.extraPaper or row.label:find("effect") then icon=A.shop.burstNew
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
    local preview=require(script.Parent.PassPreview).new(cover,art,text,prefix)
    local data,body,mode,item,track,offset,busy,notice
    local draw,send,selected
    local function go(to)
        mode=to
        notice=nil
        draw()
    end
    local function titles(target)
        selected=target or Titles.get(data.worn) or Titles.at(math.clamp(math.floor(data.stage/10)*10,10,50))
        go("titles")
    end
    local function focus(n)
        offset=math.max(0,n-3)
    end
    local function shelf(id)
        chests(id or (data.stock.golden_star>0 and "golden_star" or "paper"))
    end
    local function blocked()
        if player:GetAttribute("DevAll") and mode~="titles" then return "Switch to the level account first." end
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
    -- Move the live header clear of Roblox's controls without restarting
    -- the preview or discarding the stage being inspected on resize.
    local function positionHeader(compact)
        if not body or not body.Parent then return end
        body.PassLogo.Position=UDim2.fromOffset((compact and 20 or 370)+833/2,6+173/2)
        body.PassBack.Position=UDim2.fromOffset((compact and 890 or 64)+292/2,42+105/2)
    end
    UI.onPhone(positionHeader)
    local function header()
        image(body,"PassLogo","Logo",0,6,833,173)
        nav("PassBack",mode=="book" and "Back" or "Rewards","blue",0,42,292,105,function()
            if mode=="book" then home() else go("book") end
        end)
        positionHeader(UI.isPhone())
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
        text(body,summary,155,199,523,82,51,true)
        nav("Rules","How to earn","blue",697,194,289,93,function()go("rules")end)
        nav("Wallet","My prizes","blue",1275,194,262,93,function()go("wallet")end)
        nav("Titles","Titles","green",1000,194,261,93,function()titles()end)
        nav("Chests","Chests","yellow",1550,194,250,93,function()shelf()end)
        local move=Track(body,data,offset,text,image,art,function(n,t)
            item,track=n,t
            go("detail")
        end,function(x) offset=x end,preview)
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
        local row=Pass.display(data,item,track)
        local got=item<=(track==1 and data.free or data.paid)
        local card=sheet(body,"Detail",231,198,1458,623,track==1 and mint or gold)
        image(card,"Tape",A.ingame.tapeLabel,561,-6,317,48,-3)
        preview.detail(card,row,track==2)
        text(card,(track==1 and "Free" or "Premium").."   /   Stage "..item,771,65,610,60,46)
        text(card,row.mystery and "Secret prize" or row.name,761,132,630,85,65,true)
        local role=if row.role=="leader" then "1st place" else "2nd or 3rd place"
        local label=if row.emote then role.." emote" elseif row.extraPaper then "Fold effect + "..num(row.extraPaper).." Paper" else row.label
        local set=row.bundle=="toybox_snap_attack" or row.bundle=="toybox_loose_threads"
        if set then label=if track==2 then "Secret skin" else "Legendary skin" end
        text(card,label.."    /    "..num(Pass.threshold[item]).." pass XP",754,231,644,57,39)
        local bonus=track==1 and Titles.at(item)
        local msg=if row.mystery then "We took the batteries out."
            elseif row.label=="Pilot card" or row.label=="Stamp" or row.label=="Card + stamp" then
                (got and "Earned   /   " or "").."My profile   /   Pilot album"
            elseif row.emote then (got and "Earned" or "Preview").."   /   Emotes   /   Toybox"
            elseif row.id=="toybox_mint_condition" then
                if data.foldEffect==row.id then "Equipped for your folds and solo crashes." else "Seal a plane in a pack and stamp it FOLDED!"
            elseif row.id=="toybox_jack_in_the_box" then
                if data.foldEffect==row.id then "Equipped for your folds and solo crashes." else "Wind up the box and spring their plane back out!"
            elseif row.id=="toybox_stuffing_burst" then
                if data.foldEffect==row.id then "Equipped for your folds and solo crashes." else "Turn the planes you fold into flying fluff."
            elseif row.kind=="reserved" then "No prize assigned yet."
            elseif row.kind=="look" then
                (got and "Earned   /   " or "").."Season exclusive"
            elseif row.kind=="chest" then "Choose skins or trails at the chest shelf."
            elseif row.kind=="boost" or row.kind=="both" then "Saved until you start it in My prizes."
            elseif row.kind=="paper" then "Added automatically to your Paper."
            else "Wear this title under your pilot name."
        if set then
            local uri,offset,cell=require(script.Parent.HangarCustomize).foldPrint(row.bundle)
            if uri then
                local print=image(card,"TrailPrint",uri,844,304,148,74)
                print.ImageRectSize,print.ImageRectOffset=cell,offset
            end
            local trail=require(root.Shared.LooksRules).item(row.bundle)
            text(card,trail.name.." trail",1002,304,331,74,44,true)
            if bonus then
                Titles.picture(card,bonus.name,857,403,436,69)
            else
                text(card,"Stuffing Burst fold effect",754,392,644,68,43,true)
            end
        elseif bonus then
            text(card,"Bonus title",770,301,610,52,39)
            Titles.picture(card,bonus.name,846,366,458,72)
        else
            text(card,msg,760,313,634,57,40)
            if row.mystery then text(card,"It still giggles.",760,375,634,65,50,true) end
        end
        if got and row.emote and not player:GetAttribute("InMatch") then
            local worn=data[row.role]==row.emote
            local x=if bonus then 966 else 695
            if worn then
                image(body,"WornCheck",A.settings.check,x+106,707,62,62)
                text(body,"Equipped",x+174,694,236,91,48,true)
            else
                nav("UseEmote","Equip emote","green",x,694,530,91,function()send("emote",row.emote)end)
            end
            if bonus then
                nav("ViewTitles","Choose title","blue",424,694,518,91,function()titles(bonus)end)
            end
        elseif got and (row.id=="toybox_stuffing_burst" or row.id=="toybox_jack_in_the_box" or row.id=="toybox_mint_condition") and not player:GetAttribute("InMatch") then
            local using=data.foldEffect==row.id
            nav("UseFold",using and "Use classic fold" or "Equip effect","green",679,694,562,91,function()
                send(if using then "classic" elseif row.id=="toybox_mint_condition" then "mint" elseif row.id=="toybox_jack_in_the_box" then "jack" else "burst")
            end)
        elseif got and row.kind=="chest" then
            nav("ViewChest","Go to chest shelf","green",679,694,562,91,function()shelf(row.id)end)
        elseif bonus then
            nav("ViewTitles",got and "Choose title" or "Preview titles","blue",679,694,562,91,function()titles(bonus)end)
        elseif got and (row.kind=="boost" or row.kind=="both") then
            nav("UseReward","My prizes","green",679,694,562,91,function()go("wallet")end)
        elseif not got and track==2 and not data.premium and data.day<=42 then
            paid("PreviewPremium","Buy Premium",Pass.premiumPrice,682,690,556,94,42,function()go("premium")end)
        else
            text(card,got and "Earned" or data.day>42 and "Season closed" or "Reach Stage "..item,246,500,966,60,48,true)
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
        end
        nav("TitleShelf","Pilot titles","blue",1176,684,375,84,function()titles()end)
        nav("ChestShelf","Chest shelf","yellow",685,896,550,105,function()shelf()end)
    end
    local function titlePage()
        slip("Heading","Toybox Takeover titles",190,210,774,94,gold,57,-.7)
        for i,title in Titles.list do
            local worn=data.worn==title.id
            local owned=data.unlocked[title.id]
            local y=318+(i-1)*99
            local row=sheet(body,"TitleRow"..i,190,y,774,90,selected==title and mint or cream)
            text(row,"Stage "..title.stage,21,10,166,68,43,true)
            Titles.picture(row,title.name,189,9,425,69)
            text(row,worn and "Worn" or owned and "Earned" or "Locked",613,13,143,59,34,worn)
            local b=Instance.new("TextButton")
            b.Name="Title"..title.stage
            b.BackgroundTransparency=1
            b.Size=UDim2.fromScale(1,1)
            b.Text=""
            b.ZIndex=8
            b.Parent=row
            b.Activated:Connect(function() if not busy then titles(title) end end)
        end
        local holder=sheet(body,"Preview",987,217,778,580,cream)
        image(holder,"Tape",A.ingame.tapeLabel,273,-6,232,32,-3)
        local owned=data.unlocked[selected.id]
        local worn=data.worn==selected.id
        text(holder,"Your pilot card",45,45,688,71,57,true)
        local pilot=Card.pilot(player.UserId,player.DisplayName)
        pilot.title=selected.name
        Card.draw(holder,pilot,44,132,690,181,false)
        local message=if worn then "Currently wearing this title" elseif owned then "Earned at Stage "..selected.stage
            elseif data.day>42 then "Season closed" else "Free at Stage "..selected.stage
        text(holder,message,35,333,708,64,46,true)
        if owned and not blocked() then
            nav("WearTitle",worn and "Remove title" or "Wear title",worn and "yellow" or "green",1107,639,538,106,function()
                send(worn and "remove" or "wear",selected.id)
            end)
        elseif owned then
            text(holder,blocked(),39,423,700,65,44)
        else
            nav("FindTitle","See stage","blue",1107,639,538,106,function()
                focus(selected.stage)
                go("book")
            end)
        end
        slip("Hint","Earn a permanent title every 10 stages",401,896,1118,107,cream,51,-.5)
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
        preview.close()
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
        elseif mode=="titles" then titlePage()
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
    function send(command,title)
        if busy then return end
        busy=true
        local ok,s=pcall(remote.InvokeServer,remote,command,data.rev,title)
        busy=false
        if not ok or not s or not s.applied then
            if ok and s then data=s end
            go("book")
            return
        end
        data=s
        if mode=="wallet" or mode=="titles" or command=="burst" or command=="jack" or command=="mint" or command=="emote" or command=="classic" then notice=data.last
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
