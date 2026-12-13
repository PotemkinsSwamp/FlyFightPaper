-- Local Flight Pass theatre. All moving pieces are image cutouts behind the notebook.
local RunService=game:GetService("RunService")
local GuiService=game:GetService("GuiService")
local sin,cos,pi=math.sin,math.cos,math.pi
local px=UDim2.fromOffset

return function(cover,page,planeAsset,prefix)
    cover.BackgroundTransparency=0
    cover.BackgroundColor3=Color3.fromRGB(68,184,242)
    local function picture(parent,name,source,width,height,x,y,layer)
        local p=Instance.new("ImageLabel")
        p.Name=name
        p.Image=source
        p.BackgroundTransparency=1
        p.Size=px(width,height)
        p.Position=px(x,y)
        p.ZIndex=layer
        p.Parent=parent
        return p
    end
    local sky=picture(cover,"Toybox",prefix.."Day.png",0,0,0,0,0)
    sky.Size=UDim2.fromScale(1,1)
    local function group(name,width,height,z)
        local g=Instance.new("Frame")
        g.Name=name
        g.BackgroundTransparency=1
        g.Size=px(width,height)
        g.ZIndex=z
        g.Parent=sky
        Instance.new("UIScale",g)
        return g
    end
    -- Source rectangles in the 1254px transparent paper sheet. Keep a gutter on each side.
    local function toy(parent,name,l,t,w,h,width,x,y,z)
        local a=picture(parent,name,prefix.."Toys.png",width,width*h/w,x,y,z)
        local sheet=1024/1254 -- pass_cache exports the artwork at Studio texture size
        a.ImageRectOffset=Vector2.new(l,t)*sheet
        a.ImageRectSize=Vector2.new(w,h)*sheet
        return a
    end
    -- Rotate a sprite around its joint, keeping the pin fixed even as the page resizes.
    local function hinge(sprite,x,y,dx,dy)
        sprite.AnchorPoint=Vector2.new(.5,.5)
        return function(angle)
            local c,s=cos(math.rad(angle)),sin(math.rad(angle))
            sprite.Position=px(x+dx*c-dy*s,y+dx*s+dy*c)
            sprite.Rotation=angle
        end
    end
    local left=group("ToyChest",350,350,3)
    local right=group("BlockTown",400,400,3)
    left.AnchorPoint=Vector2.new(0,1)
    right.AnchorPoint=Vector2.new(1,1)
    local paw=hinge(toy(left,"Paw",884,52,310,341,104,0,0,1),255,191,33,-40)
    picture(left,"Chest",prefix.."Chest.png",350,350,0,0,2)
    local bow=hinge(toy(left,"Balloons",65,30,294,382,144,0,0,3),135,62,0,-66)
    local lamp=toy(left,"RobotLight",913,905,235,225,17,94,104,4)
    lamp.ImageColor3=Color3.fromRGB(255,159,87)
    picture(right,"Castle",prefix.."Castle.png",400,400,0,0,2)
    local flag=toy(right,"Pennant",53,522,355,199,98,200,54,3)
    flag.AnchorPoint=Vector2.new(0,.5)
    local duck=hinge(toy(right,"Duck",866,450,357,349,119,0,0,4),209,391,0,-52)
    local stick=Instance.new("Frame")
    stick.Name="Dowel"
    stick.Size=px(7,115)
    stick.Position=px(325,176)
    stick.BackgroundColor3=Color3.fromRGB(172,101,50)
    stick.BorderSizePixel=0
    stick.Parent=right
    local wheel=toy(right,"Pinwheel",453,458,326,326,111,328,176,5)
    wheel.AnchorPoint=Vector2.new(.5,.5)
    local star=toy(sky,"HangingStar",505,36,240,360,1,0,0,2)
    local plane=picture(sky,"MenuPlane",planeAsset,1,1,0,0,4)
    plane.AnchorPoint=Vector2.new(.5,.5)
    local clouds={}
    for i=1,5 do
        clouds[i]=if i%2==0 then toy(sky,"Cloud"..i,17,904,398,248,1,0,0,1)
            else toy(sky,"Cloud"..i,445,931,341,193,1,0,0,1)
    end
    local train=group("Railway",300,100,6)
    picture(train,"Train",prefix.."Train.png",300,100,0,0,2)
    local steam={}
    for i=1,5 do
        steam[i]=toy(train,"Steam"..i,877,879,304,294,20,0,0,1)
        steam[i].AnchorPoint=Vector2.new(.5,.5)
    end
    local w,h,span,trainWidth,planeWidth,starWidth
    local function travel(seconds)
        -- Two short stops in view, then cross behind the middle of the book.
        local phase=(seconds+12)%18
        local rightStop=w-trainWidth*1.12
        local leftStop=trainWidth*.12
        if phase<3 then return rightStop+(w-rightStop)*(1-phase/3)^2 end
        if phase<5 then return rightStop end
        if phase<12 then return leftStop+(rightStop-leftStop)*(.5+.5*cos(pi*(phase-5)/7)) end
        if phase<14 then return leftStop end
        return leftStop-(leftStop+trainWidth)*((phase-14)/4)^2
    end
    local function fit()
        w,h=sky.AbsoluteSize.X,sky.AbsoluteSize.Y
        if w<2 or h<2 then return end
        -- Give the characters a separate strip on either side. Never stretch the toys.
        local width=page.Parent.AbsoluteSize.X
        local ratio=math.clamp((w/h-1.78)/.45,0,1)
        local zoom=.89+.11*ratio
        page.UIScale.Scale=zoom
        page.Position=UDim2.fromScale(.5,.5-(1-zoom)*.43)
        span=math.clamp((w-width*zoom)*.5+h*.022,h*.12,h*.49)
        left.UIScale.Scale=span/340
        left.Position=UDim2.new(0,-span*.115,.889,0)
        right.UIScale.Scale=span/345
        right.Position=UDim2.new(1,span*.035,.93,0)
        trainWidth=math.clamp(span*.81,h*.25,h*.40)
        train.UIScale.Scale=trainWidth/300
        planeWidth=math.min(h*.238,span*.67)
        starWidth=math.min(h*.124,span*.33)
        plane.Size=px(planeWidth,planeWidth*.866)
        star.Size=px(starWidth,starWidth*1.5)
        for i,c in clouds do
            local size=h*(.14+.044*(i%3))
            c.Size=px(size,size*.59)
        end
    end
    local t=0
    local function pose()
        if not trainWidth or w<2 or h<2 then return end
        local wave=math.max(0,cos(t*1.05))^2
        paw(10+wave*23*sin(t*7.5))
        bow(-4+6*sin(t*1.68))
        lamp.ImageTransparency=.74+.25*cos(t*4)
        flag.Size=px(92+7*sin(t*4),52+3*cos(t*4))
        flag.Rotation=2*sin(t*4.2)
        wheel.Rotation=(t*78+16*sin(t*1.9))%360
        duck(5*sin(t*3)*math.max(0,sin(t*1.33)))
        local swing=math.rad(10*sin(t*1.73))
        star.Rotation=math.deg(swing)
        star.Position=px(span*.23-starWidth*(.5+.75*sin(swing)),-starWidth*.04)
        plane.Position=px(w-span*(.52+.105*sin(t*1.17)),h*(.198+.054*sin(1.64*t)))
        plane.Rotation=8+8*cos(t*1.64)
        for i,c in clouds do
            c.Position=px(((i*.221+t*(.009+.0011*i))%1)*(w+h*.29)-h*.25,h*(.034+.075*(i%5)))
        end
        -- Wheel contact is 92% down the cutout. The rail is 94.7% down the backdrop.
        local x=travel(t)
        train.Position=px(x,h*.947-trainWidth*.307)
        for i,puff in steam do
            local age=(t*.69+i*.2)%1
            local size=10+age*29
            puff.Size=px(size,size)
            puff.Position=px(41+age*91,-age*71+sin(age*pi*3)*3+7)
            puff.ImageTransparency=1-.89*sin(age*pi)
        end
    end
    local clock
    local function refresh()
        if clock then clock:Disconnect() clock=nil end
        if not cover.Visible or not cover.Parent or not cover.Parent.Enabled then return end
        fit()
        pose()
        if GuiService.ReducedMotionEnabled then return end
        clock=RunService.PreRender:Connect(function(dt)
            t+=math.min(dt,.1)
            pose()
        end)
    end
    sky:GetPropertyChangedSignal("AbsoluteSize"):Connect(refresh)
    page.Parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(refresh)
    cover:GetPropertyChangedSignal("Visible"):Connect(refresh)
    cover.Parent:GetPropertyChangedSignal("Enabled"):Connect(refresh)
    local motion=GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(refresh)
    sky.Destroying:Connect(function()
        motion:Disconnect()
        if clock then clock:Disconnect() end
    end)
    refresh()
end
