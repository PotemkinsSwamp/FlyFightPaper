-- UI receives only a public profile snapshot and a small request adapter.
local root=game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local A=require(root.Shared.UIAssets)
local P=require(root.Trial.Progress)
local Ranks=require(root.Shared.Ranks)
local UI=require(script.Parent.PaperUI)
local Card=require(script.Parent.ProfileCard)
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
    return function(i,left,right,color)
        local y=(120+(i-1)*58.36)*734/875-43
        if right then
            word(sheet,left,118,y,307,49,42,Enum.TextXAlignment.Left)
            word(sheet,tostring(right),428,y,153,49,43,Enum.TextXAlignment.Right,color or colors.blue)
        else
            word(sheet,left,118,y,466,49,if i==1 then 53 else 42,Enum.TextXAlignment.Left,color or colors.ink)
        end
    end
end
local function badge(parent,level,prestige,x,y,d)
    local b=Ranks.badge(level,prestige)
    b.Size=UDim2.fromOffset(d,d)
    b.Position=UDim2.fromOffset(x,y)
    b.Parent=parent
end

-- Compare shares of the same unspecified budget, never actual currency.
local groups={{2,10},{11,28},{29,39},{40,40},{41,P.cap}}
local options={"Equal per level","By XP","Half and half"}
local costs,total={},0
for i,r in groups do
    costs[i]=P.threshold(r[2])-P.threshold(r[1]-1)
    total+=costs[i]
end

return function(gui,request,practice)
    local cover,sheet=UI.screen(gui,"MyProfile",A.mainmenu.bg)
    local state=request("read")
    local tab,choice,busy,message=1,3,false,nil
    local pageRoot,hold,holding
    local gearIndex=1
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
            gearIndex=1
        elseif key=="reset" then
            message="Sample restored"
            tab=1
        elseif key=="cap" then
            message="Level "..state.level.." reached"
            tab=3
        else
            message=if state.lastLevels>0 then "Level "..state.level.." reached!" else "+"..number(state.summary.xpMilli/1000).." XP"
        end
        draw()
    end

    local function change(n)
        if busy then return end
        cancel()
        tab=n
        message=nil
        draw()
    end
    local function flightLog(line)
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
        line(12,"Prestige stars",state.prestige,colors.green)
        local rank,delta=Ranks.next(state.level)
        note(pageRoot,rank and "Next rank" or "Highest rank",1330,267,392,73)
        badge(pageRoot,delta and state.level+delta or state.level,state.prestige,1432,345,184)
        note(pageRoot,rank and (rank.." at level "..(state.level+delta)) or Ranks.name(state.level),1312,540,430,74,Color3.fromRGB(195,235,255))
    end
    local function rewardPlan(line)
        line(1,"Reward planner",nil,colors.red)
        line(2,"Share of a full run's Paper")
        for i,r in groups do
            local byXP=costs[i]/total
            local flat=(r[2]-r[1]+1)/(P.cap-1)
            local share=if choice==1 then flat elseif choice==2 then byXP else (flat+byXP)/2
            local range=if r[1]==r[2] then "Level "..r[1] else "Levels "..r[1].." to "..r[2]
            line(2+i,range,string.format("%.1f%%",100*share))
        end
        line(8,"Level "..state.level.." of "..P.cap,nil,colors.green)
        line(9,"Levels earned so far",state.slots)
        line(10,"Paper amounts are open.")
        line(11,"Chest levels are open.")
        line(12,"No rewards paid in this test.",nil,colors.red)
        note(pageRoot,"Compare plans",1320,268,408,77)
        for i,title in options do
            strip(pageRoot,(i==choice and "> " or "")..title,1320,360+91*(i-1),410,86,choice==i and "yellow" or "blue",function()
                choice=i
                draw()
            end)
        end
    end
    local function prestige(line)
        local maxed=state.prestige>=P.max
        local ready=not maxed and state.level>=P.cap
        local nextRank=math.min(state.prestige+1,P.max)
        local row=P.gift(nextRank)
        line(1,maxed and "Top Prestige" or "Earn Prestige "..nextRank,nil,colors.red)
        line(2,maxed and "All stars earned!" or "Restart at level 1 with 0 XP.")
        line(3,"Keep Paper, looks and stats.",nil,colors.green)
        line(4,"Keep boosts and passes.",nil,colors.green)
        local lost=0
        for _,item in state.gear do if item.era=="paper" then lost+=1 end end
        line(5,"Paper parts reset",lost,colors.red)
        line(6,"Earlier Robux parts stay usable.")
        line(7,"New Robux parts stay yours.")
        line(8,"They reopen at their level.")
        line(9,"Locked builds use starter parts.")
        line(10,"Gift calendar",nil,colors.blue)
        line(11,"Unsaved missed day","-"..row.back_days.." days")
        line(12,"Free save every",row.free_save_days.." days")
        local pages=math.max(1,math.ceil(#state.gear/3))
        gearIndex=math.min(gearIndex,pages)
        if pages>1 then
            strip(pageRoot,"Gear  "..gearIndex.." / "..pages.."    >",1310,252,438,81,"blue",function()
                cancel()
                gearIndex=gearIndex%pages+1
                draw()
            end)
        else
            note(pageRoot,#state.gear>0 and "Your equipment" or "Starter parts only",1310,261,438,68)
        end
        local order={legacy=1,new=2,paper=3}
        local items=table.clone(state.gear)
        table.sort(items,function(a,b)
            if a.era==b.era then return a.name<b.name end
            return order[a.era]<order[b.era]
        end)
        for i=(gearIndex-1)*3+1,math.min(#items,gearIndex*3) do
            local item=items[i]
            local y=333+((i-1)%3)*98
            local caption
            if maxed and item.usable then caption="Available"
            elseif item.era=="new" then caption=(item.usable and "Usable again at " or "Locked until ").."level "..item.level
            elseif item.era=="legacy" then caption="Always usable"
            else caption="Buy again with Paper" end
            local tag=UI.image(pageRoot,"Equipment",A.mainmenu.cardWhite,1310,y,438,94)
            tag.ScaleType=Enum.ScaleType.Stretch
            word(tag,item.name,24,5,390,42,39)
            word(tag,caption,22,45,394,39,34,nil,item.era=="legacy" and colors.green or colors.red)
        end
        if ready then
            local b,ink=strip(pageRoot,"Hold 2s to Prestige",204,810,418,98,"green")
            b.Selectable=true
            hold={b=b,ink=ink}
            hold.begin=function(e)
                if busy or holding then return end
                if e.UserInputType~=Enum.UserInputType.MouseButton1 and e.UserInputType~=Enum.UserInputType.Touch
                    and e.KeyCode~=Enum.KeyCode.ButtonA then return end
                local active={input=e}
                holding=active
                local ok,armed=pcall(request,"arm",state.rev)
                if holding==active then
                    if ok and armed==true then active.start=os.clock() else cancel() end
                end
            end
            b.InputBegan:Connect(hold.begin)
            b.MouseLeave:Connect(cancel)
        else
            note(pageRoot,maxed and "10 stars earned!" or "Ready at level "..P.cap,200,814,420,80)
        end
    end
    local id=Card.new(sheet,194,262)
    function draw()
        if pageRoot then pageRoot:Destroy() end
        pageRoot=Instance.new("Frame")
        pageRoot.Size=UDim2.fromScale(1,1)
        pageRoot.BackgroundTransparency=1
        pageRoot.Parent=sheet
        hold=nil
        id.update(state)
        for i,title in {"My profile","Level rewards","Prestige"} do
            strip(pageRoot,title,({196,755,1310})[i],113,433,106,tab==i and "yellow" or "blue",function() change(i) end)
        end
        local line=page(pageRoot)
        if tab==1 then flightLog(line) elseif tab==2 then rewardPlan(line) else prestige(line) end
        if tab~=3 then
            note(pageRoot,message or (practice and "Practice profile" or "My pilot card"),193,810,438,84)
        elseif message then
            note(pageRoot,message,204,915,414,58,colors.cream,35)
        end
        if practice then
            strip(pageRoot,"Play sample match",1314,651,422,91,"green",function() action("round") end)
            strip(pageRoot,"Jump to level 50",1314,752,422,91,"yellow",function() action("cap") end)
            strip(pageRoot,"Reset sample",1314,853,422,91,"red",function() action("reset") end)
        end
    end
    input.InputEnded:Connect(function(e)
        if holding and holding.input==e then cancel() end
    end)
    input.WindowFocusReleased:Connect(cancel)
    run.PreRender:Connect(function()
        if not hold then return end
        if not holding or not holding.start then hold.ink.Text="Hold 2s to Prestige" return end
        local elapsed=os.clock()-holding.start
        hold.ink.Text=string.format("Hold %.1f s",math.max(0,2-elapsed))
        if elapsed>=2 then task.spawn(action,"hold") end
    end)
    draw()
    cover.Visible=true
    return {show=change,action=action,reviewHold=practice and function(seconds)
        assert(hold)
        hold.begin({UserInputType=Enum.UserInputType.Touch})
        task.wait(seconds)
        cancel()
    end or nil}
end
