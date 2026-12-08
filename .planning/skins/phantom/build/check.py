"""Reopen saved asset. Check each solid independently, ray visibility and temporary joint poses."""
import bpy,bmesh,json,numpy as np,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from pathlib import Path
D=Path(__file__).resolve().parent/'r01'
spec=json.loads((D/'spec.json').read_text());data=np.load(D/'mesh.npz')
o=bpy.data.objects['Phantom'];rig=o.parent;m=o.data
v=[p.co.copy() for p in m.vertices];f=[tuple(p.vertices) for p in m.polygons];tags=data['tags']
assert len(f)<=4000 and len(f)==len(tags) and np.allclose(np.array(v)*1040,data['V'],atol=.0001)
assert len([x for x in bpy.context.scene.objects if x.type=='MESH'])==1
assert len([i for i in bpy.data.images if i.packed_file])==5
assert all(abs(sum(g.weight for g in p.groups)-1)<1e-5 for p in m.vertices)
bm=bmesh.new();bm.from_mesh(m);assert all(e.is_manifold and e.is_contiguous for e in bm.edges)
errors=[]
for key,a,b in spec['parts']:
 ff=[tuple(j-a for j in f[i]) for i in np.where(tags==key)[0]]
 tree=BVHTree.FromPolygons(v[a:b],ff,all_triangles=True)
 bad=[(i,j) for i,j in tree.overlap(tree) if i<j and not set(ff[i])&set(ff[j])]
 if bad:errors.append((key,len(bad)))
 vol=sum(v[i+a].dot(v[j+a].cross(v[k+a])) for i,j,k in ff)/6
 assert vol>0,(key,vol)
print('self intersections',errors)
tree=BVHTree.FromPolygons(v,f,all_triangles=True)
for j,p in enumerate(spec['mounts']):
 pt=Vector(p)/1040;hit=tree.ray_cast(pt+Vector((0,0,-1)),(0,0,1));print('mount',j,tags[hit[2]],round(hit[0].z*1040,2),'marker',p[2])
for name,view in [('rear',Vector((.799,0,.602))),('chase',None)]:
 for side in [-1,1]:
  seen=[]
  for x in range(214,586 if side<0 else 529):
   q=Vector((x,25*side,30+.037*(x-200)))/1040
   origin=q+view*2 if view else Vector((2.2,0,.7))
   h=tree.ray_cast(origin,q-origin)
   if h[2]!=None and tags[h[2]].startswith('Rail'):seen.append(x)
  print(name,side,[(g[0],g[-1]) for g in np.split(seen,np.where(np.diff(seen)>1)[0]+1) if len(g)])
def posed():
 bpy.context.view_layer.update();ev=o.evaluated_get(bpy.context.evaluated_depsgraph_get());return np.array([tuple(v.co) for v in ev.data.vertices])
base=posed();fixed=np.array([i for k,a,b in spec['parts'] if k not in spec['bones'] and k not in ['WingL','WingR'] for i in range(a,b)])
assert len(rig.pose.bones)==15
for bone in rig.pose.bones:
 if bone.name=='Root':continue
 bone.rotation_mode='XYZ';bone.rotation_euler.x=.18;delta=np.linalg.norm(posed()-base,axis=1);assert delta.max()>.0001 and delta[fixed].max()<1e-7,bone.name
 bone.rotation_euler.x=0
assert np.max(abs(posed()-base))<1e-7
print('14 pose tests passed',len(f),np.ptp(np.array(v),axis=0)*16.8)
assert not errors
