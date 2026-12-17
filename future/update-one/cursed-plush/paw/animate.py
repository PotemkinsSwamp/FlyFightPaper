"""Pack the game meshes, cloth and wrist flip into a small editable Blender rig."""
import bpy,json,math
from pathlib import Path
here=Path(__file__).resolve().parent
out=here.parents[4]/'Vault'/'PlushReview'/'Paw'
parts=json.loads((out/'parts.json').read_text())
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.render.fps=60
scene.frame_end=120
def obj(name,mesh=None):
    ob=bpy.data.objects.new(name,mesh)
    scene.collection.objects.link(ob)
    return ob
pivot=obj("Loose wrist")
pivot.empty_display_size=.08
texture=bpy.data.images.load(str(here/'Fleece.png'))
texture.pack()
poses=json.loads((here/'pieces.json').read_text())['poses']
for name in ('Cuff','Paw','Pulse'):
    mesh=bpy.data.meshes.new(name)
    ob=obj(name,mesh)
    if name!='Cuff':ob.parent=pivot
    verts,faces,uv=[],[],[]
    for i,b,v,t,coords in parts:
        if name!=b: continue
        base=len(verts)
        verts.extend((x,-z,y) for x,y,z in v)
        faces.extend([base+j for j in tri] for tri in t)
        uv.extend((u,1-v) for tri in coords for u,v in tri)
    mesh.from_pydata(verts,[],faces)
    if name=='Paw':
        ob.shape_key_add(name='Rest',from_mix=False)
        keys=[]
        for stage in poses[1:]:
            key=ob.shape_key_add(name=stage,from_mix=False)
            xyz=next(v for _,b,v,_,_ in parts if b==stage)
            for p,(x,y,z) in zip(key.data,xyz):p.co=(x,-z,y)
            keys.append(key)
    layer=mesh.uv_layers.new(name='Fleece')
    for i,coord in enumerate(uv):layer.data[i].uv=coord
    for poly in mesh.polygons:poly.use_smooth=True
    assert not mesh.validate()
    mat=bpy.data.materials.new(name)
    mat.use_nodes=True
    node=mat.node_tree.nodes.new('ShaderNodeTexImage')
    node.image=texture
    shader=mat.node_tree.nodes.get("Principled BSDF")
    mat.node_tree.links.new(node.outputs[0],shader.inputs["Base Color"])
    shader.inputs["Roughness"].default_value=.85
    mesh.materials.append(mat)
    if name=='Pulse':
        shader.inputs["Emission Color"].default_value=(.9,.07,.92,1)
        glow=shader.inputs["Emission Strength"]
def smooth(x):
    t=max(0,min(1,x))
    return t*t*(3-2*t)
for frame in range(1,121):
    now=frame/60
    age=now-max([s for s in [.6,.79,.98] if s<=now] or [-5])
    a=smooth((now-.6)/.108)*(1-smooth((age-.22)/.26))
    pivot.location=(0,.064+.105*a,-.704-.009*a)
    progress=smooth((a-.08)/.8)*len(keys)
    for i,key in enumerate(keys,1):
        key.value=max(0,1-abs(progress-i))
        key.keyframe_insert('value',frame=frame)
    pivot.rotation_euler=(-(math.pi+.065)*(1-a)+.079*math.sin(now*3)*(1-a),-.085*math.sin(now*2.49)*(1-a),0)
    for key in ['location','rotation_euler']:pivot.keyframe_insert(key,frame=frame)
    glow.default_value=2*a*max(0,1-max(0,age-.108)/.122)
    glow.keyframe_insert('default_value',frame=frame)
scene.frame_set(1)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/'Plush Paw.blend'))
