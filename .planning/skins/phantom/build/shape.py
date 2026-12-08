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
 def flame(x,y):return min(roof(x,y)-10,30+.018*(x-220)-.001*y*y)
 shell('Spirit',outline,[],[(x,y) for x in range(200,620,38) for y in [-63,-40,-18,0,18,40,63]],flame,lambda x,y:flame(x,y)-10)
 for i,h in enumerate(cuts):
  if i<5:continue
  # A luminous cut stone below each opening follows the camber of the fabric.
  q=list(Polygon(h).buffer(3,join_style=2,mitre_limit=1.6).exterior.coords)[:-1]
  depth=3 if i>=5 else 12
  shell(('Eye' if i>=5 else 'Spirit')+str(i),q,[],[(x,y) for x in range(100,600,23) for y in range(-70,80,16)],lambda x,y:roof(x,y)-depth,lambda x,y:roof(x,y)-depth-6)
 for s in [-1,1]:
  tube('Rail'+str(s),[(x,s*25,35+.018*(x-220),4.2,4.2) for x in [223,559]],4,.7854)
wing=[(264,58),(295,98),(328,155),(362,231),(406,316),(420,340),(417,319),(453,390),(496,452),(481,397),(485,380),(471,386),(469,345),(490,319),(486,314),(528,332),(502,302),(476,260),(484,246),(472,248),(484,222),(477,192),(487,172),(448,157),(438,133),(456,107),(495,80),(520,59)]
slit=[(355,102),(391,122),(425,152),(420,130),(409,108),(384,99),(390,105)]
def wz(x,y):
 y=abs(y);return 9+19*np.exp(-((y-70)/55)**2)-.023*y-9*np.sin((x-.53*y-237)/64)**2+3*math.sin(.042*y+.025*x)
def wingbase(x,y):return wz(x,y)-6-12*max(0,1-(abs(y)-60)/95)
def wings():
 for s,letter in [(-1,'L'),(1,'R')]:
  grid=[(x,y) for x in range(300,521,32) for y in range(82,430,35)]
  shell('Wing'+letter,wing,[slit],grid,wz,wingbase,s)
  q=list(Polygon(slit).buffer(2,join_style=2).exterior.coords)[:-1]
  shell('WingLight'+letter,q,[],[],lambda x,y:wz(x,y)-6,lambda x,y:wz(x,y)-10,s)
  for j,path in enumerate([[(278,73),(319,137),(366,220),(411,304),(451,377),(488,434)],[(279,70),(325,125),(365,174),(412,227),(476,295)],[(283,68),(314,84),(348,116),(383,148),(430,167),(474,181)]]):
   tube('Spar'+letter+str(j),[(x,s*y,wz(x,y)-.3,(5-3*i/(len(path)-1))*1.45,5-i*.45) for i,(x,y) in enumerate(path)],6)
  bones['Hem'+letter]=[(455,s*304,wz(455,304)),(488,s*314,wz(488,314)),(528,s*332,wz(528,332))]
  # Low draped shoulder, clear of the wing opening.
  q=[(242,49),(306,65),(359,82),(433,90),(504,115),(480,93),(543,93),(494,74),(415,74),(350,53),(295,46)]
  def z(x,y):return max(roof(x,y),wz(x,y))+4+8*math.sin((y-45)*.061)
  shell('Shoulder'+letter,q,[],[(x,y) for x in range(290,510,38) for y in [62,77,88]],z,lambda x,y:z(x,y)-9,s)
# Broad twisted ribbons, with angled bites and a rolled ridge. Width is half width.
tails={
 'OuterL':[(504,-57,13,18),(582,-71,20,32),(643,-95,8,30),(693,-111,-5,19),(740,-139,-7,16),(783,-189,3,10),(831,-218,9,1)],
 'OuterR':[(510,56,17,17),(573,74,18,29),(621,86,8,33),(666,108,0,24),(700,135,-5,13),(742,151,-12,7),(778,151,-18,1)],
 'MidL':[(543,-33,4,28),(626,-49,3,35),(705,-58,-7,38),(770,-78,6,27),(825,-106,4,24),(885,-144,-7,11),(933,-167,-16,1)],
 'MidR':[(541,27,12,24),(615,45,9,30),(669,60,4,34),(730,72,-4,23),(773,97,-9,16),(811,110,-12,8),(851,103,-12,1)],
 'Centre':[(570,10,19,29),(646,15,24,46),(728,3,17,46),(817,-12,9,40),(892,-33,1,32),(961,-72,-7,16),(1040,-83,-12,1)],
 'Lap':[(489,39,39,8),(526,25,48,18),(564,6,53,33),(608,-24,50,33),(643,-49,45,31),(683,-77,34,17),(719,-108,11,1)]}
def ribbon(name,rows):
 p=[];t=[];sg=-1 if name.endswith('L') else 1
 for i,(x,y,z,w) in enumerate(rows):
  for j,k in enumerate([-1,-.36,.19,.61,1]):
   notch=(14 if (i,j) in [(2,0),(4,4),(5,0)] else 0)
   u=k*(1 if not notch else .57)
   h=z+w*(.26*math.cos(4*u+i*.55)+sg*.26*u*math.sin(i*.9))
   p.append((x+(sg*k*w*.34 if i not in (0,6) else 0)-notch,y+w*u,h))
 n=len(p);p.extend([(x,y,z-5) for x,y,z in p]);rim=set()
 for i in range(len(rows)-1):
  for j in range(4):
   a=i*5+j
   for tri in [(a,a+5,a+6),(a,a+6,a+1)]:
    t.extend([tri,tuple(k+n for k in tri[::-1])])
    for u,v in zip(tri,tri[1:]+tri[:1]):
     if (v,u) in rim:rim.remove((v,u))
     else:rim.add((u,v))
 for u,v in sorted(rim):t.extend([(v,u,v+n),(u,u+n,v+n)])
 # Split matching top and bottom edges to cut actual angled tears into each strip.
 for row,j,frac,depth in [(1,0,.68,.36),(2,4,.78,.33),(3,0,.76,.31),(4,4,.74,.30),(5,0,.48,.27)]:
  a=row*5+j;b=a+5;inside=a+(1 if j==0 else -1)
  edge=np.array(p[a])*(1-frac)+np.array(p[b])*frac
  edge+=depth*(np.array(p[inside])-np.array(p[a]));edge[0]-=14
  h=len(p);p.extend([tuple(edge),tuple(edge-[0,0,5])])
  for l,r,new in [(a,b,h),(a+n,b+n,h+1)]:
   for ix,tri in enumerate(t.copy()):
    if l in tri and r in tri:
     t[ix]=tuple(new if v==l else v for v in tri)
     t.append(tuple(new if v==r else v for v in tri))
 add(name,p,t)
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


