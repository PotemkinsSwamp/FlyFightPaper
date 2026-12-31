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
local run=game:GetService("RunService")
local palette={"FF365C","FFB928","2464F5","1AC986","9447E8","FFEB57","19C3FC","FF60B7","FFFBE3"}
-- An initial radial blast, then two high arcing sprays. Parent all scraps to
-- one short-lived layer so leaving the screen always cancels the whole effect.
local function shower(parent,n)
    local random=Random.new()
    local function range(a,b) return random:NextNumber(a,b) end
    local view=workspace.CurrentCamera.ViewportSize
    local half=math.max(960,540*view.X/view.Y)
    local impact=n==10 and 1.48 or n==5 and 1.24 or 1
    local layer=Instance.new("Frame")
    layer.Name="Confetti"
    layer.Size=UDim2.fromScale(1,1)
    layer.BackgroundTransparency=1
    layer.ZIndex=8
    layer.Parent=parent
    local bits={}
    local function spray(count,wave,start)
        for i=1,math.floor(count*impact) do
            local side=if i%2==0 then -1 else 1
            local x,y,vx,vy,drag,gravity
            if wave==1 then
                local a=range(0,math.pi*2)
                local radius=range(.52,1.28)
                x,y=960+math.cos(a)*122,457+math.sin(a)*126
                vx,vy=math.cos(a)*half*3*radius,(math.sin(a)*1930-1060)*radius
                drag,gravity=range(2.1,3.15),range(265,550)
            else
                x,y=960+side*half*range(.72,.98),1110
                vx,vy=-side*range(.2,1.48)*half,-range(2100,3260)
                drag,gravity=range(1.0,1.65),range(480,780)
            end
            local ribbon=i%5==0
            local star=i%11==0
            local w=star and range(35,67) or ribbon and range(49,104) or range(19,42)
            local h=star and w or ribbon and range(9,16) or range(13,32)
            local bit=ui.image(layer,star and "Star" or "Scrap",star and art.shop.sparkle or art.shop.itemSquare,0,0,w,h)
            bit.ScaleType=Enum.ScaleType.Stretch
            bit.Visible=false
            if not star then bit.ImageColor3=Color3.fromHex(palette[random:NextInteger(1,#palette)]) end
            table.insert(bits,{obj=bit,x=x,y=y,dx=vx/drag,dy=vy/drag,drag=drag,g=gravity,
                start=start+range(0,wave==1 and .09 or .23),phase=range(0,6.28),spin=side*range(170,630),
                w=w,h=h,flutter=range(7,15),life=range(2.1,3.25),star=star})
        end
    end
    spray(126,1,.51)
    spray(110,2,.65)
    spray(60,2,n==10 and 1.28 or 1.07)
    local clock=0
    local connection
    connection=run.PreRender:Connect(function(dt)
        clock+=dt
        if not layer.Parent or not parent.Parent or not parent.Parent.Parent.Visible or clock>4.9 then
            connection:Disconnect()
            layer:Destroy()
            return
        end
        for _,p in bits do
            local t=clock-p.start
            if t<0 or not p.obj then continue end
            local bit=p.obj
            local flight=1-math.exp(-p.drag*t)
            local x=p.x+p.dx*flight+math.sin(p.phase+5*t)*30*t
            local y=p.y+p.dy*flight+.5*p.g*t*t
            if t>=p.life or (y>1160 and t>.4) then
                bit:Destroy()
                p.obj=nil
                continue
            end
            local visible=y>-90 and y<1150 and math.abs(x-960)<half+100
            bit.Visible=visible
            if not visible then continue end
            local turn=math.sin(p.phase+p.flutter*t)
            local flip=if p.star then .82+.18*turn else .15+.85*math.abs(turn)
            local fade=math.clamp((t-p.life+.74)/.74,0,1)
            -- As the initial blast passes, let the award show through the falling paper.
            local inCard=math.clamp((635-math.abs(x-960))/125,0,1)
            fade=math.max(fade,inCard*.91*math.clamp((clock-.98)/.53,0,1))
            bit.ImageTransparency=fade
            bit.Position=UDim2.fromOffset(x,y)
            bit.Size=UDim2.fromOffset(p.w,p.h*flip)
            bit.Rotation=p.phase*57+p.spin*(flight*.35+t*.46)
        end
    end)
end
return function(parent,state,go,word,strip,note,preview)
    local n=state.prestige
    local totals=ladder.totals(n)
    local audioModule=script.Parent:FindFirstChild("Audio")
    local audio=if audioModule and not workspace:GetAttribute("DevMute") then require(audioModule) else nil
    local function sound(key,gain,pitch)
        if not audio then return end
        local instance=audio.play(key,nil,nil,parent,pitch)
        if instance then instance.Volume*=gain end
    end
    if audio then parent.Destroying:Once(function() audio.hush(parent) end) end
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
    local title=strip(parent,headline,508,94,904,155,"yellow")
    title.AnchorPoint=Vector2.new(.5,.5)
    title.Position=UDim2.fromOffset(960,171)
    title.ZIndex=3
    local rays=ui.image(sheet,"Rays",art.shop.rays,356,35,458,458)
    rays.ImageTransparency=.55
    local earned=ui.image(sheet,"New frame","",377,67,416,416)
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
        elseif ladder.tokens[n]=="part" then "Part token earned! Keep a fully upgraded part at Mint."
        elseif ladder.tokens[n]=="gear" then "Gear token earned! Your one permanent gear choice."
        elseif n==10 then "One last climb to level 50. Your rainbow frame is permanent."
        else "Back at level 1   /   Your Paper and looks are safe"
    caption(info,64,536,1042,58,42)
    if state.flight and not preview and ladder.tokens[n] then
        require(script.Parent.PrestigeBoard).tokenArt(sheet,ladder.tokens[n],209,412,102)
        strip(parent,"View tokens",1044,852,540,106,"green",function() go(11,{kind=ladder.tokens[n]}) end)
    else
        strip(parent,"View rewards",1044,852,540,106,"green",function() go(3,n) end)
    end
    strip(parent,"My profile",346,852,510,106,"blue",function() go(1) end)
    if reduced then sound("purchase",1.35,1) return end
    local function later(dt,fn)
        task.delay(dt,function() if parent.Parent and parent.Parent.Parent.Visible then fn() end end)
    end
    local cover=parent.Parent.Parent
    local exit=cover:GetPropertyChangedSignal("Visible"):Connect(function()
        if not cover.Visible then
            if audio then audio.hush(parent) end
        end
    end)
    parent.Destroying:Once(function() exit:Disconnect() end)
    local old=ui.image(sheet,"Old rank","",440,112,290,290)
    medal.paint(old,state.previousLevel,n-1)
    earned.ImageTransparency=1
    rays.Visible=false
    old.Rotation=-10
    local text={}
    for _,child in sheet:GetChildren() do
        if child:IsA("TextLabel") then
            child.Visible=false
            table.insert(text,child)
        end
    end
    title.Visible=false
    local gleam=ui.image(parent,"Burst rays",art.shop.rays,0,0,90,90)
    gleam.Position=UDim2.fromOffset(960,456)
    gleam.ImageTransparency=1
    gleam.ZIndex=5
    earned.ZIndex=6
    sound("rustle",1.3,1.14)
    move(old,.29,{Rotation=6,Size=UDim2.fromOffset(345,345)},Enum.EasingStyle.Back)
    later(.14,function() sound("speedUp",1.2,1.2) end)
    later(.27,function()
        move(old,.16,{Size=UDim2.fromOffset(20,210),Rotation=-5})
    end)
    later(.43,function()
        old:Destroy()
        sound("chestPaper",1.1,1.05)
        earned.ImageTransparency=0
        earned.Size=UDim2.fromOffset(20,280)
        earned.Rotation=-15
        move(earned,.17,{Size=UDim2.fromOffset(685,685),Rotation=5})
    end)
    later(.57,function()
        sound("comboSlam",1.05,.9)
        sound("pop",1.45,.9)
        gleam.ImageTransparency=.13
        move(gleam,.68,{Size=UDim2.fromOffset(2400,2400),ImageTransparency=1,Rotation=38})
        rays.Visible=true
        rays.ImageTransparency=.19
        move(rays,2.4,{Rotation=112,ImageTransparency=.71})
        move(earned,.48,{Size=UDim2.fromOffset(416,416),Rotation=0},Enum.EasingStyle.Back)
        sheet.Rotation=-2
        move(sheet,.36,{Rotation=0},Enum.EasingStyle.Back)
    end)
    later(.71,function()
        sound("purchase",1.35,1.1)
        title.Visible=true
        title.Position=UDim2.fromOffset(960,-110)
        title.Rotation=-7
        move(title,.36,{Position=UDim2.fromOffset(960,171),Rotation=0},Enum.EasingStyle.Back)
    end)
    later(1.02,function()
        sound("ding",1.35,1.42)
        if milestone then sound("shine",1.12,1.12) end
        for _,label in text do
            local rest=label.Position
            label.Position=rest+UDim2.fromOffset(0,28)
            label.Visible=true
            move(label,.38,{Position=rest},Enum.EasingStyle.Back)
        end
    end)
    if milestone then
        for _,side in {-1,1} do
            local plane=ui.image(parent,"Parade",art.mainmenu.plane,0,0,165,165,side*22)
            plane.Position=UDim2.fromOffset(960+side*1580,872)
            later(1.17,function()
                move(plane,1.08,{Rotation=side<0 and 12 or -102,Position=UDim2.fromOffset(960+side*764,380)},Enum.EasingStyle.Sine)
            end)
        end
    end
    shower(parent,n)
end
