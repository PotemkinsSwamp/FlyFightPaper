from nose import *
clip=lambda a:np.clip(a,0,1)
ga=lambda a:np.exp(-a*a)
def mix(a,b,f):return np.asarray(a)+(np.asarray(b)-a)*clip(f)[...,None]
imgs={k:np.array(Image.open(old/('skin-'+k+'.png')))[::-1].copy() for k in ['color','glow','metal','rough','normal']}
def write(l,r,b,t,rgb,g):
 for k,val in [('color',rgb),('glow',255*g),('metal',0),('rough',188),('normal',[128,128,255])]:
  imgs[k][b:t,l:r]=np.uint8(np.clip(val,0,255))
def grid(l,r,b,t):
 y,x=np.mgrid[b:t,l:r];return x+.5,y+.5
def dist(x,y,line):return shapely.distance(shapely.points(x,y),LineString(line))
brow=[(55,0),(86,10),(107,17.6),*rim[:6],(174,26)]
cheek=[(14,0),(67,15),(101,21.9),*rim[10:5:-1],(176,39)]
for l,r,ox,sc in [(0,259,5,1.29),(259,517,264,1.29),(517,637,522,.57)]:
 x,y=grid(l,r,55,120);x=(x-ox)/sc;y-=59
 a=dist(x,y,brow);c=dist(x,y,cheek);d=dist(x,y,eye.tolist()+[eye[0]])
 # Long creases fan from the tip, narrowing as they meet it.
 h=128*y/(np.maximum(0,x)+17)
 f=.33+.065*np.sin(.65*h+.014*x)+.034*np.sin(1.46*h+.025*x)+.022*np.sin(2.25*h-.021*x)
 for centre,width,amount in [(3,.7,.32),(8,1.1,-.14),(12,.6,.29),(17,.8,-.14),(27,.7,.23),(33,.8,.16)]:
  f+=.58*amount*ga((h-centre)/width)
 f+=.18*(y<np.interp(x,[0,55,107,145,174],[0,0,17.6,21,26]))-.11*(y>np.interp(x,[14,101,148,176],[0,22,34,39]))
 f+=.32*ga(y/1.5)+.28*ga(a/1.8)+.24*ga(c/1.6)-.17*ga((a-4)/2)
 rgb=mix([3,25,34],[14,111,110],f*1.4)
 rgb=mix(rgb,[110,208,170],(f-.55)*1.85)
 rgb=mix(rgb,[2,14,20],.85*ga(d/6))
 lower=clip((y-24-.17*(x-125))/4)
 g=ga(d/6.4)*(.04+.77*lower)*ga((x-142)/20)
 rgb=mix(rgb,[42,212,78],g)
 if l==517:rgb*=.68;g*=0
 else:
  # Match the original cloth at the actual join, independently on each cheek.
  from scipy.ndimage import map_coordinates
  from scipy.spatial import cKDTree
  sample=np.zeros_like(rgb);em=np.zeros_like(g);valid=np.zeros(x.shape,bool)
  for tri,tex in zip(T[K=='Shroud'],U[K=='Shroud']):
   q=V[tri,:2]
   if tri.max()>=1136 or q[:,0].max()<154:continue
   q=q*[1,1 if l==0 else -1]
   if q[:,1].max()<0:continue
   mat=q[1:]-q[0]
   if abs(np.linalg.det(mat))<1e-7:continue
   sel=(x>=q[:,0].min())&(x<=q[:,0].max())&(y>=q[:,1].min())&(y<=q[:,1].max())
   if not sel.any():continue
   w=(np.c_[x[sel],y[sel]]-q[0])@np.linalg.inv(mat);w=np.c_[1-w.sum(1),w]
   ok=w.min(1)>=-1e-6;idx=tuple(z[ok] for z in np.where(sel));coord=(w[ok]@tex*1024-.5).T[::-1]
   sample[idx]=np.stack([map_coordinates(imgs['color'][:,:,j],coord,order=1) for j in range(3)],1)
   em[idx]=map_coordinates(imgs['glow'],coord,order=1)/255;valid[idx]=True
  from scipy.ndimage import distance_transform_edt
  near=tuple(distance_transform_edt(~valid,return_distances=False,return_indices=True))
  blend=clip((x-154)/26);blend=blend**2*(3-2*blend)
  rgb=mix(rgb,sample[near],blend);g=g*(1-blend)+em[near]/.42*blend
 write(l,r,55,120,rgb,g*.42)
write(637,649,55,120,[2,13,18],0)
x,y=grid(649,844,55,109);x=(x-652)/3.45+114;y=(y-59)/3.1+18
d=dist(x,y,eye.tolist()+[eye[0]])
lower=clip((y-24-.17*(x-125))/4)
g=ga(d/3.8)*ga((x-144)/19)*(.07+.84*lower)
write(649,844,55,109,mix([1,10,15],[38,197,65],g),g*.4)
x,y=grid(649,844,109,120);u=(x-655)/16;t=clip((y-112)/5)
g=.75*ga((u-7.7)/1.35)*(.6+.4*t)
write(649,844,109,120,mix([2,14,20],[47,210,70],g),g*.42)
x,y=grid(844,1024,55,120);x=(x-850)/4.65+122;y=(y-59)/4+21
browY=np.interp(x,eye[:5,0],eye[:5,1])
shade=clip((y-browY+.2)/1.65)
core=ga((x-142)/16)*shade
rgb=mix([7,74,32],[65,255,65],shade)
rgb=mix(rgb,[220,255,194],core*1.25)
write(844,1024,55,120,rgb,.09+.85*core)
# The two triangles straddling the centre fold use a continuous signed patch.
for img in imgs.values():img[51:59,:258]=img[59:67,:258][::-1]
for k,img in imgs.items():Image.fromarray(img[::-1]).save(D/('skin-'+k+'.png'))
