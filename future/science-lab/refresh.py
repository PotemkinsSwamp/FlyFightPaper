"""Read the working source without writing to the beta, Rojo or either open Studio."""
from pathlib import Path
import subprocess
import json
import hashlib
from xml.etree import ElementTree as ET

HERE=Path(__file__).resolve().parent
WORK=HERE.parents[2]
assert WORK.name=='science-lab'
VAULT=WORK.parent/'update-one'/'Vault'
REPO=Path('D:/FlyFightPaper')
MAIN=VAULT/'FirstFold-2019'
REVISION='54dcb1f59cd8bc0bd6bc52b564a2d5c480e5b415'
ART={
    'arena':'53adb65f76bf7085739310188b291d15fd916c485645256fbf387f44b6ecb7a9',
    'assets':'76d649ea9ea537327112a4b50ca124f001562eaffe89406853340f43596393a1',
    'lighting':'f29b75e43f3f4d505027809e8e291690ceb51636e77795decf2c853b92a34e37',
    'material':'76eedf2058175b742bcde2ed5bf2751359c14e4d33071cb22445a0c4a3b9c003',
    'rug':'1bb4397313d53840e325cbc187e7ef3857a6c6a0a1cfa9524b54bdaec1283576',
}

def published_source():
    """Freeze code at publish time. A newer recording session cannot update this baseline."""
    import io, tarfile
    captured=json.loads((MAIN/'code.json').read_text('utf8'))
    archive=subprocess.check_output(['git','-C',str(REPO),'archive',REVISION,'src','config/gameplay.json'])
    with tarfile.open(fileobj=io.BytesIO(archive)) as tar:
        for entry in tar:
            if not entry.isfile():continue
            path=MAIN/entry.name
            assert path.resolve().is_relative_to(MAIN.resolve())
            path.parent.mkdir(parents=True,exist_ok=True)
            path.write_bytes(tar.extractfile(entry).read())
    local={p.relative_to(MAIN/'src').as_posix():p.read_text('utf-8-sig') for p in (MAIN/'src').rglob('*.luau')}
    assert local.keys()==captured.keys() and len(local)==215
    clean=lambda s:s.replace('\r','').strip()
    assert {p for p in local if clean(local[p])!=clean(captured[p])} <= {'client/DirectorStage.luau'}

def published_art(root,rep):
    shared=root.find('SharedStrings')
    known={i.get('md5') for i in shared}
    def take(tag):
        file=MAIN/(tag+'.rbxmx')
        assert hashlib.sha256(file.read_bytes()).hexdigest()==ART[tag], 'Check published art for '+tag
        model=ET.parse(file).getroot()
        for node in model.iter():
            node.tail=None
            if len(node):node.text=None
            if node.tag=='Item':
                assert node.get('class') not in ('Script','LocalScript','ModuleScript','Humanoid')
                node.set('referent',tag+'_'+node.get('referent'))
            elif node.tag=='Ref' and node.text!='null':node.text=tag+'_'+node.text
        for entry in model.findall('SharedStrings/SharedString'):
            if entry.get('md5') not in known:
                shared.append(entry)
                known.add(entry.get('md5'))
        return model.findall('Item')
    def install(parent,new):
        for old in parent.findall('Item'):
            if key(old)==key(new):parent.remove(old)
        parent.append(new)
    def contents(parent,items):
        for old in parent.findall('Item'):parent.remove(old)
        parent.extend(items)
    ws=root.find('Item[@class="Workspace"]')
    arena=child(ws,'Arena')
    contents(arena,take('arena'))
    # Clear the server's live cooldown and players' transient desk marks.
    for obj in arena.findall('Item'):
        if key(obj)=='ChalkEraser' or key(obj).startswith(('DeskNorth','DeskSouth')):
            attrs=obj.find('Properties/BinaryString[@name="AttributesSerialize"]')
            if attrs is not None:attrs.text=None
    for item in take('rug'):
        install(ws if key(item)=='CityRug' else root.find('Item[@class="ReplicatedStorage"]'),item)
    assets,=take('assets')
    install(rep,assets)
    variants=take('material')
    assert len(variants)==14
    contents(root.find('Item[@class="MaterialService"]'),variants)
    lighting=root.find('Item[@class="Lighting"]')
    contents(lighting,take('lighting'))
    lighting.find('Properties/token[@name="LightingStyle"]').text='0'
    assert len(child(arena,'CityToys').findall('Item'))>14000
    assert len(list(child(ws,'CityRug').iterfind('.//Item[@class="SurfaceAppearance"]')))==280

def key(node): return node.findtext('Properties/string[@name="Name"]')
def child(parent,label):
    items=[i for i in parent.findall('Item') if key(i)==label]
    assert len(items)==1,label
    return items[0]
def patch(s,a,b):
    assert s.count(a)==1,a
    return s.replace(a,b)

def sync():
    published_source()
    doc=ET.parse(WORK/'FlightTest'/'FlightTest.rbxlx')
    root=doc.getroot()
    def folder(name):
        return child(root.find('.//Item[@class="'+name+'"]'),'FlyFightPaper')
    rep=folder('ReplicatedStorage')
    sources={'first':folder('ReplicatedFirst'),'shared':child(rep,'Shared'),'generated':child(rep,'Generated'),
             'client':folder('StarterPlayerScripts'),'server':folder('ServerScriptService')}
    count=0
    for foldername,owner in sources.items():
        directory=MAIN/'src'/foldername
        files=list(directory.rglob('*.luau'))
        assert files
        for part in list(owner.iter('Item')):
            for i in part.findall('Item'):
                if i.get('class') in ('Script','LocalScript','ModuleScript'): part.remove(i)
        for path in files:
            parent=owner
            for name in path.relative_to(directory).parts[:-1]: parent=child(parent,name)
            kind={'.server':'Script','.client':'LocalScript'}.get(Path(path.stem).suffix,'ModuleScript')
            label=path.name.split('.')[0]
            node=ET.SubElement(parent,'Item',{'class':kind,'referent':'CURRENT_'+str(count)})
            props=ET.SubElement(node,'Properties')
            ET.SubElement(props,'string',name='Name').text=label
            body=path.read_text(encoding='utf-8-sig')
            if label=='Bootstrap' and kind=='Script':
                # A local trial has no universe. Do not enqueue real re-engagement notices.
                body=patch(body,'require(script.Parent.ComebackNotes).start(profiles)','-- Local trial: no cloud reminders.')
            if label=='DirectorRelay':ET.SubElement(props,'bool',name='Disabled').text='true'
            if label=='BotService':
                a='function Service:fill()'
                body=patch(body,a,a+'\n if workspace:GetAttribute("DevNoBots") then return end')
            if label=='Commerce':
                body=body.replace('["live_sales_authorized"] = true','["live_sales_authorized"] = false').replace('["mode"] = "live"','["mode"] = "mock"')
                assert '["mode"] = "mock"' in body and '["live_sales_authorized"] = false' in body
            if label=='RoomLook':
                body=patch(body,'for _, part in workspace.Arena.Ducts:GetChildren() do','for _, part in workspace.Arena:FindFirstChild("Ducts") and workspace.Arena.Ducts:GetChildren() or {} do')
            ET.SubElement(props,'ProtectedString',name='Source').text=body
            count+=1
    published_art(root,rep)
    output=VAULT/'current-classroom.rbxlx'
    doc.write(output.with_suffix('.tmp'),encoding='utf-8')
    output.with_suffix('.tmp').replace(output)
    print('First Fold published baseline',count,'scripts, trial sales disabled')
if __name__=='__main__': sync()
