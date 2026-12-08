"""Closed cut stones in the approved drawing coordinates."""
from pathlib import Path
import sys
B=Path(__file__).resolve().parent
sys.path.insert(0,str(B.parent/'measure'))
from traced import *
# Construct one side of every cut. Reflect the actual triangles, including bevels.
V=[];T=[];P=[];ids=[];names=[]
def solid(i,name,faces,signs=(1,-1)):
 index={};start=len(T)
 for sign in signs:
  for tri in faces:
   t=[]
   for x,y,z in tri:
    key=(x,sign*y,z)
    if key not in index:index[key]=len(V);V.append(key)
    t.append(index[key])
   if len(set(t))==3:T.append(t[::sign]);P.append(len(ids))
 a=np.array(V)[T[start:]]
 if np.linalg.det(a).sum()<0:T[start:]=[t[::-1] for t in T[start:]]
 ids.append(i);names.append(name)
def strips(rows,closed=False,relief=0):
 faces=[]
 for a,b in zip(rows,rows[1:]):
  for j in range(max(len(a),len(b))-(not closed)):
   u,v,w,t=a[j%len(a)],a[(j+1)%len(a)],b[(j+1)%len(b)],b[j%len(b)]
   if relief and len(set([u,v,w,t]))==4:
    c=np.mean([u,v,w,t],0);c[1:]+=relief*(c[1:]-[0,3])
    faces.extend([(u,v,c),(v,w,c),(w,t,c),(t,u,c)])
   else:faces.extend([(u,v,w),(u,w,t)])
 return faces
def half(i,name,rows,relief=0):
 faces=strips(rows,relief=relief)
 for r in [rows[0][::-1],rows[-1]]:
  if len(r)>1:
   a,b=r[0],r[-1];c=((a[0]+b[0])/2,0,(a[2]+b[2])/2)
   faces.extend((u,v,c) for u,v in zip(r,r[1:]))
 solid(i,name,faces)
# Arrow plates. The trailing cut runs aft at the sides, exposing the next central ridge.
# Each station specifies centre x, edge sweep, half width, ridge height, side drop and seat.
def plate(i,name,stations):
 rows=[]
 for x,s,w,h,d,l in stations:
  if not w:rows.append([(x,0,h)]);continue
  rows.append([(x+s*t,w*t,z) for t,z in [(0,h),(.045,h-.018*d),(.88,h-.88*d),(1,h-d-1.1),(1,h-d-3),(.86,l+1),(0,l)]])
 half(i,name,rows)
plate(3,'Forward arrow',[(170,0,0,28,0,0),(193,19,17,43,9,28),(212,21,20,46,10,28),(244,31,21,45,10,26)])
plate(4,'Middle arrow',[(220,0,0,28,0,0),(245,28,20,37,9,25),(260,25,22,52,11,25),(290,34,22,50,11,24)])
plate(5,'Long shield',[(268,0,0,27,0,0),(291,33,22,41,11,22),(313,25,25,54,12,21),(377,0,23,49,12,20),(425,-17,15,38,9,17),(470,0,0,28,0,0)])
# Wide folded base, with the last shoulder cut back to expose the stepped collar.
rows=[[(0,0,0)]]
for x,w,h,l in BODY[1:3]+[(185,42.5,31.5,-15.5)]+BODY[3:7]+[(425,34,25,-11),BODY[7],(461,27,20,-10)]:
 rows.append([(x,w*t,z) for t,z in [(0,h),(.05,h*.994),(.34,h*.91),(.72,h*.64),(.96,h*.26),(1,1),(.94,l*.32),(.63,l*.78),(0,l)]])
half(1,'Shoulder deck',rows)
# One uninterrupted ridge runs from each shoulder across the blade to its point.
rows=[[(288,27,16)]]
for x,c,w,h,l in [(324,35,12,23,6),(365,43,16,34,0),(406,50,14,27,-3)]:
 rows.append([(x+dx,c+t*w,z) for dx,t,z in [(0,0,h),(.4,.055,h-.45),(6,.89,h*.49+2),(7,1,h*.49),(7,.88,h*.49-3),(0,0,l),(-6,-.88,h*.49-3),(-7,-1,h*.49),(-6,-.89,h*.49+2),(-.4,-.055,h-.45)]])
rows.append([(556,74.5,5)])
for sign in [-1,1]:solid(6,'Shoulder blade '+str(sign),strips(rows,True),(sign,))
# Three receding octagonal steps. Each side is cut around a shallow raised diamond.
def octant(x,w,h):
 return [(x,w*t,3+h*z) for t,z in [(0,1),(.76,.72),(1,0),(.76,-.72),(0,-1)]]
rim=[(452,23,17),(454,26,20),(460,26,20),(462,24,18),(463,22,16),
 (464,24,18),(471,24,18),(473,22,16),(474,20,14.8),
 (475,22,16.5),(482,22,16.5),(484,21,16),(485,20,15.5),(485,17,14),(481,17,14)]
half(7,'Three octagonal steps',[[(451,0,3)]]+[octant(*r) for r in rim]+[[(480,0,3)]],.017)
rows=[[(2,0,.07)]]
for x,w,h,l in BODY[1:-1]:
 rows.append([(x,y,z-3+(h+l)/2) for _,y,z in octant(x,.46*w,.31*(h-l))])
rows.extend([octant(470,12,9),octant(481,16.95,13.95),octant(482.4,16.95,13.95),octant(482.8,13.6,11.5),octant(483.6,8,10.6),[(485,0,3)]])
half(8,'Luminous prism',rows,.023)
# Original underside and exact mounting heights. The new upper fold runs to the tip.
plan=[(196,36),(433,SPAN/2),(386,45),(340,37),(221,49),(303,103),(371,178),(350,60),(285,55)]
depth=[0,0,0,0,13.5,9,4,10,13]
bottom=[(6,2,1),(6,4,5),(6,1,0),(4,6,0),(6,7,2),(7,6,5),(7,3,2),(4,8,5),(8,7,5),(7,8,3),(8,4,0),(3,8,0)]
lower=[(x,y,1-h) for (x,y),h in zip(plan,depth)]
upper=lower[:4]+[(221,49,14.5),(350,60,10),(285,50,12),(377,48,3),(225,49.2,13.3)]
top=[(0,1,4),(4,1,8),(8,1,5),(5,1,7),(7,1,2),(3,7,2),(3,5,7),(3,6,5),(6,4,8),(6,8,5),(0,4,6),(0,6,3)]
faces=[tuple(lower[j] for j in t) for t in bottom]+[tuple(upper[j] for j in t) for t in top]
for sign in [-1,1]:solid(2,'Folded wing '+str(sign),faces,(sign,))
objects=dict(CoreGlow=[8],BodyShell=[1],Wings=[2],CrestSpikesCollar=[3,4,5,6,7])
V=np.array(V);T=np.array(T);P=np.array(P);ids=np.array(ids)
# The shared size checker expects the parent hull first.
order=np.argsort(ids,kind='stable')
P=np.argsort(order)[P];ids=ids[order];names=[names[j] for j in order]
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
