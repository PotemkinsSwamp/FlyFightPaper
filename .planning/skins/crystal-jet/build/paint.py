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
def shade(i,p,n,k,edge):
 x,y,z=p.T;d=abs(y);up=n[2]>0
 # Every colour boundary follows a designed fold or a longitudinal light line.
 a,b,h=V[T[k]].mean(0);b=abs(b)
 ny=n[1]*np.sign(V[T[k],1].mean())
 shine=x*0;g=shine+.035;tone=1.
 if i==1:
  w=np.maximum(.01,interp(x,BODY,1));q=d/w
  band=b/max(.01,interp(a,BODY,1))
  c=mix([21,11,140],[109,23,237],q)
  if up:
   c=mix(c,[18,66,241],np.full_like(x,(.26 if band<.34 else .78) if band<.72 else .04))
   c=mix(c,[114,20,254],(q>.92)*.62)
   c=mix(c,[16,4,110],np.full_like(x,.61 if band<.34 else .18))
   c=mix(c,[116,22,245],np.clip((q-.66)*3,0,1)*.82)
   shine+=.32*bell(q-.72,.012)
   light=bell(q,.22)*np.clip((232-x)/50,0,1)
   c=mix(c,[0,231,255],light)
   shine+=.96*bell(y,.78)*np.clip((211-x)/34,0,1)+.56*bell(x-187,4)*bell(y,6)
   shine+=.34*bell(q-1,.012)
   g+=.48*light
  else:c=mix(c,[10,103,243],bell(q-.48,.19)*.72)
 elif i==2:
  t=np.clip((d-40)/202,0,1)
  lead=196+(d-36)*237/(SPAN/2-36)
  trail=386+(d-45)*47/(SPAN/2-45)
  fold=49+(x-221)*(SPAN/2-49)/212
  c=mix([13,139,255],[50,28,232],np.clip(t*2.1,0,1))
  c=mix(c,[157,15,249],t**1.45)
  if up:
   if b>49+(a-221)*(SPAN/2-49)/212:c=mix(c,[132,30,250],.28+.43*t)
   else:c=mix(c,[36,5,171],.22+.33*np.clip((x-280)/110,0,1))
   if a>360 and h<5:c=mix(c,[92,14,215],.45)
  else:c*=.74
  crease=350+(d-60)*83/(SPAN/2-60)
  if up:
   c=mix(c,[47,5,156],(x>crease)*.36)
   shine+=.43*bell(x-crease,.83)*np.clip((d-60)/20,0,1)
  shine+=.12*bell(x-lead,1.25)+.93*bell(x-trail,1.23)+1.22*bell(d-fold,1.0)*(x>221)
 elif i in [3,4,5]:
  # Light slopes end at a narrow lilac bevel. Recessed vertical cuts stay indigo.
  width=[21,22,25][i-3]
  c=mix([70,7,184],[161,32,248],np.clip(1-d/width,0,1))
  if up and n[2]>.65:
   if i==5:
    c=mix(c,[53,4,168],np.clip((384-x)/55,0,1))
    c=mix(c,[243,124,255],bell(x-391,34)*np.clip(1-d/22,0,1))
    # The pale kite terminates in a point above the darker seat.
    cut=d-(418-x)*.31
    c=mix(c,[62,5,174],(cut>0)*.77)
    shine+=.49*bell(cut,.68)*(x<435)
   else:
    cut=x-(212 if i==3 else 260)-d
    c=mix(c,[242,129,255],bell(cut,15)*.86)
    shine+=.66*bell(cut,.85)
   if abs(ny)>.38:c*=.84
   shine+=.7*bell(y,.72)
  elif up:
   c=mix(c,[209,87,255],np.full_like(x,.53))
   shine+=.06*bell(edge,.48)
  else:c=mix(c,[29,4,124],np.full_like(x,.76))

  if n[0]>.7:c=mix(c,[30,3,119],np.full_like(x,.84))
  g+=.08
 elif i==6:
  centre=np.interp(x,[288,324,365,406,556],[27,35,43,50,74.5])
  delta=d-centre
  c=mix([47,5,151],[142,25,248],np.clip((x-305)/95,0,1))
  if ny<0:c*=.67
  if not up:c*=.58
  c=mix(c,[213,86,255],bell(x-390,30)*.69)
  if up and abs(ny)>.67:c=mix(c,[214,102,255],np.full_like(x,.46))
  shine=.74*bell(delta,.66)+.38*bell(x-390-delta*.55,.86)
  # Carry the deck colour through the shoulder intersection. Reveal amethyst
  # only as the blade rises clear of the local top plane.
  q=d/np.maximum(.01,interp(x,BODY,1))
  height=interp(x,BODY,2)*np.interp(q,[0,.05,.34,.72,.96,1],[1,.994,.91,.64,.26,.035])
  rise=np.clip((z-height+1)/13,0,1)
  reveal=np.maximum(rise,np.clip((x-324)/54,0,1))
  deck=mix([21,11,140],[109,23,237],q)
  deck=mix(deck,[18,66,241],np.where(q<.72,.78,.04))
  deck*=.82
  deck=mix(deck,[116,22,245],np.clip((q-.66)*3,0,1)*.82)
  c=mix(deck,c,reveal)
  shine*=reveal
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
out=B/'r04';out.mkdir(exist_ok=True)
np.savez(out/'mesh.npz',V=V/L,T=T,part=P,map=ids,names=np.array(names),uv=uv)
for n,a in dict(color=rgb,glow=glow,normal=normal,metal=metal,rough=rough).items():
 Image.fromarray(a).save(out/('skin-'+n+'.png'))
(out/'spec.json').write_text(json.dumps(dict(mounts=mounts,fit=hero_fit(),objects=objects,
 transparency=dict(CoreGlow=0,BodyShell=0,Wings=0,CrestSpikesCollar=0),
 parts=[dict(map=int(i),mirror=False,name=str(n)) for i,n in zip(ids,names)]),indent=2))
