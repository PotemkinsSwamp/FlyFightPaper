"""Read the finished Mech UVs and Claude's two original FBX trail pieces."""
import sys
from pathlib import Path
import bpy
import numpy as np

root=Path(__file__).resolve().parents[5]/'.planning/skins'
out=Path(sys.argv[-1])

def export(name,obj,normalize=False):
    mesh=obj.data
    mesh.calc_loop_triangles()
    v=np.array([tuple(obj.matrix_world@p.co) for p in mesh.vertices])
    if normalize:
        v-=(v.max(0)+v.min(0))/2
        v/=np.ptp(v,axis=0).max()
    faces=[tuple(t.vertices) for t in mesh.loop_triangles]
    uv=np.full((len(faces),3,2),.5) if normalize else np.array([
        [tuple(mesh.uv_layers.active.data[j].uv) for j in t.loops] for t in mesh.loop_triangles])
    np.savez(out/(name+'.npz'),V=v,T=faces,uv=uv)
    print(name,len(faces),v.min(0),v.max(0))

with bpy.data.libraries.load(str(root/'mech/build/whole-20/model.blend')) as (src,dst):
    dst.objects=['skin']
export('mech',dst.objects[0])
for name in ('nut','screw_bolt'):
    bpy.ops.import_scene.fbx(filepath=str(root/'trails/pieces'/(name+'.fbx')))
    obj,=[o for o in bpy.context.selected_objects if o.type=='MESH']
    export(name,obj,True)
