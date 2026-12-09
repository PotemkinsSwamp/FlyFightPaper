"""Replace only the forward cloth patch and the two eye inserts. Preserve the rest of the atlas."""
from pathlib import Path
import numpy as np, triangle,json,shapely
from shapely.geometry import Polygon,LineString
from PIL import Image
D=Path(__file__).resolve().parent;old=D.parent/'r04'
m=np.load(old/'mesh.npz');spec=json.loads((old/'spec.json').read_text())
V,T,U,K=m['V'],m['T'],m['uv'],m['tags']
# Local cheek coordinates, measured on the right and reflected to the left.
eye=np.array([(125,24.1),(133,24.9),(142,26.4),(151,28.2),(157,29.5),(152,31.0),(146,31.6),(140,30.9),(134,29.1),(129,26.6)])
rim=np.array([(117,22.5),(124,21.2),(134,21.6),(145,23.1),(158,25.6),(166,29.6),(158,32.2),(148,33.6),(138,32.5),(128,29.5),(121,26.3)])
def band(x,y):return .42*x-1.12*y-12
eye[:,1]-=1.35
depth=4.35
def pos(p,d=0):return np.array([*p,band(*p)-d])
def planar(poly):
 r=triangle.triangulate(dict(vertices=poly,segments=[(i,(i+1)%len(poly)) for i in range(len(poly))]),'pQ')
 return r['triangles']
def uv(p,zone):
 x,y,z=p;y=abs(y)
 if zone=='cloth':return ((5 if p[1]>=0 else 264)+1.29*x,59+y)
 if zone=='inside':return (522+.57*x,59+y)
 if zone=='socket':return (652+3.45*(x-114),59+3.1*(y-18))
 if zone=='eye':return (850+4.65*(x-122),59+4*(y-21))
 raise ValueError(zone)
out=[];faces=[];maps=[];tags=[];parts=[];sharp=[]
def add(key,v,f,u):
 a=len(out);out.extend(v);faces.extend(np.asarray(f)+a);maps.extend(u);tags.extend([key]*len(f));parts.append([key,a,len(out)])
def insert(key,sign):
 p=np.vstack([[pos(q,d) for q in eye] for d in [depth,depth+.85]])
 n=len(eye);f=[]
 for i,j,k in planar(eye):f.extend([(i,j,k),(k+n,j+n,i+n)])
 for i in range(n):
  j=(i+1)%n;f.extend([(j,i,i+n),(j,i+n,j+n)])
 p[:,1]*=sign;f=np.asarray(f)[:,::sign]
 u=np.array([[uv(q,'eye') for q in p[t]] for t in f])
 # Give narrow side faces their own nondegenerate dark texels.
 for j,t in enumerate(f):
  if np.ptp(p[t,2]-band(p[t,0],abs(p[t,1])))>.1:u[j]=[(642,62),(645,62),(642,65)]
 add(key,p,f,u/1024)
def patch(a,b,mask):
 v=V[a:b];n=len(v)//2;t=T[mask]-a
 top=(t.max(1)<n)&(v[t,0].max(1)<=191)
 oldeye=np.isin(t%n,np.arange(254,274)).all(1)
 replace=top|((t.min(1)>=n)&(v[t,0].max(1)<=191))|oldeye
 f=list(map(tuple,t[~replace]));u=list(U[mask][~replace]*1024);p=list(v)
 boundary=set()
 for tri in t[top]:
  for i,j in zip(tri,np.roll(tri,-1)):
   if (j,i) in boundary:boundary.remove((j,i))
   else:boundary.add((i,j))
 loop={i:j for i,j in boundary if not 254<=i<274}
 order=[0]
 while loop[order[-1]]!=0:order.append(loop[order[-1]])
 xy=[tuple(v[i,:2]) for i in order];ids=order.copy();low=[i+n for i in order]
 edges=[(i,(i+1)%len(order)) for i in range(len(order))]
 crease=[]
 def point(x,y,h,thick=1.15):
  if (x,y) in xy:return xy.index((x,y))
  xy.append((x,y));ids.append(len(p));p.append((x,y,h));low.append(len(p));p.append((x,y,min(h-thick,band(x,abs(y))-7.7) if 106<x<180 and abs(y)>14 else h-thick));return len(xy)-1
 def path(seq):
  for i,j in zip(seq,seq[1:]):edges.append((i,j));crease.append((ids[i],ids[j]))
 ridge=[point(x,0,z) for x,z in [(14,3.4),(55,15),(91,24),(114,29),(145,35),(168,36)]]
 path(ridge+[order.index(423)])
 rings=[]
 for sign in [-1,1]:
  r=[point(x,sign*y,band(x,y),7.2) for x,y in rim];rings.append(r)
  edges.extend(zip(r,r[1:]+r[:1]))
  # High brow sweeps from the centre ridge to the upper lip and back into the hood.
  path([ridge[1],point(86,sign*10,17.8),point(107,sign*17.6,15.9),*r[:6],point(174,sign*26,25)])
  path([ridge[0],point(67,sign*15,5.2),point(101,sign*21.9,7.1),r[10],r[9],r[8],r[7],r[6],point(176,sign*39,12)])
  path([point(107,sign*17.6,15.9),point(139,sign*19.8,24.7),point(174,sign*26,25)])
  for x,y in [(111,21),(157,24),(170,30),(148,36),(128,32)]:
   if y>np.interp(x,[75,145,191],[21,39,56])-1:continue
   if Polygon(rim).distance(shapely.Point(x,y))<1:continue
   h=band(x,y)+(2 if y<25 else 0)
   point(x,sign*y,h,4)
 def face(tri,zone):
  f.append(tuple(tri));coords=np.array([uv(p[i],zone) for i in tri])
  if zone=='cloth' and sum(p[i][1] for i in tri)<0:
   for j,i in enumerate(tri):
    if p[i][1]==0:coords[j,0]+=259
  if zone=='cloth' and np.ptp(coords[:,0])>180:
   coords=np.array([(5+1.29*p[i][0],59+p[i][1]) for i in tri])
  u.append(coords)
 r=triangle.triangulate(dict(vertices=xy,segments=edges,holes=[(141,28),(141,-28)]),'pQ')
 assert len(r['vertices'])==len(xy),r['vertices'][len(xy):]
 for i,j,k in r['triangles']:
  face([ids[i],ids[j],ids[k]],'cloth');face([low[k],low[j],low[i]],'inside')
 for sign,ring in zip([-1,1],rings):
  back=rim.copy();back[1:5,1]-=1.15
  base=[]
  for q in back:
   x,y,z=pos(q,depth+.22);base.append(len(p));p.append((x,sign*y,z))
  for tri in planar(back):face([base[j] for j in tri[::sign]],'socket')
  for tri in planar(rim):face([low[ring[j]] for j in tri[::-sign]],'inside')
  for j in range(len(ring)):
   k=(j+1)%len(ring);i,l=ids[ring[j]],ids[ring[k]]
   crease.extend([(i,l),(base[j],base[k])])
   # Unwrap each lip by longitudinal distance around the opening and depth.
   for tr,coords in [([i,l,base[k]],[(j,0),(j+1,0),(j+1,1)]),([i,base[k],base[j]],[(j,0),(j+1,1),(j,1)])]:
    f.append(tuple(tr[::sign]));u.append([(655+16*x,112+5*y) for x,y in coords[::sign]])
 used,inv=np.unique(f,return_inverse=True);remap=dict(zip(used,range(len(used))))
 sharp.extend([[len(out)+remap[i],len(out)+remap[j]] for i,j in crease])
 add('Shroud',np.array(p)[used],inv.reshape(-1,3),np.array(u)/1024)
for key,a,b in spec['parts']:
 mask=K==key
 if key=='Shroud':patch(a,b,mask)
 elif key.startswith('Eye'):insert(key,int(key[3:]))
 else:add(key,V[a:b],T[mask]-a,U[mask])
# Sweep the sockets outward towards the temples. Carry the attached cloth with them.
# The original join, outer silhouette and centre ridge stay fixed.
out=np.asarray(out)
for key,a,b in parts:
 if key!='Shroud' and not key.startswith('Eye'):continue
 for q in out[a:b]:
  x,y,z=q;u=abs(y)
  if not 101<x<178 or u<8:continue
  span=np.interp(x,[75,145,191],[21,39,56])
  t=min(1,(x-101)/16,(178-x)/12,(u-8)/10,max(0,(span-u)/5))
  q[1]+=np.sign(y)*.24*(x-141)*t
  q[2]-=.07*(x-141)*t
spec['parts']=parts;spec['sharp']=sharp
(D/'spec.json').write_text(json.dumps(spec,indent=1))
np.savez_compressed(D/'mesh.npz',V=out,T=faces,uv=maps,tags=tags)
print(len(out),len(faces));assert len(faces)<=6000
