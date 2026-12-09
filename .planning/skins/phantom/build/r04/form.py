from pathlib import Path
import sys
D=Path(__file__).resolve().parent
sys.path[:0]=[str(D.parent/'r03/wing'),str(D.parent)]
import wing as w,shape as s,numpy as np,triangle,shapely,math,json
from shapely.geometry import Polygon,Point,LineString
from scipy.interpolate import CubicSpline
S=s.add
prev=w.prev
def narrow(x):return np.interp(x,[0,75,145,180,230],[1,21/27,39/52,.78,1])
last=np.load(D.parent/'r03/mesh.npz')
# A straight upper lid and a bowed lower lid on a sloped cheek.
eye=[(125,29),(133,28.7),(142,29),(151,30),(157,31),(152,33.2),(146,34.7),(140,34.8),(134,33.6),(129,31.6)]
eye=[(x,31+.94*(y-31)+.16*(x-141)-3.2) for x,y in eye]
def cheek(x,y):return 6+.39*(x-140)-1.06*(y-31)
hem=w.outline[:13]+[(485,425),(488,423),(479,407),(481,396),(466,405),(473,391),(463,401),(461,388),(448,381),(457,380),(438,368),(464,370),(458,362),(478,354),(466,350),(481,341),(488,323),(477,318),(528,332),(496,311),(501,308),(480,310),(483,302),(452,306),(435,299),(474,293),(464,289),(481,289),(471,278),(467,272),(483,259),(475,260),(488,245),(464,251),(466,243),(446,248),(458,235),(435,227),(471,226),(465,219),(477,207),(470,208),(486,188),(471,191),(482,175),(463,178),(451,169),(460,168),(431,155),(446,151),(440,143),(455,134),(435,137),(438,133),(467,104),(463,104),(459,105),(478,99),(469,99),(495,92)]
outer=[(0,.8),(75,21),(145,39),(191,56),(226,66)]+hem+[(527,83),(550,83),(630,70),(710,49),(790,5)]
perim=Polygon(s.both(outer));assert perim.is_valid,shapely.is_valid_reason(perim)
holes=[s.main,s.fore,s.mir(s.fore),s.side,s.mir(s.side),eye,s.mir(eye),list(map(tuple,w.rim[:,:2])),s.mir(w.rim[:,:2])]
region=Polygon(perim.exterior,holes);assert region.is_valid,shapely.is_valid_reason(region)
def skin():
 v,t=w.part(last,'Shroud');n=len(v)//2;t=t[t.max(1)<n]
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
 # Retain the old surface and all its interior diagonals outside the edits.
 for i,(x,y,z) in enumerate(v[:n]):
  u=abs(y);p=(x,y)
  if 100<x<180 and u>12 and (x,y) not in idx:continue
  if u>95 and perim.boundary.distance(Point(p))>1e-5:
   if not region.covers(Point(p)):continue
   if x>427 and min(LineString(path).distance(Point(x,u)) for path in w.paths)>10:continue
  if not region.covers(Point(p)) and region.boundary.distance(Point(p))>.00001:continue
  j=ix(p);keep[i]=j;heights[j]=(z,v[i+n,2])
 for f in t:
  for i,j in zip(f,np.roll(f,1)):
   if i not in keep or j not in keep:continue
   l=LineString(v[[i,j],:2])
   if max(abs(v[i,1]),abs(v[j,1]))>95 and max(v[i,0],v[j,0])>422 and max(abs(v[i,1]),abs(v[j,1]))>106:continue
   if not region.covers(l) and not region.buffer(.000001).covers(l):continue
   link(keep[i],keep[j])
 for sign in [-1,1]:
  for x,y in eye:
   h=cheek(x,y);heights[ix((x,sign*y))]=(h,h-.82)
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
 for j in range(3):
  for side in 'LR':
   key='Spar'+side+str(j);S(key,*w.part(last,key))
 for sign in [-1,1]:
  q=eye
  def h(x,y):return cheek(x,y)-.12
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
 ('OuterL',[505,576,651,728,792,851,884],[-56,-68,-78,-101,-138,-203,-220],[15,19,14,9,12,18,12],[18,37,43,24,12,5,.45]),
 ('OuterR',[507,578,640,702,762,802,834],[56,65,62,77,121,139,130],[16,17,9,4,1,-4,-10],[18,34,42,23,10,5,.45]),
 ('MidL',[547,622,692,772,844,909,960],[-29,-35,-44,-69,-95,-156,-173],[10,12,5,15,24,12,5],[27,43,46,32,16,7,.45]),
 ('MidR',[544,612,679,741,794,845,884],[28,34,32,42,68,103,89],[9,10,6,11,8,0,-6],[24,39,43,24,12,5,.45]),
 ('Centre',[571,646,724,812,895,979,1040],[6,5,-6,-22,-40,-88,-77],[22,27,21,17,10,14,19],[28,46,53,37,17,7,.45]),
 ('Lap',[489,526,564,608,643,683,739],[39,25,6,-24,-41,-64,-84],[37,45,51,50,45,34,20],[8,18,33,32,24,10,.5])]):
  Y,Z,W=curves[key]=[CubicSpline(x,a,bc_type='natural') for a in (y,z,width)]
  # Bend the free tips across the airflow and back without widening the cloth.
  if j<5:
   xx=np.insert(np.array(x,float),[5,6],[(x[4]+x[5])/2,(x[5]+x[6])/2])
   yy=Y(xx);yy[5]+= [7,4,6,-3,4][j];yy[7]+=[-8,3,-6,4,-5][j]
   Y=CubicSpline(xx,yy,bc_type='natural');curves[key]=(Y,Z,W)
  def p(t,u):
   a=np.interp(t,range(7),x);return (a,float(Y(a)+W(a)*u))
  def edge(d):
   q=[p(0,d)]
   for i in range(6):
    if (i+j+(d>0))%2 and 0<i<4:q.extend([p(i+.76,d),p(i+.39,d*.66),p(i+.62,d*.76)])
    elif i==4 and d==(-1)**j:q.extend([p(4.23,d),p(4.05,.56*d),p(4.49,.87*d),p(4.68,d)])
    elif i>=4:q.extend([p(i+.32,d),p(i+.67,d)])
    else:q.append(p(i+.52,d))
    q.append(p(i+1,d))
   return q
  q=edge(-1)+edge(1)[::-1];line=Polygon(q).boundary
  def h(a,b):
   u=(b-Y(a))/W(a);t=(a-x[0])/(x[-1]-x[0])
   return Z(a)+6*np.sin(12*t+j)*t*t+(1-t)**1.35*(4*np.sin(4*u+4*t+j)+2*np.sin(7*u-3*t)+3*u*np.cos(6*t+j))
  s.shell(key,q,[],[p(t,u) for t in np.arange(.46,4.85,.59) for u in [-.58,0,.58]],h,lambda a,b:h(a,b)-.68-min(1.4,line.distance(Point(a,b))*.16))
def build():
 fixed();skin();tails()
 for k in ['WingLightL','WingLightR']:S(k,*w.part(w.old,k))
 from collections import Counter
 print(len(s.F),Counter(s.tags))
 spec=json.loads((D.parent/'r02/spec.json').read_text());spec['parts']=s.parts
 (D/'spec.json').write_text(json.dumps(spec,indent=1))
if __name__=='__main__':build()
