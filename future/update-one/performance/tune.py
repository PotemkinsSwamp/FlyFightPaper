"""Apply the measured rendering changes only to the local Update 1 export."""
from pathlib import Path
import json
import re

here=Path(__file__).resolve().parent

def apply(raw):
    def patch(name,marker,edits,block=None,transform=None):
        nonlocal raw
        tag=f'<string name="Name">{name}</string>'.encode()
        matches=[m.start() for m in re.finditer(re.escape(tag),raw)
                 if raw[raw.rfind(b'<Item class=',0,m.start()):m.start()].startswith(b'<Item class="ModuleScript"')]
        assert len(matches)==1,name
        at=matches[0]
        start=raw.rindex(b'<Properties>',0,at)
        end=raw.index(b'</Properties>',at)
        m=re.search(rb'<ProtectedString name="Source"><!\[CDATA\[(.*?)\]\]></ProtectedString>',raw[start:end],re.S)
        assert m,name
        code=m[1].decode().replace('\r','')
        if transform:
            updated=transform(code)
            if updated==code:return
            code=updated
        elif marker in code:
            if not block:return
            edits=[]
        for anchor,replacement in edits:
            assert code.count(anchor)==1,(name,anchor,code.count(anchor))
            code=code.replace(anchor,replacement)
        if block:
            head,tail,source=block
            assert code.count(head)==1
            a=code.index(head)
            if head=='-- A padded sphere' and '-- At classroom distances' in code:
                tail='-- At classroom distances'
            b=code.index(tail,a+len(head))
            if not edits and code[a:b]==source:return
            code=code[:a]+source+code[b:]
        assert marker in code and ']]>' not in code
        raw=raw[:start+m.start(1)]+code.encode()+raw[start+m.end(1):]

    registry=json.loads((here.parent/'assets/registry.json').read_text())
    uri='rbxassetid://'+registry['meshes']['Clinker/BasaltShell']
    shell=(here/'Clinker.luau').read_text().replace('BASALT_URI',json.dumps(uri))
    shell=shell.replace('BASALT_CENTER','-.26552962325,.01718513325,-.3810515435')
    patch('LabEvents','local function prepareShell(rock)',[
        ('local function visuals(pool)',shell+'''local function visuals(pool)
    local basalt
    task.spawn(function() basalt=prepareShell(rock) end)
    local moving,frames={},{}
    local function pose(s,cf)
        if not s.shell then s.model:PivotTo(cf) return end
        local i=#moving+1
        moving[i],moving[i+1]=s.core,s.shell
        frames[i],frames[i+1]=cf,cf*s.offset
    end'''),
        ('            prop=rock:Clone()', '            prop=(basalt or rock):Clone()'),
        ('        s.model=prop','''        s.model=prop
        s.core=prop.Core
        s.shell=prop:FindFirstChild("BasaltShell")
        s.offset=s.shell and s.core.CFrame:ToObjectSpace(s.shell.CFrame)'''),
        ('        s.model=nil','        s.model,s.core,s.shell,s.offset=nil,nil,nil,nil'),
        ('        for i=first,last do\n            local s=shots[i]\n            local t=now-s.birth','''        table.clear(moving)
        table.clear(frames)
        for i=first,last do
            local s=shots[i]
            local t=now-s.birth'''),
        ('s.model:PivotTo(CFrame.new(path(s,q))*CFrame.Angles(q*s.spin,q*3,q*2))',
         'pose(s,CFrame.new(path(s,q))*CFrame.Angles(q*s.spin,q*3,q*2))'),
        ('                s.done=true\n            end\n        end\n    end)', '''                s.done=true
            end
        end
        if #moving>0 then workspace:BulkMoveTo(moving,frames,Enum.BulkMoveMode.FireCFrameChanged) end
    end)''')
    ])
    visibility=(here/'Visibility.luau').read_text()
    patch('LegendaryTrailEffects','local function skipDecorativePose',[
        ('function Effects.step(s, now, frame, growth, previewEye)',visibility+'\nfunction Effects.step(s, now, frame, growth, previewEye)'),
        ('    if s.kind=="rush_hour" then RushHour.step', '''    if (s.drawings or s.lavaScale) and skipDecorativePose(s,now,frame) then return end
    if s.kind=="rush_hour" then RushHour.step'''),
        ('local function lavaSection(s,i,frame,k,now,fade)\n', '''local function lavaSection(s,i,frame,k,now,fade)
    -- Vertices past the first zero-alpha row cannot affect any visible
    -- triangle. Leave the boundary row live and clear each later row once.
    if k>.42 and i>0 and k*(i-1)/i>=.42 then
        local marker=s.slices[1][i]
        if not marker.fullyClear then
            for _,rows in s.slices do
                for j in profile do s.mesh:SetColorAlpha(rows[i].tint[j],0) end
            end
            marker.fullyClear=true
        end
        return
    end
    s.slices[1][i].fullyClear=nil
'''),
        ('mesh:SetColorAlpha(v.tint,alpha)\n\t\t\tlocal point', '''if alpha~=v.lastAlpha then
                mesh:SetColorAlpha(v.tint,alpha)
                v.lastAlpha=alpha
            end
            local point'''),
        ('for _,v in lobe do mesh:SetColorAlpha(v.tint,0) end','for _,v in lobe do mesh:SetColorAlpha(v.tint,0) v.lastAlpha=0 end'),
        ('\tlocal phase = elapsed*MARKS/DOODLE_TRAVEL_SECONDS','''    local batch=not s.previewSpeed and s.anchor:IsDescendantOf(workspace)
    local parts,poses=s.pencilParts,s.pencilPoses
    if batch then table.clear(parts) table.clear(poses) end
    local phase = elapsed*MARKS/DOODLE_TRAVEL_SECONDS'''),
        ('line.CFrame = CFrame.lookAlong((p+previous)*0.5,delta)', '''local cf=CFrame.lookAlong((p+previous)*0.5,delta)
                if batch then
                    local n=#parts+1
                    parts[n],poses[n]=line,cf
                else line.CFrame=cf end'''),
        ('for _,pool in s.drawings do pool.used = 0 end','''if batch and #parts>0 then workspace:BulkMoveTo(parts,poses,Enum.BulkMoveMode.FireCFrameChanged) end
    for _,pool in s.drawings do pool.used = 0 end'''),
        ('s.mirror,s.strokePoints = {},{{},{}}','s.mirror,s.strokePoints = {},{{},{}}\n        s.pencilParts,s.pencilPoses={},{}'),
    ],block=('-- A padded sphere','function Effects.step(s, now, frame, growth, previewEye)',visibility+'\n'))
    patch('CombatEffects','local shotParts,shotFrames',[
        (' local nearMissAt=0',' local shotParts,shotFrames={},{}\n local nearMissAt=0'),
        ('  for id,shot in pairs(active) do','  table.clear(shotParts) table.clear(shotFrames)\n  for id,shot in pairs(active) do'),
        ('    shot.part.CFrame=CFrame.lookAt(position,position+look)*(shot.rotation or CFrame.identity)', '''    local pose=CFrame.lookAt(position,position+look)*(shot.rotation or CFrame.identity)
    -- Leave themed projectiles on their immediate path. Ordinary shot
    -- positions, near misses and homing still advance every single frame.
    if shot.spectral or shot.fire then shot.part.CFrame=pose
    else
     local k=#shotParts+1
     shotParts[k],shotFrames[k]=shot.part,pose
    end'''),
        ('active[id]={weapon=weapon,fire=fire,part=part','active[id]={weapon=weapon,spectral=ghost,fire=fire,part=part'),
        ('    if shot.part:GetAttribute("Spectral") then Ghost.move','    if shot.spectral then Ghost.move'),
        ('  end\n end)\n local fanClock=0','''  end
  if #shotParts>0 then workspace:BulkMoveTo(shotParts,shotFrames,Enum.BulkMoveMode.FireCFrameChanged) end
 end)
 local fanClock=0''')
    ])
    grid=(here/'Nearby.luau').read_text()
    patch('LabEvents','function Events.candidates(',[
        ('local function near(s,age,dt,p)',grid+'\nlocal function near(s,age,dt,p)'),
        ('''    for i=math.max(1,last-math.ceil((MAX_AIR+dt)/INTERVAL)),last do
        local s=stoneList[i]''','''    local first=math.max(1,last-math.ceil((MAX_AIR+dt)/INTERVAL))
    local pose=p.body.CFrame
    local previous=p.lastCFrame or pose
    local reach=(p.model:GetAttribute("ContactSize") or p.body.Size).Magnitude*.5
    local _,angle=previous:ToObjectSpace(pose):ToAxisAngle()
    local indices
    if math.abs(angle)<2.09 then
        indices=Events.candidates(stoneList,first,last,now,dt,pose.Position,reach+(pose.Position-previous.Position).Magnitude,true)
    end
    for j=indices and 1 or first,indices and #indices or last do
        local i=if indices then indices[j] else j
        if i<first or i>last then continue end
        local s=stoneList[i]'''),
        ('    local first=1\n    local sleeping=true','''    -- Use the same attribute slots without constructing hundreds of
    -- different names every frame. Shattering can still change any slot.
    local names=table.create(COUNT)
    for i=1,COUNT do names[i]=slot(i) end
    local first=1
    local sleeping=true'''),
        ('local value=rock:GetAttribute(slot(i))','local value=rock:GetAttribute(names[i])')
    ],block=('-- Ordered candidates','local function near(s,age,dt,p)',grid+'\n'))
    patch('HazardBurst','local indices=Lab.candidates(',[
        ('        for i=first,last do\n            local s=stones[i]','''        local indices=Lab.candidates(stones,first,last,now,dt,middle,reach)
        for j=indices and 1 or first,indices and #indices or last do
            local i=if indices then indices[j] else j
            if i<first or i>last then continue end
            local s=stones[i]''')
    ])
    # The zone has an unrelated Part with the same name. Only match scripts.
    bounds=visibility.split('local function skipDecorativePose',1)[0]
    arcs=(here/'ZoneArcs.luau').read_text().rstrip()
    patch('ControlZone','local warningVisible',[
        ('function ControlZone.start()',bounds+'function ControlZone.start()\n    local warningVisible'),
        ('\t\tshow(ghost, state.moveIn <= Rounds.control_warning_seconds)','''        local warning=state.moveIn<=Rounds.control_warning_seconds
        if warning~=warningVisible then
            warningVisible=warning
            show(ghost,warning)
        end'''),
        ('''		for i, bit in bits do
			local a = bit.angle + turn
			local r = zone.radius + math.sin(now * 0.7 + bit.phase) * 8
			local y = (bit.top and c[2] + zone.half_height or math.max(c[2] - zone.half_height, LOW_LOOP)) + math.sin(now * 1.3 + bit.phase) * 10
			frames[i] = CFrame.new(c[1] + math.cos(a) * r, y, c[3] + math.sin(a) * r)
				* CFrame.Angles(bit.spin.X * now, bit.spin.Y * now, bit.spin.Z * now)
		end
		workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)''',arcs)
    ])
    stage=(here/'StageStones.luau').read_text().rstrip()
    patch('LabEvents','local function prepareStone(s)',[
        ('    local function spawnStone(s)','    local function prepareStone(s)'),
        ('            local e=emitter(prop.Core,"Fire tail"', '''            if not prop.Core:FindFirstChild("Fire tail") then
            local e=emitter(prop.Core,"Fire tail"'''),
        ('        end\n        prop:ScaleTo(s.scale)','''                if basalt then basalt=prop:Clone() end
            end
        end
        prop:ScaleTo(s.scale)'''),
        ('        prop.Parent=workspace\n        s.model=prop','''        return prop
    end
    local function spawnStone(s)
        local prop=s.staged or prepareStone(s)
        s.staged=nil
        prop.Parent=workspace
        s.model=prop'''),
        ('    local function release(s)\n        if not s.model then return end','''    local function release(s)
        if s.staged then table.insert(stash,s.staged) s.staged=nil end
        if not s.model then return end'''),
        ('    local sleeping=true\n    Run.PreRender:Connect(function()', '    local sleeping=true\n'+stage+'\n    Run.PreRender:Connect(function()'),
        ('            start=at\n            first=1','            start=at\n            upcoming=1\n            first=1')
    ])
    patch('LegendaryTrailEffects','s.mythical=Mythical.supports',[
        ('    if (s.drawings or s.lavaScale) and skipDecorativePose(s,now,frame) then return end','''    if s.mythical then
        -- Keep native emitters and the full flight history moving even
        -- behind the camera. The expensive drawing pass can be skipped.
        skipDecorativePose(s,now,frame)
    elseif (s.drawings or s.lavaScale or s.kind=="blossom") and skipDecorativePose(s,now,frame) then return end'''),
        ('    if kind=="rush_hour" then RushHour.start(s) end','''    s.mythical=Mythical.supports(kind)
    s.otherPilot=plane and plane.Name~=tostring(game.Players.LocalPlayer and game.Players.LocalPlayer.UserId)
    if kind=="rush_hour" then RushHour.start(s) end''')
    ])
    aura=(here/'CrystalAura.luau').read_text().rstrip()
    patch('MythicalTrailEffects','local function aura(pixels)',[
        (' s.emitter.CFrame=frame',' s.emitter.CFrame=frame\n if s.poseSkipped then return end'),
        ('s.draw(elapsed,s.sample,width,dt,frame,dist,s.previewEye)','s.draw(elapsed,s.sample,width,dt,frame,dist,s.previewEye,s.pixelsPerStud or math.huge)'),
        ('return function(t,sample,width,dt,now,dist,eye)\n  clock,path,scale,travel=t,sample,width,dist\n  if preview then auraCards((eye or workspace.CurrentCamera.CFrame).Position) else aura() end','''return function(t,sample,width,dt,now,dist,eye,pixels)
  clock,path,scale,travel=t,sample,width,dist
  if preview then auraCards((eye or workspace.CurrentCamera.CFrame).Position) else aura(pixels) end'''),
        ('local function aura()','local function aura(pixels)'),
        (' local parts,used={},0',' local parts,used={},0\n local moving,poses={},{}\n local batch=folder:IsDescendantOf(workspace)'),
        ('  o.CFrame,o.Size,o.Color,o.Transparency=cf,size,col,alpha or 0','''  if batch then
   moving[used],poses[used]=o,cf
  else o.CFrame=cf end
  o.Size,o.Color,o.Transparency=size,col,alpha or 0'''),
        ('  for i=used+1,#parts do parts[i].Transparency=1 end','''  if #moving>0 then
   workspace:BulkMoveTo(moving,poses,Enum.BulkMoveMode.FireCFrameChanged)
   table.clear(moving)
   table.clear(poses)
  end
  for i=used+1,#parts do parts[i].Transparency=1 end'''),
        (' return function(clock,path,scale)\n  local function cube',' return function(clock,path,scale,dt,now,dist,eye,pixels)\n  local function cube'),
        ('  for j=math.floor(clock*rate)-rate+1,math.floor(clock*rate) do','''  -- Keep the same projected area for the finest dust. Index by birth,
  -- so a moving tail never changes which grains are represented each frame.
  local stride=math.clamp(math.floor((.70/(.185*pixels))^2),1,8)
  if stride%3==0 then stride-=1 end
  local oldest=math.floor(clock*rate)-rate+1
  for j=oldest+(-oldest)%stride,math.floor(clock*rate),stride do'''),
        ('(.055+.13*math.sin(j)^2)*scale,palette','(.055+.13*math.sin(j)^2)*scale*math.sqrt(stride),palette')
    ],block=('local function aura(pixels)','-- aura() for the hangar',aura+'\n'))
    patch('MythicalTrailEffects','local previousBend',[
        # Split each cube exactly as before unless the whole separation is
        # below one pixel. Parents still wind around the complete path.
        ('if level<=3 and age>split then','if level<=3 and age>split and d*pixels*3>.85 then'),
        (' local function draw(cf,size,col,alpha,ball)',' local painted=0\n local function draw(cf,size,col,alpha,ball)'),
        ('  for i=used+1,#parts do parts[i].Transparency=1 end','  for i=used+1,painted do parts[i].Transparency=1 end\n  painted=used'),
        ('local function wake(now)\n local length=math.min(LENGTH,travel)','''local previousBend
local function wake(now,pixels)
 local length=math.min(LENGTH,travel)'''),
        (' for _,l in layers do l.o.CFrame=now l.o.Transparency=1-l.opacity end',''' for _,l in layers do l.o.CFrame=now l.o.Transparency=1-l.opacity end
 -- Still move all four meshes every frame. Only reuse their internal
 -- bend if even the end of the wake tracks the curve to a fraction
 -- of a pixel. Always rebuild on a fresh appearance or a camera snap.
 local endPose=path(length)
 if pixels<2 and length>=LENGTH and endPose then
  local relative=now:ToObjectSpace(endPose)
  if previousBend and clock-previousBend.at<.04 and clock-previousBend.at>0
      and (relative.Position-previousBend.tail).Magnitude*pixels<.48
      and (now.LookVector-previousBend.look).Magnitude*length*pixels<.45 then
   return
  end
  previousBend={at=clock,tail=relative.Position,look=now.LookVector}
 else previousBend=nil end'''),
        (' return function(t,sample,width,dt,now,dist,camera)\n  clock,path,scale,travel,eye=t,sample,width,dist,camera\n  if #layers>0 then wake(now)',''' return function(t,sample,width,dt,now,dist,camera,pixels)
  clock,path,scale,travel,eye=t,sample,width,dist,camera
  if #layers>0 then wake(now,pixels)'''),
    ])
    distant=(here/'Distant.luau').read_text().rstrip()
    patch('LegendaryTrailEffects','local function distantTrail(',[
        ('function Effects.step(s, now, frame, growth, previewEye)',distant+'\n\nfunction Effects.step(s, now, frame, growth, previewEye)'),
        ('        skipDecorativePose(s,now,frame)\n    elseif (s.drawings or s.lavaScale or s.kind=="blossom") and skipDecorativePose(s,now,frame) then return end','''        skipDecorativePose(s,now,frame)
        if s.otherPilot and s.kind~="beam_rings" then
            local skipped=s.poseSkipped
            if useDistant(s) then
                s.poseSkipped=true
                Mythical.step(s,now,frame)
                s.poseSkipped=skipped
                distantTrail(s,now,frame)
                return
            elseif s.farActive then distantTrail(s,now,frame) end
        end
    elseif s.drawings or s.lavaScale or s.kind=="blossom" then
        if skipDecorativePose(s,now,frame) or distantTrail(s,now,frame) then return end
    end'''),
        ('function Effects.destroy(s)\n','''function Effects.destroy(s)
    if s.farView then
        s.farView.host:Destroy()
        s.farView.park:Destroy()
        s.farView=nil
    end
''')
    ],block=('-- At classroom distances','function Effects.step(s, now, frame, growth, previewEye)',distant+'\n\n'))
    patch('LegendaryTrailEffects','if useDistant(s) then',[
        ('if s.pixelsPerStud<(if s.farActive then 2.45 else 2.1) then','if useDistant(s) then'),
    ])
    # Individual reparenting is expensive inside a streamed, persistent
    # room. Retain the existing staging order and move each intact model
    # once instead of moving 14,440 CityToys children one by one.
    patch('MapRotation','split=split and not workspace.StreamingEnabled',[
        ('to=to,count=count,split=split}', 'to=to,count=count,split=split and not workspace.StreamingEnabled}')
    ])
    def replace_range(code, start, end, replacement):
        assert code.count(start)==1, start
        a=code.index(start)
        b=code.index(end,a+len(start))
        return code[:a]+replacement+code[b:]

    def effects(code):
        batch=(here/'ShotBatch.luau').read_text()
        brief=(here/'ShotBursts.luau').read_text()
        poses=(here/'ShotMotion.luau').read_text()
        if 'function FireShot.beginFrame()' not in code:
            code=replace_range(code,'\tlocal a = look.specks[look.speckTurn]', '\tif not a then',
                '\tlocal color = look.speckTurn % #look.speck + 1\n\tlocal slots, index = nextSlot(look, color)\n\tlocal a = slots[index]\n')
            code=code.replace('look.speck[look.speckTurn % #look.speck + 1]','look.speck[color]')
            code=code.replace('look.specks[look.speckTurn] = a','slots[index] = a')
            assert 'look.specks[look.speckTurn]' not in code
            code=replace_range(code,'\t\tfor i = #brief, 1, -1 do','\n\tend)\nend\n\n-- Does this plane',
                '\t\tframeStart(now)\n\t\tdrawBrief(now)')
            code=replace_range(code,'\telseif fire.kind == "petal" then\n\t\tlocal long = fire.size / petalWide',
                '\n\tif fire.gap then','\telse\n\t\tdrawTheme(fire, position, look, now, length, grown)\n\tend')
            code=replace_range(code,'\t-- ponytail: one CFrame write a part,','\tlocal low = Root:GetAttribute','')
            code=code.replace('\tlocal count = #fire.tail\n\tlocal old = fire.look.old','\tlocal old = fire.look.old')
        for label,anchor,source in (
            ('-- Shot batching','-- The folded petal is the trails',batch),
            ('-- Burst placement','function start()\n\tif folder then return end',brief),
            ('-- Themed shot placement','-- Each frame: the shot',poses)):
            if label not in code:
                assert code.count(anchor)==1,anchor
                code=code.replace(anchor,label+'\n'+anchor)
            code=replace_range(code,label,anchor,label+'\n'+source.rstrip()+'\n\n')
        return code

    patch('FireShot','function FireShot.beginFrame()',[],transform=effects)
    patch('CombatEffects','FireShot.beginFrame()',[
        ('  table.clear(shotParts) table.clear(shotFrames)','  FireShot.beginFrame()\n  table.clear(shotParts) table.clear(shotFrames)'),
        ('  if #shotParts>0 then workspace:BulkMoveTo','  FireShot.flush()\n  if #shotParts>0 then workspace:BulkMoveTo'),
        ('    -- Leave themed projectiles on their immediate path. Ordinary shot\n    -- positions, near misses and homing still advance every single frame.\n    if shot.spectral or shot.fire then','    -- The underlying sound and smoke carrier still moves every frame.\n    if shot.spectral then')
    ])
    # Update both an older export and a freshly generated one.
    def joined(code):
        code=replace_range(code,'-- The neon core and server collision','local function visuals(pool)',shell)
        code=code.replace('moving[i],moving[i+1]=s.core,s.shell\n        frames[i],frames[i+1]=cf,cf*s.offset',
                          'moving[i],frames[i]=s.core,cf')
        code=code.replace('\n        s.offset=s.shell and s.core.CFrame:ToObjectSpace(s.shell.CFrame)','')
        code=code.replace('s.model,s.core,s.shell,s.offset=nil,nil,nil,nil','s.model,s.core,s.shell=nil,nil,nil')
        assert 'moving[i],frames[i]=s.core,cf' in code and 's.offset' not in code
        return code
    patch('LabEvents','CrustJoint',[],transform=joined)
    patch('MythicalTrailEffects','local tilt=A(math.pi/2,0,0)',[
        (' local bearing=Vector3.zAxis',""" -- Submit the entire cow and its rings in one call. Keep preview
 -- models outside Workspace on the direct path.
 local batch=not preview and folder:IsDescendantOf(workspace)
 local parts,frames={},{}
 local function place(part,cf)
  if not batch then part.CFrame=cf return end
  local j=#parts+1
  parts[j],frames[j]=part,cf
 end
 local tilt=A(math.pi/2,0,0)
 local bearing=Vector3.zAxis"""),
        ('    o.CFrame=cf*A(math.pi/2,0,0)','    place(o,cf*tilt)'),
        ('  for _,v in cow do','  local size=(2.24-.35*phase)*scale\n  for _,v in cow do'),
        ('    local size=(2.24-.35*phase)*scale\n',''),
        ('    v[1].CFrame=base*C(v[2].Position*size)*v[2].Rotation\n   end\n  end',"""    place(v[1],base*C(v[2].Position*size)*v[2].Rotation)
   end
  end
  if #parts>0 then
   workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged)
   table.clear(parts)
   table.clear(frames)
  end""")
    ])
    return raw
