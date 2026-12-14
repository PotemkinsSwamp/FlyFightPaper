"""Adapt the current client for the two-room preview only."""

def connect(base,trial,module,replace):
    win=module('WinnersCutscene')
    replace(win,'local desks = {}\n\tfor i, name in Rounds.winner_desks do desks[i] = room and room:FindFirstChild(name) end','''local desks = {}
    local lab=workspace:GetAttribute("ActiveMap")=="Lab"
    if lab and room then
        -- One existing 420 stud worktop. Use its real surface and front edge.
        local west=room:FindFirstChild("NeutralDesk1")
        local benches=room:FindFirstChild("Outer workstations")
        for _,part in benches and benches:GetChildren() or {} do
            if west and part.Name=="Worktop" and (part.Position-west.Position).Magnitude<24 then
                desks={part,part,part}
                break
            end
        end
    else
        for i,name in Rounds.winner_desks do desks[i]=room and room:FindFirstChild(name) end
    end''')
    replace(win,'local row = flat(desks[3].Position - desks[2].Position).Unit','local row = if lab then -Vector3.zAxis else flat(desks[3].Position - desks[2].Position).Unit')
    replace(win,'for place = 2, 3 do\n\t\tlocal desk = desks[place]','for place = 2, (lab and 1 or 3) do\n\t\tlocal desk = desks[place]')
    replace(win,'spots[place] = Vector3.new(desk.Position.X, deskTop, desk.Position.Z) + back * desk.Size.Z * (place == 1 and FIRST_FORWARD or SIDE_FORWARD)',
        '''local center=Vector3.new(desk.Position.X,deskTop,desk.Position.Z)
        if lab then
            local lane=if place==1 then 0 elseif place==2 then -1 else 1
            spots[place]=center+right*lane*(desk.Size.Z/2-48)+back*(place==1 and 74 or 4)
        else
            spots[place]=center+back*desk.Size.Z*(place==1 and FIRST_FORWARD or SIDE_FORWARD)
        end''')
    # The top green book still opens on impact. Keep the shop preview and
    # Classroom City on the original stacks.
    replace(win,'local BOOK_WIDE = 0.56','''local LAB_STACKS = {{1,7,3,8},{5,6,4},{8,5}}
local BOOK_WIDE = 0.56''')
    replace(win,'for i, id in STACKS[place] do','''local piles = if not Cutscene.tv.state and workspace:GetAttribute("ActiveMap")=="Lab" then LAB_STACKS else STACKS
    for i, id in piles[place] do''')
    # The front stack is closer than the other two. Fit the actual winner
    # envelopes to the lens before the glide, then hold still through lift.
    replace(win,'function Cutscene.play(winners, onStage, seed)','''local function labLens(room, winners, spots, middle, back, height, widthFit)
    local pitch=math.rad(9)
    -- Leave the lower 18% for the pilot cards and 10% above the highest pose.
    local lens=math.tan(math.rad(SHOT_FOV/2))
    local down=math.tan(pitch+math.atan(.64*lens))
    local up=math.tan(math.atan(.80*lens)-pitch)
    local front=(spots[1]-middle):Dot(back)+BOOK_WIDE*height/2
    local distance=math.max(widthFit,4.32*height)
    local books=Root.Assets:FindFirstChild("WinnerBooks")
    for place,spot in spots do
        local row=winners[place]
        local feet,crown,forward=.60*height,.54*height,.30*height
        for _,actor in room:GetChildren() do
            if row and actor:IsA("Model") and actor:GetAttribute("PilotId")==row.actorId then
                local root=actor:FindFirstChild("HumanoidRootPart")
                local hum=actor:FindFirstChildOfClass("Humanoid")
                if not root or not hum then break end
                local leg=actor:FindFirstChild("Left Leg")
                feet=math.max(feet,root.Size.Y/2+(leg and leg.Size.Y or hum.HipHeight))
                -- Measure the visible outfit relative to the hips. A seated
                -- avatar's total height misses the length of the legs.
                for _,part in actor:GetDescendants() do
                    if part:IsA("BasePart") and part.Transparency<1 and part.Name~="Collision" then
                        local cf=part.CFrame
                        local half=part.Size/2
                        local ext=math.abs(cf.RightVector.Y)*half.X+math.abs(cf.UpVector.Y)*half.Y+math.abs(cf.LookVector.Y)*half.Z
                        crown=math.max(crown,part.Position.Y-root.Position.Y+ext)
                        if part.Position.Y>root.Position.Y then
                            forward=math.max(forward,math.abs(root.CFrame:PointToObjectSpace(part.Position).Z)+half.Magnitude)
                        end
                    end
                end
                break
            end
        end
        local rise=0
        for _,id in LAB_STACKS[place] do
            local book=books and books:FindFirstChild("Book"..id)
            if book then rise+=book:GetAttribute("Thick")*BOOK_WIDE*height/10 end
        end
        local high=rise+feet+crown+.14*height
        if place==1 and Cutscene.emoteName(1)=="Magician" then
            -- World-space lift plus the pose's own rise on the scaled rig.
            high+=MAGIC.lift*height+.42*feet
        end
        local nearest=(spot-middle):Dot(back)+forward
        distance=math.max(distance,(high+front*down+nearest*up)/(up+down))
    end
    return distance,-pitch,(distance-front)*down
end

function Cutscene.play(winners, onStage, seed)''')
    replace(win,'local eye = Vector3.new(middle.X, deskTop + GROUP_EYE * height,','''local eyeAbove=GROUP_EYE*height
    if lab then groupDistance,tilt,eyeAbove=labLens(room,winners,spots,middle,back,height,(across+SIDE_ROOM*height)/aspect/tanHalf) end
    local eye = Vector3.new(middle.X, deskTop + eyeAbove,''')
    replace(win,'local drift = group + group.LookVector * groupDistance * PUSH_IN','local drift = if lab then group else group + group.LookVector * groupDistance * PUSH_IN')
    replace(win,'local onDesk = desk.Size.Z / 2','local onDesk = (lab and desk.Size.X or desk.Size.Z) / 2')
    replace(win,'(desk.Position - spots[place]):Dot(back) + desk.Size.Z / 2','(desk.Position - spots[place]):Dot(back) + (lab and desk.Size.X or desk.Size.Z) / 2')
    replace(win,'1 - (1 - POOL_CLEAR) * level','1 - (1 - (workspace:GetAttribute("ActiveMap")=="Lab" and .91 or POOL_CLEAR)) * level')
    replace(win,'local wide = CONE_WIDE * height * copy.big','local wide = (lab and .90 or CONE_WIDE) * height * copy.big')
    replace(win,'1 - (1 - CURTAIN_CLEAR) *','1 - (1 - (lab and .31 or CURTAIN_CLEAR)) *')
    replace(win,'local rule = shotRule(item)','''local rule = shotRule(item)
    if workspace:GetAttribute("ActiveMap")=="Lab" and item:IsA("BasePart") and item:IsDescendantOf(workspace.Arena) then
        local p=item.Position
        if p.X < -1180 and math.abs(p.Z)<235 and item.Name~="landing-ring" then return end
    end''')
    replace(win,'if i % 400 == 0 then RunService.Heartbeat:Wait() end','if i % (lab and 2600 or 400) == 0 then RunService.Heartbeat:Wait() end')
    replace(win,'local chair = room:FindFirstChild("Chair" .. desk.Name:sub(5))','local chair = not lab and room:FindFirstChild("Chair" .. desk.Name:sub(5))')

    # Lab scoring starts at the lower face. Projecting the ring onto the
    # classroom floor would hide both the active and preview outlines in ice.
    control=module('ControlZone')
    replace(control,'local floating = c[2] - zone.half_height > FLOATING_ABOVE',
        'local floating = workspace:GetAttribute("ActiveMap")=="Lab" or c[2] - zone.half_height > FLOATING_ABOVE')
    replace(control,'local index, nextIndex, holder, moveAt, heardAt, drawnAt = nil, nil, false, 0, 0, 0',
        '''local index, nextIndex, holder, moveAt, heardAt, drawnAt = nil, nil, false, 0, 0, 0
    workspace:GetAttributeChangedSignal("ActiveMap"):Connect(function()
        index,nextIndex,drawnAt=nil,nil,0
        state.zone,state.nextZone,folder.Parent=nil,nil,nil
    end)''')
    pickups=module('SpeedPickups')
    replace(pickups,'bolt.CastShadow = false','''bolt.CastShadow = false
    -- The larger openings need a legible pickup from the preceding gate.
    if marker:GetAttribute("FlightLane") then
        bolt.Size *= if marker.Position.Y>540 then 1.9 else 1.35
    end''')
    # On a wide monitor the classroom's "one third per card" rule puts the
    # outer cards far from their books. Project onto the stack and keep a gap.
    start='plate.frame.Position = UDim2.fromOffset(math.clamp(at.X,'
    a=win.text.index(start)
    b=win.text.index('\n',win.text.index('screen.Y - PLATE_H',a))
    original=win.text[a:b]
    replace(win,original,'''if lab then
                    local x=camera:WorldToViewportPoint(spots[place]).X
                    local gap=math.min(screen.X/3,PLATE_W*fit*1.105+6)
                    local mid=screen.X/2
                    if place==2 then x=math.min(x,mid-gap)
                    elseif place==3 then x=math.max(x,mid+gap)
                    else x=mid end
                    plate.frame.Position=UDim2.fromOffset(math.clamp(x,half,screen.X-half),
                        math.min(at.Y+6,screen.Y-PLATE_H*plate.scale.Scale-8))
                else
                    '''+original+'''
                end''')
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
