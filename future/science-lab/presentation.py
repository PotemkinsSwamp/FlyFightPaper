"""Adapt the current client for the two-room preview only."""
from math import pi
from parts import Parts, yaw

def platform(trial):
    # Temporary science fair riser over the west demo bench. Local -Z is out
    # toward the camera. The three work surfaces carry the existing book stacks.
    m=Parts(trial)
    m.arena.find('Properties/string[@name="Name"]').text='LabAwards'
    def block(name,x,y,z,w,h,d,col):
        m.part(name,(-1315+z,y,-x),(w,h,d),col,yaw(pi/2),solid=False)
    block('Bench',0,184,0,866,16,236,'91582E')
    block('Maple edge',0,195,0,874,6,242,'F0BA70')
    for x in (-400,400):
        for z in (-94,94): block('Apron',x,96,z,34,176,32,'794630')
    for place,x,tint in [(1,0,'F7B626'),(2,-286,'74BCD8'),(3,286,'EE7851')]:
        h=72
        block('Box',x,198+h/2,0,278,h,220,'C4894B')
        block('Face',x,234,111,268,57,3,tint)
        block('Slot'+str(place),x,274,0,281,8,225,'263746')
        block('Edging',x,266,111,279,6,5,'FDE1AE')
        for sign in (-1,1):
            block('Fold',x+sign*130,234,113,5,57,2,'FFF3D5')
            block('Tab',x+sign*104,233,114,22,28,3,'FFE4A3')
            block('Crease',x+sign*104,233,116,12,4,1,'C68834')

def connect(base,trial,module,replace):
    platform(trial)
    win=module('WinnersCutscene')
    replace(win,'local desks = {}\n\tfor i, name in Rounds.winner_desks do desks[i] = room and room:FindFirstChild(name) end','''local desks = {}
    local lab=workspace:GetAttribute("ActiveMap")=="Lab"
    local riser=lab and Root.Trial.LabAwards:Clone()
    for i, name in Rounds.winner_desks do
        desks[i]=if lab then riser["Slot"..i] else room and room:FindFirstChild(name)
    end''')
    replace(win,'local tilt = -math.rad(GROUP_TILT)','local tilt = -math.rad(lab and 12 or GROUP_TILT)')
    replace(win,'deskTop + GROUP_EYE * height','deskTop + (lab and 1.49 or GROUP_EYE) * height')
    replace(win,'for place = 2, 3 do\n\t\tlocal desk = desks[place]','for place = 2, (lab and 1 or 3) do\n\t\tlocal desk = desks[place]')
    replace(win,'local function clearShot()\n\t\tstate.added', '''local function clearShot()
        if riser then riser.Parent=state.set end
        state.added''')
    replace(win,'local rule = shotRule(item)','''local rule = shotRule(item)
    if workspace:GetAttribute("ActiveMap")=="Lab" and item:IsA("BasePart") and item:IsDescendantOf(workspace.Arena) then
        -- Clear the entire sightline, including partial sets and the hanging mobile.
        local p=item.Position
        if p.X> -1525 and p.X<350 and math.abs(p.Z)<710 and p.Y>120 then rule="always" end
    end''')
    replace(win,'if i % 400 == 0 then RunService.Heartbeat:Wait() end','if i % (lab and 2600 or 400) == 0 then RunService.Heartbeat:Wait() end')
    replace(win,'local chair = room:FindFirstChild("Chair" .. desk.Name:sub(5))','local chair = not lab and room:FindFirstChild("Chair" .. desk.Name:sub(5))')
    camera=module('ChaseCamera')
    replace(camera,'local position, look, up','local position, look, up\n local tracked,life,arm')
    replace(camera,'if not body then airstream(camera, dt, 0); return end','''if not body then tracked=nil airstream(camera,dt,0) return end
        if tracked~=plane or life~=plane:GetAttribute("Life") then
            tracked,life=plane,plane:GetAttribute("Life")
            position,look,up,arm=nil,nil,nil,nil
        end''')
    replace(camera,'local final = hit and focus + offset.Unit * math.max(2, hit.Distance - 0.5) or position',
            '''-- Pull in immediately for solid cover. Extend smoothly through gaps between ribs.
        local length=offset.Magnitude
        local limit=if hit then math.clamp(hit.Distance-.5,math.min(2,length),length) else length
        arm=if arm and arm<limit then math.min(limit,arm+math.min(dt,.05)*54) else limit
        local final=if length>.1 then focus+offset.Unit*arm else position''')
    # The first classroom can now enter after RoomLook has started. Its floor
    # shadows and duct dressing belong only to that map. Lighting is shared.
    look=module('RoomLook')
    replace(look,'ceilingAndDucts()\n\tfootShadows(holder)','''local dressed=false
    local function dress()
        if dressed or not workspace.Arena:FindFirstChild("Ducts") then return end
        dressed=true
        ceilingAndDucts()
        footShadows(holder)
    end
    dress()''')
    replace(look,'player:GetAttributeChangedSignal("InMatch"):Connect(update)','''workspace:GetAttributeChangedSignal("ActiveMap"):Connect(function()
        task.defer(function()
            if workspace:GetAttribute("ActiveMap")=="Town" then
                workspace.Arena:WaitForChild("Ducts",8)
                dress()
            end
            update()
        end)
    end)
    player:GetAttributeChangedSignal("InMatch"):Connect(update)''')
    replace(look,'for _, thing in shown do thing.Enabled = on end','for _, thing in shown do thing.Enabled = on and (not thing:IsA("Beam") or workspace:GetAttribute("ActiveMap")=="Town") end')
