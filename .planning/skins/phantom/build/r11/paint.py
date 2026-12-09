"""Paint the new islands in the unused strip of the original atlas."""
from pathlib import Path
import numpy as np,json,cv2
from PIL import Image
from scipy.ndimage import map_coordinates,distance_transform_edt
D=Path(__file__).resolve().parent;old=D.parent/'r04'
m=np.load(old/'mesh.npz');mesh=np.load(D/'mesh.npz')
fold=json.loads((D.parent/'r08/folds.json').read_text())
imgs={k:np.array(Image.open(old/('skin-'+k+'.png')))[::-1].copy() for k in ['color','glow','normal','metal','rough']}
# Same tile, filtering, orientation and physical scale as the existing hood.
raw=np.asarray(Image.open(D.parent/'r03/wing/cloth-tile.png'),np.float32)
soft=cv2.GaussianBlur(raw,(0,0),1.7)
strokes=sum(np.roll(soft,(j,round(-.31*j)),axis=(0,1)) for j in range(-12,13))/25
tile=strokes+1.28*(strokes-cv2.GaussianBlur(raw,(0,0),18))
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

from embreex import rtcore_scene
from embreex.mesh_construction import TriangleMesh
def unit(a):return a/np.maximum(1e-12,np.linalg.norm(a,axis=1,keepdims=True))
def occlusion(p,n):
 # Cosine-weighted hemisphere, smooth falloff to 42 units. Full scene includes the metal and light.
 a=unit(np.cross(n,np.where((abs(n[:,2])<.8)[:,None],[0,0,1],[0,1,0])));b=np.cross(n,a)
 occ=np.zeros(len(p));count=80
 origins=np.ascontiguousarray(p+.06*n,dtype='f')
 for k in range(count):
  r=np.sqrt((k+.5)/count);angle=k*2.399963
  vec=n*np.sqrt(1-r*r)+r*(a*np.cos(angle)+b*np.sin(angle))
  hit=scene.run(origins,np.ascontiguousarray(vec,dtype='f'),query='DISTANCE')
  occ+=clip(1-hit/42)**2
 return occ/count

v,t,u,k=[mesh[a] for a in ['V','T','uv','tags']]
q=v[t];uv=u*1024
scene=rtcore_scene.EmbreeScene();geom=TriangleMesh(scene,np.ascontiguousarray(q,dtype='f'))
n=unit(np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0]))
edges={};bend=np.zeros(t.shape);alt=bend.copy()
for i in np.where(uv[:,:,1].max(1)<121)[0]:
 for j in range(3):
  a,b,c=np.roll(t[i],-j);e=tuple(sorted((b,c)))
  alt[i,j]=np.linalg.norm(np.cross(v[a]-v[b],v[c]-v[b]))/np.linalg.norm(v[c]-v[b])
  if e in edges:
   h,l=edges[e];ang=np.arccos(np.clip(n[i]@n[h],-1,1))
   bend[i,j]=bend[h,l]=np.sign((v[b]-v[a])@n[h])*min(1,ang/1.3)
  edges[e]=i,j
S=3;shape=(68*S,1024*S);ids=np.full(shape,-1);wt=np.zeros((*shape,3));depth=np.full(shape,-1e6)
for i in np.where(uv[:,:,1].max(1)<121)[0]:
 if k[i].startswith('Eye') or (uv[i,:,1].min()==111 and uv[i,:,0].min() in [10,650]):continue
 a=(uv[i]-[0,52])*S-.5
 x,y=np.ceil(a.min(0)).astype(int);X,Y=np.floor(a.max(0)).astype(int)
 j,h=np.mgrid[y:Y+1,x:X+1];w=(np.c_[h.ravel(),j.ravel()]-a[0])@np.linalg.inv(a[1:]-a[0]);w=np.c_[1-w.sum(1),w]
 p=w@q[i];z=abs(p[:,1]) if k[i].startswith('Nose') else p[:,2]*(-1 if k[i]=='Keel' and n[i,2]<0 else 1)
 j=j.ravel();h=h.ravel();ok=(w.min(1)>=-1e-6)&(z>depth[j,h]);ix=j[ok],h[ok]
 ids[ix]=i;wt[ix]=w[ok];depth[ix]=z[ok]
mask=ids>=0;i=ids[mask];w=wt[mask];p=np.einsum('ij,ijk->ik',w,q[i]);x,y,z=p.T
ao=occlusion(p,n[i]);cur=(ga(w*alt[i]/1.65)*bend[i]).sum(1).clip(-1,1)
# Soft overhead visibility catches the shadow cast by the rolled cloth.
lit=np.zeros(len(p));orig=np.ascontiguousarray(p+.045*n[i],dtype='f')
for j in range(36):
 a=j*2.399963;r=.20*np.sqrt((j+.5)/36)
 d=unit(np.c_[x*0-.13+r*np.cos(a),np.sign(y)*(-.29+r*np.sin(a)),np.ones_like(x)])
 hit=scene.run(orig,np.ascontiguousarray(d,dtype='f'),query='DISTANCE')
 lit+=clip((n[i]*d).sum(1))*(1-clip(1-hit/55)**2)/36
coord=p[:,:2]@np.array([[-.31,.951],[.951,.31]])*len(tile)/(256*3.45)
cloth=map_coordinates(tile.mean(2),coord.T[::-1],mode='grid-wrap',order=1)/65
band=np.char.startswith(k[i],'Nose')
keel=k[i]=='Keel'
base=np.where(band,.29,np.where(keel,.64,.38))
tone=clip((base+.65*lit+.13*cur)*(1-ao)**np.where(keel,1.1,2.35))
tone=np.where(band,tone*(.78+.22*clip(lit*4)),tone)
# The rolled lower lip catches the spirit light. Measure from the actual lip polyline.
lip=np.unique(q[(k=='NoseFold1')].reshape(-1,3),axis=0)
lip=np.array([a for a in lip if 115<=a[0]<=165 and abs(a[2]-curve(a[0],'lower')[1])<.001])
dist=np.full(len(p),1000.)
pp=np.c_[x,abs(y),z]
for a,b in zip(lip,lip[1:]):
 e=b-a;rel=pp-a;dist=np.minimum(dist,np.linalg.norm(rel-clip(rel@e/(e@e))[:,None]*e,axis=1))
catch=band*ga((x-141)/21)*ga(dist/2.25)
# Short upward rays measure shelter directly beneath the overlapping hem.
shelter=np.zeros(len(p))
for angle in np.linspace(-.65,.65,19):
 ray=unit(np.c_[x*0,np.sign(y)*angle,np.ones_like(x)])
 hit=scene.run(orig,np.ascontiguousarray(ray,dtype='f'),query='DISTANCE')
 shelter+=clip(1-hit/10)/19
tone=clip((tone+.33*catch)*(1-.84*shelter*keel))
# Modulate the hood palette by actual shelter. Keep weave visible in half light.
light=clip(.46+.24*lit+1.45*(cloth-.80)+.21*cur-.69*ao)
a=clip(light*1.48)[:,None]
fabric=[5,29,37]+a*np.array([4,70,69])
fabric+=(clip((light-.53)/.47)**1.45)[:,None]*([110,224,185]-fabric)
shade=clip((tone-.025)/.76)**.79
rgb=np.array([2,7,10])+shade[:,None]*(fabric*1.12-[2,7,10])
# Let exposed cloth above the long hem catch more fill. Occluded valleys stay dark.
hem=curve(x,'hem')[1]
exposure=band*clip((z-hem)/8)*(1-ao)**3*clip(1+cur)*(.42+.48*ga(dist/14))
rgb+=exposure[:,None]*[11,43,40]+catch[:,None]*[5,14,10]
# Roll off the brightest fabric strokes, especially on the narrow underside.
peak=np.where(keel,120.,162.)
over=np.maximum(0,rgb[:,1]-peak)
rgb*=((rgb[:,1]-.64*over)/np.maximum(1,rgb[:,1]))[:,None]
band=np.char.startswith(k[i],'Nose');d=curve(x,'lower')[1]-z
spill=.82*band*ga((x-141)/20)*ga(dist/1.32)
rgb+=spill[:,None]*([81,246,105]-rgb)
field=np.zeros((*shape,7));field[mask]=np.c_[rgb,.25*spill,ao,cur,light*.65]
for l,r in [(0,217),(217,433),(433,639),(639,940)]:
 sl=np.s_[:,l*S:r*S];near=distance_transform_edt(~mask[sl],return_distances=False,return_indices=True)
 field[sl]=field[sl][tuple(near)]
# Filter along the narrow, tapering front where subpixel shadow samples alias.
patch=field[:,640*S:760*S].copy()
soft=cv2.GaussianBlur(patch,(0,0),4*S,sigmaY=.85*S)
a=clip((104-np.arange(120*S)/S)/32)[None,:,None]
field[:,640*S:760*S]=patch+a*(soft-patch)
f=field.reshape(68,S,1024,S,7).mean((1,3));rgb=f[:,:,:3];glow=f[:,:,3]
for name,h in [('occlusion',1-f[:,:,4]),('curvature',.5+.5*f[:,:,5])]:
 Image.fromarray(np.uint8(255*clip(h[::-1,:940]))).save(D/(name+'.png'))
for l,r,ox in [(0,217,5),(217,433,222),(433,639,440)]:
 j,h=np.mgrid[52:120,l:r];roof=l!=433
 x=(h+.5-ox)/(1.09 if roof else .91);y=(j+.5-59)/.93*(-1 if l else 1) if roof else (j+.5-np.where(j>=86,90,56))/.35
 src,em=original(x,y,'Shroud' if roof else 'Keel')
 if not roof:
  top,te=original(x,y,'Keel',True);src=np.where((j>=86)[:,:,None],top,src);em=np.where(j>=86,te,em)
 a=clip((x-166)/24);a=a*a*(3-2*a);rgb[:,l:r]=mix(rgb[:,l:r],src,a)
 a=clip((x-175)/17);a=a*a*(3-2*a);glow[:,l:r]+=a*(em-glow[:,l:r])
for l in [10,650]:rgb[55:,l-4:l+9]=[3,11,14];glow[55:,l-4:l+9]=0
j,h=np.mgrid[52:120,940:1024];x=114+(h+.5-945)/1.35;z=j+.5-76
core=ga((x-141)/16)*ga((z-(curve(x,'upper')[1]+curve(x,'lower')[1])/2+2.4)/3.4)
rgb[:,940:]=mix([31,225,43],[193,255,156],core*1.18);glow[:,940:]=.43+.48*core
dy,dx=np.gradient(cv2.GaussianBlur(f[:,:,6],(0,0),2.6))
nm=np.stack([-dx,-dy,np.ones_like(dx)],2);nm/=np.linalg.norm(nm,axis=2,keepdims=True)
normal=127.5*(1+nm);normal[:,940:]=[128,128,255]
for key,val in [('color',rgb),('glow',255*glow),('metal',0),('rough',185),('normal',normal)]:
 imgs[key][52:120]=np.uint8(np.clip(val,0,255))
 Image.fromarray(imgs[key][::-1]).save(D/('skin-'+key+'.png'))
