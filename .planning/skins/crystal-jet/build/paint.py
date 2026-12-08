"""Bake continuous internal light and per-facet colour into a single padded atlas."""
from shape import *
from camera import hero_fit
import rectpack
from fractures import shadow,fractures,bump
N=1024
rgb=np.zeros((N,N,3),np.uint8);glow=np.zeros((N,N),np.uint8)
rough=np.full_like(glow,50);metal=np.zeros_like(glow)
normal=np.full_like(rgb,[128,128,255])
uv=np.empty((len(T),3,2))
def mix(a,b,t):
 t=np.clip(t,0,1)[...,None];return np.asarray(a)*(1-t)+np.asarray(b)*t
def bell(d,r):return np.exp(-(d/r)**2)
def interp(x,rows,col):return np.interp(x,np.array(rows)[:,0],np.array(rows)[:,col])
# One field in aircraft coordinates. These four exposed joints transmit the
# same core light across neighbouring stones, including the vertical cuts.
windows=[(229,37,21,23,13,.97),(279,48,18,21,11,.82),
         (307,94,16,20,10,.62),(328,77,12,17,9,.55)]
def field(p):
 x,y,z=p.T;d=abs(y)
 reach=np.clip((173-d)/50,0,1);reach=reach*reach*(3-2*reach)
 source=bell(x-233,118)*bell(d,56)*bell(z-9,59)
 pool=x*0;heart=x*0
 for cx,cy,cz,w,h,strength in windows:
  u=x-cx;v=d-cy
  r=((.68*u+.73*v)/w)**2+((.73*u-.68*v)/h)**2+((z-cz)/31)**2
  pool+=strength*np.exp(-r*.68)
  heart+=strength**.50*np.exp(-r*6.8)
 return source*reach,np.clip(pool*reach,0,1),np.clip(heart*reach,0,1)
edges={};normals=[]
for k,t in enumerate(T):
 a,b,c=V[t];n=np.cross(b-a,c-a);normals.append(n/np.linalg.norm(n))
 for j in range(3):edges.setdefault(tuple(sorted((t[j],t[(j+1)%3]))),[]).append(k)
# Select only long lips whose exposed wall faces toward the body. Reflect
# a short section near the light, leaving the two endpoints unlit.
flashes={}
for (a,b),(i,j) in edges.items():
 part=P[i]
 if ids[part]!=2:continue
 wall,roof=sorted((normals[i],normals[j]),key=lambda n:n[2])
 if roof[2]<.4 or abs(wall[2])>.24:continue
 start,end=V[a],V[b];length=np.linalg.norm(end-start)
 if length<9 or wall[1]*np.sign(start[1])>-.22:continue
 mid=(start+end)/2
 if abs(mid[1])>164:continue
 flashes.setdefault(part,[]).append((start,end,-wall[1]*np.sign(start[1])))
def broken(k,p,light):
 result=np.zeros(len(p))
 for a,b,facing in flashes.get(P[k],[]):
  axis=b-a;length=np.linalg.norm(axis)
  t=(p-a)@axis/(axis@axis)
  dist=np.linalg.norm(p-a-t[:,None]*axis,axis=1)
  span=min(.21,5.5/length)
  segment=np.clip(1-abs(t-.43)/span,0,1)
  result=np.maximum(result,segment*bell(dist,.78)*np.sqrt(facing))
 return result*np.clip(3.4*light,0,1)
centres=[];sizes=[]
for j in range(len(ids)):
 pts=V[T[P==j]].reshape(-1,3)
 centres.append((pts.min(0)+pts.max(0))/2);sizes.append(np.maximum(np.ptp(pts,0),1))
def shade(i,p,n,k,edge):
 x,y,z=p.T;d=abs(y);up=n[2]>0;occ=shadow(k,p,n)
 # Every colour boundary follows a designed fold or a longitudinal light line.
 a,b,h=V[T[k]].mean(0);b=abs(b)
 ny=n[1]*np.sign(V[T[k],1].mean())
 shine=x*0;g=shine+.035;tone=1.
 # A cut reflects one value across its plane. Adjacent triangular cuts
 # are distinguished by which end carries the broad edge.
 tri=V[T[k]];sx=np.sort(tri[:,0]);tilt=(sx[1]-sx[0])/max(.01,sx[2]-sx[0])
 nz=n[2];facet=np.clip(.52+.43*nz-.24*n[0]+.19*ny+.29*(tilt-.5),.28,1.17)
 g[:]=0;source,pool,heart=field(p);spill=x*0
 if i==1:
  x=np.interp(x,[-54,106,502],[0,106,502]);w=np.maximum(.01,interp(x,BODY,1));q=d/w
  mid=np.interp(x,[0,100,150,181,205,255,330,460],[0,0,3,16,27,31,31,22])
  dist=d-mid
  width=np.interp(x,[0,100,145,205,265,335,461],[.3,6,10,17,12,6,2])
  strength=np.interp(x,[0,110,185,220,300,370,461],[.65,.94,1,1,.49,.04,0])
  light=bell(dist,width)*strength
  c=mix([32,10,152],[149,21,248],q**1.8)
  c=mix(c,[10,67,246],bell(dist,width*1.78)*.94)
  c*=facet
  if up:
   c=mix(c,[0,195,255],light)
   c=mix(c,[12,250,255],bell(dist,width*.46)*strength)
   c=mix(c,[76,245,255],bell(y,4)*np.clip((185-x)/23,0,1))
   shine=.93*bell(dist,.59+.32*light)*strength*np.interp(x,[0,142,176,205,286],[1,1,.28,.65,.18])
   shine+=.71*bell(y,.62)*np.clip((181-x)/18,0,1)
   g+=.43*light+.38*shine+.19*bell(x-205,26)*light
   # Only the shoulder facing the painting camera carries this four-point reflection.
   if tri[:,1].mean()<0:
    u=x-205;v=dist
    star=bell(u+.34*v,1.14)*np.clip(1-abs(v)/17,0,1)**1.3
    star+=bell(v-.18*u,.92)*np.clip(1-abs(u)/22,0,1)**1.4
    star+=bell(u,3.2)*bell(v,2.25)
    shine+=1.9*star;g+=1.4*star
  else:c=mix(c,[0,132,255],light*.46)
 elif i in [2,9,10]:
  # The hue depends only on position. A subtle shift of value describes
  # different cuts of the same translucent material.
  t=np.clip((d-29)/213,0,1)
  quiet=.68 if i==10 or (i==2 and int(names[P[k]].split()[1])>12) else 1.
  c=mix([15,66,231],[39,18,222],np.clip(t/.37,0,1))
  c=mix(c,[119,13,245],np.clip((t-.25)/.48,0,1))
  c=mix(c,[238,48,251],np.clip((t-.60)/.40,0,1))
  local=(p-centres[P[k]])/sizes[P[k]]
  u,v=local[:,0],local[:,1]*np.sign(tri[:,1].mean())
  centre=bell(u,.34)*bell(v,.37)
  inner=np.clip(1-abs(u-.56*v)*2.7,0,1)*(v>-.71*u)
  plane=np.clip(.76+.19*abs(nz)+.23*ny-.32*n[0]+.20*(tilt-.5),.66,1.12)
  if i==2:
   layer=int(names[P[k]].split()[1])-1
   plane*=[1.03,.97,1.04,.98,.93,1.04,.94,1.01,.94,1.03,1.06,1.05,1,.96,1.04,.97][layer]
  if abs(nz)<.28:plane*=.60
  c*=plane*(.83+.17*quiet)
  c=mix(c,[184,112,255],.16*centre+.17*inner)
  # A broad internal reflection follows the leading sweep, across all layers.
  sweep=bell(x-196-1.15*(d-36),20)
  outer=np.clip((d-60)/100,0,1)
  c=mix(c,[231,106,255],sweep*outer*.76)
  c=mix(c,[74,8,184],(1-sweep)*outer*.23)
  c=mix(c,[203,143,255],inner*outer*.24)
  g+=.12*sweep*outer*quiet
  shine=broken(k,p,source+pool)
  g+=.043*centre+.025*inner
 elif i in [3,4,5]:
  # Broad light inside each ridge falls away before the outer bevel.
  width=[21,22,25][i-3]
  ridge=bell(y,width*.46)
  station=[211,263,386][i-3]
  length=[29,31,61][i-3]
  centre=bell(x-station,length)
  c=mix([62,6,166],[186,27,247],.74*ridge+.26*centre)
  c=mix(c,[249,128,255],ridge*(.32+.66*centre))
  if i==5:
   c=mix(c,[65,5,166],(d>(420-x)*.31)*.47)
  else:
   cut=x-station-d
   c=mix(c,[237,118,255],bell(cut,13)*.51)
  c*=np.clip(.63+.34*nz-.19*n[0]+.26*(tilt-.5),.42,1.17)
  shine=.56*bell(y,2.55)*(.32+.68*centre)*up
  g+=np.clip(.055+.34*ridge+.22*ridge*centre,0,1)*max(.28,nz)
 elif i==6:
  centre=np.interp(x,[288,324,365,406,502],[27,35,43,50,66])
  width=np.interp(x,[288,324,365,406,502],[1,12,16,14,.5])
  ridge=bell(d-centre,width*.50)
  c=mix([53,7,161],[189,29,246],.75*ridge+.25*bell(x-386,65))
  c=mix(c,[252,136,255],ridge*bell(x-390,45)*.85)
  c*=np.clip(.68+.33*nz+.16*ny+.28*(tilt-.5),.47,1.14)
  shine=.26*bell(d-centre,1.05)*bell(x-390,23)*up
  g+=.23*ridge*max(.24,nz)
 elif i==7:
  # Three bands of sapphire, with contrasting diamond cuts and narrow cyan shoulders.
  c=mix([10,6,103],[6,108,251],np.full_like(x,np.clip(.33+.43*n[2]+.36*n[0]+.13*ny,0,1)))
  if n[0]>.45:c*=.45
  if ny>.65:c*=.54
  if n[2]>.75:c=mix(c,[0,165,255],np.full_like(x,.42))
  for valley in [463,474]:c=mix(c,[12,3,91],bell(x-valley,1.35)*.92)
  for end in [462,473,485]:
   c=mix(c,[0,202,255],bell(x-end,1.25)*.58)
   shine+=.28*bell(x-end,.38)
  g+=.13
 else:
  q=d/np.maximum(1,.46*interp(x,BODY,1))
  c=mix([228,255,255],[0,145,255],q)
  if a>480:
   r=np.abs(y)/16+np.abs(z-3)/15
   c=mix([0,90,245],[0,243,255],np.clip(1.45-r,0,1))
   c*=np.clip(.86+ny*.45+n[2]*.48,.54,1.1)
   diamond=d/5.4+abs(z-3)/14
   c=mix(c,[237,255,255],np.clip(1.42-diamond,0,1)+.54*bell(diamond-1,.095))
   shine+=.065*bell(edge,.27)+.57*bell(y,.52)
  c*=np.clip(.91+.16*n[2]+.09*ny,.68,1.07)
  g+=1
 c=c*tone
 if i in [1,2,3,4,5,6,9,10]:
  line,pit=fractures(p,P[k])
  c=mix(c,[202,180,255],.245*line+.16*pit)
  # The same incident field lights both sides of a joint. Transmission
  # is weaker through the raised amethyst stones and the belly.
  through=.13 if i in [3,4,5,6] else (.62 if i==10 else 1.)
  if i==1:through=np.clip((p[:,0]-145)/50,0,1)
  strength=np.clip(.61*source+.76*pool,0,1)*through
  white=heart*through
  shade=.88*(occ/.91)**3.15*(1-.83*strength)
  c=mix(c,[23,5,84],shade)
  c=mix(c,[1,164,255],strength*.82)
  c=mix(c,[5,235,255],pool*through*.59)
  c=mix(c,[223,255,255],white**.83)
  # Light reflected through the body is strongest along the central stone.
  if i in [1,9]:
   core=bell(d-26,12)*bell(p[:,0]-233,69)
   c=mix(c,[17,222,255],core*.66);g+=.27*core
  shine*=1-shade
  g=g*(1-shade)+through*(.22*source+.26*pool+.60*heart)
 c=mix(c,[255,244,255],shine)
 return np.clip(c,0,255),np.clip(g+.25*shine,0,1)*255
# Longest edge horizontal. Give even narrow bevels several samples across.

# Both halves share identical texels. Preserve each mirrored corner correspondence.
pairs={};mirror={}
for k,t in enumerate(V[T]):
 pts=t.copy()
 pts[:,1]=abs(pts[:,1])
 key=tuple(sorted(map(tuple,pts.round(8))))
 if ids[P[k]]==1 and t[:,0].max()>181 and t[:,0].min()<229:
  key=(key,int(np.sign(t[:,1].mean())))
 if key in pairs:
  j,other=pairs[key];mirror[k]=(j,[other.index(tuple(q)) for q in pts.round(8)])
 else:pairs[key]=(k,list(map(tuple,pts.round(8))))
assert len(mirror)+len(pairs)==len(T)
charts=[]
for t in V[T]:
 j=np.argmin([np.linalg.norm(t[(i+1)%3]-t[(i+2)%3])*-1 for i in range(3)])
 a,b,c=t[(j+1)%3],t[(j+2)%3],t[j]
 u=(b-a)/np.linalg.norm(b-a);v=c-a-u*np.dot(c-a,u);v/=np.linalg.norm(v)
 charts.append(np.stack([(t-a)@u,(t-a)@v],1))
def pack(scale):
 pk=rectpack.newPacker(rotation=False,pack_algo=rectpack.SkylineBl)
 for i,p in enumerate(charts):
  if i in mirror:continue
  w,h=np.maximum([8,6],np.ceil(np.ptp(p,0)*scale)).astype(int)
  pk.add_rect(int(w+7),int(h+7),rid=i)
 pk.add_bin(N,N);pk.pack();return pk.rect_list()
for s in np.arange(1.55,.2,-.055):
 boxes=pack(s)
 if len(boxes)==len(pairs):break
assert len(boxes)==len(pairs)
for _,x0,y0,w,h,k in boxes:
 t=V[T[k]];p=charts[k];xy=p/np.ptp(p,0)*[w-7,h-7]+3.5
 uv[k]=(xy+[x0,y0])/N;uv[k,:,1]=1-uv[k,:,1]
 y,x=np.mgrid[:h,:w];b=np.c_[x.ravel()+.5,y.ravel()+.5,np.ones(w*h)]@np.linalg.inv(np.c_[xy,np.ones(3)])
 # Extend the nearest colour into the gutter.
 b=np.maximum(b,0);b/=b.sum(1)[:,None]
 n=np.cross(t[1]-t[0],t[2]-t[0]);area=np.linalg.norm(n);n/=area
 heights=area/np.linalg.norm(np.roll(t,1,0)-np.roll(t,-1,0),axis=1)
 col,g=shade(ids[P[k]],b@t,n,k,(b*heights).min(1))
 sl=np.s_[y0:y0+h,x0:x0+w];rgb[sl]=col.reshape(h,w,3);glow[sl]=g.reshape(h,w)
 if ids[P[k]] in [1,2,3,4,5,6,9,10]:normal[sl]=bump(b@t,k,t,uv[k],n).reshape(h,w,3)
 rough[sl]=38 if ids[P[k]] in [3,4,5,6] else 78
 metal[sl]=0 # dielectric gemstone throughout
for k,(j,order) in mirror.items():uv[k]=uv[j,order]
out=B/'r09';out.mkdir(exist_ok=True)
np.savez(out/'mesh.npz',V=V/L,T=T,part=P,map=ids,names=np.array(names),uv=uv)
for n,a in dict(color=rgb,glow=glow,normal=normal,metal=metal,rough=rough).items():
 Image.fromarray(a).save(out/('skin-'+n+'.png'))
(out/'spec.json').write_text(json.dumps(dict(mounts=mounts,floaters=floaters,fit=hero_fit(),objects=objects,
 transparency=dict(CoreGlow=0,BodyShell=0,Wings=0,CrestSpikesCollar=0),
 parts=[dict(map=int(i),mirror=False,name=str(n)) for i,n in zip(ids,names)]),indent=2))
