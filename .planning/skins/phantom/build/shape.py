"""Phantom D. X aft, Y across, Z up. One unit is 1/1040 of length."""
import numpy as np,triangle,math,json
from shapely.geometry import Polygon,Point
from pathlib import Path
D=Path(__file__).resolve().parent/'r02'
V=[];F=[];tags=[];parts=[];bones={};holes={}
def add(name,p,t):
 a=len(V);V.extend(p);F.extend(np.array(t)+a);tags.extend([name]*len(t));parts.append((name,a,len(V)))
def shell(name,border,cuts,grid,top,base,sign=1):
 poly=Polygon(border,cuts);assert poly.is_valid,name
 pts=[];edges=[];inside=[]
 for loop in [border]+cuts:
  a=len(pts);pts.extend(loop);edges.extend([(a+i,a+(i+1)%len(loop)) for i in range(len(loop))])
 for h in cuts:inside.append(Polygon(h).representative_point().coords[0])
 pts.extend(p for p in grid if poly.contains(Point(p)) and poly.boundary.distance(Point(p))>3)
 arg=dict(vertices=pts,segments=edges)
 if inside:arg['holes']=inside
 r=triangle.triangulate(arg,'pQ');xy=r['vertices'];n=len(xy);t=[];rim=set()
 for tri in r['triangles']:
  i,j,k=map(int,tri);t.extend([(i,j,k),(k+n,j+n,i+n)])
  for a,b in [(i,j),(j,k),(k,i)]:
   if (b,a) in rim:rim.remove((b,a))
   else:rim.add((a,b))
 for i,j in sorted(rim):t.extend([(i,i+n,j+n),(j+n,j,i)])
 p=[(x,y*sign,f(x,y)) for f in (top,base) for x,y in xy]
 assert np.min(np.array(p[:n])[:,2]-np.array(p[n:])[:,2])>.01,name
 add(name,p,t if sign==1 else [q[::-1] for q in t])
def tube(name,rows,n=8,phase=0):
 p=[];t=[]
 for x,y,z,w,h in rows:
  for j in range(n):
   a=2*math.pi*j/n+phase;p.append((x,y+w*math.cos(a),z+h*math.sin(a)))
 for i in range(len(rows)-1):
  for j in range(n):
   a=i*n+j;b=i*n+(j+1)%n;t.extend([(a,b,b+n),(a,b+n,a+n)])
 a=len(p)-n
 for j in range(1,n-1):t.extend([(0,j+1,j),(a,a+j,a+j+1)])
 add(name,p,t)
def mir(q):return [(x,-y) for x,y in q]
def both(q):return q+mir(q[::-1])
X=[0,75,145,210,280,360,460,550,630,710,790]
W=[.8,27,52,77,85,86,87,83,70,49,5]
Z=[0,14,27,42,53,59,60,54,42,24,1]
def roof(x,y):
 w=np.interp(x,X,W);z=np.interp(x,X,Z);u=abs(y)/w
 return z*(1-.40*u-.58*u*u)+min(1,z/25)*3*np.sin(.08*y+.014*x)*u
def floor(x,y):
 w=np.interp(x,X,W);u=min(1,abs(y)/w)
 return -2-np.interp(x,X,[0,17,32,43,53,57,57,51,43,25,3])*(1-.91*u)
def u_edge(x,y):return (abs(y)/np.interp(x,X,W))**8
def belly(x,y):return min(roof(x,y)-.4,roof(x,y)*.36-1+5*u_edge(x,y))
fore=[(184,14),(218,23),(230,32),(227,28),(252,39),(302,47),(277,35),(283,35),(248,23),(238,24),(222,18)]
main=[(327,-5),(360,1),(374,9),(390,12),(385,8),(409,24),(425,27),(417,21),(446,35),(461,33),(475,38),(469,32),(489,31),(508,23),(503,27),(525,16),(541,5),(532,9),(553,-5),(583,-26),(614,-42),(572,-31),(577,-35),(554,-32),(539,-39),(543,-34),(513,-43),(488,-41),(476,-46),(479,-40),(455,-41),(434,-33),(439,-39),(417,-29),(409,-20),(411,-24),(382,-13),(366,-9)]
side=[(396,53),(445,65),(439,61),(472,72),(492,69),(501,74),(524,67),(557,63),(575,54),(524,59),(513,55),(516,59),(477,58),(457,60)]
eye=[(108,18),(130,19),(158,26),(176,37),(151,34),(124,26)]
cuts=[main,fore,mir(fore),side,mir(side),eye,mir(eye)]
border=both(list(zip(X,W)))
grid=[(x,k*np.interp(x,X,W)) for x in [30,75,111,145,181,213,251,290,320,355,395,435,475,515,555,601,640,690,735,765] for k in [-.76,0,.76]]
def edgegrid(q,dist,step):
 line=Polygon(q).buffer(dist,join_style=1).exterior
 return [line.interpolate(t).coords[0] for t in np.arange(0,line.length,step)]
opening=Polygon(main)
def hood(x,y):
 d=opening.boundary.distance(Point(x,y))
 roll=(6+3*math.sin(.047*x+.05*y))*math.exp(-((d-3)/8)**2)
 # Lift the cloth over both straight rails. The rolled edges are part of the shell.
 return roof(x,y)+roll+3*math.exp(-((abs(y)-26)/14)**2-((x-205)/50)**2)
def body():
 shell('Keel',border,[],grid,belly,floor)
 outer=Polygon(border).boundary
 surround=grid+edgegrid(main,7,11)+edgegrid(main,17,17)
 for h in cuts[1:5]:surround+=edgegrid(h,7,19)
 def base(x,y):
  t=min(1,outer.distance(Point(x,y))/12)
  lip=.85+2.2*min(1,opening.boundary.distance(Point(x,y))/11)
  return max(floor(x,y)+.1,hood(x,y)-lip*t-.75*(1-t))
 shell('Shroud',border,cuts,surround,hood,base)
 outline=both([(175,19),(220,39),(280,52),(332,56),(390,66),(460,78),(506,78),(565,67),(618,46),(625,12)])
 def flame(x,y):
  crown=3*math.sin(.087*y+.025*x)+2*math.cos(.17*y-.041*x)
  return min(roof(x,y)-7,18+.038*(x-200)-.001*y*y+crown)
 shell('Spirit',outline,[],[(x,y) for x in range(200,620,39) for y in [-59,-31,0,31,59]],flame,lambda x,y:flame(x,y)-5)
 for i,h in enumerate(cuts[5:]):
  q=list(Polygon(h).buffer(3,join_style=2,mitre_limit=1.6).exterior.coords)[:-1]
  shell('Eye'+str(i),q,[],[],lambda x,y:roof(x,y)-3,lambda x,y:roof(x,y)-6)
 for sign in [-1,1]:
  tube('Rail'+str(sign),[(x,sign*25,23+.036*(x-200),3.6,3.6) for x in [204,590 if sign<0 else 542]],4,.7854)
wing=[(219,55),(243,79),(254,103),(272,159),(304,227),(345,313),(361,332),(357,318),(388,350),(423,389),(496,452),(478,399),(483,376),(466,388),(469,343),(490,319),(486,314),(528,332),(501,301),(509,306),(476,262),(485,241),(471,251),(481,219),(473,209),(487,172),(448,157),(438,133),(456,107),(495,80),(520,59)]
slit=[(338,92),(368,101),(378,111),(374,104),(395,120),(407,123),(435,160),(408,142),(412,150),(391,135),(378,135),(385,129),(365,118)]
rays=[(.53,194,365),(.96,160,307),(1.91,91,178)]
def wz(x,y):
 u=abs(y);base=11+16*math.exp(-((u-68)/51)**2)-.024*u
 height=sum(10*math.exp(-((x-m*u-c)/(10+.018*u))**2)*min(1,max(0,(end+30-u)/40)) for m,c,end in rays)
 d=Polygon(slit).boundary.distance(Point(x,u))
 return base-6+height+2*math.sin(x*.043-u*.029)+4*math.exp(-((d-2)/6)**2)
def wings():
 poly=Polygon(wing,[slit])
 for sign,letter in [(-1,'L'),(1,'R')]:
  grid=[(m*y+c+k,y) for m,c,end in rays for y in range(87,end+1,31) for k in [-16,0,16]]
  grid+=edgegrid(slit,6,12)+edgegrid(slit,15,23)
  grid+=[(x,y) for x in range(248,506,48) for y in range(85,430,47)]
  def base(x,y):return wz(x,y)-.85-min(1,poly.boundary.distance(Point(x,y))/14)*(3+12*max(0,1-(y-60)/85))
  # Retain the previous underside contact at each fixed marker.
  def underside_z(x,y):
   h=base(x,y)
   for a,b,target in [(373,87,1.86),(414,188,-10.12)]:
    h+=(target-base(a,b))*math.exp(-((x-a)**2+(y-b)**2)/280)
   if Polygon(slit).boundary.distance(Point(x,y))<.01:return min(-9,wz(x,y)-1)
   return min(wz(x,y)-.8,h)
  grid.extend([(373,87),(414,188)])
  shell('Wing'+letter,wing,[slit],grid,wz,underside_z,sign)
  # The cut walls descend to -9. Seat the backing inside those walls all around.
  q=list(Polygon(slit).buffer(1.2,join_style=2,mitre_limit=1.3).exterior.coords)[:-1]
  shell('WingLight'+letter,q,[],[],lambda x,y:-4.5,lambda x,y:-6.5,sign)
  q=[(202,45),(249,65),(274,79),(365,85),(428,90),(483,106),(465,94),(518,93),(488,76),(413,75),(321,52),(257,46)]
  def z(x,y):return max(roof(x,y),wz(x,y)*min(1,max(0,(x-227)/69)))+1+3*math.sin((y-45)*.061)-7*max(0,1-(x-202)/51)
  line=Polygon(q).boundary
  shell('Shoulder'+letter,q,[],[(x,y) for x in range(245,490,34) for y in [60,74,85]],z,lambda x,y:z(x,y)-.9-min(6,line.distance(Point(x,y))),sign)
# Broad twisted ribbons, with angled bites and a rolled ridge. Width is half width.
tails={
 'OuterL':[(504,-57,13,18),(582,-71,20,32),(643,-95,8,30),(693,-111,-5,19),(740,-139,-7,16),(783,-189,3,10),(831,-218,9,1)],
 'OuterR':[(510,56,17,17),(573,74,18,29),(621,86,8,33),(666,108,0,24),(700,135,-5,13),(742,151,-12,7),(778,151,-18,1)],
 'MidL':[(543,-33,4,28),(626,-49,3,35),(705,-58,-7,38),(770,-78,6,27),(825,-106,4,24),(885,-144,-7,11),(933,-167,-16,1)],
 'MidR':[(541,27,12,24),(615,45,9,30),(669,60,4,34),(730,72,-4,23),(773,97,-9,16),(811,110,-12,8),(851,103,-12,1)],
 'Centre':[(570,10,19,29),(646,15,24,46),(728,3,17,46),(817,-12,9,40),(892,-33,1,32),(961,-72,-7,16),(1040,-83,-12,1)],
 'Lap':[(489,39,37,8),(526,25,45,18),(564,6,51,33),(608,-24,50,33),(643,-49,45,31),(683,-77,34,17),(719,-108,11,1)]}
# Keep the approved bind positions. Let each strip spread sideways before its torn end.
for j,(name,rows) in enumerate(tails.items()):
 widths=([22,34,36,30,26,21,14],[22,34,38,32,24,20,15],[30,38,43,38,34,27,19],[27,35,38,33,26,22,17],[32,48,49,46,40,34,26],[9,19,34,36,32,24,14])[j]
 tails[name]=[(x,y,z+(32*np.clip((x-620)/330,0,1) if name!='Lap' else 0),widths[i]) for i,(x,y,z,w) in enumerate(rows)]
hems={}
def ribbon(name,rows):
 a,b,c,w=np.array(rows).T;j=list(tails).index(name);sg=(-1)**j
 def point(i,k):
  x=np.interp(i,range(7),a)
  return (x,np.interp(x,a,b)+k*np.interp(x,a,w))
 def edge(k):
  out=[point(0,k)]
  for i in range(6):
   if i in ([2,4] if k<0 else [1,3]):
    out.extend([point(i+.72,k),point(i+.42,k*.69),point(i+.88,k*.83)])
   if i<5:out.append(point(i+1,k))
  return out
 end=[(5.87,-1),(5.63,-.69),(5.84,-.65),(5.70,-.49),(6,-.23),(5.81,-.12),(5.91,.07),(5.55,.24),(5.83,.29),(5.72,.48),(5.94,.71),(5.75,1)]
 if j in (1,4):end=[(5.68,-1),(5.92,-.75),(5.61,-.59),(5.73,-.43),(5.55,-.36),(5.86,-.11),(5.79,.02),(6,.19),(5.67,.31),(5.81,.57),(5.51,.76),(5.86,1)]
 if j in (0,3):end=[(5.69,-1),(6,-.66),(5.73,-.47),(5.78,-.28),(5.52,-.22),(5.87,.17),(5.8,.3),(5.94,.6),(5.63,.54),(5.76,1)]
 if j%2:end=[(i,-k) for i,k in end[::-1]]
 outline=edge(-1)+[point(i if i==6 else i+.085*math.sin(j*2+k*6),k) for i,k in end]+edge(1)[::-1]
 hems[name]=Polygon(outline).boundary
 def height(x,y):
  u=(y-np.interp(x,a,b))/np.interp(x,a,w);i=np.interp(x,a,range(7))
  h=np.interp(x,a,c)+3.6*math.sin(4*u+i*.54+j)+2.1*math.sin(7*u-i*.32)+sg*4*u*math.sin(i*.8)
  if name=='Lap':h-=max(0,abs(y)-46)*.32
  return h+2.1*math.exp(-(hems[name].distance(Point(x,y))/4)**2)
 grid=[point(i,k) for i in np.arange(.48,5.65,.56) for k in [-.68,-.19,.28,.72]]
 shell(name,outline,[],grid,height,lambda x,y:height(x,y)-.72-min(1.65,hems[name].distance(Point(x,y))*.18))
 if name!='Lap':
  # A split flap lies across its parent, sharing the same chain and rooting below the surface.
  shape=[(1.45,-.16),(2.1,.36),(3.1,.63),(4.15,.66),(5.18,.89),(4.87,.55),(5.34,.37),(4.67,.19),(4.86,.08),(4.01,-.17),(3.2,-.33),(2.1,-.31)]
  outline=[point(i-.08*j,sg*k) for i,k in shape]
  def flap(x,y):
   t=np.interp(x,a,range(7))+.08*j
   return height(x,y)-2.6+min(8,max(0,t-1.45)*3.7)+1.6*math.sin(y*.095+x*.045)
  shell(name+'Flap',outline,[],[point(i-.08*j,sg*.12) for i in [2.4,3,3.6,4.2]],flap,lambda x,y:flap(x,y)-.92)
def curled(name,path,sign,top):
 # Cross section from the attached margin up to the relaxed, turned-back lip.
 pts=[];faces=[]
 for i,(x,y,width) in enumerate(path):
  row=[]
  for u,lift in [(1,-.9),(.49,.27),(.12,.63),(-.04,.46)]:
   yy=y+sign*width*u
   row.append((x,yy,top(x,yy)+lift*min(8,width)))
  pts.extend(row+[(x,y,z-.76) for x,y,z in row])
 top=[];rim=set()
 for i in range(len(path)-1):
  for k in range(3):
   a=i*8+k
   top.extend([(a,a+1,a+9),(a,a+9,a+8)])
 for tri in top:
  faces.extend([tri,tuple(t+4 for t in tri[::-1])])
  for a,b in zip(tri,tri[1:]+tri[:1]):
   if (b,a) in rim:rim.remove((b,a))
   else:rim.add((a,b))
 for a,b in sorted(rim):faces.extend([(b,a,a+4),(a+4,b+4,b)])
 if sum(np.dot(pts[i],np.cross(pts[j],pts[k])) for i,j,k in faces)<0:faces=[f[::-1] for f in faces]
 add(name,pts,faces)
def curls():
 curled('LipLeft',[(371,-15,2),(397,-21,8),(420,-26,13),(444,-40,6),(466,-38,10),(489,-43,14),(513,-39,9),(533,-39,4)],-1,hood)
 curled('LipRight',[(380,10,2),(405,21,6),(430,32,10),(446,29,7),(471,36,10),(487,32,5)],1,hood)
 for s in [-1,1]:
  curled('WingLip'+str(s),[(x,s*y,w) for x,y,w in [(360,100,2),(376,109,8),(395,121,6),(407,125,10),(426,150,2)]],-s,wz)
def underside():
 for sign in [-1,1]:
  q=[(210,25),(305,47),(415,64),(519,59),(663,32),(704,15),(610,23),(619,18),(510,29),(378,36),(297,32)]
  def low(x,y):return floor(x,y)-4-4*math.sin(.031*x+.1*y)
  shell('Fold'+str(sign),q,[],[(x,y) for x in range(320,611,49) for y in [36,47]],lambda x,y:low(x,y)+.85+min(10,Polygon(q).boundary.distance(Point(x,y))),low,sign)
def build():
 bones.update(json.loads((D.parent/'r01/spec.json').read_text())['bones'])
 body();wings();underside();curls()
 for k,r in tails.items():ribbon(k,r)
 # Match the approved maximum height while preserving the underside and skeleton.
 hi=max(p[2] for p in V)
 V[:]=[(x,y,z if z<45 else 45+(z-45)*(62.598663-45)/(hi-45)) for x,y,z in V]
 print(len(F),len(V),len(parts))
if __name__=='__main__':build()
