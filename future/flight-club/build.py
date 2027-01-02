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
from sync_test import sources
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
          'ServerScriptService':{'$className':'ServerScriptService','Autopilot':file(HERE/'Autopilot.luau'),'Courts':file(HERE/'Courts.luau'),'LocalDemo':file(HERE/'LocalDemo.luau')},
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
        point='function Menu.show(screen,fromDesk,page,slot,part,again)'
        assert s.count(point)==1
        s=s.replace(point,'''function Menu.clubBuild()
  local profile=state.profile
  if not profile then return end
  local index=player:GetAttribute("SelectedPreset") or 1
  local class=player:GetAttribute("SelectedClass")
  local key=if class then "class:"..class else "loadout"..index
  local build=profile.presets and profile.presets[index]
  local skin=require(Root.Shared.LooksRules).flown(profile.looks,key)
  return profile,key,build and build.loadout,skin,class
 end
 '''+point)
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
    combined,names=sources(original)
    edits=[]
    targets={name:attach(name,adapt(name,src)) for name,src in combined.items()}
    for name,path in names.items():
        if path in original:continue
        base,leaf=path.rsplit('/',1)
        anchor=next(obj.item for k,obj in original.items() if k.rsplit('/',1)[0]==base)
        source=targets[name]
        assert ']]>' not in source
        element=(f'<Item class="ModuleScript" referent="FC_IMPORT_{name.replace("/", "_")}"><Properties>'
                 f'<string name="Name">{leaf}</string><ProtectedString name="Source"><![CDATA[{source}]]></ProtectedString>'
                 '</Properties></Item>')
        edits.append((anchor,anchor,element.encode()))
    for path,obj in original.items():
        key=short(path)
        target=targets[key]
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
    for path in set(original)|set(names.values()):
        name=short(path)
        assert clean(copied[path].text)==clean(targets[name]),name
    assert len(copied)==len(targets)+8
    if '--check' in sys.argv:
        with tempfile.TemporaryDirectory() as d:
            paths=[]
            for name,row in copied.items():
                path=Path(d)/(name.replace('/','-')+'.luau')
                path.write_bytes(row.text.encode())
                paths.append(path)
            for i in range(0,len(paths),75):
                subprocess.run(['luau-compile','--null',*paths[i:i+75]],check=True,stdout=subprocess.DEVNULL)
    for tag in [b'Workspace',b'Lighting']:
        def section(blob):
            a=blob.index(b'<Item class="'+tag+b'" ')
            return blob[a:blob.index(b'\n\t</Item>',a)]
        assert section(raw)==section(result)
    assert b'snowBenchmark' not in result
    print('Verified',len(targets),'merged game scripts plus tour and original Workspace and Lighting')
    if '--check' not in sys.argv:
        OUT.write_bytes(result)
        print(OUT,len(result))
if __name__=='__main__':build()
