import bpy as b,bmesh,numpy as np,json
from pathlib import Path
from mathutils.bvhtree import BVHTree
D=Path(__file__).resolve().parent
def check(o):
 m=o.data;bm=bmesh.new();bm.from_mesh(m);bm.faces.ensure_lookup_table();bm.faces.index_update()
 assert all(e.is_manifold and e.is_contiguous for e in bm.edges)
 assert all(v.is_manifold for v in bm.verts)
 assert all(f.calc_area()>1e-9 for f in bm.faces) and len(bm.faces)<300
 uv=np.array([tuple(a.uv) for a in m.uv_layers.active.data]).reshape(-1,3,2)
 assert np.min(abs(np.linalg.det(uv[:,1:]-uv[:,0,None])))>1e-10
 ids={};count=0
 for f in bm.faces:
  if f.index in ids:continue
  stack=[f];vol=0
  while stack:
   h=stack.pop()
   if h.index in ids:continue
   ids[h.index]=count;v=[p.co for p in h.verts];vol+=v[0].dot(v[1].cross(v[2]))
   stack.extend(q for e in h.edges for q in e.link_faces)
  assert vol>0
  count+=1
 tree=BVHTree.FromBMesh(bm);adj=[set() for _ in range(count)];bad=[]
 for i,j in tree.overlap(tree):
  if ids[i]!=ids[j]:adj[ids[i]].add(ids[j])
  elif i<j and not set(bm.faces[i].verts)&set(bm.faces[j].verts):bad.append((i,j))
 seen={0}
 for _ in adj:seen.update(set.union(*(adj[j] for j in seen)))
 assert not bad and len(seen)==count,(o.name,bad[:5],adj)
 bm.free()
assert len(b.context.scene.objects)==36
assert {i.name for i in b.data.images if i.packed_file}=={'color.png','glow.png'}
assert all(tuple(i.size)==(512,512) for i in b.data.images if i.packed_file)
assert sum(not c.hide_viewport for c in b.context.scene.collection.children)==1
assert len(list((D/'fbx').glob('*.fbx')))==12
for o in b.context.scene.objects:check(o)
print('36 fitted meshes passed')
for p in sorted((D/'fbx').glob('*.fbx')):
 b.ops.object.select_all(action='DESELECT');b.ops.import_scene.fbx(filepath=str(p))
 o=b.context.selected_objects[0];check(o);b.data.objects.remove(o,do_unlink=True)
print('FBX checks passed')
