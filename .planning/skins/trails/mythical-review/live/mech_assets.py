"""Read the finished Mech or Rocket mesh with its original UVs."""
import sys
from pathlib import Path
import bpy
import numpy as np

root=Path(__file__).resolve().parents[5]/'.planning/skins'
out=Path(sys.argv[-1])

def export(name,obj):
    mesh=obj.data
    mesh.calc_loop_triangles()
    v=np.array([tuple(obj.matrix_world@p.co) for p in mesh.vertices])
    faces=[tuple(t.vertices) for t in mesh.loop_triangles]
    uv=np.array([
        [tuple(mesh.uv_layers.active.data[j].uv) for j in t.loops] for t in mesh.loop_triangles])
    np.savez(out/(name+'.npz'),V=v,T=faces,uv=uv)
    print(name,len(faces),v.min(0),v.max(0))

skin=sys.argv[-2]
folder={'mech':'mech/build/whole-20','rocket':'rocket/build/whole-06'}[skin]
with bpy.data.libraries.load(str(root/folder/'model.blend')) as (src,dst):
    dst.objects=['skin']
export(skin,dst.objects[0])
