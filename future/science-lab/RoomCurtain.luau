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
return function()
    local gui=Instance.new("ScreenGui")
    gui.Name="Change classrooms"
    gui.ResetOnSpawn=false
    gui.DisplayOrder=150
    gui.IgnoreGuiInset=true
    gui.ScreenInsets=Enum.ScreenInsets.None
    gui.Enabled=false
    gui.Parent=player.PlayerGui
    local shade=Instance.new("Frame")
    shade.Size=UDim2.fromScale(1,1)
    shade.BackgroundColor3=Color3.fromRGB(18,33,53)
    shade.BorderSizePixel=0
    shade.Parent=gui
    local note=UI.image(shade,"Next",Art.ingame.prizePaper,0,0,824,324,-1)
    note.Position=UDim2.fromScale(.5,.5)
    local scale=Instance.new("UIScale")
    scale.Parent=note
    local title=UI.ink(note,"Room","",76,50,672,115,72)
    local mode=UI.ink(note,"Mode","",76,170,672,88,52)
    local tape=UI.image(note,"Tape",Art.ingame.tapeLabel,234,-14,356,66,3)
    tape.ImageTransparency=.16
    local countdown,swapping,ready
    local alpha=0
    root:WaitForChild("RoundView").OnClientEvent:Connect(function(s)
        if s.phase=="COUNTDOWN" and s.nextRoom and s.nextRoom~=workspace:GetAttribute("ActiveMap") and player:GetAttribute("InMatch") then
            if not countdown then
                title.Text=names[s.nextRoom]
                mode.Text=modes[s.nextMode]
                countdown=s.nextRoom
                swapping=os.clock()
            end
        elseif s.phase=="ACTIVE" and countdown==workspace:GetAttribute("ActiveMap") then
            local m=workspace.Planes:FindFirstChild(tostring(player.UserId))
            if m and m:FindFirstChild("Root") and workspace.Arena:FindFirstChild("DeskNorth3") then
                ready=ready or os.clock()
            end
        end
    end)
    Run.RenderStepped:Connect(function(dt)
        if not countdown and alpha==0 then return end
        local now=os.clock()
        if countdown and (not player:GetAttribute("InMatch") or ready and now-ready>.32 or now-swapping>9) then
            countdown,ready=nil,nil
        end
        alpha=math.clamp(alpha+(if countdown then 1 else -1)*dt*2.35,0,1)
        gui.Enabled=alpha>0
        shade.BackgroundTransparency=1-alpha
        scale.Scale=math.min(1.3,shade.AbsoluteSize.X/1050,shade.AbsoluteSize.Y/400)*math.max(.01,alpha)
    end)
end
