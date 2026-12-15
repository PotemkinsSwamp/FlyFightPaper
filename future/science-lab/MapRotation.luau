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
    -- Tag the second room once, like FlightService already did for the lab.
    -- The loading screen counts authored items, never the changing roster.
    local expected={Lab={},Town={}}
    for _,model in flight.town do
        local townModel=shelf.Town[model.Name]
        assets.mark(townModel)
        expected.Town[model.Name]=townModel:GetAttribute("StaticDescendantCount")
        expected.Lab[model.Name]=model:GetAttribute("StaticDescendantCount")
    end
    -- Both maps are already replicated. Transfer the expensive interiors
    -- over several heartbeats while the camera is outside. Keep the window,
    -- desks, map scripts and player models in place until the real handoff.
    local stage
    local function cancelStage(destination)
        local pending=stage
        stage=nil
        if not pending then return end
        if pending.dest~=destination then
            for item,source in pending.moved do
                if item.Parent then item.Parent=source end
            end
        end
    end
    function rounds:prepareRoom(room)
        local dest=if room=="Snow" then "Town" else room
        local old=workspace:GetAttribute("ActiveMap")
        if not dest or old==dest or stage and stage.dest==dest then return end
        cancelStage(nil)
        flight:hold(true)
        local pending={dest=dest,moved={},arriving={}}
        stage=pending
        task.delay(1.28,function()
            if stage~=pending then return end
            local from=if old=="Lab" then flight.room else shelf.Lab.Arena
            local target=if old=="Lab" then shelf.Lab.Arena else flight.room
            local batches={}
            -- Ceiling ducts and the display boards are away from the
            -- outdoor shot. Leave the play equipment in CityToys alone.
            local citySource=if old=="Town" then flight.room else shelf.Town.Arena
            for _,name in {"Ducts","ClassroomDecor"} do
                local item=citySource:FindFirstChild(name)
                if item then
                    table.insert(batches,{item,#item:GetDescendants(),citySource,
                        if old=="Town" then shelf.Town.Arena else flight.room})
                end
            end
            for _,item in from:GetChildren() do
                if not item:IsA("Model") or item:GetAttribute("SeatedAvatar") or item.Name=="CityToys"
                    or item.Name=="Lab shell" or item.Name=="North courtyard" or item.Name=="Dry ice"
                    or item.Name=="Eruption kit" or item.Name=="Habitat" then continue end
                local n=#item:GetDescendants()
                if n>=45 then table.insert(batches,{item,n}) end
            end
            table.sort(batches,function(a,b) return a[2]>b[2] end)
            local tally=0
            for _,pair in batches do
                if stage~=pending or self.engine.phase~="COUNTDOWN" then return end
                local item,source,goal=pair[1],pair[3] or from,pair[4] or target
                if item.Parent==source then
                    pending.moved[item]=source
                    if goal==flight.room then pending.arriving[item]=true end
                    item.Parent=goal
                    tally+=pair[2]
                end
                if tally>=1560 then
                    game:GetService("RunService").Heartbeat:Wait()
                    tally=0
                end
            end
        end)
    end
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
        local parked=stage and stage.dest==dest and stage.arriving or {}
        cancelStage(dest)
        self.ballot,self.mask=ballot.deal(rng,self.mask)
        self.rings.ballot=self.ballot
        if workspace:GetAttribute("ActiveRoom")==room then return mode end
        self.rings:hide()
        flight:setSafe(true)
        local winter=shelf:FindFirstChild("Winter")
        local function winterProps()
            if not winter then return end
            local src,dst=winter,flight.room
            if room~="Snow" then src,dst=dst,src end
            for _,name in {"PondGiant","SnowIce"} do
                local item=src:FindFirstChild(name)
                if item then item.Parent=dst end
            end
        end
        if old==dest then
            -- City and Snow Day share the exact same seats and routes.
            -- Carry pilots like an ordinary repeat rather than rebuilding the roster.
            for _,p in flight.pilots do
                p.snow=nil
                for _,key in {"SnowLoss","SnowFrost","SnowHeat"} do p.model:SetAttribute(key,nil) end
            end
            winterProps()
            workspace:SetAttribute("ActiveRoom",room)
            return mode
        end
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
        if old=="Town" then winterProps() end
        for _,model in flight.town do
            for _,part in model:GetChildren() do
                if not parked[part] then part.Parent=shelf[old][model.Name] end
            end
            move(shelf[dest][model.Name],model)
            model:SetAttribute("StaticDescendantCount",expected[dest][model.Name])
        end
        if dest=="Town" then winterProps() end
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
