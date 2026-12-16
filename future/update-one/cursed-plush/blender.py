"""Load baked game meshes with the same UVs and split pivots into a packed Blender file."""
import bpy,json
from pathlib import Path
from mathutils import Vector
here=Path(__file__).resolve().parent
out=here.parents[3]/'Vault'/'PlushReview'
data=json.loads((out/'parts.json').read_text())
names=json.loads((here/'map.json').read_text())['pieces']
bpy.ops.wm.read_factory_settings(use_empty=True)
m=bpy.data.materials.new("Cursed Plush | brushed velvet")
m.use_nodes=True
tree=m.node_tree
shader=tree.nodes.get("Principled BSDF")
for index,(key,file) in enumerate([("Base Color","Plush"),("Metallic","Metal"),("Roughness","Soft"),("Normal","Pile")]):
    t=tree.nodes.new("ShaderNodeTexImage")
    t.location=(-710,350-index*290)
    t.image=bpy.data.images.load(str(here/(file+".png")))
    if file!="Plush":t.image.colorspace_settings.name="Non-Color"
    t.image.pack()
    source=t.outputs[0]
    if file=="Pile":
        norm=tree.nodes.new("ShaderNodeNormalMap")
        norm.location=(-290,-450)
        tree.links.new(source,norm.inputs["Color"])
        source=norm.outputs[0]
    tree.links.new(source,shader.inputs[key])
pivots=dict(body=(232.5,0,0),jaw=(208,0,20),crown=(188,0,19),grin=(160.68,0,19.4),earL=(181,-22,54),earR=(181,22,54),heart=(238,0,53),tongue=(183,0,16),button=(154.9,24.5,39.6),pull=(160,-44,18),leftLip=(325,-8,28),rightLip=(325,8,28),lining=(322,0,24))
s=16.83/465
for name,pivot in pivots.items():
    mesh=bpy.data.meshes.new(name)
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    obj.location=(Vector(pivot)-Vector(pivots['body']))*s
    verts,faces,uv,groups=[],[],[],{}
    for num,b,v,t,tex in data:
        if b!=name:continue
        offset=len(verts)
        verts.extend([(Vector(a)-Vector(pivot))*s for a in v])
        groups.setdefault(num,[]).extend(range(offset,len(verts)))
        faces.extend([[j+offset for j in tri] for tri in t])
        uv.extend([(u,1-y) for tri in tex for u,y in tri])
    mesh.from_pydata(verts,[],faces)
    layer=mesh.uv_layers.new(name='Pattern')
    for j,a in enumerate(uv):layer.data[j].uv=a
    for k,indices in groups.items():
        obj.vertex_groups.new(name=f"{k:02} "+names[k-1]["name"]).add(indices,1.0,'REPLACE')
    for face in mesh.polygons:face.use_smooth=True
    mesh.materials.append(m)
    assert len(faces)>0 and not mesh.validate(),name
    mesh.update()
assert sum(len(ob.data.polygons) for ob in bpy.context.scene.objects)<=8000
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/'Cursed Plush.blend'))
