-- The two rooms are preloaded locally. Keep the same workspace models for
-- cameras, sight checks and the loading screen. Only change their contents.
local root=game.ReplicatedStorage.FlyFightPaper
local settings=require(root.Trial.MapSettings)
local assets=require(root.Shared.NativeAssets)
local routes=require(root.Shared.AirRoutes)
local shelf=game.ReplicatedStorage:WaitForChild("MapShelf")
local Rotation={}
local keys={Lab="Town",Town="Lab"}
local function move(from,to)
    for _,part in from:GetChildren() do part.Parent=to end
end
function Rotation.attach(rounds,refresh)
    assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
    local flight,bots=rounds.flight,rounds.bots
    workspace:SetAttribute("ActiveMap","Lab")
    workspace:SetAttribute("RoomBooked",false)
    local function enter(self,requested)
        local old=workspace:GetAttribute("ActiveMap")
        local dest=if self.engine.round or workspace:GetAttribute("RoomBooked") then keys[old] else requested or old
        workspace:SetAttribute("RoomBooked",true)
        if old==dest then return end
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
        for _,model in flight.town do
            move(model,shelf[old][model.Name])
            move(shelf[dest][model.Name],model)
            assets.mark(model)
        end
        settings.apply(dest)
        workspace:SetAttribute("ActiveMap",dest)
        flight:loadRoom()
        self.combat.eraser=flight.room:FindFirstChild("ChalkEraser",true)
        refresh()
        local grid=routes.new(flight)
        bots.routes=grid
        task.defer(function() if grid==bots.routes then grid:buildTown() end end)
    end
    rounds.enterMap=enter
end
function Rotation.pick(self,player,value)
    -- Only an admitted pilot can commit the first room. Later joins are always
    -- routed into the current match. The client never picks the next round.
    if value~=nil and type(value)~="string" then return false end
    local solo=value=="TownSolo" or value=="LabSolo"
    local key=if solo then string.sub(value,1,-5) else value
    if key~=nil and not keys[key] then return false end
    if not workspace:GetAttribute("RoomBooked") then
        self.openingMap=key or "Lab"
        if key then workspace:SetAttribute("DevNoBots",solo) end
    end
    return true
end
return Rotation
