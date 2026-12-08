"""Blender background build of the small blue jewel in the approved painting."""
import bpy,bmesh,numpy as np,math
from pathlib import Path
from mathutils import Vector
D=Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene
# The nearer jewel spans about 120 by 66 picture pixels in projection.
# Eight flat cuts, two blue steps and a pointed violet root. Origin at top.
rings=[(-.465,.001),(-.476,.09),(-.452,.147),(-.5,.16),(-.49,.213),(-.37,.215),(-.345,.188),(-.29,.19),(-.28,.229),(-.14,.232),(-.115,.205),(.09,.21),(.105,.26),(.22,.245),(.46,.105)]
V=[];F=[]
for x,r in rings:
 for k in range(8):
  a=(k+.5)*math.pi/4
  V.append((x,r*math.cos(a),r*math.sin(a)-.26*math.cos(math.pi/8)))
for j in range(len(rings)-1):
 for k in range(8):
  a=j*8+k;b=j*8+(k+1)%8;F.append((a,b,b+8,a+8))
V.extend([(-.465,0,-.26*math.cos(math.pi/8)),(.5,0,-.26*math.cos(math.pi/8))])
for k in range(8):
 a=len(rings)*8-8+k;b=len(rings)*8-8+(k+1)%8
 F.extend([(len(V)-2,(k+1)%8,k),(len(V)-1,a,b)])
m=bpy.data.meshes.new('Sapphire');m.from_pydata(V,[],F);m.update()
bm=bmesh.new();bm.from_mesh(m);assert all(e.is_manifold and e.is_contiguous for e in bm.edges) and bm.calc_volume(signed=True)>0
m.calc_loop_triangles();print('Closed jewel',len(m.loop_triangles));assert len(m.loop_triangles)<300
o=bpy.data.objects.new('Crystal Jet jewel',m);s.collection.objects.link(o)
uv=m.uv_layers.new();N=1024;C=np.zeros((N,N,3));G=C.copy()
t,u=np.mgrid[:64,:64]/47.-8/47.
for i,f in enumerate(m.polygons):
 X=i%16*64;Y=i//16*64
 q=np.array([V[k] for k in f.vertices]);q[:,2]+=.26*math.cos(math.pi/8)
 if len(q)==3:q=np.vstack((q,q[-1]))
 P=(1-t[:,:,None])*((1-u[:,:,None])*q[0]+u[:,:,None]*q[1])+t[:,:,None]*(u[:,:,None]*q[2]+(1-u[:,:,None])*q[3])
 x,y,z=P.transpose(2,0,1);r=np.hypot(y,z)
 light=np.exp(-((x+.48)/.145)**2-(r/.129)**2)
 h=np.clip((x+.12)*2.6,0,1)[:,:,None]
 n=f.normal;v=.48+.42*n.z+.12*n.y+.15*math.sin(i*2.4)
 if i>=112:v=.38+.29*n.z
 rgb=(1-h)*np.array([28,103,250])+h*np.array([145,32,255])
 rgb=rgb*(.5+.68*v)+np.array([30,117,65])*max(0,v-.62)*2
 rgb+=np.array([0,95,110])*np.exp(-((x+.25)/.28)**2)[:,:,None]*max(0,v)
 w=np.clip(light*1.43,0,1)[:,:,None]
 rgb=rgb*(1-w)+w*(np.array([10,246,255])+np.array([245,9,0])*np.clip((w-.66)*3,0,1))
 C[Y:Y+64,X:X+64]=np.clip(rgb/255,0,1)**2.2
 G[Y:Y+64,X:X+64]=.135+.865*w**2
 for k,(a,b) in zip(f.loop_indices,[(0,0),(1,0),(1,1),(0,1)]):uv.data[k].uv=((X+8.5+47*a)/N,(Y+8.5+47*b)/N)
mat=bpy.data.materials.new('Blue crystal');mat.use_nodes=True;m.materials.append(mat)
nt=mat.node_tree;bs=nt.nodes.get('Principled BSDF');bs.inputs['Roughness'].default_value=.38
for name,data in [('color',C),('glow',G)]:
 im=bpy.data.images.new(name,N,N,alpha=False)
 if name=='glow':im.colorspace_settings.name='Non-Color'
 im.pixels.foreach_set(np.dstack((data,np.ones((N,N)))).astype('f').ravel());im.update();im.filepath_raw=str(D/(name+'.png'));im.file_format='PNG';im.save();im.pack();im.filepath='//'+name+'.png'
 node=nt.nodes.new('ShaderNodeTexImage');node.image=im;node.location=(-520,300 if name=='color' else -40)
 if name=='color':
  for key in ['Base Color','Emission Color']:nt.links.new(node.outputs[0],bs.inputs[key])
 else:
  mul=nt.nodes.new('ShaderNodeMath');mul.operation='MULTIPLY';mul.inputs[1].default_value=1.6;mul.location=(-210,-100);nt.links.new(node.outputs[0],mul.inputs[0]);nt.links.new(mul.outputs[0],bs.inputs['Emission Strength'])
s.world=bpy.data.worlds.new('Sky');s.world.use_nodes=True;s.world.node_tree.nodes.get('Background').inputs[0].default_value=(.23,.52,.82,1)
bpy.ops.object.light_add(type='SUN',rotation=(.5,-.6,-.2));bpy.context.object.data.energy=1.8
bpy.ops.object.camera_add(location=(-2.4,-3,1.75));cam=s.camera=bpy.context.object;cam.rotation_euler=(Vector((0,0,-.24))-cam.location).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO';cam.data.ortho_scale=1.34
s.render.engine='CYCLES';s.cycles.samples=12;s.view_settings.view_transform='Standard';s.render.resolution_x=960;s.render.resolution_y=700;s.render.resolution_percentage=100
bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
for area in bpy.context.screen.areas:
 if area.type=='VIEW_3D':
  sp=area.spaces.active;sp.region_3d.view_distance=1.5;sp.region_3d.view_rotation=cam.rotation_euler.to_quaternion();sp.overlay.show_overlays=False;sp.shading.color_type='TEXTURE'
s.render.filepath='//preview.png';bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(D/'model.blend'));bpy.ops.render.render(write_still=True)

