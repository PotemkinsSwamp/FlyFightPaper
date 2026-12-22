-- Server only. The clock belongs to the hazard, the record to one round.
local W={}

local function airborne(p)
    return p.player and not p.held and not p.practice and not p.drill and not p.pin
        and not p.player:GetAttribute("DevAll") and p.model:GetAttribute("State")=="FLYING"
end

function W.progress(flight,now,dt,key,start,finish)
    local run=flight.survival
    if flight.safe or not key or not flight.onMilestone then
        flight.survival=nil
        return
    end
    if not run or run.start~=start or run.key~=key then
        run={start=start,key=key,entries={}}
        flight.survival=run
        -- An already running event cannot be joined halfway through.
        if now>=start and now-start<=math.min(.5,dt+.06) then
            for _,p in flight.pilots do
                if airborne(p) then
                    local record=flight.records[p.id]
                    if record then run.entries[p]={record=record,deaths=record.deaths} end
                end
            end
        end
    end
    for p,entry in run.entries do
        if flight.byId[p.id]~=p or flight.records[p.id]~=entry.record or entry.record.deaths~=entry.deaths
            or not airborne(p) then
            -- Eligibility is captured only at the leading edge. Relaunching cannot rejoin this event.
            run.entries[p]=nil
        elseif now>=finish then
            run.entries[p]=nil
            flight.onMilestone(p,key)
        end
    end
end

function W.step(flight,now,dt,root)
    local snow=root:GetAttribute("SnowRound")
    local start,finish
    if snow then
        start,finish=require(root.Trial.Blizzard).window(snow,now)
    elseif workspace.Arena:GetAttribute("LabStart") then
        start,finish=require(root.Shared.LabEvents).window(now)
    end
    if start then
        W.progress(flight,now,dt,snow and "snowSurvived" or "lavaSurvived",start,finish)
    else
        local run=flight.survival
        if run and run.finish and now>=run.finish and now-run.finish<math.min(.5,dt+.06)
            and (run.key=="snowSurvived" and snow or run.key=="lavaSurvived" and workspace.Arena:GetAttribute("LabStart")) then
            W.progress(flight,now,dt,run.key,run.start,run.finish)
        end
        flight.survival=nil
    end
    if flight.survival then flight.survival.finish=finish end
end
return W
