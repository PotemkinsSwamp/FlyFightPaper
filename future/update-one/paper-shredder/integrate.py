"""Wire only the isolated ThreeMaps trial. Grant Paper Scraps through the matching career goal."""
from pathlib import Path
import re
here=Path(__file__).resolve().parent

def score_sound(name,code):
    """Use the same cue for new builds and saved ThreeMaps files with the old motor."""
    if name=='DevTools':
        anchor='{ "Sound", {'
        assert code.count(anchor)==1
        if '"Replay Shredder"' not in code:
            code=code.replace(anchor,anchor+'''
            { "Replay Shredder", function()
                require(script.Parent.Audio).shredder(true)
            end, studio=true },''')
        if 'local function shredSlider(' in code:return code
        # The menu recreates its rows after a press. Keep the level on Audio,
        # and let the active drag finish before its button can be replaced.
        anchor='local function draw()'
        assert code.count(anchor)==1
        code=code.replace(anchor,'''local adjustingShredder=false
    local function shredSlider(bar)
        local audio=require(script.Parent.Audio)
        bar.Name="ShredderVolume"
        bar.Text=""
        bar.AutoButtonColor=false
        local label=Instance.new("TextLabel")
        label.BackgroundTransparency=1
        label.Size=UDim2.new(1,0,.56,0)
        label.TextColor3,label.Font,label.TextSize=bar.TextColor3,bar.Font,16
        label.Parent=bar
        local function line(parent,size,position,colour)
            local part=Instance.new("Frame")
            part.Size,part.Position,part.BackgroundColor3=size,position,colour
            part.BorderSizePixel=0
            Instance.new("UICorner",part).CornerRadius=UDim.new(.5,0)
            part.Parent=parent
            return part
        end
        local track=line(bar,UDim2.new(1,-30,0,6),UDim2.new(0,15,.74,-3),Color3.fromRGB(124,104,87))
        local fill=line(track,UDim2.fromScale(0,1),UDim2.new(),Color3.fromRGB(255,193,65))
        local knob=line(track,UDim2.fromOffset(16,16),UDim2.new(),Color3.fromRGB(255,250,235))
        knob.AnchorPoint=Vector2.new(.5,.5)
        local function show(level)
            label.Text=string.format("Shredder volume  %d%%",math.round(level*100))
            fill.Size=UDim2.fromScale(level/2,1)
            knob.Position=UDim2.fromScale(level/2,.5)
        end
        show(audio.shredderLevel())
        bar.InputBegan:Connect(function(input)
            local mouse=input.UserInputType==Enum.UserInputType.MouseButton1
            if adjustingShredder or not (mouse or input.UserInputType==Enum.UserInputType.Touch) then return end
            local function move(p)
                local x=(p.Position.X-track.AbsolutePosition.X)/math.max(1,track.AbsoluteSize.X)
                show(audio.shredderLevel(math.round(x*200)/100))
            end
            adjustingShredder=true
            local scroll=list.ScrollingEnabled
            list.ScrollingEnabled=false
            move(input)
            local changed,ended,removed,blur
            local function finish()
                adjustingShredder=false
                list.ScrollingEnabled=scroll
                changed:Disconnect()
                ended:Disconnect()
                removed:Disconnect()
                blur:Disconnect()
            end
            changed=Input.InputChanged:Connect(function(p)
                if p==input or (mouse and p.UserInputType==Enum.UserInputType.MouseMovement) then move(p) end
            end)
            ended=Input.InputEnded:Connect(function(p)
                if p==input or (mouse and p.UserInputType==Enum.UserInputType.MouseButton1) then finish() end
            end)
            removed=bar.Destroying:Connect(finish)
            blur=Input.WindowFocusReleased:Connect(finish)
        end)
    end
    local function draw()
        if adjustingShredder then return end''')
        anchor='for index, row in rows do'
        assert code.count(anchor)==1
        code=code.replace(anchor,'''if studio and open and open.name=="Sound" then
            table.insert(rows,3,{text="",colour=BROWN,slider=true})
        end
        for index, row in rows do''')
        anchor='b.Activated:Connect(function()\n\t\t\t\tlocal before = open'
        assert code.count(anchor)==1
        return code.replace(anchor,'if row.slider then shredSlider(b) continue end\n\t\t\t'+anchor)
    old='Audio.play("shredderMotor")'
    if name=='CombatEffects':
        if 'Audio.shredder()' in code:return code
        if old in code:
            assert code.count(old)==1 and '=="skin_ink"' in code
            return code.replace(old,'Audio.shredder()')
        anchor='marker(gui,true);Audio.play(mine and mine:GetAttribute("Skin")=="noob_blade" and "old_slash" or "kill")'
        assert code.count(anchor)==1
        return code.replace(anchor,'''marker(gui,true)
     if not event.practice and event.victimId~=myId and mine and mine:GetAttribute("Skin")=="skin_ink" then
      Audio.shredder()
     else
      Audio.play(mine and mine:GetAttribute("Skin")=="noob_blade" and "old_slash" or "kill")
     end''')
    assert name=='Audio'
    if 'shredderMotor=' in code:
        start=code.index(' -- Pro Sound Effects recordings. The teeth grab')
        end=code.index('\n',code.index(' shredderTear=',start))+1
        code=code[:start]+code[end:]
        code=code.replace('local cue=(name=="shredderMotor" or name=="shredderTear") and name or nil',
                          'local cue=definition.shredder and name or nil')
    code=code.replace('if cue and Root:GetAttribute("ListenShredder") then',
                      'if cue and (group==shredPreview or Root:GetAttribute("ListenShredder")) then')
    assert 'local cue=definition.shredder' in code and 'group==shredPreview' in code
    # Replace only the marked sections on repeat builds. Keep the shared pool,
    # volume controls, mute routing and the rest of the game's cues intact.
    def section(key,anchor,body):
        nonlocal code
        begin='-- SHREDDER_'+key+'_BEGIN'
        finish='-- SHREDDER_'+key+'_END'
        block=begin+'\n'+body+'\n'+finish
        if begin in code:
            i=code.index(begin)
            code=code[:i]+block+code[code.index(finish,i)+len(finish):]
        else:
            assert code.count(anchor)==1
            code=code.replace(anchor,anchor+'\n'+block)
    section('CUTS','local definitions={',''' -- One drive under load, followed by an air discharge carrying the scraps.
 -- Pro Sound Effects: gear grind, spinning steel blades, heavy gear,
 -- pneumatic air chuff and fast sheets of typing paper.
 shredderDrive={9116494033,.913,1.18,1.68,start=.185,soft={.001,1.18},coast=true,shredder=true},
 shredderBlades={9116244733,2.02,.56,1.565,start=.56,soft={.116,1.18},coast=true,shredder=true},
 shredderBite={9116221387,1.09,.855,1.406,start=.59,soft={.071,1.18},coast=true,shredder=true},
 shredderAir={9113059926,.955,6.55,.51,start=.166,soft={.001,.215},shredder=true},
 shredderScraps={9120300479,1.49,4.62,.62,start=.266,soft={.013,.24},shredder=true},''')
    section('SCORE', 'local Audio={}','''local shredPitch=Random.new()
local shredBeat,previewUntil=0,0
local shredPreview={}
local shredLevel,shredMix=0.30,{}
function Audio.shredderLevel(value)
 if value then
  shredLevel=math.clamp(value,0,2)
  for _,mix in shredMix do mix.Volume=shredLevel end
 end
 return shredLevel
end
local function shredBus(parent)
 -- Keep World and the Studio mute switch in charge. A separate gain
 -- changes an in-progress sound without fighting its fade tween.
 if not shredMix[parent] then
  local mix=Instance.new("SoundGroup")
  mix.Name,mix.Volume,mix.Parent="Shredder",shredLevel,parent
  shredMix[parent]=mix
 end
 return shredMix[parent]
end
local function coast(sound,token,seconds)
 local tween=game:GetService("TweenService")
 local sine=Enum.EasingStyle.Sine
 token.spin=tween:Create(sound,TweenInfo.new(seconds,sine,Enum.EasingDirection.InOut),
     {PlaybackSpeed=sound.PlaybackSpeed*.14})
 token.fade=tween:Create(sound,TweenInfo.new(seconds,sine,Enum.EasingDirection.In),{Volume=0})
 token.spin:Play()
 token.fade:Play()
end
function Audio.shredder(preview)
 -- Replay goes through the same mix. Only this button can audition it
 -- in a muted Studio session. Repeated taps never stack two playbacks.
 if preview and os.clock()<previewUntil then return end
 local group=preview and shredPreview or nil
 -- Give every fold its own attack. A rapid second fold takes over any
 -- unsounded cuts, so delayed rips do not pile up behind the next one.
 shredBeat+=1
 local beat=shredBeat
 -- One speed change per fold keeps the drive, teeth and ejection in sync.
 local rate=shredPitch:NextNumber(.977,1.025)
 if preview then previewUntil=os.clock()+1.76/rate end
 local function cut(name,delay)
  task.delay(delay/rate,function()
   if beat==shredBeat then Audio.play(name,nil,nil,group,rate) end
  end)
 end
 Audio.play("shredderDrive",nil,nil,group,rate)
 cut("shredderBlades",.115)
 cut("shredderBite",.274)
 cut("shredderScraps",1.126)
 cut("shredderAir",1.135)
end''')
    def insert(before,after):
        nonlocal code
        if after in code:return
        assert code.count(before)==1,before
        code=code.replace(before,after)
    begin='local token={group=group};busy[sound]=token;sound:Play()'
    insert(begin,'if definition.shredder then sound.SoundGroup=shredBus(sound.SoundGroup or Sounds) end\n '+begin)
    stop='sound:Stop();busy[sound]=nil'
    insert(stop,'if token.spin then token.spin:Cancel() token.fade:Cancel() end\n  '+stop)
    fade='task.delay(seconds-definition.soft[2]-.02,function()'
    insert(fade,'''if definition.coast then
     -- All three shafts start braking together, half a second into the
     -- effect. The air and scrap recordings keep their natural speed.
     local duration=definition.soft[2]/speed
     task.delay(seconds-duration,function()
      if busy[sound]==token then coast(sound,token,duration-.02) end
     end)
     return
    end
    '''+fade)
    return code


def apply(raw):
    def splice(name,edit):
        nonlocal raw
        tag=f'<string name="Name">{name}</string>'.encode()
        hits=[m.start() for m in re.finditer(re.escape(tag),raw)]
        if name=="SkinShapes":
            hits=[i for i in hits if b'function SkinShapes.wear' in raw[raw.rindex(b'<Properties>',0,i):raw.index(b'</Properties>',i)]]
        assert len(hits)==1,name
        at=hits[0]
        start=raw.rindex(b'<Properties>',0,at)
        end=raw.index(b'</Properties>',at)
        m=re.search(rb'<ProtectedString name="Source"><!\[CDATA\[(.*?)\]\]></ProtectedString>',raw[start:end],re.S)
        assert m,name
        code=m[1].decode().replace('\r','')
        source=edit(code).encode()
        assert b']]>' not in source
        if source!=m[1]: raw=raw[:start+m.start(1)]+source+raw[start+m.end(1):]

    def patch(name,marker,edits):
        def change(code):
            if marker in code: return code
            for anchor,replacement in edits:
                assert code.count(anchor)==1,(name,anchor,code.count(anchor))
                code=code.replace(anchor,replacement)
            assert marker in code
            return code
        splice(name,change)

    tag=b'<string name="Name">ShredderFlight</string>'
    if tag not in raw:
        pos=raw.index(b'</Properties>',raw.index(b'<string name="Name">Trial</string>'))+len(b'</Properties>')
        entry=b'<Item class="ModuleScript" referent="ApprovedShredderFlight"><Properties>'+tag+b'<ProtectedString name="Source"><![CDATA[]]></ProtectedString></Properties></Item>'
        raw=raw[:pos]+entry+raw[pos:]
    splice('ShredderFlight',lambda _: (here/'Flight.luau').read_text(encoding='utf8'))
    def fold(code):
        start='-- SHREDDER_BEGIN'
        end='-- SHREDDER_END'
        body=(here.parent/'fold-effects/CutToPieces.luau').read_text(encoding='utf8')
        section=start+'\nfactories.cut_to_pieces=function(props)\n'+body+'\nend\n'+end
        if start in code:
            return code[:code.index(start)]+section+code[code.index(end)+len(end):]
        pos=code.index('local function acquire(id,now)')
        return code[:pos]+section+'\n'+code[pos:]
    splice("PlaneDeaths",fold)
    # Only accepted scoring events supply a print. A pilot may get a new
    # aircraft during this round, so keep the snapshot on the pilot as well.
    patch('RoundRuntime','winner.lastFoldPrint=',[
        ('local ok,reason,folder=self.engine:consumeCombat(event)', '''local ok,reason,folder=self.engine:consumeCombat(event)
 if ok and folder and kind=="lifeEnded" and not victim.practice and
     not (victim.deathHow and victim.deathHow.kind=="left") then
  local winner=self.flight.byId[folder]
  if winner and winner~=victim and not winner.practice then
   winner.lastFoldPrint=(victim.skin or "").."|"..(victim.team or "")
   if winner.model then winner.model:SetAttribute("LastFoldPrint",winner.lastFoldPrint) end
  end
 end''')])
    patch('FlightService','p.lastFoldPrint=nil',[
        ('function Service:newRound(p)','''function Service:newRound(p)
 p.lastFoldPrint=nil
 p.model:SetAttribute("LastFoldPrint",nil)'''),
        ('model:SetAttribute("Skin",p.skin);model:SetAttribute("Trail",p.trail)','''model:SetAttribute("Skin",p.skin);model:SetAttribute("Trail",p.trail)
 model:SetAttribute("LastFoldPrint",p.lastFoldPrint)'''),
        ('p.model:SetAttribute("Skin",skin);p.model:SetAttribute("Trail",trail)','''p.model:SetAttribute("Skin",skin);p.model:SetAttribute("Trail",trail)
 if self.foldFor and not p.practice and not self.tutorialRoom then
  p.model:SetAttribute("FoldEquipped",self.foldFor(p))
 end''')])
    # The desk plane can be rebuilt and dressed after the cutscene took
    # its visibility snapshot. Respect the new skin throughout the fade.
    patch('WinnersCutscene','item:GetAttribute("SkinHidden")',[
        ('if typeof(was) == "number" then item.LocalTransparencyModifier = was + (1 - was) * amount end',
         '''if typeof(was) == "number" then
            item.LocalTransparencyModifier = if amount < 1 and item:GetAttribute("SkinHidden") then 1 else was + (1 - was) * amount
        end'''),
        ('item.Anchored, item.CanCollide, item.CanQuery, item.CanTouch, item.LocalTransparencyModifier = true, false, false, false, 0',
         '''if item:GetAttribute("SkinHidden") then item.Transparency = 1 end
            item.Anchored, item.CanCollide, item.CanQuery, item.CanTouch, item.LocalTransparencyModifier = true, false, false, false, 0''')])
    patch('PlaneDeaths','hidden or d:GetAttribute("SkinHidden")',[
        ('d.LocalTransparencyModifier = hidden and 1 or 0','d.LocalTransparencyModifier = (hidden or d:GetAttribute("SkinHidden")) and 1 or 0')])
    def retire(code,start,end):
        if start not in code: return code
        i=code.index(start)
        return code[:i]+code[code.index(end,i):]
    splice('RoundRuntime',lambda s:retire(s,'  elseif action=="devShredder"','  elseif action=="devMintTrial"')
        .replace('  if game.PlaceId==0 and Run:IsStudio() and actor.skin=="skin_ink" then return "cut_to_pieces" end\n','')
        .replace('  if game.PlaceId==0 and Run:IsStudio() and actor.player:GetAttribute("ShredderTrial") then return "cut_to_pieces" end\n',''))
    splice('DevTools',lambda s:retire(s,'{ "Paper Shredder on / off"','{ "Fold a bot (a marked one first)"')
        .replace('    if RunService:IsStudio() and game.PlaceId==0 then task.defer(require,Root.Trial.ShredderFlight) end\n',''))
    splice('PlaneTrails',lambda s:s.replace('if plane:GetAttribute("ShredderOutlet") then nil else forced','forced'))
    splice('CombatEffects',lambda s:s.replace('game.Players.LocalPlayer:GetAttribute("ShredderTrial")','mine and mine:GetAttribute("Skin")=="skin_ink"'))
    splice("SkinShapes",lambda s:retire(s,"function SkinShapes.shredderCard(view)","function SkinShapes.clear(model)"))
    patch('SkinFit','Shapes.skin_ink=',[
        ('    Shapes=table.clone(Shapes)','''    Shapes=table.clone(Shapes)
    Shapes.skin_ink=require(script.Parent.Parent.Trial.ShredderFlight).shape'''),
        ('local placed, under, rise, hinge, belly, hang = SkinFit.fit(shape, o, id)',
         '''if id=="skin_ink" then return require(script.Parent.Parent.Trial.ShredderFlight).fit(o) end
    local placed, under, rise, hinge, belly, hang = SkinFit.fit(shape, o, id)''')])
    patch('SkinShapes','Shredder.attach(model',[
        ('local SkinShapes = {}','''local SkinShapes = {}
local Shredder=require(Root.Trial.ShredderFlight)'''),
        ('function SkinShapes.step(t, eye, near)','''function SkinShapes.step(t, eye, near)
    Shredder.step(t,eye,near)'''),
        ('function SkinShapes.clear(model)','''function SkinShapes.clear(model)
    Shredder.clear(model)'''),
        ('        attach(part, at[1], shape.motionKind~=nil or', '''        if id=="skin_ink" then Shredder.finish(part) end
        local cutter=id=="skin_ink" and (name:find("Front") or name:find("Rear"))
        attach(part, at[1], cutter or shape.motionKind~=nil or'''),
        ('if id=="toybox_cursed_plush" and not preview then','''if id=="skin_ink" then
        Shredder.attach(model,pieces,fitted.placed,attach,preview)
    elseif id=="toybox_cursed_plush" and not preview then''')])
    patch('PlaneTrails','skin=="skin_ink" and body',[
        ('local shaped = skin and SkinFit.shapes[skin]','''local shaped = skin and SkinFit.shapes[skin]
    if skin=="skin_ink" and body then
        local hull=require(Root.Trial.Shredder).data.hull
        local offset=Vector3.new(unpack(hull.outlet))-Vector3.new(unpack(hull.center))
        return frame:PointToObjectSpace(body.CFrame*(offset*(body.Size.Z/hull.length)))
    end''')])
    patch('Audio','ShredderCue',[
        ('local token={group=group};busy[sound]=token;sound:Play()', '''if game.PlaceId==0 and game:GetService("RunService"):IsStudio() then
  local cue=definition.shredder and name or nil
  if cue or sound:GetAttribute("ShredderCue") then sound:SetAttribute("ShredderCue",cue) end
  if workspace:GetAttribute("DevMute") then
   local quiet=Sounds:FindFirstChild("DevMute")
   if quiet then sound.SoundGroup=if cue and Root:GetAttribute("ListenShredder") then world else quiet end
  end
 end
 local token={group=group};busy[sound]=token;sound:Play()''')])
    for name in ('Audio','CombatEffects','DevTools'):
        splice(name,lambda code:score_sound(name,code))
    # Preserve the original career IDs and let the real profile own the trail.
    for label in ('Achievements','AwardBoard','AwardNotice','FlightPass'):
        splice(label,lambda _, label=label: (here.parent/(label+'.luau')).read_text(encoding='utf8'))
    anchor='    items, skinsByTier, soldTrails = freeze(byID), freeze(byTier), freeze(trails)'
    patch('LooksRules','achievement="ink_rush"',[
        (anchor,'''    local strips={id="trail_ink",name="Paper Scraps",kind="trail",tier="legendary",
        sold=false,source="Paper Slicer",achievement="ink_rush"}
    assert(not byID[strips.id])
    table.insert(raw.trails,{id=strips.id,name=strips.name,tier=strips.tier,sold=false})
    byID[strips.id]=strips
'''+anchor),
        ('if item.passStage then return 0 end','if item.passStage or item.achievement then return 0 end')])
    patch('LooksRules','achievement="ink_legend"',[
        (anchor,'''    local skin={id="skin_ink",name="Paper Shredder",kind="skin",tier="legendary",
        sold=false,source="Master Shredder",achievement="ink_legend",matchingTrail="trail_ink"}
    assert(not byID[skin.id])
    table.insert(raw.skins,{id=skin.id,name=skin.name,tier=skin.tier})
    byID[skin.id]=skin
'''+anchor),
        ('local alreadyOwned = updated.looks.owned[id] == true',
         '''local alreadyOwned = updated.looks.owned[id] == true
    if item.achievement then return failure("not_sold","earn the matching achievement") end''')])
    patch('ProfileService','Awards.restoreLooks(data)',[
        ('if self.mock then FlightPass.migrateBank(data) end',
         'if self.mock then FlightPass.migrateBank(data) Awards.restoreLooks(data) end')])
    anchor='        ["toybox_rush_hour"]=JSONTypes.map({'
    patch('Trails','["trail_ink"]=',[
        (anchor,'        ["trail_ink"]=JSONTypes.map({["effect"]="paper_scraps",["pieces"]=JSONTypes.array({})}),\n'+anchor)])
    splice('LegendaryTrailEffects',lambda s:s.replace('Trial.Shredder).startPlain(s)','Trial.Shredder).startTrail(s,plane)'))
    patch('LegendaryTrailEffects','Trial.Shredder).startTrail',[
        ('    if kind=="rush_hour" then RushHour.start(s) end',
         '''    if kind=="paper_scraps" then
        require(game.ReplicatedStorage.FlyFightPaper.Trial.Shredder).startTrail(s,plane)
        return s
    end
    if kind=="rush_hour" then RushHour.start(s) end'''),
        ('function Effects.step(s, now, frame, growth, previewEye)',
         'function Effects.step(s, now, frame, growth, previewEye)\n    if s.drawPaper then s.drawPaper(now,frame) return end'),
        ('function Effects.destroy(s)', 'function Effects.destroy(s)\n    if s.closePaper then s.closePaper() end')])
    patch('HangarTrailPreview','trail.effect=="paper_scraps"',[
        ('if trail.effect == "rush_hour"', 'if trail.effect=="paper_scraps" or trail.effect == "rush_hour"')])
    # A single approved print sheet replaces the viewport and temporary UI shapes.
    import json,hashlib
    image=json.loads((here.parent/'assets/registry.json').read_text())['images']['Shredder/ShredderPrints.png']
    assert hashlib.sha256((here/'ShredderPrints.png').read_bytes()).hexdigest()==image['sha256']
    def binder(code):
        fn='local function printCard(ctx,card,item,slot,mystery)'
        start=code.index(fn)+len(fn)
        end=code.index('    local sheet,cell,offset',start)
        code=code[:start]+'\n'+code[end:]
        index='local printIndex={'
        code=re.sub(r'    \["(?:skin_ink|trail_ink|cut_to_pieces)"\]=[^\n]+\n','',code)
        rows=''.join('    ["%s"]={"rbxassetid://%s",%s,2},\n'%(key,image['id'],2+340*i)
            for i,key in enumerate(('skin_ink','trail_ink','cut_to_pieces')))
        return code.replace(index+'\n',index+'\n'+rows)
    splice("HangarCustomize",binder)
    patch("HangarCustomize",'name="Cut to Pieces"',[
        ('    {id="oof",name="Oof!"','''    {id="cut_to_pieces",name="Cut to Pieces",source="Master Shredder",note="Steel rollers grab the plane and shred it."},
    {id="oof",name="Oof!"'''),
        ('if fold and not secret then','''if chosen=="skin_ink" then
            note=if owned then "Includes Cut to Pieces. Choose it in Fold Effects." else "5,000 folds and 75 matches with 15+ folds. Includes Cut to Pieces."
        elseif fold and not secret then''')])
    patch("PlaneDeaths",'id=="cut_to_pieces" then 2.18',[
        ('local stop=if id=="oof"','local stop=if id=="cut_to_pieces" then 2.18 elseif id=="oof"'),
        ('if (id=="oof" or id=="moofo"', 'if (id=="cut_to_pieces" or id=="oof" or id=="moofo"'),
        ('time=if id=="oof" then .89', 'time=if id=="cut_to_pieces" then .69 elseif id=="oof" then .89'),
        ('elseif id=="oof" then\n                local poseTime','''elseif id=="cut_to_pieces" then
                local phase=if finished then .69 else t
                at=Vector3.new(0,-1.5-4*math.clamp(phase-.6,0,1),0)
                dist=math.max(11.5,span*.62)+3*math.clamp(phase-.92,0,1)
                tilt=-.26
            elseif id=="oof" then
                local poseTime''')])
    patch('HangarCustomize','Pair with Paper Shredder for printed scraps.',[
        ('        elseif selected.passStage then', '''        elseif selected.achievement=="ink_rush" then
            label="Earn Paper Slicer"
            note="Fold 2,500 planes. Get 10+ folds in 25 matches."
        elseif selected.passStage then'''),
        ('            action("WearLook",worn and', '''            if selected.achievement=="ink_rush" then
                note="Pair with Paper Shredder for printed scraps."
            end
            action("WearLook",worn and''')])
    patch('HangarCustomize','selected.achievement=="ink_legend"',[
        ('        elseif selected.achievement=="ink_rush" then','''        elseif selected.achievement=="ink_legend" then
            label="Earn Master Shredder"
            note="Fold 5,000 planes. Get 15+ folds in 75 matches."
        elseif selected.achievement=="ink_rush" then''')])
    return raw
