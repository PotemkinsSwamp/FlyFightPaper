"""Closed cut stones in the approved drawing coordinates."""
from pathlib import Path
import sys
B=Path(__file__).resolve().parent
sys.path.insert(0,str(B.parent/'measure'))
from traced import *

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
# Each long cut starts at the shoulder. A separate swept bevel catches the rim light.
for sign in [-1,1]:
 def point(x,y,z):return vert((x,sign*y,z))
 rim=[point(x,y,1) for x,y in WING]
 for side in (1,-1):
  a=point(222,53,1+side*13.5)
  line=[point(364+69*t,46+(SPAN/2-46)*t,1+side*10*(1-t)*h)
        for t,h in [(0,.88),(.21,1.22),(.53,.83),(.79,1.12)]]+[rim[1]]
  def f(i,j,k):face(i,j,k) if side>0 else face(k,j,i)
  f(a,rim[0],rim[1]);f(a,rim[3],rim[0]);f(a,line[0],rim[3])
  for u,v in zip(line,line[1:]):f(a,v,u);f(rim[2],u,v)
  f(rim[2],rim[3],line[0])
 finish(2,'Swept wing '+str(sign))
for i,stone in enumerate(BACK):
 rows=[]
 for j,(x,w,h,l) in enumerate(stone):
  if j==0 or not w:rows.append([(x,0,h)]);continue
  # Set shoulders aft of the crest so each leading edge reads as a V from behind.
  rows.append([(x,0,h),(x+24,w,l+5),(x,0,l-4),(x+24,-w,l+5)])
 loft(i+3,'Crown '+str(i+1),rows)
for sign in [-1,1]:
 rows=[]
 for j,(x,c,w,h,l) in enumerate(SPIKE):
  if not w:rows.append([(x,sign*c,h)]);continue
  rows.append([(x+dx,sign*(c+t*w),z) for dx,t,z in [(0,0,h),(11,1,(h+l)/2),(0,.1,l),(-8,-1,(h+l)/2)]])
 loft(6,'Trailing crystal '+str(sign),rows)
def octagon(x,w,h):
 return [(x,w*y,3+h*z) for y,z in [(0,1),(.76,.72),(1,0),(.76,-.72),(0,-1),(-.76,-.72),(-1,0),(-.76,.72)]]
# Solid collar with a real recessed end. The cyan stone overlaps the floor.
loft(7,'Octagonal collar',[[ (452,0,3) ]]+[octagon(453,22,14)]+[octagon(*r) for r in OUTLET[1:]]+[[(481.8,0,3)]])
loft(8,'Cyan heart face',[[(477,0,3)],octagon(481,16.95,13.95),octagon(482.4,16.95,13.95),[(483,0,3)]])
# The luminous inclusion stays inside the shell and ends inside the collar.
rows=[[(6,0,.25)]]
for x,w,h,l in BODY[1:-1]:
 z=(h+l)*.5
 rows.append([(x,0,z+.32*(h-l)),(x,.43*w,z),(x,0,z-.29*(h-l)),(x,-.43*w,z)])
loft(9,'Internal blue prism',rows+[[(480,0,3)]])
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
