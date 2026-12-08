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

def backlight(V,T,P,M,ids,band,ds=(82,97,112),centre=(340,93),R=8.6):
 """Alan, round 6: "The light is part of the back of the wing ... inset into the wing, not below it, not above it."
 Cut the wing's rear top face behind the silver band (the only place with room for a socket: 33 to 13 free between 82
 and 112, 6 further out; the wing is 17 thick there) and fill the hole with a silver ring, a dark recess and a dome
 seated in it: the same idea as the gun sockets in the front lip, the same size as the picture's lights."""
 from traced import limits
 for s in [-1,1]:
  wing=set(v for t,p in zip(T,P) if ids[p]==13 for v in t)
  def top(d,x):
   return max([v for v in wing if abs(V[v][1]-s*d)<1e-6 and abs(V[v][0]-x)<1e-5],key=lambda v:V[v][2])
  rim=[top(d,band(d)[3]) for d in ds]+[top(d,limits(d)[0]+.98*np.ptp(limits(d))) for d in ds[::-1]]
  cut=[i for i,t in enumerate(T) if set(t)<=set(rim)]
  assert len(cut)==4,len(cut)
  p=P[cut[0]];q=np.array([V[v] for v in rim],float);mid=q.mean(0)
  n=np.linalg.svd(q-mid)[2][2]
  if n[2]<0:n=-n
  t0=np.array([V[v] for v in T[cut[0]]],float);inward=np.cross(t0[1]-t0[0],t0[2]-t0[0])@n<0
  for i in reversed(cut):T.pop(i);P.pop(i);M.pop(i)
  c=np.array([centre[0],s*centre[1],0.]);c[2]=mid[2]-((c[0]-mid[0])*n[0]+(c[1]-mid[1])*n[1])/n[2]
  e1=np.array([1.,0,0]);e1-=n*(e1@n);e1/=np.linalg.norm(e1);e2=np.cross(n,e1)
  flat=np.c_[(q-c)@e1,(q-c)@e2];order=np.argsort(np.arctan2(flat[:,1],flat[:,0]))
  rim=[rim[i] for i in order];flat=flat[order];ao=np.arctan2(flat[:,1],flat[:,0])
  for a,b in zip(flat,np.roll(flat,-1,0)):  # the ring must sit inside the hole
   t=np.clip(-(a@(b-a))/((b-a)@(b-a)),0,1);assert np.linalg.norm(a+t*(b-a))>R+.4,(s,np.linalg.norm(a+t*(b-a)))
  def ring(r,h):
   out=[]
   for k in range(8):
    t=ao[0]+np.pi*k/4;out.append(len(V));V.append(tuple(c+r*(np.cos(t)*e1+np.sin(t)*e2)+h*n))
   return out
  def face(i,j,k,mat):
   T.append([k,j,i] if inward else [i,j,k]);P.append(p);M.append(mat)
  def strip(a,b,mat):
   for k in range(8):
    l=(k+1)%8;face(a[k],a[l],b[l],mat);face(a[k],b[l],b[k],mat)
  r0=ring(R,0);AO=list(ao)+[ao[0]+2*np.pi];AI=[ao[0]+np.pi*k/4 for k in range(9)];i=j=0
  while i<6 or j<8:  # zip the six-cornered hole to the eight-sided ring
   if j>=8 or (i<6 and AO[i+1]<=AI[j+1]):face(rim[i%6],rim[(i+1)%6],r0[j%8],'wing');i+=1
   else:face(rim[i%6],r0[(j+1)%8],r0[j%8],'wing');j+=1
  r1=ring(.80*R,.45);r2=ring(.70*R,-2.8);r3=ring(.30*R,-.9)
  strip(r0,r1,'silver');strip(r1,r2,'wall');strip(r2,r3,'light')
  apex=len(V);V.append(tuple(c-.3*n))
  for k in range(8):face(r3[k],r3[(k+1)%8],apex,'white')
