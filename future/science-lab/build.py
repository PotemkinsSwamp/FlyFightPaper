"""Make a script-free lab plus a disposable, local-only Roblox FlightTest place."""
import base64
import json
from pathlib import Path
import re
import struct
import subprocess
from PIL import Image

from room import room, SEATS
from projects import projects
from decor import dress
from parts import *
from habitat import tubes, EXITS
from hamster import hamster
from layout import *
from graphics import dry_ice
from landmarks import bridges, BOLTS
from north import north
from south import south, corners
from islands import islands
from volcano import volcano
from extras import extras

HERE=Path(__file__).resolve().parent
OUT=HERE.parents[2]/'FlightTest'
from refresh import VAULT, MAIN, sync
BASE=VAULT/'current-classroom.rbxlx'
TEST=OUT/'ScienceLab-FlightTest.rbxlx'
assert HERE.parents[2].name=='science-lab', 'Only build from the isolated science-lab checkout'

def name(i):
    return i.findtext('Properties/string[@name="Name"]')

def child(p,k):
    return next(c for c in p.findall('Item') if name(c)==k)

def vector(i,k):
    return np.array([float(i.findtext(f'Properties/*[@name="{k}"]/{j}')) for j in 'XYZ'])

def place(i,k,v):
    for j,n in zip('XYZ',v):
        i.find(f'Properties/*[@name="{k}"]/{j}').text=str(n)

def reuse(old,arena,m):
    # Desk centers define the live home locations. Preserve the game's 69-stud
    # runway offset and ring distance even though the visible bench is shared.
    for i in old.findall('Item'):
        match=re.fullmatch(r'(Desk|Chair)(South|North)([1-6])',name(i))
        if not match and not re.fullmatch(r'NeutralDesk[12]',name(i)): continue
        p=vector(i,'CFrame')
        p[1]+=RISE
        if match:
            p[0]=SEATS[int(match[3])-1]
            p[2]=np.sign(p[2])*(DESK+155 if match[1]=='Chair' else DESK)
            if match[1]=='Desk':place(i,'size',(260,12,210))
        else:
            p[0]=np.sign(p[0])*SIDE_DESK
            place(i,'size',(420,12,230))
        place(i,'CFrame',p)
        for k,v in [('Transparency','1'),('CanCollide','false'),('CanQuery','false')]:
            field=i.find(f'Properties/*[@name="{k}"]')
            if field is not None:field.text=v
        arena.append(i)
    toys=item(arena,'Model','CityToys')
    door=child(child(old,'CityToys'),'classroom-door')
    # Original front points along local -Z. Mount flush with the west reveal.
    scale=640/370
    pose=door.find('Properties/CoordinateFrame[@name="CFrame"]')
    for field,value in zip(pose,[-1594+10*scale,320,875,0,0,-1,0,1,0,1,0,0],strict=True):
        field.text=str(value)
    place(door,'size',(190*scale,640,20*scale))
    child(arena,'Lab entrance').append(door)
    supports=[]
    old_x=np.array([-1125,-675,-225,225,675,1125])
    for i in child(old,'CityToys').findall('Item'):
        k=name(i)
        if k not in ('school-chair','desk-hangar','desk-runway-droop','landing-ring',
                     'runway-light','runway-light-tip','floor-fan','floor-fan-blades'):continue
        p=vector(i,'CFrame')
        p[1]+=RISE
        if k.startswith('floor-fan'):
            p[0]+=np.sign(p[0])*120
            p[1]+=108
        elif abs(p[2])<250:
            p[0]+=np.sign(p[0])*(SIDE_DESK-1160)
        else:
            j=np.argmin(abs(old_x-p[0]))
            p[0]+=SEATS[j]-old_x[j]
            p[2]+=np.sign(p[2])*(DESK-850)
        place(i,'CFrame',p)
        toys.append(i)
        if k in ('desk-hangar','desk-runway-droop','school-chair','floor-fan'):
            axes=np.array([float(v.text) for v in i.find('Properties/CoordinateFrame[@name="CFrame"]')][3:]).reshape(3,3)
            half=abs(axes)@vector(i,'size')/2
            supports.append((k,p-half,p+half))
        if k=='school-chair':
            # Raise the entire original chair on a matching metal footrest.
            m.group('Chair base')
            x,_,z=p
            m.part('Seat pedestal',(x,RISE/2,z),(104,RISE,107),'495B70')
            m.part('Vinyl rim',(x,RISE-3,z),(114,6,117),'688AA3')
    m.supports=supports
    assert sum(name(i)=='desk-hangar' for i in toys.findall('Item'))==16
    assert sum(name(i)=='landing-ring' for i in toys.findall('Item'))==16
    assert sum(name(i)=='school-chair' for i in toys.findall('Item'))==12
    assert sum(name(i)=='floor-fan' for i in toys.findall('Item'))==2

def array(thing,indent=0):
    if isinstance(thing,(list,dict)):
        rows=enumerate(thing,1) if isinstance(thing,list) else thing.items()
        return ('JSONTypes.array' if isinstance(thing,list) else 'JSONTypes.map')+'({'+''.join(
            f'[{json.dumps(k)}]={array(v,indent+1)},' for k,v in rows)+'})'
    return json.dumps(thing)

RINGS=[dict(mode=m,center=[1200,455,z]) for m,z in [('FFA',-500),('TDM',0),('CONTROL',500)]]
ZONES=[dict(name=n,center=[x,y,z],half_height=h,radius=r) for n,x,y,z,h,r in [
    ('Volcano',0,485,0,205,360),('Observatory',-935,380,-455,185,330),
    ('Waterworks',-935,380,452,185,335),('Radio club',935,380,452,185,335),
    ('Seed library',935,380,-455,185,335),('DNA helix',-365,675,260,165,370)]]
TARGETS=[dict(design=d,at=[x,y,z],yaw=a) for d,x,y,z,a in [
    ('homework',935,368,452,64),('broccoli',320,330,470,34),('alarm-clock',-40,273.98,-560,180),
    ('spider',-1250,178,600,-64), ('bath',-640,210,107,0)]]
ROUTES={'route_x_positions':list(range(-1360,1361,340)),
        'route_y_positions':[244,410,610,785],'route_z_positions':list(range(-1050,1051,350))}
LOW={'floor_studs':205,'spacing':100,'half_size':[1450,1100],'y_positions':[244,316]}

def settings(root,world):
    # Replace only map data in the offline copy. No scripts in the map asset.
    cfg=child(child(child(root.find('Item[@class="ReplicatedStorage"]'),'FlyFightPaper'),'Generated'),'Gameplay')
    src=cfg.find('Properties/ProtectedString[@name="Source"]')
    def replace(key,data,anchor,indent):
        start=src.text.index(' '*indent+'["'+key+'"] = JSONTypes.array({',src.text.index(anchor))
        end=src.text.index('\n'+' '*indent+'}),',start)+indent+3
        src.text=src.text[:start]+' '*indent+'["'+key+'"] = '+array(data)+src.text[end:]
    for key,value in [('width_studs',WIDTH),('depth_studs',DEPTH),('height_studs',CEILING),
                      ('desk_top_y',TABLE),('floor_y',CEILING+8)]:
        src.text,n=re.subn(r'(?m)^( +\["'+key+r'"\] = )\d+,',lambda match:match[1]+str(value)+',',src.text)
        assert n==1,(key,n)
    replace('desk_size',[260,12,210],'["world"] =',8)
    replace('fans',world['fans'],'["world"] =',8)
    replace('desk_x_positions',list(SEATS),'["world"] =',8)
    replace('desk_z_positions',[-DESK,DESK],'["world"] =',8)
    replace('neutral_desk_x_positions',[-SIDE_DESK,SIDE_DESK],'["world"] =',8)
    replace('paper_targets',TARGETS,'["world"] =',8)
    replace('vote_rings',RINGS,'["rounds"] =',8)
    replace('control_zones',ZONES,'["rounds"] =',8)
    for key,value in ROUTES.items():
        replace(key,value,'["world"] =',8)
    start=src.text.index('["town_routes"] = JSONTypes.map({')
    end=src.text.index('\n        }),',start)+11
    src.text=src.text[:start]+'["town_routes"] = '+array(LOW)+src.text[end:]
    replace('spots',world['speed_pickups']['spots'],'["speed_pickups"] =',12)
    replace('spots',[],'["ducts"] =',16)
    # Removing the train meshes alone leaves moving invisible hit boxes.
    at=src.text.index('["monorail"] = JSONTypes.map({')
    flag=src.text.index('["enabled"] = true',at)
    assert flag<src.text.index('\n        }),',at)
    src.text=src.text[:flag]+src.text[flag:].replace('["enabled"] = true','["enabled"] = false',1)

def fog_runtime(root,package):
    # Build from the separate map module. Only the disposable copy receives hooks.
    shared=child(child(root.find('Item[@class="ReplicatedStorage"]'),'FlyFightPaper'),'Shared')
    pet=hamster()
    shared.append(pet)
    kit=ET.Element('roblox',version='4')
    kit.append(pet)
    ET.ElementTree(kit).write(package/'LabHamster.rbxmx',encoding='utf-8')
    for label in ('LabFog','LabEvents','LabRoute','LabGerbil','LabMotion','LabPrints','LabCloud','LabWarning','LabPilot','LabSound'):
        module=item(shared,'ModuleScript',label)
        module.set('referent',label.upper())
        source=HERE/(label+'.luau')
        prop(module.find('Properties'),'ProtectedString','Source',source.read_text())
        (package/source.name).write_bytes(source.read_bytes())
    # Pack once, outside Luau, for the offline test. Bounded StringValues
    # keep the local place portable without a published decal or a web server.
    art=HERE/'prints'/'stationery.png'
    with Image.open(art) as atlas:
        assert atlas.mode=='RGBA' and atlas.size==(1020,1020)
        packed=subprocess.run(['node','-e',
            "process.stdout.write(require('node:zlib').zstdCompressSync(require('node:fs').readFileSync(0)))"],
            input=atlas.tobytes(),capture_output=True,check=True).stdout
    encoded=base64.b64encode(packed).decode('ascii')
    blocks=[encoded[i:i+48000] for i in range(0,len(encoded),48000)]
    for k,v in [('Count',str(len(blocks))),*enumerate(blocks,1)]:
        obj=item(child(shared,'LabPrints'),'StringValue',str(k))
        obj.set('referent','WALLART'+str(k))
        prop(obj.find('Properties'),'string','Value',v)
    (package/art.name).write_bytes(art.read_bytes())
    def hook(kind,label,anchor,after):
        script,=[i for i in root.iter('Item') if i.get('class')==kind and name(i)==label]
        field=script.find('Properties/ProtectedString[@name="Source"]')
        assert field.text.count(anchor)==1,anchor
        field.text=field.text.replace(anchor,anchor+'\n'+after)
    hook('ModuleScript','Audio','local definitions={',"""
 labRumble={"impact_explosion_03.mp3",.49,.27,2.2},labRock={"impact_explosion_03.mp3",1.45,.17,.6},
 labJet={9125356690,1.28,.34,1.65},labBloop={9113663566,1.4,.095,.33},
 labClick={9116163687,1.42,.14,.35},labScuff={9125724963,1.55,.14,.42},
 labGas={9125356690,.87,.27,1.8},""")
    hook('ModuleScript','BotService','local Root=RS.FlyFightPaper','local LabPilot=require(Root.Shared.LabPilot)')
    hook('ModuleScript','BotService','local town=Config.world.town_routes\n local floor=math.abs(position.X)<town.half_size[1] and math.abs(position.Z)<town.half_size[2] and town.floor_studs or 75',
         ' if town.floor_studs>175 then floor=town.floor_studs end')
    hook('ModuleScript','BotService','-- A Pal ignores the rest of the brain: it only runs, so it is easy to find and shoot.',
         ' if Config.world.town_routes.floor_studs>175 then LabPilot.dip(self,p,b,position,now) end')
    hook('ModuleScript','BotService','if b.avoid then direction=b.avoid end',
         ' if town.floor_studs>175 then direction=LabPilot.steer(self,p,b,position,direction,now) end')
    air,=[s for s in root.iter('Item') if s.get('class')=='ModuleScript' and name(s)=='AirRoutes']
    field=air.find('Properties/ProtectedString[@name="Source"]')
    field.text='local limits=require(game.ReplicatedStorage.FlyFightPaper.Generated.Gameplay).world.town_routes\n'+field.text.replace('p.Y<100','p.Y<limits.floor_studs+56')
    # Only the disposable lab maps the normal cloud interface to powder.
    cloud,=[s for s in root.iter('Item') if s.get('class')=='ModuleScript' and name(s)=='ChalkCloud']
    cloud.find('Properties/ProtectedString[@name="Source"]').text=(
        'return require(game:GetService("ReplicatedStorage").FlyFightPaper.Shared.LabCloud)')
    hook('ModuleScript','CombatService','local Root=RS.FlyFightPaper',
         'local LabCloud=require(Root.Shared.LabCloud)')
    hook('ModuleScript','CombatService','function Service:visible(from,to)',
         ' if LabCloud.blocks(from,to) then return false end')
    hook('ModuleScript','CombatService','function Service:chalkHit(part,now)',
         ' if LabCloud.contact(part,now) then return end')
    # Observe the visible paper path in this lab copy only. No change to
    # impact, flight, scores, or the source game's scripts.
    hook('ModuleScript','CombatService','local Root=RS.FlyFightPaper',
         'local LabPet=require(Root.Shared.LabGerbil)')
    hook('ModuleScript','CombatService','local target,t=self:planeHit(shot,delta,now)',
         '   LabPet.react(shot.position,delta,shot.radius,now,result,target and t or nil)')
    hook('ModuleScript','FlightService','local Service={};Service.__index=Service',
         'local LabFog=require(Root.Shared.LabFog)')
    hook('ModuleScript','FlightService','local state=p.model:GetAttribute("State")\n  p.model:SetAttribute("Protected",self:protected(p,now))',
         '  if LabFog.step(self,p,dt,state) then continue end')
    hook('LocalScript','Bootstrap','Camera.start(function() return plane end)',
         'require(Root.Shared.LabFog).watch(function() return plane end)')
    # One shared epoch per match, including late joins and respawns.
    hook('ModuleScript','RoundRuntime','assert(self.engine:startRound(mode or "FFA"))',
         ' workspace.Arena:SetAttribute("LabStart",workspace:GetServerTimeNow())')
    hook('ModuleScript','RoundRuntime','self.flight:setSafe(true);self.combat.enabled=false;self.bots.enabled=false',
         ' workspace.Arena:SetAttribute("LabStart",nil)')


def attributes(ws):
    attr=ws.find('Properties/BinaryString[@name="AttributesSerialize"]')
    data=base64.b64decode(attr.text)
    assert b'DevNoBots' in data and b'DevMute' not in data
    attr.text=base64.b64encode(struct.pack('<I',struct.unpack('<I',data[:4])[0]+1)
                               +data[4:]+struct.pack('<I',7)+b'DevMute\x03\x01').decode()

def model(root):
    # The shared mesh collision blobs have to travel with the reused hangars.
    asset=ET.Element('roblox',version='4')
    for k in ['null','nil']: ET.SubElement(asset,'External').text=k
    m=Parts(asset)
    room(m)
    dress(m)
    projects(m)
    with m.raised(RISE):
        volcano(m)
        north(m)
        south(m)
        corners(m)
        islands(m)
        bridges(m)
    extras(m)
    m.paths=tubes(m)
    dry_ice(m,EXITS)
    ws=root.find('Item[@class="Workspace"]')
    old=child(ws,'Arena')
    reuse(old,m.arena,m)
    assert not any(k.get('class') in ['LocalScript','Script','ModuleScript'] for k in asset.iter('Item'))
    need={s.text for s in asset.iter('SharedString')}
    if need:
        shared=ET.SubElement(asset,'SharedStrings')
        for s in root.findall('SharedStrings/SharedString'):
            if s.get('md5') in need:shared.append(s)
        assert len(shared)==len(need)
    for j,i in enumerate(asset.iter('Item')):
        if not i.get('referent'):i.set('referent',f'LAB{j:08d}')
    # No discarded town props, store scripts or stray playtest toys enter the lab.
    for i in ws.findall('Item'):
        if i.get('class') not in ('Camera','Terrain'):ws.remove(i)
    ws.append(m.arena)
    rug=item(ws,'Model','CityRug')  # empty loader compatibility model
    rug.set('referent','LABRUG')
    attributes(ws)
    return asset,m

def local_preview(root):
    # Loose skin swatches in the donor place ask Studio to bake thousands of
    # texture packs on opening a local file. Keep existing packs and fall back
    # to the mesh's diffuse picture for unattached-to-cloud appearances.
    for parent in root.iter('Item'):
        for surface in parent.findall('Item[@class="SurfaceAppearance"]'):
            if surface.findtext('Properties/Content[@name="TexturePackContent"]/uri'):
                continue
            if parent.get('class')=='MeshPart':
                tex=parent.find('Properties/Content[@name="TextureContent"]')
                uri=surface.findtext('Properties/Content[@name="ColorMapContent"]/uri')
                if tex is not None and uri:
                    for old in list(tex):tex.remove(old)
                    ET.SubElement(tex,'uri').text=uri
            parent.remove(surface)
    camera=root.find('Item[@class="Workspace"]/Item[@class="Camera"]/Properties')
    eye=V([-853.,516.,851.])
    target=V([-150.,240.,193.])
    z=(eye-target)/np.linalg.norm(eye-target)
    x=np.cross([0,1,0],z)
    x/=np.linalg.norm(x)
    for k,p in [('CFrame',eye),('Focus',target)]:
        camera.remove(camera.find('CoordinateFrame[@name="'+k+'"]'))
        prop(camera,'CoordinateFrame',k,[*p,*np.column_stack([x,np.cross(z,x),z]).ravel()])

def main():
    assert not TEST.with_suffix('.rbxlx.lock').exists(), 'Close only the lab before rebuilding'
    sync()
    root=ET.parse(BASE).getroot()
    asset,m=model(root)
    world=json.loads((MAIN/'config/gameplay.json').read_text(encoding='utf-8'))['world']
    for f,x in zip(world['fans'],[-720,720],strict=True):
        f['center']=[x,338+RISE,0]
    world['speed_pickups']['spots']=[dict(at=[x,y+RISE,z],box=[16,60,60]) for x,y,z in BOLTS]
    settings(root,world)
    for i in root.iter('Item'):
        if i.get('class') in ('Script','LocalScript') and name(i) not in ('LoadingFirst','Bootstrap'):
            assert i.findtext('Properties/bool[@name="Disabled"]')=='true',name(i)
    assert any(b'DevNoBots' in i.text.encode() for i in root.iter('ProtectedString') if i.text)
    from verify import check
    check(m)
    package=OUT/'ScienceLab'
    package.mkdir(exist_ok=True)
    fog_runtime(root,package)
    (package/'map.json').write_text(json.dumps({'fans':world['fans'],'pickups':world['speed_pickups']['spots'],
                                   'width_studs':WIDTH,'height_studs':CEILING,'depth_studs':DEPTH,
                                   'desk_top_y':TABLE,'desk_size':[260,12,210],'ducts':False,'monorail':False,'paper_targets':TARGETS,
                                   'vote_rings':RINGS,'control_zones':ZONES,'town_routes':LOW,**ROUTES,
                                   'desk_x_positions':SEATS,'desk_z_positions':[-DESK,DESK],
                                   'neutral_desk_x_positions':[-SIDE_DESK,SIDE_DESK]},indent=2))
    ET.ElementTree(asset).write(package/'Arena.rbxmx',encoding='utf-8')
    local_preview(root)
    ET.ElementTree(root).write(TEST,encoding='utf-8')
    print(m.count,'new parts plus',len(child(m.arena,'CityToys').findall('Item')),'existing flight pieces')
    print(TEST)

if __name__=='__main__':
    main()
