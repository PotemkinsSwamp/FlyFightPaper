-- A single two-row canvas keeps Premium, Free and the stage markers aligned.
local UIS=game:GetService("UserInputService")
local Tween=game:GetService("TweenService")
local Pass=require(game.ReplicatedStorage.FlyFightPaper.Trial.FlightPass)
local UI=require(script.Parent.PaperUI)
local A=require(game.ReplicatedStorage.FlyFightPaper.Shared.UIAssets)
local width,step,span=1512,237,50*237+10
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
end
return function(body,s,offset,write,image,illustrate,choose,remember)
    local view=Instance.new("ScrollingFrame")
    view.Name="Rewards"
    view.Size=UDim2.fromOffset(width,530)
    view.Position=UDim2.fromOffset(309,298)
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
    local cells={}
    local drag,blockedUntil=nil,0
    local current=math.clamp(offset,0,span-width)
    local tween
    local function scale()
        return math.max(0,view.AbsoluteCanvasSize.X-view.AbsoluteWindowSize.X)/(span-width)
    end
    local function gotoPosition(x,instant)
        if tween then tween:Cancel() end
        local target=Vector2.new(math.clamp(x,0,span-width)*scale(),0)
        if instant then view.CanvasPosition=target
        else
            tween=Tween:Create(view,TweenInfo.new(.26,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{CanvasPosition=target})
            tween:Play()
        end
    end
    local function build(n)
        local col=panel(view,"Stage"..n,5+(n-1)*step,0,step,514)
        local done=n<=s.stage
        local marker=image(col,"Tab",A.mainmenu.cardWhite,0,231,step+1,59)
        marker.ScaleType=Enum.ScaleType.Stretch
        marker.ImageColor3=done and Color3.fromHex("94E4CB") or (n==s.stage+1 and Color3.fromHex("FFD05E") or Color3.fromHex("B6D3EB"))
        write(col,"Stage "..n,8,231,step-16,57,43,true)
        if n==s.stage+1 then image(col,"Pin",A.hud.pinRed,6,242,31,31) end
        for t=1,2 do
            local row=Pass.rows[n][t]
            local owned=n<=(t==1 and s.free or s.paid)
            local tile=panel(col,"Prize"..t,1,t==1 and 3 or 293,235,220)
            image(tile,"Paper",t==1 and "Free" or "Plus",0,0,235,220)
            illustrate(tile,row,63,20,109,88)
            if owned then image(tile,"Earned",A.settings.check,171,28,43,43) end
            write(tile,row.name,20,108,195,48,39,true)
            write(tile,row.label,20,153,195,38,30)
            hit(tile,(t==1 and "Free" or "Premium")..n,function()
                if os.clock()>blockedUntil and not (drag and drag.moved) then choose(n,t) end
            end)
        end
        return col
    end
    local function update()
        if not view.Parent or scale()<=0 then return end
        current=math.clamp(view.CanvasPosition.X/scale(),0,span-width)
        remember(current)
        local a=math.max(1,math.floor(current/step))
        local b=math.min(50,math.ceil((current+width)/step)+1)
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
    listen(view:GetPropertyChangedSignal("CanvasPosition"),update)
    listen(view:GetPropertyChangedSignal("AbsoluteWindowSize"),function()
        task.defer(function() if view.Parent then gotoPosition(current,true) update() end end)
    end)
    -- Native scrolling handles touch, the thumb and trackpads. Add a mouse grab
    -- on the cards themselves and map a vertical wheel to the horizontal path.
    listen(UIS.InputBegan,function(input,processed)
        if not view.Parent or not body.Parent or not body.Parent.Parent.Visible then return end
        if input.UserInputType==Enum.UserInputType.MouseButton1 and inside(input.Position)
            and input.Position.Y<view.AbsolutePosition.Y+view.AbsoluteSize.Y-14 then
            if tween then tween:Cancel() end
            drag={x=input.Position.X,at=current}
        elseif not processed and input.KeyCode==Enum.KeyCode.Right then gotoPosition(current+step)
        elseif not processed and input.KeyCode==Enum.KeyCode.Left then gotoPosition(current-step) end
    end)
    listen(UIS.InputChanged,function(input,processed)
        if not view.Parent or not body.Parent or not body.Parent.Parent.Visible then return end
        if not processed and input.UserInputType==Enum.UserInputType.MouseWheel and inside(input.Position) then
            gotoPosition(current-input.Position.Z*step,true)
        elseif drag and input.UserInputType==Enum.UserInputType.MouseMovement then
            local dx=drag.x-input.Position.X
            if math.abs(dx)>6 then drag.moved=true end
            if drag.moved then gotoPosition(drag.at+dx/math.max(scale(),.01),true) end
        end
    end)
    listen(UIS.InputEnded,function(input)
        if drag and input.UserInputType==Enum.UserInputType.MouseButton1 then
            if drag.moved then blockedUntil=os.clock()+.15 end
            drag=nil
        end
    end)
    view.Destroying:Connect(function()
        for _,link in links do link:Disconnect() end
        if tween then tween:Cancel() end
    end)
    task.defer(function() if view.Parent then gotoPosition(offset,true) update() end end)
    return function(n)
        gotoPosition(n==0 and (math.max(1,s.stage)-1)*step-2*step or current+n*step)
    end
end
