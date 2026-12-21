"""Bind the local Event Horizon draft into the isolated ThreeMaps build only."""
from pathlib import Path
import re
import json
import runpy
import hashlib

HERE=Path(__file__).resolve().parent

def apply(raw):
    anchor=b'<Item class="ModuleScript" referent="CheckmateSkin">'
    end=raw.index(anchor)
    tag=b'<string name="Name">EventHorizon</string>'
    if tag in raw:
        i=raw.rindex(b'<Item class="ModuleScript"',0,raw.index(tag))
        assert i<end and raw[i:end].count(b'<Item class="ModuleScript"') in (1,3)
        assert b'<string name="Name">HorizonParts</string>' in raw[i:end]
        raw=raw[:i]+raw[end:]
        end=i
    motion=(HERE/'Flight.luau').read_text(encoding="utf8")
    assert ']]>' not in motion
    parts=runpy.run_path(str(HERE/'build.py'))['template']()
    def child(path):
        text=path.read_text(encoding="utf8")
        assert ']]>' not in text
        return (f'<Item class="ModuleScript" referent="Nova{path.stem}"><Properties><string name="Name">{path.stem}</string>'
                '<ProtectedString name="Source"><![CDATA['+text+']]></ProtectedString></Properties></Item>')
    effects=child(HERE/'GravityWell.luau')+child(HERE.parent/'fold-effects/Singularity.luau')
    data=('<Item class="ModuleScript" referent="NovaSkin"><Properties><string name="Name">EventHorizon</string>'
          '<ProtectedString name="Source"><![CDATA['+motion+']]></ProtectedString></Properties>'
          '<Item class="Folder" referent="HorizonParts"><Properties><string name="Name">HorizonParts</string>'
          '</Properties>'+parts+'</Item>'+effects+'</Item>').encode()
    raw=raw[:end]+data+raw[end:]
    def patch(name,marker,edits):
        nonlocal raw
        tag=f'<string name="Name">{name}</string>'.encode()
        hits=[m.start() for m in re.finditer(re.escape(tag),raw)]
        if name=="SkinShapes":
            hits=[i for i in hits if b'function SkinShapes.wear' in raw[raw.rindex(b'<Properties>',0,i):raw.index(b'</Properties>',i)]]
        assert len(hits)==1,name
        i=hits[0]
        start=raw.rindex(b'<Properties>',0,i)
        end=raw.index(b'</Properties>',i)
        m=re.search(rb'<ProtectedString name="Source"><!\[CDATA\[(.*?)\]\]></ProtectedString>',raw[start:end],re.S)
        s=m[1].decode().replace('\r','')
        if marker in s:return
        for anchor,value in edits:
            assert s.count(anchor)==1,(name,anchor)
            s=s.replace(anchor,value)
        assert marker in s and ']]>' not in s
        raw=raw[:start+m.start(1)]+s.encode()+raw[start+m.end(1):]
    sizes=json.dumps(json.loads((HERE/'sizes.json').read_text()),separators=(',',':'))
    raw=raw.replace(b'if id=="skin_nova" then return require(script.Parent.Parent.Trial.EventHorizon).fit(o) end\n    ',b'')
    patch('SkinFit','Shapes.skin_nova=',[
        ('    Shapes.skin_crown=', '    Shapes.skin_nova=require(script.Parent.Parent.Trial.EventHorizon).shape\n    Shapes.skin_crown='),
    ])
    raw=re.sub(rb'    Sizes.skin_nova=.*?\n',b'',raw)
    patch('SkinFit','Sizes.skin_nova=',[('    Sizes=table.clone(Sizes)',
        '    Sizes=table.clone(Sizes)\n    Sizes.skin_nova=game:GetService("HttpService"):JSONDecode([=['+sizes+']=])')])
    patch('SkinFit','EventHorizon).grid()',[
        ('local function gridOf(id)','''local function gridOf(id)
    if id=="skin_nova" and not grids[id] then
        grids[id]=require(script.Parent.Parent.Trial.EventHorizon).grid()
    end'''),
        ('local themed = shape.gun -- a Mythical', '''if id=="skin_nova" then
        local box=placed.Envelope
        result.k=box[2].Z/16.83
        result.origin=box[1]*CFrame.new(0,-.64*result.k,-8.415*result.k)
        result.covers=false
    end
    local themed = shape.gun -- a Mythical''')])
    patch('SkinShapes','Nova.attach(',[
        ('local Checkmate=require','local Nova=require(Root.Trial.EventHorizon)\nlocal Checkmate=require'),
        ('    Checkmate.clear(model)','    Nova.clear(model)\n    Checkmate.clear(model)'),
        ('    Checkmate.step()','    Nova.step()\n    Checkmate.step()'),
        ('if id=="skin_crown" then\n        Checkmate.attach','if id=="skin_nova" then\n        Nova.attach(model,fitted,attach,preview)\n    elseif id=="skin_crown" then\n        Checkmate.attach')])
    patch('PlaneTrails','skin=="skin_nova" and body',[
        ('    if skin=="skin_crown" and body then','''    if skin=="skin_nova" and body then
        return frame:PointToObjectSpace(body.CFrame*(Vector3.new(0,-.75,8.415)*(body.Size.Z/16.83)))
    end
    if skin=="skin_crown" and body then''')])
    patch('RoundRuntime','SetAttribute("NovaStreak"',[
        (' assert(self.engine:lifeStarted(p.identity))',''' assert(self.engine:lifeStarted(p.identity))
 p.model:SetAttribute("NovaStreak",self.engine.round.participants[p.id].streak)'''),
        ('   pilot.model:SetAttribute("Wanted",wanted)','''   local row=self.engine.round and self.engine.round.participants[pilot.id]
   local streak=row and row.streak or 0
   if pilot.model:GetAttribute("NovaStreak")~=streak then pilot.model:SetAttribute("NovaStreak",streak) end
   pilot.model:SetAttribute("Wanted",wanted)''')])
    freeze='    items, skinsByTier, soldTrails = freeze(byID), freeze(byTier), freeze(trails)'
    patch('LooksRules','achievement="nova_legend"',[(freeze,'''    local nova={id="skin_nova",name="Event Horizon",kind="skin",tier="legendary",
        sold=false,source="Gravity Breaker",achievement="nova_legend"}
    assert(not byID[nova.id])
    table.insert(raw.skins,{id=nova.id,name=nova.name,tier=nova.tier,sold=false})
    byID[nova.id]=nova
'''+freeze)])
    patch('HangarCustomize','label="Earn Gravity Breaker"',[
        ('        elseif selected.achievement=="crown_legend" then','''        elseif selected.achievement=="nova_legend" then
            label="Earn Gravity Breaker"
            note="Finish 1,000 matches. Get an 8-fold streak in 150 of them."
        elseif selected.achievement=="crown_legend" then''')])
    # Older ThreeMaps files rendered an extra viewport per tile. Remove only
    # those temporary right-page branches. The left preview stays live.
    for temp in ('''    if (item.id=="trail_nova" or item.id=="singularity") and not mystery then
        require(Root.Trial.EventHorizon.GravityWell).icon(card,item.id=="singularity")
        return
    end
''','''    if item.id=="skin_nova" and not mystery then
        require(Root.Trial.EventHorizon).icon(card)
        return
    end
'''):
        raw=raw.replace(temp.encode(),b'')
    image=json.loads((HERE.parent/'assets/registry.json').read_text())['images']['Looks/HorizonPrints.png']
    assert hashlib.sha256((HERE/'HorizonPrints.png').read_bytes()).hexdigest()==image['sha256']
    raw=re.sub(rb'    \["(?:skin_nova|trail_nova|singularity)"\]=\{"rbxassetid://[0-9]+",[0-9]+,2\},\n',b'',raw)
    cells=''.join(f'    ["{key}"]={{"rbxassetid://{image["id"]}",{x},2}},\n'
                  for key,x in [('skin_nova',2),('trail_nova',342),('singularity',682)])
    patch('HangarCustomize',cells,[('local printIndex={\n','local printIndex={\n'+cells)])
    patch('LooksRules','achievement="nova_rush"',[(freeze,'''    nova.matchingTrail="trail_nova"
    local well={id="trail_nova",name="Gravity Well",kind="trail",tier="legendary",
        sold=false,source="Starbreaker",achievement="nova_rush"}
    assert(not byID[well.id])
    table.insert(raw.trails,{id=well.id,name=well.name,tier=well.tier,sold=false})
    byID[well.id]=well
'''+freeze)])
    row='        ["trail_crown"]=JSONTypes.map({'
    patch('Trails','["trail_nova"]=',[
        (row,'        ["trail_nova"]=JSONTypes.map({["effect"]="gravity_well",["pieces"]=JSONTypes.array({})}),\n'+row)])
    patch('LegendaryTrailEffects','GravityWell).start',[
        ('    if kind=="captured_pieces" then','''    if kind=="gravity_well" then
        require(game.ReplicatedStorage.FlyFightPaper.Trial.EventHorizon.GravityWell).start(s,plane)
        return s
    end
    if kind=="captured_pieces" then'''),
        ('    if s.drawCaptured then','''    if s.drawGravity then
        if not skipDecorativePose(s,now,frame) then s.drawGravity(now,frame,past) end
        return
    end
    if s.drawCaptured then''')])
    patch('HangarTrailPreview','trail.effect=="gravity_well"',[
        ('if trail.effect=="captured_pieces"', 'if trail.effect=="gravity_well" or trail.effect=="captured_pieces"')])
    patch('HangarCustomize','name="Singularity"',[
        ('    {id="royal_stamp",name=', '''    {id="singularity",name="Singularity",source="Gravity Breaker",note="A black hole swallows the plane and bursts."},
    {id="royal_stamp",name='''),
        ('            if selected.achievement=="crown_rush" then','''            if selected.achievement=="nova_rush" then
                note="Pair with Event Horizon to reverse gravity at eight folds."
            elseif selected.achievement=="crown_rush" then'''),
        ('        elseif selected.achievement=="nova_legend" then','''        elseif selected.achievement=="nova_rush" then
            label="Earn Starbreaker"
            note="Finish 500 matches. Get a 5-fold streak in 50 of them."
        elseif selected.achievement=="nova_legend" then'''),
        ('        if chosen=="skin_crown" then','''        if chosen=="skin_nova" then
            note=if owned then "Includes Singularity. Choose it in Fold Effects." else "1,000 matches, 150 with an 8-fold streak. Includes Singularity."
        elseif chosen=="skin_crown" then''')])
    patch('PlaneDeaths','factories.singularity=',[
        ('local factories={}', '''local factories={}
factories.singularity=function(props)
    return require(Root.Trial.EventHorizon.Singularity)(props,Root,myId,solid,remains,script.Parent)
end'''),
        ('local stop=if id=="royal_stamp"', 'local stop=if id=="singularity" then 2.50 elseif id=="royal_stamp"'),
        ('if (id=="royal_stamp" or','if (id=="singularity" or id=="royal_stamp" or'),
        ('time=if id=="royal_stamp"','time=if id=="singularity" then .54 elseif id=="royal_stamp"'),
        ('            elseif id=="royal_stamp" then','''            elseif id=="singularity" then
                at=run.focus
                dist=span*.84*(1-a)+16*a
                tilt=-.40
            elseif id=="royal_stamp" then''')])
    patch('ChaseCamera','plane:GetAttribute("FoldFinish")=="singularity"',[
        ('            if plane:GetAttribute("FoldFinish")=="royal_stamp" then','''            if plane:GetAttribute("FoldFinish")=="singularity" then
                local age=os.clock()-burst
                local pull=math.clamp(age/1.42,0,1)^2
                local shock=math.clamp((age-1.46)/.41,0,1)
                local narrow=math.max(1,1.45*camera.ViewportSize.Y/math.max(camera.ViewportSize.X,1))
                distance=(25-5*pull+10*shock)*narrow
                height=6+pull*2
            elseif plane:GetAttribute("FoldFinish")=="royal_stamp" then''')])
    patch('RoundRuntime','value=="singularity"',[
        ('local testing=(value=="royal"', 'local testing=(value=="singularity" or value=="royal"'),
        ('bot.testFold=testing and (value=="royal"', 'bot.testFold=testing and (value=="singularity" and "singularity" or value=="royal"')])
    patch('DevTools','Test Singularity',[
        ('            { "Test Royal Stamp",','''            { "Test Singularity", function() round("devFoldMe","singularity") end, studio=true, close=true },
            { "Test Royal Stamp",''')])
    # Reuse the server score receipt. A combo only starts at the second fold.
    patch('RoundRuntime','SetAttribute("NovaCombo"',[
        ('   plane:SetAttribute("RexCombo",workspace:GetServerTimeNow())','''   plane:SetAttribute("RexCombo",workspace:GetServerTimeNow())
  elseif row.combo==2 and plane and plane:GetAttribute("Skin")=="skin_nova" and plane:GetAttribute("State")=="FLYING" then
   plane:SetAttribute("NovaCombo",workspace:GetServerTimeNow())''')])
    patch('HangarCustomize','Event Horizon pulls',[
        ('Pair with Event Horizon to reverse gravity at eight folds.',
         'Event Horizon pulls planets back on combos or 8 folds.')])
    return raw
