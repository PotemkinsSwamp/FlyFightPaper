-- The lobby has already picked a destination. Cover the last part of the
-- countdown and the workspace swap, then reveal the new desk once it exists.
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
local function view(room,t)
    if room=="Lab" then
        return CFrame.lookAt(Vector3.new(235-70*t,503-46*t,-1160+437*t),Vector3.new(0,352,0))
    end
    return CFrame.lookAt(Vector3.new(-721+218*t,419-40*t,388-81*t),Vector3.new(0,157,0))
end
local function frost(parent)
    local sign=player.PlayerGui:FindFirstChild("Blizzard notice")
    local original=sign and sign:FindFirstChild("Snowflake",true)
    local flakes={}
    if original then
        for i=1,32 do
            local flake=original:Clone()
            flake.Name="Window frost"
            flake.AnchorPoint=Vector2.new(.5,.5)
            flake.ZIndex=3
            flake.Parent=parent
            flakes[i]=flake
        end
    end
    return flakes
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
    local function clear()
        if trip.scene then trip.scene:Destroy() end
        for _,flake in trip.flakes do flake:Destroy() end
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
            local j={since=os.clock(),to=s.nextRoom,from=from,travel=travel,simple=simple,flakes={}}
            trip=j
            root:SetAttribute("RoomTrip",true)
            title.Text=names[j.to]
            mode.Text=modes[root:GetAttribute("DevMode") or s.nextMode]
            if not simple then
                if travel then
                    local ok,scene,step=pcall(require(script.Parent.Courtyard),gui,from=="Lab")
                    if ok then j.scene,j.step=scene,step else j.simple=true warn(scene) end
                else j.flakes=frost(gui) end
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
    -- Override only the final rendered pose. The ordinary camera keeps
    -- following the pilot underneath and owns the very next frame.
    Run:BindToRenderStep("ClassroomTrip",Enum.RenderPriority.Last.Value+4,function()
        local j=trip
        if not j then return end
        local now=os.clock()
        local age=now-j.since
        local arrival=if j.ready then now-j.ready else 0
        if age>10 or not player:GetAttribute("InMatch") or arrival>1.06 or root:GetAttribute("Cutscene") and j.ready then clear() return end
        gui.Enabled=true
        local cam=workspace.CurrentCamera
        local h=shade.AbsoluteSize.Y
        local w=shade.AbsoluteSize.X
        local factor=math.min(.75,math.max(.34,h/1750),w/970)
        local show=ease(age/.24)*(1-ease(arrival/.45))
        scale.Scale=factor*math.max(.001,show)
        note.Position=if j.simple then UDim2.fromScale(.5,.5) else UDim2.new(.5,0,0,191*factor+4)
        note.Visible=show>.01
        if j.simple then
            shade.BackgroundTransparency=1-show
            wash.Transparency=NumberSequence.new(0)
            return
        end
        if j.travel then
            j.step(math.min(age,2.92))
            local alpha=ease(age/.24)*(1-ease((age-2.65)/.23))
            j.scene.ImageTransparency=1-alpha
            j.scene.BackgroundTransparency=1-alpha
            shade.BackgroundTransparency=1-ease((age-2.57)/.26)*(1-ease(arrival/.28))
            wash.Transparency=NumberSequence.new(0)
            if arrival>0 and cam then
                local blend=1-ease((arrival-.39)/.66)
                cam.CFrame=cam.CFrame:Lerp(view(j.to,arrival),blend)
            end
        else
            local cover=ease((age-1.02)/1.65)
            local reveal=ease(arrival/.63)
            local amount=cover*(1-reveal)
            local toward=if j.to=="Snow" then 1 else -1
            wash.Rotation=if toward==1 then 14 else 194
            wash.Offset=Vector2.new(toward*(amount-.5)*2,0)
            wash.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),
                NumberSequenceKeypoint.new(.35,0),NumberSequenceKeypoint.new(.66,1),NumberSequenceKeypoint.new(1,1)})
            shade.BackgroundTransparency=if amount>=.99 then 0 else 1-math.min(1,amount*5)
            for i,p in j.flakes do
                local x=(i*.618)%1
                local size=h*(.12+.22*((i*7)%13)/13)*ease((amount-x*.76)*4)
                p.Size=UDim2.fromOffset(size,size)
                p.Rotation=i*41+8*age
                p.Position=UDim2.fromScale(if toward==1 then x else 1-x,(i*.383+i*i*.171)%1)
                p.ImageTransparency=.67
            end
            if cam then
                local blend=ease(age/.52)*(1-ease((arrival-.52)/.54))
                cam.CFrame=cam.CFrame:Lerp(view("Town",math.min(.74,age*.26)+arrival*.23),blend)
            end
        end
    end)
end
