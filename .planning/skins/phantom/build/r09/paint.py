"""Paint the new islands in the unused strip of the original atlas."""
from pathlib import Path
import numpy as np,json,cv2
from PIL import Image
from scipy.ndimage import map_coordinates,distance_transform_edt
D=Path(__file__).resolve().parent;old=D.parent/'r04'
m=np.load(old/'mesh.npz');mesh=np.load(D/'mesh.npz')
fold=json.loads((D.parent/'r08/folds.json').read_text())
imgs={k:np.array(Image.open(old/('skin-'+k+'.png')))[::-1].copy() for k in ['color','glow','normal','metal','rough']}
tile=cv2.GaussianBlur(np.asarray(Image.open(D.parent/'r03/wing/cloth-tile.png'),np.float32),(0,0),1.9)
clip=lambda a:np.clip(a,0,1)
ga=lambda a:np.exp(-a*a)
def mix(a,b,f):return np.asarray(a)+(np.asarray(b)-a)*clip(f)[:,:,None]
def curve(x,name):return [np.interp(x,fold['x'],a) for a in np.array(fold[name]).T]
def original(x,y,key,top=False):
 # Sample the original top (or bottom for the keel) to carry its paint across the join.
 sel=m['tags']==key;v=m['V'][m['T'][sel]];uv=m['uv'][sel]
 z=np.full(x.shape,-1e6);coords=np.zeros((*x.shape,2))
 for p,t in zip(v,uv):
  a=p[:,:2]
  if a[:,0].max()<153 or a[:,0].min()>225:continue
  mat=a[1:]-a[0]
  if abs(np.linalg.det(mat))<1e-7:continue
  ok=(x>=a[:,0].min())&(x<=a[:,0].max())&(y>=a[:,1].min())&(y<=a[:,1].max())
  if not ok.any():continue
  w=(np.c_[x[ok],y[ok]]-a[0])@np.linalg.inv(mat);w=np.c_[1-w.sum(1),w]
  h=(w@p[:,2])*(1 if key=='Shroud' or top else -1);good=(w.min(1)>=-1e-6)&(h>z[ok])
  idx=tuple(q[good] for q in np.where(ok));z[idx]=h[good];coords[idx]=w[good]@t*1024-.5
 near=distance_transform_edt(z<-1e5,return_distances=False,return_indices=True)
 c=coords[tuple(near)].transpose(2,0,1)[::-1]
 return np.stack([map_coordinates(imgs['color'][:,:,i],c,order=1) for i in range(3)],2),map_coordinates(imgs['glow'],c,order=1)/255
def write(l,r,rgb,g,h):
 dy,dx=np.gradient(cv2.GaussianBlur(h,(0,0),1.3));n=np.stack([-dx,-dy,np.ones_like(dx)],2);n/=np.linalg.norm(n,axis=2)[:,:,None]
 for k,val in [('color',rgb),('glow',g*255),('normal',127.5*(1+n)),('rough',185),('metal',0)]:
  imgs[k][52:120,l:r]=np.clip(val,0,255).astype('uint8')
for l,r,ox,sx,oy,sy,kind in [(0,217,5,1.09,59,.93,'roof'),(217,433,222,1.09,59,.93,'roof'),(433,639,440,.91,59,.78,'keel'),(639,940,645,1.33,77,1.37,'band'),(940,1024,945,1.35,76,1,'light')]:
 j,i=np.mgrid[52:120,l:r];x=(i+.5-ox)/sx;y=(j+.5-oy)/sy
 u,h=curve(x,'upper');v,g=curve(x,'lower');w,b=curve(x,'hem')
 if kind=='light':
  x=x+114;u,h=curve(x,'upper');v,g=curve(x,'lower')
  mid=(h+g)*.5-2.4
  core=ga((x-141)/16)*ga((y-mid)/3.4)
  write(l,r,mix([31,225,43],[193,255,156],core*1.18),.43+.48*core,x*0);continue
 if kind=='keel':y=(j+.5-np.where(j>=86,90,56))/.35
 # Follow the long warp threads and fan them out from the tip.
 a=np.maximum(0,x);q=(y if kind!='band' else y-b)*135/(a+25)
 tx=(-.31*x+.951*q*2.1)/610;ty=(.951*x+.31*q*2.1)/610
 cloth=cv2.remap(tile,(tx*len(tile)).astype('f'),(ty*len(tile)).astype('f'),cv2.INTER_LINEAR,borderMode=cv2.BORDER_WRAP)
 fibre=cloth.mean(2)/65-.77
 foldlight=.115*np.sin(.64*q+.007*x)+.07*np.sin(1.33*q+.011*x)+.04*np.cos(2.31*q)
 near=ga((x-140)/21)
 if kind=='roof':
  d=u-y;value=.39+.93*fibre+foldlight+.30*ga(y/1.55)+.21*ga((d-2.6)/1.7)-.23*ga(d/1.3)
  value-=.15*ga((d-7)/3)
  spill=.29*near*ga(d/4.6)
 elif kind=='band':
  d=g-y;value=.36+.85*fibre+foldlight-.36*ga(d/4.4)+.29*ga((y-b)/1.9)
  value+=.13*ga((d-5)/2.6)-.15*ga((y-b-4)/2)
  # Follow the turned fabric at the inner pinch and both outer creases.
  for start,end,z0,z1 in [(97,114,1,12),(159,177,4,14),(168,188,1,10)]:
   t=clip((x-start)/(end-start));offset=y-(z0+(z1-z0)*t+.85*np.sin(np.pi*t))
   value+=np.sin(np.pi*t)*(.26*ga((offset-1.2)/1.3)-.32*ga((offset+1)/1.5))
  spill=.31*near*ga(d/4.1)
 else:
  value=.31+.9*fibre+foldlight-.32*ga((y-w+2)/3)+.26*ga((y-w-2)/1.6)
  spill=.045*near*ga((y-w)/6)
 rgb=mix([2,17,24],[9,92,98],value*1.65)
 rgb=mix(rgb,[96,210,176],(value-.49)*2.15)
 rgb=mix(rgb,[42,224,73],spill);glow=.43*spill
 if kind in ('roof','keel'):
  src,em=original(x,(-y if l==217 else y),'Shroud' if kind=='roof' else 'Keel')
  if kind=='keel':
   top,te=original(x,y,'Keel',True);src=np.where((j>=86)[:,:,None],top,src);em=np.where(j>=86,te,em)
  f=clip((x-157)/24);f=f*f*(3-2*f);rgb=mix(rgb,src,f);glow+=f*(em-glow)
 if kind=='band':
  f=clip((x-179)/26);rgb=mix(rgb,[6,55,60],f)
 write(l,r,rgb,glow,value*.75)
for k,img in imgs.items():Image.fromarray(img[::-1]).save(D/('skin-'+k+'.png'))
