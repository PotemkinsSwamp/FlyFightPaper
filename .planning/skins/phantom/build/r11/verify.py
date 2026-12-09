"""Compare every retained triangle and its original texture coordinates."""
from pathlib import Path
import numpy as np,json
from PIL import Image
D=Path(__file__).resolve().parent;old=D.parent/'r04'
m=np.load(D/'mesh.npz');r=np.load(old/'mesh.npz')
a=json.loads((D/'spec.json').read_text());b=json.loads((old/'spec.json').read_text())
for key in ['bones','mounts','floaters']:assert a[key]==b[key]
retained=np.zeros(len(m['T']),bool)
for key in set(r['tags']):
 if key.startswith('Eye'):continue
 prev=r['tags']==key
 if key=='Shroud':prev&=r['V'][r['T'],0].max(1)>191
 if key=='Keel':prev&=r['V'][r['T'],0].min(1)>=175
 ids=np.flatnonzero(m['tags']==key)[:prev.sum()]
 assert np.array_equal(m['V'][m['T'][ids]],r['V'][r['T'][prev]]),key
 assert np.array_equal(m['uv'][ids],r['uv'][prev]),key
 retained[ids]=True
uv=m['uv']*1024
assert np.all((uv>0)&(uv<1024))
assert np.min(abs(np.linalg.det(uv[:,1:]-uv[:,0,None])))>1e-8
assert np.all((uv[~retained,:,1]>=52)&(uv[~retained,:,1]<120))
assert np.all((uv[retained,:,1]<49)|(uv[retained,:,1]>=124))
for key,l,h in [('Keel',433,639),('Shroud',0,433),('Eye',940,1024),('NoseFold',639,940)]:
 x=uv[np.char.startswith(m['tags'],key)&~retained,:,0]
 print(key,x.min(),x.max());assert x.min()>l and x.max()<h
for channel in ['color','glow','metal','normal','rough']:
 path='skin-'+channel+'.png'
 x,y=[np.asarray(Image.open(d/path))[::-1] for d in [D,old]]
 assert np.array_equal(x[:52],y[:52]) and np.array_equal(x[120:],y[120:])
assert np.allclose(np.ptp(m['V'],axis=0),np.ptp(r['V'],axis=0),atol=.001)
print(len(m['V']),'vertices',len(m['T']),'triangles',retained.sum(),'original triangles identical')

prior=D.parent/'r10'
for filename in ['spec.json','mesh.npz','skin-glow.png','skin-metal.png','skin-rough.png']:
 assert (D/filename).read_bytes()==(prior/filename).read_bytes(),filename
print('Round 10 geometry, rig specification, glow, metal and roughness identical')
