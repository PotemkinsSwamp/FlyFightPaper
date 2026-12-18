"""Extract the Crane's measured gun flowers without tabs and stems. Blender background."""
from pathlib import Path
import ast
import json
import math
import struct
import bmesh
import numpy as np

HERE=Path(__file__).resolve().parent
CRANE=HERE.parents[3]/'.planning/skins/crane/gun/stem'
outline=json.loads((CRANE/'petal.json').read_text())
# Only reuse the geometry routine. Do not run the original scene export.
src=ast.parse((CRANE/'build.py').read_text())
shape_fn,=[n for n in src.body if isinstance(n,ast.FunctionDef) and n.name=='shape']
exec(compile(ast.Module([shape_fn],type_ignores=[]),'crane_bloom','exec'))

def export(stage,name):
    verts,faces,uv,offset,count=shape(stage,(0,0))
    bm=bmesh.new()
    # In the fold rig the blossom faces local +Y. Blender +Z becomes -Z here.
    points=[bm.verts.new((x,y,-z)) for x,y,z in verts[:count]]
    for i,ids in enumerate(faces):
        if min(ids)>=count: continue
        assert max(ids)<count
        f=bm.faces.new([points[j] for j in ids])
        f.index=i
    assert all(e.is_manifold for e in bm.edges)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
    bm.normal_update()
    bm.verts.index_update()
    assert bm.calc_volume(signed=True)>0
    assert len(bm.faces)==(100 if stage==0 else 230)
    xyz=np.array([list(v.co) for v in points])
    center=(xyz.max(axis=0)+xyz.min(axis=0))/2
    scale=1/(xyz.max(axis=0)-xyz.min(axis=0)).max()
    with (HERE/(name+'.mesh')).open('wb') as file:
        file.write(b'version 2.00\n'+struct.pack('<HBBII',12,36,12,len(bm.faces)*3,len(bm.faces)))
        for f in bm.faces:
            for v in f.verts:
                j=faces[f.index].index(v.index)
                u,w=uv[f.index][j]
                file.write(struct.pack('<8f4B',*((xyz[v.index]-center)*scale),*f.normal,u,1-w,255,255,255,255))
        for i in range(0,len(bm.faces)*3,3):
            file.write(struct.pack('<III',i,i+1,i+2))
    print(name,len(bm.faces),'triangles')
    bm.free()

for i,name in enumerate(('Bud','Half','Bloom')):
    export(i,name)
