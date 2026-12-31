"""Apply approved art and streaming settings to the offline ThreeMaps export. No cloud place API."""
from pathlib import Path
import argparse, hashlib, json, re
from xml.etree import ElementTree as ET

HERE=Path(__file__).resolve().parent
WORK=HERE.parents[3]
PLACE=WORK.parent/'science-lab/FlightTest/ThreeMaps-FlightTest.rbxlx'
records=json.loads((HERE/'registry.json').read_text())
images={k:'rbxassetid://'+v['id'] for k,v in records['images'].items()}
meshes={k:'rbxassetid://'+v for k,v in records['meshes'].items()}
base="rbxasset://textures/firstfold_vault_paper/"
plush="CursedPlush/Felt-127a8fc18880/"
rex="WindUpRex/Tin-36cedd023a4f/"
paw=plush+"paw-3f26aa0ba3a4/"

def quoted(s):
    return json.dumps(s,ensure_ascii=True)

def lookup(items):
    return "{"+",".join("["+quoted(k)+"]="+quoted(v) for k,v in sorted(items.items()))+"}"

def group(prefix):
    return lookup({k[len(prefix):]:v for k,v in images.items() if k.startswith(prefix)})

def pieces(prefix):
    return lookup({k.split('/')[1]:v for k,v in meshes.items() if k.startswith(prefix+'/')})

def promote_trail(name,s):
    if name=='ChestOpening':
        return s.replace(base+'LooseThreads/Card.png',images['LooseThreads/Card.png'])
    assert name=='LegendaryTrailEffects'
    ids={k.split('/')[1]+".mesh":v for k,v in meshes.items() if k.startswith('LooseThreads/')}
    ids.update({k.split('/')[1]:v for k,v in images.items() if k.startswith('LooseThreads/')})
    assert len(ids)==11
    for old,new in [
        ('local uri="'+base+'LooseThreads/"','local yarnAssets='+lookup(ids)),
        ('uri.."Button.mesh"','yarnAssets["Button.mesh"]'),
        ('uri.."Polish"..tostring((i-1)%3+1)..".png"','yarnAssets["Polish"..tostring((i-1)%3+1)..".png"]'),
        ('Content.fromUri(uri..file)','Content.fromUri(yarnAssets[file])'),
        ('uri.."Wool.png"','yarnAssets["Wool.png"]'),
        ('uri..(lit and "Curse.png" or "Wool.png")','yarnAssets[lit and "Curse.png" or "Wool.png"]'),
    ]:
        assert s.count(old)==1,old
        s=s.replace(old,new)
    return s

def bind(name,s):
    def sub(a,b):
        nonlocal s
        assert s.count(a)==1,(name,a,s.count(a))
        s=s.replace(a,b)
    def span(a,b,text):
        nonlocal s
        i=s.index(a)
        j=s.index(b,i+len(a))
        s=s[:i]+text+s[j:]
    if name=='SkinShapes':
        sub('p.Texture=texture:gsub("Fleece%.png$",name..".png")',
            'p.Texture=if name=="Core" then '+quoted(images[paw+'Core.png'])+' else '+quoted(images[paw+'Aura.png']))
        span('local cloth,loading,failed,images','function Plush.finish(part)','')
        span('    part.TextureID=base.."Plush.png"','local function ease(f)', '''    part.TextureID='''+quoted(images[plush+'Plush.png'])+'''
    part.Material=Enum.Material.Fabric
    part.Color=Color3.new(1,1,1)
    part.Reflectance=0
    script:WaitForChild("PlushMaterial"):Clone().Parent=part
end

''')
        span('-- A single material is shared','local function ease(x)','''function Rex.finish(part)
    script:WaitForChild("RexMaterial"):Clone().Parent=part
end

''')
        models={}
        for model,v in meshes.items():
            kind,key=model.split('/')
            if kind in ('Plush','Paws','Rex'):
                models[dict(Plush='Plush_',Paws='Plush_'+paw.split('/')[-2]+'/',Rex='Rex')[kind]+key]=v
        span('local function meshOf(id)','\twhile meshes[id]',"local toyMeshes="+lookup(models)+"\nlocal function meshOf(id)\n")
        span('Content.fromUri(if localPlush then',', { CollisionFidelity','Content.fromUri(toyMeshes[id] or "rbxassetid://" .. id)')
    elif name=='CombatEffects':
        sub('local path="'+base+paw+'"','local ghostMeshes='+pieces("Ghost"))
        sub('"PALM_CORE"',quoted(images[paw+'Core.png']))
        s=s.replace('"PALM_AURA"',quoted(images[paw+'Aura.png']))
        sub('path..v.id..".mesh"','ghostMeshes[v.id]')
        s=s.replace('path.."Spirit.png"',quoted(images[paw+'Spirit.png']))
    elif name=='PlaneDeaths':
        sub('local asset="'+base+plush+'"','')
        sub('asset.."tuft.mesh"',quoted(meshes['Plush/tuft']))
        sub('asset.."Plush.png"',quoted(images[plush+'Plush.png']))
    elif name=='LegendaryTrailEffects':
        sub('local uri="'+base+'SnapAttack/"','local clockParts='+pieces('Clockwork'))
        sub('Content.fromUri(uri..name..".mesh")','Content.fromUri(clockParts[name])')
        sub('uri.."Brass.png"',quoted(images['SnapAttack/Brass.png']))
        sub('q.p.CFrame=p*rot\n','q.p.CFrame=p*rot*CFrame.Angles(0,math.pi,0)\n')
        sub('local felt="'+base+plush+'"','')
        sub('felt.."tuft.mesh"',quoted(meshes['Plush/tuft']))
        sub('felt.."Plush.png"',quoted(images[plush+'Plush.png']))
        s=promote_trail(name,s)
    elif name=='RankSheet':
        sub('"'+base+'RaisedRank"..tier..".png"','('+group('RaisedRank')+')[tier..".png"]')
    elif name=='PlaneLooks':
        sub('"'+base+'Playmat/"..layer.name..".png"','('+group('Playmat/')+')[layer.name..".png"]')
    elif name=='PassBoard':
        key='Previews/EmoteProps.png'
        entry=records['images'].get(key)
        if entry and entry['sha256']==hashlib.sha256((HERE.parent/'emote-prints'/'Props.png').read_bytes()).hexdigest():
            sub('rbxasset://textures/flighttest_preview/EmoteProps.png',images[key])
        sub('"'+base+'Flight"',group('Flight'))
        sub('prefix..asset..".png"','assert(prefix[asset..".png"],asset)')
        sub('"'+base+'"..folder.."/Icon.png"','('+lookup({k[:-9]:v for k,v in images.items() if k.endswith('/Icon.png')})+')[folder]')
    elif name=='ToyboxScene':
        s=re.sub(r'prefix\.\.("[A-Za-z]+\.png")',r'prefix[\1]',s)
    elif name in ('PilotCard','PilotAlbum','ProfileView'):
        s=s.replace('"'+base+'Album"',group('Album'))
        for var in ['Card.path','path','deskPath']:
            s=s.replace(var+'..style.file..".png"',var+'[style.file..".png"]')
            s=s.replace(var+'.."Profile_"..theme.key..".png"',var+'["Profile_"..theme.key..".png"]')
            s=re.sub(r'(?<!\w)'+re.escape(var)+r'\.\.("[A-Za-z-]+\.png"|\([^)\n]+\.png"\))',lambda m:var+'['+m[1]+']',s)
    elif name=='LabPrints':
        span('-- One local atlas','    if setArt then','local function printRoom(setArt)\n    local content=Content.fromUri("'+images['LabPrint.png']+'")\n')
    elif name=='Blizzard':
        span('local ok=pcall(function()\n\t\tlocal chunks','\nend\n\nfunction Blizzard.range',
             'setArt(Content.fromUri("'+images['SnowNotice.png']+'"))')
    elif name=='SnowStudy':
        sub('local assets = game:GetService("AssetService")','')
        sub('local built, meshes = {}, {}','local built = {}')
        sub('local function decode(source)',(HERE/'SnowContact.luau').read_text()+'\nlocal function decode(source)')
        sub('for i=1,#source:GetChildren() do','for i=1,#source:GetChildren()-1 do')
        span('    local v,n,c,palette','    part.Name=source.Name','''    local result=snowContact(b,nv,nf)
    local part=source:WaitForChild("SnowSurface"):Clone()
''')
        sub('    for _,mesh in meshes do mesh:Destroy() end','')
        sub('    table.clear(meshes)','')
    elif name=='Powder':
        sub('item.mesh:RaycastLocal(origin,direction)','item.mesh(origin,direction)')
    for k,v in images.items():
        s=s.replace(quoted(base+k),quoted(v))
    assert base not in s and ']]>' not in s,name
    return s

def surface(name,folder,fields):
    p='<string name="Name">'+name+'</string>'
    for key,filename in fields.items():
        asset=images[folder+filename+'.png']
        p+=f'<Content name="{key}Content"><uri>{asset}</uri></Content>'
    p+='<float name="EmissiveStrength">0</float>'
    return f'<Item class="SurfaceAppearance" referent="Approved{name}"><Properties>{p}</Properties></Item>'

def snow_part(name):
    size=records['winterSize'][name]
    vector=''.join(f'<{axis}>{value}</{axis}>' for axis,value in zip('XYZ',size))
    uri=meshes['Winter/'+name]
    return f'''<Item class="MeshPart" referent="ApprovedSnow_{name}"><Properties>
        <string name="Name">SnowSurface</string><bool name="Anchored">true</bool>
        <bool name="CanCollide">false</bool><bool name="CanQuery">false</bool><bool name="CanTouch">false</bool>
        <Content name="MeshContent"><uri>{uri}</uri></Content>
        <Vector3 name="InitialSize">{vector}</Vector3><Vector3 name="size">{vector}</Vector3>
        </Properties></Item>'''

def sources(blob):
    found={}
    for m in re.finditer(rb'<ProtectedString name="Source"><!\[CDATA\[(.*?)\]\]></ProtectedString>',blob,re.S):
        i=blob.rfind(b'<Item class=',0,m.start())
        end=blob.index(b'</Properties>',m.end())+len(b'</Properties>')
        props=blob[i:end]
        match=re.search(rb'<string name="Name">([^<]+)</string>',props)
        if not match: continue
        name=match[1].decode()
        if name in ('Powder','LabPrints','SnowStudy','Blizzard','ToyboxScene','PilotAlbum') or base.encode() in m[1]:
            assert name not in found,name
            found[name]=(m.start(1),m.end(1),end)
    return found

def shredder(raw):
    import runpy
    apply=runpy.run_path(str(HERE.parent/'paper-shredder/integrate.py'))['apply']
    render=runpy.run_path(str(HERE.parent/'performance/tune.py'))['apply']
    from refresh_beta import apply as refresh
    from mirror import apply as bring_current
    result=bring_current(refresh(render(apply(intake(raw)))))
    update_prints=runpy.run_path(str(HERE.parent/'looks/install.py'))['bind_skin_cells']
    result=update_prints(result,records['images']['Looks/SkinPrints.png'])
    # One immutable template for all seven hard parts. Paper keeps the opponent's print.
    material=b'<string name="Name">ShredderMaterial</string>'
    if material not in result:
        pos=result.index(b'<string name="Name">Shredder</string>')
        pos=result.index(b'</Properties>',pos)+len(b'</Properties>')
        pack=surface('ShredderMaterial','Shredder/Finish/',
                     dict(ColorMap='Shell',MetalnessMap='Metal',RoughnessMap='Satin'))
        result=result[:pos]+pack.encode()+result[pos:]
    assert result.count(material)==1
    result=runpy.run_path(str(HERE.parent/"checkmate/integrate.py"))["apply"](result)
    result=runpy.run_path(str(HERE.parent/"event-horizon/integrate.py"))["apply"](result)
    from sync_beta import apply as sync
    return sync(runpy.run_path(str(HERE.parent/"flight_orbit.py"))["refresh"](result))

def intake(raw):
    """Place the approved intake in Trial. Never include draft body art."""
    folder=HERE.parent/'paper-shredder'
    code=(folder/'Intake.luau').read_text(encoding='utf8')
    data=json.loads((folder/'index.json').read_text())
    data['hull']=json.loads((folder/'Hull.json').read_text())
    data['shaped']['skin_ink']=images['Shredder/Finish/Shell.png']
    code=code.replace('SHREDDER_INDEX',json.dumps(data,separators=(',',':')))
    code=code.replace('SHREDDER_MESHES',pieces('Shredder')).replace('SHREDDER_STOCK',quoted(images['Shredder/stock.png']))
    assert 'SHREDDER_' not in code and ']]>' not in code
    tag=b'<string name="Name">Shredder</string>'
    if tag in raw:
        assert raw.count(tag)==1
        at=raw.index(tag)
        end=raw.index(b'</Properties>',at)
        start=raw.rindex(b'<Properties>',0,at)
        match=re.search(rb'<ProtectedString name="Source">(.*?)</ProtectedString>',raw[start:end],re.S)
        assert match
        return raw[:start+match.start(1)]+b'<![CDATA['+code.encode()+b']]>'+raw[start+match.end(1):]
    parent=b'<string name="Name">Trial</string>'
    assert raw.count(parent)==1
    at=raw.index(b'</Properties>',raw.index(parent))+len(b'</Properties>')
    entry=b'<Item class="ModuleScript" referent="ApprovedShredder"><Properties>'+tag+b'<ProtectedString name="Source"><![CDATA['+code.encode()+b']]></ProtectedString></Properties></Item>'
    return raw[:at]+entry+raw[at:]

def streaming(raw):
    """Restore First Fold's streaming contract after the local map composer."""
    changes=[]
    def setting(at,tag,key,value):
        end=raw.index(b'</Properties>',at)
        label=b'<'+tag+b' name="'+key+b'">'
        assert raw.count(label,at,end)==1,key
        start=raw.index(label,at,end)+len(label)
        stop=raw.index(b'</'+tag+b'>',start,end)
        if raw[start:stop]!=value:
            changes.append((start,stop,value))

    at=raw.index(b'<Item class="Workspace"')
    setting(at,b'bool',b'StreamingEnabled',b'true')
    setting(at,b'int',b'StreamingMinRadius',b'64')
    setting(at,b'int',b'StreamingTargetRadius',b'1024')
    # Only the two active roots. The parked room contains namesakes.
    depth=0
    roots=set()
    for m in re.compile(rb'<Item class="([^"]+)"|</Item>').finditer(raw,at):
        if not m[1]:
            depth-=1
            if not depth:break
            continue
        if depth==1 and m[1]==b'Model':
            end=raw.index(b'</Properties>',m.end())
            prop=raw[m.end():end]
            for name in (b'Arena',b'CityRug'):
                if b'<string name="Name">'+name+b'</string>' in prop:
                    assert name not in roots
                    roots.add(name)
                    # PersistentPerPlayer. FlightService.sendTown adds each
                    # pilot when ready, and MapRotation retains these roots.
                    setting(m.end(),b'token',b'ModelStreamingMode',b'3')
        depth+=1
    assert roots=={b'Arena',b'CityRug'},roots
    if not changes:return raw
    chunks=[]
    i=0
    for start,stop,value in sorted(changes):
        chunks.extend((raw[i:start],value))
        i=stop
    return b''.join(chunks+[raw[i:]])

def build(raw):
    raw=streaming(raw)
    # The legacy stage before this pin contains old rendering substitutions
    # and a test mirror. Never put those back over the current shared game.
    if b'<string name="Name">EffectThrift</string>' in raw:
        from sync_beta import apply as sync
        assert b'ApprovedPlushMaterial' in raw and raw.count(b'ApprovedSnow_')==44
        result=sync(raw)
        checkpoint(result)
        return result
    if b'ApprovedPlushMaterial' in raw:
        assert raw.count(b'ApprovedSnow_')==44 and base.encode() not in raw
        return shredder(raw)
    edits=[]
    found=sources(raw)
    expected={'Powder','LabPrints','SnowStudy','Blizzard','ToyboxScene','PilotAlbum','PassBoard','PassTitles',
              'RankSheet','ProfileView','PilotCard','SkinShapes','PlaneDeaths','PlaneLooks','LooksRules',
              'LegendaryTrailEffects','DeskBallot','CombatEffects','ChestOpening'}
    assert found.keys()==expected,expected.symmetric_difference(found)
    for name,(a,b,end) in found.items():
        new=bind(name,raw[a:b].decode().replace('\r\n','\n'))
        edits.append((a,b,new.encode()))
        if name=='SkinShapes':
            models=surface('RexMaterial',rex,dict(ColorMap='Tin',NormalMap='Relief',RoughnessMap='Gloss',MetalnessMap='Metal'))
            models+=surface('PlushMaterial',plush,dict(ColorMap='Plush',NormalMap='Pile',RoughnessMap='Soft',MetalnessMap='Metal',EmissiveMask='Pulse'))
            edits.append((end,end,models.encode()))
    for name in records['winterSize']:
        tag=f'<Item class="Folder" referent="SnowStudy_{name}">'.encode()
        pos=raw.index(tag,found['SnowStudy'][2])
        end=raw.index(b'</Properties>',pos)+len(b'</Properties>')
        edits.append((end,end,snow_part(name).encode()))
    parts=[]
    cursor=0
    for start,end,data in sorted(edits):
        assert start>=cursor
        parts.extend([raw[cursor:start],data])
        cursor=end
    parts.append(raw[cursor:])
    updated=b''.join(parts)
    assert updated.count(b'ApprovedSnow_')==44
    return shredder(updated)


def stage(raw):
    """The rehearsal writes unescaped source via ElementTree rather than Studio CDATA."""
    if b'ApprovedPlushMaterial' in raw:
        raise ValueError('Staged input is already bound')
    # Normalize script bodies and preserve the rest of the serialized place.
    from xml.sax.saxutils import unescape
    def fix(match):
        body=match[1]
        if body.startswith(b'<![CDATA['):
            return match[0]
        text=unescape(body.decode()).encode()
        assert b']]>' not in text
        return b'<ProtectedString name="Source"><![CDATA['+text+b']]></ProtectedString>'
    return build(re.sub(rb'<ProtectedString name="Source">(.*?)</ProtectedString>',fix,raw,flags=re.S))

def checkpoint(raw):
    """Run after approval on the saved place, before starting another feature."""
    assert b'<Item class="KeyframeSequence"' not in raw, 'Embedded animation draft left in ThreeMaps'
    stock=(b'fonts/',b'sounds/',b'sky/',b'textures/particles/',b'textures/ui/',b'textures/sky/')
    builtins={b'whiteCircle.png',b'TrowelTexture.png',b'bombtex.png',b'rocketlaunchertex.png',
              b'face.png',b'SlingshotTexture.png',b'SwordTexture.png',b'PaintballGunTex128.png'}
    # Mesh container IDs are for importing only. Check the child IDs in play.
    ids=set(re.findall(rb'(?<![0-9])[0-9]{8,}(?![0-9])',raw))
    for kind in ('images','meshes','audio','animations'):
        for name,record in records[kind].items():
            asset=record if kind=='meshes' else record['id']
            assert asset.encode() in ids, (kind,name,'registered but absent from saved build')
    paths=set(re.findall(rb'rbxasset://([A-Za-z0-9_./@%-]+)',raw))
    pending={p for p in paths if not p.startswith(stock) and p not in {b'textures/'+x for x in builtins}}
    assert not pending, ('Check local Studio paths before moving on',sorted(pending))

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--checkpoint',action='store_true')
    parser.add_argument('--published',action='store_true')
    parser.add_argument('--apply',action='store_true')
    parser.add_argument('--staged',action='store_true')
    args=parser.parse_args()
    if args.published and not args.checkpoint:parser.error('--published requires --checkpoint')
    assert WORK.name=='update-one' and PLACE.name=='ThreeMaps-FlightTest.rbxlx'
    lock=PLACE.with_suffix('.rbxlx.lock')
    staged=PLACE.with_suffix('.building')
    source=staged if args.staged else PLACE
    tmp=PLACE.with_suffix('.binding')
    if args.staged and PLACE.exists():
        assert staged.stat().st_mtime_ns>PLACE.stat().st_mtime_ns,'Refresh the rehearsal first'
    before=hashlib.sha256(PLACE.read_bytes()).digest()
    raw=source.read_bytes()
    if args.checkpoint:
        from parity import audit
        audit(raw, report=True,published=args.published)
    result=stage(raw) if args.staged else build(raw)
    assert b'ffp_plush/' not in result, 'Refresh the local Plush recordings from the registry'
    for key,record in records['audio'].items():
        if key.startswith('CursedPlush/'):
            marker='plush_'+Path(key).stem+'={'+record['id']+','
            assert marker.encode() in result,key
    for key in (b'mint_review/',b'crane_folds/',b'MINT_ASSETS',b'CRANE_ASSETS'):
        assert key not in result, key
    for key,record in records['animations'].items():
        assert ('<string name="Name">'+key+'Clip</string>').encode() not in result,key+' still has a local draft'
        assert ('["'+key+'"] = "rbxassetid://'+record['id']+'"').encode() in result,key
    for key,uri in {**images,**meshes}.items():
        if key.startswith(('Folds/','PaperFinishes/')):
            assert uri.encode() in result,key
    if args.checkpoint:
        assert not args.staged and not args.apply and result==raw, 'Check the saved place after applying approved assets'
        checkpoint(result)
    print('ThreeMaps, asset check passed',len(result))
    if args.apply and raw!=result:
        assert not lock.exists() and not tmp.exists()
        with tmp.open('xb') as dest:dest.write(result)
        try:
            for _,v in ET.iterparse(tmp):v.clear()
            assert not lock.exists() and hashlib.sha256(PLACE.read_bytes()).digest()==before
            assert hashlib.sha256(source.read_bytes()).digest()==hashlib.sha256(raw).digest()
            tmp.replace(PLACE)
            if args.staged:staged.unlink()
            print('Applied approved assets to ThreeMaps')
        finally:
            if tmp.exists():tmp.unlink()
