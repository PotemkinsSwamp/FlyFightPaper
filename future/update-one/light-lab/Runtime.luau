-- Light Lab uses the public mesh loader and frame budget. Only the lightweight
-- client requests these meshes. Keep the actual gameplay objects in Arena.
local labSpec=game:GetService("HttpService"):JSONDecode([==[LAB_CONFIG]==])
local lab={shown=false,desks={}, hidden={}, parked={}}
local function labWanted()
    return (on or short) and workspace:GetAttribute("ActiveMap")=="Lab"
        and not Root:GetAttribute("RoomTrip") and workspace.Arena:FindFirstChild("Clear tubes")~=nil
        and workspace.Arena:FindFirstChild("CityToys")~=nil
end
local function prepareLab()
    if lab.folder then return true end
    if lab.failed and os.clock()-lab.failed<12 then return false end
    local result,finished,fail={},0,nil
    local specs=labSpec.pieces
    -- Bound requests even on a slow connection. Never expose a partial room.
    local nextIndex=0
    for _=1,4 do
        task.spawn(function()
            while nextIndex<#specs do
                nextIndex+=1
                local i=nextIndex
                local ok,part=pcall(load,specs[i].id,specs[i].key)
                if ok then result[i]=part else fail=part end
                finished+=1
            end
        end)
    end
    while finished<#specs do RunService.Heartbeat:Wait() end
    if not fail then
        local ok,err=pcall(function()
            ContentProvider:PreloadAsync(result,function(_,status)
                if status~=Enum.AssetFetchStatus.Success then fail=tostring(status) end
            end)
        end)
        if not ok then fail=err end
    end
    if fail then
        for _,part in result do part:Destroy() end
        warn("Low graphics: keeping the full Flight Lab",fail)
        lab.failed=os.clock()
        task.delay(13,lab.request)
        return false
    end
    lab.failed=nil
    local model=Instance.new("Folder")
    -- Reuse the podium's existing room and desk fade rules.
    model.Name="LightTown"
    for i,part in result do
        local data=specs[i]
        part.Size=Vector3.new(data.w,data.h,data.l)
        if data.key=="Town" then
            part.CFrame=CFrame.new(data.x,data.y,data.z)
            part.Parent=model
        else
            lab[data.key]=part
        end
    end
    lab.folder=model
    return true
end
local function labDesks()
    local rigs=workspace.Arena.CityToys:GetChildren()
    for _,p in rigs do
        if p.Name~="desk-hangar" then continue end
        local kind=labDeskType(p)
        local proxy=lab[kind]:Clone()
        proxy.CFrame=p.CFrame
        proxy.Name="desk"
        proxy.LocalTransparencyModifier=1
        proxy.Parent=lab.folder
        local kit={}
        for _,piece in rigs do
            if DESK[piece.Name] and labBelongs(piece,p.CFrame,kind) then table.insert(kit,piece) end
        end
        table.insert(lab.desks,{at=p.Position,part=proxy,kit=kit,away=false})
    end
end
local function labShow()
    labDesks()
    lab.folder.Parent=workspace
    lab.shown=true
    Root:SetAttribute("LightLab",true)
    local function cover(p)
        if labEligible(p) and p.LocalTransparencyModifier==0 then
            table.insert(lab.hidden,p)
            p.LocalTransparencyModifier=1
        end
    end
    local all={}
    for _,group in workspace.Arena:GetChildren() do
        if not labSpec.groups[group.Name] then continue end
        for _,p in group:GetChildren() do table.insert(all,p) end
    end
    lab.late=workspace.Arena.DescendantAdded:Connect(function(p)
        if lab.shown and p.Parent and labSpec.groups[p.Parent.Name] then cover(p) end
    end)
    sweep(all,cover,labWanted)
    lab.cursor=1
    Root:SetAttribute("LightLabCovered",#lab.hidden)
end
local function labStow()
    if lab.stowing or not lab.cursor or lab.cursor>#lab.hidden then return end
    lab.stowing=true
    -- The Lab has direct hazard raycasts. Keep queryable pieces in the real
    -- room, even while hidden. Only decoration leaves the rendered world.
    while lab.shown and not lab.working and labWanted() and not ending and resting() and lab.cursor<=#lab.hidden do
        local slice=os.clock()
        for _=1,96 do
            local p=lab.hidden[lab.cursor]
            if not p then break end
            lab.cursor+=1
            if p.Parent and p:IsDescendantOf(workspace.Arena) and not p.CanQuery and not p.CanCollide
                and not p.CanTouch and #p:GetChildren()==0 then
                table.insert(lab.parked,{p,p.Parent})
                p.Parent=Rooms.hidden
            end
            if os.clock()-slice>.002 then break end
        end
        RunService.Heartbeat:Wait()
    end
    Root:SetAttribute("LightLabParked",#lab.parked)
    lab.stowing=false
end
local function labRestore()
    lab.shown=false
    if lab.late then lab.late:Disconnect();lab.late=nil end
    for _,desk in lab.desks do
        if desk.away then setDesk(desk,false) end
        desk.part:Destroy()
    end
    table.clear(lab.desks)
    -- On map changes the original geometry may already have been parked by
    -- the server. Never put an outgoing group back into the incoming room.
    local function detach()
        if workspace:GetAttribute("ActiveMap")~="Lab" then lab.folder.Parent=nil end
    end
    local moved=workspace:GetAttributeChangedSignal("ActiveMap"):Connect(detach)
    detach()
    sweep(lab.parked,function(pair)
        if pair[1].Parent==Rooms.hidden then
            pair[1].Parent=pair[2]
        end
    end)
    table.clear(lab.parked)
    sweep(lab.hidden,function(p) if p.Parent then p.LocalTransparencyModifier=0 end end)
    table.clear(lab.hidden)
    moved:Disconnect()
    lab.folder.Parent=nil
    lab.cursor=nil
    Root:SetAttribute("LightLab",nil)
    Root:SetAttribute("LightLabCovered",nil)
    Root:SetAttribute("LightLabParked",nil)
end
function lab.request()
    if lab.working then return end
    lab.working=true
    while lab.shown~=labWanted() do
        if lab.shown then labRestore()
        elseif not prepareLab() then break
        elseif labWanted() then labShow() end
    end
    lab.working=false
end
function lab.tick(eye)
    if not lab.shown or lab.working or ending then return end
    if not lab.stowing and lab.cursor and lab.cursor<=#lab.hidden and resting() then task.spawn(labStow) end
    for _,desk in lab.desks do
        local away=Light.far((desk.at-eye).Magnitude,desk.away,DESK_NEAR)
        if desk.away~=away then setDesk(desk,away) end
    end
end
