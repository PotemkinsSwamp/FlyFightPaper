from pathlib import Path
import numpy as np,math,json
from shapely.geometry import Polygon,Point,LineString
import triangle
D=Path(__file__).resolve().parent
old=np.load(D/'../../r01/mesh.npz');prev=np.load(D/'../../r02/mesh.npz')
def part(m,k):
 t=m['T'][m['tags']==k];i,f=np.unique(t,return_inverse=True)
 return m['V'][i].astype(float),f.reshape(-1,3)
# The boundary follows the existing hood surface outside its openings.
# Split it at every original triangle crossing for an exact future weld.
def sample(v,t,x,y):
 p=v[t];a=p[:,1,:2]-p[:,0,:2];b=p[:,2,:2]-p[:,0,:2];q=np.array([x,y])-p[:,0,:2]
 cross=lambda a,b:a[:,0]*b[:,1]-a[:,1]*b[:,0]
 den=cross(a,b);safe=np.where(abs(den)>1e-9,den,1)
 u=cross(q,b)/safe;w=cross(a,q)/safe
 ok=(abs(den)>1e-9)&(u>=-1e-5)&(w>=-1e-5)&(u+w<=1.00001)
 if not ok.any():raise ValueError((x,y))
 return float(np.max(((1-u-w)*p[:,0,2]+u*p[:,1,2]+w*p[:,2,2])[ok]))
hv,ht=part(prev,'Shroud');hv[:,1]*=-1;ht=ht[(ht<len(hv)//2).all(1)]
line=LineString([(226,62),(308,58),(375,60),(423,70),(474,78),(527,76)])
def seam():
 xs={p[0] for p in line.coords}
 for f in ht:
  for i,j in zip(f,np.roll(f,1)):
   p=LineString(hv[[i,j],:2]).intersection(line)
   if p.geom_type=='Point' and not p.is_empty:xs.add(round(p.x,6))
 out=[]
 for x in sorted(xs):
  y=np.interp(x,*np.array(line.coords).T)
  if not out or x-out[-1][0]>.0001:out.append((x,y,sample(hv,ht,x,y)))
 return np.array(out)
root=seam()
ov,ot=part(old,'WingL');ov[:,1]*=-1
rim=ov[28:35];lower=ov[103:110]
outline=[(246,83),(270,148),(302,221),(304,240),(309,228),(326,274),(349,319),(363,334),(358,320),(397,367),(394,355),(422,388),(496,452),(481,397),(485,380),(471,386),(474,367),(468,374),(469,345),(490,319),(486,314),(528,332),(502,302),(506,298),(492,301),(476,260),(484,246),(472,248),(484,222),(477,192),(487,172),(448,157),(438,133),(456,107),(495,92)]
border=list(map(tuple,root[::-1,:2]))+outline
poly=Polygon(border,[rim[:,:2]]);assert poly.is_valid
# Three individual surface spars follow the painted fan. They follow the underlying cloth crests.
# Give each narrow spar a gently bowed centreline. The same edges are
# constraints in the cloth triangulation so the metal remains seated throughout.
paths=[]
for x,y,X,Y,bow in [(250,76,479,426,10),(258,73,465,288,5),(272,70,457,178,7)]:
 paths.append([(x+(X-x)*t-bow*math.sin(math.pi*t),y+(Y-y)*t) for t in np.linspace(0,1,9)])
def crest(j,t):return [17-20*t,18-23*t,19-22*t][j]+1.3*math.sin(math.pi*t)
def z(x,y):
 d=Polygon(rim[:,:2]).distance(Point(x,y))
 h=np.interp(x,root[:,0],root[:,2]);dy=y-np.interp(x,root[:,0],root[:,1])
 base=8-.024*y-9*np.sin((x-.54*y-215)/49)**2+3.3*np.sin(.053*x-.033*y)
 for path in paths:
  dist=LineString(path).distance(Point(x,y));base+=6.7*np.exp(-(dist/12)**2)
 # The outer cloth rolls down gently from the fitted hood boundary.
 t=1-np.exp(-max(0,dy)/38)
 val=h*(1-t)+base*t
 # Keep the spars on long, gently sloping crests. The membrane sags between them.
 for j,path in enumerate(paths):
  distance=LineString(path).distance(Point(x,y))
  ridge=crest(j,np.clip((y-path[0][1])/(path[-1][1]-path[0][1]),0,1))
  blend=np.exp(-(distance/11)**2)*min(1,max(0,dy/22))
  val+=blend*(ridge-val)
 # Continue the slope of the actual hood for the first few units of shoulder.
 if 226<x<527 and 0<dy<20:
  sy=y-dy
  try:slope=(h-sample(hv,ht,x,sy-1.0))
  except ValueError:slope=-.65
  val+=(h+slope*dy-val)*(1-dy/20)**2
 if d<19:
  oldz=sample(ov,ot,x,y)
  val=oldz+(val-oldz)*min(1,d/19)
 return val-10*np.exp(-((x-449)/22)**2-((y-147)/24)**2)
V=[];F=[];tags=[]
def add(k,p,t):
 a=len(V);V.extend(p);F.extend(np.array(t)+a);tags.extend([k]*len(t))
def shoulder():
 # Use the actual hood triangles inside the cut. Only this narrow context strip
 # is included. Split the shared boundary at the same intersections on both sides.
 band=Polygon(list(line.coords)+[(527,69),(501,75),(473,74),(445,67),(396,55),(375,43),(312,49),(226,43)])
 pieces=[]
 for f in ht:
  g=Polygon(hv[f,:2]).intersection(band)
  for q in getattr(g,'geoms',[g]):
   if q.geom_type=='Polygon' and q.area>1e-6:pieces.append(q)
 return pieces
def cloth():
 pts=border+list(map(tuple,rim[:,:2]));e=[]
 for a,b in [(0,len(border)),(len(border),len(pts))]:e.extend((i,i+1 if i+1<b else a) for i in range(a,b))
 grid=[(x,y) for x in range(251,505,39) for y in range(83,420,44)]
 steel={}
 for j,path in enumerate(paths):
  for i,(x,y) in enumerate(path):
   assert poly.contains(Point(x,y)),(x,y)
   steel[len(pts)]=crest(j,i/(len(path)-1))
   if i:e.append((len(pts)-1,len(pts)))
   pts.append((x,y));grid.extend([(x+14,y),(x-14,y)])
 for p in grid:
  if poly.contains(Point(p)) and poly.boundary.distance(Point(p))>5 and min(math.dist(p,q) for q in pts)>10:pts.append(p)
 r=triangle.triangulate(dict(vertices=pts,segments=e,holes=[Polygon(rim[:,:2]).representative_point().coords[0]]),'pQ')
 # Stitch the unchanged hood sample into the same cloth surface.
 xy=list(r['vertices']);tris=list(r['triangles'])
 def index(p):
  d=np.linalg.norm(np.array(xy)-p,axis=1);j=d.argmin()
  if d[j]<.0002:return j
  xy.append(np.array(p));return len(xy)-1
 import shapely
 for q in shoulder():
  for tri in shapely.constrained_delaunay_triangles(q).geoms:
   a,b,c=[index(p) for p in list(tri.exterior.coords)[:3]]
   if len({a,b,c})<3:continue
   tris.append((a,b,c) if np.linalg.det([xy[b]-xy[a],xy[c]-xy[a]])>0 else (a,c,b))
 original=len(r['vertices']);r=dict(vertices=np.array(xy),triangles=np.array(tris))
 xy=r['vertices'];n=len(xy);top=[];bottom=[]
 for i,(x,y) in enumerate(xy):
  if len(border)<=i<len(border)+7:
   j=i-len(border);a,b=rim[j,2],lower[j,2]
  elif i>=original:
   a=sample(hv,ht,x,y);b=a-1.1
  else:
   a=root[-1-i,2] if i<len(root) else steel[i] if i in steel else z(x,y);b=a-1.1-4*np.exp(-((x-444)/28)**2-((y-146)/23)**2)-min(1,poly.boundary.distance(Point(x,y))/15)*(3+9*max(0,1-(y-60)/90))
  top.append((x,-y,a));bottom.append((x,-y,b))
 faces=[];boundary=set()
 for tri in r['triangles']:
  tri=tuple(map(int,tri[::-1]));faces.extend([tri,tuple(i+n for i in tri[::-1])])
  for i,j in zip(tri,tri[1:]+tri[:1]):
   if (j,i) in boundary:boundary.remove((j,i))
   else:boundary.add((i,j))
 # Copy the original wall diagonals as well as both rings.
 for i,j in sorted(boundary):
  if len(border)<=i<len(border)+7:continue
  faces.extend([(j,i,i+n),(i+n,j+n,j)])
 lookup={28+i:len(border)+i for i in range(7)}
 lookup.update({103+i:len(border)+i+n for i in range(7)})
 walls=[tuple(lookup[k] for k in f) for f in ot if set(f)<=lookup.keys() and min(f)<75<=max(f)]
 assert len(walls)==14
 faces.extend(walls);add('Cloth',top+bottom,faces)
 return n
def spars(n):
 v=np.array(V[:n]);v[:,1]*=-1;t=np.array([f for f in F if max(f)<n])
 for j,path in enumerate(paths):
  # Follow real cloth slopes between the design landmarks.
  def follow(a,b):
   q=np.linspace(a,b,13);h=np.array([sample(v,t,*r) for r in q])
   err=abs(h-np.linspace(h[0],h[-1],len(q)));i=err.argmax()
   if err[i]<.72 or math.dist(a,b)<6:return [a]
   return follow(a,q[i])+follow(q[i],b)
  path=sum([follow(a,b) for a,b in zip(path,path[1:])],[])+[path[-1]]
  p=[];faces=[]
  for i,(x,y) in enumerate(path):
   h=sample(v,t,x,y);w=1.95-1.1*i/(len(path)-1)
   # Cross section perpendicular to the projected centreline.
   dx,dy=np.subtract(path[min(i+1,len(path)-1)],path[max(i-1,0)]);L=np.hypot(dx,dy)
   for side,rise in [(-1,0),(0,1),(1,0),(0,-.7)]:
    p.append((x-side*w*dy/L,-y-side*w*dx/L,h+.57+w*rise))
  for i in range(len(path)-1):
   for k in range(4):
    a=i*4+k;b=i*4+(k+1)%4;faces.extend([(a,b,b+4),(a,b+4,a+4)])
  a=len(p)-4;faces.extend([(0,2,1),(0,3,2),(a,a+1,a+2),(a,a+2,a+3)])
  if sum(np.dot(p[i],np.cross(p[k],p[l])) for i,k,l in faces)<0:faces=[q[::-1] for q in faces]
  add('Spar'+str(j+1),p,faces)
def build():
 n=cloth();spars(n);add('Light',*part(old,'WingLightL'));print('root',len(root),'triangles',len(F));return n
if __name__=='__main__':build()
