-- A four-second classroom notice. No local timers survive a round or a respawn.
local GuiService=game:GetService("GuiService")
local Run=game:GetService("RunService")
local Warning={}

function Warning.remaining(now,start,duration)
    if not start or now<start or now>=start+duration then return nil end
    return start+duration-now
end

function Warning.start(arena,stormAt,duration)
    local gui=Instance.new("ScreenGui")
    gui.Name="Eruption notice"
    gui.DisplayOrder=24
    gui.ResetOnSpawn=false
    gui.ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets
    gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    local clip=Instance.new("Frame")
    clip.Name="Unfold"
    clip.AnchorPoint=Vector2.new(.5,0)
    clip.BackgroundTransparency=1
    clip.ClipsDescendants=true
    clip.Visible=false
    clip.Parent=gui
    local paper=Instance.new("Frame")
    paper.Name="Notice"
    paper.Size=UDim2.fromOffset(612,204)
    paper.Position=UDim2.fromScale(.5,.5)
    paper.AnchorPoint=Vector2.new(.5,.5)
    paper.BackgroundTransparency=1
    paper.Parent=clip
    local scale=Instance.new("UIScale")
    scale.Parent=paper
    local art={}
    local function draw(name,index,x,y,size,w)
        local p=Instance.new("ImageLabel")
        p.Name=name
        p.ImageRectOffset=Vector2.new(index%5*204+1,math.floor(index/5)*204+1)
        p.ImageRectSize=Vector2.new(204*(w or 1)-2,202)
        p.Position=UDim2.fromOffset(x,y)
        p.Size=UDim2.fromOffset(size*(w or 1),size)
        p.BackgroundTransparency=1
        p.Parent=paper
        table.insert(art,p)
        return p
    end
    draw("Paper",20,0,0,204,3)
    local plume=draw("Spark",19,26,23,136)
    draw("Crater",18,26,23,136)
    local function words(name,x,y,w,h,caption,color)
        local l=Instance.new("TextLabel")
        l.Name=name
        l.Position=UDim2.fromOffset(x,y)
        l.Size=UDim2.fromOffset(w,h)
        l.BackgroundTransparency=1
        l.Font=Enum.Font.PermanentMarker
        l.TextScaled=true
        l.TextColor3=color
        l.Text=caption
        l.ZIndex=2
        l.Parent=paper
        return l
    end
    -- Keep a readable notice if the device cannot allocate the local art sheet.
    local ink=Color3.fromRGB(65,29,22)
    words("Volcano",162,44,278,46,"VOLCANO",ink)
    words("Message",156,84,290,48,"ERUPTING!",ink)
    local number=words("Seconds",474,42,74,100,"4",Color3.fromRGB(255,249,219))
    local fallback=Instance.new("Frame")
    fallback.Size=UDim2.fromOffset(470,117)
    fallback.Position=UDim2.fromOffset(117,34)
    fallback.BackgroundColor3=Color3.fromRGB(255,228,140)
    fallback.BorderSizePixel=0
    fallback.Parent=paper
    number.TextColor3=Color3.fromRGB(186,42,22)
    local player=game.Players.LocalPlayer
    gui.Parent=player:WaitForChild("PlayerGui")
    local screens=require(player:WaitForChild("PlayerScripts"):WaitForChild("FlyFightPaper"):WaitForChild("ScreenFit"))
    screens.inColumn(clip,.75)

    local function update(now)
        local start=stormAt(now,arena:GetAttribute("LabStart"))
        local left=Warning.remaining(now,start,duration)
        clip.Visible=left~=nil
        if not left then return end
        local elapsed=duration-left
        local still=GuiService.ReducedMotionEnabled
        local size=gui.AbsoluteSize
        local factor=math.min(.86,size.X/1350,size.Y/1100)
        factor=math.min(size.X/660,math.max(.38,factor))
        local visible=still and 1 or math.clamp(math.min(elapsed/.2,left/.17),0,1)
        visible=visible*visible*(3-2*visible)
        local x,y,fit=screens.place(clip,factor,612)
        factor*=math.clamp(fit,.2,1)
        scale.Scale=factor
        clip.Size=UDim2.fromOffset(612*factor,204*factor*visible)
        clip.Position=UDim2.new(.5,x,0,y+102*factor*(1-visible))
        number.Text=tostring(math.ceil(left))
        local beat=still and 0 or math.sin(math.pi*(elapsed%1))
        plume.Size=UDim2.fromOffset(136,122+beat*24)
        plume.Position=UDim2.fromOffset(26,30-beat*12)
        plume.Rotation=still and 0 or 5*math.sin(elapsed*9)
        number.Rotation=still and 0 or 4*math.sin(elapsed*math.pi*2)
    end
    Run.Heartbeat:Connect(function() update(workspace:GetServerTimeNow()) end)
    return function(content)
        for _,piece in art do piece.ImageContent=content end
        fallback.Visible=false
        number.TextColor3=Color3.fromRGB(255,249,219)
    end
end

return Warning
