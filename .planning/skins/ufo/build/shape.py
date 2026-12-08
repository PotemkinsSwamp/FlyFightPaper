"""Build closed folded sections in the approved 478-unit drawing space."""
import sys
from pathlib import Path
B=Path(__file__).resolve().parent
sys.path.insert(0,str(B.parent/'measure'))
from traced import *
V=[];T=[];P=[];M=[];names=[];ids=[];mounts=[]
def loft(i,name,rows,colors):
 start=len(T);prev=None
 for j,row in enumerate(rows):
  cur=list(range(len(V),len(V)+len(row)));V.extend(row)
  def face(a,b,c,k):
   if len({a,b,c})==3:
    T.append([a,b,c]);P.append(len(names));M.append(colors(j,k) if callable(colors) else colors[k%len(colors)])
  if prev:
   for k in range(max(len(prev),len(cur))):
    a,b=prev[k%len(prev)],prev[(k+1)%len(prev)];c,d=cur[(k+1)%len(cur)],cur[k%len(cur)]
    face(a,b,c,k);face(a,c,d,k)
  if j in [0,len(rows)-1]:
   for k in range(1,len(cur)-1):
    a,b,c=cur[0],cur[k],cur[k+1];face(a,b,c,0) if j!=0 else face(c,b,a,0)
  prev=cur
 a=np.array(V)[np.array(T[start:])]
 if np.linalg.det(a).sum()<0:T[start:]=[t[::-1] for t in T[start:]]
 names.append('%02d '%i+name+' '+str(len(names)));ids.append(i)
def surface(i,x,y,side=1):
 a=np.asarray(V)[np.asarray(T)[np.asarray(ids)[P]==i]]
 u,v,w=a.transpose(1,0,2);b=v-u;c=w-u
 det=b[:,0]*c[:,1]-b[:,1]*c[:,0];ok=abs(det)>1e-9
 u,b,c,det=u[ok],b[ok],c[ok],det[ok]
 h=((x-u[:,0])*c[:,1]-(y-u[:,1])*c[:,0])/det
 k=((y-u[:,1])*b[:,0]-(x-u[:,0])*b[:,1])/det
 z=(u[:,2]+h*b[:,2]+k*c[:,2])[(h>=-1e-6)&(k>=-1e-6)&(h+k<=1.000001)]
 if not len(z):raise ValueError((i,x,y))
 return side*max(side*z)
xs=[0,44,124,160,200,245,300,385,430,455,465,476]
rows=[[(0,0,0)]]
for x in xs[1:]:
 w=sample(WIDTH,x)*W;h=sample(ROOF,x);l=sample(KEEL,x);m=(h+l)/2
 rows.append([(x,y*w,z) for y,z in [(0,h),(.77,h-2*x/(x+40)),(1,m+2),(.91,m-4),(.48,l+2),(0,l),(-.48,l+2),(-.91,m-4),(-1,m+2),(-.77,h-2*x/(x+40))]])
loft(1,'Hull',rows,['steel','silver','wall','forest','steel','steel','forest','wall','silver','steel'])
def panel(i,n,base,stations,cols,rise=1,side=1,s=1,sink=2):
 rows=[]
 for x,a,b in stations:
  a*=s;b*=s
  def p(y,d):return (x,y,surface(base,x,y,side)+side*d)
  rows.append([p(a,.65*rise),p((a+b)/2,rise+(.65 if i in [9,10,12] else 0)),p(b,.65*rise),p((a+b)/2,-sink)])
 loft(i,n,rows,cols)
for s in [-1,1]:
 panel(2,'Cheek',1,[(12,.9,2.4),(80,3,17),(151,5,32),(195,35,43),(215,40,42)],['silver','pearl','steel','steel'],2,s=s)
 panel(4,'Nose emerald',2,[(45,5,5.6),(100,5,12),(133,6,17),(150,17,18)],['jade','forest'],.7,s=s)
panel(3,'Nose fold',1,[(6,-.25,.25),(126,-6,6),(160,-4,4)],['pearl','silver'],3)
panel(5,'Keel',1,[(7,-.5,.5),(133,-11,11),(247,-11,11),(284,-27,27),(358,-22,22),(445,-18,18),(475,-12,12)],['pearl','steel'],3,-1)
panel(6,'Bezel',1,[(125,-1,1),(156,-19,19),(184,-32,32),(212,-38,38),(230,-35,35),(251,-24,24),(279,-1,1)],['silver','pearl'],5,sink=8)
rows=[]
for x,w,h in [(150,1,33),(166,13,40),(191,24,46),(210,28,50),(225,26,51),(242,18,48),(258,8,41),(268,.8,37)]:
 z=surface(6,x,0)-1;h=max(h,z+2)
 rows.append([(x,y*w,z+(h-z)*t) for y,t in [(-1,0),(-.57,.68),(0,1),(.57,.68),(1,0),(0,-.52)]])
loft(7,'Crystal',rows,lambda j,k:['gem','glint','pine','gem','glass','glass','flash','glass','pine'][(j*5+k*2)%9] if k<4 else 'pine')
for s in [-1,1]:
 panel(8,'Rail',1,[(217,36,41),(245,14,43),(275,5,41),(364,5,38),(410,4,36),(445,5,32),(473,3,16)],['pearl','silver','steel','steel'],3,s=s,sink=6)
 panel(9,'Channel',8,[(246,24,25),(262,18,26),(275,18,26),(300,18,26),(320,18,26),(362,18,26),(369,23,24)],['light','jade'],1.25,s=s)
 panel(11,'Leaf',8,[(396,24,25),(423,13,29),(446,14,26),(468,15,16)],['silver','steel'],2,s=s)
 panel(12,'Leaf light',11,[(405,23,24),(426,17,25),(445,17,23),(463,16,17)],['jade','light'],.65,s=s)
panel(10,'Spine',1,[(268,-1,1),(275,-5,5),(300,-5,5),(385,-5,5),(410,-5,5),(424,-1,1)],['pine','forest'],1.6)
ts=[0,.1,.32,.52,.73,.9,.97,1]
ds=sorted(set([25,36,47,55,70,82,97,112,132,150,164,175,185,193,198,190*W,192*W,193.5*W,SPAN/2]))
def band(d):
 a,b=limits(d);q=b-a
 line,f,m,r=[sample(BAND,min(191,d/W),k) for k in range(1,5)]
 if d>=192*W:return [a+.52*q,a+.76*q,a+.89*q,a+.95*q]
 r=min(r,b-.045*q);m=min(m,r-.025*q);f=min(f,m-.04*q);line=min(line,f-.05*q)
 return [line,f,m,r]
for s in [-1,1]:
 rows=[]
 for d in ds:
  a,b=limits(d)
  ts=[0,.10,*[(v-a)/(b-a) for v in band(d)],.98,1] if d<SPAN/2 else [0]
  row=[]
  for side,tt in [(1,ts),(-1,ts[::-1])]:
   for t in tt:
    h,l=section(max(34,d),t);z=(h+l)/2+side*(h-l)*.47
    row.append((a+t*(b-a),s*d,z))
  rows.append(row if d<SPAN/2 else [row[0]])
 loft(13,'Saucer',rows,lambda j,k:'wing' if k<7 or k>=14 else 'wall' if k in [7,8,9,10] else 'forest')
for s in [-1,1]:
 for side in [1,-1]:
  def pt(x,d,h):return (x,s*d,surface(13,x,s*d,side)+side*h)
  for fine in [False,True]:
   rows=[]
   for d in ds[1:-2]:
    line,a,m,b=band(d);lo,hi=limits(d)
    if fine:a,m,b=line-.7,line,line+.7
    if d>=191.9*W:rows.append([pt(hi-(1.4 if fine else .4),d,.04)]);continue
    b=min(b,hi-.5);m=min(m,b-.35)
    h=min(1,sample(SPAN_PROFILE,max(34,d))/25)
    rows.append([pt(a,d,.55*h),pt(m,d,h*(.7 if fine else 1.05)),pt(b,d,.55*h),pt(m,d,-min(3,2*h))])
   loft((15 if fine else 14)+(6 if side<0 else 0),'Thread' if fine else 'Fold',rows,['lime'] if fine else ['pearl','steel','steel','silver'])
  for j,((x,d),(u,e),w) in enumerate(LAMPS):
   rows=[]
   for t in [0,1]:
    y=(d+t*(e-d))*W;v=x+t*(u-x)
    angle=np.arctan2(u-x,(e-d)*W)
    rows.append([pt(v+dx*np.cos(angle),y-dx*np.sin(angle),h) for dx,h in [(-w/2,.65),(w/2,.65),(w/2,-1.65),(-w/2,-1.65)]])
   loft(16+j+(6 if side<0 else 0),'Light',rows,['white','light','light','light'])
def circle(x,y,z,r,n=12):
 return [(x,y+r*np.cos(t),z+r*np.sin(t)) for t in np.arange(n)*2*np.pi/n] if r else [(x,y,z)]
for j,d in enumerate(SOCKETS):
 for s in [-1,1]:
  a,_,z,_=socket(d);x=a-3;y=s*d
  mounts.append([x,y,z])
  loft(26+j,'Recess',[[(xx+s*(yy-y)*(.45 if j==0 else .81),yy,zz) for xx,yy,zz in circle(x+dx,y,z,r,12)] for dx,r in [(1.8,0),(0,7),(0,8.5),(8,8.5),(35,0)]],lambda j,k:['wall','wall','silver','steel','forest'][j])
loft(28,'Outlet',[circle(x,0,12,r) for x,r in [(461,0),(474,14),(478,14),(478,10),(476.2,0)]],lambda j,k:['steel','steel','silver','pearl','wall'][j])
loft(29,'Emerald disc',[circle(x,0,12,r) for x,r in [(475,0),(477.6,9.9),(478,0)]],['light'])
for k,i in enumerate(P):
 if ids[i]==7 and k%3==0:M[k]=['glass','gem','glint','pine'][k%4]
V=np.array(V);T=np.array(T);P=np.array(P);ids=np.array(ids)
print(len(T),len(names))
