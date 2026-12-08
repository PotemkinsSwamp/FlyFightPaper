"""Closed cut stones in the approved drawing coordinates."""
from pathlib import Path
import sys
B=Path(__file__).resolve().parent
sys.path.insert(0,str(B.parent/'measure'))
from traced import *
from scipy.spatial import Delaunay
V=[];T=[];P=[];ids=[];names=[]
def vert(p):
 V.append(p);return len(V)-1
def face(a,b,c):
 if len({a,b,c})==3:T.append([a,b,c]);P.append(len(ids))
def join(a,b,flip=False):
 for j in range(max(len(a),len(b))):
  u,v=a[j%len(a)],a[(j+1)%len(a)];w,z=b[j%len(b)],b[(j+1)%len(b)]
  if flip:face(u,v,w);face(v,z,w)
  else:face(u,v,z);face(u,z,w)
def finish(i,name):
 k=P.index(len(ids));a=np.array(V)[T[k:]]
 if np.linalg.det(a).sum()<0:T[k:]=[t[::-1] for t in T[k:]]
 ids.append(i);names.append(name)
def loft(i,name,rows):
 rings=[[vert(p) for p in row] for row in rows]
 for j,(a,b) in enumerate(zip(rings,rings[1:])):join(a,b,j%2)
 for a in [rings[0][::-1],rings[-1]]:
  for j in range(1,len(a)-1):face(a[0],a[j],a[j+1])
 finish(i,name)
rows=[[(0,0,0)]]
for x,w,h,l in BODY[1:]:
 rows.append([(x+dx,y*w,z) for dx,y,z in [(0,0,h),(0,.46,h*.76),(0,1,1),(0,.67,l*.62),(0,0,l),(0,-.67,l*.62),(0,-1,1),(0,-.46,h*.76)]])
loft(1,'Sapphire heart',rows)
# Outer fold, a narrow bevel and two broad fans on each side of the wing.
plan=np.array([(196,36),(433,SPAN/2),(386,45),(340,37),(221,49),(303,103),(371,178),(350,60),(285,55)],float)
depth=[0,0,0,0,13.5,9,4,10,13]
for sign in [-1,1]:
 layers=[]
 for side in [1,-1]:
  layer=[]
  for j,((x,y),h) in enumerate(zip(plan,depth)):
   layer.append(layers[0][j] if not h and side<0 else vert((x,sign*y,1+side*h)))
  layers.append(layer)
 for tri in Delaunay(plan).simplices:
  for layer,order in zip(layers,[tri,tri[::-1]]):face(*[layer[j] for j in order])
 finish(2,'Swept wing '+str(sign))
for i,stone in enumerate(BACK):
 rows=[]
 for j,(x,w,h,l) in enumerate(stone):
  if j==0 or not w:rows.append([(x,0,h)]);continue
  # Set shoulders aft of the crest so each leading edge reads as a V from behind.
  rows.append([(x,0,h),(x+9,w*.58,h-5),(x+17,w,l+5),(x,0,l-3),(x+17,-w,l+5),(x+9,-w*.58,h-5)])
 # Tilt the upper faces independently while keeping the buried feet and peak heights.
 for row in rows:
  if len(row)<2:continue
  for j,(x,y,z) in enumerate(row):
   if j==3:continue
   side=y/25
   row[j]=(x+[-7,10,-4][i]*side,y*[.88,1,1][i]+[-4,4,-2][i]*(j==0),z+[5,-6,2][i]*side*(j in [1,5]))
 loft(i+3,'Crown '+str(i+1),rows)
for sign in [-1,1]:
 rows=[]
 for j,(x,c,w,h,l) in enumerate(SPIKE):
  if not w:rows.append([(x,sign*c,h)]);continue
  rows.append([(x+dx,sign*(c+t*w),z) for dx,t,z in [(0,0,h),(6,.66,h-(h-l)*.21),(0,1,(h+l)/2),(0,.28,l),(0,-.72,l+2),(-4,-1,h-(h-l)*.38)]])
 loft(6,'Trailing crystal '+str(sign),rows)
def octagon(x,w,h):
 return [(x,w*y,3+h*z) for y,z in [(0,1),(.76,.72),(1,0),(.76,-.72),(0,-1),(-.76,-.72),(-1,0),(-.76,.72)]]
# Solid collar with a real recessed end. The cyan stone overlaps the floor.
loft(7,'Octagonal collar',[[ (452,0,3) ]]+[octagon(453,22,14)]+[octagon(*r) for r in OUTLET[1:]]+[[(481.8,0,3)]])
# One continuous solid, from just inside the nose to the exposed outlet face.
rows=[[(2,0,.07)]]
for x,w,h,l in BODY[1:-1]:
 z=(h+l)/2
 rows.append([(x,y,z+dz-3) for _,y,dz in octagon(x,.46*w,.31*(h-l))])
rows.extend([octagon(470,12,9),octagon(481,16.95,13.95),octagon(482.4,16.95,13.95),[(483,0,3)]])
loft(8,'Luminous prism',rows)
objects=dict(CoreGlow=[8],BodyShell=[1],Wings=[2],CrestSpikesCollar=[3,4,5,6,7])
V=np.array(V);T=np.array(T);P=np.array(P);ids=np.array(ids)
def underside(x,y):
 hits=[]
 for a,b,c in V[T[ids[P]==2]]:
  mat=np.array([b[:2]-a[:2],c[:2]-a[:2]]).T
  if abs(np.linalg.det(mat))<1e-9:continue
  u,v=np.linalg.solve(mat,[x-a[0],y-a[1]])
  if min(u,v,1-u-v)>-1e-7:hits.append(a[2]+u*(b[2]-a[2])+v*(c[2]-a[2]))
 return min(hits)
mounts=[[x,s*d,round(underside(x,s*d),5)] for x,d in [(290,80),(342,135)] for s in [-1,1]]
if __name__=='__main__':print(len(T),np.ptp(V,0),mounts)
