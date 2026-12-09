"""Isolated Phantom nose shape study. No UVs or texture images."""
import bpy,bmesh,math,json
from pathlib import Path
from mathutils import Vector
from bpy_extras.object_utils import world_to_camera_view
D=Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene;s.render.engine='CYCLES';s.cycles.samples=40;s.cycles.max_bounces=2
s.cycles.use_denoising=True;s.render.film_transparent=True;s.render.resolution_percentage=100
s.view_settings.view_transform='Standard';s.render.image_settings.color_mode='RGBA'
s.world=bpy.data.worlds.new('Neutral fill');s.world.use_nodes=True
s.world.node_tree.nodes['Background'].inputs[0].default_value=(.20,.20,.20,1)
bpy.context.preferences.filepaths.save_version=0
def material(name,col,emit=False):
 m=bpy.data.materials.new(name);m.use_nodes=True;bs=m.node_tree.nodes['Principled BSDF']
 bs.inputs['Base Color'].default_value=(*col,1);bs.inputs['Roughness'].default_value=.86
 if emit:
  bs.inputs['Emission Color'].default_value=(*col,1);bs.inputs['Emission Strength'].default_value=3
 return m
grey=material('Plain grey',(.28,)*3);green=material('Shared spirit light',(.18,1,.055),True)
def mesh(name,p,f,mat):
 me=bpy.data.meshes.new(name);me.from_pydata([tuple(Vector(q)/1040) for q in p],[],f);me.update()
 o=bpy.data.objects.new(name,me);s.collection.objects.link(o);me.materials.append(mat)
 bm=bmesh.new();bm.from_mesh(me);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
 bm.to_mesh(me);bm.free();return o
# Section through each half. The lower return of the continuous fold meets the
# steep side everywhere except where the two fabric edges pull apart.
P=[];F=[];index={}
def vertex(q):
 key=tuple(round(t,7) for t in q)
 if key not in index:index[key]=len(P);P.append(q)
 return index[key]
def face(seq):
 f=list(dict.fromkeys(seq))
 if len(f)>2:F.append(f)
def section(x,sign):
 t=max(0,min(1,(x-115)/31));a=4*t*(1-t)
 y=.216*x;z=.111*x;lip=.009*x
 upper=a*(.79+.42*t);lower=a*(1.21-.42*t)
 top=y-4.55*upper;h=z+2.05*upper
 return [vertex((x,sign*u,v)) for u,v in [(0,.208*x),(top,h),(top-lip,h-.005*x),(y-lip+2.35*lower,z-.005*x-2.68*lower),(.274*x,-.004*x),(0,-.19*x)]]
xs=[0,30,82,109,115,116,118,122,127,132,137,142,145,146,154,180,226]
for sign in [-1,1]:
 rows=[section(x,sign) for x in xs]
 for a,b in zip(rows,rows[1:]):
  for j in [0,1,3,4]:face([a[j],b[j],b[j+1],a[j+1]])
 face(rows[-1])
# Explicit outward winding before thickening the connected skin.
cloth=mesh('Folded shroud',P,F,grey)
bm=bmesh.new();bm.from_mesh(cloth.data)
if max(bm.faces,key=lambda f:f.calc_center_median().z).normal.z<0:bmesh.ops.reverse_faces(bm,faces=list(bm.faces))
bm.to_mesh(cloth.data);bm.free()
bpy.context.view_layer.objects.active=cloth;cloth.select_set(True)
mod=cloth.modifiers.new('Cloth thickness','SOLIDIFY');mod.thickness=.36/1040;mod.offset=-1;mod.use_even_offset=False
bpy.ops.object.modifier_apply(modifier=mod.name)
# One interior volume illuminates both openings. No pieces follow their outlines.
p=[];f=[]
for x in [65,193]:
 for y,z in [(0,.185),(.181,.115),(.201,.096),(.209,-.022),(0,-.116),(-.209,-.022),(-.201,.096),(-.181,.115)]:
  p.append((x,x*y,x*z))
for i in range(8):
 j=(i+1)%8;f.append((i,j,j+8,i+8))
f.extend([tuple(range(8)),tuple(range(8,16))])
spirit=mesh('One interior spirit',p,f,green)
def sun(rot,strength):
 bpy.ops.object.light_add(type='SUN',rotation=rot);l=bpy.context.object;l.data.energy=strength;l.data.angle=.25
sun((-.38,-.24,.12),2.65);sun((.48,.44,1.2),.39)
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
shoot('reference-angle',1280,960)
look((-.55,0,.009),(.13,0,.009),132);shoot('front',1400,900)
look((-.42,-.34,.33),(.115,0,.005),100);shoot('quarter',1400,900)
look((.94,0,.63),(.11,0,0),135);shoot('rear',1400,900)
look((-.46,0,.18),(.106,0,.006),91);shoot('raised',1400,1000)
s.render.filepath='//preview.png'
bpy.ops.object.select_all(action='DESELECT');cloth.select_set(True);bpy.context.view_layer.objects.active=cloth
bpy.ops.wm.save_as_mainfile(filepath=str(D/'nose-study.blend'))
