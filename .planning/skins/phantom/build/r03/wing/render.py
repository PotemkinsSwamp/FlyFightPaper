"""Isolated left wing only. No whole-plane assembly or body save."""
import bpy,bmesh,numpy as np,math
from pathlib import Path
from mathutils import Vector
D=Path(__file__).resolve().parent
m=np.load(D/'wing.npz');v=m['V']/1040;t=m['T'];u=m['uv'];tags=m['tags']
bpy.ops.wm.read_factory_settings(use_empty=True);s=bpy.context.scene
s.render.engine='CYCLES';s.cycles.samples=20;s.cycles.max_bounces=1;s.cycles.use_denoising=True
s.view_settings.view_transform='Standard';s.render.film_transparent=True;s.render.image_settings.color_mode='RGBA';s.render.resolution_percentage=100
s.world=bpy.data.worlds.new('Daylight');s.world.use_nodes=True;s.world.node_tree.nodes['Background'].inputs[0].default_value=(.65,.74,.83,1)
bpy.ops.object.light_add(type='SUN',rotation=(.45,-.55,.3));sun=bpy.context.object;sun.data.energy=1.6;sun.data.angle=.4
bpy.ops.object.camera_add();cam=s.camera=bpy.context.object;cam.data.clip_start=.0001;cam.data.type='ORTHO'
me=bpy.data.meshes.new('Left wing');me.from_pydata(v,[],t);me.update()
bm=bmesh.new();bm.from_mesh(me);assert all(e.is_manifold and e.is_contiguous for e in bm.edges)
assert min(f.calc_area() for f in bm.faces)>0
for f in bm.faces:f.smooth=tags[f.index]=='Cloth'
for e in bm.edges:e.smooth=e.calc_face_angle()<1.03 or all(v.index<len(m["root"]) for v in e.verts)
bm.to_mesh(me);me.update()
uv=me.uv_layers.new(name='Baked');uv.data.foreach_set('uv',u.astype('f').ravel())
uv2=me.uv_layers.new(name='Cloth scale',do_init=False);uv2.data.foreach_set('uv',(m['cloth_uv']/256).astype('f').ravel())
me.uv_layers.active_index=0;uv=me.uv_layers[0];uv.active_render=True
o=bpy.data.objects.new('Phantom left wing study',me);s.collection.objects.link(o)
mat=bpy.data.materials.new('Worn teal cloth');mat.use_nodes=True;mat.cycles.emission_sampling='NONE';me.materials.append(mat)
nt=mat.node_tree;bs=nt.nodes['Principled BSDF'];bs.inputs['Specular IOR Level'].default_value=.09
nodes={}
for i,k in enumerate(['color','glow','rough','metal','normal','checker']):
 im=bpy.data.images.load(str(D/(k+'.png')))
 if k not in ['color','checker']:im.colorspace_settings.name='Non-Color'
 im.pack();im.filepath='//'+k+'.png';node=nt.nodes.new('ShaderNodeTexImage');node.image=im;node.location=(-720,470-i*310);nodes[k]=node;src=node.outputs[0]
 if k=='color':
  for key in ['Base Color','Emission Color']:nt.links.new(src,bs.inputs[key])
 elif k=='glow':
  mul=nt.nodes.new('ShaderNodeMath');mul.operation='MULTIPLY';mul.inputs[1].default_value=1.65;mul.location=(-310,30);nt.links.new(src,mul.inputs[0]);nt.links.new(mul.outputs[0],bs.inputs['Emission Strength'])
 elif k=='normal':
  nm=nt.nodes.new('ShaderNodeNormalMap');nm.location=(-300,-520);nm.uv_map='Baked';nt.links.new(src,nm.inputs['Color']);nt.links.new(nm.outputs[0],bs.inputs['Normal'])
 elif k!='checker':nt.links.new(src,bs.inputs['Roughness' if k=='rough' else 'Metallic'])
nt.nodes.active=nodes['color']
def look(direction,scale,to=(.36,-.245,.007)):
 cam.location=Vector(to)+Vector(direction);cam.rotation_euler=(Vector(to)-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.ortho_scale=scale
def shoot(name,w,h):
 s.render.resolution_x=w;s.render.resolution_y=h;s.render.filepath=str(D/(name+'.png'));bpy.ops.render.render(write_still=True)
look((4,0,3.015),.443)
bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
for area in bpy.context.screen.areas:
 if area.type=='VIEW_3D':
  sp=area.spaces.active;sp.region_3d.view_rotation=cam.rotation_euler.to_quaternion();sp.region_3d.view_distance=.74;sp.region_3d.view_location=(.36,-.245,.007);sp.clip_start=.0001;sp.shading.color_type='TEXTURE';sp.overlay.show_overlays=False
bpy.context.preferences.filepaths.save_version=0;s.render.filepath='//rear.png';s.render.resolution_x=1800;s.render.resolution_y=1050
bpy.ops.wm.save_as_mainfile(filepath=str(D/'wing.blend'))
shoot('rear',1800,1050)
look((1.7,0,.66),.446);shoot('chase',1600,820)
look((0,0,3),.565);shoot('top',1500,1200)
nt.links.new(nodes['checker'].outputs[0],bs.inputs['Base Color']);shoot('checker-top',1500,1200)
look((4,0,3.015),.443);shoot('checker-rear',1800,1050)
