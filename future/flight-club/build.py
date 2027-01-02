"""Build one independent offline place from the complete ThreeMaps export and private v10 adapters."""
from pathlib import Path
import os,sys,json,re,subprocess,tempfile,shutil
import xml.etree.ElementTree as E
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
CACHE=Path(tempfile.gettempdir())/'ffp-club-geo'
CACHE.mkdir(exist_ok=True)
sys.path.insert(0,str(HERE.parent/'update-one/assets'))
import trial_suite
from bind import PLACE
from mirror import inspect_place,clean
from parity import short
from private_place import adapt
from town_sync import replace

OUT=ROOT.parent/'FlightClub.rbxlx'
def value(node,key):
    return node.findtext(f'./Properties/*[@name="{key}"]','')
def prop(node,tag,name,val):E.SubElement(node,tag,name=name).text=str(val)
def group(name,out,kind='Model'):
    dest=E.SubElement(out,'Item',{'class':kind})
    prop(E.SubElement(dest,'Properties'),'string','Name',name)
    return dest

def compile_club():
    def file(p):return {'$path':str(p.resolve())}
    gallery={'$className':'Folder'}
    for name in ['Desk','Bell','Volcano']:gallery[name]=file(CACHE/(name+'.rbxmx'))
    for name in ['Locations','Motion','Show','Stations']:gallery[name]=file(HERE/(name+'.luau'))
    tree={'$className':'DataModel','ReplicatedStorage':{'$className':'ReplicatedStorage','FlightClub':gallery},
          'ServerScriptService':{'$className':'ServerScriptService','Autopilot':file(HERE/'Autopilot.luau'),'LocalDemo':file(HERE/'LocalDemo.luau')},
          'StarterPlayer':{'$className':'StarterPlayer','StarterPlayerScripts':{'$className':'StarterPlayerScripts','Walkthrough':file(HERE/'Walkthrough.client.luau')}}}
    spec=CACHE/'club.project.json'
    spec.write_text(json.dumps({'name':'FlightClub','tree':tree}))
    exe=shutil.which("rojo") or Path(os.environ['LOCALAPPDATA'])/'Packages/Claude_pzs8sxrjxfjjc/LocalCache/Local/Rojo/bin/rojo.exe'
    compiled=CACHE/'club-modules.rbxmx'
    subprocess.run([exe,'build',spec,'-o',compiled],check=True)
    return E.parse(compiled).getroot()

def attach(name,s):
    if name=='server/Bootstrap':
        s='assert(game.PlaceId==0 and game:GetService("RunService"):IsStudio(),"Local Flight Club only")\n'+s
        s+='\nrequire(game.ServerScriptService.LocalDemo)(rounds)\n'
    if name=='client/Bootstrap':
        s+='\nPlayers.LocalPlayer:SetAttribute("WalkthroughReady",true)\n'
    if name=='client/MenuController':
        k='local current=open and paper[key]'
        assert s.count(k)==1
        s=s.replace(k,k+'\n  player:SetAttribute("ClubScreen",key)')
        s=s.replace('state.giftAsked=today;Menu.show("gift")','state.giftAsked=today -- Tour starts on the plaza. Rewards still opens the calendar.')
    if name=='client/SpeedPickups':
        s=s.replace('local here = now >=','local here = not game.Players.LocalPlayer:GetAttribute("ClubWalking") and now >=')
    if name=='client/RoomLook':
        k='player:GetAttribute("InMatch") == true and not player:GetAttribute("DevTodayLook")'
        assert k in s
        s=s.replace(k,'(player:GetAttribute("InMatch") == true or player:GetAttribute("ClubWalking")) and not player:GetAttribute("DevTodayLook")')
        s=s.replace('player:GetAttributeChangedSignal("InMatch"):Connect(update)','player:GetAttributeChangedSignal("InMatch"):Connect(update)\n    player:GetAttributeChangedSignal("ClubWalking"):Connect(update)')
    return s

def build():
    raw=PLACE.read_bytes()
    original=inspect_place(raw)[0]
    assert len(original)==467 and OUT!=PLACE and OUT.name=='FlightClub.rbxlx'
    edits=[]
    for path,obj in original.items():
        key=short(path)
        baseline=adapt(key,obj.text)
        target=attach(key,baseline)
        if target!=obj.text:
            assert ']]>' not in target
            edits.append((*obj.span,b'<ProtectedString name="Source"><![CDATA['+target.encode()+b']]></ProtectedString>'))
    extra=compile_club()
    for name in ['ReplicatedStorage','ServerScriptService','StarterPlayerScripts']:
        match=re.search(rb'<Item class="'+name.encode()+rb'" ',raw)
        where=raw.index(b'</Properties>',match.end())+len(b'</Properties>')
        folder=extra.find('.//Item[@class="'+name+'"]')
        assert folder is not None,name
        for node in folder.iter('Item'):node.set('referent','FLIGHTCLUB_'+node.get('referent'))
        for field in folder.findall('.//Properties/string[@name="Source"]'):field.tag="ProtectedString"
        edits.append((where,where,b''.join(E.tostring(c,encoding='utf-8') for c in folder.findall('Item'))))
    result=replace(raw,edits)
    copied=inspect_place(result)[0]
    for path,v in original.items():
        name=short(path)
        assert clean(copied[path].text)==clean(attach(name,adapt(name,v.text))),name
    for tag in [b'Workspace',b'Lighting']:
        def section(blob):
            a=blob.index(b'<Item class="'+tag+b'" ')
            return blob[a:blob.index(b'\n\t</Item>',a)]
        assert section(raw)==section(result)
    assert b'snowBenchmark' not in result
    print('Verified all',len(original),'base scripts and complete Workspace and Lighting')
    if '--check' not in sys.argv:
        OUT.write_bytes(result)
        print(OUT,len(result))
if __name__=='__main__':build()
