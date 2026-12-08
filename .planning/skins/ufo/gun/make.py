"""Extract the original decorative green lens and pack its colour, glow and normal maps."""
import bpy,numpy as np,math
from mathutils import Vector
from pathlib import Path
G=Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene
with bpy.data.libraries.load(str(G.parent/'build/r08/model.blend'),link=False) as (src,dst):
 dst.objects=['Green lens 1']
o=dst.objects[0];s.collection.objects.link(o);o.location=(0,0,0);o.name='UFO green dome'
m=o.data;assert len(m.loop_triangles)==112 and not m.validate()
nt=m.materials[0].node_tree
ramp=next(n.color_ramp for n in nt.nodes if n.type=='VALTORGB')
# Reproduce interpolation of the original vertex colour ramp on each polygon ring.
N=1024;y,x=np.mgrid[:N,:N];u=(x+.5)/N;v=(y+.5)/N
a=(u-.45)*13;b=(v-.5)*13;theta=np.arctan2(a,b)
r=np.hypot(a,b)*np.cos(theta%(math.pi/7)-math.pi/14)/math.cos(math.pi/14)
rr=np.array([0,2.4,4.2,5.53]);t=np.interp(r,rr,1-(rr/6)**2)
t[u>.9]=1-(5.53/6)**2
lut=np.array([ramp.evaluate(j/4095)[:3] for j in range(4096)])
rgb=lut[np.rint(t*4095).astype(int)]
uv=m.uv_layers.new()
for f in m.polygons:
 side=min(f.vertices)>=29 and max(f.vertices)<57
 for k in f.loop_indices:
  i=m.loops[k].vertex_index;_,dy,dz=m.vertices[i].co*478
  if side:
   j=(i-1)%14
   if j==0 and any((n-1)%14==13 for n in f.vertices):j=14
   uv.data[k].uv=(.93+.04*(i>=43),.04+.92*j/14)
  else:uv.data[k].uv=(.45+dy/13,.5+dz/13)
for n in list(nt.nodes):
 if n.type not in ['BSDF_PRINCIPLED','OUTPUT_MATERIAL']:nt.nodes.remove(n)
bs=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED')
def tex(name,data,y):
 im=bpy.data.images.new(name,N,N,alpha=False)
 if name!='color':im.colorspace_settings.name='Non-Color'
 pixels=np.ones((N,N,4),np.float32);pixels[:,:,:3]=data
 im.pixels.foreach_set(pixels.ravel());im.update()
 im.filepath_raw=str(G/('dome-'+name+'.png'));im.file_format='PNG';im.save();im.pack();im.filepath='//dome-'+name+'.png'
 n=nt.nodes.new('ShaderNodeTexImage');n.location=(-740,y);n.image=im;return n.outputs[0]
c=tex('color',rgb,330);g=tex('glow',1,0);nm=tex('normal',[.5,.5,1],-340)
nt.links.new(c,bs.inputs['Base Color']);nt.links.new(c,bs.inputs['Emission Color'])
mul=nt.nodes.new('ShaderNodeMath');mul.operation='MULTIPLY';mul.inputs[1].default_value=4;mul.location=(-360,0)
nt.links.new(g,mul.inputs[0]);nt.links.new(mul.outputs[0],bs.inputs['Emission Strength'])
normal=nt.nodes.new('ShaderNodeNormalMap');normal.location=(-360,-280);nt.links.new(nm,normal.inputs[1]);nt.links.new(normal.outputs[0],bs.inputs['Normal'])
s.world=bpy.data.worlds.new('Sky');s.world.use_nodes=True;s.world.node_tree.nodes.get('Background').inputs[0].default_value=(.035,.075,.14,1)
s.render.engine='CYCLES';s.cycles.samples=16;s.view_settings.view_transform='Standard'
cam=bpy.data.objects.new('Preview',bpy.data.cameras.new('Preview'));s.collection.objects.link(cam);s.camera=cam
cam.location=(-.095,-.044,.084);cam.rotation_euler=(Vector((.002,0,0))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type='ORTHO';cam.data.ortho_scale=.036;cam.data.clip_start=.0001
s.render.resolution_x=1000;s.render.resolution_y=900;s.render.resolution_percentage=100
s.render.filepath='//preview.png';o.select_set(True);bpy.context.view_layer.objects.active=o
for screen in bpy.data.screens:
 for area in screen.areas:
  if area.type=='VIEW_3D':
   sp=area.spaces.active;sp.region_3d.view_distance=.045;sp.region_3d.view_location=(0,0,0);sp.region_3d.view_rotation=cam.rotation_euler.to_quaternion();sp.clip_start=.00001;sp.shading.color_type='TEXTURE';sp.overlay.show_overlays=False
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(G/'model.blend'))
s.render.filepath=str(G/'preview.png');bpy.ops.render.render(write_still=True)
