"""Read the working source without writing to the beta, Rojo or either open Studio."""
from pathlib import Path
import subprocess
import json
from xml.etree import ElementTree as ET

HERE=Path(__file__).resolve().parent
WORK=HERE.parents[2]
assert WORK.name=='science-lab'
VAULT=WORK.parent/'update-one'/'Vault'
MAIN=Path('D:/FlyFightPaper')
def key(node): return node.findtext('Properties/string[@name="Name"]')
def child(parent,label):
    items=[i for i in parent.findall('Item') if key(i)==label]
    assert len(items)==1,label
    return items[0]
def patch(s,a,b):
    assert s.count(a)==1,a
    return s.replace(a,b)

def sync():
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
    # The authored town and baked collision data stay from the private local base.
    # Refresh the versioned appearance models without importing any code.
    assets=child(rep,'Assets')
    spec=json.loads((MAIN/'serve.project.json').read_text())['tree']['ReplicatedStorage']['FlyFightPaper']['Assets']
    for name in ('SkinLooks','TimeCapsule','TrailSpirit'):
        model,=ET.parse(MAIN/spec[name]['$path']).findall('Item')
        assert key(model)==name
        for old in assets.findall('Item'):
            if key(old)==name: assets.remove(old)
        for i,node in enumerate(model.iter('Item')):
            assert node.get('class') not in ('Script','LocalScript','ModuleScript')
            if 'referent' in node.attrib: node.set('referent',name+'_'+node.get('referent'))
        for field in model.iter('Ref'):
            if field.text!='null': field.text=name+'_'+field.text
        assets.append(model)
    # Keep the already baked rug in this private donor. Changing normal map
    # IDs here makes Studio request an upload for each piece on every open.
    output=VAULT/'current-classroom.rbxlx'
    doc.write(output.with_suffix('.tmp'),encoding='utf-8')
    output.with_suffix('.tmp').replace(output)
    print('Current workspace',count,'scripts, trial sales disabled')
if __name__=='__main__': sync()
