local root=game.ReplicatedStorage.FlyFightPaper
local A=require(root.Shared.UIAssets)
local UI=require(script.Parent.PaperUI)
local Medal=require(script.Parent.PrestigeFrame)
local Ladder=require(root.Trial.Ladder)
local P=require(root.Trial.Progress)

local function color(hex) return Color3.fromHex(hex) end
local navy,blue,green,cream,gold=color("28344D"),color("254688"),color("125535"),color("FFF3D3"),color("FFE074")
local ids={plane=A.mainmenu.plane,trail=A.shop.sparkle,gift=A.shop.iconGiftBox,smile=A.mainmenu.smiley,star=A.results.goldStar}
local function container(parent,name,x,y,w,h)
    local frame=Instance.new("Frame")
    frame.Name=name
    frame.BackgroundTransparency=1
    frame.Size=UDim2.fromOffset(w,h)
    frame.Position=UDim2.fromOffset(x,y)
    frame.Parent=parent
    return frame
end
local function paper(parent,x,y,w,h,c,rotation)
    if math.min(w,h)<35 then
        local rule=container(parent,"Line",x,y,w,h)
        rule.BackgroundColor3=c
        rule.BackgroundTransparency=0
        rule.BorderSizePixel=0
        return rule
    end
    local sheet=UI.image(parent,"Paper",w/h>4 and A.mainmenu.cardWhite or A.shop.itemSquare,x,y,w,h,rotation)
    sheet.ImageColor3=c or cream
    sheet.ScaleType=if w/h>4 then Enum.ScaleType.Crop else Enum.ScaleType.Stretch
    return sheet
end
local function click(parent,title,x,y,w,h,callback)
    local button=Instance.new("TextButton")
    button.Text=""
    button.BackgroundTransparency=1
    button.Name=title
    button.Position=UDim2.fromOffset(x,y)
    button.Size=UDim2.fromOffset(w,h)
    button.ZIndex=20
    button.Parent=parent
    button.Activated:Connect(callback)
    return button
end
local function tack(p,x,y,red)
    local pin=UI.image(p,"Pin",red and A.hud.pinRed or A.hud.pinBlue,x-18,y-12,36,36)
    pin.ZIndex=7
end

local B={}
function B.draw(parent,state,selected,go,word,strip,note,exampleRank)
    local rank=state.prestige
    local nextRank=math.min(P.max,rank+1)
    local ready=rank<P.max and state.level==P.cap
    local function label(p,text,x,y,w,h,size,c)
        return word(p,text,x,y,w,h,size,nil,c or navy)
    end
    local function action()
        if rank==P.max then go(1) else go(4) end
    end
    if selected==0 or exampleRank then
        rank=exampleRank or rank
        local t=Ladder.totals(rank)
        strip(parent,"Back to board",164,124,358,92,"blue",function() go(3) end)
        strip(parent,exampleRank and "Prestige "..rank or "My perks",697,115,523,114,"yellow")
        strip(parent,"My profile",1393,124,350,92,"blue",function() go(1) end)
        local function list(x,title,entries)
            local host=paper(parent,x,276,750,498,color("FFF8E2"))
            tack(host,375,16,false)
            label(host,title,22,54,706,68,59,blue)
            for i,pair in entries do
                local y=140+(i-1)*80
                word(host,pair[1],60,y,401,60,49,Enum.TextXAlignment.Left,navy)
                word(host,pair[2],470,y,218,60,47,Enum.TextXAlignment.Right,green)
            end
        end
        if exampleRank then
            local e=Ladder.example(rank)
            list(167,"Example payouts",{{"330 match Paper",tostring(e.paper)},{"1,190 match XP",tostring(e.xp)},
                 {"5,600 Paper duplicate",e.refund.." back"},{"Refund rate",t.refund.."%"}})
            list(993,"Time and streaks",{{"Treasure Map",string.format("%dm %02ds",e.mapSeconds//60,e.mapSeconds%60)},
                 {"Miss day 28","Day "..e.dayAfterMiss},{"Free streak save",t.free.." days"},{"Daily rerolls",tostring(e.rerolls)}})
            strip(parent,"Previous",186,842,348,92,"blue",function() go(8,(rank+10)%11) end)
            strip(parent,"My perks",724,842,468,92,"green",function() go(3,0) end)
            strip(parent,"Next",1386,842,348,92,"blue",function() go(8,(rank+1)%11) end)
            return
        end
        list(167,"Prestige "..rank.." totals",{{"Match Paper","+"..t.paper.."%"},{"Match XP","+"..t.xp.."%"},
             {"Duplicate refunds",t.refund.."%"},{"Treasure Map speed","+"..t.playtime.."%"}})
        list(993,"Other benefits",{{"Saved planes",t.slots.." slots"},{"Daily rerolls",t.rerolls},
             {"Missed gift setback",rank==0 and "Day 1" or t.back.." days"},{"Free streak save","Every "..t.free.." days"}})
        note(parent,"Matches pay sample Paper and XP. Other perks are previews.",170,841,1016,85,cream,41)
        strip(parent,"See examples",1244,834,481,102,"green",function() go(8,rank) end)
        return
    elseif selected then
        local n=selected
        local r=Ladder.rows[n]
        local t=Ladder.totals(n)
        strip(parent,"Back to board",164,124,358,92,"blue",function() go(3) end)
        strip(parent,"Prestige "..n,697,115,523,114,"yellow")
        strip(parent,"My profile",1393,124,350,92,"blue",function() go(1) end)
        local left=paper(parent,169,264,712,536,color("FFEDC0"))
        tack(left,58,23,true)
        tack(left,655,23,true)
        label(left,r.name,45,37,622,75,63)
        local medal=container(left,"Frame sample",246,113,220,220)
        Medal.draw(medal,state.level,n,1)
        label(left,Medal.label(n),39,375,634,53,44)
        label(left,r.detail,39,433,634,61,42,blue)
        local right=paper(parent,914,264,831,536,color("FFF9E7"))
        tack(right,414,17,false)
        label(right,"New at Prestige "..n,62,44,707,60,54,green)
        local gains=Ladder.changes(n)
        label(right,"+1.5% match Paper    /    +2% match XP",42,107,747,47,41,green)
        for i,text in gains do
            label(right,text,42,154+(i-1)*46,747,46,42)
        end
        paper(right,63,297,703,3,color("C19268"))
        label(right,"Total match bonuses",47,309,737,58,48,blue)
        note(right,"+"..t.paper.."% Paper",71,383,329,79,color("FFDC69"),49)
        note(right,"+"..t.xp.."% XP",426,383,329,79,color("A4DFEF"),49)
        label(right,t.refund.."% refunds   /   "..t.slots.." slots   /   +"..t.playtime.."% map speed",39,464,753,52,36)
        if n>1 then strip(parent,"Previous",186,842,348,92,"blue",function() go(3,n-1) end) end
        local caption=n<=rank and "Earned" or n==nextRank and (ready and "Review Prestige" or "Reach level "..P.cap) or "Preview only"
        if n==nextRank and ready then
            strip(parent,caption,724,833,480,107,"green",action)
        else
            strip(parent,"Preview ceremony",676,836,570,104,"green",function() go(7,n) end)
        end
        if n<P.max then strip(parent,"Next reward",1386,842,348,92,"blue",function() go(3,n+1) end) end
        return
    end

    strip(parent,"My profile",160,120,357,92,"blue",function() go(1) end)
    strip(parent,"Prestige rewards",685,111,552,116,"yellow")
    note(parent,"Level "..state.level.."   /   Prestige "..rank,1343,132,403,79,color("FFF3D3"),44)
    local middle=506
    local spacing=149
    local function center(i) return 289+(i-1)*spacing end
    -- Two paper cords, big pins at milestones and a traveling plane at the next goal.
    paper(parent,center(1),middle-14,9*spacing,32,navy)
    paper(parent,center(1),middle-10,9*spacing,20,color("FFF0BA"))
    if rank>1 then paper(parent,center(1),middle-8,(rank-1)*spacing,16,color("45B582")) end
    for n,r in Ladder.rows do
        local x=center(n)
        local above=n%2==1
        local big=n==5 or n==10
        local current=n==rank+1
        local earned=n<=rank
        local d=big and 118 or n<5 and 115 or 102
        local w=big and 288 or 241
        local h=big and 177 or 155
        local y=above and 330 or 699
        local paperColor=earned and "B5EBBB" or current and "FFE17B" or n==10 and "F2C1EF" or big and "FFDC84" or "FFFAE6"
        paper(parent,x-5,math.min(y,middle),10,math.abs(y-middle),navy)
        paper(parent,x-2,math.min(y,middle),4,math.abs(y-middle),cream)
        local tilt=(n%3-1)*2
        local card=paper(parent,x-w/2,y-h/2,w,h,color(paperColor),tilt)
        tack(card,w/2,10,current or big)
        local symbolSize=big and 83 or 66
        local icon=UI.image(card,"Prize placeholder",ids[r.art],w/2-symbolSize/2,30,symbolSize,symbolSize,-6)
        if r.art=="trail" then
            UI.image(card,"Small sparkle",A.shop.sparkle,w/2-52,46,31,31,12)
            UI.image(card,"Small sparkle",A.shop.sparkle,w/2+33,25,24,24,30)
        end
        if r.art=="plane" then icon.ImageColor3=n==1 and color("7DCBFF") or color("FFB451") end
        label(card,tostring(n),13,28,59,62,55,blue)
        if earned then UI.image(card,"Earned",A.trainingboard.tick,w-65,38,46,45)
        elseif current then
            label(card,"Next",w-73,36,62,48,37,green)
        else
            label(card,"?",w-60,25,45,59,52,blue)
        end
        label(card,r.label,12,h-62,w-24,53,big and 46 or 41)
        click(parent,"Reward "..n,x-w/2,y-h/2,w,h,function() go(3,n) end)
        local medal=container(parent,"Rank "..n,x-d/2,middle-d/2,d,d)
        Medal.draw(medal,state.level,n,1)
        click(parent,"Inspect "..n,x-74,middle-69,148,156,function() go(3,n) end)
    end
    local t=Ladder.totals(rank)
    local current=paper(parent,161,814,1098,133,color("FFF4DD"))
    label(current,"My perks  >",22,9,289,57,47,green)
    label(current,"+"..t.paper.."% Paper",318,9,249,57,45)
    label(current,"+"..t.xp.."% XP",576,9,181,57,45)
    label(current,t.refund.."% duplicate refund",774,9,304,57,42)
    local tip=rank==P.max and "All ten Prestiges earned!" or "Next   "..Ladder.rows[nextRank].name.."     /     Tap a prize to see the perks."
    label(current,tip,31,67,1036,52,39,blue)
    click(parent,"My perks",161,814,1098,133,function() go(3,0) end)
    strip(parent,rank==P.max and "My profile" or ready and "Review Prestige" or "How to Prestige",
          1301,829,447,106,ready and "green" or "blue",action)
end
return B
