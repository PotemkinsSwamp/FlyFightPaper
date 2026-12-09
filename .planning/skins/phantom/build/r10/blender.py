"""Blender background. Run modules first, then assemble, bind and render."""
import bpy,bmesh,sys,json,math,numpy as np
from pathlib import Path
from mathutils import Vector
D=Path(__file__).resolve().parent;W=D.parents[1]/'floaters'
spec=json.loads((D/'spec.json').read_text())
def reset():
 global s,cam,sun
 bpy.ops.wm.read_factory_settings(use_empty=True);s=bpy.context.scene
 s.render.engine='CYCLES';s.cycles.samples=8;s.cycles.max_bounces=1;s.cycles.use_denoising=True
 s.view_settings.view_transform='Standard';s.render.film_transparent=True;s.render.image_settings.color_mode='RGBA';s.render.resolution_percentage=100
 s.world=bpy.data.worlds.new('Fill');s.world.use_nodes=True;s.world.node_tree.nodes['Background'].inputs[0].default_value=(.65,.74,.83,1)
 bpy.ops.object.light_add(type='SUN',rotation=(.45,-.55,.3));sun=bpy.context.object;sun.data.energy=1.6;sun.data.angle=.4
 bpy.ops.object.camera_add();cam=s.camera=bpy.context.object;cam.data.clip_start=.0001
 bpy.context.preferences.filepaths.save_version=0
def mesh(folder,name,choose=None):
 m=np.load(folder/'mesh.npz');v=m['V']/1040;t=m['T'];u=m['uv']
 if choose:
  ok=np.array([choose(str(k)) for k in m['tags']]);t=t[ok];u=u[ok];ix,t=np.unique(t,return_inverse=True);t=t.reshape(-1,3);v=v[ix]
 me=bpy.data.meshes.new(name);me.from_pydata(v,[],t);me.update()
 bm=bmesh.new();bm.from_mesh(me);assert all(e.is_manifold and e.is_contiguous for e in bm.edges);assert min(f.calc_area() for f in bm.faces)>0 and bm.calc_volume(signed=True)>0
 for face in bm.faces:face.smooth=True
 sharp={tuple(sorted(e)) for e in spec['sharp']}
 for edge in bm.edges:edge.smooth=edge.calc_face_angle()<1.10 and tuple(sorted(v.index for v in edge.verts)) not in sharp
 bm.to_mesh(me);me.update()
 uv=me.uv_layers.new();uv.data.foreach_set('uv',u.astype('f').ravel())
 o=bpy.data.objects.new(name,me);s.collection.objects.link(o)
 mat=bpy.data.materials.new('Spirit and satin');mat.use_nodes=True;mat.cycles.emission_sampling="NONE";me.materials.append(mat)
 nt=mat.node_tree;bs=nt.nodes['Principled BSDF'];bs.inputs['Specular IOR Level'].default_value=.09
 for i,k in enumerate(['color','glow','rough','metal','normal']):
  im=bpy.data.images.load(str(folder/('skin-'+k+'.png')))
  if k!='color':im.colorspace_settings.name='Non-Color'
  im.pack();im.filepath='//skin-'+k+'.png';node=nt.nodes.new('ShaderNodeTexImage');node.image=im;node.location=(-710,420-i*310);src=node.outputs[0]
  if k=='color':
   for key in ['Base Color','Emission Color']:nt.links.new(src,bs.inputs[key])
  elif k=='glow':
   mul=nt.nodes.new('ShaderNodeMath');mul.operation='MULTIPLY';mul.inputs[1].default_value=1.65;mul.location=(-320,30);nt.links.new(src,mul.inputs[0]);nt.links.new(mul.outputs[0],bs.inputs['Emission Strength'])
  elif k=='normal':
   nm=nt.nodes.new('ShaderNodeNormalMap');nm.location=(-300,-520);nt.links.new(src,nm.inputs['Color']);nt.links.new(nm.outputs[0],bs.inputs['Normal'])
  else:nt.links.new(src,bs.inputs['Roughness' if k=='rough' else 'Metallic'])
 return o
def look(at,to,scale=None,lens=50):
 cam.location=at;cam.rotation_euler=(Vector(to)-Vector(at)).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO' if scale else 'PERSP';cam.data.lens=lens
 if scale:cam.data.ortho_scale=scale
def rear():look((4.5,0,3.015),(.5,0,0),1.01)
def shoot(n,w,h):
 s.render.resolution_x=w;s.render.resolution_y=h;s.render.filepath=str(D/(n+'.png'));bpy.ops.render.render(write_still=True)
def save(o,path):
 bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
 for area in bpy.context.screen.areas:
  if area.type=='VIEW_3D':
   sp=area.spaces.active;sp.region_3d.view_rotation=cam.rotation_euler.to_quaternion();sp.region_3d.view_distance=1.45 if path.parent==D else .09;sp.region_3d.view_location=(.5,0,0) if path.parent==D else (.025,0,0);sp.clip_start=.0001;sp.shading.color_type='TEXTURE';sp.overlay.show_overlays=False
 s.render.filepath='//preview.png';bpy.ops.wm.save_as_mainfile(filepath=str(path))
def bind(o):
 arm=bpy.data.armatures.new('Cloth');rig=bpy.data.objects.new('Phantom rig',arm);s.collection.objects.link(rig)
 bpy.context.view_layer.objects.active=rig;rig.select_set(True);bpy.ops.object.mode_set(mode='EDIT')
 root=arm.edit_bones.new('Root');root.head=(0,0,0);root.tail=(.2,0,0)
 for k,path in spec['bones'].items():
  parent=root
  for j in range(2):
   b=arm.edit_bones.new(k+str(j+1));b.head=Vector(path[j])/1040;b.tail=Vector(path[j+1])/1040;b.parent=parent;b.use_connect=j>0;parent=b
 bpy.ops.object.mode_set(mode='OBJECT');o.parent=rig;o.modifiers.new('Cloth','ARMATURE').object=rig
 groups={b.name:o.vertex_groups.new(name=b.name) for b in arm.bones}
 for name,a,b in spec['parts']:
  k='Hem'+name[-1] if name in ['WingL','WingR'] else name.removesuffix('Flap')
  for i in range(a,b):
   x,y,z=o.data.vertices[i].co*1040;weights={'Root':1}
   if name=='Shroud' or name.startswith('Spar'):k='Hem'+('L' if y<0 else 'R')
   if k in spec['bones']:
    start,mid,end=[p[0] for p in spec['bones'][k]];f=np.clip((x-start)/(mid-start)+.35,0,1);g=np.clip((x-mid)/(end-mid)+.35,0,1)
    if k.startswith('Hem'):
     mask=np.clip((abs(y)-266)/32,0,1)*np.clip((365-abs(y))/30,0,1);f*=mask;g*=mask
    weights={'Root':1-f,k+'1':f*(1-g),k+'2':f*g}
   for key,w in weights.items():
    if w>0:groups[key].add([i],float(w),'REPLACE')
 return rig
def markers(o):
 out=[]
 for prefix,key in [('Gun','mounts'),('Float','floaters')]:
  for i,p in enumerate(spec[key]):
   e=bpy.data.objects.new(prefix+str(i+1),None);s.collection.objects.link(e);e.parent=o;e.location=Vector(p)/1040;e.empty_display_size=.012
   if prefix=='Float':e.rotation_euler.z=[-.68,.72,-.63,.61][i];out.append(e)
 return out
if 'modules' in sys.argv:
 for n,fn in [('body',lambda k:k.startswith(('Keel','Eye','NoseFold','Shroud','Fold'))),('lantern',lambda k:k.startswith(('Spirit','Rail'))),('hood',lambda k:k.startswith(('Spirit','Rail','Shroud','Eye','NoseFold','Lap','Shoulder','Lip'))),('wing',lambda k:k.startswith(('Wing','Spar','Shroud','NoseFold','Eye'))),('tail',lambda k:k.startswith(('Outer','Mid','Centre','Lap')))]:
  reset();mesh(D,n,fn);rear();shoot('module-'+n,1150,820)
 import shutil;shutil.copyfile(D.parent/'r01/module-wisp.png',D/'module-wisp.png')
elif __name__=='__main__':
 reset();o=mesh(D,'Phantom');rig=bind(o);spots=markers(o);rear();save(o,D/'model.blend')
 with bpy.data.libraries.load(str(W/'flame.blend')) as (src,dst):dst.objects=['Ghost flame']
 for e in spots:
  w=dst.objects[0].copy();s.collection.objects.link(w);w.parent=e;w.location=(0,0,0)
 rear();shoot('concept-rear',1680,1200)
 look((2.2,0,.7),(.5,0,.04));shoot('chase',1600,900)
 look((4,0,.0),(.5,0,0),1.01);shoot('straight',1560,370)
 look((-.381135,-.532759,.619787),(.47,0,0),lens=37.77);cam.rotation_euler.rotate_axis('Z',-.028292);shoot('hero',1920,1440)
 from bpy_extras.object_utils import world_to_camera_view
 bpy.context.view_layer.update()
 centre=world_to_camera_view(s,cam,Vector((.108,-.012,.008)))
 cam.data.shift_x=centre.x-.5;cam.data.shift_y=(centre.y-.5)*.75
 cam.data.lens*=4.25;cam.data.shift_x*=4.25;cam.data.shift_y*=4.25
 shoot('nose',1280,960)
 cam.data.shift_x=cam.data.shift_y=0
 sun.rotation_euler=(2.6,.25,.2);look((-.72,-1.2,-1.9),(.48,0,0),1.24);shoot('under',1600,1210)
 sun.rotation_euler=(.45,-.55,.3)
 # True head-on perspective. Clip just behind the nose for an unobstructed silhouette.
 look((-.55,0,.011),(.135,0,.011),lens=131)
 cam.data.clip_end=.734
 shoot('front',1440,940)
 cam.data.clip_end=100
 shoot('front-context',1440,940)
 look((-.55,0,.21),(.129,0,.011),lens=133)
 cam.data.clip_end=.767
 shoot('front-raised',1440,940)
