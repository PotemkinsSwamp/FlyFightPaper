-- Client-only room animation. Every displayed frame opens one pose
-- window. Physics can tick repeatedly between displays, but only the
-- animator's overwritten joints need to be reapplied during those ticks.
local Run = game:GetService("RunService")
local Clock = {}
local render, poses = {}, {}
local display = 0
local function register(list, hz, draw, hold)
    local period = 1 / hz
    local job = {
        Connected = true, draw = draw, hold = hold, period = period,
        elapsed = 0, debt = 0, phase = period * ((#list % 4) / 4), first = true,
    }
    function job:Disconnect()
        self.Connected = false
        self.draw, self.hold = nil, nil
    end
    table.insert(list, job)
    return job
end

function Clock.render(hz, draw)
    return register(render, hz, draw)
end

function Clock.pose(hz, draw, hold)
    return register(poses, hz, draw, hold)
end

local function call(job, callback, dt)
    local ok, err = pcall(callback, dt)
    if not ok and not job.reported then
        job.reported = true
        warn("VisualClock: " .. tostring(err))
    end
end

local function tickList(list, dt, canDraw)
    -- Keep connection order, including when an effect retires itself.
    local compact = false
    for i=1,#list do
        local job = list[i]
        if job.Connected then
            job.elapsed += dt
            job.debt += dt
            if canDraw and (job.first or job.debt + .0001 >= job.period) then
                -- A hitch gets one current pose, never a burst of stale poses.
                local elapsed = job.elapsed
                job.elapsed = 0
                job.debt = if job.first or job.debt >= job.period * 2 then job.phase
                    else math.max(0, job.debt - job.period)
                job.first = false
                call(job, job.draw, elapsed)
            elseif job.hold then
                call(job, job.hold, dt)
            end
        else
            compact = true
        end
    end
    if compact then
        for i=#list,1,-1 do
            if not list[i].Connected then table.remove(list,i) end
        end
    end
end

local posed = -1
Run.PreRender:Connect(function(dt)
    display += 1
    tickList(render, dt, true)
end)
Run.PreSimulation:Connect(function(dt)
    local current = display
    tickList(poses, dt, current ~= posed)
    posed = current
end)

return Clock
