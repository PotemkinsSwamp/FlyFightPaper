import numpy as np,cv2,triangle
from scipy.spatial import ConvexHull
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from score import D,mask
d=np.load(D/'source.npz');v,t=np.unique(d['v'].round(6),axis=0,return_inverse=True);t=t[d['t']]
e=np.vstack([t[:,[0,1]],t[:,[1,2]],t[:,[2,0]]]);_,k=connected_components(coo_matrix((np.ones(len(e)),e.T),shape=(len(v),len(v))),directed=False)
V=[];T=[]
def add(p,f):
 T.extend(np.array(f)+len(V));V.extend(p)
def hull(p):
 h=ConvexHull(p);f=h.simplices.copy();q=p[f];flip=(np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0])*h.equations[:,:3]).sum(1)<0;f[flip]=f[flip,::-1];add(p,f)
for j in np.unique(k[t]):
 sel=k[t[:,0]]==j;name=d['k'][sel][0];p=v[k==j];f=t[sel]
 if name=='head' and len(f)>320:
  for lo,hi in [(0,.29),(.26,.37),(.34,1)]:hull(p[(p[:,0]>=lo)&(p[:,0]<=hi)])
 elif name=='fins' and len(f)==64:hull(p)
 elif name=='head' or (name.startswith('leg') and len(f)>100):hull(p)
 elif name=='body' or (name=='fins' and len(f)==92):add(v,f)
# Extrude the actual fan and wing outlines with their characteristic notches.
for name,a,b in [('tail',0,2),('wing',0,1),('wingM',0,1)]:
 im=mask(v,t[d['k']==name],a,b);c=max(cv2.findContours(im,cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_SIMPLE)[0],key=cv2.contourArea)
 xy=(cv2.approxPolyDP(c,4,True)[:,0]/2000-[.04,.13 if b==2 else .44])*[1,-1]
 n=len(xy);edges=[[i,(i+1)%n] for i in range(n)]
 f=triangle.triangulate(dict(vertices=xy,segments=edges),'p')['triangles'].astype(int)
 def layer(h):
  x,y=xy.T
  return np.c_[x,x*0+h*.005,y] if b==2 else np.c_[x,y,-.039+h*.008+0*x]
 pts=np.vstack([layer(-1),layer(1)]);ff=list(f)+list(f+n)
 for i,j in edges:ff.extend([[i,j,j+n],[i,j+n,i+n]])
 add(pts,ff)
np.savez_compressed(D/'solids.npz',v=V,t=T)
