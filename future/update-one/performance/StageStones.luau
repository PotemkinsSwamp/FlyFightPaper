    -- Stage detached models between draws. Never enable visible effects
    -- before the replicated launch. Late joins still take the immediate path.
    local upcoming=1
    Run.Heartbeat:Connect(function()
        if sleeping or not start or not basalt then return end
        local now=workspace:GetServerTimeNow()
        upcoming=math.max(upcoming,1+math.floor((now-start-WARN)/INTERVAL))
        while upcoming<=#shots do
            local s=shots[upcoming]
            if s.birth>now+.25 then break end
            upcoming+=1
            if s.birth>now and not s.model and not s.done and not s.staged then
                s.staged=prepareStone(s)
                break
            end
        end
    end)
