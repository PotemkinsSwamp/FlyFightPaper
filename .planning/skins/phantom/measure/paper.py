"""Render the existing plain swept paper parts at the estimated elevation of D."""
import bpy,sys,math,numpy as np
from pathlib import Path
from mathutils import Vector
D=Path(__file__).resolve().parent
sys.dont_write_bytecode=True
sys.path.insert(0,str(D.parents[3]/'tools/art'))
import plane_assembly as pa
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene
paper=bpy.data.materials.new('Paper');paper.diffuse_color=(.82,.8,.75,1)
pts=[]
for p in pa.assemble(dict(pa.PREVIEW_BUILDS['swept'],weapon_mounts=[])):
 if p['slot'] not in ('nose','body','wings','tail') or 'sticker' in p['name']:continue
 bpy.ops.import_scene.fbx(filepath=p['fbx'])
 for o in list(bpy.context.selected_objects):
  if o.type!='MESH':continue
  q=np.array([tuple(o.matrix_world@v.co) for v in o.data.vertices])
  q=q[:,[0,2,1]]*[1,1,-1];lo=q.min(0);hi=q.max(0)
  q=(q-(hi+lo)/2)/np.maximum(hi-lo,1e-7)*p['size']+p['centre']
  q=q[:,[0,2,1]]*[1,-1,1];pts.extend(q)
  o.parent=None;o.matrix_world.identity();o.matrix_world=__import__('mathutils').Matrix.Identity(4)
  for v,w in zip(o.data.vertices,q):v.co=w
  o.data.materials.clear();o.data.materials.append(paper)
a=np.array(pts);mid=Vector((a.max(0)+a.min(0))/2)
bpy.ops.object.camera_add();c=s.camera=bpy.context.object
e=math.radians(37);c.location=mid+Vector((0,-math.cos(e),math.sin(e)))*50;c.rotation_euler=(mid-c.location).to_track_quat('-Z','Y').to_euler()
c.data.type='ORTHO';c.data.ortho_scale=np.ptp(a[:,0])*1.06
s.render.engine='CYCLES';s.cycles.samples=8;s.render.film_transparent=True;s.render.image_settings.color_mode='RGBA'
bpy.ops.object.light_add(type='SUN',rotation=(.5,-.65,.3));bpy.context.object.data.energy=2.5
s.world=bpy.data.worlds.new('Fill');s.world.use_nodes=True;s.world.node_tree.nodes['Background'].inputs[0].default_value=(.54,.62,.74,1)
s.render.resolution_x=1350;s.render.resolution_y=1200;s.render.resolution_percentage=100;s.render.filepath=str(D/'paper.png')
bpy.ops.render.render(write_still=True)
