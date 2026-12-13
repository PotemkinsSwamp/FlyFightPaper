-- Measuring kit for the isolated FlightTest. The layout comes from DeskLayout, sheet 5.
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local UI=require(script.Parent.PaperUI)
local player=Players.LocalPlayer

local function stamp(part,face,letter)
    local paper=Instance.new("SurfaceGui")
    paper.Face=face
    paper.Name="Slot"
    paper.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud
    paper.PixelsPerStud=4
    paper.LightInfluence=0
    paper.MaxDistance=580
    paper.Parent=part
    local label=Instance.new("TextLabel")
    label.Name="Letter"
    label.Size=UDim2.fromScale(.72,.63)
    label.AnchorPoint=Vector2.new(.5,.5)
    label.Position=UDim2.fromScale(.5,.5)
    label.TextColor3=if letter=="D" or letter=="FX" then UI.INK else Color3.fromRGB(255,250,222)
    label.BackgroundTransparency=1
    label.FontFace=UI.font
    label.Text=letter
    label.TextScaled=true
    if face==Enum.NormalId.Top then label.Rotation=90 end
    label.Parent=paper
    return paper,label
end

-- Player-facing and runway-facing score cards read the same count. The sample
-- only exists on these two surfaces. It never writes to the desk or the pilot.
local function scoreboard(root,kit,desk)
    local marks=require(root.Shared.TallyMarks)
    local faces={}
    for _,side in {Enum.NormalId.Front,Enum.NormalId.Back} do
        local gui=Instance.new("SurfaceGui")
        gui.Name="TallyFace"
        gui.Face=side
        gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
        gui.CanvasSize=Vector2.new(280,120)
        gui.LightInfluence=.1
        gui.MaxDistance=900
        gui.Parent=kit.TallyBoard
        local slate=Instance.new("Frame")
        slate.Name="Slate"
        slate.Size=UDim2.fromOffset(266,106)
        slate.Position=UDim2.fromOffset(7,7)
        slate.BorderSizePixel=0
        slate.BackgroundColor3=Color3.fromRGB(15,48,57)
        slate.Parent=gui
        local function chalk(name,x,y,w,h,color)
            local label=Instance.new("TextLabel")
            label.Name=name
            label.Size=UDim2.fromOffset(w,h)
            label.Position=UDim2.fromOffset(x,y)
            label.TextColor3=color
            if name=="Total" then label.Font=Enum.Font.FredokaOne else label.FontFace=UI.font end
            label.BackgroundTransparency=1
            label.TextScaled=true
            label.Parent=slate
            return label
        end
        table.insert(faces,{
            title=chalk("Title",6,2,143,39,Color3.fromRGB(255,217,96)),
            count=chalk("Total",153,2,109,102,Color3.fromRGB(255,249,224)),
            draw=marks.new(slate,10,48,27,43,9,0,4,Color3.fromRGB(255,249,224)),
        })
    end
    local function update()
        local sample=kit:GetAttribute("SampleMarks")
        local total=sample or desk:GetAttribute("TallyMarks") or 0
        for _,face in faces do
            face.title.Text=sample and "SAMPLE" or "TALLIES"
            face.count.Text=tostring(total)
            face.draw(total,.87)
        end
    end
    local changed=desk:GetAttributeChangedSignal("TallyMarks"):Connect(update)
    kit.Destroying:Once(function() changed:Disconnect() end)
    kit:GetAttributeChangedSignal("SampleMarks"):Connect(update)
    update()
end

local function setup(root,axes,desk)
    local kit=root.Trial.DeskFitKit:Clone()
    kit.Name="DeskClearance"
    for _,p in kit:GetChildren() do
        p.CFrame=axes*p.CFrame
        local n=p.Name
        if n:sub(1,5)=="Tally" then continue end
        if n=="F" then
            -- The blue overlay leaves the takeoff markings visible.
            p.Transparency=1
            local paper,label=stamp(p,Enum.NormalId.Top,n)
            label.Size=UDim2.fromScale(.25,.25)
            label.Position=UDim2.fromScale(.5,.26)
            label.ZIndex=3
            local finish=Instance.new("Frame")
            finish.Size=UDim2.fromScale(1,1)
            finish.BackgroundColor3=Color3.fromRGB(26,99,211)
            finish.BackgroundTransparency=.18
            finish.BorderSizePixel=0
            finish.Parent=paper
            local stripe=Instance.new("UIGradient")
            stripe.Rotation=90
            local key=NumberSequenceKeypoint.new
            stripe.Transparency=NumberSequence.new({
                key(0,0),key(.45,0),key(.455,1),key(.545,1),key(.55,0),key(1,0),
            })
            stripe.Parent=finish
        elseif n=="GH" or n=="I" then
            stamp(p,n=="I" and Enum.NormalId.Left or Enum.NormalId.Right,n=="GH" and "G/H" or n)
        elseif n=="EL" or n=="ER" then
            stamp(p,Enum.NormalId.Front,"E")
            stamp(p,Enum.NormalId.Back,"E")
        elseif not n:find("^S") then
            local id=n:sub(1,2)=="FX" and "FX" or n
            stamp(p,Enum.NormalId.Top,id)
            stamp(p,Enum.NormalId.Front,id)
            if id=="FX" then
                p.Transparency=1
                for _,face in p:GetChildren() do face.Enabled=false end
            else
                stamp(p,Enum.NormalId.Back,id)
            end
        end
    end
    scoreboard(root,kit,desk)
    kit.Parent=workspace
    return kit
end

local angles={
    {"Overhead",Vector3.new(0,444,-12),Vector3.new(0,0,-12),Vector3.new(0,0,-1),38},
    {"From runway",Vector3.new(100,124,-241),Vector3.new(0,17,6),Vector3.yAxis,51},
    {"Flyby",Vector3.new(0,48,-245),Vector3.new(-45,42,30),Vector3.yAxis,47},
    {"Roof",Vector3.new(-61,94,4),Vector3.new(-16,39,56),Vector3.yAxis,48},
    {"Left wall",Vector3.new(21,17,70),Vector3.new(-49,8,48),Vector3.yAxis,57},
    {"Right wall",Vector3.new(-19,16,65),Vector3.new(51,9,48),Vector3.yAxis,52},
}

return function(root,throw,getPlane,remote)
    assert(Run:IsStudio() and game.PlaceId==0)
    local gui=player:WaitForChild("PlayerGui")
    local hint=Instance.new("ScreenGui")
    hint.Name="DeskFitGuide"
    hint.DisplayOrder=7
    hint.Enabled=false
    hint.ResetOnSpawn=false
    hint.Parent=gui
    local art=require(root.Shared.UIAssets)
    local bar=UI.image(hint,"Legend",art.shop.itemSquare,0,0,770,53,0)
    bar.ScaleType=Enum.ScaleType.Stretch
    bar.Position=UDim2.new(.5,0,0,33)
    local fit=Instance.new("UIScale",bar)
    local info=UI.words(bar,"Controls","",30,6,710,41,26,true)
    info.TextXAlignment=Enum.TextXAlignment.Center
    local mode,kit,axes,desk,menu=0
    local viewStart=0
    local nextTry,armed,fired,burst,prior,tracked=0,false,false,-10,nil,nil
    local function cameraMode(n)
        if menu then
            menu.Enabled=true
            menu=nil
        end
        mode=n
        viewStart=os.clock()
        if kit and n==0 then kit:SetAttribute("SampleMarks",nil) end
        if n>0 then
            menu=gui:FindFirstChild("DeskHangar")
            if menu then menu.Enabled=false end
        end
        hint.Enabled=n>0
    end
    local function clear()
        cameraMode(0)
        if kit then kit:Destroy() end
        desk,kit,axes=nil,nil,nil
        armed,fired,burst,prior=false,false,-10,nil
    end
    local function ownerAt(body)
        local best,dist=nil,9
        for _,d in workspace.Arena:GetChildren() do
            if d:IsA("BasePart") and d.Name:match("^Desk%a+%d+$") then
                local cf=CFrame.new(d.Position+Vector3.yAxis*(d.Size.Y/2))*CFrame.Angles(0,d.Name:find("North") and math.pi or 0,0)
                local delta=(cf:PointToObjectSpace(body.Position)-Vector3.new(0,2.8,69)).Magnitude
                if delta<dist then best,dist,axes=d,delta,cf end
            end
        end
        return best
    end
    local function canUse()
        return not (root:GetAttribute("OverlayOpen") or root:GetAttribute("PhotoMode") or root:GetAttribute("Cutscene") or Input:GetFocusedTextBox())
    end
    Input.InputBegan:Connect(function(input,processed)
        if processed or not kit or not canUse() then return end
        local plane=getPlane()
        if not plane or not plane.Parent or plane:GetAttribute("Practice") then return end
        local key=input.KeyCode
        local state=plane:GetAttribute("State")
        if key==Enum.KeyCode.B and state=="FLYING" then
            remote:FireServer("deskFitReturn")
            return
        end
        local layer=gui:FindFirstChild("DeskHangar")
        if state~="DESK" or not layer or not layer.Cover.Visible or plane:GetAttribute("ServiceBusy") then return end
        if key==Enum.KeyCode.V then
            cameraMode((mode+1)%(#angles+1))
        elseif key==Enum.KeyCode.M and mode>0 then
            local count=kit:GetAttribute("SampleMarks")
            kit:SetAttribute("SampleMarks",if not count then 13 elseif count==13 then 20 else nil)
        elseif key==Enum.KeyCode.T or key==Enum.KeyCode.Y then
            local full=key==Enum.KeyCode.T
            if os.clock()<nextTry then return end
            nextTry=os.clock()+.5
            local function launch() remote:FireServer("launch") end
            if throw.launch(launch,full)==false then
                -- An explicit throw must never silently turn into a runway test.
                hint:SetAttribute("WaitUntil",os.clock()+1.5)
            else
                cameraMode(0)
            end
        end
    end)
    local lastAlpha
    local function showFX(alpha)
        if lastAlpha==alpha then return end
        lastAlpha=alpha
        for _,p in {kit.FXL,kit.FXR} do
            p.Transparency=alpha
            for _,face in p:GetChildren() do face.Enabled=alpha<.4 end
        end
    end
    Run:BindToRenderStep("LocalDeskFit",Enum.RenderPriority.Camera.Value+4,function()
        local plane=getPlane()
        local body=plane and plane.Parent and plane:FindFirstChild("Root")
        if not body or plane:GetAttribute("Practice") or not player:GetAttribute("InMatch") then
            if kit then clear() end
            return
        end
        local state=plane:GetAttribute("State")
        local now=os.clock()
        if tracked~=plane then
            tracked=plane
            prior=nil
        end
        if state=="DESK" and prior~="DESK" then
            if not kit then
                desk=ownerAt(body)
                if not desk then return end
                kit=setup(root,axes,desk)
                kit:SetAttribute("Desk",desk.Name)
                lastAlpha=nil
            end
            armed=(axes:PointToObjectSpace(body.Position)-Vector3.new(0,2.8,69)).Magnitude<9
            fired,burst=false,-10
        end
        if not kit then return end
        prior=state
        local scene=workspace:FindFirstChild("LaunchThrow")
        if mode>0 and (state~="DESK" or scene or not canUse()) then cameraMode(0) end
        if mode>0 then
            local a=angles[mode]
            local cam=workspace.CurrentCamera
            local eye=a[2]
            if a[1]=="Flyby" and not game:GetService("GuiService").ReducedMotionEnabled then
                eye+=Vector3.xAxis*(163*math.sin((now-viewStart)*.62))
            end
            cam.CFrame=axes*CFrame.lookAt(eye,a[3],a[4])
            cam.FieldOfView=math.deg(2*math.atan(math.tan(math.rad(a[5]/2))*math.max(1,1.53*cam.ViewportSize.Y/cam.ViewportSize.X)))
            fit.Scale=math.min(1,cam.ViewportSize.X/845)
            info.Text=a[1].."   /   V View    M Tally    T Throw    Y Roll    B Return"
        end
        local waiting=(hint:GetAttribute("WaitUntil") or 0)>now and state=="DESK" and not scene
        if waiting then info.Text="Pilot getting ready. Press T again in a moment." end
        hint.Enabled=mode>0 or waiting
        -- The throw hides the shell on the pullback. Keep its attached pieces with it.
        local shell=scene and scene:FindFirstChild("LaunchThrowHangar-shell")
        local hidden=scene and (not shell or shell.LocalTransparencyModifier>.5) or false
        if kit:GetAttribute("ShellHidden")~=hidden then
            kit:SetAttribute("ShellHidden",hidden)
            for _,p in kit:GetChildren() do
                if p.Name:match("^[DEGHI]") or p.Name:match("^S") then
                    p.LocalTransparencyModifier=hidden and 1 or 0
                    for _,face in p:GetChildren() do face.Enabled=not hidden end
                end
            end
        end
        if armed and not fired and (state=="TAKEOFF" or state=="FLYING") then
            local forward=105-axes:PointToObjectSpace(body.Position).Z
            if scene and scene:GetAttribute("Released") then
                fired,burst=true,now
                kit:SetAttribute("Cue","Throw")
            elseif not scene and forward>=71 then
                fired=true
                if forward<135 then
                    burst=now
                    kit:SetAttribute("Cue","Roll")
                else
                    kit:SetAttribute("Cue","Late skip")
                end
            end
            if fired and burst==now then kit:SetAttribute("Pulses",(kit:GetAttribute("Pulses") or 0)+1) end
        end
        showFX(mode>0 and 0 or math.clamp((now-burst-.44)/.42,0,1))
    end)
end
