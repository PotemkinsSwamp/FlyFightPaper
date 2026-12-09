from pathlib import Path
import numpy as np
from PIL import Image
import base64, sys, subprocess, json, tempfile
here=Path(__file__).resolve().parent
skin,studio=sys.argv[1:3]
model={'pixel':'pixel-invader/build/r03','ufo':'ufo/build/r08'}[skin]
root=Path.cwd()
def lu(code):
    with tempfile.TemporaryDirectory() as temp:
        script=Path(temp)/'client.lua'
        script.write_text(code,encoding='utf-8')
        args=dict(studio_id=studio,datamodel_type='Client',code=str(script))
        result=subprocess.check_output([sys.executable,'tools/studio_cli.py','execute_luau',json.dumps(args)],text=True)
        if result.strip().strip('"')!='OK':
            raise RuntimeError(result[:300])

d=root/'.planning/skins'/model
a=np.load(d/'mesh.npz')
v=a['V'][:,[1,2,0]].copy()
v[:,2]-=.5
uv=a['uv'].copy();uv[:,:,1]=1-uv[:,:,1]
raw=v.astype('<f4').tobytes()+a['T'].astype('<u2').tobytes()+uv.astype('<f4').tobytes()+Image.open(d/'skin-color.png').convert('RGBA').resize((1024,1024)).tobytes()
lu('if _G.PXTest and _G.PXTest.stop then _G.PXTest.stop() end; _G.PXTest={chunks={},nv=%d,nt=%d};return "OK"'%(len(v),len(a['T'])))
for i in range(0,len(raw),180000):
 data=base64.b64encode(raw[i:i+180000]).decode()
 lu('local d=game:GetService("EncodingService"):Base64Decode(buffer.fromstring("'+data+'"));table.insert(_G.PXTest.chunks,buffer.tostring(d));return "OK"')
 if i%1800000==0:print(i,flush=True)
print('sent',len(raw))
if skin=='ufo':
 lu('_G.PXTest.cow=game:GetService("HttpService"):JSONDecode([['+(here/'cow.json').read_text()+']]);return "OK"')
for filename in ['mesh.lua',skin+'.lua']:
 lu('local function install()\n'+(here/filename).read_text()+'\nend; install();return "OK"')

