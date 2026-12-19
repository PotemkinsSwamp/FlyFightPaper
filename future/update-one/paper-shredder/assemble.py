"""Build a reference scene and the individual fit plates from exported mesh files."""
from pathlib import Path
import sys,json,math
import bpy
from mathutils import Vector,Matrix
here=Path(__file__).resolve().parent
sys.path.insert(0,str(here.parent/'assets'))
from pack import read_piece
out=here.parents[3]/'Vault'/'Shredder'
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
objects=[]
mat=bpy.data.materials.new('Paper')
mat.use_nodes=True
tex=mat.node_tree.nodes.new('ShaderNodeTexImage')
tex.image=bpy.data.images.load(str(out/'stock.png'))
tex.image.pack()
mat.node_tree.links.new(tex.outputs['Color'],mat.node_tree.nodes.get('Principled BSDF').inputs['Base Color'])
info=json.loads((out/'index.json').read_text())['parts']
info['Hull']=json.loads((out/'Hull.json').read_text())
def part(name,pose,mirror=1):
    p,n,uv,_,f=read_piece((out/(name+'.mesh')).read_bytes())
    def convert(point):
        a=pose@(Vector(point)+Vector(info[name]['center']))
        return (mirror*a.x,-a.z,a.y)
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata([convert(v) for v in p],[],(f if mirror==1 else f[:,::-1]).tolist())
    mesh.update()
    layer=mesh.uv_layers.new()
    for loop in mesh.loops:
        u,v=uv[loop.vertex_index]
        layer.data[loop.index].uv=(float(u),float(1-v))
    obj=bpy.data.objects.new(name,mesh)
    mesh.materials.append(mat)
    scene.collection.objects.link(obj)
    objects.append(obj)
part('Hull',Matrix.Identity(4))
def translate(x,y,z):return Matrix.Translation((x,y,z))
for side in (1,-1):
    basis=translate(-3.2,0,8.13)@Matrix.Rotation(math.radians(-119.5),4,'Y')
    part('Wing',basis,side)
    for z,name in ((.42,'Front'),(-.42,'Rear')):
        part(name,basis@translate(0,-.317,z)@Matrix.Rotation(.092,4,'Z'),side)
bpy.ops.object.camera_add()
cam=bpy.context.object
scene.camera=cam
cam.data.type='ORTHO'
scene.world=bpy.data.worlds.new("Sky")
scene.world.color=(.52,.70,.89)
scene.render.engine='CYCLES'
scene.cycles.samples=4
scene.cycles.use_denoising=True
scene.view_settings.view_transform='Standard'
scene.render.resolution_x=938
scene.render.resolution_y=490
scene.render.resolution_percentage=100
bpy.ops.object.light_add(type='SUN')
bpy.context.object.rotation_euler=(.32,.45,.42)
bpy.context.object.data.energy=2.0
def view(file,pos,target,width):
    cam.data.ortho_scale=width
    cam.location=Vector(pos)
    cam.rotation_euler=(Vector(target)-cam.location).to_track_quat('-Z','Y').to_euler()
    scene.render.filepath=str(out/(file+'.png'))
    bpy.ops.render.render(write_still=True)
for o in objects[1:]:o.hide_render=True
view('Spine',(-13,8,11),(0,-8,0),16.8)
view('Ejector',(6,-23,5),(0,-14,1),9.8)
for o in objects:o.hide_render=False
view('Full',(-20,21,18),(0,-9,.3),25)
view('Bottom',(22,26,-22),(0,-9,-.6),26)
view('Chase',(0,-41,12),(0,-9,.6),21)
bpy.ops.wm.save_as_mainfile(filepath=str(out/'Assembly.blend'))
