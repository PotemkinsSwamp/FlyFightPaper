"""Apply the measured rendering changes only to the local Update 1 export."""
from pathlib import Path
import json
import re

here=Path(__file__).resolve().parent

def apply(raw):
    def patch(name,marker,edits,block=None):
        nonlocal raw
        tag=f'<string name="Name">{name}</string>'.encode()
        assert raw.count(tag)==1,name
        at=raw.index(tag)
        start=raw.rindex(b'<Properties>',0,at)
        end=raw.index(b'</Properties>',at)
        m=re.search(rb'<ProtectedString name="Source"><!\[CDATA\[(.*?)\]\]></ProtectedString>',raw[start:end],re.S)
        assert m,name
        code=m[1].decode().replace('\r','')
        if marker in code:
            if not block:return
            head,tail,source=block
            assert code.count(head)==1 and code.count(tail)==1
            old=code[code.index(head):code.index(tail)]
            if old==source:return
            edits=[(old,source)]
        for anchor,replacement in edits:
            assert code.count(anchor)==1,(name,anchor,code.count(anchor))
            code=code.replace(anchor,replacement)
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
    return raw
