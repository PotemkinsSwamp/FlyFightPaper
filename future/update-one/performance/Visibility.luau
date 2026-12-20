-- A padded sphere must be wholly outside one frustum plane. Keep both
-- the last drawn and current swept paths outside before skipping a pose.
-- This also handles a snap to a different camera between frames.
local function beyondView(camera,center,radius)
    local viewport=camera.ViewportSize
    if viewport.X<2 or viewport.Y<2 then return false end
    local p=camera.CFrame:PointToObjectSpace(center)
    if p.Z>radius then return true end
    local y=math.tan(math.rad(camera.FieldOfView)*.5)
    local x=y*viewport.X/viewport.Y
    return math.abs(p.X)+p.Z*x>radius*math.sqrt(1+x*x)
        or math.abs(p.Y)+p.Z*y>radius*math.sqrt(1+y*y)
end

local function skipDecorativePose(s,now,frame)
    local camera=workspace.CurrentCamera
    s.pixelsPerStud=math.huge
    if not camera or s.previewSpeed or game:GetService("VRService").VREnabled then s.poseSkipped=nil s.nextBend=nil return false end
    -- Bound just the sampled path, including the older point needed to
    -- interpolate its tail. A tight box avoids paying for the empty space
    -- ahead of the plane when the whole trail is behind the camera.
    local low,high=frame.Position,frame.Position
    for i=#s.history,1,-1 do
        local sample=s.history[i]
        local p=sample.frame.Position
        low,high=low:Min(p),high:Max(p)
        if not s.mythical and sample.time<=now-DURATION then break end
    end
    local center=(low+high)*.5
    local radius=(high-low).Magnitude*.5+38
    if s.otherPilot and camera.ViewportSize.Y>1 then
        local near=(center-camera.CFrame.Position).Magnitude-radius
        if near>150 then
            s.pixelsPerStud=camera.ViewportSize.Y/(2*near*math.tan(math.rad(camera.FieldOfView)*.5))
        end
    end
    local away=beyondView(camera,center,radius)
    -- Distant smoke already has a 20 Hz update interval. Its last visible
    -- pose can be older than the last position of the flying rocks.
    if away and s.lastCenter and beyondView(camera,s.lastCenter,s.lastRadius)
        and (not s.smokeCenter or beyondView(camera,s.smokeCenter,s.smokeRadius)) then
        s.poseSkipped=true
        return true
    end
    if s.poseSkipped or away then
        s.nextBend=nil
        s.poseSkipped=nil
    end
    s.lastCenter,s.lastRadius=center,radius
    if (s.lavaScale or s.kind=='blossom') and ((frame.Position-camera.CFrame.Position).Magnitude<=180
        or now>=(s.nextBend or 0)) then
        s.smokeCenter,s.smokeRadius=center,radius
    end
    return false
end
