import bpy as b,bmesh,numpy as np,sys
from pathlib import Path

D=Path(__file__).resolve().parent
b.ops.wm.read_factory_settings(use_empty=True)
b.ops.import_scene.fbx(filepath=str(D.parents[1]/'roblox/dragon.fbx'))
V=[];T=[];U=[];K=[]
for o in list(b.context.scene.objects):
 m=o.data
 for f in m.loop_triangles:
  T.append(np.array(f.vertices)+len(V));U.append([tuple(m.uv_layers.active.data[j].uv) for j in f.loops]);K.append(o.name)
 for v in m.vertices:
  x,y,z=o.matrix_world@v.co;V.append([.5+y/.084,-x/.084,z/.084])
 b.data.objects.remove(o,do_unlink=True)
np.savez_compressed(D/'source.npz',v=V,t=T,u=U,k=K)
import subprocess;subprocess.run(['python','-B',str(D/'solids.py')],check=True)
data=np.load(D/'solids.npz');V=data['v'];T=data['t']
m=b.data.meshes.new('copy');m.from_pydata(V,[],T);o=b.data.objects.new('copy',m);b.context.collection.objects.link(o);b.context.view_layer.objects.active=o;o.select_set(True)
bm=bmesh.new();bm.from_mesh(m);bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=.000001);bmesh.ops.delete(bm,geom=[a for a in bm.verts if not a.link_faces],context="VERTS");bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(m);bm.free()
m.remesh_voxel_size=float(sys.argv[-1]);m.use_remesh_preserve_volume=False
b.ops.object.voxel_remesh()
bm=bmesh.new();bm.from_mesh(m)
# Keep the connected exterior and remove isolated fragments.
def largest():
 unseen=set(bm.verts);parts=[]
 while unseen:
  stack=[unseen.pop()];g=[]
  while stack:
   a=stack.pop();g.append(a)
   for e in a.link_edges:
    j=e.other_vert(a)
    if j in unseen:unseen.remove(j);stack.append(j)
  parts.append(g)
 print('components',sorted(map(len,parts),reverse=True)[:12])
 keep=set(max(parts,key=len));bmesh.ops.delete(bm,geom=list(set(bm.verts)-keep),context='VERTS')
largest();bmesh.ops.smooth_vert(bm,verts=list(bm.verts),factor=.65,use_axis_x=True,use_axis_y=True,use_axis_z=True);bm.to_mesh(m);bm.free();m.update()
mod=o.modifiers.new('Reduce','DECIMATE');mod.ratio=598/len(m.loop_triangles);mod.use_collapse_triangulate=True
for a in m.vertices:a.co.z*=2.4;a.co.y*=1.6
m.update()
b.ops.object.modifier_apply(modifier=mod.name)
v=np.array([tuple(a.co) for a in m.vertices])/[1,1.6,2.4];t=np.array([tuple(f.vertices) for f in m.loop_triangles])
wing=(abs(v[:,1])>.09)&(v[:,0]>.36)&(v[:,0]<.82)
v[wing,2]=-.040+(v[wing,2]+.039)*1.09
from mathutils.bvhtree import BVHTree
tree=BVHTree.FromPolygons(v,t,all_triangles=True)
bad=[(i,j) for i,j in tree.overlap(tree) if i<j and not set(t[i])&set(t[j])]
print('crossings',len(bad),v[t[[i for i,j in bad[:4]]]].mean(1))
print(len(t),v.min(0),v.max(0),len(v))
np.savez_compressed(D/'low.npz',v=v,t=t)
