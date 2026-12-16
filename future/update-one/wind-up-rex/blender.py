"""Build the editable three-object master with pivots, independent of Studio."""
import bpy, json, re
from pathlib import Path
from mathutils import Vector
here=Path(__file__).resolve().parent
out=here.parents[3]/'Vault'/'RexCheck'
objects=json.loads((out/'parts.json').read_text())
cards=json.loads(re.search(r'application/json">([^<]+)</script>',(here/'measure.html').read_text())[1])['pieces']
cards.extend(dict(name=s) for s in ['Raised screw','Red return','Root tab','Bracket foot'])
bpy.ops.wm.read_factory_settings(use_empty=True)
mat=bpy.data.materials.new('Rex | lacquered tin')
mat.use_nodes=True
tree=mat.node_tree
surface=tree.nodes.get('Principled BSDF')
image=tree.nodes.new('ShaderNodeTexImage')
image.image=bpy.data.images.load(str(here/'Tin.png'))
image.image.pack()
tree.links.new(image.outputs['Color'],surface.inputs['Base Color'])
surface.inputs['Metallic'].default_value=.32
surface.inputs['Roughness'].default_value=.4
s=16.83/479
for label,org in [('Body',(239.5,0,0)),('Jaw',(132,0,-10)),('Key',(262,0,37))]:
    mesh=bpy.data.meshes.new(label)
    obj=bpy.data.objects.new(label,mesh)
    bpy.context.collection.objects.link(obj)
    obj.location=(Vector(org)-Vector((239.5,0,0)))*s
    verts,faces,tex,groups=[],[],[],[]
    for num,k,vs,fs,uv in objects:
        if label!=k: continue
        start=len(verts)
        groups.append((num,list(range(start,start+len(vs)))))
        verts.extend([(Vector(v)-Vector(org))*s for v in vs])
        faces.extend([[i+start for i in f] for f in fs])
        tex.extend([(u,1-v) for face in uv for u,v in face])
    mesh.from_pydata(verts,[],faces)
    layer=mesh.uv_layers.new(name="Tin")
    for i,p in enumerate(tex): layer.data[i].uv=p
    for n,index in groups:
        group=obj.vertex_groups.new(name=f"{n:02} "+cards[n-1]['name'])
        group.add(index,1.0,'REPLACE')
    mesh.materials.append(mat)
    assert not mesh.validate(),label
    mesh.update()
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/'Wind-Up Rex.blend'))
