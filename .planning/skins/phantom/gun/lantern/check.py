"""Check both saved versions, including physical separation and interlocking of the two loops."""
import bpy as b,bmesh,numpy as np,json
from pathlib import Path
from mathutils.bvhtree import BVHTree
D=Path(__file__).resolve().parent
def check(o):
 m=o.data;bm=bmesh.new();bm.from_mesh(m);bm.faces.ensure_lookup_table()
 assert len(bm.faces)==296 and all(e.is_manifold and e.is_contiguous for e in bm.edges)
 assert all(v.is_manifold for v in bm.verts) and not o.modifiers
 uv=np.array([tuple(a.uv) for a in m.uv_layers.active.data]).reshape(-1,3,2)
 assert abs(np.linalg.det(uv[:,1:]-uv[:,0,None])).min()>1e-10
 comp={};count=0
 for f in bm.faces:
  if f.index in comp:continue
  stack=[f];vol=0
  while stack:
   h=stack.pop()
   if h.index in comp:continue
   comp[h.index]=count;v=[p.co for p in h.verts];vol+=v[0].dot(v[1].cross(v[2]))
   assert h.calc_area()>1e-12
   stack.extend(q for e in h.edges for q in e.link_faces)
  assert vol>0
  count+=1
 assert count==8
 tree=BVHTree.FromBMesh(bm);contacts=set()
 for i,j in tree.overlap(tree):
  if i>=j:continue
  if comp[i]!=comp[j]:contacts.add(tuple(sorted([comp[i],comp[j]])))
  else:assert set(bm.faces[i].verts)&set(bm.faces[j].verts)
 print('Contacts',contacts)
 assert contacts=={(0,1),(2,3),(3,4),(3,5),(3,6),(3,7)}
 # Count crossings of one centreline through the disk spanned by the other.
 v=np.array([tuple(p.co) for p in m.vertices])*1040
 a,c=v[16:96].reshape(2,10,4,3).mean(2)
 n=np.cross(a[1]-a[0],a[2]-a[0]);n/=np.linalg.norm(n)
 h=(c-a.mean(0))@n;inside=0
 for i in range(10):
  j=i-1
  if (h[i]>=0)==(h[j]>=0):continue
  p=c[i]+(c[j]-c[i])*h[i]/(h[i]-h[j])
  signs=np.cross(np.roll(a,-1,axis=0)-a,p-a)@n
  inside+=int(np.all(signs>=0) or np.all(signs<=0))
 assert inside==1
 bm.free()
assert len(b.context.scene.objects)==1
assert {i.name for i in b.data.images if i.packed_file}=={'color.png','glow.png'}
assert all(tuple(i.size)==(256,256) for i in b.data.images if i.packed_file)
check(b.context.scene.objects[0])
b.ops.object.select_all(action='DESELECT');b.ops.import_scene.fbx(filepath=str(D/'lantern.fbx'))
check(b.context.selected_objects[0]);print('Both meshes passed')
