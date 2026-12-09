"""Run inside Blender. Read the approved floating pieces and their exact mount transforms."""
import bpy, bmesh, sys, numpy as np
from pathlib import Path
from mathutils import Matrix
root=Path(__file__).resolve().parents[5]
out=Path(sys.argv[-1])
phantom=sys.argv[-2]=="phantom"
sys.path.insert(0,str(root/'tools/art'))
from trail_pieces import rough_crystal

def objects(path):
    with bpy.data.libraries.load(str(path)) as (src,dst):
        dst.objects=src.objects
    return dst.objects

def save(name,mesh,transforms):
    mesh.calc_loop_triangles()
    vertices,faces,uv=[],[],[]
    for mat in transforms:
        start=len(vertices)
        vertices.extend(tuple(mat@v.co) for v in mesh.vertices)
        for tri in mesh.loop_triangles:
            faces.append([start+i for i in tri.vertices])
            uv.append([tuple(mesh.uv_layers.active.data[i].uv) if mesh.uv_layers.active else (.5,.5) for i in tri.loops])
    v=np.array(vertices)
    print(name,len(faces),v.min(0),v.max(0))
    np.savez(out/(name+'.npz'),V=v,T=faces,uv=uv)

name,skin,r,asset,count=(('flames','phantom','r11','flame',4) if phantom else
                         ('stones','crystal-jet','r09','crystal',6))
folder=root/'.planning/skins'/skin
markers=[o for o in objects(folder/'build'/r/'model.blend') if o.name.startswith('Float')]
assert len(markers)==count
ob,=[o for o in objects(folder/'floaters'/(asset+'.blend')) if o.type=='MESH']
save(name,ob.data,[m.matrix_basis@Matrix.Scale(m.get('PreviewLength',1),4) for m in markers])
if phantom:
    save('wisp',ob.data,[Matrix.Identity(4)])
else:
    bm=bmesh.new()
    rough_crystal(bm)
    mesh=bpy.data.meshes.new('chip')
    bm.to_mesh(mesh)
    save('chip',mesh,[Matrix.Identity(4)])
