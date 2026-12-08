"""Compare every downward-facing surface interval in both saved meshes.
The union of all projected boundaries partitions the bottom into rectangles.
Within each rectangle the lowest face, its height and paint family are constant.
"""
from pathlib import Path
import numpy as np,json,sys
from PIL import Image
B=Path(__file__).resolve().parent
r=B/sys.argv[1]
palette=np.array([(32,48,112),(4,252,254),(196,252,29),(244,2,195),(253,3,229)],float)
def faces(folder):
 m=np.load(folder/'mesh.npz');v=m['V'].astype(float)*480;t=v[m['T']]
 normals=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0])
 tex=np.asarray(Image.open(folder/'skin-color.png'))
 assert len(t)%2==0
 out=[]
 for i in range(0,len(t),2):
  if normals[i,2]>=0:continue
  pts=t[i:i+2].reshape(-1,3);a,b,z=pts.min(0);c,d,h=pts.max(0)
  assert z==h and len(np.unique(pts,axis=0))==4
  u,w=m['uv'][i:i+2].mean((0,1));rgb=tex[int((1-w)*1024),int(u*1024)]
  col=np.argmin(np.linalg.norm(palette-rgb,axis=1))
  out.append((a,b,c,d,z,col))
 return out
old,new=map(faces,[B/'r01',r])
def mid(k):
 x=np.unique([p[j] for p in old+new for j in (k,k+2)])
 return (x[1:]+x[:-1])/2
x,y=mid(0),mid(1)
def bottom(f):
 z=np.full((len(y),len(x)),np.inf);paint=np.full(z.shape,-1)
 for a,b,c,d,h,col in f:
  hit=((x>a)&(x<c))[None,:]&((y>b)&(y<d))[:,None]&(h<z)
  z[hit]=h;paint[hit]=col
 return z,paint
a,b=bottom(old);c,d=bottom(new)
print('Bottom intervals',a.size,'height differences',np.sum(a!=c),'paint differences',np.sum(b!=d))
# Report the entire projection, including any upper tread overhang. Then
# separately check the belly itself, without those three upper nose pieces.
def widths(k):
 return np.diff(np.unique([p[j] for p in old+new for j in (k,k+2)]))
area=widths(1)[:,None]*widths(0)[None,:]
diff=(a!=c)|(b!=d)
print('Projected change in square units',area[diff].sum(),'of',area[np.isfinite(a)].sum())
for j,i in zip(*np.where(diff)):
 print('Changed projection',x[i],y[j],a[j,i],c[j,i])
def lower(folder):
 m=np.load(folder/'mesh.npz')
 ids=m['map'][m['part']];v=m['V']*480
 return [(v[t].min(0),v[t].max(0)) for t,i in zip(m['T'],ids) if i in (21,22,23,24)]
for p,q in zip(lower(B/'r01'),lower(r),strict=True):assert np.array_equal(p,q)
# The full base, including the underside of the tip, is level at zero.
# Each changed sample must belong solely to a former upper overhang.
assert np.all(np.isinf(c[diff])) and np.all(a[diff]>0)
assert np.all(b[diff]==1)
assert all(any(lo-.141<x[i]<lo and abs(y[j])>w for lo,w in [(24,7.5),(50,12),(81,15)]) for j,i in zip(*np.where(diff)))
assert np.array_equal(a[~diff],c[~diff]) and np.array_equal(b[~diff],d[~diff])
assert json.loads((r/'spec.json').read_text())['mounts']==json.loads((B/'r01/spec.json').read_text())['mounts']
m=np.load(r/'mesh.npz');v=m['V']*480;ids=m['map'][m['part']]
def part(i):return v[m['T'][ids==i]].reshape(-1,3)
assert np.allclose(v.min(0),[0,-209,-.7]) and np.allclose(v.max(0),[480,209,48])
assert max(part(i)[:,2].max() for i in range(14,18))<=part(9)[:,2].max()
print('Envelope',np.ptp(v,axis=0),'wing thickness',np.ptp(part(11)[:,2]),'triangles',len(ids))
for name in ['chase','concept-rear','back-straight']:
 im=np.asarray(Image.open(r/(name+'.png')).convert('RGB'),int)
 # Record the dimensions of the three rear views inspected visually.
 print(name,im.shape)
