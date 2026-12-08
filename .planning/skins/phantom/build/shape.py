"""Phantom D. X aft, Y across, Z up. One unit is 1/1040 of length."""
import numpy as np,triangle,math,json
from shapely.geometry import Polygon,Point
from pathlib import Path
D=Path(__file__).resolve().parent/'r01'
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
W=[.8,21,39,54,71,83,87,83,70,49,5]
Z=[0,16,30,43,53,59,60,54,42,24,1]
def roof(x,y):
 w=np.interp(x,X,W);z=np.interp(x,X,Z);u=abs(y)/w
 return z*(1-.40*u-.58*u*u)+min(1,z/25)*3*np.sin(.08*y+.014*x)*u
def floor(x,y):
 w=np.interp(x,X,W);u=min(1,abs(y)/w)
 return -2-np.interp(x,X,[0,17,32,43,53,57,57,51,43,25,3])*(1-.91*u)
def u_edge(x,y):return (abs(y)/np.interp(x,X,W))**8
def belly(x,y):return min(roof(x,y)-.4,roof(x,y)*.36-1+5*u_edge(x,y))
fore=[(196,13),(219,22),(246,36),(308,45),(283,32),(288,29),(252,20),(226,19)]
main=[(354,0),(383,9),(405,25),(431,36),(478,38),(466,32),(509,31),(526,15),(545,14),(579,-19),(603,-36),(560,-34),(565,-39),(519,-45),(476,-46),(449,-39),(456,-35),(421,-31),(397,-14),(401,-10)]
side=[(415,57),(459,70),(498,73),(538,66),(574,59),(520,60),(510,56),(472,60)]
eye=[(91,12),(129,14),(155,20),(174,29),(138,27),(114,21)]
cuts=[main,fore,mir(fore),side,mir(side),eye,mir(eye)]
border=both(list(zip(X,W)))
grid=[(x,k*np.interp(x,X,W)) for x in [26,75,110,145,180,215,250,286,320,355,390,430,470,510,550,595,640,690,735,765] for k in [-.81,-.51,0,.51,.81]]
def body():
 shell('Keel',border,[],grid,belly,floor)
 shell('Shroud',border,cuts,grid,roof,lambda x,y:roof(x,y)-min(roof(x,y)-floor(x,y)-.1,6+max(0,roof(x,y)-belly(x,y)-6)*min(1,(abs(y)/np.interp(x,X,W))**10)))
 # A single shaped luminous interior, spanning all five openings under the hood.
 outline=both([(180,20),(220,36),(280,49),(332,54),(393,65),(460,77),(506,76),(565,67),(614,44),(625,12)])
 def flame(x,y):return min(roof(x,y)-(6.5 if x<310 else 10),26+.037*(x-200)-.001*y*y)
 shell('Spirit',outline,[],[(x,y) for x in range(200,620,38) for y in [-63,-40,-18,0,18,40,63]],flame,lambda x,y:flame(x,y)-10)
 for i,h in enumerate(cuts):
  if i<5:continue
  # A luminous cut stone below each opening follows the camber of the fabric.
  q=list(Polygon(h).buffer(3,join_style=2,mitre_limit=1.6).exterior.coords)[:-1]
  depth=3 if i>=5 else 12
  shell(('Eye' if i>=5 else 'Spirit')+str(i),q,[],[(x,y) for x in range(100,600,23) for y in range(-70,80,16)],lambda x,y:roof(x,y)-depth,lambda x,y:roof(x,y)-depth-6)
 for s in [-1,1]:
  tube('Rail'+str(s),[(x,s*25,30+.037*(x-200),4.2,4.2) for x in [214,585 if s<0 else 528]],4,.7854)
wing=[(248,58),(268,98),(291,155),(316,231),(353,316),(380,340),(371,319),(428,390),(496,452),(481,397),(485,380),(471,386),(469,345),(490,319),(486,314),(528,332),(502,302),(476,260),(484,246),(472,248),(484,222),(477,192),(487,172),(448,157),(438,133),(456,107),(495,80),(520,59)]
slit=[(355,102),(391,122),(425,152),(420,130),(409,108),(384,99),(390,105)]
def wz(x,y):
 y=abs(y);return 9+19*np.exp(-((y-70)/55)**2)-.023*y-9*np.sin((x-.53*y-237)/64)**2+3*math.sin(.042*y+.025*x)
def wingbase(x,y):return wz(x,y)-6-12*max(0,1-(abs(y)-60)/95)
def wings():
 for s,letter in [(-1,'L'),(1,'R')]:
  grid=[(x,y) for x in range(300,521,32) for y in range(82,430,35)]
  shell('Wing'+letter,wing,[slit],grid,wz,wingbase,s)
  surface=np.array(V)[np.array(F)[np.array(tags)=='Wing'+letter]].copy()
  surface[:,:,1]*=s
  def seat(x,y):
   heights=[]
   for tri in surface:
    mat=np.c_[tri[:,:2],np.ones(3)]
    if abs(np.linalg.det(mat))<1e-7:continue
    b=np.linalg.solve(mat.T,[x,y,1])
    if min(b)>-1e-6:heights.append(b@tri[:,2])
   return max(heights) if heights else wz(x,y)
  q=list(Polygon(slit).buffer(2,join_style=2).exterior.coords)[:-1]
  shell('WingLight'+letter,q,[],[],lambda x,y:wz(x,y)-6,lambda x,y:wz(x,y)-10,s)
  for j,path in enumerate([[(269,73),(298,137),(332,220),(370,304),(431,377),(488,434)],[(271,70),(309,125),(346,174),(400,227),(465,286)],[(283,68),(314,84),(348,116),(383,148),(430,167),(454,177)]]):
   tube('Spar'+letter+str(j),[(x,s*y,seat(x,y)-.6,(5-3*i/(len(path)-1))*1.45,5-i*.45) for i,(x,y) in enumerate(path)],6)
  bones['Hem'+letter]=[(455,s*304,wz(455,304)),(488,s*314,wz(488,314)),(528,s*332,wz(528,332))]
  # Low draped shoulder, clear of the wing opening.
  q=[(242,49),(306,65),(359,82),(433,90),(480,105),(466,92),(513,88),(494,74),(415,74),(350,53),(295,46)]
  def z(x,y):return max(roof(x,y),wz(x,y))+1+4*math.sin((y-45)*.061)
  shell('Shoulder'+letter,q,[],[(x,y) for x in range(290,510,38) for y in [62,77,88]],z,lambda x,y:z(x,y)-11,s)
# Broad twisted ribbons, with angled bites and a rolled ridge. Width is half width.
tails={
 'OuterL':[(504,-57,13,18),(582,-71,20,32),(643,-95,8,30),(693,-111,-5,19),(740,-139,-7,16),(783,-189,3,10),(831,-218,9,1)],
 'OuterR':[(510,56,17,17),(573,74,18,29),(621,86,8,33),(666,108,0,24),(700,135,-5,13),(742,151,-12,7),(778,151,-18,1)],
 'MidL':[(543,-33,4,28),(626,-49,3,35),(705,-58,-7,38),(770,-78,6,27),(825,-106,4,24),(885,-144,-7,11),(933,-167,-16,1)],
 'MidR':[(541,27,12,24),(615,45,9,30),(669,60,4,34),(730,72,-4,23),(773,97,-9,16),(811,110,-12,8),(851,103,-12,1)],
 'Centre':[(570,10,19,29),(646,15,24,46),(728,3,17,46),(817,-12,9,40),(892,-33,1,32),(961,-72,-7,16),(1040,-83,-12,1)],
 'Lap':[(489,39,37,8),(526,25,45,18),(564,6,51,33),(608,-24,50,33),(643,-49,45,31),(683,-77,34,17),(719,-108,11,1)]}
def ribbon(name,rows):
 if name!="Lap":rows=[(x,y,z+32*np.clip((x-620)/330,0,1),w) for x,y,z,w in rows]
 a,b,c,w=np.array(rows).T;sg=-1 if name.endswith('L') else 1
 def point(i,k):
  x=np.interp(i,range(7),a)
  return (x,np.interp(x,a,b)+k*np.interp(x,a,w))
 def edge(k):
  out=[point(0,k)]
  for i in range(6):
   if i in ([1,3,4] if k<0 else [2,4,5]):
    out.extend([point(i+.78,k),point(i+.32,k*.57),point(i+.91,k*.72)])
   out.append(point(i+1,k))
  return out
 outline=edge(-1)+edge(1)[::-1]
 def height(x,y):
  u=(y-np.interp(x,a,b))/np.interp(x,a,w);i=np.interp(x,a,range(7))
  h=np.interp(x,a,c)+np.interp(x,a,w)*(.26*math.cos(4*u+i*.55)+sg*.26*u*math.sin(i*.9))
  if name=='Lap':h-=max(0,abs(y)-46)*.32
  return h
 grid=[point(i,k) for i in range(1,6) for k in [-.43,.08,.45]]
 shell(name,outline,[],grid,height,lambda x,y:height(x,y)-5)
 if name!='Lap':bones[name]=[r[:3] for r in (rows[2],rows[4],rows[-1])]
def underside():
 for sign in [-1,1]:
  q=[(210,25),(305,47),(415,64),(519,59),(663,32),(704,15),(610,23),(619,18),(510,29),(378,36),(297,32)]
  def low(x,y):return floor(x,y)-4-4*math.sin(.031*x+.1*y)
  shell('Fold'+str(sign),q,[],[(x,y) for x in range(320,611,49) for y in [36,47]],lambda x,y:low(x,y)+12,low,sign)
def build():
 body();wings();underside()
 for k,r in tails.items():ribbon(k,r)
 print(len(F),len(V),len(parts))
if __name__=='__main__':build()
