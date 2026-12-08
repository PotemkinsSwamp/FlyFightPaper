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
def nick(rows,j,blade=False):
 # Keep all ridge stations. Cut one small V into the exposed side bevel.
 a,b=np.array(rows[j]),np.array(rows[j+1])
 added=[]
 for t,depth in [(.35,0),(.48,1),(.55,0)]:
  q=a*(1-t)+b*t
  for k,amount in ([(2,2.3),(3,3.9),(4,2.3)] if blade else [(2,1.7),(3,3.6),(4,3.6),(5,1.7)]):
   q[k,1]-=depth*amount
  added.append(list(map(tuple,q)))
 rows[j+1:j+1]=added
def plate(i,name,stations):
 rows=[]
 for x,s,w,h,d,l in stations:
  if not w:rows.append([(x,0,h)]);continue
  rows.append([(x+s*t,w*t,z) for t,z in [(0,h),(.045,h-.018*d),(.88,h-.88*d),(1,h-d-1.1),(1,h-d-3),(.86,l+1),(0,l)]])
 nick(rows,2)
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
nick(rows,2,True)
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
# Approved drawing coordinates, outwards from the shoulder and aft from its point.
# Lower plates extend under the upper ones. Short returns along the back cut the chips.
tip=(206,237)
front=lambda u:(u,237*u/206)
upper=[
 [(0,0),front(94),(57,96),(0,70)],
 [front(88),front(171),(137,181),(97,148),(51,93)],
 [(0,63),(56,89),(101,143),(143,181),(47,151),(0,127)],
 [(0,120),(52,146),(68,200),(74,216),(38,201),(34,196),(32,199),(0,190)],
 [(39,143),(138,175),(163,215),(167,230),(134,221),(132,213),(128,219),(94,210),(63,200)],
 [(128,172),front(166),tip,(194,234),(190,233),(189,227),(176,229),(158,215)]]
lower=[
 [(0,0),front(142),(144,191),(0,140)],
 [(0,129),(143,180),(146,221),(134,218),(132,214),(128,216),(94,207),(69,198),(70,207),(38,198),(34,193),(32,196),(0,187)],
 [front(134),tip,(195,232),(191,226),(176,227),(163,214),(165,227),(139,220),(125,175)]]
# Cut a polygon around a chosen high point. Clip only the corners hidden
# from that point, keeping the broad visible planes uninterrupted.
def cross(a,b,c):return (b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])
def cuts(poly,centre):
 ring=list(range(len(poly)));out=[]
 if sum(cross((0,0),a,b) for a,b in zip(poly,poly[1:]+poly[:1]))<0:ring.reverse()
 def inside(q,a,b,c):return min(cross(a,b,q),cross(b,c,q),cross(c,a,q))>=-1e-8
 while any(cross(poly[i],poly[j],centre)<=0 for i,j in zip(ring,ring[1:]+ring[:1])):
  choices=[]
  for k,j in enumerate(ring):
   i,l=ring[k-1],ring[(k+1)%len(ring)];a,b,c=poly[i],poly[j],poly[l]
   if cross(a,b,c)<=0 or inside(centre,a,b,c):continue
   if any(inside(poly[t],a,b,c) for t in ring if t not in (i,j,l)):continue
   choices.append((min(cross(a,b,centre),cross(b,c,centre)),k,(i,j,l)))
  _,k,tri=min(choices);out.append(tri);ring.pop(k)
 return out+[(i,j,-1) for i,j in zip(ring,ring[1:]+ring[:1])],ring
def slab(i,name,poly,centre,levels):
 tris,_=cuts(poly,centre)
 # Orient perimeter consistently with the fan.
 forward=sum(cross((0,0),a,b) for a,b in zip(poly,poly[1:]+poly[:1]))>0
 top=[];base=[]
 for j,(u,v) in enumerate(poly+[centre]):
  x,y,h,l=levels(u,v,j==len(poly))
  top.append((x,y,h));base.append((x,y,l))
 faces=[]
 for t in tris:
  faces.extend([tuple(top[k] for k in t),tuple(base[k] for k in t[::-1])])
 for j in range(len(poly)):
  k=(j+1)%len(poly);a,b=(j,k) if forward else (k,j)
  faces.extend([(top[b],top[a],base[a]),(top[b],base[a],base[b])])
 # Fold the front eight units into a knife bevel, leaving the seating planes intact.
 def distance(p):return p[0]-196-(p[1]-36)*237/(SPAN/2-36)
 def bevel(p):
  x,y,z=p;return (x,y,1+(z-1)*(.065+.935*np.clip(distance(p)/8,0,1)))
 cut=[]
 for tri in faces:
  if len(set(tri))<3:continue
  for sign in [-1,1]:
   polygon=[]
   for a,b in zip(tri,tri[1:]+tri[:1]):
    da,db=distance(a)-8,distance(b)-8
    if sign*da>=0:polygon.append(bevel(a))
    if da*db<0:
     a,b=sorted((a,b));da,db=distance(a)-8,distance(b)-8
     polygon.append(bevel(tuple(np.array(a)+(np.array(b)-a)*da/(da-db))))
   for k in range(1,len(polygon)-1):cut.append((polygon[0],polygon[k],polygon[k+1]))
 for sign in [-1,1]:solid(i,name+' '+str(sign),cut,(sign,))
centres=[(26,57),(109,139),(46,124),(30,166),(105,196),(172,212),(65,104),(59,174),(158,205)]
for j,poly in enumerate(upper+lower):
 def levels(u,v,peak):
  t=1-u/206;x=196+v;y=36+u*(SPAN/2-36)/206
  if j<6:
   high=[14,12,9,6,6.8,5][j]*t+(3.4 if peak else 0)*t
   low=-.65-j*.09
  else:
   high=1.35+(j-6)*.13
   low=-10.91667+(y-80)*(4.2668/55)
   if j==7:low+=2.4+(1.4 if peak else 0)
   if j==8:low=-10*t-(.7 if peak else 0)
  if (u,v)==tip:high=low=0
  return x,y,1+high,1+low
 slab(2,'Layer '+str(j+1),poly,centres[j],levels)
# Three swept side plates per flank. The inner edges tuck into the deck.
for j,(start,end) in enumerate([(213,317),(277,386),(348,454)]):
 rows=[]
 for t in [0,.28,.81,1]:
  x=start+t*(end-start);w=np.interp(x,*np.array(BODY)[:,[0,1]].T)
  h=np.interp(x,*np.array(BODY)[:,[0,2]].T)
  if t==0:rows.append([(x,.55*w,.81*h)]);continue
  rows.append([(x+dx,w*q,h*z) for dx,q,z in [
   (-12,.38,.86),(0,.59,1.02-.055*j),(11,.92,.53),(12,.97,.41),
   (10,.96,.28),(0,.65,.42),(-12,.38,.58)]])
 rows.append([(end+18,.66*w,h*.53)])
 for sign in [-1,1]:solid(9,'Flank '+str(j+1)+' '+str(sign),strips(rows,True),(sign,))
floaters=[[x,s*y,1] for x,y in [(451,198),(467,222),(501,103)] for s in [-1,1]]
objects=dict(CoreGlow=[8],BodyShell=[1,9],Wings=[2],CrestSpikesCollar=[3,4,5,6,7])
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
