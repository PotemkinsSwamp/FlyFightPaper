"""Adapt the current client for the two-room preview only."""

def lab_entrance(win,replace):
    # Index lab pieces during the existing pre-shot scan. Most decorative
    # pieces have CanQuery off. Reuse the town's oriented box test at the
    # desk spots, not the scaled copies that travel beside the camera.
    replace(win,'local function hideForShot(state, item)',"""local function labBlocker(state, part)
    if part.Transparency >= .95 or not part:IsDescendantOf(workspace.Arena) then return end
    local cf, size = part.CFrame, part.Size
    local pos = cf.Position
    local cell = (pos / 128):Floor()
    local b = state.labCells[cell]
    if not b then
        b = { parts = {}, low = pos, high = pos }
        state.labCells[cell] = b
        table.insert(state.blockers, b)
    end
    local half = (cf.XVector:Abs() * size.X + cf.YVector:Abs() * size.Y + cf.ZVector:Abs() * size.Z) * .5
    b.low, b.high = b.low:Min(pos - half), b.high:Max(pos + half)
    table.insert(b.parts, part)
end

local function hideForShot(state, item)
    if state.labCells and item:IsA("BasePart") then labBlocker(state, item) end""")
    replace(win,'local function clearShot()',"""local function clearShot()
        if lab then state.labCells, state.blockers = {}, {} end""")
    replace(win,'if part.LocalTransparencyModifier < 0.5 and lineHits(eye, point, part.CFrame, part.Size) then return true end',
        '''if part.LocalTransparencyModifier < 0.5 and (not state.labCells or (part.Parent and part.Transparency < .95))
                    and lineHits(eye, point, part.CFrame, part.Size) then return true end''')
    # Check the middle of the pilot as well as the stock feet and crown.
    replace(win,'or Cutscene.behindBuilding(state, shot.Position, w.spot + Vector3.yAxis * 1.6 * height)',
        '''or (lab and Cutscene.behindBuilding(state, shot.Position, w.spot + Vector3.yAxis * .90 * height))
                or Cutscene.behindBuilding(state, shot.Position, w.spot + Vector3.yAxis * 1.6 * height)''')
    # The lab's bright fog fills the bottom of the approach. Reduce its
    # contribution most on the glide and ease back toward the desk level.
    replace(win,'state.shade.BackgroundTransparency = 1 - (1 - CURTAIN_CLEAR) *',
        '''local clear = CURTAIN_CLEAR
        if lab then clear = .13 + .03 * ease((t - arrive + .12) / .32) end
        state.shade.BackgroundTransparency = 1 - (1 - clear) *''')
    # The curtain is a SurfaceGui. Blurring it lets the room bleed through
    # by different amounts as the winner's scale changes focus distance.
    replace(win,'depth, math.max(8, depth * 0.5)',
        'depth, math.max(lab and CURTAIN_BEHIND or 8, depth * 0.5)')
    # The west fan fills the lens with self-lit paper over the lab podium.
    # Fade the sprites along with the other blockers. Reuse the existing
    # restoration on both normal exit and interrupted cutscenes.
    anchor='local rule = shotRule(item)'
    replace(win,anchor,"""if item:IsA("ParticleEmitter") and workspace:GetAttribute("ActiveMap")=="Lab"
        and (item:FindFirstAncestor("FanWind") or item:FindFirstAncestor("Powder bank")
            or item:FindFirstAncestor("Powder outlet")) then
        local was=item.LocalTransparencyModifier
        state.cleared[item]=was
        item.LocalTransparencyModifier=was+(1-was)*(state.faded or 0)
        return
    end
    local rule = shotRule(item)""")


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
    # Plan both ends before the reveal. Keep the pilot's body at the center
    # of the frame without following idle poses, limbs or individual props.
    replace(win,'function Cutscene.play(winners, onStage, seed)','''local function labLens(room, winners, spots, middle, back, height, widthFit)
    local lens=math.tan(math.rad(SHOT_FOV/2))
    local lead=(spots[1]-middle):Dot(back)
    local books=Root.Assets:FindFirstChild("WinnerBooks")
    local cast={}
    for place,spot in spots do
        local row=winners[place]
        local feet,crown,forward=.60*height,.54*height,.30*height
        local torso=height
        for _,actor in room:GetChildren() do
            if row and actor:IsA("Model") and actor:GetAttribute("PilotId")==row.actorId then
                local root=actor:FindFirstChild("HumanoidRootPart")
                local hum=actor:FindFirstChildOfClass("Humanoid")
                if not root or not hum then break end
                local leg=actor:FindFirstChild("Left Leg")
                feet=root.Size.Y/2+(leg and leg.Size.Y or hum.HipHeight)
                local head=actor:FindFirstChild("Head")
                -- Aim at the body. Allow for the outfit separately so that
                -- a tall hat can widen the frame without changing its focus.
                if head then torso=feet+head.Position.Y-root.Position.Y+head.Size.Y/2 end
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
        cast[place]={center=rise+torso*.50,body=torso,high=rise+feet+crown+.14*height,
            near=(spot-middle):Dot(back)+forward,feet=feet}
    end
    local first=cast[1]
    local function frame(lift,pitch,minimum)
        local aim=first.center+lift
        local slope=math.tan(pitch)
        -- Fit between the line just above the name cards and the top
        -- margin. The front book is closer to the lens than its pilot.
        local down=math.tan(pitch+math.atan(.66*lens))
        local up=math.tan(math.atan(.80*lens)-pitch)
        local distance=math.max(minimum,lead+(aim+BOOK_WIDE*height*.5*down)/(down-slope))
        for place,actor in cast do
            local top=actor.high
            if place==1 and lift>0 then top+=MAGIC.lift*height+.42*first.feet end
            distance=math.max(distance,(top-aim+lead*slope+actor.near*up)/(slope+up))
        end
        local target=spots[1]+Vector3.yAxis*aim
        local eye=target+(back+Vector3.yAxis*slope)*(distance-lead)
        return CFrame.lookAt(eye,target),distance
    end
    local pitch=math.rad(9)
    local base,distance=frame(0,pitch,math.max(widthFit,3.95*height))
    local name=Cutscene.emoteName(1)
    local far,depth=base,distance
    if name=="Magician" then
        far,depth=frame(MAGIC.lift*height+first.body/6,math.rad(6),distance*1.09)
    elseif name=="SkeetShoot" or name=="BookKicker" then
        far,depth=frame(0,pitch,distance*(name=="SkeetShoot" and 1.105 or 1.065))
    end
    local opening=if name=="BookKicker" then far else base
    local function at(state,t)
        if state.magicAt then
            local u=t-state.magicAt
            local a=ease((u-MAGIC.up[1])/(MAGIC.up[2]-MAGIC.up[1]))
            local b=ease((u-MAGIC.down[1])/(MAGIC.down[2]-MAGIC.down[1]))
            return base:Lerp(far,a-b)
        elseif state.kickAt then
            return far:Lerp(base,ease(1+(t-state.kickAt)/1.55))
        elseif name=="SkeetShoot" and state.extra then
            local u=t-state.extraAt
            local marks=state.extra.st.marks
            return base:Lerp(far,ease(u/1.5)-ease((u-marks.Off)/(marks.Twirled-marks.Off)))
        end
        return opening
    end
    return {opening=opening,wide=far,depth=depth,at=at}
end

function Cutscene.play(winners, onStage, seed)''')
    replace(win,'local rect, near = onScreen(group, tanHalf, box, size)','''local plan
    if lab then
        plan=labLens(room,winners,spots,middle,back,height,(across+SIDE_ROOM*height)/aspect/tanHalf)
        group,groupDistance=plan.opening,plan.depth
    end
    local rect, near = onScreen(group, tanHalf, box, size)''')
    replace(win,'state.overhead = { view = group, depth = groupDistance,','''if plan and plan.wide~=group then
        local r,z=onScreen(plan.wide,tanHalf,box,size)
        table.insert(state.shots,{view=plan.wide,rect=r or {-1,-1,1,1},near=z,points=points,aspect=aspect,tanHalf=tanHalf,clear=NEAR_CLEAR})
    end
    state.overhead = { view = plan and plan.wide or group, depth = groupDistance,''')
    replace(win,'local steady = group:Lerp(drift, ease(t / (leave - arrive)))',
        'local steady = if plan then plan.at(state,t) else group:Lerp(drift, ease(t / (leave - arrive)))')
    replace(win,'local onDesk = desk.Size.Z / 2','local onDesk = (lab and desk.Size.X or desk.Size.Z) / 2')
    replace(win,'(desk.Position - spots[place]):Dot(back) + desk.Size.Z / 2','(desk.Position - spots[place]):Dot(back) + (lab and desk.Size.X or desk.Size.Z) / 2')
    replace(win,'1 - (1 - POOL_CLEAR) * level','1 - (1 - (workspace:GetAttribute("ActiveMap")=="Lab" and .91 or POOL_CLEAR)) * level')
    replace(win,'local wide = CONE_WIDE * height * copy.big','local wide = (lab and .90 or CONE_WIDE) * height * copy.big')
    lab_entrance(win,replace)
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
    # Reuse the actual ceiling wash and diffuser panels on the lab fixtures.
    replace(look,'local function ceilingAndDucts()', 'local function ceilingAndDucts(fixtures, ceiling)')
    replace(look,'for _, fixture in workspace.Arena.CityToys:GetChildren() do','for _, fixture in fixtures:GetChildren() do')
    replace(look,'if fixture.Name == "ceiling-light" then','if fixture.Name == "ceiling-light" or fixture.Name=="Diffuser" then')
    replace(look,'for _, part in workspace.Arena:FindFirstChild("Ducts") and workspace.Arena.Ducts:GetChildren() or {} do',
        'for _, part in ceiling:GetChildren() do')
    replace(look,'ceilingAndDucts()\n\tfootShadows(holder)','''local dressed={}
    local function dress()
        local town=workspace:GetAttribute("ActiveMap")=="Town"
        local arena=workspace.Arena
        local ceiling=arena:FindFirstChild(if town then "Ducts" else "Lab shell")
        local fixtures=arena:FindFirstChild(if town then "CityToys" else "Strip lights")
        if not ceiling or not fixtures or dressed[ceiling] then return end
        dressed[ceiling]=true
        ceilingAndDucts(fixtures,ceiling)
        if town then footShadows(holder) end
    end
    dress()''')
    replace(look,'player:GetAttributeChangedSignal("InMatch"):Connect(update)','''workspace:GetAttributeChangedSignal("ActiveMap"):Connect(function()
        task.defer(function()
            if workspace:GetAttribute("ActiveMap")=="Town" then
                workspace.Arena:WaitForChild("Ducts",8)
            end
            dress()
            update()
        end)
    end)
    player:GetAttributeChangedSignal("InMatch"):Connect(update)''')
    replace(look,'for _, thing in shown do thing.Enabled = on end','for _, thing in shown do thing.Enabled = on and (not thing:IsA("Beam") or workspace:GetAttribute("ActiveMap")=="Town") end')
