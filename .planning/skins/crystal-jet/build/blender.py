"""Pack one mesh and the five maps, then render the review views in Blender."""
import bpy,sys,json,math,numpy as np
from pathlib import Path
from mathutils import Matrix,Vector
B=Path(__file__).resolve().parent
rd=Path(sys.argv[sys.argv.index('--')+1]).resolve()
spec=json.loads((rd/'spec.json').read_text());m=np.load(rd/'mesh.npz')
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene;sc.render.engine='CYCLES';sc.cycles.transparent_max_bounces=16;sc.cycles.samples=24;sc.cycles.max_bounces=2;sc.cycles.use_denoising=True
sc.render.resolution_percentage=100;sc.view_settings.view_transform='Standard'
sc.render.image_settings.file_format='PNG';sc.render.image_settings.color_mode='RGB'
sc.world=bpy.data.worlds.new('Sky');sc.world.use_nodes=True
w=sc.world.node_tree;bg=w.nodes.get('Background');bg.inputs[0].default_value=(.53,.53,.53,1)
tc=w.nodes.new('ShaderNodeTexCoord');sp=w.nodes.new('ShaderNodeSeparateXYZ');mr=w.nodes.new('ShaderNodeMapRange');cr=w.nodes.new('ShaderNodeValToRGB')
mr.inputs['From Min'].default_value=-1;e=cr.color_ramp.elements;e[0].color=(.02,.02,.025,1);e[1].color=(.5,.56,.66,1)
for pos,c in [(.5,(.16,.17,.19,1)),(.66,(.36,.38,.42,1)),(.74,(1,1,1,1)),(.82,(.45,.48,.54,1))]:e.new(pos).color=c
for a,b in [(tc.outputs['Generated'],sp.inputs[0]),(sp.outputs['Z'],mr.inputs['Value']),(mr.outputs['Result'],cr.inputs['Fac']),(cr.outputs['Color'],bg.inputs['Color'])]:w.links.new(a,b)
bg.inputs[1].default_value=1.7
sky=w.nodes.new('ShaderNodeBackground');sky.inputs[0].default_value=(.22,.58,.90,1)
mix=w.nodes.new('ShaderNodeMixShader');lp=w.nodes.new('ShaderNodeLightPath')
for a,b in [(lp.outputs['Is Camera Ray'],mix.inputs[0]),(bg.outputs[0],mix.inputs[1]),(sky.outputs[0],mix.inputs[2]),(mix.outputs[0],w.nodes['World Output'].inputs[0])]:w.links.new(a,b)
def obj(n,data):
 o=bpy.data.objects.new(n,data);sc.collection.objects.link(o);return o
me=bpy.data.meshes.new('Crystal Jet');me.from_pydata(m['V'].tolist(),[],m['T'].tolist());me.update()
assert not me.validate()
ob=obj('Crystal Jet',me);uv=me.uv_layers.new()
uv.data.foreach_set('uv',m['uv'].astype('f').ravel())
for pi,name in enumerate(m['names']):
 group=ob.vertex_groups.new(name=str(name));group.add(np.unique(m['T'][m['part']==pi]).tolist(),1,'REPLACE')
for i,p in enumerate(spec['mounts'],1):
 o=obj('Gun'+str(i),None);o.location=Vector(p)/556;o.empty_display_size=.012;o.parent=ob
mat=bpy.data.materials.new('Cut sapphire');mat.use_nodes=True;me.materials.append(mat)
nt=mat.node_tree;bs=nt.nodes.get('Principled BSDF');bs.inputs['Roughness'].default_value=.85;bs.inputs['Specular IOR Level'].default_value=.026
def tex(s,y):
 t=nt.nodes.new('ShaderNodeTexImage');t.location=(-750,y);t.image=bpy.data.images.load(str(rd/('skin-'+s+'.png')))
 if s!='color':t.image.colorspace_settings.name='Non-Color'
 else:t.image.alpha_mode='CHANNEL_PACKED'
 t.image.pack();t.image.filepath='//skin-'+s+'.png';return t.outputs[0]
col=tex('color',350);gl=tex('glow',0);nm=nt.nodes.new('ShaderNodeNormalMap');nm.location=(-350,-260)
nt.links.new(tex('normal',-350),nm.inputs[1]);nt.links.new(nm.outputs[0],bs.inputs['Normal'])
nt.links.new(tex('metal',-600),bs.inputs['Metallic']);nt.links.new(tex('rough',-850),bs.inputs['Roughness'])
nt.links.new(col.node.outputs['Alpha'],bs.inputs['Alpha']);nt.links.new(col,bs.inputs['Base Color']);nt.links.new(col,bs.inputs['Emission Color']);nt.links.new(gl,bs.inputs['Emission Strength'])
sun=obj('sun',bpy.data.lights.new('sun','SUN'));sun.data.energy=2.05;sun.data.angle=.22
cam=obj('Camera',bpy.data.cameras.new('Camera'));sc.camera=cam;cam.data.clip_start=.001;cam.data.clip_end=180
fit=spec['fit']
def hero():
 cam.data.type='PERSP';cam.data.lens=36*fit['f']/1672
 mat=Matrix(fit['rotation']).to_4x4();mat.translation=Vector(fit['at']);cam.matrix_world=mat
 sun.rotation_euler=(.5,0,-.5)
def look(at,to,lens=50):
 cam.location=at;cam.rotation_euler=(Vector(to)-Vector(at)).to_track_quat('-Z','Y').to_euler()
 cam.data.type='PERSP';cam.data.lens=lens
def shoot(n,x,y):
 sc.render.resolution_x=x;sc.render.resolution_y=y;sc.render.filepath=str(rd/(n+'.png'))
 bpy.ops.render.render(write_still=True)
hero();ob.select_set(True);bpy.context.view_layer.objects.active=ob
for screen in bpy.data.screens:
 for area in screen.areas:
  if area.type=='VIEW_3D':
   sp=area.spaces.active;sp.region_3d.view_distance=1.65;sp.region_3d.view_location=(.5,0,.07);sp.region_3d.view_rotation=cam.matrix_world.to_quaternion()
   sp.shading.color_type='TEXTURE';sp.overlay.show_overlays=False
bpy.context.preferences.filepaths.save_version=0
sc.render.resolution_x=1672;sc.render.resolution_y=941;sc.render.filepath='//hero.png'
def rear():
 look((5.6,0,3.78),(.57,0,.03),210)
if not spec['mounts']:
 if rd.name=='core':look((-.73,-1.4,.87),(.42,0,.02),79)
 if rd.name=='wings':look((-.62,-1.35,1.03),(.59,0,.02),58)
 if rd.name=='ridge':look((1.51,-.51,1.15),(.59,0,.055),83)
 if rd.name=='spikes':look((1.72,-.53,.67),(.82,0,.02),75)
 if rd.name=='outlet':look((1.55,-.15,.16),(.85,0,.01),115)
 shoot('detail',1050,640)
else:
 bpy.ops.wm.save_as_mainfile(filepath=str(rd/'model.blend'))
 shoot('hero',1672,941)
 rear();shoot('concept-rear',1400,920)
 # Render an identical control with only the inclusion hidden, after saving.
 import bmesh
 original=ob.data;test=original.copy();ob.data=test
 bm=bmesh.new();bm.from_mesh(test)
 inside=set(m['T'][m['map'][m['part']]==9].flatten())
 bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.index in inside],context='VERTS')
 bm.to_mesh(test);bm.free();shoot('without-core',1400,920);hero();shoot('shell',1672,941);ob.data=original
 look((2.2,0,.7),(.5,0,.04));shoot('chase',1280,720)
 look((4,0,.033),(.5,0,.033));cam.data.type='ORTHO';cam.data.ortho_scale=.97;shoot('back-straight',1500,390)
 cam.location=(.5,0,4);cam.rotation_euler=(0,0,0);cam.data.ortho_scale=1.12;shoot('top',1600,1360)
 look((.5,-4,.033),(.5,0,.033));cam.data.type='ORTHO';cam.data.ortho_scale=1.09;shoot('side',1500,360)
 look((1.57,-.29,.64),(.77,0,.035),66);shoot('tail',1160,790)
 sun.rotation_euler=(2.53,0,.52);look((-.45,-1.05,-1.45),(.52,0,.05),51);shoot('under',1360,900)
