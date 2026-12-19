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
    -- Transfer only static room art here. Keep window frames, the camera's
    -- reference landmarks, desks and the monorail available until handoff.
    local heartbeat=game:GetService("RunService").Heartbeat
    local spare={}
    local stage
    local function prepare(pending)
        local old,dest=pending.old,pending.dest
        local arena=flight.room
        local lab=if old=="Lab" then arena else shelf.Lab.Arena
        local city=if old=="Town" then arena else shelf.Town.Arena
        local jobs={}
        local function add(item,to,split)
            local count=#item:GetDescendants()+1
            if count>=10 then
                table.insert(jobs,{item=item,to=to,count=count,split=split})
            end
        end
        for _,name in {"CityToys","Ducts","ClassroomDecor"} do
            local item=city:FindFirstChild(name)
            if item then add(item,if old=="Town" then shelf.Town.Arena else arena,name~="ClassroomDecor") end
        end
        for _,item in lab:GetChildren() do
            if not item:IsA("Model") or item:GetAttribute("SeatedAvatar") or item.Name=="CityToys"
                or item.Name=="Lab shell" or item.Name=="North courtyard" or item.Name=="Dry ice"
                or item.Name=="Eruption kit" or item.Name=="Habitat" then continue end
            add(item,if old=="Lab" then shelf.Lab.Arena else arena,item.Name=="Clear tubes")
        end
        table.sort(jobs,function(a,b) return a.count>b.count end)
        local spent,since=0,os.clock()
        local function budget(n)
            if spent>0 and (spent+n>1060 or os.clock()-since>.006) then
                heartbeat:Wait()
                if stage~=pending then return false end
                spent,since=0,os.clock()
            end
            spent+=n
            return true
        end
        for _,job in jobs do
            local item,to=job.item,job.to
            if job.split then
                -- Empty shells alternate. Move the real pieces only once and keep
                -- every direct-child lookup intact (routes, train, desk kit, lights).
                local receiver=spare[item] or Instance.new("Model")
                spare[item]=nil
                receiver.Name="Arriving_"..item.Name
                receiver.Parent=to
                pending.shells[item]=receiver
                if to==arena then pending.arriving[receiver]=true end
                for _,piece in item:GetChildren() do
                    if piece.Name=="MonorailTrain" then continue end
                    if not budget(2) then return end
                    piece.Parent=receiver
                end
            else
                if not budget(job.count) then return end
                pending.moved[item]=item.Parent
                if to==arena then pending.arriving[item]=true end
                item.Parent=to
            end
        end
        -- The lab has no rug. Move the city rug once, while the ground is
        -- out of shot, rather than uploading every tile on the cut.
        local rug=workspace:FindFirstChild("CityRug")
        if rug then
            local src=if old=="Town" then rug else shelf.Town.CityRug
            local dst=if old=="Town" then shelf.Town.CityRug else rug
            for _,piece in src:GetChildren() do
                if not budget(4) then return end
                pending.moved[piece]=src
                if dst==rug then pending.arriving[piece]=true end
                piece.Parent=dst
            end
        end
        -- The outdoor flyover has already copied the contestants. Retire the
        -- outgoing bots over several heartbeats, keeping human pilots to the cut.
        if pending.retire then
            for _,p in table.clone(flight.pilots) do
                if p.kind=="bot" and flight.pilots[p.key]==p then
                    heartbeat:Wait()
                    if stage~=pending then return end
                    flight:remove(p,"round_end")
                    bots.brains[p.id]=nil
                end
            end
        end
    end
    local function finishStage(dest)
        local pending=stage
        if not pending then return {} end
        while pending.dest==dest and not pending.done do heartbeat:Wait() end
        stage=nil
        if pending.dest~=dest or pending.failed then
            for item,source in pending.moved do
                if item.Parent then item.Parent=source end
            end
            for item,receiver in pending.shells do
                move(receiver,item)
                receiver.Parent=shelf
                spare[item]=receiver
            end
            return {}
        end
        for item,receiver in pending.shells do
            move(item,receiver)
            item.Parent=shelf
            receiver.Name=item.Name
            item.Name="Vacant_"..receiver.Name
            spare[receiver]=item
        end
        return pending.arriving
    end
    function rounds:prepareRoom(room)
        local dest=if room=="Snow" then "Town" else room
        local old=workspace:GetAttribute("ActiveMap")
        if not dest or old==dest or stage and stage.dest==dest then return end
        if stage then finishStage(nil) end
        flight:hold(true)
        local pending={old=old,dest=dest,moved={},arriving={},shells={},retire=self.stagedRoster}
        stage=pending
        task.delay(1.16,function()
            if stage~=pending then return end
            flight.active=false
            local ok,err=pcall(prepare,pending)
            pending.done=true
            if not ok then
                pending.failed=true
                warn("Reverting staged scenery before room switch",err)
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
        local staged=stage~=nil and stage.dest==dest
        local parked=finishStage(dest)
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
            if flight.pilots[p.key]==p then
                flight:remove(p,"round_end")
                if staged then heartbeat:Wait() end
            end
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
        if old=="Town" then
            winterProps()
            if staged then heartbeat:Wait() end
        end
        -- Transfer the small remaining landmarks separately. Keep shared
        -- names (especially CityToys) together across the room cut.
        if staged then
            local lab=if old=="Lab" then flight.room else shelf.Lab.Arena
            for _,name in {"Habitat","Dry ice","Eruption kit"} do
                local item=lab:FindFirstChild(name)
                if item then
                    if old=="Lab" then item.Parent=shelf.Lab.Arena
                    else parked[item]=true;item.Parent=flight.room end
                    heartbeat:Wait()
                end
            end
        end
        for _,model in flight.town do
            for _,part in model:GetChildren() do
                if not parked[part] then part.Parent=shelf[old][model.Name] end
            end
            move(shelf[dest][model.Name],model)
            model:SetAttribute("StaticDescendantCount",expected[dest][model.Name])
        end
        if staged then heartbeat:Wait() end
        if dest=="Town" then winterProps() end
        workspace:SetAttribute("ActiveRoom",room)
        settings.apply(dest)
        workspace:SetAttribute("ActiveMap",dest)
        if staged then heartbeat:Wait() end
        flight:loadRoom()
        self.combat.eraser=flight.room:FindFirstChild("ChalkEraser",true)
        refresh()
        if staged then heartbeat:Wait() end
        local grid=routes.new(flight)
        bots.routes=grid
        task.defer(function() if grid==bots.routes then grid:buildTown() end end)
        return mode,staged
    end
    rounds.enterMap=enter
end
return Rotation
