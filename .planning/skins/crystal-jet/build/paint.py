"""Bake continuous internal light and per-facet colour into a single padded atlas."""
from shape import *
from camera import hero_fit
import rectpack
N=1024
rgb=np.zeros((N,N,3),np.uint8);glow=np.zeros((N,N),np.uint8)
rough=np.full_like(glow,50);metal=np.zeros_like(glow)
normal=np.full_like(rgb,[128,128,255])
uv=np.empty((len(T),3,2))
def mix(a,b,t):
 t=np.clip(t,0,1)[...,None];return np.asarray(a)*(1-t)+np.asarray(b)*t
def bell(d,r):return np.exp(-(d/r)**2)
def interp(x,rows,col):return np.interp(x,np.array(rows)[:,0],np.array(rows)[:,col])
# Only real folds receive an edge glint. Coplanar triangulation stays invisible.
edges={};normals=[]
for k,t in enumerate(T):
 a,b,c=V[t];n=np.cross(b-a,c-a);normals.append(n/np.linalg.norm(n))
 for j in range(3):edges.setdefault(tuple(sorted((t[j],t[(j+1)%3]))),[]).append(k)
def glint(k,p):
 result=np.zeros(len(p))
 for j in range(3):
  a,b=sorted((T[k,j],T[k,(j+1)%3]))
  u,v=edges[a,b];dot=normals[u]@normals[v]
  if dot>.945 or max(normals[u][2],normals[v][2])<.45:continue
  line=V[b]-V[a];line/=np.linalg.norm(line)
  dist=np.linalg.norm(np.cross(p-V[a],line),axis=1)
  result=np.maximum(result,bell(dist,.47)*min(1,(1-dot)*2.7))
 return result
def shade(i,p,n,k,edge):
 x,y,z=p.T;d=abs(y);up=n[2]>0
 # Every colour boundary follows a designed fold or a longitudinal light line.
 a,b,h=V[T[k]].mean(0);b=abs(b)
 ny=n[1]*np.sign(V[T[k],1].mean())
 shine=x*0;g=shine+.035;tone=1.
 # A cut reflects one value across its plane. Adjacent triangular cuts
 # are distinguished by which end carries the broad edge.
 tri=V[T[k]];sx=np.sort(tri[:,0]);tilt=(sx[1]-sx[0])/max(.01,sx[2]-sx[0])
 nz=n[2];facet=np.clip(.52+.43*nz-.24*n[0]+.19*ny+.29*(tilt-.5),.28,1.17)
 g[:]=0
 if i==1:
  w=np.maximum(.01,interp(x,BODY,1));q=d/w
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
   shine=.93*bell(dist,.59+.32*light)*strength*np.interp(x,[0,142,176,205,286],[1,1,.28,.65,.18])+.44*bell(q-1,.013)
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
 elif i==2:
  t=np.clip((d-40)/202,0,1)
  lead=196+(d-36)*237/(SPAN/2-36)
  trail=386+(d-45)*47/(SPAN/2-45)
  fold=49+(x-221)*(SPAN/2-49)/212
  # Four long painted planes meet at the tip. No stripe across the root.
  chord=np.clip((x-lead)/np.maximum(.1,trail-lead),0,1)
  j=np.searchsorted([.19,.48,.82],chord)
  roots=np.array([[50,74,231],[0,202,255],[14,116,250],[33,45,202]])
  blues=np.array([[113,27,240],[43,44,244],[34,17,209],[49,7,164]])
  tips=np.array([[185,35,251],[137,19,248],[114,14,237],[158,21,253]])
  c=mix(roots[j],blues[j],np.clip(t*2.1,0,1))
  c=mix(c,tips[j],t**1.95)
  for left,cut in enumerate([.19,.48,.82]):
   distance=x-lead-cut*(trail-lead)
   near=abs(distance)<1.3
   if near.any():
    def plane(j):
     return mix(mix(roots[j],blues[j],np.clip(t[near]*2.1,0,1)),tips[j],t[near]**1.95)
    c[near]=mix(plane(left),plane(left+1),.5+distance[near]/2.6)
  c*=np.clip(.69+.34*nz+.08*ny,.48,1.04)
  shine=.97*bell(d-fold,.94)*(x>221)+.74*bell(x-trail,.94)+.14*bell(x-lead,.96)
  g+=.11*bell(t,.22)*(j==1)+.14*shine
 elif i in [3,4,5]:
  width=[21,22,25][i-3]
  c=mix([49,3,144],[156,22,247],np.clip(1-d/width,0,1))
  cut=x-(212 if i==3 else 260)-d
  if i==5:
   cut=d-(418-x)*.31
   c=mix(c,[220,86,255],bell(x-390,39)*np.clip(1-d/25,0,1))
   c=mix(c,[60,3,180],(cut>0)*.68)
  else:c=mix(c,[232,111,255],bell(cut,14)*.78)
  # Broad reflected triangles meet on each ridge. Their boundaries stay coloured.
  if up and i in [3,4]:
   apex=212 if i==3 else 260
   u=x-apex-d
   c=mix(c,[246,142,255],np.clip(1-abs(u)/10,0,1)*np.clip(1-d/26,0,1))
   c=mix(c,[56,4,158],((u>0)&(u>1.35*d))*.48)
   c=mix(c,[196,57,255],((u<0)&(-u<.85*d))*.37)
  # Long and short halves reflect different parts of the sky.
  tone=np.clip(.53+.48*nz-.24*n[0]+.51*(tilt-.5),.38,1.19)
  c=mix(c,[30,4,121],np.full_like(x,np.clip(.69-.65*nz+.24*n[0],0,1)))
  if up:
   c=mix(c,[209,76,255],np.full_like(x,.52 if .28<nz<.69 else 0))
   shine=.67*bell(y,.6)
   shine+=glint(k,p)*.76
   g+=.045*np.clip(nz,0,1)+.14*shine
 elif i==6:
  centre=np.interp(x,[288,324,365,406,556],[27,35,43,50,74.5])
  delta=d-centre
  c=mix([37,5,142],[150,21,247],np.clip((x-306)/96,0,1))
  c=mix(c,[217,92,255],bell(x-390-delta*.55,19)*.68)
  c*=np.clip(facet+.11*ny,.49,1.14)
  shine=(.63*bell(delta,.58)+.48*glint(k,p))*np.clip((x-322)/45,0,1)
  g+=.13*shine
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
 c=mix(c,[255,244,255],shine)
 return np.clip(c,0,255),np.clip(g+.25*shine,0,1)*255
# Longest edge horizontal. Give even narrow bevels several samples across.

# Both halves share identical texels. Preserve each mirrored corner correspondence.
pairs={};mirror={}
for k,t in enumerate(V[T]):
 pts=t.copy()
 pts[:,1]=abs(pts[:,1])
 key=tuple(sorted(map(tuple,pts.round(8))))
 if key in pairs:
  j,other=pairs[key];mirror[k]=(j,[other.index(tuple(q)) for q in pts.round(8)])
 else:pairs[key]=(k,list(map(tuple,pts.round(8))))
assert len(mirror)*2==len(T)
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
 rough[sl]=38 if ids[P[k]] in [3,4,5,6] else 78
 metal[sl]=0 # dielectric gemstone throughout
for k,(j,order) in mirror.items():uv[k]=uv[j,order]
# Keep the round 4 atlas. Give just the near shoulder its own paint
# in unused rectangles so the reflected wing cannot duplicate the sparkle.

used=np.zeros((N,N),bool)
for _,xx,yy,ww,hh,j in boxes:used[yy:yy+hh,xx:xx+ww]=True
for _,xx,yy,ww,hh,j in sorted(boxes,key=lambda r:-r[3]*r[4]):
 t=V[T[j]]
 if ids[P[j]]!=1 or t[:,0].max()<=181 or t[:,0].min()>=229 or normals[j][2]<=0:continue
 if t[:,1].min()>45 or t[:,1].max()<10:continue
 k=next(k for k,(src,order) in mirror.items() if src==j)
 # Find an empty padded patch of exactly the same size.
 integral=np.pad(used.astype(int),((1,0),(1,0))).cumsum(0).cumsum(1)
 sums=integral[hh:,ww:]-integral[:-hh,ww:]-integral[hh:,:-ww]+integral[:-hh,:-ww]
 y0,x0=np.argwhere(sums==0)[0];used[y0:y0+hh,x0:x0+ww]=True
 uv[k]+=[(x0-xx)/N,(yy-y0)/N]
 xy=uv[k]*[N,-N]+[-x0,N-y0]
 y,x=np.mgrid[:hh,:ww];b=np.c_[x.ravel()+.5,y.ravel()+.5,np.ones(ww*hh)]@np.linalg.inv(np.c_[xy,np.ones(3)])
 b=np.maximum(b,0);b/=b.sum(1)[:,None]
 col,g=shade(1,b@V[T[k]],normals[k],k,None)
 sl=np.s_[y0:y0+hh,x0:x0+ww];rgb[sl]=col.reshape(hh,ww,3);glow[sl]=g.reshape(hh,ww)
 rough[sl]=rough[yy:yy+hh,xx:xx+ww]
out=B/'r05';out.mkdir(exist_ok=True)
np.savez(out/'mesh.npz',V=V/L,T=T,part=P,map=ids,names=np.array(names),uv=uv)
for n,a in dict(color=rgb,glow=glow,normal=normal,metal=metal,rough=rough).items():
 Image.fromarray(a).save(out/('skin-'+n+'.png'))
(out/'spec.json').write_text(json.dumps(dict(mounts=mounts,fit=hero_fit(),objects=objects,
 transparency=dict(CoreGlow=0,BodyShell=0,Wings=0,CrestSpikesCollar=0),
 parts=[dict(map=int(i),mirror=False,name=str(n)) for i,n in zip(ids,names)]),indent=2))
