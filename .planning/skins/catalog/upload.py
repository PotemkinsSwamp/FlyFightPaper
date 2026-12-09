"""Free approved art only. Keep operation receipts so retries cannot duplicate uploads."""
from catalog_data import *
from PIL import Image
import subprocess,sys,hashlib,time
out=Path(sys.argv[1])
record=here/'uploads.json'
ids=read(record) if record.exists() else {}
def send(name,f):
 digest=hashlib.sha256(f.read_bytes()).hexdigest()
 if name in ids:
  assert ids[name]['sha']==digest,name
  return
 receipt=out/(name+'.json')
 if not receipt.exists():
  subprocess.run([sys.executable,str(root/'tools/upload_texture.py'),str(f),'--creator','52064999','--name','First Fold '+name.replace('_',' '),'--output',str(receipt)]+(['--model'] if f.suffix=='.fbx' else []),check=True)
 response=read(receipt)['response']
 ids[name]=dict(id=int(response['assetId']),sha=digest)
 write(record,ids)
 time.sleep(.5)
for task in sys.argv[2:]:
 if task=='maps':
  for k,n,f in textures():
   if n=='glow' and not Image.open(f).convert('RGB').getbbox():continue
   if n=='normal' and k=='pixel_invader':continue
   try:send(k+'_'+n,f)
   except (subprocess.CalledProcessError,KeyError):print('Check receipt for',k,n)
 elif task=='cards':send('fold_cards_6_prints',root/'.planning/first-minutes/fold-cards/pack-6.png')
 else:send(task,out/(task+'.fbx'))
