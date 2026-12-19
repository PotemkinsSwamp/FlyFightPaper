-- A single two-row canvas keeps Premium, Free and the stage markers aligned.
local UIS=game:GetService("UserInputService")
local Tween=game:GetService("TweenService")
local Titles=require(game.ReplicatedStorage.FlyFightPaper.Trial.PassTitles)
local Pass=require(game.ReplicatedStorage.FlyFightPaper.Trial.FlightPass)
local A=require(game.ReplicatedStorage.FlyFightPaper.Shared.UIAssets)
local GuiService=game:GetService("GuiService")
-- Design pixels. Six columns end with the same paper inset on both sides.
local left,top,step,shown=401,298,237,6
local width,span=shown*step,#Pass.rows*step
local last=#Pass.rows-shown
local function panel(parent,name,x,y,w,h)
    local f=Instance.new("Frame")
    f.Name=name
    f.BackgroundTransparency=1
    f.Size=UDim2.fromOffset(w,h)
    f.Position=UDim2.fromOffset(x,y)
    f.Parent=parent
    return f
end
local function hit(parent,id,fn)
    local b=Instance.new("TextButton")
    b.Name=id
    b.BackgroundTransparency=1
    b.Text=""
    b.Size=UDim2.fromScale(1,1)
    b.ZIndex=10
    b.Parent=parent
    b.Activated:Connect(fn)
    return b
end
return function(body,s,offset,write,image,illustrate,choose,remember,preview)
    local view=Instance.new("ScrollingFrame")
    view.Name="Rewards"
    view.Size=UDim2.fromOffset(width,530)
    view.Position=UDim2.fromOffset(left,top)
    view.CanvasSize=UDim2.fromOffset(span,0)
    view.BackgroundTransparency=1
    view.BorderSizePixel=0
    view.ClipsDescendants=true
    view.ScrollingDirection=Enum.ScrollingDirection.X
    view.ElasticBehavior=Enum.ElasticBehavior.Never
    view.ScrollBarThickness=10
    view.ScrollBarImageColor3=Color3.fromRGB(68,69,116)
    view.ScrollBarImageTransparency=.1
    view.Active=true
    view.Parent=body
    -- Reveal the same ruled paper at both edges only while moving between columns.
    -- The matching texture keeps the notebook lines continuous and leaves the thumb free.
    local edge=panel(body,"PageEdges",left,top,width,515)
    edge.ClipsDescendants=true
    edge.ZIndex=view.ZIndex+1
    edge.Visible=false
    local paper=body.Parent.Book:Clone()
    paper.AnchorPoint=Vector2.zero
    paper.Position=UDim2.fromOffset(-left,-top)
    paper.Parent=edge
    local gradient=Instance.new("UIGradient")
    local key=NumberSequenceKeypoint.new
    local pageWidth=paper.Size.X.Offset
    gradient.Transparency=NumberSequence.new({
        key(0,0),key((left+7)/pageWidth,0),key((left+109)/pageWidth,1),
        key((left+width-109)/pageWidth,1),key((left+width-7)/pageWidth,0),key(1,0),
    })
    gradient.Parent=paper

    local cells={}
    local drag,blockedUntil=nil,0
    local held,settle,tween,goal,origin,wheelTarget
    local current=math.clamp(offset,0,last)
    local function pitch()
        return (view.AbsoluteCanvasSize.X-view.AbsoluteWindowSize.X)/last
    end
    local function stop()
        wheelTarget=nil
        if settle then task.cancel(settle) settle=nil end
        if tween then
            local old=tween
            tween,goal=nil,nil
            old:Cancel()
        end
    end
    local function gotoColumn(index,instant)
        preview.close()
        stop()
        index=math.clamp(math.round(index),0,last)
        local target=Vector2.new(index*pitch(),0)
        if instant or GuiService.ReducedMotionEnabled or math.abs(target.X-view.CanvasPosition.X)<1 then
            view.CanvasPosition=target
            return
        end
        goal,origin=index,math.round(current)
        local slide=Tween:Create(view,TweenInfo.new(.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{CanvasPosition=target})
        tween=slide
        slide.Completed:Once(function()
            if tween==slide then tween,goal=nil,nil end
        end)
        slide:Play()
    end
    local function snapLater()
        if held or tween then return end
        if settle then task.cancel(settle) settle=nil end
        if not wheelTarget and math.abs(current-math.round(current))*pitch()<1 then return end
        -- Native touch momentum continues after release. Wait for the last movement.
        settle=task.delay(.08,function()
            settle=nil
            if view.Parent then gotoColumn(wheelTarget or current) end
        end)
    end
    local cover=body:FindFirstAncestor("Cover")
    local function build(n)
        local col=panel(view,"Stage"..n,(n-1)*step,0,step,514)
        local done=n<=s.stage
        local marker=image(col,"Tab",A.mainmenu.cardWhite,2,231,step-4,59)
        marker.ScaleType=Enum.ScaleType.Stretch
        marker.ImageColor3=done and Color3.fromHex("94E4CB") or (n==s.stage+1 and Color3.fromHex("FFD05E") or Color3.fromHex("B6D3EB"))
        write(col,"Stage "..n,8,231,step-16,57,43,true)
        if n==s.stage+1 then image(col,"Pin",A.hud.pinRed,6,242,31,31) end
        for t=1,2 do
            local row=Pass.display(s,n,t)
            local owned=n<=(t==1 and s.free or s.paid)
            local tile=panel(col,"Prize"..t,1,t==1 and 3 or 293,235,220)
            image(tile,"Paper",t==1 and "Free" or "Plus",0,0,235,220)
            illustrate(tile,row,63,row.emote and 27 or 20,109,88)
            if owned then image(tile,"Earned",A.settings.check,171,28,43,43) end
            write(tile,row.name,20,108,195,48,39,true)
            local bonus=t==1 and Titles.at(n)
            if bonus then
                Titles.picture(tile,bonus.name,18,155,199,34)
                image(col,"BonusTitle",A.results.goldStar,192,243,31,31,7)
            else
                write(tile,row.label,20,153,195,38,30)
            end
            local button=hit(tile,(t==1 and "Free" or "Premium")..n,function()
                if os.clock()>blockedUntil and not (drag and drag.moved) then choose(n,t) end
            end)
            preview.bind(body,button,row,n,t,function()
                return view.Parent and cover.Visible and cover.Parent and cover.Parent.Enabled
                    and not held and not tween and not edge.Visible and os.clock()>blockedUntil
                    and n>math.round(current) and n<=math.round(current)+shown
            end)
        end
        return col
    end
    local function update()
        if not view.Parent or pitch()<=0 then return end
        current=math.clamp(view.CanvasPosition.X/pitch(),0,last)
        local nearest=math.round(current)
        remember(nearest)
        local columns=if goal then math.min(math.abs(current-goal),math.abs(current-origin)) else math.abs(current-nearest)
        local distance=columns*pitch()
        edge.Visible=distance>1
        if edge.Visible then
            paper.ImageTransparency=1-math.min(1,(distance-1)/(.13*pitch()))
        end
        local a=math.max(1,math.floor(current))
        local b=math.min(#Pass.rows,math.ceil(current+shown)+1)
        for n,cell in cells do
            if n<a or n>b then cell:Destroy() cells[n]=nil end
        end
        for n=a,b do if not cells[n] then cells[n]=build(n) end end
    end
    local function inside(p)
        local delta=Vector2.new(p.X,p.Y)-view.AbsolutePosition
        return delta.X>=0 and delta.X<view.AbsoluteSize.X and delta.Y>=0 and delta.Y<view.AbsoluteSize.Y
    end
    local links={}
    local function listen(signal,fn) table.insert(links,signal:Connect(fn)) end
    local function active()
        return view.Parent and cover.Visible and cover.Parent and cover.Parent.Enabled
    end
    local function move(n)
        gotoColumn((goal or math.round(current))+n)
    end
    -- Preserve the logical column on a resize even if the canvas clamps before the next frame.
    local previousPitch=pitch()
    listen(view:GetPropertyChangedSignal("CanvasPosition"),function()
        if not view.Parent or math.abs(pitch()-previousPitch)>.001 then return end
        preview.close()
        update()
        snapLater()
    end)
    local function fit()
        if not view.Parent or pitch()<=0 then return end
        preview.close()
        previousPitch=pitch()
        gotoColumn(goal or current,true)
        update()
    end
    listen(view:GetPropertyChangedSignal("AbsoluteWindowSize"),function() task.defer(fit) end)
    -- Touch and the scrollbar use native scrolling. A mouse can also grab a card.
    listen(UIS.InputBegan,function(input,processed)
        if not active() then return end
        local kind=input.UserInputType
        if (kind==Enum.UserInputType.MouseButton1 or kind==Enum.UserInputType.Touch) and inside(input.Position) then
            stop()
            preview.close()
            held=input
            if kind==Enum.UserInputType.MouseButton1 and input.Position.Y<view.AbsolutePosition.Y+view.AbsoluteWindowSize.Y then
                drag={x=input.Position.X,at=current}
            end
        elseif not processed and input.KeyCode==Enum.KeyCode.Right then move(1)
        elseif not processed and input.KeyCode==Enum.KeyCode.Left then move(-1) end
    end)
    listen(UIS.InputChanged,function(input,processed)
        if not active() then return end
        if input.UserInputType==Enum.UserInputType.MouseWheel and inside(input.Position) then
            -- Roblox scrolls a fixed number of pixels per wheel tick. Preserve the intended
            -- column even on a large display where that is less than half a card.
            local start=wheelTarget or goal or math.round(current)
            local nextIndex=math.clamp(start-math.sign(input.Position.Z),0,last)
            if processed then
                stop()
                wheelTarget=nextIndex
                snapLater()
            else
                gotoColumn(nextIndex)
            end
        elseif drag and input.UserInputType==Enum.UserInputType.MouseMovement then
            local dx=drag.x-input.Position.X
            if math.abs(dx)>6 then drag.moved=true end
            if drag.moved then view.CanvasPosition=Vector2.new(math.clamp(drag.at*pitch()+dx,0,last*pitch()),0) end
        end
    end)
    listen(UIS.InputEnded,function(input)
        if held~=input then return end
        local grabbed=drag and drag.moved
        if grabbed then blockedUntil=os.clock()+.15 end
        drag,held=nil,nil
        if grabbed then gotoColumn(current) else snapLater() end
    end)
    view.Destroying:Connect(function()
        for _,link in links do link:Disconnect() end
        stop()
    end)
    task.defer(fit)
    return move
end
