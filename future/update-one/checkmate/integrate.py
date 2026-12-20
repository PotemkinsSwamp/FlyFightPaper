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
    import hashlib
    image=json.loads((HERE.parent/'assets/registry.json').read_text())['images']['Looks/CheckmatePrints.png']
    assert hashlib.sha256((HERE/'CheckmatePrints.png').read_bytes()).hexdigest()==image['sha256']
    art='rbxassetid://'+image['id']
    # Rebind all three crops together. The previous preview had a live queen thumbnail.
    raw=re.sub(rb'    \["(?:skin_crown|trail_crown|royal_stamp)"\]=\{"rbxassetid://[0-9]+",[0-9]+,2\},\n',b'',raw)
    rows=''.join(f'    ["{key}"]={{"{art}",{x},2}},\n' for key,x in [('skin_crown',2),('trail_crown',342),('royal_stamp',682)])
    patch('HangarCustomize','["royal_stamp"]={',[
        ('    ["oof"]={',rows+'    ["oof"]={')])
    raw=raw.replace(b'dist=span*.84*(1-a)+11.8*a',b'dist=span*.84*(1-a)+13.25*a')
    patch('HangarCustomize','name="Royal Stamp"',[
        ('    {id="cut_to_pieces",name=', '''    {id="royal_stamp",name="Royal Stamp",source="Grandmaster",note="The queen stamps the plane flat. Checkmate!"},
    {id="cut_to_pieces",name='''),
        ('        if chosen=="skin_ink" then','''        if chosen=="skin_crown" then
            note=if owned then "Includes Royal Stamp. Choose it in Fold Effects." else "Win 300 matches, 75 in free-for-all. Includes Royal Stamp."
        elseif chosen=="skin_ink" then''')])
    # Replace the embedded renderer on every bind, including revisions after playtests.
    start=b'-- ROYAL_STAMP_BEGIN'
    end=b'-- ROYAL_STAMP_END'
    if start in raw:
        i=raw.index(start)
        raw=raw[:i]+raw[raw.index(end,i)+len(end)+1:]
    body=(HERE.parent/'fold-effects/RoyalStamp.luau').read_bytes().replace(b'\r',b'')
    assert b']]>' not in body
    pos=raw.index(b'-- SHREDDER_END\nlocal function acquire(id,now)')+len(b'-- SHREDDER_END\n')
    raw=raw[:pos]+start+b'\nfactories.royal_stamp=function(props)\n'+body+b'\nend\n'+end+b'\n'+raw[pos:]
    patch('PlaneDeaths','id=="royal_stamp" then 2.54',[
        ('local stop=if id=="cut_to_pieces"','local stop=if id=="royal_stamp" then 2.54 elseif id=="cut_to_pieces"'),
        ('if (id=="cut_to_pieces" or','if (id=="royal_stamp" or id=="cut_to_pieces" or'),
        ('time=if id=="cut_to_pieces"','time=if id=="royal_stamp" then 1.30 elseif id=="cut_to_pieces"'),
        ('            elseif id=="cut_to_pieces" then','''            elseif id=="royal_stamp" then
                at=run.focus
                dist=span*.84*(1-a)+13.25*a
                tilt=-.42
            elseif id=="cut_to_pieces" then''')])
    patch('ChaseCamera','plane:GetAttribute("FoldFinish")=="royal_stamp"',[
        ('            if plane:GetAttribute("FoldFinish")=="oof" then','''            if plane:GetAttribute("FoldFinish")=="royal_stamp" then
                local age=os.clock()-burst
                local wind=math.clamp(age/.46,0,1)
                local crash=math.max(0,age-1.13)
                local hit=if age>=1.13 and not Root:GetAttribute("ReducedShake") then math.exp(-6*crash) else 0
                local narrow=math.max(1,1.45*camera.ViewportSize.Y/math.max(camera.ViewportSize.X,1))
                distance=(24+4*wind-3*hit)*narrow
                height=6+2*wind+2*math.clamp(crash*3,0,1)
            elseif plane:GetAttribute("FoldFinish")=="oof" then''')])
    patch('RoundRuntime','value=="royal"',[
        ('local testing=(value=="oof"', 'local testing=(value=="royal" or value=="oof"'),
        ('bot.testFold=testing and (value=="oof"', 'bot.testFold=testing and (value=="royal" and "royal_stamp" or value=="oof"')])
    patch('DevTools','Test Royal Stamp',[
        ('            { "Test Oof!",','''            { "Test Royal Stamp", function() round("devFoldMe","royal") end, studio=true, close=true },
            { "Test Oof!",''')])
    return raw
