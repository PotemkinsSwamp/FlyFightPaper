-- Position checks use the age of the position, not a later heartbeat that
-- saw the same position again. No extra budget for velocity, turns or lift.
local Window={}
function Window.launch(p)
    p.seenPos,p.seenAt=p.body.Position,p.launchAt
    p.motionAt,p.blink,p.corrections=p.launchAt,nil,0
end
function Window.elapsed(p,now)
    local dt=now-p.checkAt
    local stale=math.clamp(p.checkAt-(p.motionAt or p.checkAt),0,.25)
    return dt+stale
end
function Window.checked(p,now,valid)
    p.motionAt=if valid then p.seenAt or now else now
    if not valid then
        local m=p.model
        m:SetAttribute("TrialPullbacks",(m:GetAttribute("TrialPullbacks") or 0)+1)
        m:SetAttribute("TrialPullbackAt",now-p.launchAt)
    end
end
return Window
