"""Wire only the isolated ThreeMaps trial. Grant Paper Scraps through the matching career goal."""
from pathlib import Path
import re
here=Path(__file__).resolve().parent

def score_sound(name,code):
    """Use the same cue for new builds and saved ThreeMaps files with the old motor."""
    if name=='DevTools':
        if '"Replay Shredder"' in code:return code
        anchor='{ "Sound", {'
        assert code.count(anchor)==1
        return code.replace(anchor,anchor+'''
            { "Replay Shredder", function()
                require(script.Parent.Audio).shredder(true)
            end, studio=true },''')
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
    section('CUTS','local definitions={',''' -- Seconds into the source recording, then a tight fade before each cut.
 -- Jack Attack latch and ratchet, Fold It Up scrunch, paper tear, Book Kicker thud.
 shredderClack={9120795716,.91,.40,.19,start=.103,soft={0,.05},shredder=true},
 shredderTeeth={9117044099,1.06,4.65,.44,start=.306,soft={0,.05},shredder=true},
 shredderCrush={77731942021002,1.02,1.13,.212,start=.102,soft={.006,.055},shredder=true},
 shredderRip={9125724621,1.10,.56,.273,start=.068,soft={0,.05},shredder=true},
 shredderSplit={9125724621,.81,.53,.301,start=.119,soft={.008,.06},shredder=true},
 shredderStop={122025266957849,.92,.51,.223,start=.004,soft={0,.065},shredder=true},''')
    section('SCORE', 'local Audio={}','''local shredPitch=Random.new()
local shredBeat,previewUntil=0,0
local shredPreview={}
function Audio.shredder(preview)
 -- Replay goes through the same mix. Only this button can audition it
 -- in a muted Studio session. Repeated taps never stack two playbacks.
 if preview and os.clock()<previewUntil then return end
 local group=preview and shredPreview or nil
 -- Give every fold its own attack. A rapid second fold takes over any
 -- unsounded cuts, so delayed rips do not pile up behind the next one.
 shredBeat+=1
 local beat=shredBeat
 local rate=shredPitch:NextNumber(.97,1.035)
 if preview then previewUntil=os.clock()+1.62/rate end
 local function cut(name,delay,variation)
  task.delay(delay/rate,function()
   if beat==shredBeat then Audio.play(name,nil,nil,group,rate*variation) end
  end)
 end
 Audio.play("shredderClack",nil,nil,group,rate)
 cut("shredderTeeth",.180,1)
 cut("shredderCrush",.595,1)
 cut("shredderRip",.792,shredPitch:NextNumber(.95,1.06))
 cut("shredderSplit",shredPitch:NextNumber(1.056,1.085),1)
 cut("shredderStop",1.397,1)
end''')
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
