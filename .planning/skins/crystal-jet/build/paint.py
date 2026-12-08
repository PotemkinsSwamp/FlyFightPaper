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
 # Deterministic differences between crystal planes. Never paint a black seam.
 tone=.88+.21*np.sin(k*4.17)+.14*np.cos(k*2.13)
 shine=bell(edge,.37)*(.035 if up else .012)
 g=np.zeros_like(x)+.055
 if i==1:
  w=np.maximum(.01,interp(x,BODY,1));q=d/w
  c=mix([41,16,178],[98,30,250],q)
  if up:
   c=mix(c,[21,52,206],bell(q-.48,.32))
   c=mix(c,[176,46,251],bell(q,.32)*np.clip((x-108)/78,0,1))
   # Light travels down the spear and then underneath both shoulders.
   centre=np.interp(x,[0,130,176,205,260,390,482],[0,0,8,18,32,34,24])
   # A continuous plane of light crosses the sloping facets without
   # bending at each change in hull width. Blend it into the nose line.
   plane=(.562*(d-18)-.061*(x-205)-.939*(z-27.5))/1.18
   blend=np.clip((x-178)/30,0,1)
   dist=(1-blend)*(d-centre)+blend*plane
   flare=bell(x-205,44)
   width=np.interp(x,[0,130,205,315,482],[.4,7,23,14,5])
   aura=bell(dist,width)*np.interp(x,[0,215,330,482],[1,1,.84,.58])
   c=mix(c,[5,158,255],aura)
   c=mix(c,[10,250,255],bell(dist,width*.46)*(.82+.18*flare)*np.interp(x,[0,210,340,482],[1,1,.68,.26]))
   beam=bell(dist,.66+.52*flare)*np.interp(x,[0,210,320,482],[1,1,.76,.38])+bell(x-205,5)*bell(dist,17)*.8
   c=mix(c,[252,255,255],beam+flare**5*bell(dist,7)*.55)
   g+=.17*aura+.52*beam+.18*flare*aura
   shine+=.53*bell(q-1,.014)+.23*bell(q,.018)
  else:
   c=mix([25,11,136],[70,26,204],q)
   c=mix(c,[0,185,255],bell(q-.63,.2)*bell(x-184,60))
   c=mix(c,[107,40,245],bell(q,.43))
   shine+=.4*bell(q-1,.02)
 elif i==2:
  t=np.clip((d-40)/201,0,1)
  lead=196+(d-36)*237/(SPAN/2-36)
  trail=386+(d-45)*47/(SPAN/2-45)
  chord=np.clip((x-lead)/np.maximum(trail-lead,.1),0,1)
  c=mix([17,36,206],[145,22,250],t**1.5)
  c=mix(c,[49,10,170],chord*.73)
  c=mix(c,[128,32,250],np.clip((chord-.62)*3,0,1)*.85)
  inner=bell((x-lead)-.16*(d-40),32+20*t)*bell(d-42,83)
  c=mix(c,[10,185,255],inner)
  c=mix(c,[12,252,255],bell(x-210,43)*bell(d-48,36))
  c=mix(c,[141,24,252],bell(x-lead,18)*t**.6*.94)
  c=mix(c,[155,26,252],bell(x-trail,11)*.72)
  if not up:c*=.79
  shine=.92*bell(x-lead,1.4)+.58*bell(x-trail,.95)+.32*bell(z-1,.6)
  g+=.25*inner+.3*shine
 elif i in [3,4,5,6]:
  rows=SPIKE if i==6 else BACK[i-3]
  if i==6:
   w=np.maximum(1,interp(x,rows,2));q=(d-interp(x,rows,1))/w
   h=interp(x,rows,3);l=interp(x,rows,4)
  else:
   w=np.maximum(1,interp(x,rows,1));q=y/w
   h=interp(x,rows,2);l=interp(x,rows,3)
  f=np.clip((z-l)/np.maximum(1,h-l),0,1)
  c=mix([41,4,158],[142,24,245],f)
  c=mix(c,[224,113,255],f**4)
  c=mix(c,[82,8,201],np.clip(q*.45+.15,0,1))
  shine+=.35*bell(q,.033)*f+.16*bell(abs(q)-.62,.033)*f
  shine+=bell(edge,.36)*np.clip((n[2]-.58)*1.7,0,1)*.10
  ridge=rows[1][0]+abs(q)*16
  shine+=.80*bell(x-ridge,1.18)*f
  c=mix(c,[238,139,255],bell(x-ridge,9)*f*.64)
  c=mix(c,[48,3,166],bell(x-ridge-23,15)*.55)
  c=mix(c,[65,4,166],.42*(1-f)+.23*bell(q-.42,.22))
  c=mix(c,[251,174,255],bell(x-rows[1][0],19)*f**3*.88)
  g+=.13*f+.25*shine
 elif i==7:
  r=np.hypot(y/26,(z-3)/20)
  c=mix([7,32,184],[0,177,255],bell(r-.67,.17))
  c=mix(c,[42,12,150],np.clip((470-x)/20,0,1))
  shine+=.17*bell(x-485,.46);g+=.15
 else:
  tone=1.02+.045*np.cos(k*2.13);r=np.hypot(y/17,(z-3)/14)
  c=mix([2,90,230],[0,244,255],1-r*.85)
  c=mix(c,[245,255,255],bell(y,4.9)*.9+bell(z-3,2)*.35)
  shine+=.42*bell(r-.95,.05);g+=.88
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
groups=dict(core=[1],wings=[1,2],ridge=[1,3,4,5],spikes=[1,6],outlet=[1,7,8])
for name in (groups if 'parts' in sys.argv else ['r01']):
 out=B/name;out.mkdir(exist_ok=True)
 keep=np.isin(ids,groups.get(name,ids));f=keep[P];v,inv=np.unique(T[f],return_inverse=True)
 np.savez(out/'mesh.npz',V=V[v]/L,T=inv.reshape(-1,3),part=keep.cumsum()[P[f]]-1,map=ids[keep],names=np.array(names)[keep],uv=uv[f])
 for n,a in dict(color=rgb,glow=glow,normal=normal,metal=metal,rough=rough).items():Image.fromarray(a).save(out/('skin-'+n+'.png'))
 (out/'spec.json').write_text(json.dumps(dict(mounts=mounts if name=='r01' else [],fit=hero_fit(),parts=[dict(map=int(i),mirror=False,name=str(n)) for i,n in zip(ids[keep],np.array(names)[keep])]),indent=2))
