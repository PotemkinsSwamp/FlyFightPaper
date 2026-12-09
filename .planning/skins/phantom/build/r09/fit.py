"""Fit the approved nose to the unchanged round 4 wing and body boundaries."""
import bpy,bmesh,numpy as np,json
from pathlib import Path
D=Path(__file__).resolve().parent;old=D.parent/'r04';study=D.parent/'r08'
m=np.load(old/'mesh.npz');spec=json.loads((old/'spec.json').read_text())
V,T,K,U=[m[k] for k in ['V','T','tags','uv']]
curves=json.loads((study/'folds.json').read_text());X=curves['x']
def curve(x,name):return [np.interp(x,X,a) for a in np.array(curves[name]).T]
dims=json.loads((study/'outline.json').read_text())
def size(x):return [np.interp(x,[0]+[226*float(k) for k in dims],[0]+list(a)) for a in np.array(list(dims.values())).T]
def spread(x):return max(0,1-((x-140)/25)**2)
out=[];tri=[];maps=[];tags=[];parts=[];sharp=[]
def add(key,p,f,u):
 a=len(out);out.extend(p);tri.extend(np.array(f)+a);maps.extend(u);tags.extend([key]*len(f));parts.append([key,a,len(out)])
def ring(x,roof):
 w,t,b=size(x);k=min(1,x/100)
 if roof:
  u,h=curve(x,'upper');inner=(.38-.27*spread(x))*w
  side=[(.47*u,.55*t+.45*h),(.82*u,.18*t+.82*h+1.35*k),(u,h),(u-.38*k,h-1.28*k),(inner,h-5.2*k)]
  return [(0,t)]+side+[(0,.49*t)]+[(-y,z) for y,z in side[::-1]]
 u,h=curve(x,'hem');inner=(.34-.23*spread(x))*w
 side=[(inner,.22*t),(inner+.09*w,-.21*b),(.77*w,h-2*k),(w,h-3.3*k)]
 return [(0,.58*t)]+side+[(0,-b)]+[(-y,z) for y,z in side[::-1]]
def orient(f,anchor):
 edges={};adj=[[] for _ in f]
 for i,row in enumerate(f):
  for a,b in zip(row,np.roll(row,-1)):
   key=tuple(sorted((a,b)))
   if key in edges:
    j,c=edges.pop(key);adj[i].append((j,c==a));adj[j].append((i,c==a))
   else:edges[key]=(i,a)
 assert not edges
 flip={0:False};stack=[0]
 while stack:
  i=stack.pop()
  for j,same in adj[i]:
   if j not in flip:flip[j]=flip[i]^same;stack.append(j)
 assert len(flip)==len(f) and not any(flip[i] for i in range(anchor))
 return np.array([row[::-1] if flip[i] else row for i,row in enumerate(f)])
def uv(key,q):
 x,y,z=q.T
 if key=='Shroud':
  side=1 if y.mean()>=0 else -1
  return np.c_[(5 if side==1 else 222)+1.09*x,59+.93*side*y]/1024
 if key=='Keel':
  sign=1 if y.mean()>=0 else -1
  top=np.cross(q[1]-q[0],q[2]-q[0])[2]>0
  return np.c_[440+.91*x,(90 if top else 56)+.35*sign*y]/1024
 if key.startswith('Eye'):return np.c_[945+1.35*(x-114),76+z]/1024
 return np.c_[645+1.33*x,77+1.37*z]/1024
def fit(key):
 roof=key=='Shroud';sel=K==key
 sel&=(V[T,0].max(1)>191) if roof else (V[T,0].min(1)>=175)
 used,inv=np.unique(T[sel],return_inverse=True);idx=dict(zip(used,range(len(used))))
 p=list(V[used]);f=list(inv.reshape(-1,3));n=len(f);u=list(U[sel])
 def face(*r):
  if len(set(r))==3:f.append(r)
 tip=len(p);p.append((0,0,0));rows=[]
 for x in ([55,92,115,128,136,144,152,165,174] if roof else [55,104,140,159,174]):
  row=[]
  for y,z in ring(x,roof):row.append(len(p));p.append((x,y,z))
  prev=rows[-1] if rows else [tip]*len(row)
  for j in range(len(row)):
   i=j-1;face(prev[i],row[i],row[j]);face(prev[i],row[j],prev[j])
  rows.append(row)
  if roof:
   for j in [0,2,3,4,8,9,10]:sharp.append([len(out)+prev[j],len(out)+row[j]])
 # Stitch the last folded section directly onto the original open edge.
 r=rows[-1]
 if roof:
  path=[(0,909),(1,778),(1,690),(2,690),(3,489),(4,1139),(5,1340),(5,1428),(6,1559),(6,1574),(7,1430),(7,1351),(7,1588),(8,1298),(9,648),(10,938),(10,701),(11,780),(0,924)]
 else:
  path=[(0,33),(1,34),(2,34),(3,3),(4,83),(4,114),(5,113),(6,112),(6,98),(7,18),(8,32),(9,32)]
 for (i,a),(j,b) in zip(path,path[1:]+path[:1]):
  face(r[i],idx[a],idx[b]);face(r[i],idx[b],r[j])
 f=orient(f,n);p=np.array(p)
 for row in f[n:]:
  coords=uv(key,p[row])
  if abs(np.linalg.det(coords[1:]-coords[0]))<1e-12:coords[2,1]+=.8/1024
  u.append(coords)
 add(key,p,f,u)
for key,a,b in spec['parts']:
 if key in ['Shroud','Keel']:fit(key)
 elif not key.startswith('Eye'):add(key,V[a:b],T[K==key]-a,U[K==key])
# Collapse only the study's oversampled lower folds. Reflect the same result to preserve symmetry.
with bpy.data.libraries.load(str(study/'nose-study.blend')) as (src,dst):dst.objects=['Near lower fold','Near spirit']
for o in dst.objects:
 bpy.context.scene.collection.objects.link(o);bpy.context.view_layer.objects.active=o
 light=o.name.endswith('spirit')
 if light:
  mod=o.modifiers.new('Simplify light backs','DECIMATE');mod.ratio=.58
  bpy.ops.object.modifier_apply(modifier=mod.name)
 if not light:
  for v in o.data.vertices:
   x,y,z=v.co*1040
   if x>171:
    z-=min(1,(x-171)/12)*min(6.2,max(0,z*.34))
    v.co.z=z/1040
   if x>180:
    a=min(1,(x-180)/46);v.co=((180+(x-180)*.8)/1040,(y*(1-a*.08))/1040,(z*(1-.65*a)+2*a)/1040)
  mod=o.modifiers.new('Reduce hidden and coplanar faces','DECIMATE');mod.ratio=.218
  bpy.ops.object.modifier_apply(modifier=mod.name)
 bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.triangulate(bm,faces=list(bm.faces));bm.to_mesh(o.data);bm.free()
 p=np.array([tuple(v.co*1040) for v in o.data.vertices]);p[p[:,0]<1]=0;f=np.array([tuple(t.vertices) for t in o.data.polygons])
 for sign in [-1,1]:
  key=('Eye' if light else 'NoseFold')+str(sign);v=p*[1,-sign,1];t=f[:,::-sign]
  add(key,v,t,[uv(key,v[row]) for row in t])
spec['parts']=parts;spec['sharp']=sharp
print('Triangles',len(tri));assert len(tri)<=6000
(D/'spec.json').write_text(json.dumps(spec,indent=1))
np.savez_compressed(D/'mesh.npz',V=out,T=tri,uv=maps,tags=tags)
