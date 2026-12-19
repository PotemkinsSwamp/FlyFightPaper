-- One camera clock per trip. Only the server changes maps.
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local player=Players.LocalPlayer
local root=game.ReplicatedStorage.FlyFightPaper
local names=require(root.Trial.RoomBallot).names
local modes={FFA="Free-for-all",TDM="Team dogfight",CONTROL="Airspace Control"}
local UI=require(script.Parent.PaperUI)
local Art=require(root.Shared.UIAssets)
local still=game:GetService("GuiService")
local function ease(t)
    t=math.clamp(t,0,1)
    return t*t*(3-2*t)
end
local function active()
    return workspace:GetAttribute("ActiveRoom") or workspace:GetAttribute("ActiveMap")
end
return function()
    local gui=Instance.new("ScreenGui")
    gui.Name="Change classrooms"
    gui.ResetOnSpawn=false
    gui.DisplayOrder=150
    gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    gui.IgnoreGuiInset=true
    gui.ScreenInsets=Enum.ScreenInsets.None
    gui.Enabled=false
    gui.Parent=player.PlayerGui
    local shade=Instance.new("Frame")
    shade.Size=UDim2.fromScale(1,1)
    shade.BorderSizePixel=0
    shade.ZIndex=2
    shade.Parent=gui
    local wash=Instance.new("UIGradient")
    wash.Color=ColorSequence.new(Color3.fromRGB(168,220,255),Color3.fromRGB(245,251,255))
    wash.Rotation=23
    wash.Parent=shade
    shade.BackgroundColor3=Color3.new(1,1,1)
    local note=UI.image(gui,"Next",Art.ingame.prizePaper,0,0,824,324,-1)
    note.ZIndex=5
    local scale=Instance.new("UIScale")
    scale.Parent=note
    local title=UI.ink(note,"Room","",76,50,672,115,76)
    local mode=UI.ink(note,"Mode","",76,170,672,88,56)
    local tape=UI.image(note,"Tape",Art.ingame.tapeLabel,234,-14,356,66,3)
    tape.ImageTransparency=.16
    local trip
    local function winterWeight(w)
        local tint=game.Lighting:FindFirstChild("SnowDayLight")
        if not tint then return end
        tint.TintColor=Color3.new(1,1,1):Lerp(Color3.fromRGB(190,218,255),w)
        tint.Brightness=.047*w
        tint.Saturation=-.1*w
        tint.Enabled=w>0
    end
    local function clear()
        if trip.restore then trip.restore() end
        for effect,on in trip.weather do
            if effect.Parent then effect.Enabled=on end
        end
        winterWeight(if active()=="Snow" then 1 else 0)
        gui.Enabled=false
        root:SetAttribute("RoomTrip",nil)
        trip=nil
    end
    root:WaitForChild("RoundView").OnClientEvent:Connect(function(s)
        if not player:GetAttribute("InMatch") then return end
        if s.phase=="COUNTDOWN" and s.nextRoom and not trip and s.nextRoom~=active() then
            local from=active()
            local travel=from=="Lab" or s.nextRoom=="Lab"
            local simple=still.ReducedMotionEnabled or not script.Parent:FindFirstChild("Courtyard")
            local j={since=os.clock(),to=s.nextRoom,from=from,travel=travel,simple=simple,clock=0}
            trip=j
            j.weather={}
            for _,key in {"Eruption sky","Cold mist","ChalkWash"} do
                local effect=game.Lighting:FindFirstChild(key)
                if effect then j.weather[effect]=effect.Enabled effect.Enabled=false end
            end
            root:SetAttribute("RoomTrip",true)
            title.Text=names[j.to]
            mode.Text=modes[root:GetAttribute("DevMode") or s.nextMode]
            if not simple then
                local motion=if travel then script.Parent.Courtyard else script.Parent.WeatherTrip
                local ok,step,restore=pcall(require(motion),if travel then from=="Lab" else j.to=="Snow",
                    from=="Snow" or j.to=="Snow")
                if ok then j.step,j.restore=step,restore else j.simple=true warn(step) end
            end
        elseif trip and s.phase=="ACTIVE" and trip.to==active() then
            local pilot=workspace.Planes:FindFirstChild(tostring(player.UserId))
            local room=workspace.Arena
            local anchor=if trip.to=="Lab" then room:FindFirstChild("Volcano")
                else room:FindFirstChild("CityToys") and room.CityToys:FindFirstChild("MonorailTrain")
            local snow=workspace:FindFirstChild("SnowDay")
            local loaded=if trip.to=="Snow" then snow and snow:GetAttribute("Ready") else not snow
            if loaded and anchor and pilot and pilot:FindFirstChild("Root") then
                trip.ready=trip.ready or os.clock()
            end
        end
    end)
    Run:BindToRenderStep("ClassroomTrip",Enum.RenderPriority.Last.Value+4,function(dt)
        local j=trip
        if not j then return end
        local now=os.clock()
        local travel=j.travel and not j.simple
        local dtView=math.min(dt,.085)
        if travel then
            local slow=if j.ready then 1 else 1-.91*ease((j.clock-3.15)/.83)
            j.clock+=dtView*slow
        else
            j.clock=math.min(now-j.since,3)
        end
        if j.ready then j.after=(j.after or 0)+dtView end
        local t=j.clock
        local a=j.after or 0
        if now-j.since>12 or not player:GetAttribute("InMatch") or
            (if travel then t>5.54 else a>(if j.simple then .44 else 1.85)) or
            root:GetAttribute("Cutscene") and j.ready then clear() return end
        gui.Enabled=true
        local factor=math.min(.75,math.max(.34,shade.AbsoluteSize.Y/1750),shade.AbsoluteSize.X/970)
        local show=ease(t/.24)*(1-ease(if j.simple then a/.42 else (t-1.14)/.33))
        scale.Scale=factor*math.max(.001,show)
        note.Position=if j.simple then UDim2.fromScale(.5,.5) else UDim2.new(.5,0,0,191*factor+4)
        note.Visible=show>.01 and (j.simple or travel)
        if j.simple then
            shade.BackgroundTransparency=1-show
            return
        end
        shade.BackgroundTransparency=1
        local cold=0
        if j.from=="Snow" then cold=1-ease((t-.21)/(if travel then 1.02 else 1.78)) end
        if j.to=="Snow" then cold=if travel then ease((t-4.18)/1.11) else ease(a/1.32) end
        winterWeight(cold)
        local cam=workspace.CurrentCamera
        if not cam then return end
        local rest,fov=cam.CFrame,cam.FieldOfView
        local ok,problem=pcall(j.step,t+a*(if travel then 0 else 1),j.ready~=nil,a,dtView)
        if not ok then warn(problem) clear() return end
        local blend=if travel then ease((t-5.12)/.42) else ease((a-1.28)/.57)
        if blend>0 then
            -- Travel above the roofs on the return to the pilot.
            local ceiling=if j.to=="Lab" then 850 else 539
            local height=math.clamp(ceiling-math.max(cam.CFrame.Y,rest.Y),0,
                math.min(213,(cam.CFrame.Position-rest.Position).Magnitude*.24))
            cam.CFrame=cam.CFrame:Lerp(rest,blend)+Vector3.yAxis*(height*4*blend*(1-blend))
            cam.FieldOfView+=blend*(fov-cam.FieldOfView)
        end
    end)
end
