local root=game.ReplicatedStorage:WaitForChild("FlyFightPaper")
local A=require(root.Shared.UIAssets)
local UI=require(script.Parent.PaperUI)
local Medal=require(script.Parent.PrestigeFrame)
local Ladder=require(root.Trial.Ladder)
local P=require(root.Trial.Progress)
local color=Color3.fromHex
local navy,blue,green,cream,gold=color("193861"),color("214770"),color("10583C"),color("FFF8E8"),color("FFDF68")
local ids={plane=A.mainmenu.plane,trail=A.shop.sparkle,gift=A.shop.iconGiftBox,smile=A.mainmenu.smiley,star=A.shop.iconPassStar}
local J={blue=navy,green=green}
local B={Journal=J}
local Torn=require(script.Parent.TornPaper)
local chest=require(script.Parent.ChestPapersLayout)
local colors={"4AA5E5","FFB230","3AC7AB","A082D9","FC817F"}
local function frame(p,name,x,y,w,h,tint)
    local f=Instance.new("Frame")
    f.BackgroundTransparency=tint and 0 or 1
    f.BackgroundColor3=tint or Color3.new(1,1,1)
    f.BorderSizePixel=0
    f.Name=name
    f.Position=UDim2.fromOffset(x,y)
    f.Size=UDim2.fromOffset(w,h)
    f.Parent=p
    return f
end
-- Reuse the same cutouts and source rectangles as the chest opening.
local function cut(p,name,sheet,key,cx,cy,w,angle)
    local r=chest[sheet][key]
    local h=w*r.h/r.w
    local im=UI.image(p,name,A.chestPapers[sheet],cx-w/2,cy-h/2,w,h,angle)
    im.ImageRectOffset=Vector2.new(r.x,r.y)
    im.ImageRectSize=Vector2.new(r.w,r.h)
    im.ScaleType=Enum.ScaleType.Stretch
    return im
end
local function fit(p,name,id,x,y,w,h,angle)
    local im=UI.image(p,name,id,x,y,w,h,angle)
    im.ScaleType=Enum.ScaleType.Fit
    return im
end
local function ink(p,text,x,y,w,h,size,c,align)
    local l=UI.ink(p,"Ink",text,x,y,w,h,math.floor(math.min(size*1.22,h*.92)),align)
    l.TextColor3=c or UI.INK
    l.UIStroke.Color=l.TextColor3
    UI.fitWords(l,w-4)
    return l
end
local function loud(p,text,x,y,w,h,size,tint)
    local l=UI.words(p,"Lettering",text,x,y,w,h,math.floor(size*1.38))
    l.TextColor3=tint or UI.INK
    l.TextXAlignment=Enum.TextXAlignment.Center
    -- Keep the cream crayon edge. A second heavy outline closes counters at phone size.
    local fill=l:FindFirstChild("CrayonInk")
    if fill then
        local stroke=fill:FindFirstChildOfClass("UIStroke")
        local function weight()
            stroke.Enabled=true
            stroke.Thickness=l.TextSize*(p:IsA("GuiButton") and .016 or .018)
        end
        weight()
        l:GetPropertyChangedSignal("TextSize"):Connect(weight)
        l:GetPropertyChangedSignal("Text"):Connect(weight)
    end
    UI.fitWords(l,w-4)
    return l
end
J.ink,J.loud,J.fit=ink,loud,fit
function J.word(p,t,x,y,w,h,size,align,c)
    return ink(p,t,x,y,w,h,size,c,align)
end
local function click(p,name,x,y,w,h,fn)
    local b=Instance.new("ImageButton")
    b.Name=name
    b.Position=UDim2.fromOffset(x,y)
    b.Size=UDim2.fromOffset(w,h)
    b.BackgroundTransparency=1
    b.Selectable=fn~=nil
    if fn then b.Activated:Connect(fn) end
    b.Parent=p
    return b
end
function J.button(p,name,x,y,w,h,tint,fn)
    local b=click(p,name,x,y,w,h,fn)
    local back=name=="My profile" or name=="Back" or name=="Back to board"
    local grass=tint=="green"
    local label=if name=="< Up" then "Up" elseif name=="Down >" then "Down" elseif name=="My profile" then "<  My profile" else name
    b.Image=if back then A.deskMenu.stripRed elseif grass then A.settings.tabGreen else A.settings.tabOn
    b.ScaleType=Enum.ScaleType.Fit
    local ph=math.min(h,w/(back and 4.24 or grass and 2.91 or 2.76))
    local pw=math.min(w,ph*(back and 4.24 or grass and 2.91 or 2.76))
    local cy=h*.5-(grass and ph*.078 or 0)
    local cap=math.min(42,ph*.54)
    local text=loud(b,label,(w-pw*.81)/2,cy-ph*.37,pw*.81,ph*.74,cap)
    if name=="< Up" or name=="Down >" then
        local up=name=="< Up"
        local center=w/2+(up and -56 or 80)
        for i=-1,1,2 do
            local mark=frame(b,"Chevron",center+i*6-9,cy-2,18,5,UI.INK)
            mark.Rotation=i*(up and 43 or -43)
        end
    end
    return b,text
end
function J.sketch(p,x,y,w,n)
    local item=({"planet","pencil","sparkle","apple","plane"})[n%5+1]
    local width=item=="planet" and w or .71*w
    local im=cut(p,"Margin doodle",item=="plane" and "paper" or "sticker",item,x+w*.5,y+w*.37,width,n%2==0 and -9 or 10)
    im.ImageTransparency=.11
end
function J.tint(holder,tint)
    for _,im in holder.Paper:GetChildren() do
        if im.Name=="Part" then im.ImageColor3=tint end
    end
end
function J.tileButton(b)
    b.Image=""
    Torn.dress(b,"board")
end
function J.panel(p,name,x,y,w,h,n,face,angle)
    local f=frame(p,name,x,y,w,h)
    f.Rotation=angle or 0
    local function dress(id,pad,tint)
        local layer=frame(f,id,pad,pad,w-2*pad,h-2*pad)
        layer.ZIndex=0
        Torn.dress(layer,"board",n%4,h>w)
        J.tint(layer,tint)
    end
    dress("Construction paper",0,color(colors[n]))
    dress("Mount",math.clamp(math.min(w,h)*.043,8,15),face or color("FFF7EF"))
    return f
end
function J.disk(p,icon,cx,cy,size)
    local plate=fit(p,"Blue sticker",A.settings.sticker.blue,cx-size/2,cy-size/2,size,size,-6)
    plate.ImageColor3=color("A3BAE7")
    if icon then fit(p,"Reward",icon,cx-size*.403,cy-size*.403,size*.806,size*.806,-4) end
end
function J.badge(p,icon,cx,y,size,n)
    local w=size*.78
    cut(p,"TitleStar","blue_ribbon","rosette",cx,y+size*.52,w,0)
    fit(p,"Medallion",A.shop.circlePale,cx-w*.30,y+size*.15,w*.60,w*.60).ImageColor3=gold
    fit(p,"Inlay",A.shop.circlePale,cx-w*.266,y+size*.177,w*.532,w*.532).ImageColor3=color(colors[n]):Lerp(cream,.57)
    fit(p,"Illustration",icon,cx-w*.255,y+size*.182,w*.51,w*.51,-7)
end
function J.check(p,x,y,size)
    fit(p,"Earned seal",A.shop.circlePale,x,y,size,size).ImageColor3=color("C5FFD9")
    fit(p,"Earned",A.trainingboard.tick,x+size*.15,y+size*.15,size*.7,size*.7,4)
end
function J.progress(p,done,total,w,y,n)
    local width=w*.76
    ink(p,UI.commas(done).." / "..UI.commas(total),12,y,w-24,57,43,navy)
    local track=frame(p,"Progress",(w-width)/2,y+62,width,18,color("D5C6B2"))
    Instance.new("UICorner",track).CornerRadius=UDim.new(.5,0)
    if done>0 then
        local fill=frame(track,"Found",0,0,width*math.min(done/total,1),18,color(colors[n]):Lerp(navy,.52))
        Instance.new("UICorner",fill).CornerRadius=UDim.new(.5,0)
    end
end
function J.header(p,category,name,seed)
    local w=math.clamp(#name*36+45,249,666)
    local left=(1586-w)/2
    local span=math.clamp(#category*20+38,230,396)
    ink(p,string.upper(category),793-span/2,0,span,43,32,blue)
    for i=-1,1,2 do
        local line=frame(p,"Pencil line",793+i*(span/2+32)-25,21,50,2,blue)
        line.Rotation=-i*4
    end
    local highlight=UI.image(p,"Underline",A.results.rowHighlight,left,83,w,45,-2)
    highlight.ScaleType=Enum.ScaleType.Stretch
    highlight.ImageColor3=color("FFC230")
    loud(p,name,left-8,31,w+16,98,100,navy).Rotation=-1
    -- Follow the paper dart with a broken pen line, like the chalk dashes in ControlZone.
    for i=0,13 do
        local t=i/13
        local a=t*math.pi*3
        local x=left-241+126*t+26*math.sin(a)
        local y=72+19*math.cos(a)
        local heading=math.atan2(-19*math.sin(a),126/(math.pi*3)+26*math.cos(a))
        local dash=frame(p,"Flight path",x,y,11,4,blue)
        dash.Rotation=math.deg(heading)
    end
    fit(p,"Dart",A.mainmenu.plane,left-126,14,118,111,8)
    fit(p,"Foil",A.results.goldStar,left+w+16,33,63,63,10)
    fit(p,"Star",A.shop.sparkle,left+w+84,27,33,33,-12)
    fit(p,"Star",A.shop.sparkle,left+w+88,86,23,23,15)
    J.sketch(p,18,44,95,seed)
    if left>445 then J.sketch(p,111,70,55,seed+2) end
end
function J.note(p,text,x,y,w,h,_,size)
    return ink(p,text,x+9,y,w-18,h,size or 37,navy)
end
-- The cover, unselected tabs, leaf and selected tab occupy distinct layers.
function J.book(p,which,go,opened)
    local path=require(script.Parent.PilotCard).path
    local function art(key) return if type(path)=="table" then path[key] else path..key end
    local function paper(id,x,y,w,h,tint,layer)
        local piece=UI.image(p,id,art("binder-right.png"),x,y,w,h)
        piece.ScaleType=Enum.ScaleType.Stretch
        piece.ImageRectOffset=Vector2.new(124,235)
        piece.ImageRectSize=Vector2.new(475,265)
        piece.BackgroundColor3=color("FFFBE7")
        piece.BackgroundTransparency=0
        piece.ImageTransparency=.47
        piece.ImageColor3=tint
        Instance.new("UICorner",piece).CornerRadius=UDim.new(0,17)
        piece.ZIndex=layer
        return piece
    end
    local function rounded(name,x,y,w,h,c,layer)
        local r=frame(p,name,x,y,w,h,color(c))
        Instance.new("UICorner",r).CornerRadius=UDim.new(0,22)
        r.ZIndex=layer
        return r
    end
    rounded("Spine",101,65,1718,968,"0E457E",-4)
    rounded("Book cover",100,56,1718,967,"2487D5",-3)
    for i=3,1,-1 do
        rounded("Page edge",120-i*2,72+i*6,1680+i*4,925,i==2 and "FBEDD3" or "CFB88D",-2)
    end
    local leaf=paper("Journal leaf",120,69,1680,926,Color3.new(1,1,1),0)
    for i=1,19 do
        frame(leaf,"Rule",0,i*46,1680,2,blue).BackgroundTransparency=.79
    end
    for _,x in {55,62} do frame(leaf,"Margin",x,0,2,926,color("D24F4E")).BackgroundTransparency=.68 end
    for i,name in {"Titles","Album goals","Prestige"} do
        local active=i==which
        local b=click(p,name,517+(i-1)*298,active and 2 or 10,288,97,function()
            if opened then opened(name) end
            if i==3 then go(3) else go(9,i==2 and "album" or 1) end
        end)
        b.Image=if active then art("tab-selected.png") else art("tab.png")
        b.ZIndex=active and 1 or -1
        local l=ink(b,name,19,active and 15 or 4,250,54,39,active and navy or UI.INK)
        l.UIStroke.Thickness=1.3
    end
end
function J.top(p,go,text)
    J.button(p,"My profile",197,85,286,94,"red",function() go(1) end)
    fit(p,"Foil count",A.results.goldStar,1354,99,60,58,-10)
    ink(p,text,1419,95,313,70,38,navy)
end
function B.draw(parent,state,selected,go,word,strip,note,exampleRank)
    word,strip,note=J.word,J.button,J.note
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
        loud(parent,exampleRank and "Prestige "..rank or "My perks",697,115,523,114,68,navy)
        strip(parent,"My profile",1393,124,350,92,"blue",function() go(1) end)
        local function list(x,title,entries)
            local host=J.panel(parent,"Totals",x,276,750,498,1)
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
        loud(parent,"Prestige "..n,697,116,523,114,72,navy)
        strip(parent,"My profile",1393,124,350,92,"blue",function() go(1) end)
        local left=J.panel(parent,"Prize",184,264,696,536,2)
        label(left,r.name,45,37,622,75,63)
        local medal=frame(left,"Frame sample",246,113,220,220)
        Medal.draw(medal,state.level,n,1)
        label(left,Medal.label(n),39,375,634,53,44)
        label(left,r.detail,39,433,634,61,42,blue)
        local right=J.panel(parent,"Benefits",914,264,814,536,1)
        label(right,"New at Prestige "..n,62,44,707,60,54,green)
        local gains=Ladder.changes(n)
        label(right,"+1.5% match Paper    /    +2% match XP",42,107,747,47,41,green)
        for i,text in gains do
            label(right,text,42,154+(i-1)*46,747,46,42)
        end
        frame(right,"Rule",63,297,703,3,color("C19268"))
        label(right,"Total match bonuses",47,309,737,58,48,blue)
        note(right,"+"..t.paper.."% Paper",71,383,329,79,color("FFDC69"),49)
        note(right,"+"..t.xp.."% XP",426,383,329,79,color("A4DFEF"),49)
        label(right,t.refund.."% refunds   /   "..t.slots.." slots   /   +"..t.playtime.."% map speed",39,464,753,52,36)
        if n>1 then strip(parent,"Previous",186,842,348,92,"blue",function() go(3,n-1) end) end
        if n==nextRank and ready then
            strip(parent,"Review Prestige",724,833,480,107,"green",action)
        else
            strip(parent,"Preview ceremony",676,836,570,104,"green",function() go(7,n) end)
        end
        if n<P.max then strip(parent,"Next reward",1386,842,348,92,"blue",function() go(3,n+1) end) end
        return
    end

    J.top(parent,go,"Level "..state.level.."   ·   Prestige "..rank)
    J.header(frame(parent,"Heading",167,134,1586,126),"Pilot milestones","Prestige rewards",0)
    J.sketch(parent,1580,195,88,2)
    local mid=532
    local function center(n) return 313+(n-1)*145 end
    local path=frame(parent,"Progression",center(1),mid-11,9*145,22,navy)
    frame(path,"Rail",0,4,9*145,14,color("B3DCF3"))
    if rank>0 and rank<10 then frame(path,"Next",(rank-1)*145,4,145,14,gold) end
    if rank>1 then frame(path,"Earned",0,4,(rank-1)*145,14,color("48B58C")) end
    for n,r in Ladder.rows do
        local x=center(n)
        local above=n%2==1
        local current,earned=n==rank+1,n<=rank
        local accent=if earned then 3 elseif current then 2 elseif n==10 then 4 elseif n==5 then 5 else 1
        local face=if earned then color("DEFDE8") elseif current then color("FFE998") elseif n==10 then color("F7E3FF") else nil
        local y=if above then 287 else 624
        local w,h=238,160
        frame(parent,"Stem",x-9,above and y+h-8 or mid,18,above and mid-y-h+8 or y-mid+6,color(colors[accent]))
        local card=J.panel(parent,"Prize"..n,x-w/2,y,w,h,accent,face,above and -1 or 1)
        fit(card,"Ribbon",A.shop.circlePale,18,14,46,46).ImageColor3=color(colors[accent]):Lerp(cream,.4)
        ink(card,tostring(n),17,14,47,46,34)
        J.disk(card,ids[r.art],w/2,59,91)
        if earned then J.check(card,w-51,22,33)
        elseif current then ink(card,"Next",w-77,19,64,38,29,color("774212")) end
        local labelText=({[5]="Matching trail",[7]="Mystery prize",[9]="Mystery prize",[10]="Secret set"})[n] or r.label
        ink(card,labelText,16,103,w-32,46,32)
        click(parent,"Reward "..n,x-w/2,y,w,h,function() go(3,n) end).ZIndex=4
        local d=if n>=7 then (n==10 and 122 or 109) else 125
        Medal.draw(frame(parent,"Rank "..n,x-d/2,mid-d/2,d,d),state.level,n,1)
        click(parent,"Inspect "..n,x-70,mid-68,140,135,function() go(3,n) end).ZIndex=5
    end
    local t=Ladder.totals(rank)
    strip(parent,"My perks",202,799,227,92,"yellow",function() go(3,0) end)
    fit(parent,"Paper",A.shop.iconPassPaper,449,815,60,60)
    ink(parent,"+"..t.paper.."% Paper",516,812,212,66,41,navy)
    fit(parent,"XP",A.results.goldStar,756,815,58,58,-9)
    ink(parent,"+"..t.xp.."% XP",815,812,151,66,41,navy)
    ink(parent,t.refund.."% duplicate refund",987,812,328,66,37,navy)
    ink(parent,rank==P.max and "All ten Prestiges earned!" or "Choose a prize to see the perks for that rank.",211,886,1080,58,38,blue)
    strip(parent,rank==P.max and "My profile" or ready and "Review Prestige" or "How to Prestige",
        1336,801,397,140,"green",action)
end
return B
