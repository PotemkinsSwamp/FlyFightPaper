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
 shine=np.zeros_like(x);g=shine+.025;tone=1.
 if i==1:
  q=d/np.maximum(.01,interp(x,BODY,1))
  # Broad sapphire and violet planes flank the bright internal seam.
  plane=(.562*(d-18)-.061*(x-205)-.939*(z-27.5))/1.18
  a=np.clip((x-130)/68,0,1)
  dist=(1-a)*(d-.07*x)+a*plane
  flare=bell(x-205,41)
  c=mix([53,11,177],[132,19,246],q)
  if up:
   bright=bell(dist,2+11*flare+4*a)*np.interp(x,[0,205,340,482],[.5,1,.55,.12])
   c=mix(c,[7,83,247],np.clip(1-abs(dist)/19,0,1))
   c=mix(c,[0,231,255],bright)
   c=mix(c,[95,18,231],(q>.73)*.74)
   c*=.82+.25*abs(n[2])+.09*np.sin(k*2.8)
   sparkle=bell(x-205,1.4)*bell(dist,13)+bell(dist,.72)*bell(x-205,29)+bell(x-205+dist*.7,1.1)*bell(dist,9)
   shine=.65*bell(dist,.72)*bright+sparkle+bell(x-205,5)*bell(dist,3)
   g+=.24*bright+.65*shine
  else:c=mix(c,[0,105,252],bell(q-.45,.22))
  shine+=.34*bell(q-1,.014)
 elif i==2:
  t=np.clip((d-42)/200,0,1)
  lead=196+(d-36)*237/(SPAN/2-36)
  trail=386+(d-45)*47/(SPAN/2-45)
  c=mix([35,164,255],[49,31,237],np.clip(t*2.25,0,1))
  c=mix(c,[161,16,249],t**1.6)
  # A constant value per original plane keeps its full triangular silhouette.
  slope=n[1]*np.sign(V[T[k],1].mean())
  c*=np.clip(.86+1.5*slope-1.4*n[0],.52,1.14)
  if not up:c*=.79
  c=mix(c,[125,19,247],.64*bell(x-lead,15))
  shine=1.45*bell(x-lead,1.15)+.32*bell(x-trail,.58)
  g+=.31*shine
 elif i in [3,4,5,6]:
  rows=SPIKE if i==6 else BACK[i-3]
  h=interp(x,rows,3 if i==6 else 2);l=interp(x,rows,4 if i==6 else 3)
  f=np.clip((z-l)/np.maximum(1,h-l),0,1)
  c=mix([37,4,144],[158,29,248],f)
  c=mix(c,[206,91,255],f**5)
  tone=np.clip(.9+.27*np.sin(k*4.17)+.13*n[1],.56,1.17)
  # Pick out actual folds, with different highlights on each tilted stone.
  shine=bell(edge,.43)*(.025+.15*f**3)
  shine+=.14*f**5
  g+=.13*f+.24*shine
 elif i==7:
  r=np.hypot(y/26,(z-3)/20)
  c=mix([7,32,184],[0,177,255],bell(r-.67,.17))
  c=mix(c,[42,12,150],np.clip((470-x)/20,0,1))
  shine+=.17*bell(x-485,.46);g+=.15
 else:
  if V[T[k],0].min()<481:
   q=d/np.maximum(.01,.46*interp(x,BODY,1))
   c=mix([240,255,255],[0,161,255],q)
   c=mix(c,[0,244,255],.42*(1-abs(n[2])))
   c=mix(c,[0,106,241],np.full_like(x,.56 if abs(n[2])<.55 else .08))
   c*=.86+.13*np.cos(k*2.7)
   c=mix(c,[242,255,255],bell(z-(interp(x,BODY,2)+interp(x,BODY,3))*.5,1.3))
   return c,np.full_like(x,255)
  tone=1.02+.045*np.cos(k*2.13);r=np.hypot(y/17,(z-3)/14)
  c=mix([2,90,230],[0,244,255],1-r*.85)
  c=mix(c,[245,255,255],bell(y,4.9)*.9+bell(z-3,2)*.35)
  shine+=.42*bell(r-.95,.05);g+=1
 c=c*tone
 c=mix(c,[255,244,255],shine)
 return np.clip(c,0,255),np.clip(g+.25*shine,0,1)*255
# Longest edge horizontal. Give even narrow bevels several samples across.

charts=[]
for t in V[T]:
 j=np.argmin([np.linalg.norm(t[(i+1)%3]-t[(i+2)%3])*-1 for i in range(3)])
 a,b,c=t[(j+1)%3],t[(j+2)%3],t[j]
 u=(b-a)/np.linalg.norm(b-a);v=c-a-u*np.dot(c-a,u);v/=np.linalg.norm(v)
 charts.append(np.stack([(t-a)@u,(t-a)@v],1))
def pack(scale):
 pk=rectpack.newPacker(rotation=False,pack_algo=rectpack.MaxRectsBssf)
 for i,p in enumerate(charts):
  w,h=np.maximum([8,6],np.ceil(np.ptp(p,0)*scale)).astype(int)
  pk.add_rect(int(w+7),int(h+7),rid=i)
 pk.add_bin(N,N);pk.pack();return pk.rect_list()
for s in np.arange(1.35,.2,-.05):
 boxes=pack(s)
 if len(boxes)==len(T):break
assert len(boxes)==len(T)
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
out=B/'r03';out.mkdir(exist_ok=True)
np.savez(out/'mesh.npz',V=V/L,T=T,part=P,map=ids,names=np.array(names),uv=uv)
for n,a in dict(color=rgb,glow=glow,normal=normal,metal=metal,rough=rough).items():
 Image.fromarray(a).save(out/('skin-'+n+'.png'))
(out/'spec.json').write_text(json.dumps(dict(mounts=mounts,fit=hero_fit(),objects=objects,
 transparency=dict(CoreGlow=0,BodyShell=.35,Wings=0,CrestSpikesCollar=0),
 parts=[dict(map=int(i),mirror=False,name=str(n)) for i,n in zip(ids,names)]),indent=2))
