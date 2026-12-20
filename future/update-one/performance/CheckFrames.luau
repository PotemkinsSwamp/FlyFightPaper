-- Read-only, run from the local ThreeMaps client during an eruption.
-- No camera changes, quality changes or stacked measurements.
local rs=game:GetService("RunService")
local stats=game:GetService("Stats")
assert(rs:IsStudio() and game.PlaceId==0 and rs:IsClient())
local ui=game:GetService("UserInputService")
local sample={rows={},state="waiting"}
assert(not _G.labFrameCheck or _G.labFrameCheck.done)
_G.labFrameCheck=sample
local stop=0
local conn=ui.WindowFocusReleased:Connect(function() stop+=1 end)
local function count()
    local n=0
    for _,item in workspace:GetChildren() do
        if item.Name=="Flying clinker" then n+=1 end
    end
    return n
end
local function run()
    local untilTime=os.clock()+150
    while os.clock()<untilTime do
        local n=count()
        if n>=110 then break end
        task.wait(.3)
    end
    if count()<110 then sample.state="no eruption" return end
    local frames,dtOver20,dtOver33={},0,0
    local draws,cpu,gpu=0,0,0
    local initialStop=stop
    local start=os.clock()
    local t=start
    sample.state="sampling"
    repeat
        local dt=rs.RenderStepped:Wait()*1000
        if stop~=initialStop then sample.state="focus lost" return end
        table.insert(frames,dt)
        if dt>20 then dtOver20+=1 end
        if dt>100/3 then dtOver33+=1 end
        draws+=stats.SceneDrawcallCount
        cpu+=stats.RenderCPUFrameTime*1000
        gpu+=stats.RenderGPUFrameTime*1000
        local now=os.clock()
        if now-t>=3 then
            local rocks=count()
            table.insert(sample.rows,{rocks,#frames,now-start})
            if rocks<110 then break end
            t=now
        end
    until os.clock()-start>=40
    local duration=os.clock()-start
    table.sort(frames)
    local n=#frames
    sample.timing={fps=n/duration,seconds=duration,n=n,p95=frames[math.ceil(.95*n)],
        p99=frames[math.ceil(.99*n)],over20=dtOver20,over33=dtOver33,
        draws=draws/n,cpu=cpu/n,gpu=gpu/n}
    sample.state=if frames[math.ceil(n*.5)]>63 then "check window focus" else "complete"
end
task.spawn(function()
    local ok,err=pcall(run)
    conn:Disconnect()
    if not ok then sample.state=tostring(err) end
    sample.done=true
end)
return sample.state
