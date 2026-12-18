-- Shared client budget. Hold one renderer per equipped effect, never one per pilot or skin.
local Effects={}
local players=game:GetService("Players")
local me=players.LocalPlayer
local myId=tostring(me.UserId)
local live,slots,pending={},{},{}
local maxIdle=244
local idle,prepared,released=0,0,0
local nextScan=0
local factories={}

local function newPool()
    local lists={}
    local props={}
    function props.take(kind,template,group,class)
        local bucket=lists[kind]
        local p=bucket and table.remove(bucket)
        if p then
            idle-=1
        else
            p=template and template:Clone() or Instance.new(class or "Part")
            p.Name=kind
            p.Anchored,p.CanCollide,p.CanTouch,p.CanQuery,p.CastShadow=true,false,false,false,false
        end
        p.Transparency=0
        p.Parent=group
        return p
    end
    function props.put(p)
        local bucket=lists[p.Name]
        if not bucket then bucket={} lists[p.Name]=bucket end
        if idle>=maxIdle or #bucket>=72 then p:Destroy() return end
        p.Parent=nil
        table.insert(bucket,p)
        idle+=1
    end
    function props.release()
        for _,list in lists do
            for _,part in list do part:Destroy() idle-=1 end
        end
        table.clear(lists)
    end
    return props
end

-- Factories define motion and materials only. Called after joining, or on a late fold.
-- Mint and Crystallized sample the same measured hull. Decode only
-- when a participating effect is actually requested.
local spans,roofs
local function aircraftProfiles()
    if not spans then
        local json=game:GetService("HttpService")
        spans=json:JSONDecode([==[MINT_WIDTHS]==])
        roofs=json:JSONDecode([==[MINT_HEIGHTS]==])
    end
    return spans,roofs
end

-- REGISTER_EFFECTS

local function acquire(id,now)
    local e=live[id]
    if not e then
        local props=newPool()
        e={props=props,renderer=factories[id](props),count=0}
        live[id]=e
        prepared+=1
        e.renderer.prepare()
    end
    e.used=now
    return e
end

local function forget(model,s)
    slots[model]=nil
    s.entry.count-=1
    if model.Parent then model:SetAttribute("FoldVisualDone",true) end
end

-- Reserve priority for the local view, then the local pilot's outgoing folds.
-- Any client can render one detailed effect and two smaller ones at a time.
local function admit(request)
    local model,mine,scored=request.model,request.mine,request.scored
    local distance,priority=request.distance,request.priority
    local low=Root:GetAttribute("Quality")=="Low"
    local detailed=not low and (mine or scored or distance<=90)
    local count,weakest,full=0,nil,nil
    for _,s in slots do
        count+=1
        if s.full then full=s end
        if not weakest or s.priority<weakest.priority then weakest=s end
    end
    local victim
    if detailed and full then
        if (mine or scored) and priority>full.priority then victim=full
        else detailed=false end
    end
    if not victim and count>=(low and 2 or 3) then
        if priority<=weakest.priority or (not mine and not scored) then return nil end
        victim=weakest
    end
    if victim then
        victim.entry.renderer.finish(victim.model,victim.state)
        forget(victim.model,victim)
    end
    return {model=model,full=detailed,priority=priority}
end

function Effects.play(model,cf)
    local id=model:GetAttribute("FoldFinish")
    if not factories[id] then return false end
    local mine=model.Name==myId
    if not mine and me:GetAttribute("InMatch")~=true then return true end
    if slots[model] then return true end
    local scored=model:GetAttribute("FoldOwner")==myId
    local camera=workspace.CurrentCamera
    local distance=camera and (cf.Position-camera.CFrame.Position).Magnitude or 0
    if not mine and distance>=460 then return true end
    -- One frame of requests, no copied plane or prop until priority is settled.
    local priority=if mine then 2000 elseif scored then 1000-distance else 460-distance
    table.insert(pending,{id=id,model=model,cf=cf,mine=mine,scored=scored,distance=distance,priority=priority})
    return true
end

local function show(request)
    local model,cf=request.model,request.cf
    if not model.Parent or slots[model] then return end
    local s=admit(request)
    if not s then
        -- A background hit can still use the standard shared paper emitter.
        if shreds then
            shreds.WorldPosition=cf.Position
            shreds.Shreds:Emit(5)
        end
        return
    end
    local e=acquire(request.id,os.clock())
    s.entry=e
    slots[model]=s
    e.count+=1
    remains[model]=cf.Position
    -- A costume needs the actual victim even in the reduced presentation.
    local copy=if s.full or model.Name==myId or e.renderer.needsPlane then pieces(model,e.renderer.keep) else {}
    s.state=e.renderer.start(model,cf,copy,folder,not s.full)
end

function Deaths.foldKick(model)
    local slot=slots[model]
    return slot and slot.state and slot.state.kick or 0
end

function Effects.inspect()
    local n,active,full=0,0,0
    for _ in live do n+=1 end
    for _,s in slots do active+=1 if s.full then full+=1 end end
    return {loaded=n,active=active,full=full,pooled=idle,starts=prepared,releases=released}
end

-- Reconcile after a brief respawn grace. No listeners per possible cosmetic.
function Effects.scan(planes,joined,now)
    local plush=false
    if joined then
        for _,model in planes:GetChildren() do
            local id=model:GetAttribute("FoldEquipped")
            if factories[id] then acquire(id,now) end
            if model:GetAttribute("Skin")=="toybox_cursed_plush" then plush=true end
        end
    end
    for id,e in live do
        if e.count==0 and (not joined or now-e.used>=3) then
            e.renderer.release()
            e.props.release()
            live[id]=nil
            released+=1
        elseif e.renderer.usesCotton then plush=true
        elseif joined and e.renderer.refreshLocal then
            e.renderer.refreshLocal(planes:FindFirstChild(myId))
        end
    end
    Deaths.Stuffing.need(plush)
    if folder and RunService:IsStudio() and workspace:GetAttribute("MeasureFolds") then
        for k,v in Effects.inspect() do folder:SetAttribute("Fx_"..k,v) end
    end
end
function Effects.flush()
    if #pending==0 then return end
    if #pending>1 then table.sort(pending,function(a,b) return a.priority>b.priority end) end
    for _,request in pending do show(request) end
    table.clear(pending)
end
function Effects.step(now)
    for model,s in slots do
        if s.entry.renderer.advance(model,s.state,now) then forget(model,s) end
    end
    Effects.flush()
    if now>=nextScan then
        nextScan=now+.3
        Effects.scan(workspace.Planes,me:GetAttribute("InMatch")==true,now)
    end
end
return Effects
