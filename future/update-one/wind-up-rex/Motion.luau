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

local function pivots(parts,placed)
    local body=placed.body
    local unit=body[2].Z/479
    local origin=body[1].Position-Vector3.new(0,26.5,239.5)*unit
    local function joint(name,station,height)
        local pivot=CFrame.new(origin+Vector3.new(0,height,station)*unit)
        local rest=placed[name][1]
        return {weld=parts[name]:FindFirstChildOfClass("Weld"),pivot=pivot,offset=pivot:ToObjectSpace(rest),rest=rest}
    end
    return joint("jaw",132,-10),joint("key",262,37)
end

function Rex.attach(model,parts,placed)
    local jaw,key=pivots(parts,placed)
    if jaw.weld and key.weld then
        worn[model]={jaw=jaw,key=key,seen=0}
    end
end

-- Take up the spring in three increasingly quick turns. Let the catch
-- settle against the stop, then leave a quarter second of stillness.
local WIND, RELEASE = 2.25, 2.50
local function wind(t)
    if t<.85 then return ease(t/.85) end
    if t<1.56 then return 1+ease((t-.85)/.71) end
    if t<2.16 then return 2+1.027*ease((t-1.56)/.60) end
    return 3+.027*(1-ease((t-2.16)/.09))
end

-- Five bites in each 1.5 s burst. Pull down, hold under tension, snap
-- through 24 degrees in 40 ms, dwell at contact, then release the spring.
local function snap(t)
    local beat=t%1.5
    if beat>=1.25 then return 0 end
    local x=beat%.25
    if x<.077 then return 18*ease(x/.077) end
    if x<.111 then return 18 end
    if x<.151 then return 18-24*ease((x-.111)/.04) end
    if x<.211 then return -6 end
    return -6+6*ease((x-.211)/.039)
end

local function pose(jaw,key,t,remaining)
    if t<WIND then
        return jaw.rest,key.pivot*CFrame.Angles(0,wind(t)*math.pi*2,0)*key.offset
    end
    local bite=if t<RELEASE then 0 else snap(t-RELEASE)
    return jaw.pivot*CFrame.Angles(-math.rad(bite*ease(remaining/.08)),0,0)*jaw.offset,key.rest
end

function Rex.preview(parts,placed)
    local jaw,key=pivots(parts,placed)
    return function(t)
        local age=t%11
        parts.jaw.CFrame,parts.key.CFrame=pose(jaw,key,age,10-age)
    end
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
                -- A follow-up extends the current run without winding over a bite.
                if not s.started or signal>=s.untilTime then s.started=signal end
                s.untilTime=signal+10
            end
        end
        if not s.started then continue end
        if now>=s.untilTime then stop(s) continue end
        local t=math.max(0,now-s.started)
        s.jaw.weld.C0,s.key.weld.C0=pose(s.jaw,s.key,t,s.untilTime-now)
    end
end
return Rex
