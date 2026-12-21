"""Bind the local Event Horizon draft into the isolated ThreeMaps build only."""
from pathlib import Path
import re
import json
import runpy

HERE=Path(__file__).resolve().parent

def apply(raw):
    anchor=b'<Item class="ModuleScript" referent="CheckmateSkin">'
    end=raw.index(anchor)
    tag=b'<string name="Name">EventHorizon</string>'
    if tag in raw:
        i=raw.rindex(b'<Item class="ModuleScript"',0,raw.index(tag))
        assert i<end and raw[i:end].count(b'<Item class="ModuleScript"')==1
        assert b'<string name="Name">HorizonParts</string>' in raw[i:end]
        raw=raw[:i]+raw[end:]
        end=i
    motion=(HERE/'Flight.luau').read_text(encoding="utf8")
    assert ']]>' not in motion
    parts=runpy.run_path(str(HERE/'build.py'))['template']()
    data=('<Item class="ModuleScript" referent="NovaSkin"><Properties><string name="Name">EventHorizon</string>'
          '<ProtectedString name="Source"><![CDATA['+motion+']]></ProtectedString></Properties>'
          '<Item class="Folder" referent="HorizonParts"><Properties><string name="Name">HorizonParts</string>'
          '</Properties>'+parts+'</Item></Item>').encode()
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
    patch('HangarCustomize','EventHorizon).icon(card)',[
        ('    local print=printIndex[item.id]','''    if item.id=="skin_nova" and not mystery then
        require(Root.Trial.EventHorizon).icon(card)
        return
    end
    local print=printIndex[item.id]''')])
    return raw
