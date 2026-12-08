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
# A real lip separates an outward-facing plate from a cliff. Internal
# triangulation and the bottom edge of a cliff never get this highlight.
lips={}
for (a,b),(u,v) in edges.items():
 j=P[u];i=ids[j]
 if i not in [2,3,4,5,6,9,10]:continue
 side=-1 if i==10 or (i==2 and int(names[j].split()[1])>12) else 1
 z0,z1=sorted([side*normals[u][2],side*normals[v][2]])
 if z1>.34 and z0<(.22 if i==2 else .6) and normals[u]@normals[v]<.88:
  lips.setdefault(j,[]).append((V[a],V[b]))
def lip_distance(k,p):
 dist=np.full(len(p),1e4)
 for a,b in lips.get(P[k],[]):
  v=b-a;f=np.clip((p-a)@v/(v@v),0,1)
  dist=np.minimum(dist,np.linalg.norm(p-a-f[:,None]*v,axis=1))
 return dist
def foot(k,p,n):
 # Sample the adjacent bed just outside the wall. Light sits at its
 # intersection with the wall, never along an arbitrary texture edge.
 from fractures import sky,S
 side=int(names[P[k]].split()[1])>12
 xy=((p[:,:2]+1.1*n[:2]+[56,244])*S).round().astype(int)
 bed=sky[int(side),xy[:,0],xy[:,1]]
 return np.abs(p[:,2]*(-1 if side else 1)-bed)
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
 g[:]=0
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
  u=(d-36)*206/(SPAN/2-36);v=x-196;t=np.clip(u/206,0,1)
  value=[1.05,.81,1.13,.89,.76,1.08,.69,.95,.78,.96,1.08,1.16,.94,.66,1.08,.81][layer]
  violet=[.1,.21,.41,.55,.07,.24,.36,.14,.42,.38,.61,.06,.15,.4,.32,.5][layer]
  quiet=.66 if layer>=12 else 1.
  near=np.clip(1-u/137,0,1)
  root=np.clip(1-u/62,0,1)
  wall=abs(nz)<.28
  c=mix([12,174,255],[32,24,225],np.clip(t*2.55,0,1))
  c=mix(c,[142,18,249],np.clip(.44*violet+.7*t,0,1))
  c=mix(c,[242,54,250],np.clip((t-.61)/.39,0,1)**1.4)
  tone=value*np.clip(.87+.18*abs(nz)+.53*ny-.59*n[0]+.45*(tilt-.5),.63,1.22)
  c*=tone*(.83+.17*quiet);tone=1
  # Deep sapphire planes sit between the bright roots and the pink outer tips.
  c=mix(c,[23,6,157],bell(t-.48,.23)*(.29+.47*(1-tilt)))
  c=mix(c,[6,205,255],bell(t-.13,.14)*(.19+.48*tilt)*quiet)
  if wall:
   lam=z+.042*u-.065*v
   split=bell(np.mod(lam+layer*1.7,4.9)-1.1,.39)
   c=mix([24,6,84],[52,7,112],t)
   c=mix(c,[123,48,199],.18*split)
   c*=.72+.24*n[0]+.19*tilt
   depth=foot(k,p,n)
   crack=bell(depth,.55+1.45*root)
  else:
   # Round 7's broad occlusion field gives the distance to the next bed.
   crack=bell(occ-.74,.12+.18*root)
   c=mix(c,[9,164,255],bell(u-32,32)*(.25+.3*tilt))
   c=mix(c,[201,51,247],bell(v-1.15*u,8)*.34)
  leak=crack*np.clip(near*1.54,0,1)*quiet
  rim=bell(lip_distance(k,p),.65)*quiet
  c=mix(c,[3,235,255],leak)
  c=mix(c,[199,255,255],leak*root)
  tint=mix([155,251,255],[255,170,253],np.clip(t*1.9,0,1))
  c=mix(c,tint,.88*rim)
  shine=.36*rim+.57*leak*root
  g+=.92*leak+.54*rim+.18*root*quiet
 elif i==10:
  q=d/np.maximum(1,interp(x,BODY,1))
  c=mix([41,12,145],[94,32,244],q)
  c=mix(c,[9,111,244],bell(q-.5,.15)*.65)
  tone=np.clip(.85-.33*nz+.27*ny+.39*(tilt-.5),.52,1.25)
  light=bell(occ-.73,.21)*.63
  c=mix(c,[0,211,255],light);g+=.44*light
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
  c=mix(c,[227,53,255],np.full_like(x,.23 if up else .04))
  c=mix(c,[248,127,255],bell(y,4)*(.39 if up else .06))
  rim=bell(lip_distance(k,p),.82)
  if i!=5:
   x0,slope=(244,31/21) if i==3 else (290,34/22)
   rim=np.maximum(rim,bell(np.hypot((x-x0-slope*d)*.54,z-(45 if i==3 else 50)+.5*d),.85))
  c=mix(c,[244,66,255],np.full_like(x,.27 if up else .05))
  c=mix(c,[0,241,255],rim)
  if not up or nz<.34:c*=.60
  shine=.87*bell(y,.83)*up+.41*rim
  g+=.14*max(nz,0)+.72*rim+.34*shine
 elif i==9:
  q=d/np.maximum(1,interp(x,BODY,1))
  c=mix([14,126,254],[57,7,192],q)
  c=mix(c,[103,19,245],np.clip((x-252)/189,0,1)*.69)
  tone=facet*(.585 if ny>.45 else 1.)
  # Only the exposed shoulder ridge carries light, never the triangulation.
  path=V[np.unique(T[P==P[k]])][1:-1].reshape(-1,7,3)[:,1]
  dist=np.full_like(x,1e4)
  for u,v in zip(path,path[1:]):
   axis=v-u;f=np.clip((p-u)@axis/(axis@axis),0,1)
   dist=np.minimum(dist,np.linalg.norm(p-u-f[:,None]*axis,axis=1))
  seam=abs(q-.61)*interp(x,BODY,1)
  fade=np.clip((464-x)/180,0,1)
  light=np.maximum(bell(dist,1.38)*.68,bell(occ-.72,.21))*fade
  c=mix(c,[0,148,255],bell(seam,6)*fade*.72)
  c=mix(c,[75,12,216],np.clip((q-.69)*5,0,1)*.68)
  tone*=np.clip(.95+.33*ny-.45*n[0]+.38*(tilt-.5),.58,1.12)
  c=mix(c,[0,239,255],light)
  shine=.31*light;g+=.74*light
 elif i==6:
  centre=np.interp(x,[288,324,365,406,502],[27,35,43,50,66])
  delta=d-centre
  c=mix([37,5,142],[150,21,247],np.clip((x-306)/96,0,1))
  c=mix(c,[217,92,255],bell(x-390-delta*.55,19)*.68)
  c*=np.clip(facet+.11*ny,.63,1.14)
  rim=bell(lip_distance(k,p),.66)
  c=mix(c,[225,54,252],np.full_like(x,.25 if up else .04))
  c=mix(c,[0,222,255],rim*.85)
  if ny<0:c*=.565
  shine=.81*bell(delta,.74)*up+.34*rim
  g+=.16*shine+.52*rim+.06*up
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
  shade=.92*(occ/.91)**2.26*(1-np.clip(g*2.4,0,1))
  c=mix(c,[24,5,83],shade);shine*=1-shade;g*=1-shade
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
out=B/'r08';out.mkdir(exist_ok=True)
np.savez(out/'mesh.npz',V=V/L,T=T,part=P,map=ids,names=np.array(names),uv=uv)
for n,a in dict(color=rgb,glow=glow,normal=normal,metal=metal,rough=rough).items():
 Image.fromarray(a).save(out/('skin-'+n+'.png'))
(out/'spec.json').write_text(json.dumps(dict(mounts=mounts,floaters=floaters,fit=hero_fit(),objects=objects,
 transparency=dict(CoreGlow=0,BodyShell=0,Wings=0,CrestSpikesCollar=0),
 parts=[dict(map=int(i),mirror=False,name=str(n)) for i,n in zip(ids,names)]),indent=2))
