from pathlib import Path
import numpy as np
from PIL import Image
import base64, sys, subprocess, json, tempfile
here=Path(__file__).resolve().parent
skin,studio=sys.argv[1:3]
packing='--pack' in sys.argv
models={'pixel':'pixel-invader/build/r03','ufo':'ufo/build/r08','crystal':'crystal-jet/build/r09','phantom':'phantom/build/r11','mech':'mech/build/whole-20','bee':'bumblebee/build/whole-08','pirate':'pirate/build/r13'}
root=Path.cwd()
models['rocket']='rocket/build/whole-06'
def lu(code,side='Client'):
    with tempfile.TemporaryDirectory() as temp:
        script=Path(temp)/'client.lua'
        script.write_text(code,encoding='utf-8')
        args=dict(studio_id=studio,datamodel_type=side,code=str(script))
        result=subprocess.check_output([sys.executable,'tools/studio_cli.py','execute_luau',json.dumps(args)],text=True)
        if result.strip().strip('"')!='OK':
            raise RuntimeError(result[:300])

def install(name):
    if packing and name=='review_skin.lua':
        return
    lu('local function install()\n'+(here/name).read_text()+'\nend; install();return "OK"')

def send(key,path,texture,centre=.5,scale=1,side=1024):
    a=np.load(path)
    v=a['V'][:,[1,2,0]].copy()*scale
    v[:,2]-=centre
    uv=a['uv'].copy()
    uv[:,:,1]=1-uv[:,:,1]
    image=Image.open(texture).convert('RGBA').resize((side,side)) if texture else Image.new('RGBA',(side,side),'white')
    raw=v.astype('<f4').tobytes()+a['T'].astype('<u2').tobytes()+uv.astype('<f4').tobytes()+image.tobytes()
    lu('local p={chunks={},nv=%d,nt=%d,side=%d};_G.PXTest.loading=p;return "OK"' %
       (len(v),len(a['T']),side))
    a.close()
    for i in range(0,len(raw),600000):
        data=base64.b64encode(raw[i:i+600000]).decode()
        lu('local d=game:GetService("EncodingService"):Base64Decode(buffer.fromstring("'+data+'"));table.insert(_G.PXTest.loading.chunks,buffer.tostring(d));return "OK"')
    if not packing:
        install('mesh.lua')
    lu('local p=_G.PXTest;p.'+key+'=p.loading;p.loading=nil;return "OK"')
    print(key,'loaded',flush=True)

def load_trail():
    # Use the game's current renderer. Older open places may lack the trail.
    # Load the repository modules in Play only, with the generated dependency
    # pointed at its temporary sibling. No trail settings live in this preview.
    lu((here/'review_modules.lua').read_text()+'\nreturn "OK"')
    for name,source in [('JSONTypes','generated/JSONTypes'),('Trails','generated/Trails'),('RocketSmoke','client/RocketSmoke'),('MythicalTrailEffects','client/MythicalTrailEffects'),('LegendaryTrailEffects','client/LegendaryTrailEffects'),('PlaneTrails','client/PlaneTrails')]:
        text=(root/'src'/(source+'.luau')).read_text(encoding='utf-8')
        assert ']====]' not in text
        lu('local name="'+name+'";local source=[====['+text+']====]\n'+r"""
local f=_G.PXTest.modules
if f then
 local m=Instance.new("ModuleScript")
 m.Name=name m.Source=source m.Parent=f
else
 local generated=game.ReplicatedStorage.FlyFightPaper.Generated
 local m=generated:FindFirstChild(name) or game.Players.LocalPlayer.PlayerScripts.FlyFightPaper:FindFirstChild(name)
 local function clean(s) return (s:gsub("\r",""):gsub("%s+$","")) end
 assert(m and clean(m.Source)==clean(source),"Sync Studio and restart Play before reviewing "..name)
end
return "OK" """)

skins=root/'.planning/skins'
prints={'leaves':('','leaf_flutter'),'doodles':('','doodle_line'),'dye':('','dye_swirl'),'lava':('lava','volcano'),'map':('treasure_map','map_path'),'cherry':('cherry_blossom','cherry_petals'),'graffiti':('graffiti','spray_paint')}
if skin=='tour':
    items=('bee','crystal','mech','ufo','pixel','rocket','pirate','phantom')
    if len(sys.argv)==3:
        lu('assert(not _G.MotionTour,"Restart Play before another tour");_G.MotionTour={};return "OK"')
        lu((here/'tour_server.lua').read_text(),'Server')
    else:
        items=items[items.index(sys.argv[3]):]
    for item in items:
        subprocess.run([sys.executable,__file__,item,studio,'--pack'],check=True)
        lu('_G.MotionTour.'+item+'=_G.PXTest;_G.PXTest=nil;return "OK"')
    for key,file in [('build','mesh.lua'),('dress','review_skin.lua'),('animatePhantom','motion.lua')]:
        lu('_G.MotionTour.'+key+'=function()\n'+(here/file).read_text()+'\nend;return "OK"')
    install('tour.lua')
    # Older open places still have the cycling-only menu. Use the repo menu
    # for this Play session without saving or replacing the open place.
    source=(root/'src/client/DevTools.luau').read_text(encoding='utf-8')
    lu((here/'review_menu.lua').read_text().replace('-- MENU_SOURCE', 'm.Source=[====['+source+']====]'),'Server')
    sys.exit()
if skin not in models and skin not in prints:
    raise SystemExit('Choose tour, pixel, ufo, crystal, phantom, mech, rocket, bee, pirate, cherry, graffiti, map, lava, dye, doodles or leaves')
lu((here/'solo.lua').read_text(), 'Server')
lu('if _G.PXTest and _G.PXTest.stop then _G.PXTest.stop() end; _G.PXTest={};return "OK"')
if skin in prints:
    picture,trail=prints[skin]
    lu('_G.PXTest.trail="'+trail+'";_G.PXTest.print="'+picture+'";return "OK"')
    load_trail()
    install('review_skin.lua')
elif skin in ('pixel','ufo','rocket','mech','crystal'):
    import shutil
    sys.dont_write_bytecode=True
    from panels import groups
    d=skins/models[skin]
    with tempfile.TemporaryDirectory() as temp:
        path=d/'mesh.npz'
        if skin in ('rocket','mech','crystal'):
            blender=shutil.which('blender') or r'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe'
            extractor='floaters.py' if skin=='crystal' else 'mech_assets.py'
            subprocess.run([blender,'-b','--factory-startup','--python-exit-code','1','-P',str(here/extractor),'--',skin,temp],check=True)
            if skin=='crystal':
                send('stones',Path(temp)/'stones.npz',skins/'crystal-jet/floaters/crystal-color.png',.4028777,1,256)
            else:
                path=Path(temp)/(skin+'.npz')
        centre={'mech':.48971963,'rocket':.49809161,'crystal':.4028777}.get(skin,.5)
        labels=groups(skin,d/'mesh.npz',path)
        send('body',path,d/'skin-color.png',centre,side=1024)
        trail=dict(pixel='pixel_burst',ufo='beam_rings',rocket='rocket_smoke',mech='steam_bolts',crystal='shard_dust')[skin]
        lu('local p=_G.PXTest;p.kind="'+skin+'";p.trail="'+trail+'";p.groups=game.HttpService:JSONDecode([=['+json.dumps(labels)+']=]);return "OK"')
        for name,key in [('FlightMotion','flight'),('PanelMotion','panels')]:
            source=(root/('src/client/'+name+'.luau')).read_text(encoding='utf-8')
            lu('local m=Instance.new("ModuleScript");m.Source=[====['+source+']====];m.Parent=game.Players.LocalPlayer.PlayerScripts;_G.PXTest.'+key+'=require(m);m:Destroy();return "OK"')
        install('review_skin.lua')
else:
    import shutil
    blender=shutil.which('blender') or r'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe'
    with tempfile.TemporaryDirectory() as temp:
        extractor={'bee':'review_assets.py','pirate':'review_assets.py'}.get(skin,'floaters.py')
        subprocess.run([blender,'-b','--factory-startup','--python-exit-code','1','-P',str(here/extractor),'--',skin,temp],check=True)
        d=skins/models[skin]
        if skin in ('bee','pirate'):
            trail={'bee':'pollen_bloom','pirate':'coin_spray'}[skin]
            lu('_G.PXTest.trail="'+trail+'";return "OK"')
            if skin=='pirate':
                send('pirate',Path(temp)/'pirate.npz',d/'skin-color.png',.486667)
                groups=(Path(temp)/'cloth.json').read_text()
                source=(root/'src/client/PirateCloth.luau').read_text(encoding='utf-8')
                lu('local p=_G.PXTest;local m=Instance.new("ModuleScript");m.Name="PirateCloth";'
                   'm.Source=[====['+source+']====];m.Parent=game.Players.LocalPlayer.PlayerScripts;'
                   'p.clothModule=m;p.motion=require(m);'
                   'p.groups=game:GetService("HttpService"):JSONDecode([=['+groups+']=]);'
                   'return "OK"')
            else:
                send('bee',Path(temp)/'bee.npz',d/'skin-color.png',.49814815)
                for wing in ('forewingR','forewingL','hindwingR','hindwingL'):
                    send(wing,Path(temp)/(wing+'.npz'),None,.49814815,1,8)
                source=(root/'src/client/FlightMotion.luau').read_text(encoding='utf-8')
                lu('local p=_G.PXTest;local m=Instance.new("ModuleScript");m.Source=[====['+source+']====];'
                   'm.Parent=game.Players.LocalPlayer.PlayerScripts;p.flight=require(m);m:Destroy();'
                   'p.beat=p.flight.new();return "OK"')
            load_trail()
        elif skin=='phantom':
            sys.dont_write_bytecode=True
            from smoke import material
            source=(root/'src/client/PhantomCloth.luau').read_text(encoding='utf-8')
            lu('local m=Instance.new("ModuleScript");m.Source=[====['+source+']====];m.Parent=game.Players.LocalPlayer.PlayerScripts;_G.PXTest.animateCloth=require(m);m:Destroy();return "OK"')
            send('phantom',d/'mesh.npz',d/'skin-color.png',.5,1/1040)
            flame=skins/'phantom/floaters/skin-color.png'
            send('flames',Path(temp)/'flames.npz',flame,.5,1,256)
            if packing:
                rig=(Path(temp)/'motion.json').read_text()
                lu('_G.PXTest.trail="spirit_wake";_G.PXTest.rig=game:GetService("HttpService"):JSONDecode([=['+rig+']=]);return "OK"')
                sys.exit()
            send('wisp',Path(temp)/'wisp.npz',flame,0,1,256)
            rig=(Path(temp)/'motion.json').read_text()
            lu('_G.PXTest.rig=game:GetService("HttpService"):JSONDecode([=['+rig+']=]);return "OK"')
            for key in ('smoke','veil'):
                raw=material(veil=key=='veil')
                lu('_G.PXTest.'+key+'={};return "OK"')
                for i in range(0,len(raw),180000):
                    data=base64.b64encode(raw[i:i+180000]).decode()
                    lu('local d=game:GetService("EncodingService"):Base64Decode(buffer.fromstring("'+data+'"));table.insert(_G.PXTest.'+key+',buffer.tostring(d));return "OK"')
    install('review_skin.lua' if skin in ('bee','pirate') else skin+'.lua')
    if skin=='phantom':
        install('motion.lua')
