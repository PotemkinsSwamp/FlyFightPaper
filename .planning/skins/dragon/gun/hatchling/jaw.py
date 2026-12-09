"""Shape two solid jaws. Reuse the original cheek, scale and belly texture islands."""
from score import *
from PIL import Image
v,t=load('low');u=np.load(D/'atlas.npz')['u']
assert len(t) in (598,600) and v[:,0].argmin()==286
if len(t)==598:
 v=np.vstack([v,v[286]])
 for f in t:
  if 286 in f and any(j in f for j in [281,285,273,298]):f[f==286]=299
keep=~np.isin(t,[286,299]).any(1)
V=list(v);F=list(t[keep]);U=list(u[keep])
V[295]=[.093,-.021,-.063];V[288]=[.093,.021,-.063]
V[286]=[v[286,0],0,-.064]
V[299]=[.017,0,-.095]
def point(q):
 V.append(q);return len(V)-1
def face(f,a):
 F.append(f);U.append(a)
def jaw(tip,base,sections):
 rings=[base]+[[point(q) for q in ring] for _,ring in sections]
 for i,j in enumerate(base):
  k=base[(i+1)%len(base)]
  if i==len(base)-1:
   end,left,right=np.array([[249,143],[243,146],[243,140]],float)/256
  else:
   f=next(h for h,row in enumerate(t) if set(row)=={tip,j,k})
   end,left,right=[u[f,list(t[f]).index(r)] for r in [tip,j,k]]
  a,b=left,right
  for n,(ratio,_) in enumerate(sections):
   c,d=end+ratio*(left-end),end+ratio*(right-end)
   A,B=rings[n][i],rings[n][(i+1)%len(base)]
   C,E=rings[n+1][i],rings[n+1][(i+1)%len(base)]
   face([C,A,B],[c,a,b]);face([C,B,E],[c,b,d]);a,b=c,d
  face([tip,C,E],[end,a,b])
jaw(286,[295,289,287,293,288],[
 (.21,[(.015,-.009,-.063),(.012,-.008,-.056),(.009,0,-.053),(.012,.008,-.056),(.015,.009,-.063)])])
jaw(299,[288,298,273,285,281,295],[
 (.55,[(.077,.020,-.073),(.080,.021,-.087),(.084,.009,-.091),(.084,-.009,-.091),(.080,-.021,-.087),(.077,-.020,-.073)]),
 (.16,[(.020,.010,-.089),(.022,.011,-.101),(.034,.006,-.104),(.034,-.006,-.104),(.022,-.011,-.101),(.020,-.010,-.089)])])
v=np.asarray(V);t=np.asarray(F);u=np.asarray(U)
# Remove redundant points along flat surfaces. Respect seams and never flip a face.
while len(t)>600:
 q=v[t];n=np.cross(q[:,1]-q[:,0],q[:,2]-q[:,0]);n/=np.linalg.norm(n,axis=1)[:,None]
 adj=[set() for _ in v];faces=[[] for _ in v]
 for h,row in enumerate(t):
  for a in row:adj[a].update(set(row)-{a});faces[a].append(h)
 options=[]
 for a in range(len(v)):
  if v[a,0]<.45:continue
  for b in adj[a]:
   if len(adj[a]&adj[b])!=2:continue
   delta=v[b]-v[a];cost=max(abs(n[faces[a]]@delta))+.018*np.linalg.norm(delta)
   options.append((cost,a,b))
 for cost,a,b in sorted(options):
  rem=np.isin(t,a).any(1)&np.isin(t,b).any(1)
  links=[(u[h,list(t[h]).index(a)],u[h,list(t[h]).index(b)]) for h in np.flatnonzero(rem)]
  edits=[]
  for h in faces[a]:
   if rem[h]:continue
   j=list(t[h]).index(a);p=q[h].copy();p[j]=v[b]
   if np.cross(p[1]-p[0],p[2]-p[0])@n[h]<1e-9:break
   match=[y for x,y in links if np.linalg.norm(x-u[h,j])<1e-7]
   if not match:break
   uv=u[h].copy();uv[j]=match[0]
   if np.linalg.det(uv[1:]-uv[0])*np.linalg.det(u[h,1:]-u[h,0])<=0:break
   edits.append((h,j,match[0]))
  else:
   for h,j,tex in edits:u[h,j]=tex;t[h,j]=b
   t=t[~rem];u=u[~rem];break
 else:raise ValueError('No safe flat edge')
used,inv=np.unique(t,return_inverse=True);v=v[used];t=inv.reshape(-1,3)
np.savez_compressed(D/'low.npz',v=v,t=t);np.savez_compressed(D/'atlas.npz',u=u)
for name in ['color','glow']:
 path=D/(name+'.png');im=np.array(Image.open(path))[::-1].copy()
 if name=='color':
  a=np.clip((np.arange(239,255)-242)/8,0,1)[:,None]
  im[135:152,239:255]=[19,10,14]+a*[72,20,9]
 else:im[135:152,239:255]=0
 Image.fromarray(im[::-1]).save(path)
