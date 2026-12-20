-- All moving parts here are client-only, anchored and cast no shadows.
-- Keep visual placement separate from the shot's real position and audio.
local moving, poses = {}, {}
local eye, horizontal, vertical, xPad, yPad
local vr = game:GetService("VRService")
function FireShot.beginFrame()
    table.clear(moving)
    table.clear(poses)
    local camera = workspace.CurrentCamera
    eye = nil
    if not camera or vr.VREnabled then return end
    local size = camera.ViewportSize
    if size.Y < 2 or size.X < 2 then return end
    eye = camera.CFrame
    vertical = math.tan(math.rad(camera.FieldOfView) * .5)
    horizontal = vertical * size.X / size.Y
    xPad = math.sqrt(1 + horizontal * horizontal)
    yPad = math.sqrt(1 + vertical * vertical)
end

local function hidden(point, radius)
    if not eye then return false end
    local p = eye:PointToObjectSpace(point)
    return p.Z > radius
        or math.abs(p.X) + p.Z * horizontal > radius * xPad
        or math.abs(p.Y) + p.Z * vertical > radius * yPad
end

local function place(part, pose)
    local index = #moving + 1
    moving[index], poses[index] = part, pose
end

function FireShot.flush()
    if #moving > 0 then
        workspace:BulkMoveTo(moving, poses, Enum.BulkMoveMode.FireCFrameChanged)
        table.clear(moving)
        table.clear(poses)
    end
end

local function park(fire)
    if fire.parked then return end
    fire.parked = true
    place(fire.core, FAR)
    if fire.shell then place(fire.shell, FAR) end
    for _, part in fire.tail do place(part, FAR) end
end

-- A single emitter used twice before the frame draws collapses both flecks
-- onto the last position. Reserve one per simultaneous use *and* color.
-- Moving a source does not drag particles already in flight.
local speckFrame = 0
local nextTrim = 0
local function nextSlot(look, color)
    local lane = look.specks[color]
    if not lane then
        lane = { slots = {}, used = 0, peak = 0 }
        look.specks[color] = lane
    end
    if lane.frame ~= speckFrame then
        lane.frame = speckFrame
        lane.used = 0
    end
    lane.used += 1
    if lane.used > lane.peak then lane.peak = lane.used end
    return lane.slots, lane.used
end

local function frameStart(now)
    speckFrame += 1
    if now < nextTrim then return end
    nextTrim = now + 8
    for _, look in LOOKS do
        for _, lane in look.specks do
            -- Retain the last two windows of demand. All particles from
            -- older slots have expired before their attachments can retire.
            local keep = math.max(lane.peak, lane.previous or 0, 2)
            for i = #lane.slots, keep + 1, -1 do
                lane.slots[i]:Destroy()
                lane.slots[i] = nil
            end
            lane.previous, lane.peak = lane.peak, 0
        end
    end
end
