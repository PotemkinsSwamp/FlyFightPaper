-- Run from the Studio client at the desk in Flight Lab. No settings changes.
assert(game.GameId==10797881360 and game.PlaceId==133648410552438)
local run=game:GetService("RunService")
assert(run:IsClient() and run:IsStudio())
local root=game.ReplicatedStorage.FlyFightPaper
assert(workspace:GetAttribute("ActiveRoom")=="Lab" and not root:GetAttribute("RoomTrip"))
local function measure()
    local random=Random.new(5521)
    local params=RaycastParams.new()
    params.FilterType=Enum.RaycastFilterType.Include
    params.FilterDescendantsInstances={workspace.Arena}
    params.RespectCanCollide=true
    local result={}
    for i=1,2400 do
        local start=Vector3.new(random:NextNumber(-1400,1400),random:NextNumber(108,540),random:NextNumber(-1100,1100))
        local dir=random:NextUnitVector()*520
        local hit=if i<=1200 then workspace:Raycast(start,dir,params) else workspace:Spherecast(start,2.5,dir,params)
        result[i]=hit and hit.Distance or -1
        if i%200==0 then run.Heartbeat:Wait() end
    end
    return result
end
local function compare(expected)
    local found=measure()
    for i,v in expected do assert(math.abs(v-found[i])<=.05,"Collision changed at cast "..i) end
end
if root:GetAttribute("LightLab") then
    local proxy=assert(workspace:FindFirstChild("LightTown"))
    assert(root:GetAttribute("LightLabCovered")==24200)
    assert(#proxy:GetChildren()==28)
    for _,part in proxy:GetChildren() do
        assert(part:IsA("MeshPart") and part.Anchored and not part.CanQuery and not part.CanCollide and not part.CanTouch)
    end
    compare(assert(_G.FFPFullRoomCasts,"Capture full graphics first"))
    return {matched=2400,parked=root:GetAttribute("LightLabParked")}
end
assert(not workspace:FindFirstChild("LightTown"))
if _G.FFPFullRoomCasts then
    compare(_G.FFPFullRoomCasts)
    _G.FFPFullRoomCasts=nil
    return {restored=2400}
end
_G.FFPFullRoomCasts=measure()
return {baseline=2400}
