"""Bake occlusion from actual overhangs and tangent normals from shallow fractures."""
from shape import *
from scipy.ndimage import distance_transform_edt,map_coordinates
S=2
# Rasterize the highest and lowest surface of each stone independently.
def bounds(p):return np.rint((p+[56,244])*S).astype(int)
layers=[];sky=np.full((2,1130,980),-999,dtype='f')
for j in range(len(ids)):
 tri=V[T[P==j]]
 lo=bounds(tri[:,:,:2].min((0,1)))-2;hi=bounds(tri[:,:,:2].max((0,1)))+3
 height=np.full((2,*(hi-lo)),-999,dtype='f')
 for t in tri:
  q=(t[:,:2]+[56,244])*S-lo
  mat=np.c_[q,np.ones(3)]
  if abs(np.linalg.det(mat))<1e-7:continue
  a,b=q.min(0).astype(int);c,d=q.max(0).astype(int)+1
  x,y=np.mgrid[a:c,b:d];w=np.c_[x.ravel(),y.ravel(),np.ones(x.size)]@np.linalg.inv(mat)
  mask=w.min(1)>=-1e-7;z=w[mask]@t[:,2]
  x=x.ravel()[mask];y=y.ravel()[mask]
  for side,h in enumerate([z,-z]):height[side,x,y]=np.maximum(height[side,x,y],h)
 window=np.s_[:,lo[0]:hi[0],lo[1]:hi[1]]
 sky[window]=np.maximum(sky[window],height)
 layers.append((lo,window,height))
shadows={}
for j,(lo,window,height) in enumerate(layers):
 for side in [0,1]:
  gap=sky[window][side]-height[side]
  blocked=(height[side]>-900)&(gap>.18)
  if not blocked.any():continue
  dist,near=distance_transform_edt(~blocked,return_indices=True)
  depth=gap[tuple(near)]
  radius=2.2+np.minimum(depth,18)*.34
  shadows[j,side]=(.91*np.exp(-dist/S/radius)).astype('f')
def shadow(k,p,n):
 j=P[k];key=j,int(n[2]<0)
 if key not in shadows:return np.zeros(len(p))
 return map_coordinates(shadows[key],((p[:,:2]+[56,244])*S-layers[j][0]).T,order=1,mode='nearest')
def fractures(p,j):
 # Two intersecting cleavage directions. A broken main fissure branches into
 # fine short offshoots. Small angular pits gather at some intersections.
 x,y,z=p.T;y=abs(y)
 u=.67*x+.74*y+.18*z+13*j;v=.74*x-.67*y+.32*z+7*j
 a=(u+6*np.sin(np.floor(v/37)*2.1))%53-26.5;b=v%37-18.5
 bend=.33*b-.48*np.maximum(b-2,0)+.42*np.minimum(b+6,0)
 band=np.abs(a-bend-5*np.sin(np.floor(u/53)*1.7+np.floor(v/37)))
 fade=np.clip((17-abs(b))/5,0,1)
 main=np.exp(-(band/.73)**2)*fade
 branch=np.exp(-((b+.65*a-3)/.50)**2)*np.clip((14-abs(a))/8,0,1)
 fine=np.exp(-(((v+.2*u)%19-9.5)/.47)**2)*np.clip((7-abs(a+13))/5,0,1)
 pit=np.clip(1.6-np.maximum.reduce([.7*(a-11)+.2*b,-.51*(a-11)+.43*b,-.6*b]),0,1)
 return main+.72*branch+.38*fine,pit
def relief(p,j):
 line,pit=fractures(p,j)
 return -.53*line-.91*pit
def bump(p,k,t,uv,n):
 # Project the physical groove slopes into the UV tangent frame, including
 # handedness. Both mirrored halves use the same tangent-space texels.
 u,v=np.linalg.solve(uv[1:]-uv[0],t[1:]-t[0])
 u/=np.linalg.norm(u);v-=u*(u@v);v/=np.linalg.norm(v)
 def slope(axis):return (relief(p-.45*axis,P[k])-relief(p+.45*axis,P[k]))/.9
 normal=np.c_[slope(u),slope(v),np.ones(len(p))]
 normal/=np.linalg.norm(normal,axis=1)[:,None]
 return np.rint(127.5*(normal+1)).astype('uint8')
