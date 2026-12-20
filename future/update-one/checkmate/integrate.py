"""Only called for the Update 1 ThreeMaps export, after the other shape skins."""
from pathlib import Path
import json
import re
import runpy

HERE=Path(__file__).resolve().parent

def captured():
    # Script-free Creator Store pieces. Only retain the visual mesh and native bounds.
    ids=json.loads((HERE.parent/'assets/registry.json').read_text())['meshes']
    code=(HERE/'CapturedPieces.luau').read_text(encoding='utf8')
    assert ']]>' not in code
    xml='<Item class="ModuleScript" referent="CapturedPieces"><Properties><string name="Name">CapturedPieces</string>'
    xml+='<ProtectedString name="Source"><![CDATA['+code+']]></ProtectedString></Properties>'
    for name,xyz in [('Knight',(3.413397,5.839684,3.413397)),('Pawn',(2.485003,4.988609,2.485004)),('Rook',(3.416811,5.9985,3.416811))]:
        dims=''.join(f'<{key}>{v}</{key}>' for key,v in zip('XYZ',xyz))
        mesh=ids['CapturedPieces/'+name]
        xml+=(f'<Item class="MeshPart" referent="Captured{name}"><Properties><string name="Name">{name}</string>'
              f'<Content name="MeshContent"><uri>rbxassetid://{mesh}</uri></Content>'
              f'<Vector3 name="size">{dims}</Vector3><Vector3 name="InitialSize">{dims}</Vector3>'
              '<bool name="Anchored">true</bool><bool name="CanCollide">false</bool><bool name="CanTouch">false</bool>'
              '<bool name="CanQuery">false</bool><bool name="CastShadow">false</bool><bool name="Massless">true</bool>'
              '<token name="CollisionFidelity">2</token></Properties></Item>')
    return xml+'</Item>'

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
        assert raw[i:stop].count(b'<Item class="ModuleScript"')==1+raw[i:stop].count(b'referent="CapturedPieces"')
        assert b'<string name="Name">CheckmateParts</string>' in raw[i:stop]
        raw=raw[:i]+raw[stop:]
    i=raw.index(b'<Item class="ModuleScript" referent="ApprovedShredderFlight">')
    parts=runpy.run_path(str(HERE/'build.py'))['template']()
    motion=(HERE/'Flight.luau').read_text(encoding="utf8")
    assert ']]>' not in motion
    data=('<Properties><string name="Name">Checkmate</string>'
        '<ProtectedString name="Source"><![CDATA['+motion+']]></ProtectedString></Properties>'
        '<Item class="Folder" referent="CheckmateParts"><Properties><string name="Name">CheckmateParts</string>'
        '</Properties>'+parts+'</Item>'+captured()+'</Item>').encode()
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
    if item.id=="trail_crown" then require(Root.Trial.Checkmate.CapturedPieces).icon(card) return end
    if item.id=="skin_crown" then require(Root.Trial.Checkmate).icon(card) return end''')])
    patch('LooksRules','achievement="crown_rush"',[
        (anchor,'''    queen.matchingTrail="trail_crown"
    local captured={id="trail_crown",name="Captured Pieces",kind="trail",tier="legendary",
        sold=false,source="Crown Chaser",achievement="crown_rush"}
    assert(not byID[captured.id])
    table.insert(raw.trails,{id=captured.id,name=captured.name,tier=captured.tier,sold=false})
    byID[captured.id]=captured
'''+anchor)])
    row='        ["trail_ink"]=JSONTypes.map({'
    patch('Trails','["trail_crown"]=',[
        (row,'        ["trail_crown"]=JSONTypes.map({["effect"]="captured_pieces",["pieces"]=JSONTypes.array({})}),\n'+row)])
    patch('LegendaryTrailEffects','CapturedPieces).start',[
        ('    if kind=="paper_scraps" then','''    if kind=="captured_pieces" then
        require(game.ReplicatedStorage.FlyFightPaper.Trial.Checkmate.CapturedPieces).start(s,plane)
        return s
    end
    if kind=="paper_scraps" then'''),
        ('    if s.mythical then\n        -- Keep native emitters', '''    if s.drawCaptured then
        if not skipDecorativePose(s,now,frame) then s.drawCaptured(now,frame,past) end
        return
    end
    if s.mythical then
        -- Keep native emitters''')])
    patch('HangarTrailPreview','trail.effect=="captured_pieces"',[
        ('if trail.effect=="paper_scraps"', 'if trail.effect=="captured_pieces" or trail.effect=="paper_scraps"')])
    patch('HangarCustomize','label="Earn Grandmaster"',[
        ('        elseif selected.achievement=="ink_legend" then','''        elseif selected.achievement=="crown_legend" then
            label="Earn Grandmaster"
            note="Win 300 matches, including 75 free-for-all wins."
        elseif selected.achievement=="ink_legend" then''')])
    # An earlier export repeated the Grandmaster caption. Keep one of each hint.
    grand='''        elseif selected.achievement=="crown_legend" then
            label="Earn Grandmaster"
            note="Win 300 matches, including 75 free-for-all wins."
'''
    raw=raw.replace((grand+grand).encode(),grand.encode())
    patch('HangarCustomize','label="Earn Crown Chaser"',[
        (grand,grand+'''        elseif selected.achievement=="crown_rush" then
            label="Earn Crown Chaser"
            note="Win 150 matches, including 25 free-for-all wins."
'''),
        ('            if selected.achievement=="ink_rush" then', '''            if selected.achievement=="crown_rush" then
                note="Pair with Checkmate for a burst on each queen slam."
            elseif selected.achievement=="ink_rush" then''')])
    return raw
