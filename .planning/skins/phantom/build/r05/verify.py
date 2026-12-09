from pathlib import Path
import json,numpy as np
from PIL import Image
D=Path(__file__).resolve().parent;old=D.parent/'r04'
m=np.load(D/'mesh.npz');r=np.load(old/'mesh.npz')
def triangles(a,key):
 sel=a['tags']==key
 return a['V'][a['T'][sel]],a['uv'][sel]
for key in set(r['tags']):
 if key=='Shroud' or key.startswith('Eye'):continue
 assert all(np.array_equal(x,y) for x,y in zip(triangles(r,key),triangles(m,key))),key
def fixed(a):
 v,u=triangles(a,'Shroud');sel=v[:,:,0].max(1)>191
 return v[sel],u[sel]
assert all(np.array_equal(x,y) for x,y in zip(fixed(m),fixed(r)))
for name in ['color','normal','glow','rough','metal']:
 path='skin-'+name+'.png'
 x,y=[np.asarray(Image.open(d/path))[::-1] for d in (D,old)]
 assert np.array_equal(x[:51],y[:51]) and np.array_equal(x[120:],y[120:])
a=json.loads((D/'spec.json').read_text());b=json.loads((old/'spec.json').read_text())
for key in ['bones','mounts','floaters']:assert a[key]==b[key]
v=m['V'];parts={k:v[i:j] for k,i,j in a['parts']}
assert np.allclose(parts['Eye1']*[1,-1,1],parts['Eye-1'])
e=parts['Eye1'][:10];normal=np.cross(e[1]-e[0],e[3]-e[0]);normal/=np.linalg.norm(normal)
axis=e[4]-e[0];length=np.linalg.norm(axis);width=np.ptp(e@np.cross(axis/length,normal))
print('Eye length, height, perpendicular inset',length,width,abs(4.35*normal[2]))
print('Original non-nose geometry, mapping, occupied atlas regions and rig data match')
print(len(v),len(m['T']),len(fixed(m)[0]))
