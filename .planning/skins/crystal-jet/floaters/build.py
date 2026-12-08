"""One loose double-ended crystal, reused at all six markers."""
import bpy,math
from pathlib import Path
from mathutils import Vector
D=Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene;sc.render.engine='CYCLES';sc.cycles.samples=12
sc.view_settings.view_transform='Standard'
sc.world=bpy.data.worlds.new('Sky');sc.world.color=(.22,.58,.90)
def add(name,data):
 o=bpy.data.objects.new(name,data);sc.collection.objects.link(o);return o
v=[(-.5,0,0),(.5,0,0)]
for x,r in [(-.12,.14),(.08,.128)]:
 for i in range(8):
  a=i*math.pi/4;v.append((x,r*math.cos(a),r*math.sin(a)))
faces=[]
for i in range(8):
 a=2+i;b=2+(i+1)%8
 faces.extend([(0,b,a),(a,b,b+8),(a,b+8,a+8),(1,a+8,b+8)])
me=bpy.data.meshes.new('Loose crystal');me.from_pydata(v,[],faces);me.update()
o=add('Loose crystal',me);o['Glow']=True;uv=me.uv_layers.new()
for j,f in enumerate(me.polygons):
 for k in f.loop_indices:
  x=v[me.loops[k].vertex_index][0]
  uv.data[k].uv=(.02+.96*(x+.5),(j+.5)/32+.009*v[me.loops[k].vertex_index][2]/.14)
mat=bpy.data.materials.new('Violet and ice');mat.use_nodes=True;me.materials.append(mat)
nt=mat.node_tree;bs=nt.nodes['Principled BSDF']
for j,name in enumerate(['color','glow']):
 t=nt.nodes.new('ShaderNodeTexImage');t.location=(-450,200-j*400)
 t.image=bpy.data.images.load(str(D/('crystal-'+name+'.png')))
 if j:t.image.colorspace_settings.name='Non-Color'
 t.image.pack();t.image.filepath='//crystal-'+name+'.png'
 for target in (['Emission Strength'] if j else ['Base Color','Emission Color']):nt.links.new(t.outputs[0],bs.inputs[target])
cam=add('Camera',bpy.data.cameras.new('Camera'));sc.camera=cam;cam.location=(-.72,-2,1.25)
cam.rotation_euler=(-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=1.22
sun=add('Sun',bpy.data.lights.new('Sun','SUN'));sun.data.energy=1.3;sun.rotation_euler=(.45,0,-.6)
sc.render.resolution_x=960;sc.render.resolution_y=540;sc.render.resolution_percentage=100
sc.render.filepath='//preview.png';bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(D/'crystal.blend'))
sc.render.filepath=str(D/'preview.png');bpy.ops.render.render(write_still=True)
