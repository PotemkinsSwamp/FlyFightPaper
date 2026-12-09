from pathlib import Path
import numpy as np
from PIL import Image
import base64, sys, subprocess, json, tempfile
here=Path(__file__).resolve().parent
skin,studio=sys.argv[1:3]
models={'pixel':'pixel-invader/build/r03','ufo':'ufo/build/r08','crystal':'crystal-jet/build/r09','phantom':'phantom/build/r11','mech':'mech/build/whole-20','bee':'bumblebee/build/whole-08','pirate':'pirate/build/r13'}
root=Path.cwd()
def lu(code,side='Client'):
    with tempfile.TemporaryDirectory() as temp:
        script=Path(temp)/'client.lua'
        script.write_text(code,encoding='utf-8')
        args=dict(studio_id=studio,datamodel_type=side,code=str(script))
        result=subprocess.check_output([sys.executable,'tools/studio_cli.py','execute_luau',json.dumps(args)],text=True)
        if result.strip().strip('"')!='OK':
            raise RuntimeError(result[:300])

def install(name):
    lu('local function install()\n'+(here/name).read_text()+'\nend; install();return "OK"')

def send(key,path,texture,centre=.5,scale=1,side=1024):
    a=np.load(path)
    v=a['V'][:,[1,2,0]].copy()*scale
    v[:,2]-=centre
    uv=a['uv'].copy()
    if key=='chip':
        # Each pair wraps the two faces of one broken edge. Use real painted
        # wing, shoulder and crest triangles from the approved round 9 atlas.
        atlas=np.load(skins/models['crystal']/'mesh.npz')['uv']
        uv=atlas[[2836,2400,457,2876,2452,1628,1692,345,429,1902,1950,429,2400,1692]].copy()
        uv=.94*uv+.06*uv.mean(axis=1,keepdims=True)
    uv[:,:,1]=1-uv[:,:,1]
    image=Image.open(texture).convert('RGBA').resize((side,side)) if texture else Image.new('RGBA',(side,side),'white')
    raw=v.astype('<f4').tobytes()+a['T'].astype('<u2').tobytes()+uv.astype('<f4').tobytes()+image.tobytes()
    lu('local p={chunks={},nv=%d,nt=%d,side=%d,chip=%s};_G.PXTest.loading=p;return "OK"' %
       (len(v),len(a['T']),side,str(key=='chip').lower()))
    for i in range(0,len(raw),180000):
        data=base64.b64encode(raw[i:i+180000]).decode()
        lu('local d=game:GetService("EncodingService"):Base64Decode(buffer.fromstring("'+data+'"));table.insert(_G.PXTest.loading.chunks,buffer.tostring(d));return "OK"')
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
if skin not in models and skin not in prints:
    raise SystemExit('Choose pixel, ufo, crystal, phantom, mech, bee, pirate, cherry, graffiti, map, lava, dye, doodles or leaves')
lu((here/'solo.lua').read_text(), 'Server')
lu('if _G.PXTest and _G.PXTest.stop then _G.PXTest.stop() end; _G.PXTest={};return "OK"')
if skin in prints:
    picture,trail=prints[skin]
    lu('_G.PXTest.trail="'+trail+'";_G.PXTest.print="'+picture+'";return "OK"')
    load_trail()
    install('review_skin.lua')
elif skin in ('pixel','ufo'):
    d=skins/models[skin]
    send('body',d/'mesh.npz',d/'skin-color.png')
    lu('_G.PXTest=_G.PXTest.body;return "OK"')
    if skin=='ufo':
        lu('_G.PXTest.cow=game:GetService("HttpService"):JSONDecode([['+(here/'cow.json').read_text()+']]);return "OK"')
    install(skin+'.lua')
else:
    import shutil
    blender=shutil.which('blender') or r'C:/Program Files/Blender Foundation/Blender 5.3/blender.exe'
    with tempfile.TemporaryDirectory() as temp:
        extractor={'mech':'mech_assets.py','bee':'review_assets.py','pirate':'review_assets.py'}.get(skin,'floaters.py')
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
                   'p.cloth=p.motion.new(p.pirate.em,p.groups);return "OK"')
            else:
                send('bee',Path(temp)/'bee.npz',d/'skin-color.png',.49814815)
                for wing in ('forewingR','forewingL','hindwingR','hindwingL'):
                    send(wing,Path(temp)/(wing+'.npz'),None,.49814815,1,8)
            load_trail()
        elif skin=='mech':
            send('mech',Path(temp)/'mech.npz',d/'skin-color.png',.48971963)
            for part in ('nut','screw_bolt'):
                send(part,Path(temp)/(part+'.npz'),None,0,1/16.83,8)
        elif skin=='phantom':
            sys.dont_write_bytecode=True
            from smoke import material
            send('phantom',d/'mesh.npz',d/'skin-color.png',.5,1/1040)
            flame=skins/'phantom/floaters/skin-color.png'
            send('flames',Path(temp)/'flames.npz',flame,.5,1,256)
            send('wisp',Path(temp)/'wisp.npz',flame,0,1,256)
            rig=(Path(temp)/'motion.json').read_text()
            lu('_G.PXTest.rig=game:GetService("HttpService"):JSONDecode([=['+rig+']=]);return "OK"')
            for key in ('smoke','veil'):
                raw=material(veil=key=='veil')
                lu('_G.PXTest.'+key+'={};return "OK"')
                for i in range(0,len(raw),180000):
                    data=base64.b64encode(raw[i:i+180000]).decode()
                    lu('local d=game:GetService("EncodingService"):Base64Decode(buffer.fromstring("'+data+'"));table.insert(_G.PXTest.'+key+',buffer.tostring(d));return "OK"')
        else:
            send('crystal',d/'mesh.npz',d/'skin-color.png',.4028777)
            send('stones',Path(temp)/'stones.npz',skins/'crystal-jet/floaters/crystal-color.png',.4028777,1,256)
            send('chip',Path(temp)/'chip.npz',None,0,1/16.83,8)
    install('review_skin.lua' if skin in ('bee','pirate') else skin+'.lua')
    if skin=='phantom':
        install('motion.lua')
