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
# Trace the actual chipped outer arrises for luminous seams.
rims={}
for i in [3,4,5]:
 rows=V[np.unique(T[ids[P]==i])]
 rows=rows[rows[:,1]>=0]
 # Each non-tip section has seven vertices. The fourth follows the upper bevel.
 path=[rows[0],*rows[1:-1].reshape(-1,7,3)[:,3],rows[-1]]
 rims[i]=list(zip(path,path[1:]))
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
  layer=int(names[P[k]].split()[1])-1
  poly=(upper+lower)[layer]
  u=(d-36)*206/(SPAN/2-36);v=x-196
  t=np.clip(u/206,0,1)
  gap=np.full_like(x,999.)
  for (u0,v0),(u1,v1) in zip(poly,poly[1:]+poly[:1]):
   du,dv=u1-u0,v1-v0
   f=np.clip(((u-u0)*du+(v-v0)*dv)/(du*du+dv*dv),0,1)
   gap=np.minimum(gap,np.hypot(u-u0-f*du,v-v0-f*dv))
  lead=abs(v-237*u/206)
  fade=np.clip(1-u/137,0,1)**1.2
  cut=bell(gap,1.12)*(lead>2)
  c=mix([15,66,235],[49,11,209],np.clip(t*2.1,0,1))
  c=mix(c,[176,26,253],t**1.85)
  c=mix(c,[48,8,157],np.full_like(x,[.02,.05,.18,.33,.12,.03,.14,.31,.15][layer]))
  tone=np.clip(.73+.27*abs(nz)+.31*ny-.22*n[0]+.4*(tilt-.5),.43,1.22)
  tone*=np.clip(.91+1.15*ny-.65*n[0],.61,1.21)
  if abs(nz)<.35:
   c=mix([14,9,118],[93,4,163],t)
   rim=bell(edge,.4)
   return mix(c,[107,100,248],rim*.29),255*fade*rim*.17
  c=mix(c,[0,193,255],fade*bell(gap,10)*.88)
  c=mix(c,[0,255,255],cut*fade)
  shine=.85*bell(lead,1.14)+.34*bell(gap,.72)+.29*glint(k,p)
  g+=.82*cut*fade+.28*fade*bell(gap,4)+.08*shine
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
  q=np.c_[x,d,z];dist=np.full_like(x,1e4)
  for u,v in rims[i]:
   axis=v-u;f=np.clip((q-u)@axis/(axis@axis),0,1)
   dist=np.minimum(dist,np.linalg.norm(q-u-f[:,None]*axis,axis=1))
  # The two rear cuts expose the glowing edge of each overlapping arrow.
  if i!=5:
   x0,slope=(244,31/21) if i==3 else (290,34/22)
   dist=np.minimum(dist,np.hypot((x-x0-slope*d)*.54,z-(45 if i==3 else 50)+.5*d))
  rim=bell(dist,.77)
  c=mix(c,[236,60,255],np.full_like(x,.22 if up else .09))
  c=mix(c,[255,162,255],bell(y,5)*(.44 if up else .1))
  c=mix(c,[0,234,255],bell(dist,2.05))
  tone=np.maximum(tone,.75)+.05
  shine+=.82*rim+.22*bell(y,.65);g+=.15+.71*rim
 elif i==9:
  q=d/np.maximum(1,interp(x,BODY,1))
  c=mix([14,126,254],[57,7,192],q)
  c=mix(c,[103,19,245],np.clip((x-252)/189,0,1)*.69)
  tone=facet
  # Only the exposed shoulder ridge carries light, never the triangulation.
  path=V[np.unique(T[P==P[k]])][1:-1].reshape(-1,7,3)[:,1]
  dist=np.full_like(x,1e4)
  for u,v in zip(path,path[1:]):
   axis=v-u;f=np.clip((p-u)@axis/(axis@axis),0,1)
   dist=np.minimum(dist,np.linalg.norm(p-u-f[:,None]*axis,axis=1))
  seam=abs(q-.61)*interp(x,BODY,1)
  fade=np.clip((464-x)/180,0,1)
  light=np.maximum(bell(dist,1.52),bell(seam,1.04)*.86)*fade
  c=mix(c,[0,148,255],bell(seam,6)*fade*.72)
  c=mix(c,[75,12,216],np.clip((q-.69)*5,0,1)*.68)
  tone*=np.clip(.95+.33*ny-.45*n[0]+.38*(tilt-.5),.58,1.12)
  c=mix(c,[0,239,255],light)
  shine=.29*glint(k,p)+.43*light;g+=.63*light
 elif i==6:
  centre=np.interp(x,[288,324,365,406,556],[27,35,43,50,74.5])
  delta=d-centre
  c=mix([37,5,142],[150,21,247],np.clip((x-306)/96,0,1))
  c=mix(c,[217,92,255],bell(x-390-delta*.55,19)*.68)
  c*=np.clip(facet+.11*ny,.63,1.14)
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
 rough[sl]=38 if ids[P[k]] in [3,4,5,6] else 78
 metal[sl]=0 # dielectric gemstone throughout
for k,(j,order) in mirror.items():uv[k]=uv[j,order]
out=B/'r06';out.mkdir(exist_ok=True)
np.savez(out/'mesh.npz',V=V/L,T=T,part=P,map=ids,names=np.array(names),uv=uv)
for n,a in dict(color=rgb,glow=glow,normal=normal,metal=metal,rough=rough).items():
 Image.fromarray(a).save(out/('skin-'+n+'.png'))
(out/'spec.json').write_text(json.dumps(dict(mounts=mounts,floaters=floaters,fit=hero_fit(),objects=objects,
 transparency=dict(CoreGlow=0,BodyShell=0,Wings=0,CrestSpikesCollar=0),
 parts=[dict(map=int(i),mirror=False,name=str(n)) for i,n in zip(ids,names)]),indent=2))
# Colour strips on the separate loose stone follow the long axis of each cut.
u=np.linspace(0,1,256)
strips=[];strength=[]
for j in reversed(range(32)):
 f=[.74,1,.88,.59,.53,.78,1,.84][j//4]*[1,.83,1.09,.96][j%4]
 c=mix([155,22,255],[43,16,220],u*2)
 c=mix(c,[0,241,255],np.clip((u-.38)*2.3,0,1))*f
 c=mix(c,[231,252,255],bell(u-.5,.08)*.14+u**9)
 strips.extend([np.clip(c,0,255)]*8);strength.extend([90+165*u]*8)
for n,a in [('color',strips),('glow',strength)]:
 Image.fromarray(np.asarray(a,np.uint8)).save(B.parent/'floaters'/('crystal-'+n+'.png'))
