from score import *
import xatlas
from scipy.spatial import cKDTree
from scipy.ndimage import distance_transform_edt,map_coordinates
from PIL import Image
from embreex import rtcore_scene
from embreex.mesh_construction import TriangleMesh
def unit(a):return a/np.maximum(1e-12,np.linalg.norm(a,axis=1,keepdims=True))
def normals(q):return unit(np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0]))
v,t=load('low');q=v[t];n=normals(q)
a=xatlas.Atlas();a.add_mesh((1000*v).astype('f'),t.astype('uint32'));opt=xatlas.PackOptions();opt.resolution=256;opt.padding=2;opt.bruteForce=True
a.generate(pack_options=opt);vm,idx,uv=a[0];assert np.array_equal(vm[idx],t)
u=uv[idx];np.savez_compressed(D/'atlas.npz',u=u)
N=1024;ids=np.full((N,N),-1);P=np.zeros((N,N,3))
for i,h in enumerate(u*N-.5):
 x,y=np.ceil(h.min(0)).astype(int);X,Y=np.floor(h.max(0)).astype(int)
 j,l=np.mgrid[y:Y+1,x:X+1];w=(np.c_[l.ravel(),j.ravel()]-h[0])@np.linalg.inv(h[1:]-h[0]);w=np.c_[1-w.sum(1),w];ok=w.min(1)>=0
 ix=j.ravel()[ok],l.ravel()[ok];ids[ix]=i;P[ix]=w[ok]@q[i]
mask=ids>=0;p=P[mask];nn=n[ids[mask]];x,y,z=p.T
d=np.load(D/'source.npz');Q=d['v'][d['t']];U=d['u'];K=np.array(['leg' if k.startswith('leg') else k.rstrip('M') for k in d['k']])
def scene(q):
 s=rtcore_scene.EmbreeScene();g=TriangleMesh(s,np.ascontiguousarray(q,dtype='f'));return s,g
s,g=scene(Q)
# Dense area samples cover silhouette pixels where the projection ray grazes the original.
rng=np.random.default_rng(9);area=np.linalg.norm(np.cross(Q[:,1]-Q[:,0],Q[:,2]-Q[:,0]),axis=1)
ix=rng.choice(len(Q),1200000,p=area/area.sum());w=rng.dirichlet([1,1,1],len(ix));pos=np.einsum('ij,ijk->ik',w,Q[ix])
near=cKDTree(pos).query(p,workers=-1)[1];face=ix[near];weights=w[near]
wing=(abs(y)>.055)&(x>.365)&(x<.81);tail=x>.868
direction=nn.copy();direction[wing]=np.c_[x[wing]*0,x[wing]*0,np.where(nn[wing,2]>=0,1,-1)]
direction[tail]=np.c_[x[tail]*0,np.where(nn[tail,1]>=0,1,-1),x[tail]*0]
# Cast inward from just outside the envelope. Reject unrelated layers.
origin=p+.023*direction
h=s.run(origin.astype('f'),(-direction).astype('f'));valid=h>=0
A,B,C=Q[h].transpose(1,0,2);normal=normals(Q)[h]
den=(normal*direction).sum(1);dist=((origin-A)*normal).sum(1)/np.where(abs(den)<1e-8,1,den)
valid&=(abs(dist-.023)<.021)&(abs(den)>.06)
valid&=(~wing|(K[h]=='wing'))&(~tail|(K[h]=='tail'))
pt=origin-direction*dist[:,None];e=B-A;f=C-A;r=pt-A
dot=lambda a,b:(a*b).sum(1)
det=dot(e,e)*dot(f,f)-dot(e,f)**2
b=(dot(r,e)*dot(f,f)-dot(r,f)*dot(e,f))/np.maximum(det,1e-23)
c=(dot(r,f)*dot(e,e)-dot(r,e)*dot(e,f))/np.maximum(det,1e-23)
face[valid]=h[valid];weights[valid]=np.c_[1-b-c,b,c][valid]
tex=np.einsum('ij,ijk->ik',weights,U[face]);rgb=np.zeros_like(p);glow=np.zeros(len(p))
for k in np.unique(K):
 sel=K[face]==k
 def read(channel,mode):
  im=np.asarray(Image.open(D.parents[1]/'roblox/up'/(k+'-'+channel+'.png')).convert(mode),float)
  a,b=tex[sel].T;coords=[(1-b)*len(im)-.5,a*im.shape[1]-.5]
  if mode=='L':return map_coordinates(im,coords,order=1,mode='nearest')
  return np.stack([map_coordinates(im[:,:,j],coords,order=1,mode='nearest') for j in range(3)],1)
 rgb[sel]=read('color','RGB')
 if k=='head':glow[sel]=read('glow','L')
# The thin vertical rims see the rib ends along the flight axis. Sample those
# views separately so top and belly colours do not alternate around the rim.
for side in [-1,1]:
 sel=wing&(abs(nn[:,2])<.64)&(nn[:,0]*side>=0)
 pts=p[sel].copy();pts[:,0]=.5+side
 rays=np.zeros_like(pts);rays[:,0]=-side
 hits=s.run(pts.astype('f'),rays.astype('f'))
 ok=(hits>=0)&(K[hits]=='wing')
 tri=Q[hits[ok],1:,1:]-Q[hits[ok],:1,1:]
 bc=np.einsum('ij,ijk->ik',pts[ok,1:]-Q[hits[ok],0,1:],np.linalg.inv(tri))
 uv=np.einsum('ij,ijk->ik',np.c_[1-bc.sum(1),bc],U[hits[ok]])
 im=np.asarray(Image.open(D.parents[1]/'roblox/up/wing-color.png').convert('RGB'),float)
 coords=[(1-uv[:,1])*len(im)-.5,uv[:,0]*im.shape[1]-.5]
 colors=np.stack([map_coordinates(im[:,:,j],coords,order=1,mode='nearest') for j in range(3)],1)
 rgb[sel]=colors[cKDTree(pts[ok,1:]).query(pts[:,1:])[1]]
s,g=scene(q);a=unit(np.cross(nn,np.where((abs(nn[:,2])<.8)[:,None],[0,0,1],[0,1,0])));b=np.cross(nn,a)
occ=0
for j in range(48):
 r=np.sqrt((j+.5)/48);phi=j*2.399963
 ray=nn*np.sqrt(1-r*r)+r*(a*np.cos(phi)+b*np.sin(phi))
 hit=s.run((p+.00012*nn).astype('f'),ray.astype('f'),query='DISTANCE')
 occ+=np.clip(1-hit/.055,0,1)**2/48
rgb*=1-.57*occ[:,None]
field=np.zeros((N,N,4));field[mask]=np.c_[rgb,glow]
pad=distance_transform_edt(~mask,return_indices=True,return_distances=False)
field=field[tuple(pad)].reshape(256,4,256,4,4).mean((1,3))[::-1].round().astype('uint8')
Image.fromarray(field[:,:,:3]).save(D/'color.png');Image.fromarray(field[:,:,3]).save(D/'glow.png')
print('eye pixels',np.sum(field[:,:,3]>60))
