-- One outer Looks tab. Navigation, selection and scroll live with this binder.
local Opening=require(script.Parent.ChestOpening)
local effects={
    {id="classic",name="Classic Fold",source="Everyone",note="Crumple into a paper ball on a crash."},
    {id="toybox_stuffing_burst",name="Stuffing Burst",source="Free Stage 35",note="Cursed Plush's signature fold. Free at Stage 35."},
    {id="toybox_jack_in_the_box",name="Jack in the Box",source="Premium Stage 45",note="Wind the handle and pop the plane out on a spring."},
    {id="dragonfire",name="Dragonfire",source="FlightTest",note="The plane erupts in fire and flying gold coins."},
    {id="blossom_break",name="Blossom Break",source="FlightTest",note="Fold into a bud and burst into cherry blossoms."},
    {id="pixel_panic",name="Pixel Panic",source="FlightTest",note="The plane glitches and explodes into pixels."},
    {id="moofo",name="MooFO",source="FlightTest",note="This time the cow abducts the plane."},
    {id="oof",name="Oof!",source="FlightTest",note="The plane falls apart with a classic oof!"},
    {id="soul_snare",name="Soul Snare",source="FlightTest",note="Ghost chains pull the plane into a portal."},
    {id="crystallized",name="Crystallized",source="FlightTest",note="The plane turns to crystal and shatters."},
    {id="toybox_mint_condition",name="Mint Condition",source="FlightTest",note="Press the plane into a pack and stamp it FOLDED!"},
}
local function which(ctx,slot)
    if slot=="fold" then return (ctx.profile.foldSet or {}).equipped or "classic" end
    return saved(ctx)[slot] or ""
end
local function owns(ctx,slot,id)
    if slot=="fold" then return id=="classic" or (ctx.profile.foldSet or {})[id]==true end
    return ownsLook(ctx,id)
end
local function rowsFor(slot,ctx)
    if slot=="fold" then return effects end
    local rows={}
    local list=slot=="skin" and Looks.config().skins or Looks.config().trails
    for _,tier in TIERS do
        for _,entry in list do
            local item=Looks.item(entry.id)
            if item and item.tier==tier.id and not (slot=="trail" and hidden(ctx,item)) then
                table.insert(rows,item)
            end
        end
    end
    return rows
end
local function caption(ui,parent,key,label,x,y,w,h,size,bold)
    local l=ui.words(parent,key,label,x,y,w,h,size)
    if bold then PaperUI.loud(l) end
    l.TextScaled=true
    l.TextXAlignment=Enum.TextXAlignment.Center
    l.ZIndex=4
    capFor(l).MaxTextSize=size
    return l
end
local function printCard(ctx,card,item,slot,mystery)
    local sheet,cell,offset
    if mystery then
        if item.mystery then sheet="rbxassetid://"..item.mystery end
    elseif item.id=="tix_sparkles" then
        -- Two cells in the old Secret sheet are transparent. Use the
        -- actual trail ticket and the capsule's drawing of the sword.
        for i=1,3 do
            local ticket=ctx.ui.image(card,"Ticket"..i,"rbxassetid://53709155",29+(i-1)*63,38+(i%2)*11,100,59,(i-2)*19)
            ticket.ZIndex=i==2 and 3 or 2
        end
        return
    elseif item.id=="noob_blade" then
        sheet="rbxassetid://"..item.mystery
    elseif slot=="fold" then
        -- Temporary layered prints use existing drawings, never storyboard renders.
        local function piece(key,id,x,y,w,h,angle,z)
            local bit=ctx.ui.image(card,key,id,x,y,w,h,angle)
            bit.ZIndex=z
            return bit
        end
        if item.id=="classic" then
            sheet=Assets.mainmenu.plane
        elseif item.id=="oof" then
            piece("Dart",Assets.mainmenu.plane,53,30,130,83,-16,3)
            piece("Ticket","rbxassetid://53709155",153,24,65,44,18,2)
            piece("Star",Assets.results.goldStar,26,27,42,44,-19,4)
            return
        elseif item.id=="soul_snare" then
            sheet,cell,offset=Opening.print("spirit_wake")
        elseif item.id=="crystallized" then
            sheet,cell,offset=Opening.print("shard_dust")
        elseif item.id=="moofo" then
            sheet,cell,offset=Opening.print("beam_rings")
        elseif item.id=="pixel_panic" then
            sheet,cell,offset=Opening.print("pixel_burst")
        elseif item.id=="blossom_break" then
            sheet,cell,offset=Opening.print("cherry_petals")
        elseif item.id=="dragonfire" then
            sheet,cell,offset=Opening.print("dragon_embers")
        elseif item.id=="toybox_stuffing_burst" then
            sheet,cell,offset=Opening.print("toybox_loose_threads")
        elseif item.id=="toybox_jack_in_the_box" then
            piece("Lid",Assets.mainmenu.boxRed,172,25,65,59,24,2)
            piece("Box",Assets.mainmenu.boxRed,140,53,89,81,5,3)
            piece("Star",Assets.results.goldStar,161,69,46,46,5,4)
            piece("Dart",Assets.mainmenu.plane,47,20,113,95,-17,4)
            return
        else
            local stock=piece("Stock",Art.preview,51,25,184,101,-5,2)
            stock.ImageColor3=Color3.fromRGB(54,217,239)
            piece("Dart",Assets.mainmenu.plane,79,30,108,77,9,3)
            piece("Stamp","rbxasset://textures/mint_review/Label.png",135,84,105,37,-10,4)
            return
        end
    else
        sheet,cell,offset=Opening.print(item.id)
    end
    if sheet then
        local picture=ctx.ui.image(card,"Print",sheet,25,18,236,119)
        picture.ImageRectSize,picture.ImageRectOffset=cell or Vector2.zero,offset or Vector2.zero
        picture.ScaleType=Enum.ScaleType.Fit
        picture.ZIndex=2
    else
        caption(ctx.ui,card,"Unknown","?",30,19,226,114,77,true)
    end
end
local function drawLooks(content,ctx)
    local ui,state=ctx.ui,ctx.state
    local player=Players.LocalPlayer
    local album=state.album
    if not album then
        album={skin={},trail={},fold={}}
        state.album=album
    end
    if state.lookRestore then
        state.slot=album.last or "skin"
        state.lookRestore=nil
    end
    local slot=state.slot
    local page=album[slot]
    local external=state.focusLook
    local active=which(ctx,slot)
    local rows=rowsFor(slot,ctx)
    if external then page.pick=external page.only=false state.focusLook=nil end
    local selected,firstOwned,first,wearing
    local entries={}
    local count=0
    for _,item in rows do
        local has=owns(ctx,slot,item.id)
        if has then count+=1 firstOwned=firstOwned or item end
        if has or not page.only then
            table.insert(entries,item)
            first=first or item
            if item.id==page.pick then selected=item end
            if item.id==active then wearing=item end
        end
    end
    selected=selected or wearing or firstOwned or first
    state.tryLook=slot~="fold" and selected or nil
    local chosen=selected and selected.id
    local owned=selected and owns(ctx,slot,chosen)
    local worn=chosen==active
    local secret=selected and slot~="fold" and hidden(ctx,selected)
    local function reset()
        player:SetAttribute("MenuMessage",nil)
        state.dropAsk=nil
        state.goalSheet=nil
    end
    local function switch(to)
        reset()
        state.slot,state.tryLook,state.trying=to,nil,nil
        state.turn=nil
        ctx.render()
    end
    local function action(key,title,art,x,y,w,h,fn,size)
        local b=ui.button(content,key,art,title,x,y,w,h,0,fn,size or 43)
        b.ZIndex=5
        return b
    end
    local x,y,pw,ph=243,12,760,1080
    local rx=x+pw
    local lx=x+pw/2
    action("BookBack","Back",Art.buttonRed,4,PaperUI.isPhone() and 221 or 136,250,105,ctx.back,49)
    if not ctx.classes then
        for i,tab in Customize.TABS do
            local here=tab.slot=="skin"
            local b=ui.button(content,"Tab"..tab.slot,Binder.indexTab,tab.label,rx+pw-102+(here and 27 or 0),94+(i-1)*136,251,110,0,function()
                if not here then switch(tab.slot) end
            end,45)
            b.ImageColor3,b.ZIndex=tab.tint,0
            b.Label.Position,b.Label.Size=UDim2.fromOffset(89,0),UDim2.new(1,-91,1,0)
        end
    end
    for i,texture in {Binder.binderLeft,Binder.binderRight} do
        local half=ui.image(content,"Binder"..i,texture,x+(i-1)*pw,y,pw,ph)
        half.ScaleType=Enum.ScaleType.Stretch
        half.ZIndex=1
        if ctx.range then half.ImageColor3=Color3.fromRGB(255,210,222) end
    end
    local catch=ui.instance(content,"PageCatch","TextButton")
    catch.Text,catch.BackgroundTransparency,catch.AutoButtonColor="",1,false
    catch.Position,catch.Size,catch.ZIndex=UDim2.fromOffset(rx,y),UDim2.fromOffset(pw,ph),1
    for i,v in {{"skin","Skins",176},{"trail","Trails",176},{"fold","Fold Effects",252}} do
        local picked=slot==v[1]
        local bx=rx+81+(i-1)*184
        local tab=action("Looks_"..v[1],v[2],Binder.indexTab,bx,picked and 72 or 87,v[3],90,function()
            if not picked then switch(v[1]) end
        end,42)
        tab.ScaleType=Enum.ScaleType.Stretch
        tab.ImageColor3=picked and Color3.fromRGB(255,210,48) or Color3.fromRGB(222,191,147)
    end
    action("OwnedLooks",page.only and "Show all" or "Owned only",Assets.mainmenu.strip[page.only and "green" or "blue"],rx+76,181,309,81,function()
        reset()
        page.only=not page.only
        page.scroll=0
        page.reset=true
        ctx.render()
    end,37)
    caption(ui,content,"LookCount",count.." of "..#rows.." owned",rx+390,191,286,57,33,false)
    local scroller,fresh=ui.instance(content,"Looks","ScrollingFrame")
    if fresh then
        scroller:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            local name=scroller:GetAttribute("LookSlot")
            if name and scroller.Parent then album[name].scroll=scroller.CanvasPosition.Y end
        end)
    end
    scroller.ZIndex=3
    scroller.BackgroundTransparency,scroller.BorderSizePixel=1,0
    scroller.Position,scroller.Size=UDim2.fromOffset(rx+68,274),UDim2.fromOffset(633,711)
    scroller.ScrollBarThickness=9
    scroller.ScrollBarImageColor3=Color3.fromRGB(113,73,45)
    scroller.ScrollingDirection=Enum.ScrollingDirection.Y
    scroller.ElasticBehavior=Enum.ElasticBehavior.Never
    scroller.ClipsDescendants=true
    local old=scroller:GetAttribute("LookSlot")
    if old and old~=slot then album[old].scroll=scroller.CanvasPosition.Y end
    scroller:SetAttribute("LookSlot",slot)
    local savedPosition=page.scroll
    -- Skins and trails break the grid at each tier. Keep a half-empty
    -- row rather than mixing rarities or counting filtered-out cards.
    local tier,top,column,total,have=nil,0,0,0,0
    local focusY,sectionTop
    for _,item in entries do
        if slot~="fold" and tier~=item.tier then
            if column==1 then top+=237 column=0 end
            tier,total,have=item.tier,0,0
            local label=tier
            for _,info in TIERS do if info.id==tier then label=info.label break end end
            for _,row in rows do
                if row.tier==tier then
                    total+=1
                    if owns(ctx,slot,row.id) then have+=1 end
                end
            end
            sectionTop=top
            local band=ui.image(scroller,"Divider_"..tier,Assets.ingame.tapeLabel,17,top+2,574,79)
            band.ImageColor3=Customize.tint(tier)
            band.ZIndex=2
            local head=caption(ui,band,"Heading",label,55,9,300,57,43,true)
            local n=caption(ui,band,"Count",have.." / "..total,377,13,143,48,33,false)
            if tier=="secret" then
                head.TextColor3=Color3.fromRGB(39,19,68)
                n.TextColor3=Color3.fromRGB(255,246,207)
            end
            top+=83
        end
        local px,py=9+column*305,top+6
        column=1-column
        if column==0 then top+=237 end
        local picked=chosen==item.id
        local has=owns(ctx,slot,item.id)
        local mystery=slot~="fold" and hidden(ctx,item)
        local current=active==item.id
        if picked then focusY=math.max(sectionTop or 0,py-243) end
        local tile=ui.button(scroller,item.id,picked and Assets.shop.tabYellow or Art.preview,"",px,py,286,225,0,function()
            reset()
            page.pick=item.id
            ctx.render()
        end)
        tile.ZIndex=2
        tile.ScaleType=Enum.ScaleType.Stretch
        tile.ImageColor3=if picked then Color3.new(1,1,1) elseif slot=="fold" then Color3.fromRGB(255,246,221) else Customize.tint(item.tier):Lerp(Color3.new(1,1,1),.65)
        printCard(ctx,tile,item,slot,mystery)
        caption(ui,tile,"ItemName",mystery and "???" or item.name,18,134,250,41,36,true)
        local text=if current then "Equipped" elseif has then "Owned" elseif mystery then "Secret" elseif item.source then item.source
            elseif item.passStage then "Stage "..item.passStage elseif item.pendingSkin then "Coming soon"
            elseif slot=="trail" and not item.sold then "Skin bundle" else "In chests"
        local label=caption(ui,tile,"State",text,24,173,238,33,27,false)
        label.TextColor3=current and Color3.fromRGB(10,87,52) or PaperUI.INK
    end
    scroller.CanvasSize=UDim2.fromOffset(0,top+(column==1 and 237 or 0))
    if old~=slot or external or page.reset then
        local position=savedPosition
        if external or not position then position=(focusY or 0)*(scroller.AbsoluteSize.Y/711) end
        page.reset=nil
        scroller.CanvasPosition=Vector2.new(0,position)
        task.defer(function()
            if scroller.Parent and scroller:GetAttribute("LookSlot")==slot then scroller.CanvasPosition=Vector2.new(0,position) end
        end)
    end
    album.last=slot

    state.turn=nil
    local title=if not selected then "Your collection" elseif secret then "???" else selected.name
    local heading=ui.image(content,"LookHeading",Assets.mainmenu.strip.yellow,350,70,546,137)
    heading.ZIndex=2
    caption(ui,heading,"Design",title,38,22,470,86,65,true)
    local capsule=secret and not selected.passStage
    if capsule then
        ctx.preview(ctx.draft,{350,220,540,420},nil,true,nil,content,nil,nil,true)
        capsuleSheet(ctx,true)
        if state.dropAsk then caption(ui,content,"Discard","Back again to discard changes",330,986,580,45,32,true) end
        return
    else
        local photo=ui.image(content,slot=="trail" and "TrailPaper" or "LookPhoto",Art.preview,318,223,610,450)
        photo.ImageColor3=if slot=="fold" then Color3.fromRGB(155,207,244) else Color3.fromRGB(183,222,245)
        local skin=Customize.shownSkin(ctx)
        ctx.preview(ctx.draft,{342,245,562,403},nil,true,nil,content,skin,slot=="trail" and (chosen or "") or nil,
            secret and (selected.mystery or true) or nil,slot=="fold" and chosen or nil)
    end
    local function wear()
        reset()
        if slot=="fold" then
            ctx.api.action:FireServer("wearFold",worn and "classic" or chosen)
        else
            ctx.api.action:FireServer("wearLook",{kind=slot,id=worn and "" or chosen})
            if PlaneLooks.devSkin~=nil then PlaneLooks.setDevSkin(nil) end
            if player:GetAttribute("DevTrail")~=nil then player:SetAttribute("DevTrail",nil) end
        end
    end
    local label,note
    if not selected then
        label,note="No matches","Turn off Owned only to browse the collection."
        action("ClearFilter","Show all",Art.buttonGreen,448,892,350,105,function()
            page.only=false page.reset=true ctx.render()
        end)
    elseif slot=="fold" then
        label=if worn then "Equipped" elseif owned then "Fold effect" else selected.source
        note=selected.note
        action("Replay","Replay",Assets.mainmenu.strip.blue,owned and 332 or 440,890,owned and 265 or 365,105,function()
            state.replay=(state.replay or 0)+1
            ctx.render()
        end)
        if owned then
            if worn and chosen=="classic" then
                caption(ui,content,"SelectedFold","Default",615,897,289,90,44,true)
            else
                action("WearFold",worn and "Take off" or "Equip",worn and Art.buttonRed or Art.buttonGreen,615,890,289,105,wear)
            end
        end
    else
        local kind=slot=="trail" and "trail" or "skin"
        label=string.upper(string.sub(selected.tier,1,1))..string.sub(selected.tier,2).." "..kind
        local partner=slot=="trail" and bundledWith(chosen)
        if owned then
            note=if worn then "Equipped on all your planes." elseif slot=="trail" then "Equip to leave this trail in flight." else "Drag the plane to look around."
            action("WearLook",worn and "Take off" or "Equip",worn and Art.buttonRed or Art.buttonGreen,448,892,350,105,wear)
        elseif selected.passStage then
            note=(selected.premium and "Premium" or "Free").." Flight Pass reward at Stage "..selected.passStage.."."
        elseif selected.pendingSkin then
            note="Coming with "..selected.pendingSkin.."."
        elseif partner then
            note="Included with "..partner.name.."."
            action("SeeSkin","See skin",Art.buttonGreen,448,892,350,105,function()
                state.focusLook=partner.id
                switch("skin")
            end)
        else
            local trail=selected.trail and Looks.item(selected.trail)
            note=trail and "Includes the "..trail.name.." trail." or "Find it in a chest or buy it directly."
            action("FindChest","Find in chests",Assets.mainmenu.strip.yellow,335,890,345,105,function()
                Chests.show(ctx,selected.tier,slot)
            end,38)
            ctx.ui.robuxButton(content,"BuyLook",688,890,214,105,"",Prices.robux("look_"..chosen,selected.robux),38,function()
                ctx.api.action:FireServer(ctx.profile.mock==true and Prices.buyAction or "buyProduct","look_"..chosen)
            end)
        end
    end
    local paper=ui.image(content,"Info",Art.card,323,687,600,183)
    paper.ZIndex=2
    caption(ui,paper,"Kind",label,38,25,524,55,44,true)
    local info=state.dropAsk and "Back again to discard your plane changes." or player:GetAttribute("MenuMessage") or note
    local l=caption(ui,paper,"Details",info,40,81,520,73,32,false)
    l.TextWrapped=true
    if state.chestPanel then Chests.draw(ctx) end
end
