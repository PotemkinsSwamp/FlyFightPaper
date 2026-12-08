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
rows=[[(-54,0,0)]]
for x,w,h,l in BODY[1:3]+[(185,42.5,31.5,-15.5)]+BODY[3:7]+[(425,34,25,-11),BODY[7],(461,27,20,-10)]:
 rows.append([(x,w*t,z) for t,z in [(0,h),(.05,h*.994),(.34,h*.91),(.72,h*.64),(.96,h*.26),(1,1),(.94,l*.32),(.63,l*.78),(0,l)]])
half(1,'Shoulder deck',rows)
# One uninterrupted ridge runs from each shoulder across the blade to its point.
rows=[[(288,27,16)]]
for x,c,w,h,l in [(324,35,12,23,6),(365,43,16,34,0),(406,50,14,27,-3)]:
 rows.append([(x+dx,c+t*w,z) for dx,t,z in [(0,0,h),(.4,.055,h-.45),(6,.89,h*.49+2),(7,1,h*.49),(7,.88,h*.49-3),(0,0,l),(-6,-.88,h*.49-3),(-7,-1,h*.49),(-6,-.89,h*.49+2),(-.4,-.055,h-.45)]])
rows.append([(502,66,1.5)])
nick(rows,2,True)
for sign in [-1,1]:solid(6,'Shoulder blade '+str(sign),strips(rows,True),(sign,))
# Three receding octagonal steps. Each side is cut around a shallow raised diamond.
def octant(x,w,h):
 return [(x,w*t,3+h*z) for t,z in [(0,1),(.76,.72),(1,0),(.76,-.72),(0,-1)]]
rim=[(452,23,17),(454,26,20),(460,26,20),(462,24,18),(463,22,16),
 (464,24,18),(471,24,18),(473,22,16),(474,20,14.8),
 (475,22,16.5),(482,22,16.5),(484,21,16),(485,20,15.5),(485,17,14),(481,17,14)]
half(7,'Three octagonal steps',[[(451,0,3)]]+[octant(*r) for r in rim]+[[(480,0,3)]],.017)
# Only the luminous end of the stone is visible inside the opaque socket.
half(8,'Outlet crystal',[[(477,0,3)],octant(481,16.95,13.95),octant(482.4,16.95,13.95),octant(483.6,8,10.6),[(485,0,3)]])
tip=(206,237)
# Footprints follow the approved sweep. Each contour is an individual split,
# including short broken pieces that bridge the larger buried beds.
upper=[
 [(0,0),(22,24),(35,41),(42,46),(67,79),(59,82),(29,78),(22,81),(0,72)],
 [(29,39),(60,69),(78,87),(83,96),(94,104),(114,134),(91,130),(73,119),(45,107),(28,85)],
 [(78,98),(105,120),(113,125),(128,144),(147,164),(143,168),(162,188),(129,181),(104,164),(85,130)],
 [(133,163),(153,175),(161,184),(165,185),(182,208),(177,211),(188,222),(165,218),(145,201)],
 [(0,52),(24,63),(55,83),(68,109),(61,114),(76,135),(42,129),(32,136),(0,124)],
 [(38,87),(70,103),(90,126),(107,135),(137,177),(115,175),(94,169),(85,172),(63,151),(39,132)],
 [(0,108),(33,116),(54,140),(52,148),(75,179),(65,186),(77,215),(58,207),(54,201),(46,200),(34,193),(28,196),(0,188)],
 [(37,124),(68,141),(91,162),(112,173),(106,179),(120,194),(91,195),(80,201),(60,190),(43,158)],
 [(64,166),(91,167),(123,179),(144,197),(137,202),(158,222),(144,220),(138,213),(124,210),(113,211),(98,205),(86,202),(66,201)],
 [(105,152),(129,166),(151,184),(162,187),(181,214),(166,213),(176,233),(163,228),(160,224),(144,222),(133,212),(118,203)],
 [(150,191),(176,202),(183,210),(188,217),tip,(193,233),(185,231),(181,225),(163,220)],
 [(5,39),(27,55),(39,72),(58,88),(54,94),(79,116),(54,111),(45,106),(19,99),(9,81)]]
lower=[
 [(0,8),(30,42),(52,69),(77,94),(105,128),(121,143),(121,179),(94,184),(65,171),(40,159),(0,151)],
 [(0,123),(27,133),(41,141),(62,161),(85,172),(70,184),(66,194),(42,187),(27,183),(0,177)],
 [(55,146),(81,152),(110,164),(138,187),(159,197),(157,212),(138,207),(116,198),(92,190),(66,189)],
 [(111,143),(119,145),(146,171),(162,189),(178,206),tip,(184,224),(170,213),(145,205),(117,184)]]
centres=[(25,53),(69,94),(117,148),(158,192),(29,101),(78,139),(26,161),(74,171),(101,188),(143,195),(179,219),(36,84),(66,126),(34,166),(102,184),(154,191)]
heights=[22,16,19,11,12,21,7,15,6,10,6,29]
# Local split planes break the longest exposed edges. A shallow notch has
# two unequal shoulders, and its floor falls toward the lower bed.
for j,edges in enumerate([[1,6],[5,7],[3,7],[5],[5,6],[4,5],[1,4],[3,6],[2,8],[2,4],[2,7],[3,6],[5],[2],[2],[4]]):
 poly=(upper+lower)[j]
 for k in sorted(edges,reverse=True):
  a,b=np.array(poly[k],float),np.array(poly[(k+1)%len(poly)],float)
  axis=b-a;length=np.linalg.norm(axis)
  if length<12:continue
  unit=axis/length;inward=np.array([-unit[1],unit[0]])
  mid=a+axis*[.31,.46,.62][(j+k)%3]
  depth=min(3.8,length*.115)
  poly[k+1:k+1]=[tuple(mid-3*unit),tuple(mid+depth*inward),tuple(mid+5*unit+.35*depth*inward)]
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
 for sign in [-1,1]:solid(i,name+' '+str(sign),faces,(sign,))
for j,poly in enumerate(upper+lower):
 def levels(u,v,peak):
  t=1-u/206;x=196+v;y=36+u*(SPAN/2-36)/206
  # Each plate has its own cleavage plane. The stack thins toward the outer rim.
  lead=v-1.15*u;back=191+.24*u-v
  if j<len(upper):
   fall=np.clip(min((lead+8)/20,(back+21)/34),.12,1)
   high=(heights[j]+(3.8 if peak else 0))*t**.82*fall
   low=-.7-.055*j
  else:
   high=1.2+.09*(j-len(upper))
   low=-10.91667+(y-80)*(4.2668/55)
   if j==13:low=-(9 if peak else 6)*t*np.clip((back+21)/36,.19,1)
   if j==14:low=-(16 if peak else 11)*t*np.clip((back+21)/36,.19,1)
   if j==15:low=-(12 if peak else 7)*t
  if (u,v)==tip:high=low=0
  return x,y,1+high,1+low
 slab(2,'Layer '+str(j+1),poly,centres[j],levels)
# Three broad ventral plates per side. Offset their broken ends along the keel.
for j,(x0,x1) in enumerate([(85,234),(190,349),(305,455)]):
 rows=[[(x0,0.12*np.interp(x0,*np.array(BODY)[:,[0,1]].T),-5)]]
 for t in [.23,.72,.91]:
  x=x0+t*(x1-x0);w=np.interp(x,*np.array(BODY)[:,[0,1]].T)
  l=np.interp(x,*np.array(BODY)[:,[0,3]].T)
  rows.append([(x+dx,max(.04,w*q),z) for dx,q,z in [
   (-10,.01,l+4),(0,.44,l+8),(6,.89,-1),(9,.83,-7),
   (1,.49,max(-16.9,l-1)),(-10,.015,l+.4)]])
 rows.append([(x1,.32*w,l+1)])
 for sign in [-1,1]:solid(10,'Keel '+str(j+1)+' '+str(sign),strips(rows,True),(sign,))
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
objects=dict(CoreGlow=[8],BodyShell=[1,9,10],Wings=[2],CrestSpikesCollar=[3,4,5,6,7])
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
