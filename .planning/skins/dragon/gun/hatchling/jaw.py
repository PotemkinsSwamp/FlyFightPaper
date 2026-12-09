"""Open the original snout along its two existing cheek edges."""
from score import *
from PIL import Image
v,t=load('low');u=np.load(D/'atlas.npz')['u']
if len(t)==598:
 tip=int(v[:,0].argmin());assert tip==286 and np.allclose(v[tip],[.00213,0,-.0738],atol=.0001)
 lower=len(v);v=np.vstack([v,[.009,0,-.088]])
 v[tip,2]=-.070
 for f in t:
  if tip in f and any(j in f for j in [281,285,273,298]):f[f==tip]=lower
 t=np.vstack([t,[tip,288,295],[lower,295,288]])
 # Use empty atlas space. Both inside faces darken towards the hinge.
 patch=np.array([[249,143],[243,146],[243,140]],float)/256
 u=np.concatenate([u,[patch,patch]])
 np.savez_compressed(D/'low.npz',v=v,t=t);np.savez_compressed(D/'atlas.npz',u=u)
assert len(t)==600
occupied=np.zeros((256,256),np.uint8)
for f in u[:-2]:cv2.fillConvexPoly(occupied,np.rint(f*256).astype('i'),1)
assert not occupied[135:152,239:255].any()
for name in ['color','glow']:
 path=D/(name+'.png');im=np.array(Image.open(path))[::-1].copy()
 if name=='color':
  a=np.clip((np.arange(239,255)-242)/8,0,1)[:,None]
  im[135:152,239:255]=[19,10,14]+a*[72,20,9]
 else:im[135:152,239:255]=0
 Image.fromarray(im[::-1]).save(path)
