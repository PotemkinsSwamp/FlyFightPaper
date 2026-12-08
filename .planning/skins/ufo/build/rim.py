"""Replace the leading wall panels with continuous recessed circular insets."""
import numpy as np
def inset(V,T,P,M,ids,ds,mounts):
 for d in [82,132]:
  for s in [-1,1]:
   from traced import limits
   wing=set(v for t,p in zip(T,P) if ids[p]==13 for v in t)
   def pair(y):
    return sorted([v for v in wing if abs(V[v][1]-s*y)<1e-6 and abs(V[v][0]-limits(y)[0])<1e-5],key=lambda v:-V[v][2])
   j=ds.index(d);a,b,c=[pair(y) for y in ds[j-1:j+2]]
   rim=[b[0],c[0],c[1],b[1],a[1],a[0]]
   cut=[i for i,t in enumerate(T) if set(t)<=set(rim)]
   assert len(cut)==4
   p=P[cut[0]];flip=any((u,v)==(rim[0],rim[1]) for i in cut for u,v in zip(T[i],T[i][1:]+T[i][:1]))
   for i in reversed(cut):T.pop(i);P.pop(i);M.pop(i)
   z=(V[b[0]][2]+V[b[1]][2])/2;x=limits(d)[0]
   slope=(limits(d+1)[0]-limits(d-1)[0])/2
   mounts.append([x,s*d,z])
   def face(i,j,k,m):
    T.append([i,j,k] if flip else [k,j,i]);P.append(p);M.append(m)
   rings=[]
   for depth,r in [(0,6.1),(2.6,5.8)]:
    ring=[]
    for t in np.arange(12)*np.pi/6:
     y=r*np.sin(t);ring.append(len(V));V.append((x+depth+slope*y,s*(d+y),z+r*np.cos(t)))
    rings.append(ring)
   r,q=rings;mid=len(V);V.append((x+2.8,s*d,z))
   for k,(i,j) in enumerate(zip(rim,rim[1:]+rim[:1])):
    u,v,w=[r[t%12] for t in [2*k,2*k+1,2*k+2]]
    face(i,j,v,'wall');face(i,v,u,'wall');face(j,w,v,'wall')
   for i in range(12):
    j=(i+1)%12;face(r[i],r[j],q[j],'pine');face(r[i],q[j],q[i],'forest');face(q[i],q[j],mid,'wall')
