from pathlib import Path
import sys
D=Path(__file__).resolve().parent
sys.path[:0]=[str(D/'wing'),str(D.parent)]
import wing as w,shape as s,numpy as np,triangle,shapely,math,json
from shapely.geometry import Polygon,Point,LineString
from scipy.interpolate import CubicSpline
S=s.add
prev=w.prev
def narrow(x):return np.interp(x,[0,75,145,180,230],[1,21/27,39/52,.78,1])
eye=[(111,25),(133,28.6),(158,34),(174,39.4),(151,36.5),(128,30.8)]
def warp(x,y):
 for j,(a,b) in enumerate(s.eye):
  if abs(x-a)+abs(abs(y)-b)<.001:return eye[j][0],np.sign(y)*eye[j][1]
 return x,y*narrow(x)
# Longer loose fibres break up the silhouettes between the larger folds.
hem=w.outline[:13]+[(490,411),(482,416),(486,400),(480,406),(481,392),(494,383),(475,388),(481,379),(466,383),(471,366),(464,371),(469,345),(490,319),(480,315),(497,312),(496,310),(528,332),(513,316),(516,315),(499,301),(509,296),(489,300),(495,288),(486,291),(476,260),(487,246),(472,250),(480,234),(473,236),(486,218),(476,222),(477,192),(491,170),(478,175),(484,165),(456,161),(447,149),(452,138),(438,133),(467,104),(459,105),(495,92)]
# Stagger short torn fibres between the long points. Keep cuts clear of the spars.
fray={(496,452):[(491,433),(495,434),(487,423)],(475,388):[(477,386)],(464,371):[(469,361),(473,362),(465,354),(471,353)],(486,291):[(490,281),(481,284),(484,276),(479,277)],(476,260):[(481,254),(477,255)],(476,222):[(482,212),(475,215),(480,205),(474,206),(479,198)],(484,165):[(472,164),(477,161),(464,163)],(447,149):[(451,145),(445,146)],(467,104):[(463,104)],(459,105):[(478,99),(469,99)]}
hem=[q for p in hem for q in [p]+fray.get(p,[])]
outer=[(0,.8),(75,21),(145,39),(191,56),(226,66)]+hem+[(527,83),(550,83),(630,70),(710,49),(790,5)]
perim=Polygon(s.both(outer));assert perim.is_valid,shapely.is_valid_reason(perim)
holes=[s.main,s.fore,s.mir(s.fore),s.side,s.mir(s.side),eye,s.mir(eye),list(map(tuple,w.rim[:,:2])),s.mir(w.rim[:,:2])]
region=Polygon(perim.exterior,holes);assert region.is_valid,shapely.is_valid_reason(region)
def skin():
 v,t=w.part(prev,'Shroud');n=len(v)//2;t=t[t.max(1)<n]
 pts=[];idx={};edges=set();heights={}
 def ix(p):
  key=tuple(np.round(p,5))
  if key not in idx:idx[key]=len(pts);pts.append(tuple(p))
  return idx[key]
 def link(i,j):edges.add(tuple(sorted((i,j))))
 for ring in [list(perim.exterior.coords)[:-1]]+holes:
  ids=list(map(ix,ring))
  for i,j in zip(ids,ids[1:]+ids[:1]):link(i,j)
 keep={}
 for i,(x,y,z) in enumerate(v[:n]):
  p=warp(x,y);a,b=p
  if not region.covers(Point(p)) and region.boundary.distance(Point(p))>.0001:continue
  if 211<x<535 and abs(y)>max(57,np.interp(x,w.root[:,0],w.root[:,1]))+1 and region.boundary.distance(Point(p))>.001:continue
  if 90<x<182 and abs(y)>12 and not any(abs(x-u)+abs(abs(y)-h)<.001 for u,h in s.eye):continue
  k=ix(p);keep[i]=k
  if 90<x<182:
   h=s.hood(a,b/narrow(a));heights[k]=(h,h-2)
  else:heights[k]=(z,v[i+n,2])
 for f in t:
  if v[f,0].min()<242:continue
  for i,j in zip(f,np.roll(f,1)):
   if i in keep and j in keep and abs(v[i,1])<76 and abs(v[j,1])<76:link(keep[i],keep[j])
 for sign in [-1,1]:
  for j,(x,y,h) in enumerate(w.rim):heights[ix((x,sign*y))]=(h,w.lower[j,2])
  for j,path in enumerate(w.paths):
   last=None
   for i,(x,y) in enumerate(path):
    k=ix((x,sign*y));h=w.crest(j,i/(len(path)-1));heights[k]=(h,h-5)
    if last!=None:link(last,k)
    last=k
  for x,y,b in [(373,87,1.86),(414,188,-10.12)]:heights[ix((x,sign*y))]=(max(w.z(x,y),b+2),b)
  for x,y in [(x,y) for x in range(251,505,41) for y in range(88,420,49)]+[(x+d,y) for path in w.paths for x,y in path for d in [-13,13]]:
   p=(x,sign*y)
   if region.contains(Point(p)) and region.boundary.distance(Point(p))>6 and min(math.dist(p,q) for q in pts)>10:ix(p)
 r=triangle.triangulate(dict(vertices=pts,segments=sorted(edges),holes=[Polygon(h).representative_point().coords[0] for h in holes]),'pQ')
 xy=r['vertices'];N=len(xy);top=[];bottom=[]
 for i,(x,y) in enumerate(xy):
  u=abs(y)
  if i in heights:a,b=heights[i]
  elif x<226 or (x>527 and u<95):a=s.hood(x,y/narrow(x));b=a-.85
  else:
   a=w.z(x,u);b=a-1.1-min(1,region.boundary.distance(Point(x,y))/15)*(3+9*max(0,1-(u-60)/90))
  top.append((x,y,a));bottom.append((x,y,b))
 faces=[];rim=set()
 for f in r['triangles']:
  f=tuple(map(int,f));faces.extend([f,tuple(i+N for i in f[::-1])])
  for a,b in zip(f,f[1:]+f[:1]):
   if (b,a) in rim:rim.remove((b,a))
   else:rim.add((a,b))
 for a,b in sorted(rim):
  if any(Polygon(h).boundary.distance(Point(xy[a]))<.001 for h in holes[-2:]):continue
  faces.extend([(a,a+N,b+N),(b+N,b,a)])
 for sign in [-1,1]:
  ids=[ix((x,sign*y)) for x,y,h in w.rim];lookup={28+i:k for i,k in enumerate(ids)};lookup.update({103+i:k+N for i,k in enumerate(ids)})
  for f in w.ot:
   if set(f)<=lookup.keys() and min(f)<75<=max(f):faces.append(tuple(lookup[k] for k in (f if sign<0 else f[::-1])))
 S('Shroud',top+bottom,faces)
 # Seat the metal against the assembled surface.
 w.V.extend(top);w.F.extend([f for f in faces if max(f)<N]);w.tags.extend(['Top']*len(w.F));w.spars(N)
 for j in range(3):
  p,f=w.part(dict(V=np.array(w.V),T=np.array(w.F),tags=np.array(w.tags)),'Spar'+str(j+1))
  S('SparL'+str(j),p,f);S('SparR'+str(j),p*[1,-1,1],f[:,::-1])
 for sign in [-1,1]:
  q=list(Polygon(eye).buffer(1.9,join_style=2,mitre_limit=1.4).exterior.coords)[:-1]
  def h(x,y):return s.hood(x,y/narrow(x))-2.9
  s.shell('Eye'+str(sign),q,[],[],h,lambda x,y:h(x,y)-1.3,sign)
def fixed():
 for k in ['Keel','Spirit','Rail-1','Rail1','LipLeft','LipRight','Fold-1','Fold1']:
  v,t=w.part(prev,k)
  if k=='Keel':v[:,1]*=narrow(v[:,0])
  S(k,v,t)
# Each ribbon follows the same broad bend, then peels away from its neighbour.
curves={}
def tails():
 for j,(key,x,y,z,width) in enumerate([
 ('OuterL',[505,576,651,728,792,851,884],[-56,-68,-78,-101,-148,-197,-214],[15,19,14,9,12,18,12],[18,37,43,39,27,7,1]),
 ('OuterR',[507,578,640,702,762,802,834],[56,65,62,78,112,130,132],[16,17,9,4,1,-4,-10],[18,34,42,36,25,8,1]),
 ('MidL',[547,622,692,772,844,909,960],[-29,-35,-44,-69,-102,-151,-167],[10,12,5,15,24,12,5],[27,43,46,46,33,10,1]),
 ('MidR',[544,612,679,741,794,845,884],[28,34,32,43,71,97,95],[9,10,6,11,8,0,-6],[24,39,43,37,27,9,1]),
 ('Centre',[571,646,724,812,895,979,1040],[6,5,-6,-22,-39,-79,-80],[22,27,21,17,10,14,19],[28,46,53,57,43,12,1]),
 ('Lap',[489,526,564,608,643,683,739],[39,25,6,-24,-41,-64,-84],[37,45,51,50,45,34,20],[8,18,33,34,31,15,2])]):
  Y,Z,W=curves[key]=[CubicSpline(x,a,bc_type='natural') for a in (y,z,width)]
  def p(t,u):
   a=np.interp(t,range(7),x);return (a,float(Y(a)+W(a)*u))
  def edge(d):
   q=[p(0,d)]
   for i in range(5):
    if (i+j+(d>0))%2 and i>0:q.extend([p(i+.76,d),p(i+.39,d*.66),p(i+.62,d*.76)])
    else:q.append(p(i+.52,d))
    q.append(p(i+1,d))
   return q
  end=[(5.14,-1),(4.84,-.65),(5.32,-.76),(5.12,-.47),(5.55,-.65),(5.78,-.47),(6,0),(5.77,.37),(5.52,.55),(5.09,.22),(5.35,.74),(4.88,.51),(5.21,1)]
  if j%2:end=[(i,-u) for i,u in end[::-1]]
  q=edge(-1)+[p(i,u) for i,u in end]+edge(1)[::-1];line=Polygon(q).boundary
  def h(a,b):
   u=(b-Y(a))/W(a);t=(a-x[0])/(x[-1]-x[0])
   return Z(a)+(1-t*.8)*(4*np.sin(4*u+4*t+j)+2*np.sin(7*u-3*t)+3*u*np.cos(6*t+j))
  s.shell(key,q,[],[p(t,u) for t in np.arange(.46,5.91,.52) for u in [-.58,0,.58]],h,lambda a,b:h(a,b)-.68-min(1.4,line.distance(Point(a,b))*.16))
def build():
 fixed();skin();tails()
 for k in ['WingLightL','WingLightR']:S(k,*w.part(w.old,k))
 from collections import Counter
 print(len(s.F),Counter(s.tags))
 spec=json.loads((D.parent/'r02/spec.json').read_text());spec['parts']=s.parts
 (D/'spec.json').write_text(json.dumps(spec,indent=1))
if __name__=='__main__':build()
