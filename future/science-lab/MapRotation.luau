-- The two rooms are preloaded locally. Keep the same workspace models for
-- cameras, sight checks and the loading screen. Only change their contents.
local root=game.ReplicatedStorage.FlyFightPaper
local settings=require(root.Trial.MapSettings)
local assets=require(root.Shared.NativeAssets)
local routes=require(root.Shared.AirRoutes)
local shelf=game.ReplicatedStorage:WaitForChild("MapShelf")
local Rotation={}
local ballot=require(root.Trial.RoomBallot)
local function move(from,to)
    for _,part in from:GetChildren() do part.Parent=to end
end
function Rotation.attach(rounds,refresh)
    assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
    local flight,bots=rounds.flight,rounds.bots
    workspace:SetAttribute("ActiveMap","Lab")
    workspace:SetAttribute("ActiveRoom","Lab")
    workspace:SetAttribute("DevNoBots",false)
    local rng=Random.new()
    -- New lobbies draw an opening pair. ServerStorage allows repeatable local QA.
    local function enter(self,mode)
        local old=workspace:GetAttribute("ActiveMap")
        local choices=self.ballot
        if not choices and not root:GetAttribute("DevMode") then
            mode=ballot.modes[rng:NextInteger(1,3)]
        end
        local first=game.ServerStorage:GetAttribute("TrialFirstRoom")
        local room=if self.quickRoom then self.quickRoom elseif choices then ballot.resolve(choices,mode) elseif ballot.names[first] then first else
            ({"Lab","Town","Snow"})[rng:NextInteger(1,if ballot.names.Snow then 3 else 2)]
        if self.quickRoom then
            mode=self.engine.nextMode or mode
            self.quickRoom=nil
            self.tripReadyAt=os.clock()+1.8
        end
        local dest=if room=="Snow" then "Town" else room
        self.ballot,self.mask=ballot.deal(rng,self.mask)
        self.rings.ballot=self.ballot
        if workspace:GetAttribute("ActiveRoom")==room then return mode end
        self.rings:hide()
        flight:setSafe(true)
        for _,p in table.clone(flight.pilots) do
            if flight.pilots[p.key] then flight:remove(p,"round_end") end
        end
        flight.padReservations,flight.landingQueues={},{}
        bots.brains={}
        local eraser=self.combat.eraser
        if eraser then
            for _,attr in {"CloudAt","CloudUntil","CloudReadyAt"} do eraser:SetAttribute(attr,nil) end
        end
        for _,attr in {"LabStart","GerbilMove","GerbilMood","EruptionAt","CloudUntil","CloudAt","CloudReadyAt"} do
            flight.room:SetAttribute(attr,nil)
        end
        local winter=shelf:FindFirstChild("Winter")
        if winter and flight.room:FindFirstChild("PondGiant") then
            flight.room.PondGiant.Parent=winter
            if flight.room:FindFirstChild("SnowIce") then flight.room.SnowIce.Parent=winter end
        end
        if old~=dest then
            for _,model in flight.town do
                move(model,shelf[old][model.Name])
                move(shelf[dest][model.Name],model)
                assets.mark(model)
            end
        end
        if room=="Snow" then
            winter.PondGiant.Parent=flight.room
            if winter:FindFirstChild("SnowIce") then winter.SnowIce.Parent=flight.room end
        end
        workspace:SetAttribute("ActiveRoom",room)
        settings.apply(dest)
        workspace:SetAttribute("ActiveMap",dest)
        flight:loadRoom()
        self.combat.eraser=flight.room:FindFirstChild("ChalkEraser",true)
        refresh()
        local grid=routes.new(flight)
        bots.routes=grid
        task.defer(function() if grid==bots.routes then grid:buildTown() end end)
        return mode
    end
    rounds.enterMap=enter
end
return Rotation
