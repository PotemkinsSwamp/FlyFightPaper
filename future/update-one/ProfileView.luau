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
    paper.ScaleType=Enum.ScaleType.Crop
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
-- The flight journal shares the album's desk and rings. Its pages are
-- separate from live buttons, badges and counters so the numbers stay sharp.
local inkBlue=Color3.fromHex("1D355A")
local deskPath="rbxasset://textures/firstfold_vault_paper/Album"
local function layer(parent,name,x,y,w,h)
    local frame=Instance.new("Frame")
    frame.Name=name
    frame.BackgroundTransparency=1
    frame.Position=UDim2.fromOffset(x,y)
    frame.Size=UDim2.fromOffset(w,h)
    frame.Parent=parent
    return frame
end
local function art(parent,name,asset,x,y,w,h,tilt)
    local a=UI.image(parent,name,asset,x,y,w,h,tilt)
    a.ScaleType=Enum.ScaleType.Stretch
    return a
end
local function line(p,x,y,w,h,color,alpha,tilt)
    local a=layer(p,"Rule",x,y,w,h)
    a.BackgroundTransparency=alpha or 0
    a.BackgroundColor3=color
    a.BorderSizePixel=0
    a.Rotation=tilt or 0
    return a
end
local function paperButton(p,name,caption,x,y,w,h,asset,fn,tint)
    local b=Instance.new("ImageButton")
    b.Name=name
    b.Position=UDim2.fromOffset(x,y)
    b.Size=UDim2.fromOffset(w,h)
    b.BackgroundTransparency=1
    b.Image=asset
    b.Parent=p
    b.Activated:Connect(fn)
    if caption~="" then word(b,caption,14,3,w-28,h-9,math.min(54,h*.64),nil,tint or inkBlue) end
    return b
end
local function journalTabs(p,active,hasNew,change,exit)
    -- Keep the whole top row to the right of the Roblox touch controls.
    local compact=UI.isPhone()
    local width=compact and 264 or 334
    if exit then
        paperButton(p,"Back to menu","< Back",compact and 522 or 109,28,compact and 216 or 274,85,A.hangar.buttonRed,exit,Color3.fromHex("221425"))
    end
    for i,row in {{"My profile",1},{"Level rewards",2},{"Prestige",3},{"Achievements",9}} do
        local title,n=row[1],row[2]
        local on=active==n
        local x=(compact and 747 or 392)+(width+3)*(i-1)
        local b=paperButton(p,title,"",x,on and 13 or 26,width,115,deskPath..(on and "tab-selected.png" or "tab.png"),
            function() change(n) end)
        word(b,title,23,8,width-46,on and 92 or 75,on and 54 or 48,nil,on and inkBlue or colors.ink)
        if n==9 and hasNew then art(b,"New",A.results.goldStar,width-39,0,41,41,-8) end
    end
    art(p,"Blue cover",deskPath.."binder-left.png",100,99,860,955)
    art(p,"Log paper",deskPath.."binder-right.png",960,99,860,955)
end

local function heading(p,text)
    art(p,"Highlight",A.results.rowHighlight,1032,226,395,34,-1)
    word(p,text,1043,159,470,103,81,Enum.TextXAlignment.Left,inkBlue)
    art(p,"Pencil",A.settings.pencil,1528,177,164,57,-11)
end

local function logPage(p,state,more,flip)
    local labels=if more then {"Podiums","Best place","Most folds","Damage dealt","Targets hit","Airspace pts",
        "Folds / match","Assists / match","Dmg / match","Pts / match","Time / match"}
        else {"Matches","Wins","Win rate","Planes folded","Times folded","Folds / death","Assists",
            "Best streak","Most in match","Podiums","Flight time"}
    local season=logValues(state.season,more)
    local life=logValues(state.statistics,more)
    heading(p,more and "Details" or "Flight log")
    line(p,1062,270,2,583,colors.red,.50)
    line(p,1068,270,1,583,colors.red,.68)
    for i=0,11 do
        local y=270+i*49
        line(p,1012,y+47,706,2,colors.blue,.70)
        if i>0 then
            word(p,labels[i],1083,y,265,48,41,Enum.TextXAlignment.Left)
            if i==2 or i==6 or i==11 then
                local icon=if i==2 then A.results.goldStar elseif i==6 then A.mainmenu.plane else A.shop.iconClockStar
                art(p,"Log sticker",icon,1015,y+5,39,37,-8).ScaleType=Enum.ScaleType.Fit
            end
        end
        word(p,i==0 and "Season" or season[i],1356,y,166,48,i==0 and 42 or 40,nil,colors.blue)
        word(p,i==0 and "Lifetime" or life[i],1537,y,175,48,i==0 and 42 or 40,nil,colors.green)
    end
    word(p,"Record",1083,270,242,48,43,Enum.TextXAlignment.Left,colors.red)
    word(p,"Prestige "..state.prestige,1040,884,279,86,50,Enum.TextXAlignment.Left,inkBlue)
    paperButton(p,more and "Flight log" or "More stats",more and "< Flight log" or "More stats >",1381,882,329,90,A.settings.tabOn,flip)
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
    local state=request("read")
    local combined=state.flight==true
    local cover,sheet=UI.screen(gui,"MyProfile",combined and {} or A.mainmenu.bg)
    if combined then
        local desk=art(cover,"Backdrop",deskPath.."Desk.png",0,0,1,1)
        desk.Position=UDim2.fromScale(.5,.5)
        desk.Size=UDim2.fromScale(1,1)
        desk.ScaleType=Enum.ScaleType.Crop
        sheet.ZIndex=2
    end
    local seenTitles={}
    local tab,busy,message=1,false,nil
    local first=2
    local function earnedPage() first=2+10*math.floor(math.max(0,math.min(48,state.level-1))/10) end
    earnedPage()
    local pageRoot,binding,hold,holding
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
        local receipt=UI.image(pageRoot,"Last payout",A.mainmenu.cardWhite,1306,400,448,122)
        receipt.ScaleType=Enum.ScaleType.Crop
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
    local function leftPage()
        -- A pinned rank keeps the badge separate from the actual pilot ID.
        local h=layer(pageRoot,"Pilot heading",193,156,665,111)
        art(h,"Title paper",A.hangar.card,100,0,471,117,-2)
        art(h,"Star",A.results.goldStar,133,32,55,52,-10)
        art(h,"Star",A.results.goldStar,482,22,55,52,10)
        word(h,"Pilot ID",180,4,307,104,83,nil,inkBlue).Rotation=-2
        art(h,"Glider",A.mainmenu.plane,0,7,118,102,8)
        art(h,"Sticker",A.mainmenu.smiley,596,15,81,81,12)
        local rank,delta=Ranks.next(state.level)
        local mount=art(pageRoot,"Rank paper",A.shop.itemSquare,608,290,288,325,2)
        art(mount,"Pin",A.hud.pinRed,123,-6,42,42)
        word(mount,rank and "Next rank" or "Top rank",24,35,240,49,43,nil,colors.red)
        local diameter=state.prestige>0 and 103 or 129
        badge(mount,delta and state.level+delta or state.level,state.prestige,144-diameter/2,155-diameter/2,diameter)
        word(mount,rank or Ranks.name(state.level),25,227,238,44,42,nil,inkBlue)
        word(mount,"Level "..(state.level+(delta or 0)),25,268,238,37,33,nil,colors.green)
        paperButton(pageRoot,"Rank badges","Rank badges",618,634,267,83,A.settings.tabOn,function() change(5) end)
        paperButton(pageRoot,"My perks","My perks",618,738,267,83,A.settings.tabGreen,function() change(3,0) end)
        paperButton(pageRoot,"Pilot album","Pilot album",182,874,350,99,A.hangar.buttonGreen,function() change(10,1) end)
        paperButton(pageRoot,"Titles","Titles",545,874,345,99,A.settings.tabOn,function() change(10,3) end)
    end

    local function rewardBook()
        local p=pageRoot
        heading(p,"Level gifts")
        local chests=(state.chests.Sticker or 0)+(state.chests["Blue Ribbon"] or 0)
        local summary=number(state.levelPaper).." Paper   +   "..chests..(chests==1 and " chest" or " chests")
        art(p,"Paper",A.shop.iconPaperPile,1023,266,69,52)
        word(p,"Earned",1107,262,188,60,44,Enum.TextXAlignment.Left,colors.green)
        word(p,summary,1284,262,426,60,43,Enum.TextXAlignment.Right,inkBlue)
        for offset=0,9 do
            local at=first+offset
            if at>P.cap then break end
            local gift=gifts[at]
            local y=333+offset*44
            local done=at<=state.level
            local upcoming=at==state.level+1
            if upcoming then art(p,"Next highlight",A.results.rowHighlight,1025,y,688,46,-.5) end
            line(p,1028,y+43,682,2,colors.blue,.5)
            word(p,"Level "..at,1042,y,178,44,39,Enum.TextXAlignment.Left,inkBlue)
            local reward=gift.paper.." Paper"..(gift.chest and " + "..gift.chest.." chest" or "")
            word(p,reward,1222,y,364,44,38,Enum.TextXAlignment.Left)
            if done then
                art(p,"Earned",A.trainingboard.tick,1640,y+1,41,40)
            else
                word(p,upcoming and "Next" or "Locked",1592,y,105,44,34,nil,upcoming and colors.green or colors.red)
            end
        end
        local last=state.summary
        word(p,"Last Paper payout",1026,787,301,55,39,Enum.TextXAlignment.Left,colors.red)
        local amount=if last then "Match +"..number(last.paperMilli/1000).."   /   Levels +"..number(state.lastGift) else "Play a match for Paper"
        word(p,amount,1325,787,382,55,38,Enum.TextXAlignment.Right,inkBlue)
        word(p,"Level gifts repeat each time you Prestige.",1027,839,685,48,37,nil,colors.green)
        paperButton(p,"Earlier","< Earlier",1028,908,220,74,A.settings.tabOn,function()
            first=first==2 and 42 or first-10
            draw()
        end)
        word(p,((first-2)//10+1).." / 5",1252,907,225,74,44,nil,inkBlue)
        paperButton(p,"Later","Later >",1483,908,221,74,A.settings.tabOn,function()
            first=first==42 and 2 or first+10
            draw()
        end)
    end

    local function testPocket()
        local pilot=game.Players.LocalPlayer
        if not practice or pilot:GetAttribute("InMatch") or pilot:GetAttribute("DevAll") then return end
        local pocket=layer(pageRoot,"Practice tools",184,686,710,274)
        pocket.ZIndex=12
        pocket.Visible=false
        art(pocket,"Tools",A.results.xpCard,0,-38,710,351)
        strip(pocket,"Test match payout",46,54,298,85,"green",function() action("round") end)
        if state.prestige<P.max and state.level==P.cap then
            strip(pocket,"Review Prestige",355,54,302,85,"yellow",function() change(4) end)
        elseif state.level<P.cap then
            strip(pocket,"Test level 50",355,54,302,85,"yellow",function() action("cap") end)
        end
        strip(pocket,"Close",212,151,285,80,"red",function() pocket.Visible=false end)
        local toggle=paperButton(pageRoot,"Practice","Test",4,939,106,65,A.settings.tabOff,function() pocket.Visible=not pocket.Visible end)
        toggle.ZIndex=8
    end

    local function review()
        local strip,note=Board.Journal.button,Board.Journal.note
        local n=state.prestige+1
        if n>P.max then return end
        local ready=state.level==P.cap
        local prize=Ladder.rows[n]
        local earned=Ladder.changes(n)
        local function panel(index,title,tint)
            local x=192+517*(index-1)
            local paper=Board.Journal.panel(pageRoot,title,x,266,491,507,({2,3,5})[index])
            Board.Journal.loud(paper,title,29,30,433,69,54,colors.blue)
            return function(i,text,color)
                word(paper,text,34,107+(i-1)*60,423,57,40,nil,color)
            end
        end
        strip(pageRoot,"Back to board",161,123,368,92,"blue",function() change(3) end)
        Board.Journal.loud(pageRoot,"Prestige "..n,704,119,512,110,70,colors.blue)
        strip(pageRoot,"My profile",1381,123,364,92,"blue",function() change(1) end)
        local gains=panel(1,"You get",Color3.fromRGB(255,231,139))
        gains(1,prize.name,colors.green)
        gains(2,"+1.5% match Paper")
        gains(3,"+2% match XP")
        for i,text in earned do gains(3+i,text) end
        local kept=panel(2,"You keep",Color3.fromRGB(196,246,201))
        kept(1,number(state.paper).." Paper",colors.green)
        kept(2,"Looks, boosts and passes")
        kept(3,"Stats and all five loadouts")
        kept(4,"All Robux purchases")
        local protected={}
        for _,item in state.tokens.items do
            if item.kept then table.insert(protected,item.kind) end
        end
        kept(5,"Unused tokens and unlocks",colors.green)
        if #protected>0 and combined then
            strip(pageRoot,"See "..#protected.." kept",777,664,357,84,"green",function() change(11,{kind=protected[1]}) end)
        else kept(6,"No repeat Robux charge.") end
        local reset=panel(3,"What resets",Color3.fromRGB(255,216,194))
        local items={}
        for _,item in state.gear do
            if item.era=="paper" or item.era=="new" then table.insert(items,item) end
        end
        reset(1,"Level "..state.level.." to level 1, zero XP",colors.red)
        reset(2,"Early access resets.")
        reset(3,"Starter planes fill locked builds.")
        local pages=math.max(1,math.ceil(#items/2))
        gearIndex=math.min(gearIndex,pages)
        for i=(gearIndex-1)*2+1,math.min(gearIndex*2,#items) do
            local item=items[i]
            reset(4+(i-1)%2,item.name..(item.era=="paper" and "   Buy again" or "   Free at level "..item.level),colors.red)
        end
        if pages>1 then
            strip(pageRoot,"Parts "..gearIndex.." / "..pages,1299,661,345,86,"blue",function()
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
    local album=combined and require(script.Parent:WaitForChild("PilotAlbum")).new(cover,request,change)
    if combined then
        id.frame.AnchorPoint=Vector2.zero
        id.frame.Position=UDim2.fromOffset(187,298)
        id.frame.UIScale.Scale=1.045
        id.frame.ZIndex=2
    end
    -- Card inserts share a parent with the four paper squares. A late
    -- square must never hide the flag or lifetime match count.
    for _,item in id.frame:GetChildren() do
        if item.Name=="Number" or item.Name=="iconFlag" then item.ZIndex=math.max(item.ZIndex,2) end
    end
    function draw()
        if pageRoot then pageRoot:Destroy() end
        if binding then binding:Destroy() binding=nil end
        pageRoot=Instance.new("Frame")
        pageRoot.Size=UDim2.fromScale(1,1)
        pageRoot.BackgroundTransparency=1
        pageRoot.Parent=sheet
        hold=nil
        id.update(state)
        Medal.apply(id.frame:FindFirstChild("RankBadge",true),state.level,state.prestige)
        id.frame.Visible=tab<=2
        if album then
            if tab==10 then album.open(pageRoot,state,selected) return end
            album.close()
            if tab==3 or tab==4 or tab==8 or tab==11 then
                Board.Journal.book(pageRoot,3,change)
            elseif tab==5 then
                -- Open the wide foldout. Mirror just the blue cover, excluding
                -- the metal rings from the center of the continuous spread.
                local index="Rank badges"
                art(pageRoot,"Index",deskPath.."tab-selected.png",754,1,412,106)
                for i=0,2 do
                    local part=art(pageRoot,"Foldout",deskPath.."binder-left.png",78+i*588,48,588,978)
                    part.ImageRectOffset=Vector2.new(i==2 and 580 or i==1 and 60 or 0,0)
                    part.ImageRectSize=Vector2.new(i==2 and -580 or i==1 and 520 or 580,954)
                end
                word(pageRoot,index,780,3,360,57,41,nil,inkBlue)
            end
        end
        if tab==11 then
            local function choose(page)
                if busy then return end
                selected=page
                draw()
            end
            local function spend(kind,key)
                local resetting=kind=="respec"
                if busy or not selected or (resetting and not selected.reset) or selected.id~=key then return end
                local returnKind=selected.kind
                local original=state.rev
                busy=true
                local ok,new=pcall(request,kind,original,key)
                busy=false
                local success=false
                if ok and type(new)=="table" and new.tokens then
                    state=new
                    if resetting then
                        success=state.rev==original+1 and state.tokens.used==0
                    else
                        for _,item in state.tokens.items do
                            if item.id==key and item.kept then success=true break end
                        end
                    end
                end
                if tab==11 and cover.Visible then
                    choose({kind=returnKind,index=1,message=if success and resetting then "Tokens returned. You can choose new items." elseif success then "Permanent unlock saved. Ready in the hangar."
                        else "No change confirmed. Reopen Tokens to check your balance."})
                end
            end
            Board.tokens(pageRoot,state,selected,change,choose,spend)
            return
        elseif tab==7 then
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
        if album then
            local firstNew
            local newGroups={}
            if not game.Players.LocalPlayer:GetAttribute("DevAll") then
                for i,row in require(root.Trial.Achievements).rows do
                    if state.awards.earned[row.id] and not seenTitles[row.id] then
                        local group=row.group
                        firstNew=firstNew or group
                        newGroups[group]=true
                    end
                end
            end
            if tab==9 then
                selected=selected or firstNew or 1
                require(script.Parent.AwardBoard)(pageRoot,state.awards,selected,change,word,strip,note,newGroups,seenTitles,function(id,group)
                    if busy then return end
                    selected=group or selected
                    busy=true
                    local ok,data=pcall(request,"wear",state.rev,id)
                    busy=false
                    if ok and data then state=data end
                    draw()
                end)
                return
            end
            binding=layer(sheet,"Journal",0,0,1920,1080)
            pageRoot.ZIndex=3
            journalTabs(binding,tab,firstNew,change,exit)
            leftPage()
            if tab==1 then
                logPage(pageRoot,state,selected=="details",function()
                    change(1,if selected=="details" then nil else "details")
                end)
            else rewardBook() end
            album.identity(pageRoot,id.frame)
            testPocket()
            return
        end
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
        if not cover.Visible then
            cancel()
            if album then album.close() end
        end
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
