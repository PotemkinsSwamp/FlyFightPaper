-- Local Studio check. Use the actual clock with synthetic event times.
-- Substitute VisualClock.luau for CLOCK_BODY without its local Run
-- declaration. This test supplies isolated events and never drives Play.
assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio())
local function test(fps,simSteps)
    local Run={PreRender={},PreSimulation={}}
    function Run.PreRender:Connect(f) self.step=f end
    function Run.PreSimulation:Connect(f) self.step=f end
    local function loadClock()
-- CLOCK_BODY
    end
    local clock=loadClock()
    local draws,poses,holds,lamps,elapsed=0,0,0,0,0
    local phased={0,0,0,0}
    local frame=0
    local function tick(dt)
        frame+=1
        Run.PreRender.step(dt)
        for j=1,simSteps do Run.PreSimulation.step(dt/simSteps) end
    end
    local one
    one=clock.render(60,function()
        one:Disconnect()
        clock.render(60,function() draws+=1 end)
    end)
    clock.pose(60,function(dt) poses+=1 elapsed+=dt end,function() holds+=1 end)
    clock.render(20,function() lamps+=1 end)
    for j=1,4 do
        clock.render(60,function()
            if frame>1 and phased[j]==0 then phased[j]=frame end
        end)
    end
    for i=1,fps do tick(1/fps) end
    local target=math.min(fps,60)
    assert(poses==target and holds+poses==fps*simSteps,"repeated pose or missed hold")
    assert(math.abs(draws-target)<=1 and math.abs(lamps-math.min(20,fps))<=1,"rate")
    assert(elapsed>.94 and elapsed<=1.001,"lost animation time")
    if fps==240 then
        assert(phased[1]~=phased[2] and phased[1]~=phased[4],"no phase offset")
    end
    local old=poses
    tick(.3)
    assert(poses==old+1,"catch-up burst")
    return {fps=fps,steps=simSteps,poses=old,lights=lamps-1}
end
return {test(240,1),test(60,1),test(30,4),test(24,5)}
