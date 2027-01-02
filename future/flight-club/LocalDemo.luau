return function(rounds)
-- Standalone Studio walkthrough. Never run this service inside an experience.
local Run=game:GetService("RunService")
if not Run:IsStudio() or game.PlaceId~=0 then return end
local Players=game:GetService("Players")
local Storage=game:GetService("ReplicatedStorage")
local Club=Storage.FlightClub
local locations=require(Club.Locations)
local auto=require(script.Parent.Autopilot)
local rating=require(Storage.FlyFightPaper.Shared.PilotRating)
local scale=locations.scale
local event=Instance.new("RemoteEvent")
event.Name="Tour"
local stands={}
local phys=game:GetService("PhysicsService")
phys:RegisterCollisionGroup("Walking")
phys:RegisterCollisionGroup("Exhibit")
phys:CollisionGroupSetCollidable("Walking","Default",false)
phys:CollisionGroupSetCollidable("Walking","Exhibit",true)
phys:CollisionGroupSetCollidable("Exhibit","Default",true)
phys:CollisionGroupSetCollidable("Walking","Walking",false)
local function dressed(obj)
    if obj:IsA("BasePart") then obj.CollisionGroup="Walking" end
end
for _,key in {"Desk","Bell","Volcano"} do
    local scene=Club[key]
    local rest=scene:GetPivot()
    scene:ScaleTo(scale)
    scene:PivotTo(locations[key]*(rest.Rotation+rest.Position*scale))
    scene.Name="Club"..key
    for _,p in scene:GetDescendants() do if p:IsA("BasePart") then p.CollisionGroup="Exhibit" end end
    scene.ModelStreamingMode=Enum.ModelStreamingMode.Persistent
    scene.Parent=game.ServerStorage
    stands[key]=scene
end
local profiles={}
local active
local changing=false
-- Keep a background ballot from retiring the visible room during the tour.
local prepare,enter=rounds.prepareRoom,rounds.enterMap
function rounds:prepareRoom(room)
    if not active then return prepare(self,room) end
end
function rounds:enterMap(mode)
    if active and not changing then return mode end
    return enter(self,mode)
end
local function choose(key)
    local room=if key=="Volcano" then "Lab" else "Town"
    if workspace:GetAttribute("ActiveRoom")~=room then
        local vote,mask=rounds.ballot,rounds.mask
        rounds.quickRoom=room
        rounds:enterMap("FFA")
        rounds.ballot,rounds.mask=vote,mask
    end
    if active~=stands[key] then
        if active then active.Parent=game.ServerStorage end
        active=stands[key]
        active.Parent=workspace
    end
end
local function stand(h)
    if h and h.SeatPart then
        local joint=h.SeatPart:FindFirstChild("SeatWeld")
        h.Sit=false
        if joint then joint:Destroy() end
    end
end
local function move(player,key)
    if not stands[key] then return end
    player:SetAttribute("PlaceView",key)
    local character=player.Character
    if not character then return end
    local root=character:FindFirstChild("HumanoidRootPart")
    if root then
        stand(character:FindFirstChildOfClass("Humanoid"))
        root.AssemblyAngularVelocity=Vector3.zero
        root.AssemblyLinearVelocity=Vector3.zero
        character:PivotTo(locations[key]*CFrame.new((if key=="Volcano" then Vector3.new(0,4.4,42) else locations.spawn)*scale))
    end
    player:SetAttribute("Arrival",(player:GetAttribute("Arrival") or 0)+1)
end
local entrances={
    Shop={-19,10.8},Duels={18.8,13.65},Hangar={-19,-21},Training={21,-21},
    Rewards={-19,24.8,180},Missions={20,25.2,180},Overlook={0,-29},Spawn={0,18.5}
}
local function report(player,a)
    player:SetAttribute("Controller",a.role)
    player:SetAttribute("RatingTier",a.skill)
    player:SetAttribute("DemoPilotFolds",a.pilot.folds)
    player:SetAttribute("DemoBotFolds",a.substitute.folds)
    player:SetAttribute("Lease",a.lease)
    player:SetAttribute("Landing",a.returning)
end
local function added(player)
    if profiles[player] then return end
    -- This place never reads a profile. Supply a sample record when the player has none.
    local level=rating.level(player:GetAttribute("PilotRating") or rating.tierRating("regular"))
    local a=auto.new(player.DisplayName,level)
    profiles[player]=a
    report(player,a)
    player:SetAttribute("PlaceView","Volcano")
    player:SetAttribute("Plane",1)
    local function spawn(character)
        local root=character:WaitForChild("HumanoidRootPart",10)
        local h=character:WaitForChild("Humanoid",10)
        if not h or not root then return end
        character.DescendantAdded:Connect(dressed)
        for _,bit in character:GetDescendants() do dressed(bit) end
        root.Anchored=true
        local timeout=os.clock()+4
        repeat task.wait(.05) until player:HasAppearanceLoaded() or os.clock()>timeout
        if player.Character~=character or not player:GetAttribute("ClubVisit") then return end
        local lo,hi=math.huge,-math.huge
        for _,part in character:GetChildren() do
            if part:IsA("BasePart") and part~=root then
                lo=math.min(lo,part.Position.Y-part.Size.Y/2)
                hi=math.max(hi,part.Position.Y+part.Size.Y/2)
            end
        end
        if hi>lo then character:ScaleTo(character:GetScale()*5.35*scale/(hi-lo)) end
        h.WalkSpeed=scale*12
        h.UseJumpPower=false
        h.JumpHeight=4*scale
        h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
        player.CameraMinZoomDistance=3
        player.CameraMaxZoomDistance=140
        root.Anchored=false
        move(player,player:GetAttribute("PlaceView"))
    end
    player.CharacterAdded:Connect(spawn)
    if player.Character then task.spawn(spawn,player.Character) end
end
Players.PlayerAdded:Connect(added)
for _,player in Players:GetPlayers() do added(player) end
Players.PlayerRemoving:Connect(function(player)
    if profiles[player] then profiles[player]:depart() end
    profiles[player]=nil
end)
event.OnServerEvent:Connect(function(player,action)
    local a=profiles[player]
    if not a or type(action)~="string" or changing then return end
    if action=="Leave" then
        if not player:GetAttribute("ClubVisit") then return end
        player:SetAttribute("ClubVisit",false)
        if player.Character then player.Character:Destroy();player.Character=nil end
        if a.role~="Pilot" then a:resume();a:atDesk();report(player,a) end
        for _,other in Players:GetPlayers() do if other:GetAttribute("ClubVisit") then return end end
        if active then active.Parent=game.ServerStorage;active=nil end
        return
    end
    if player:GetAttribute("InMatch") then return end
    if stands[action] then
        for _,other in Players:GetPlayers() do if other:GetAttribute("InMatch") then return end end
        changing=true
        local ok,err=pcall(choose,action)
        changing=false
        if not ok then warn(err);return end
        for _,p in Players:GetPlayers() do
            if p:GetAttribute("ClubVisit") then move(p,action) end
        end
        if not player:GetAttribute("ClubVisit") then
            player:SetAttribute("ClubVisit",true)
            player:SetAttribute("PlaceView",action)
            player:LoadCharacterAsync()
        end
    elseif not player:GetAttribute("ClubVisit") then return
    elseif entrances[action] and player.Character then
        local key=player:GetAttribute("PlaceView")
        local d=if key=="Volcano" then locations.plaza[action] else entrances[action]
        local z=d[2]
        stand(player.Character:FindFirstChildOfClass("Humanoid"))
        local root=player.Character:FindFirstChild("HumanoidRootPart")
        if root then
            root.AssemblyLinearVelocity=Vector3.zero
            player.Character:PivotTo(locations[key]*CFrame.new(d[1]*scale,8.2,z*scale)*CFrame.Angles(0,math.rad(d[3] or 0),0))
            player:SetAttribute("LastStop",action)
            player:SetAttribute("NewStop",(player:GetAttribute("NewStop") or 0)+1)
        end
    elseif action=="Plane" and a.role=="Pilot" then
        player:SetAttribute("Plane",player:GetAttribute("Plane")%4+1)
    elseif action=="Skill" and a.role=="Pilot" then
        a.skill=a.skill%4+1
        report(player,a)
    elseif action=="Auto" or action=="Away" or action=="Duel" then
        if a.returning then return end
        if a.role=="Pilot" then
            a:request(if action=="Auto" then "Club" else action,false)
            local token=a.lease
            player:SetAttribute("FlightStart",workspace:GetServerTimeNow())
            report(player,a)
            task.spawn(function()
                while profiles[player]==a and a.lease==token do
                    task.wait(10-a.skill)
                    if profiles[player]~=a or a.lease~=token or a.returning then break end
                    a:credit(token,"folds",1)
                    a:credit(token,"points",1)
                    report(player,a)
                end
            end)
        else
            a:resume()
            player:SetAttribute("LandingAt",workspace:GetServerTimeNow())
            report(player,a)
            task.delay(1.6,function()
                if profiles[player]~=a then return end
                a:atDesk()
                report(player,a)
            end)
        end
    end
end)
event.Parent=Club
-- Outfit examples for scale and sight lines. Use the game's bot wardrobe and Roblox rigs.
local people=Instance.new("Folder")
people.Name="Visitors";people.Parent=Club
local Avatar=require(game.ServerScriptService.FlyFightPaper.AvatarService)
local trim=require(Storage.FlyFightPaper.Shared.AvatarLook).trim
task.spawn(function()
    for i,name in {"Mia","Atlas","Sunny","Finn","Val","Piper"} do
        local ok,model=pcall(function()
            return Players:CreateHumanoidModelFromDescriptionAsync(trim(Avatar.outfit(name)),Enum.HumanoidRigType.R15)
        end)
        if ok then
            model.Name=tostring(i)
            local r=model:FindFirstChild("HumanoidRootPart")
            local h=model:FindFirstChildOfClass("Humanoid")
            if not r or not h then model:Destroy();continue end
            local low,high=math.huge,-math.huge
            for _,part in model:GetChildren() do
                if part:IsA("BasePart") and part~=r then
                    low=math.min(low,part.Position.Y-part.Size.Y*.5)
                    high=math.max(high,part.Position.Y+part.Size.Y*.5)
                end
            end
            local factor=scale*5.35/(high-low)
            model:SetAttribute("Ground",(r.Position.Y-low)*factor)
            model:ScaleTo(model:GetScale()*factor)
            model.PrimaryPart=r;r.Anchored=true
            h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None;h.EvaluateStateMachine=false
            for _,obj in model:GetDescendants() do
                if obj:IsA("LuaSourceContainer") or obj:IsA("Animator") then obj:Destroy()
                elseif obj:IsA("BasePart") then obj.CanCollide=false;obj.CanTouch=false;obj.CanQuery=false end
            end
            model.Parent=people
        end
    end
end)
end
