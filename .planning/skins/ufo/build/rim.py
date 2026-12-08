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

def backlight(V,T,P,M,ids,band):
 """Open the trailing wall itself and stitch the bezel and glass into it."""
 from traced import limits
 for sign in (-1,1):
  wing={v for t,p in zip(T,P) if ids[p]==13 for v in t}
  top=[];bottom=[]
  for d in (97,112,132,150):
   end=limits(d)[1]
   edge=sorted((v for v in wing if abs(V[v][1]-sign*d)<1e-6 and abs(V[v][0]-end)<1e-6),key=lambda v:V[v][2])
   assert len(edge)==2
   bottom.append(edge[0]);top.append(edge[1])
   if d in (112,132):
    # Blend the return into the last narrow strip behind the silver fold.
    for v in wing:
     x,y,z=V[v]
     if abs(y-sign*d)<1e-6 and x>band(d)[-1]+.1:
      V[v]=(x,y,(12.6 if v==edge[1] else -6.6) if v in edge else (12.8 if z>5.5 else -5.4))
  border=top+bottom[::-1]
  cut=[i for i,t in enumerate(T) if set(t)<=set(border)]
  assert len(cut)==6
  p=P[cut[0]]
  forward=any((u,v)==tuple(top[:2]) for i in cut for u,v in zip(T[i],T[i][1:]+T[i][:1]))
  for i in reversed(cut):T.pop(i);P.pop(i);M.pop(i)
  def face(a,b,c,m):
   T.append([a,b,c] if forward else [c,b,a]);P.append(p);M.append(m)
  def point(y,z,depth):
   x=limits(112)[1]+(y-112)*(limits(132)[1]-limits(112)[1])/20
   V.append((x-depth,sign*y,z));return len(V)-1
  def ring(r,depth):
   return [point(125+r*np.cos(t),3+r*np.sin(t),depth) for t in np.arange(12)*np.pi/6]
  outer=ring(8,0);seat=ring(6,2.35);glass=ring(4.35,.68);centre=point(125,3,0)
  # Triangulate the convex wall around the circular opening in rear view.
  from scipy.spatial import Delaunay
  loop=border+outer
  yz=np.array([(sign*V[i][1],V[i][2]) for i in loop])
  for tri in Delaunay(yz).simplices:
   if min(tri)>=len(border):continue
   u,v,w=[loop[i] for i in tri]
   face(w,v,u,'wall')
  for i in range(12):
   j=(i+1)%12
   for a,b in [(outer,seat),(seat,glass)]:
    face(a[j],a[i],b[i],'lens');face(a[j],b[i],b[j],'lens')
   face(glass[j],glass[i],centre,'lens')
