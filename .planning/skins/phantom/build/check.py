"""Reopen saved asset. Check each solid independently, ray visibility and temporary joint poses."""
import bpy,bmesh,json,numpy as np,math
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from pathlib import Path
D=Path(__file__).resolve().parent/'r02'
spec=json.loads((D/'spec.json').read_text());data=np.load(D/'mesh.npz')
o=bpy.data.objects['Phantom'];rig=o.parent;m=o.data
v=[p.co.copy() for p in m.vertices];f=[tuple(p.vertices) for p in m.polygons];tags=data['tags']
assert len(f)<=6000 and len(f)==len(tags) and np.allclose(np.array(v)*1040,data['V'],atol=.0001)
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
 pt=Vector(p)/1040;hit=tree.ray_cast(pt+Vector((0,0,-1)),(0,0,1));assert tags[hit[2]] in ('WingL','WingR') and 0<hit[0].z*1040-p[2]<3;print('mount',j,tags[hit[2]],round(hit[0].z*1040,2),'marker',p[2])
for name,view in [('rear',Vector((.799,0,.602))),('chase',None)]:
 for side in [-1,1]:
  seen=[]
  for x in range(204,591 if side<0 else 543):
   q=Vector((x,25*side,23+.036*(x-200)))/1040
   origin=q+view*2 if view else Vector((2.2,0,.7))
   h=tree.ray_cast(origin,q-origin)
   if h[2]!=None and tags[h[2]].startswith('Rail'):seen.append(x)
  print(name,side,[(g[0],g[-1]) for g in np.split(seen,np.where(np.diff(seen)>1)[0]+1) if len(g)])
def posed():
 bpy.context.view_layer.update();ev=o.evaluated_get(bpy.context.evaluated_depsgraph_get());return np.array([tuple(v.co) for v in ev.data.vertices])
base=posed();fixed=np.array([i for k,a,b in spec['parts'] if k.removesuffix('Flap') not in spec['bones'] and k not in ['WingL','WingR'] for i in range(a,b)])
assert len(rig.pose.bones)==15
for bone in rig.pose.bones:
 if bone.name=='Root':continue
 bone.rotation_mode='XYZ';bone.rotation_euler.x=.18;delta=np.linalg.norm(posed()-base,axis=1);assert delta.max()>.0001 and delta[fixed].max()<1e-7,bone.name
 bone.rotation_euler.x=0
assert np.max(abs(posed()-base))<1e-7
print('14 pose tests passed',len(f),np.ptp(np.array(v),axis=0)*16.8)
assert not errors
# Compare the saved bind transforms and marker locations, not only their source arrays.
previous=D.parent/'r01/model.blend'
with bpy.data.libraries.load(str(previous)) as (src,dst):
 dst.objects=[n for n in src.objects if n=='Phantom rig' or n.startswith(('Gun','Float'))]
oldrig=next(x for x in dst.objects if x.type=='ARMATURE')
assert set(oldrig.data.bones.keys())==set(rig.data.bones.keys())
for b in oldrig.data.bones:
 new=rig.data.bones[b.name]
 assert np.allclose(b.matrix_local,new.matrix_local,atol=1e-7) and np.allclose(b.tail_local,new.tail_local,atol=1e-7)
for e in dst.objects:
 if e.type=='EMPTY':
  new=bpy.context.scene.objects[e.name.split('.')[0]]
  assert np.allclose(e.matrix_basis,new.matrix_basis,atol=1e-7) and np.allclose(e.matrix_parent_inverse,new.matrix_parent_inverse,atol=1e-7) and e.parent.name.split('.')[0]==new.parent.name
assert len(dst.objects)==9
old=np.load(D.parent/'r01/mesh.npz')['V']
assert np.allclose(np.array(v).min(0)*1040,old.min(0),atol=.001) and np.allclose(np.array(v).max(0)*1040,old.max(0),atol=.001)
assert all(p.use_smooth for p in m.polygons)
# For each visible metal sample, a ray to the cloth must miss it through a hole.
hood=BVHTree.FromPolygons(v,[f[i] for i in np.where(tags=='Shroud')[0]],all_triangles=True)
visible=covered=0;violations=[]
for side in [-1,1]:
 for x in range(204,591 if side<0 else 543):
  for offset in [-2,0,2]:
   p=Vector((x,25*side+offset,23+.036*(x-200)))/1040
   h=hood.ray_cast(p+Vector((0,0,1)),(0,0,-1))
   if h[0] is None:visible+=1
   else:
    covered+=1
    if h[0].z*1040<p.z*1040+2.55:violations.append((side,x,offset))
print('15 bones, 8 markers and bounds match. Hood samples',covered,'open',visible,'protrusions',len(violations),violations[:4])
assert not violations
