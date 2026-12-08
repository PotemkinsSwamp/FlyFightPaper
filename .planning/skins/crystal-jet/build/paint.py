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
 tone=1.;shine=np.zeros_like(x);g=shine+.04;alpha=g*0+255
 if i==1:
  q=d/np.maximum(.01,interp(x,BODY,1))
  c=mix([25,12,161],[64,18,219],q)
  c=mix(c,[3,92,255],(q>.46)*.62)
  c=mix(c,[117,23,243],(q>.84)*.77)
  # A clear axial window reveals the independent blue prism.
  alpha=108+78*np.clip(q,0,1)-54*((q>.46)&(q<.84))
  shine=.55*bell(q-1,.017)+.38*bell(y,.55)*(x<188)
  aft=np.clip((x-215)/115,0,1)
  alpha+=aft*(231-alpha)
  c=mix(c,[21,5,128],aft*.61)
  if not up:alpha+=np.minimum(30,255-alpha)
 elif i==9:
  q=d/np.maximum(.01,.43*interp(x,BODY,1))
  c=mix([5,243,255],[0,55,255],q**.65)
  c=mix(c,[225,255,255],bell(q,.12)*(.48+.5*bell(x-200,30)))
  # A bright seam on the internal prism is visible through the side wall.
  h=interp(x,BODY,2);l=interp(x,BODY,3)
  dz=z-(h+l)*.5;flare=bell(x-206,35)
  c=mix(c,[0,242,255],bell(dz,1.8+6*flare))
  c=mix(c,[246,255,255],bell(dz,.67+1.25*flare)+.85*flare**5*bell(dz,9))
  g+=.95
 elif i==2:
  # Long rays diverge from a common point. Hard boundaries separate cut planes.
  u=(d-43)/np.maximum(1,x-201)
  cuts=[-.1,.084,.194,.34,.52,.68,.79,.836,2]
  j=np.clip(np.searchsorted(cuts,u)-1,0,len(cuts)-2)
  t=(u-np.take(cuts,j))/(np.take(cuts,j+1)-np.take(cuts,j))
  base=np.array([[21,7,122],[31,7,178],[20,15,205],[21,43,237],[52,17,232],[97,18,241],[153,31,251],[78,11,234]])
  c=base[j]*(.75+.35*np.clip(t,0,1)[:,None])
  c=mix(c,[0,145,255],np.clip((333-x)/127,0,1)*.84)
  lead=196+(d-36)*237/(SPAN/2-36)
  trail=386+(d-45)*47/(SPAN/2-45)
  bevel=364+(d-46)*69/(SPAN/2-46)
  c=mix(c,[66,4,170],(x>bevel)*.84)
  c=mix(c,[162,20,253],np.clip(1-(trail-x)/6,0,1))
  c=mix(c,[174,43,254],np.clip(1-(x-lead)/9,0,1)*.78)
  shine=.95*bell(x-lead,2.1)+.67*bell(x-trail,.94)+.24*bell(x-bevel,.55)
  alpha[:]=240
  if not up:c*=.8
 elif i in [3,4,5,6]:
  spike=i==6;rows=SPIKE if spike else BACK[i-3]
  centre=interp(x,rows,1) if spike else 0
  q=(d-centre) if spike else y
  h=interp(x,rows,3 if spike else 2);l=interp(x,rows,4 if spike else 3)
  f=np.clip((z-l)/np.maximum(1,h-l),0,1)
  # The upper arris and the two shoulders form a sharp chevron.
  ridge=rows[1][0]+(np.where(q>0,.69,.5)*q if spike else abs(q)*24/rows[1][1])
  back=x-ridge
  c=mix([43,3,152],[146,24,245],f)
  c=mix(c,[42,4,160],(q>0)*.32)
  c=mix(c,[26,3,133],(back<0)*.66)
  c=mix(c,[236,124,255],np.clip(1-abs(back)/17,0,1)*(.45+.52*f))
  c=mix(c,[197,67,252],((back>0)&(abs(q)<.085*back))*f*.74)
  if i==5:
   c=mix(c,[239,117,255],np.clip((x-347)/84,0,1)*f**2)
   wedge=abs(q)-np.maximum(0,448-x)*.225
   c=mix(c,[53,5,167],(wedge>0)*.71)
   shine+=.48*bell(wedge,.64)*(x<448)
  if not up:c*=.56
  shine+=.72*bell(back,1.05)*f+.49*bell(q,.68)*f+.12*bell(edge,.35)
  alpha[:]=224;g+=.09*f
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
 return alpha,np.clip(c,0,255),np.clip(g+.25*shine,0,1)*255
# Longest edge horizontal. Give even narrow bevels several samples across.
opacity=np.full_like(glow,255)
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
 alpha,col,g=shade(ids[P[k]],b@t,n,k,(b*heights).min(1))
 sl=np.s_[y0:y0+h,x0:x0+w];opacity[sl]=alpha.reshape(h,w);rgb[sl]=col.reshape(h,w,3);glow[sl]=g.reshape(h,w)
 rough[sl]=38 if ids[P[k]] in [3,4,5,6] else 78
 metal[sl]=0 # dielectric gemstone throughout
groups=dict(core=[1],wings=[1,2],ridge=[1,3,4,5],spikes=[1,6],outlet=[1,7,8])
for name in (groups if 'parts' in sys.argv else ['r02']):
 out=B/'r02'/name if name in groups else B/name;out.mkdir(parents=True,exist_ok=True)
 keep=np.isin(ids,list(groups.get(name,ids))+[9]);f=keep[P];v,inv=np.unique(T[f],return_inverse=True)
 np.savez(out/'mesh.npz',V=V[v]/L,T=inv.reshape(-1,3),part=keep.cumsum()[P[f]]-1,map=ids[keep],names=np.array(names)[keep],uv=uv[f])
 for n,a in dict(color=np.dstack((rgb,opacity)),glow=glow,normal=normal,metal=metal,rough=rough).items():Image.fromarray(a).save(out/('skin-'+n+'.png'))
 (out/'spec.json').write_text(json.dumps(dict(mounts=mounts if name=='r02' else [],fit=hero_fit(),parts=[dict(map=int(i),mirror=False,name=str(n)) for i,n in zip(ids[keep],np.array(names)[keep])]),indent=2))
