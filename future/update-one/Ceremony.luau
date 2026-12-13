-- A presentation of a completed server reset. The animation grants nothing.
local root=game.ReplicatedStorage.FlyFightPaper
local art=require(root.Shared.UIAssets)
local ladder=require(root.Trial.Ladder)
local medal=require(script.Parent.PrestigeFrame)
local ui=require(script.Parent.PaperUI)
local tween=game:GetService("TweenService")
local function move(obj,seconds,props,style)
    tween:Create(obj,TweenInfo.new(seconds,style or Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props):Play()
end
local function sound(key)
    if workspace:GetAttribute("DevMute") then return end
    local audio=script.Parent:FindFirstChild("Audio")
    if audio then require(audio).play(key) end
end
local function burst(parent,n)
    local rand=Random.new()
    local colors={"E44055","F7B432","427ADE","25966D","965CCB","FCF1BD"}
    for i=1,(n==10 and 76 or n==5 and 58 or 38) do
        local side=i%2==0 and 1 or -1
        local bit=ui.image(parent,"Paper scrap",art.shop.itemSquare,950+side*548,562,rand:NextInteger(15,30),rand:NextInteger(10,23),rand:NextInteger(-70,70))
        bit.ScaleType=Enum.ScaleType.Stretch
        bit.ImageColor3=Color3.fromHex(colors[1+i%#colors])
        local x=960+side*rand:NextInteger(565,861)
        local y=rand:NextInteger(133,384)
        local t=rand:NextNumber(.38,.68)
        move(bit,t,{Position=UDim2.fromOffset(x,y),Rotation=side*250})
        task.delay(t,function()
            if not bit.Parent then return end
            move(bit,rand:NextNumber(.8,1.55),{Position=UDim2.fromOffset(x+side*60,930),Rotation=side*670,ImageTransparency=1},Enum.EasingStyle.Sine)
        end)
    end
end
return function(parent,state,go,word,strip,note,preview)
    local n=state.prestige
    local totals=ladder.totals(n)
    local reduced=game:GetService("GuiService").ReducedMotionEnabled
    local headline=if n==10 then "Prestige 10!" elseif n==5 then "Halfway there!" else "Prestige "..n.."!"
    local milestone=n==5 or n==10
    if milestone then
        for i,angle in {-4,3} do
            local under=ui.image(parent,"Colored card",art.shop.itemSquare,370,185,1180,639,angle)
            under.ScaleType=Enum.ScaleType.Stretch
            under.ImageColor3=Color3.fromHex(i==1 and "78CFFC" or n==10 and "F59CDE" or "F4BE56")
        end
    end
    local sheet=ui.image(parent,"Award",art.shop.itemSquare,375,189,1170,638)
    sheet.ScaleType=Enum.ScaleType.Stretch
    sheet.ImageColor3=Color3.fromHex(n==10 and "FFF1C5" or "FFF9E5")
    strip(parent,headline,552,103,816,147,"yellow")
    local rays=ui.image(sheet,"Rays",art.shop.rays,356,35,458,458)
    rays.ImageTransparency=.55
    local earned=ui.image(sheet,"New frame","",393,84,384,384)
    medal.paint(earned,1,n)
    ui.image(sheet,"Pin",art.hud.pinBlue,64,25,51,51)
    ui.image(sheet,"Pin",art.hud.pinRed,1055,25,51,51)
    local ink=Color3.fromHex("183D6B")
    local function caption(text,x,y,w,h,size)
        return word(sheet,text,x,y,w,h,size,nil,ink)
    end
    caption("Match Paper",57,190,313,68,49)
    caption("+"..totals.paper.."%",52,261,323,103,87)
    caption("Match XP",806,190,306,68,49)
    caption("+"..totals.xp.."%",805,261,313,103,87)
    caption((n==5 and "Prestige 5   /   " or "")..medal.label(n).."   /   "..ladder.rows[n].label,67,466,1036,62,48)
    local info=if preview then "Ceremony preview   /   No progress changed"
        elseif n==10 then "One last climb to level 50. Your rainbow frame is permanent."
        else "Back at level 1   /   Your Paper and looks are safe"
    caption(info,64,536,1042,58,42)
    strip(parent,"View rewards",1044,852,540,106,"green",function() go(3,n) end)
    strip(parent,"My profile",346,852,510,106,"blue",function() go(1) end)
    if reduced then return end
    local function later(dt,fn)
        task.delay(dt,function() if parent.Parent and parent.Parent.Parent.Visible then fn() end end)
    end
    local old=ui.image(sheet,"Old rank","",440,112,290,290)
    medal.paint(old,state.previousLevel,n-1)
    earned.ImageTransparency=1
    rays.Visible=false
    old.Rotation=-8
    sound("rustle")
    move(old,.51,{Size=UDim2.fromOffset(54,255),Rotation=0},Enum.EasingStyle.Sine)
    later(.45,function()
        old:Destroy()
        earned.ImageTransparency=0
        rays.Visible=true
        earned.Size=UDim2.fromOffset(64,272)
        earned.Rotation=-9
        move(earned,.54,{Size=UDim2.fromOffset(384,384),Rotation=0},Enum.EasingStyle.Back)
        move(rays,2.1,{Rotation=90,ImageTransparency=.76})
        sound(n==10 and "shine" or "ding")
    end)
    later(.74,function() burst(parent,n) end)
    if milestone then
        for i,side in {-1,1} do
            local plane=ui.image(parent,"Parade",art.mainmenu.plane,0,0,142,142,side*25)
            plane.Position=UDim2.fromOffset(960+side*1080,854)
            later(.7+i*.09,function()
                move(plane,1.1,{Rotation=side<0 and 12 or -102,Position=UDim2.fromOffset(960+side*764,380)},Enum.EasingStyle.Sine)
            end)
        end
    end
    later(3,function()
        for _,bit in parent:GetChildren() do
            if bit.Name=="Paper scrap" then bit:Destroy() end
        end
    end)
end
