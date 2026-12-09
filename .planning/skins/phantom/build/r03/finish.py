from form import *
import bake as b,paint,cv2,xatlas
from PIL import Image
from scipy.ndimage import distance_transform_edt
from scipy.interpolate import LinearNDInterpolator
from scipy.spatial import cKDTree
build()
v=np.array(s.V);t=np.array(s.F);k=np.array(s.tags);q=v[t]
assert len(t)<=6000
fn=b.unit(np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0]))
b.scene=b.rtcore_scene.EmbreeScene();geom=b.TriangleMesh(b.scene,np.ascontiguousarray(q,dtype='f'))
metric=q[:,:,:2].copy();curv=np.zeros(t.shape);lines={}
study=np.load(D/'wing/wing.npz')
rot=np.array([[.72,.694],[.694,-.72]])/np.hypot(.72,.694)
for name,a,end in s.parts:
 if name.startswith(('Rail','Spirit','Eye','Spar','WingLight')):continue
 n=(end-a)//2
 if name.startswith('Lip'):continue
 for bottom in [0,1]:
  off=a+n*bottom;sel=(k==name)&(t.min(1)>=off)&(t.max(1)<off+n)
  f=t[sel]-off;p=v[off:off+n];norm,c=b.curve(p,f);curv[sel]=c[f]
  if name in curves:
   uv,_,_=b.flatten(p,f);flat=uv@rot
   axis=flat[p[:,0].argmax()]-flat[p[:,0].argmin()];axis/=np.linalg.norm(axis)
   angle=np.arctan2(axis[1],axis[0])-1.88
   turn=np.array([[np.cos(angle),-np.sin(angle)],[np.sin(angle),np.cos(angle)]])
   metric[sel]=(flat@turn)[f]
   lines[name]=shapely.union_all(shapely.polygons(p[f,:2])).boundary
  if name=='Shroud':
   # Extend the approved metric coordinates to the new frayed margin.
   st=study['T'];nv=np.sum(study['tags']=='Cloth')//4
   ok=(study['tags']=='Cloth')&((st.min(1)>=nv) if bottom else (st.max(1)<nv))
   pp=study['V'][st[ok],:2].reshape(-1,2);uv=study['cloth_uv'][ok].reshape(-1,2)
   xy=p[:,:2].copy();xy[:,1]=-abs(xy[:,1])
   delta=uv-pp@rot;interp=LinearNDInterpolator(pp,delta);d=interp(xy);bad=~np.isfinite(d[:,0])
   d[bad]=delta[cKDTree(pp).query(xy[bad])[1]]
   metric[sel]=(xy@rot+d)[f]
count=np.where(k=='WingLightL')[0][0]
A=xatlas.Atlas();A.add_mesh(v[:t[:count].max()+1].astype('f'),t[:count].astype('uint32'))
opt=xatlas.PackOptions();opt.resolution=1024;opt.padding=4;A.generate(pack_options=opt)
vm,idx,uv=A[0];assert np.array_equal(vm[idx],t[:count])
px=np.zeros((len(t),3,2));px[:count]=uv[idx]*[1016,896]+[4,124]
chunks=[]
for j in range(count):
 xy,bc=b.pixels(px[j]-.5)
 if len(xy):chunks.append((xy,bc,np.full(len(xy),j)))
xy,bc,ids=map(np.concatenate,zip(*chunks));x,y=xy.T
interp=lambda a:np.einsum('ij,ijk->ik',bc,a[ids])
p=interp(q);uv=interp(metric);X,Y,Z=p.T;U=abs(Y);N=fn[ids];names=k[ids]
c=(bc*curv[ids]).sum(1);ao=b.occlusion(p,N)
def fabric(coord):return np.vstack([b.swatch(coord[j:j+18000]) for j in range(0,len(coord),18000)])
ga=lambda x:np.exp(-x*x)
pts=shapely.points(X,Y);edge=shapely.distance(pts,perim.boundary)
wing=b.clip((U-50)/59);wing=wing*wing*(3-2*wing)*(names=='Shroud')
cloth=fabric(uv);body=fabric(p[:,:2]@np.array([[-.31,.951],[.951,.31]]));hood=(names=='Shroud')|(names=='Keel')|np.char.startswith(names,'Fold')|np.char.startswith(names,'Lip')
cloth[hood]=(body*(1-wing[:,None])+cloth*wing[:,None])[hood]
for name,line in lines.items():
 m=names==name;edge[m]=shapely.distance(pts[m],line)
rim=shapely.distance(pts,shapely.union_all([Polygon(h) for h in holes]))
edge=np.minimum(edge,rim+3)
tone=cloth.mean(1)/65
rgb=np.maximum(0,(cloth-[9,58,60])*[1.15,1.32,1.25]+[6,62,67])
wear=ga(edge/6)*b.clip(.26+.48*tone+.17*np.sin(uv[:,1]*1.7))
rgb+=wear[:,None]*[42,95,69]
rgb*=np.clip(1.12+.57*c-1.28*ao,.22,1.5)[:,None]
spill=(.48*ga(rim/11)+.17*ga(rim/30))*(.83+.17*b.clip(tone))*(1-.45*ao)*ga(np.maximum(0,-Z-4)/18)
local=b.clip((U-76)/26)
spill*=.35+.65*local
rgb*= (.85+.15*local)[:,None]
# Worn threads catch light on the exposed crests. Keep the approved outer wing tones.
contrast=np.clip(.69+.43*tone+.21*c,.54,1.47)
rgb*= (contrast*(1-local*.63)+local*.63)[:,None]
rgb+= (ga(rim/5)*(1-local)*(.4+.6*b.clip(tone)))[:,None]*[4,20,10]
rgb=rgb*(1-spill[:,None])+spill[:,None]*[42,211,83];glow=(.31+.31*local)*spill
metal=np.char.startswith(names,'Spar')|np.char.startswith(names,'Rail')
tone=b.clip(.17+.6*N[:,2]-.43*N[:,1]-.23*ao)
rgb[metal]=[6,19,23]+tone[metal,None]**2*[138,148,102];glow[metal]=0
for name in ['Spirit','Eye-1','Eye1','Rail-1','Rail1']:
 m=names==name;rgb[m],glow[m]=paint.paint(name,p[m],N[m])
mask=np.zeros((1024,1024),bool);mask[y,x]=True
near=distance_transform_edt(~mask,return_distances=False,return_indices=True)
imgs={}
for key,val in [('color',rgb),('glow',255*glow),('metal',125*metal),('rough',np.where(metal,113,174))]:
 a=np.zeros(mask.shape+val.shape[1:],np.uint8);a[y,x]=np.clip(val,0,255);imgs[key]=a[tuple(near)]
# Tangent relief from the same woven surface. Pad derivatives only within the same chart.
height=np.zeros(mask.shape);height[y,x]=cloth.mean(1)/170;h=height[tuple(near)]
dy,dx=np.gradient(cv2.GaussianBlur(h,(3,3),.65));nm=b.unit(np.stack([-dx,-dy,np.ones_like(dx)],2))
nm[y[metal],x[metal]]=[0,0,1];imgs['normal']=np.uint8(127.5*(1+nm[tuple(near)]))
src={key:np.asarray(Image.open(D.parent/'r01'/('skin-'+key+'.png')))[::-1] for key in imgs}
rect=[]
for name in ['WingLightL','WingLightR']:
 assert np.allclose(q[k==name],w.old['V'][w.old['T'][w.old['tags']==name]])
 for j,a in zip(np.where(k==name)[0],w.old['uv'][w.old['tags']==name]*1024):
  lo=np.maximum(0,np.floor(a.min(0)).astype(int)-3);hi=np.minimum(1024,np.ceil(a.max(0)).astype(int)+3)
  rect.append((*(hi-lo),j,a,lo,hi))
xx=yy=row=0
for width,height,j,a,lo,hi in sorted(rect,key=lambda r:-r[1]):
 if xx+width>1024:yy+=row+1;xx=row=0
 assert yy+height<120
 px[j]=a-lo+[xx,yy]
 for key,img in src.items():imgs[key][yy:yy+height,xx:xx+width]=img[lo[1]:hi[1],lo[0]:hi[0]]
 xx+=width+1;row=max(row,height)
for key,img in imgs.items():Image.fromarray(img[::-1]).save(D/('skin-'+key+'.png'))
np.savez_compressed(D/'mesh.npz',V=v,T=t,uv=px/1024,tags=k)
print('Baked',len(x),'samples')
