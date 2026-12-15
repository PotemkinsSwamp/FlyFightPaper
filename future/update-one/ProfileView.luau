-- UI receives only a public profile snapshot and a small request adapter.
local root=game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local A=require(root.Shared.UIAssets)
local P=require(root.Trial.Progress)
local Ranks=require(root.Shared.Ranks)
local UI=require(script.Parent.PaperUI)
local Card=require(script.Parent.ProfileCard)
local Board=require(script.Parent.PrestigeBoard)
local Medal=require(script.Parent.PrestigeFrame)
local Ladder=require(root.Trial.Ladder)
local input=game:GetService("UserInputService")
local run=game:GetService("RunService")
local colors={ink=UI.INK,red=Color3.fromRGB(158,45,33),green=Color3.fromRGB(21,102,65),
    blue=Color3.fromRGB(27,72,135),cream=Color3.fromRGB(255,244,206)}
local function number(n)
    local value=tostring(math.floor(n))
    return (value:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""))
end
local function word(parent,text,x,y,w,h,size,align,color)
    local label=UI.ink(parent,"Ink",text,x,y,w,h,size,align)
    label.TextColor3=color or UI.INK
    label.UIStroke.Color=label.TextColor3
    UI.fitWords(label,w)
    return label
end
local function strip(parent,title,x,y,w,h,tint,callback)
    local button=Instance.new("ImageButton")
    button.Name=title
    button.Image=A.mainmenu.strip[tint]
    button.Size=UDim2.fromOffset(w,h)
    button.Position=UDim2.fromOffset(x,y)
    button.BackgroundTransparency=1
    button.Parent=parent
    button.AutoButtonColor=callback~=nil
    button.Selectable=callback~=nil
    if callback then button.Activated:Connect(callback) end
    local ink=word(button,title,w*.13,h*.12,w*.74,h*.72,math.floor(h*.62))
    return button,ink
end
local function note(parent,text,x,y,w,h,color,size)
    local paper=UI.image(parent,"Note",A.mainmenu.cardWhite,x,y,w,h)
    paper.ScaleType=Enum.ScaleType.Stretch
    paper.ImageColor3=color or colors.cream
    return word(paper,text,w*.05,h*.08,w*.90,h*.8,size or 45)
end
local function page(parent)
    local sheet=UI.image(parent,"Record",A.mainmenu.card,656,224,635,734)
    sheet.ScaleType=Enum.ScaleType.Stretch
    -- Actual blue rules sit at y=120 through 762 on the 875px source.
    local function line(i,left,right,color)
        local y=(120+(i-1)*58.36)*734/875-43
        if right then
            word(sheet,left,118,y,307,49,42,Enum.TextXAlignment.Left)
            word(sheet,tostring(right),428,y,153,49,43,Enum.TextXAlignment.Right,color or colors.blue)
        else
            word(sheet,left,118,y,466,49,if i==1 then 53 else 42,Enum.TextXAlignment.Left,color or colors.ink)
        end
    end
    return line,sheet
end

local function flightTime(ms)
    local seconds=ms//1000
    if seconds<60 then return seconds.."s" end
    if seconds<3600 then return string.format("%dm %02ds",seconds//60,seconds%60) end
    return string.format("%sh %02dm",number(seconds//3600),seconds//60%60)
end
local function logValues(s,more)
    local matches,folds,deaths=s.matches or 0,s.eliminations or 0,s.deaths or 0
    local function average(n)
        return matches>0 and string.format("%.1f",n/matches) or "-"
    end
    if more then
        return {
            number(s.podiums or 0), (s.best or 0)>0 and "#"..s.best or "-",
            number(s.mostFolds or 0), number(s.damage or 0),number(s.targets or 0),
            number(s.zonePoints or 0),average(folds),average(s.assists or 0),
            average(s.damage or 0),average(s.zonePoints or 0),
            matches>0 and flightTime((s.flightMillis or 0)/matches) or "-",
        }
    end
    return {
        number(matches),number(s.wins or 0),
        matches>0 and string.format("%.1f%%",(s.wins or 0)*100/matches) or "-",
        number(folds),number(deaths),
        deaths>0 and string.format("%.2f",folds/deaths) or (folds>0 and "Undefeated" or "-"),
        number(s.assists or 0),number(s.bestStreak or 0),number(s.mostFolds or 0),
        number(s.podiums or 0),flightTime(s.flightMillis or 0),
    }
end
local function logPage(sheet,state,more,flip)
    local labels=if more then {"Podiums","Best place","Most folds","Damage dealt","Targets hit","Airspace pts",
        "Folds / match","Assists / match","Dmg / match","Pts / match","Time / match"}
        else {"Matches","Wins","Win rate","Planes folded","Times folded","Folds / death","Assists",
            "Best streak","Most in match","Podiums","Flight time"}
    local season=logValues(state.season,more)
    local life=logValues(state.statistics,more)
    local function row(i,left,a,b)
        local y=(120+i*58.36)*734/875-43
        local size=i==0 and 40 or 39
        word(sheet,left,112,y,204,49,size,Enum.TextXAlignment.Left,i==0 and colors.red or colors.ink)
        word(sheet,a,320,y,125,49,size,Enum.TextXAlignment.Right,colors.blue)
        word(sheet,b,458,y,129,49,size,Enum.TextXAlignment.Right,colors.green)
    end
    row(0,more and "Details" or "Flight log","Season","Lifetime")
    for i,label in labels do row(i,label,season[i],life[i]) end
    word(sheet,"Prestige "..state.prestige,113,647,194,54,37,Enum.TextXAlignment.Left,colors.red)
    strip(sheet,more and "Flight log" or "More stats",330,642,263,65,"yellow",flip)
end
local function badge(parent,level,prestige,x,y,d)
    local b=Ranks.badge(level,prestige)
    b.Size=UDim2.fromOffset(d,d)
    b.Position=UDim2.fromOffset(x,y)
    b.Parent=parent
    Medal.apply(b,level,prestige)
end

local gifts=require(root.Trial.LevelGifts)
local ceremony=require(script.Parent.Ceremony)

return function(gui,request,practice,exit)
    local cover,sheet=UI.screen(gui,"MyProfile",A.mainmenu.bg)
    local state=request("read")
    local tab,busy,message=1,false,nil
    local first=2
    local function earnedPage() first=2+10*math.floor(math.max(0,math.min(48,state.level-1))/10) end
    earnedPage()
    local pageRoot,hold,holding
    local selected,gearIndex=nil,1
    local function cancel()
        if holding then
            holding=nil
            task.spawn(request,"cancel",state.rev)
        end
    end
    local draw
    local function action(key)
        if busy then return end
        if key=="hold" and not holding then return end
        holding=nil
        busy=true
        local last=state
        local ok,new=pcall(request,key,state.rev)
        busy=false
        if ok and type(new)=="table" then state=new end
        if not ok or state.rev==last.rev then
            message="Try again"
        elseif key=="hold" then
            message="Prestige "..state.prestige.." earned!"
            state.previousLevel=last.level
            gearIndex,selected,tab=1,nil,6
        elseif key=="reset" then
            message="Sample restored"
            tab=1
        elseif key=="cap" then
            message="Level "..state.level.." reached"
            tab=if state.prestige<P.max then 4 else 2
        else
            message=if state.lastLevels>0 then "Level "..state.level.." reached!" else "+"..number(state.summary.xpMilli/1000).." XP"
        end
        earnedPage()
        draw()
    end

    local function change(n,detail)
        if busy then return end
        cancel()
        tab,selected=n,detail
        if n==4 or n==7 then
            local tier=if n==4 then state.prestige+1 else detail
            if tier<=P.max then
                local image=Instance.new("ImageLabel")
                Medal.paint(image,1,tier)
                local uri=image.Image
                image:Destroy()
                task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync({uri}) end) end)
            end
        end
        gearIndex=1
        message=nil
        draw()
    end
    local function flightLog(line,record)
        if state.season then
            logPage(record,state,selected=="details",function()
                change(1,if selected=="details" then nil else "details")
            end)
        else
        local stats=state.statistics
        line(1,"Lifetime flight log",nil,colors.red)
        line(2,"Planes folded",number(stats.eliminations))
        line(3,"Assists",number(stats.assists))
        line(4,"Damage dealt",number(stats.damage))
        line(5,"Airspace points",number(stats.zonePoints))
        line(6,"Targets hit",number(stats.targets))
        line(7,"Times folded",number(stats.deaths))
        line(8,"Podium finishes",number(stats.podiums))
        line(9,"Best place",stats.best>0 and "#"..stats.best or "None")
        line(10,"Most folds in a match",number(stats.mostFolds))
        line(11,"Win rate",stats.matches>0 and string.format("%.1f%%",stats.wins*100/stats.matches) or "0%")
        line(12,"Prestige",state.prestige,colors.green)
        end
        local rank,delta=Ranks.next(state.level)
        note(pageRoot,rank and "Next rank" or "Highest rank",1330,230,392,73)
        badge(pageRoot,delta and state.level+delta or state.level,state.prestige,1432,344,184)
        note(pageRoot,rank and (rank.." at level "..(state.level+delta)) or Ranks.name(state.level),1312,568,430,74,Color3.fromRGB(195,235,255))
    end
    local function rewardPlan(line)
        line(1,"Level rewards",nil,colors.blue)
        for offset=0,9 do
            local at=first+offset
            if at>P.cap then break end
            local gift=gifts[at]
            local status=at<=state.level and "Done" or at==state.level+1 and "Next" or ""
            local reward=gift.paper.." Paper"..(gift.chest and " + "..gift.chest.." chest" or "")
            line(2+offset,"Lv "..at.."  "..status.."      "..reward,nil,at<=state.level and colors.green or colors.ink)
        end
        line(12,"Earned on level-up. Repeats each climb.",nil,colors.blue)
        local chests=(state.chests.Sticker or 0)+(state.chests["Blue Ribbon"] or 0)
        note(pageRoot,"All sample level gifts",1306,235,448,70)
        note(pageRoot,number(state.levelPaper).." Paper  /  "..chests..(chests==1 and " chest" or " chests"),1306,313,448,80,Color3.fromRGB(255,233,174))
        local last=state.summary
        local receipt=UI.image(pageRoot,"Last payout",A.shop.itemSquare,1306,400,448,122)
        receipt.ScaleType=Enum.ScaleType.Stretch
        receipt.ImageColor3=Color3.fromRGB(210,239,255)
        local amount=if last then "Match +"..number(last.paperMilli/1000).."   /   Levels +"..number(state.lastGift) else "Play a sample match"
        word(receipt,"Last Paper payout",22,12,404,46,39,nil,colors.blue)
        word(receipt,amount,22,60,404,46,38)
        strip(pageRoot,"Earlier",1308,530,209,83,"blue",function()
            first=first==2 and 42 or first-10
            draw()
        end)
        strip(pageRoot,"Later",1534,530,210,83,"blue",function()
            first=first==42 and 2 or first+10
            draw()
        end)
    end
    local function review()
        local n=state.prestige+1
        if n>P.max then return end
        local ready=state.level==P.cap
        local prize=Ladder.rows[n]
        local earned=Ladder.changes(n)
        local function panel(index,title,tint)
            local x=156+547*(index-1)
            local paper=UI.image(pageRoot,title,A.shop.itemSquare,x,260,516,493)
            paper.ScaleType=Enum.ScaleType.Stretch
            paper.ImageColor3=tint
            UI.image(paper,"Pin",A.hud.pinBlue,238,-9,41,41)
            word(paper,title,25,39,466,65,59,nil,colors.blue)
            return function(i,text,color)
                word(paper,text,27,107+(i-1)*60,462,57,43,nil,color)
            end
        end
        strip(pageRoot,"Back to board",161,123,368,92,"blue",function() change(3) end)
        strip(pageRoot,"Prestige "..n,704,116,512,110,"yellow")
        strip(pageRoot,"My profile",1381,123,364,92,"blue",function() change(1) end)
        local gains=panel(1,"You get",Color3.fromRGB(255,231,139))
        gains(1,prize.name,colors.green)
        gains(2,"+1.5% match Paper")
        gains(3,"+2% match XP")
        for i,text in earned do gains(3+i,text) end
        local kept=panel(2,"You keep",Color3.fromRGB(196,246,201))
        kept(1,number(state.paper).." Paper",colors.green)
        kept(2,"Looks, boosts and passes")
        kept(3,"Stats and earned slots")
        kept(4,"All Robux purchases")
        kept(5,"Earlier purchases stay usable.")
        kept(6,"No second part charge.")
        local reset=panel(3,"What resets",Color3.fromRGB(255,216,194))
        local items={}
        for _,item in state.gear do
            if item.era=="paper" or item.era=="new" then table.insert(items,item) end
        end
        reset(1,"Level "..state.level.." to level 1, zero XP",colors.red)
        reset(2,"New skips expire at Prestige.")
        reset(3,"Locked builds use starter parts.")
        local pages=math.max(1,math.ceil(#items/2))
        gearIndex=math.min(gearIndex,pages)
        for i=(gearIndex-1)*2+1,math.min(gearIndex*2,#items) do
            local item=items[i]
            reset(4+(i-1)%2,item.name..(item.era=="paper" and "   Buy again" or "   Free at level "..item.level),colors.red)
        end
        if pages>1 then
            strip(pageRoot,"Parts "..gearIndex.." / "..pages,1348,661,345,80,"blue",function()
                cancel()
                gearIndex=gearIndex%pages+1
                draw()
            end)
        else reset(6,#items..(#items==1 and " affected part" or " affected parts"),colors.red) end
        if game.Players.LocalPlayer:GetAttribute("InMatch") then
            note(pageRoot,"Leave the match to Prestige.",450,804,1020,100)
        elseif ready or practice then
            local hint=if ready then "Hold to restart. Release to cancel." else "Free at 50. Early test skips rewards. No charge."
            note(pageRoot,hint,175,805,890,95)
            local prompt=ready and "Hold 2s to Prestige" or "Hold 2s to test early"
            local b,ink=strip(pageRoot,prompt,1105,792,612,120,ready and "green" or "blue")
            b.Selectable=true
            hold={b=b,ink=ink,prompt=prompt}
            hold.begin=function(e)
                if busy or holding then return end
                if e.UserInputType~=Enum.UserInputType.MouseButton1 and e.UserInputType~=Enum.UserInputType.Touch
                    and e.KeyCode~=Enum.KeyCode.ButtonA then return end
                local active={input=e}
                holding=active
                local ok,armed=pcall(request,ready and "arm" or "armEarly",state.rev)
                if holding==active then
                    if ok and armed==true and cover.Visible then active.start=os.clock() else cancel() end
                end
            end
            b.InputBegan:Connect(hold.begin)
            b.MouseLeave:Connect(cancel)
        else
            note(pageRoot,"Reach level "..P.cap.." to Prestige. You are level "..state.level..".",187,807,974,91)
            strip(pageRoot,"My profile",1207,791,490,120,"green",function() change(1) end)
        end
    end
    local id=Card.new(sheet,194,262)
    -- Card inserts share a parent with the four paper squares. A late
    -- square must never hide the flag or lifetime match count.
    for _,item in id.frame:GetChildren() do
        if item.Name=="Number" or item.Name=="iconFlag" then item.ZIndex=math.max(item.ZIndex,2) end
    end
    function draw()
        if pageRoot then pageRoot:Destroy() end
        pageRoot=Instance.new("Frame")
        pageRoot.Size=UDim2.fromScale(1,1)
        pageRoot.BackgroundTransparency=1
        pageRoot.Parent=sheet
        hold=nil
        id.update(state)
        Medal.apply(id.frame:FindFirstChild("RankBadge",true),state.level,state.prestige)
        id.frame.Visible=tab<=2
        if tab==7 then
            ceremony(pageRoot,{prestige=selected,previousLevel=P.cap},change,word,strip,note,true)
            return
        elseif tab==6 then
            ceremony(pageRoot,state,change,word,strip,note)
            return
        elseif tab==5 then
            require(script.Parent.BadgeShelf).draw(pageRoot,change,word,strip,note)
            return
        elseif tab==3 or tab==8 then
            Board.draw(pageRoot,state,selected,change,word,strip,note,tab==8 and selected or nil)
            return
        elseif tab==4 then review() return end
        for i,title in {exit and "Sample profile" or "My profile","Level rewards","Prestige"} do
            strip(pageRoot,title,({196,755,1310})[i],113,433,106,tab==i and "yellow" or "blue",function() change(i) end)
        end
        local line,record=page(pageRoot)
        if tab==1 then flightLog(line,record) else rewardPlan(line) end
        if exit then
            strip(pageRoot,"Rank badges",192,791,441,87,"green",function() change(5) end)
            strip(pageRoot,"Back to menu",192,886,441,82,"red",exit)
        else
            note(pageRoot,message or (practice and "Practice profile" or "My pilot card"),193,810,438,84)
        end
        if practice then
            strip(pageRoot,"Play sample match",1314,651,422,91,"green",function() action("round") end)
            if state.prestige<P.max and state.level==P.cap then
                strip(pageRoot,"Review Prestige",1314,752,422,91,"yellow",function() change(4) end)
            elseif state.prestige==P.max and state.level==P.cap then
                strip(pageRoot,"My perks",1314,752,422,91,"yellow",function() change(3,0) end)
            else
                strip(pageRoot,"Test level 50",1314,752,422,91,"yellow",function() action("cap") end)
            end
            strip(pageRoot,"Reset sample",1314,853,422,91,"red",function() action("reset") end)
        end
    end
    input.InputEnded:Connect(function(e)
        if holding and holding.input==e then cancel() end
    end)
    input.WindowFocusReleased:Connect(cancel)
    run.PreRender:Connect(function()
        if not hold then return end
        if not holding or not holding.start then hold.ink.Text=hold.prompt return end
        local elapsed=os.clock()-holding.start
        hold.ink.Text=string.format("Hold %.1f s",math.max(0,2-elapsed))
        if elapsed>=2 then task.spawn(action,"hold") end
    end)
    draw()
    cover.Visible=exit==nil
    cover:GetPropertyChangedSignal("Visible"):Connect(function()
        if not cover.Visible then cancel() end
    end)
    if state.flight then
        game.Players.LocalPlayer:GetAttributeChangedSignal("DevAll"):Connect(function()
            if not cover.Visible then return end
            cancel()
            task.defer(function()
                while busy and cover.Visible do task.wait() end
                if not cover.Visible then return end
                if tab==10 then change(10,selected)
                elseif tab==9 then change(9,selected)
                else change(1) end
            end)
        end)
    end
    return {frame=cover,update=function() end,show=change,action=action,reviewHold=practice and function(seconds)
        assert(hold)
        hold.begin({UserInputType=Enum.UserInputType.Touch})
        task.wait(seconds)
        cancel()
    end or nil}
end
