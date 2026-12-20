"""Only called for the Update 1 ThreeMaps export, after the other shape skins."""
from pathlib import Path
import re
import runpy

HERE=Path(__file__).resolve().parent

def apply(raw):
    assert b'ApprovedShredderFlight' in raw and b'<string name="Name">MapRotation</string>' in raw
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
    start=b'<Item class="ModuleScript" referent="CheckmateSkin">'
    end=b'<!-- end CheckmateSkin -->'
    if start in raw:
        i=raw.index(start)
        # Studio expands native parts and removes XML comments when saving.
        stop=raw.index(b'<Item class="ModuleScript" referent="ApprovedShredderFlight">',i)
        assert raw[i:stop].count(b'<Item class="ModuleScript"')==1
        assert b'<string name="Name">CheckmateParts</string>' in raw[i:stop]
        raw=raw[:i]+raw[stop:]
    i=raw.index(b'<Item class="ModuleScript" referent="ApprovedShredderFlight">')
    parts=runpy.run_path(str(HERE/'build.py'))['template']()
    motion=(HERE/'Flight.luau').read_text(encoding="utf8")
    assert ']]>' not in motion
    data=('<Properties><string name="Name">Checkmate</string>'
        '<ProtectedString name="Source"><![CDATA['+motion+']]></ProtectedString></Properties>'
        '<Item class="Folder" referent="CheckmateParts"><Properties><string name="Name">CheckmateParts</string>'
        '</Properties>'+parts+'</Item></Item>').encode()
    raw=raw[:i]+start+data+end+raw[i:]
    patch('SkinFit','Shapes.skin_crown=',[
        ('    Shapes.skin_ink=', '    Shapes.skin_crown=require(script.Parent.Parent.Trial.Checkmate).shape\n    Shapes.skin_ink='),
        ('if id=="skin_ink" then return require','if id=="skin_crown" then return require(script.Parent.Parent.Trial.Checkmate).fit(o) end\n    if id=="skin_ink" then return require')])
    patch('SkinShapes','Checkmate.attach(',[
        ('local Shredder=require','local Checkmate=require(Root.Trial.Checkmate)\nlocal Shredder=require'),
        ('    Shredder.clear(model)','    Checkmate.clear(model)\n    Shredder.clear(model)'),
        ('    Shredder.step(t,eye,near)','    Checkmate.step()\n    Shredder.step(t,eye,near)'),
        ('if id=="skin_ink" then\n        Shredder.attach','if id=="skin_crown" then\n        Checkmate.attach(model,fitted,attach,preview)\n    elseif id=="skin_ink" then\n        Shredder.attach')])
    outlet="Vector3.new(0,-(body.Size.Y*.5-.60),body.Size.Z*.5)"
    for former in ["Vector3.new(0,-.005,7.175)*(body.Size.Z/14.07)","Vector3.new(0,-.585,8.415)*(body.Size.Z/16.83)"]:
        if former.encode() in raw:
            patch('PlaneTrails',outlet,[(former,outlet)])
    patch('PlaneTrails','skin=="skin_crown" and body',[
        ('    if skin=="skin_ink" and body then',f"""    if skin=="skin_crown" and body then
        return frame:PointToObjectSpace(body.CFrame*{outlet})
    end
    if skin=="skin_ink" and body then""")])
    patch('RoundRuntime','SetAttribute("CheckmateHit"',[
        ('   winner.lastFoldPrint=', '''   if winner.model and winner.model:GetAttribute("Skin")=="skin_crown" then
    winner.model:SetAttribute("CheckmateHit",workspace:GetServerTimeNow())
   end
   winner.lastFoldPrint=''')])
    anchor='    items, skinsByTier, soldTrails = freeze(byID), freeze(byTier), freeze(trails)'
    patch('LooksRules','achievement="crown_legend"',[(anchor,'''    local queen={id="skin_crown",name="Checkmate",kind="skin",tier="legendary",
        sold=false,source="Grandmaster",achievement="crown_legend"}
    assert(not byID[queen.id])
    table.insert(raw.skins,{id=queen.id,name=queen.name,tier=queen.tier,sold=false})
    byID[queen.id]=queen
'''+anchor)])
    patch('HangarCustomize','Checkmate).icon(card)',[
        ('local function printCard(ctx,card,item,slot,mystery)','''local function printCard(ctx,card,item,slot,mystery)
    if item.id=="skin_crown" then require(Root.Trial.Checkmate).icon(card) return end''')])
    patch('HangarCustomize','label="Earn Grandmaster"',[
        ('        elseif selected.achievement=="ink_legend" then','''        elseif selected.achievement=="crown_legend" then
            label="Earn Grandmaster"
            note="Win 300 matches, including 75 free-for-all wins."
        elseif selected.achievement=="ink_legend" then''')])
    return raw
