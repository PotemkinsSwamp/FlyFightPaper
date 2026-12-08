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
def panel(i,n,base,stations,cols,rise=1,side=1,s=1,sink=2):
 rows=[]
 for x,a,b in stations:
  a*=s;b*=s
  def p(y,d):return (x,y,surface(base,x,y,side)+side*d)
  rows.append([p(a,.65*rise),p((a+b)/2,rise+(.65 if i in [9,10,12] else 0)),p(b,.65*rise),p((a+b)/2,-sink)])
 loft(i,n,rows,cols)
from deck import build
build(loft,panel)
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
    if side<0 and t<.32:
     lip=min(14.6,max(0,(196-d)*.27),8+(d-25)*.34,11.8+abs(d-112)*.18)
     z=min(z,h-lip*max(0,1-t/.34))
    if t<.1 and d<=175:
     bottom=np.interp(d,[25,47,70,82,97,112,132,150,164,175],[-4,-9,-10.2,-10.1,-9,-7,-5.8,-2.3,.9,4.4])
     if side<0:z=bottom
     else:z=max(z,bottom+np.interp(d,[25,55,70,82,97,112,132,150,175],[8,12,14,14.6,14,13,14.6,12,5]))
    row.append((a+t*(b-a),s*d,z))
  rows.append(row if d<SPAN/2 else [row[0]])
 loft(13,'Saucer',rows,lambda j,k:'wing' if k<7 else 'wall' if k in [7,8,9,10,14,15] else 'forest')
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
# Alan, round 4: "you got rid of the lights on the back of the wings". One fixed green light a wing, a small cut gem
# on the trailing edge where the picture's rear view shows it; part of the skin, not a gun.
for s in [-1,1]:
 d=126;b=limits(d)[1];zc=surface(13,b-8,s*d,-1)-5.5
 def circle(x,r,n=8):return [(x,s*d+r*np.sin(t),zc+r*np.cos(t)) for t in np.arange(n)*2*np.pi/n]
 loft(35,'Light holder',[circle(b-12,7),circle(b-3,9),circle(b+1,9)],lambda j,k:'silver' if j==2 else ['forest','pine'][k%2])
 loft(36,'Rear light',[circle(b+.4,7.6),circle(b+3.8,4.4),[(b+4.8,s*d,zc)]],lambda j,k:'lime' if j==2 else 'light')
from rim import inset
inset(V,T,P,M,ids,ds,mounts)
V=np.array(V);T=np.array(T);P=np.array(P);ids=np.array(ids)
print(len(T),len(names))
