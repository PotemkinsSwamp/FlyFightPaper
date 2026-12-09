import bpy,bmesh
from mathutils.bvhtree import BVHTree
from pathlib import Path
import json
D=Path(__file__).resolve().parent
trees=[];report={}
for o in bpy.context.scene.objects:
 if o.type!='MESH':continue
 bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.triangulate(bm,faces=list(bm.faces))
 bm.faces.ensure_lookup_table();bm.faces.index_update()
 tree=BVHTree.FromBMesh(bm)
 bad=[(i,j) for i,j in tree.overlap(tree) if i<j and not set(bm.faces[i].verts)&set(bm.faces[j].verts)]
 report[o.name]=dict(triangles=len(bm.faces),open=sum(not e.is_manifold or not e.is_contiguous for e in bm.edges),degenerate=sum(f.calc_area()<1e-13 for f in bm.faces),intersections=len(bad),volume=bm.calc_volume(signed=True))
 print(o.name,report[o.name])
 if bad:print([tuple(round(v*1040,2) for v in bm.faces[i].calc_center_median()) for i,j in bad[:8]])
 trees.append(tree)
report['crossings']=len(trees[0].overlap(trees[1]));print('crossings',report['crossings'])
assert not report['crossings']
for v in list(report.values())[:2]:assert v['volume']>0 and not (v['open']+v['degenerate']+v['intersections'])
assert not any(o.data.uv_layers for o in bpy.context.scene.objects if o.type=='MESH')
(D/'checks.json').write_text(json.dumps(report,indent=2))
