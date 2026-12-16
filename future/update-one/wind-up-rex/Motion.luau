-- Only real, server-recorded chains are replicated. A solo preview never touches scoring.
local Rex = {}
local worn = {}
-- A single material is shared between all three parts, previews and pilots.
-- Offline Studio uses local images. Keep the base print if the image budget is full.
local template,images,loading,failed
function Rex.finish(part)
    if failed then return end
    while loading do task.wait() end
    if not template and not failed then
        loading=true
        images={}
        local ok,result=pcall(function()
            local maps={}
            for key,file in {ColorMap="Tin",MetalnessMap="Metal",RoughnessMap="Gloss",NormalMap="Relief"} do
                local uri="rbxasset://textures/firstfold_vault_paper/WindUpRex/Enamel/"..file..".png"
                local img=assert(AssetService:CreateEditableImageAsync(Content.fromUri(uri)),file)
                images[key]=img
                maps[key]=Content.fromObject(img)
            end
            return assert(AssetService:CreateSurfaceAppearanceAsync(maps))
        end)
        if ok then
            template=result
        else
            failed=true
            for _,image in images do image:Destroy() end
            warn("Wind-Up Rex material fallback",result)
        end
        loading=false
    end
    if template then template:Clone().Parent=part end
end
local function ease(x)
    x=math.clamp(x,0,1)
    return x*x*(3-2*x)
end

function Rex.clear(model)
    worn[model]=nil
end

function Rex.attach(model,parts,placed)
    local body=placed.body
    local unit=body[2].Z/479
    local origin=body[1].Position-Vector3.new(0,26.5,239.5)*unit
    local function joint(name,station,height)
        local pivot=CFrame.new(origin+Vector3.new(0,height,station)*unit)
        local rest=placed[name][1]
        return {weld=parts[name]:FindFirstChildOfClass("Weld"),pivot=pivot,offset=pivot:ToObjectSpace(rest),rest=rest}
    end
    local jaw,key=joint("jaw",132,-10),joint("key",262,37)
    if jaw.weld and key.weld then
        worn[model]={jaw=jaw,key=key,seen=0}
    end
end

-- Round the finish to a symmetric pose. Preserve phase if another combo
-- arrives while the key is coasting into that pose.
local function rotation(s,now)
    local turns=s.base+.30*math.max(0,now-s.epoch)
    local left=s.untilTime-now
    if left<1 then
        local finish=math.round(2*(s.base+.3*(s.untilTime-s.epoch)))/2
        turns+=(finish-turns)*ease(1-left)
    end
    return turns
end

local function stop(s)
    if s.started then
        s.key.weld.C0=s.key.rest
        s.jaw.weld.C0=s.jaw.rest
        s.started=nil
    end
end

function Rex.step()
    if not next(worn) then return end
    local now=workspace:GetServerTimeNow()
    for model,s in worn do
        if not (model.Parent and s.jaw.weld.Parent and s.key.weld.Parent) then
            worn[model]=nil
            continue
        end
        local signal=math.max(model:GetAttribute("RexCombo") or 0,model:GetAttribute("RexPreview") or 0)
        local state=model:GetAttribute("State")
        if state=="DESTROYED" or state=="LANDING" or state=="TAKEOFF" then
            s.seen=signal
            stop(s)
            continue
        end
        if signal>s.seen then
            s.seen=signal
            if now-signal<10 then
                if not s.started or signal>=s.untilTime then
                    s.started=signal
                    s.base=0
                else
                    s.base=rotation(s,signal)
                end
                s.epoch=signal
                s.untilTime=signal+10
            end
        end
        if not s.started then continue end
        if now>=s.untilTime then stop(s) continue end
        local t=math.max(0,now-s.started)
        local turns=rotation(s,now)
        local left=s.untilTime-now
        s.key.weld.C0=s.key.pivot*CFrame.Angles(0,turns*math.pi*2,0)*s.key.offset
        -- 0.4 s take-up, then three quick bites every 1.6 s. The last burst
        -- ends at rest. Only the lower rail and its four pairs of teeth move.
        local beat=(t-.4)%1.6
        local bite=0
        if t>=.4 and beat<1.05 then
            local x=(beat%.35)/.35
            -- Hold both extremes long enough to read between slower frames.
            bite=10*ease(x/.24)-16*ease((x-.41)/.18)+6*ease((x-.87)/.13)
        end
        s.jaw.weld.C0=s.jaw.pivot*CFrame.Angles(-math.rad(bite*ease(left/.2)),0,0)*s.jaw.offset
    end
end
return Rex
