"""Bake the wing from a single metric cloth mapping. Run with Python."""
from wing import *
import cv2,xatlas,shapely
from PIL import Image
from scipy.sparse import csr_matrix
from scipy.sparse.linalg import splu
from scipy.ndimage import distance_transform_edt
from embreex import rtcore_scene
from embreex.mesh_construction import TriangleMesh
unit=lambda a:a/np.maximum(1e-12,np.linalg.norm(a,axis=-1,keepdims=True))
clip=lambda x:np.clip(x,0,1)
def periodic(a):
 # Crossfade the overlapping ends in texture space. Adjacent tiles share the same transition.
 for axis in (0,1):
  a=np.moveaxis(a,axis,0);k=len(a)//7
  t=.5-.5*np.cos(np.linspace(0,np.pi,k)[:,None,None])
  a=np.concatenate([a[-k:]*(1-t)+a[:k]*t,a[k:-k]])
  a=np.moveaxis(a,0,axis)
 return np.uint8(a)
tile=periodic(np.asarray(Image.open(D/'source.png').convert('RGB'),float))
Image.fromarray(tile).save(D/'cloth-tile.png')
def flatten(v,t):
 # Minimize edge strain with rigid local rotations. Each local triangle is measured in model units.
 q=v[t];e=q[:,1]-q[:,0];f=q[:,2]-q[:,0];h=unit(e);n=unit(np.cross(e,f));b=np.cross(n,h)
 ref=np.zeros((len(t),3,2));ref[:,1,0]=np.linalg.norm(e,axis=1);ref[:,2,0]=(f*h).sum(1);ref[:,2,1]=(f*b).sum(1)
 edge=ref-np.roll(ref,-1,axis=1);area=np.abs(ref[:,1,0]*ref[:,2,1])
 weights=area[:,None]/np.maximum(.001,(edge*edge).sum(2))
 i=t.ravel();j=np.roll(t,-1,axis=1).ravel();w=weights.ravel()
 L=csr_matrix((np.r_[w,w,-w,-w],(np.r_[i,j,i,j],np.r_[i,j,j,i])),shape=(len(v),len(v))).tocsc()
 solve=splu(L[1:,1:]);uv=v[:,:2].copy()-v[0,:2]
 for _ in range(65):
  cur=(uv[i]-uv[j]).reshape(-1,3,2)
  U,_,R=np.linalg.svd(edge.transpose(0,2,1)@(cur*weights[:,:,None]));rot=U@R
  delta=(edge@rot).reshape(-1,2)*w[:,None];rhs=np.zeros_like(uv)
  np.add.at(rhs,i,delta);np.add.at(rhs,j,-delta);uv[1:]=solve.solve(rhs[1:])
 # Balance the smallest triangles too, with a symmetric penalty for shrink and stretch.
 from scipy.optimize import minimize
 inv=np.linalg.inv(ref[:,1:]);weight=np.sqrt(area+2);weight/=weight.mean()
 def loss(flat):
  a=flat.reshape(-1,2);J=inv@(a[t[:,1:]]-a[t[:,0,None]])
  U,s,V=np.linalg.svd(J);d=np.log(np.maximum(s,1e-7))
  cost=(d*d+85*d**4).sum(1)
  der=(2*d+340*d**3)/np.maximum(s,1e-7)*weight[:,None]
  grad=inv.transpose(0,2,1)@((U*der[:,None,:])@V)
  out=np.zeros_like(a)
  for k in range(2):np.add.at(out,t[:,k+1],grad[:,k])
  np.add.at(out,t[:,0],-grad.sum(1))
  return cost@weight,out.ravel()
 uv=minimize(loss,uv.ravel(),jac=True,method='L-BFGS-B',options=dict(maxiter=1100,ftol=1e-12)).x.reshape(-1,2)
 J=inv@(uv[t[:,1:]]-uv[t[:,0,None]])
 assert np.all(np.sign(np.linalg.det(J))==np.sign(np.linalg.det(J)[0]))
 sv=np.linalg.svd(J,compute_uv=False)
 # Rotate only. The long thread direction follows the middle spar.
 rot=np.array([[.72,.694],[.694,-.72]])/np.hypot(.72,.694)
 return uv@rot,sv,area
def curve(v,t):
 q=v[t];n=unit(np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0]))
 normals=np.zeros_like(v);c=np.zeros(len(v));w=np.zeros(len(v))
 # Angle-weighted normals and signed normal change per unit of actual edge length.
 for k in range(3):
  a=unit(q[:,(k+1)%3]-q[:,k]);b=unit(q[:,(k+2)%3]-q[:,k])
  np.add.at(normals,t[:,k],n*np.arccos(np.clip((a*b).sum(1),-1,1))[:,None])
 normals=unit(normals)
 for i,j in zip(t.ravel(),np.roll(t,-1,axis=1).ravel()):
  d=v[j]-v[i];k=(normals[j]-normals[i])@d/max(1,d@d)
  c[i]+=k;c[j]+=k;w[i]+=1;w[j]+=1
 return normals,np.tanh(45*c/np.maximum(w,1))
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
def pixels(a):
 lo=np.ceil(a.min(0)).astype(int);hi=np.floor(a.max(0)).astype(int)
 y,x=np.mgrid[lo[1]:hi[1]+1,lo[0]:hi[0]+1];p=np.c_[x.ravel(),y.ravel()]
 b=(p-a[0])@np.linalg.inv(a[1:]-a[0]);b=np.c_[1-b.sum(1),b];ok=b.min(1)>=-1e-6
 return p[ok],b[ok]
def swatch(q):
 u=np.mod(q/256,1)*len(tile)
 return cv2.remap(tile,u[:,0].astype('f').reshape(-1,1,order='C'),u[:,1].astype('f').reshape(-1,1,order='C'),cv2.INTER_LINEAR,borderMode=cv2.BORDER_WRAP)[:,0].astype(float)
def maps():
 global scene
 n=build();v=np.asarray(V);t=np.asarray(F);k=np.asarray(tags)
 scene=rtcore_scene.EmbreeScene();geom=TriangleMesh(scene,np.ascontiguousarray(v[t],dtype='f'))
 cloth=k=='Cloth';metal=np.char.startswith(k,'Spar');lit=k=='Light'
 top=cloth&(t.max(1)<n);bottom=cloth&(t.min(1)>=n);side=cloth&~top&~bottom
 metric=np.zeros((len(t),3,2));curv=np.zeros((len(t),3));smooth=np.zeros((len(t),3,3))
 report={}
 for name,sel,off in [('top',top,0),('bottom',bottom,n)]:
  f=t[sel]-off;p=v[off:off+n];uv,sv,area=flatten(p,f)
  metric[sel]=uv[f];norm,c=curve(p,f);curv[sel]=c[f];smooth[sel]=norm[f]
  ratio=sv[:,0]/sv[:,1];order=ratio.argsort();cum=np.cumsum(area[order])/area.sum()
  report[name]=dict(ratio_median=float(np.interp(.5,cum,ratio[order])),ratio95=float(np.interp(.95,cum,ratio[order])),worst=float(ratio.max()),scale_limits=[float(sv.min()),float(sv.max())])
  if name=='top':topuv=uv
 # Cut walls use distance along each edge and depth in the same units.
 for j in np.where(side)[0]:
  ids=t[j]%n;i,l=sorted(set(ids));p=v[t[j]];direction=unit(v[l]-v[i])
  metric[j,:,0]=(p-v[i])@direction;metric[j,:,1]=p[:,2]-v[ids,2]
  curv[j]=-.26
 # Atlas is just storage. The textile and checker both sample the metric coordinates above.
 count=np.where(lit)[0][0];A=xatlas.Atlas();A.add_mesh(v[:t[:count].max()+1].astype('f'),t[:count].astype('uint32'))
 opt=xatlas.PackOptions();opt.resolution=920;opt.padding=5;A.generate(pack_options=opt)
 vm,idx,uv=A[0];assert np.array_equal(vm[idx],t[:count])
 uvpx=np.zeros((len(t),3,2));uvpx[:count]=uv[idx]*[1012,886]+[6,131]
 q=v[t];fn=unit(np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0]))
 chunks=[]
 for j in range(count):
  xy,b=pixels(uvpx[j]-.5)
  if len(xy):chunks.append((xy,b,np.full(len(xy),j)))
 xy,b,ids=map(np.concatenate,zip(*chunks));x,y=xy.T
 interp=lambda a:np.einsum('ij,ijk->ik',b,a[ids])
 p=interp(q);coord=interp(metric);c=(b*curv[ids]).sum(1)
 normals=fn[ids];ao=occlusion(p,normals)
 fabric=np.vstack([swatch(coord[j:j+18000]) for j in range(0,len(coord),18000)])
 X,Y,Z=p.T;u=-Y
 d=shapely.distance(shapely.points(X,u),Polygon(rim[:,:2]))
 edge=shapely.distance(shapely.points(X,u),LineString([root[0,:2],*outline,root[-1,:2]]))
 # Let the painted fabric carry the broad changes. Actual relief and rod contact supply local contrast.
 value=fabric.mean(1)/65
 rgb=np.maximum(0,(fabric-[9,58,60])*[1.15,1.32,1.25]+[6,62,67])
 wear=np.exp(-(edge/7)**2)*clip(.23+.52*value)
 # Fraying follows actual pale fibres in the generated textile.
 broad=cv2.GaussianBlur(tile,(0,0),5)
 high=np.maximum(0,tile.astype(float)-broad).mean(2)
 ij=np.floor(np.mod(coord/256,1)*len(tile)).astype(int)
 threads=clip(high[ij[:,1],ij[:,0]]/12)**1.4
 rgb+=wear[:,None]*[25,73,54]+(threads*np.exp(-(edge/11)**2))[:,None]*[85,110,81]
 shade=np.clip(1+.56*c-1.30*ao,.17,1.40)
 rgb*=shade[:,None]
 spill=(.47*np.exp(-(d/11)**2)+.17*np.exp(-(d/31)**2))*(.83+.17*clip(value))*(1-.45*ao)
 rgb=rgb*(1-spill[:,None])+spill[:,None]*[42,211,83];glow=.62*spill
 m=metal[ids];tone=clip(.17+.60*normals[:,2]-.43*normals[:,1]-.23*ao)
 rgb[m]=np.array([6,19,23])+tone[m,None]**2*[138,148,102];glow[m]=0
 checks=((np.floor(coord[:,0]/22)+np.floor(coord[:,1]/22))%2)[:,None]
 checker=np.where(checks==0,[40,49,56],[222,229,224]);checker[m]=np.clip(rgb[m],0,255)
 imgs={};mask=np.zeros((1024,1024),bool);mask[y,x]=True
 near=distance_transform_edt(~mask,return_distances=False,return_indices=True)
 for key,values in [('color',rgb),('glow',glow*255),('checker',checker),('ao',255*(1-ao)),('curvature',127+126*c),('rough',np.where(m,113,174)),('metal',np.where(m,125,0))]:
  a=np.zeros((1024,1024)+values.shape[1:],np.uint8);a[y,x]=np.uint8(np.clip(values,0,255));imgs[key]=a[tuple(near)]
 imgs['normal']=np.broadcast_to(np.uint8([128,128,255]),(1024,1024,3)).copy()
 # Copy each original light triangle with whole-pixel translations and its existing gutter.
 # No resampling, no change to triangle order, colour, glow or normals.
 src={key:np.asarray(Image.open(D/'../../r01'/('skin-'+key+'.png')))[::-1] for key in ['color','glow','normal','rough','metal']}
 src['checker']=src['color'];lu=old['uv'][old['tags']=='WingLightL']*1024
 cursor=3
 for j,a in enumerate(lu):
  low=np.maximum(0,np.floor(a.min(0)).astype(int)-3);high=np.minimum(1024,np.ceil(a.max(0)).astype(int)+3)
  w,h=high-low;assert cursor+w<1024 and h<125
  uvpx[count+j]=a-low+[cursor,4]
  for key,img in src.items():
   imgs[key][4:4+h,cursor:cursor+w]=img[low[1]:high[1],low[0]:high[0]]
  cursor+=w+3
 for key,a in imgs.items():Image.fromarray(a[::-1]).save(D/(key+'.png'))
 np.savez_compressed(D/'wing.npz',V=v,T=t,tags=k,uv=uvpx/1024,cloth_uv=metric,root=root)
 report.update(triangles=len(t),cloth=int(cloth.sum()),metal=int(metal.sum()),light=int(lit.sum()),ao_max=float(ao.max()),ao_mean=float(ao.mean()),tile=256,check=22)
 print(report);(D/'measurements.json').write_text(json.dumps(report,indent=2))
if __name__=='__main__':maps()
