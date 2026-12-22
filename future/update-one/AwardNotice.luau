-- A small slip in flight. Keep the full reveal for the vote or a menu.
local player=game.Players.LocalPlayer
local root=game.ReplicatedStorage.FlyFightPaper
local trial=root.Trial
local goals=require(trial.Achievements)
local Art=require(root.Shared.UIAssets)
local Card=require(script.Parent.PilotCard)
local UI=require(script.Parent.PaperUI)
local Run=game:GetService("RunService")
local guiService=game:GetService("GuiService")

return function()
    local lookup={}
    for _,list in {goals.rows,goals.album} do
        for _,row in list do lookup[row.id]=row end
    end
    local gui=Instance.new("ScreenGui")
    gui.Name="AchievementNotices"
    gui.DisplayOrder=42
    gui.ResetOnSpawn=false
    gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    gui.Parent=player.PlayerGui
    local queue,quick,seen={},{},{}
    local phase
    root.RoundView.OnClientEvent:Connect(function(s)
        phase=s.phase
    end)
    local function clear()
        table.clear(quick)
        table.clear(queue)
        table.clear(seen)
        gui:ClearAllChildren()
    end
    player:GetAttributeChangedSignal("DevAll"):Connect(clear)
    trial.AwardEarned.OnClientEvent:Connect(function(ids)
        if player:GetAttribute("DevAll") then return end
        for _,id in ids do
            if lookup[id] and not seen[id] then
                seen[id]=true
                table.insert(queue,id)
                if player:GetAttribute("InMatch") and phase=="ACTIVE" then table.insert(quick,id) end
            end
        end
    end)
    local function make(row,small)
        local face=Card.frame(gui,small and "FlightSlip" or "Reveal",0,0,556,156)
        face.AnchorPoint=Vector2.new(.5,.5)
        local scale=Instance.new("UIScale",face)
        local paper=Card.paper(face,"Award","ticket",0,0,556,156)
        paper.ImageColor3=Color3.fromHex(row.hint and "C1E6FF" or "FFF0BD")
        local icon=if not row.bonus then Art.results.goldStar elseif row.bonus.chest then Art.hangarShelf.chestPrints[row.bonus.chest].half.image else Art.shop.iconPaperPile
        local star=UI.image(paper,"Star",icon,29,32,95,92,-10)
        star.ScaleType=Enum.ScaleType.Fit
        UI.image(paper,"Pin",Art.hud.pinRed,48,-7,40,40)
        local blue=Color3.fromHex("183B73")
        local isAlbum=row.id:sub(1,6)=="album_"
        local label=if small and row.bonus then "+ "..goals.bonusText(row) elseif row.hint then "Secret discovered!" elseif isAlbum then "Album goal!" else "Achievement!"
        Card.ink(paper,"Earned",label,130,small and 15 or 9,388,44,small and 40 or 36,blue)
        Card.ink(paper,"Title",row.title,117,small and 56 or 46,413,small and 78 or 59,small and 60 or 50,UI.INK)
        if not small then
            local text=row.bonus and ("+ "..goals.bonusText(row)) or row.task
            if row.albumPrizes then
                text=require(root.Trial.PilotCollection).prizeNames(row).." + "..goals.bonusText(row)
            elseif row.fold then text=row.item.." skin + "..row.fold.." fold effect!"
            elseif row.look then text=row.item.." "..string.lower(row.place).." unlocked!"
            elseif row.prize then text=UI.commas(row.goal).." "..string.lower(text) end
            Card.ink(paper,"Detail",text,112,102,417,39,31,blue)
        end
        return face,scale
    end
    local function mode()
        if root:GetAttribute("WinnersMoment") or root:GetAttribute("RoomTrip") or root:GetAttribute("Cutscene")
            or root:GetAttribute("PhotoMode") or root:GetAttribute("TutorialOpen") then return end
        if not player:GetAttribute("InMatch") then return "menu" end
        if root:GetAttribute("OverlayOpen") then return end
        if phase=="VOTE" and root:GetAttribute("DeskBreak") and not root:GetAttribute("LargeBallot") then return "vote" end
        if phase=="ACTIVE" then return "flight" end
    end
    task.spawn(function()
        while gui.Parent do
            task.wait(.12)
            local at=mode()
            if not at then continue end
            local small=at=="flight"
            if not small then table.clear(quick) end
            local list=small and quick or queue
            local id=list[1]
            if not id then continue end
            local face,scale=make(lookup[id],small)
            local duration=small and 2.2 or 3.6
            local time=0
            while face.Parent and mode()==at and time<duration do
                local size=gui.AbsoluteSize
                local pop=if guiService.ReducedMotionEnabled then 1 else math.clamp(math.min(time/.22,(duration-time)/.16),0,1)
                local factor=math.min(size.X/1920,size.Y/1030)
                scale.Scale=factor*(small and .61 or .89)*(.85+.15*pop)
                face.Rotation=(1-pop)*5-1
                face.Position=if small then UDim2.new(1,-190*factor+400*factor*(1-pop),.42,0)
                    elseif at=="vote" then UDim2.new(1,-277*factor+550*factor*(1-pop),.645,0)
                    else UDim2.fromScale(.5,.13-.25*(1-pop))
                time+=Run.Heartbeat:Wait()
            end
            face:Destroy()
            if list[1]==id and (time>=duration or time>1.65) then table.remove(list,1) end
        end
    end)
end
