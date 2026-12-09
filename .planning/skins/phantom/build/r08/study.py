"""Isolated Phantom nose shape study. No UVs or texture images."""
import bpy,bmesh,math,json
from pathlib import Path
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
D=Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene;s.render.engine='CYCLES';s.cycles.samples=48;s.cycles.max_bounces=1
s.cycles.use_denoising=True;s.render.film_transparent=True;s.render.resolution_percentage=100
s.view_settings.view_transform='Standard';s.render.image_settings.color_mode='RGBA'
s.world=bpy.data.worlds.new('Neutral fill');s.world.use_nodes=True
s.world.node_tree.nodes['Background'].inputs[0].default_value=(.055,.055,.055,1)
bpy.context.preferences.filepaths.save_version=0
def material(name,col,emit=False):
 m=bpy.data.materials.new(name);m.use_nodes=True;bs=m.node_tree.nodes['Principled BSDF']
 bs.inputs['Base Color'].default_value=(*col,1);bs.inputs['Roughness'].default_value=.86
 if emit:
  bs.inputs['Emission Color'].default_value=(*col,1);bs.inputs['Emission Strength'].default_value=3
 return m
grey=material('Plain grey',(.28,)*3);green=material('Shared spirit light',(.17,1,.065),True)
def mesh(name,p,f,mat):
 me=bpy.data.meshes.new(name);me.from_pydata([tuple(Vector(q)/1040) for q in p],[],f);me.update()
 o=bpy.data.objects.new(name,me);s.collection.objects.link(o);me.materials.append(mat)
 bm=bmesh.new();bm.from_mesh(me);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
 bm.to_mesh(me);bm.free();return o
exec(compile((D/'loft.py').read_text(),str(D/'loft.py'),'exec'))
def sun(rot,strength):
 bpy.ops.object.light_add(type='SUN',rotation=rot);l=bpy.context.object;l.data.energy=strength;l.data.angle=.25
sun((-.32,-.10,.12),3.15);sun((2.65,-.22,0),1.08);sun((-2.65,-.22,0),1.08)
bpy.ops.object.camera_add();cam=s.camera=bpy.context.object;cam.data.clip_start=.0001
def look(at,to,lens):
 cam.location=at;cam.rotation_euler=(Vector(to)-Vector(at)).to_track_quat('-Z','Y').to_euler()
 cam.data.lens=lens;cam.data.shift_x=cam.data.shift_y=0
def shoot(name,w,h):
 s.render.resolution_x=w;s.render.resolution_y=h;s.render.filepath=str(D/(name+'.png'))
 bpy.ops.render.render(write_still=True)
look((-.381135,-.532759,.619787),(.47,0,0),37.77);cam.rotation_euler.rotate_axis('Z',-.028292)
s.render.resolution_x=1280;s.render.resolution_y=960;bpy.context.view_layer.update()
centre=world_to_camera_view(s,cam,Vector((.108,-.012,.008)))
cam.data.shift_x=(centre.x-.5)*4.25;cam.data.shift_y=(centre.y-.5)*.75*4.25;cam.data.lens*=4.25
bpy.context.view_layer.update()
M=cam.calc_matrix_camera(bpy.context.evaluated_depsgraph_get(),x=1280,y=960)@cam.matrix_world.inverted()
(D/'camera.json').write_text(json.dumps([list(row) for row in M]))
shoot('reference-angle',1280,960)
look((-.55,0,.009),(.13,0,.009),115);shoot('front',1400,900)
s.render.filepath='//preview.png'
bpy.ops.object.select_all(action='DESELECT');cloth.select_set(True);bpy.context.view_layer.objects.active=cloth
bpy.ops.wm.save_as_mainfile(filepath=str(D/'nose-study.blend'))
