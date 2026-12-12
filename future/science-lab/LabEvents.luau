-- Both sides use the place clock. The server moves only the two colliders.
local Run = game:GetService("RunService")
local client = Run:IsClient()
local Events = {}
local function cradle(arena)
    local rail = arena:WaitForChild("Planet cradle")
    local ends = {}
    for side,label in {[-1]="West ",[1]="East "} do
        local eye = rail:WaitForChild(label.."Eyelet")
        local hinge = rail:WaitForChild("Rail")
        local pivot = CFrame.new(eye.Position.X,hinge.Position.Y,eye.Position.Z)
        local parts,offsets = {},{}
        for _,part in rail:GetChildren() do
            if string.sub(part.Name,1,#label)==label and (client or part.CanCollide) then
                table.insert(parts,part)
                -- The server may already be swinging the sphere when a player joins.
                local rest = part.CanCollide and CFrame.new(eye.Position.X,eye.Position.Y-29.35,eye.Position.Z) or part.CFrame
                table.insert(offsets,pivot:ToObjectSpace(rest))
            end
        end
        ends[side]={hinge=pivot,parts=parts,offsets=offsets,frames={}}
    end
    local function sweep(t)
        -- At zero the returning ball stops and the opposite ball leaves at
        -- the same speed. The three middle spheres stay in contact.
        local phase = math.sin(t*math.pi/1.48)
        for side,e in ends do
            local angle = side*.74*math.max(0,phase*side)
            if angle~=e.previous then
                e.previous=angle
                local frame=e.hinge*CFrame.Angles(0,0,angle)
                for i,offset in e.offsets do e.frames[i]=frame*offset end
                workspace:BulkMoveTo(e.parts,e.frames,Enum.BulkMoveMode.FireCFrameChanged)
            end
        end
    end
    local signal=client and Run.PreRender or Run.PreSimulation
    signal:Connect(function() sweep(workspace:GetServerTimeNow()) end)
end

function Events.start()
    local arena=workspace:WaitForChild("Arena")
    task.spawn(cradle,arena)
end

return Events
