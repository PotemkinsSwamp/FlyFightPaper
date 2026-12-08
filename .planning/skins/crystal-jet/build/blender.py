"""Pack four meshes and the five maps, then render the review views in Blender."""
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
mat=bpy.data.materials.new('Cut sapphire');mat.use_nodes=True
nt=mat.node_tree;bs=nt.nodes.get('Principled BSDF');bs.inputs['Roughness'].default_value=.85;bs.inputs['Specular IOR Level'].default_value=.026
def tex(s,y):
 t=nt.nodes.new('ShaderNodeTexImage');t.location=(-750,y);t.image=bpy.data.images.load(str(rd/('skin-'+s+'.png')))
 if s!='color':t.image.colorspace_settings.name='Non-Color'

 t.image.pack();t.image.filepath='//skin-'+s+'.png';return t.outputs[0]
col=tex('color',350);gl=tex('glow',0);nm=nt.nodes.new('ShaderNodeNormalMap');nm.location=(-350,-260)
nt.links.new(tex('normal',-350),nm.inputs[1]);nt.links.new(nm.outputs[0],bs.inputs['Normal'])
nt.links.new(tex('metal',-600),bs.inputs['Metallic']);nt.links.new(tex('rough',-850),bs.inputs['Roughness'])
nt.links.new(col,bs.inputs['Base Color']);nt.links.new(col,bs.inputs['Emission Color']);nt.links.new(gl,bs.inputs['Emission Strength'])
modules='wing' in sys.argv
pieces={}
groups=dict(wings=[2]) if modules else spec['objects']
for name,ids in groups.items():
 faces=np.isin(m['map'][m['part']],ids)
 if modules:faces &= m['V'][m['T'],1].mean(1)<0
 v,inv=np.unique(m['T'][faces],return_inverse=True)
 me=bpy.data.meshes.new(name);me.from_pydata(m['V'][v].tolist(),[],inv.reshape(-1,3).tolist());me.update()
 assert not me.validate()
 me.uv_layers.new().data.foreach_set('uv',m['uv'][faces].astype('f').ravel())
 ob=pieces[name]=obj(name,me)
 material=mat.copy();material.name=name;me.materials.append(material)
 ob['Transparency']=spec['transparency'].get(name,0);ob['Glow']=name=='CoreGlow'
 shader=material.node_tree.nodes.get('Principled BSDF')
 shader.inputs['Alpha'].default_value=1-ob['Transparency']
 for pi in np.unique(m['part'][faces]):
  group=ob.vertex_groups.new(name=str(m['names'][pi]))
  group.add(np.searchsorted(v,np.unique(m['T'][m['part']==pi])).tolist(),1,'REPLACE')
bpy.data.materials.remove(mat)
ob=pieces['wings' if modules else 'BodyShell']
for i,p in enumerate([] if modules else spec['mounts'],1):
 o=obj('Gun'+str(i),None);o.location=Vector(p)/556;o.empty_display_size=.012;o.parent=pieces['Wings']
sun=obj('sun',bpy.data.lights.new('sun','SUN'));sun.data.energy=2.05;sun.data.angle=.22
cam=obj('Camera',bpy.data.cameras.new('Camera'));sc.camera=cam;cam.data.clip_start=.001;cam.data.clip_end=180
fit=spec['fit']
def hero():
 cam.data.type='PERSP';cam.data.lens=.94*36*fit['f']/1672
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
 look((5.6,0,2.94),(.57,0,.03),210)
if modules:
 rear();sc.cycles.samples=8;shoot('wing-alone',3200,2066)
 sys.exit(0)
markers=[]
for i,p in enumerate(spec['floaters']):
 o=obj('Float'+str(i+1),None);o.location=Vector(p)/556;o.empty_display_size=.012
 o.rotation_euler.z=(-1 if p[1]<0 else 1)*[.91,.98,.68][i//2]
 o['PreviewLength']=[35,19,22][i//2]/556;markers.append(o)
bpy.ops.wm.save_as_mainfile(filepath=str(rd/'model.blend'))
# Only the review has copies of the loose stone.
with bpy.data.libraries.load(str(B.parent/'floaters/crystal.blend')) as (src,dst):
 dst.objects=['Loose crystal']
stone=dst.objects[0]
for marker in markers:
 o=stone.copy();o.data=stone.data.copy();o.data.materials[0]=stone.active_material.copy()
 sc.collection.objects.link(o);o.parent=marker;o.scale=(marker['PreviewLength'],)*3
 pieces[marker.name]=o
# Render the visible emission alone, including occlusion. The preview halo
# is calculated from this pass and never baked into the asset.
def preview(name,w,h):
 shoot(name,w,h)
 links=[]
 for o in pieces.values():
  tree=o.active_material.node_tree;bs=tree.nodes['Principled BSDF']
  emit=tree.nodes.new('ShaderNodeEmission');surface=tree.nodes['Material Output'].inputs['Surface']
  for source,target in [('Emission Color','Color'),('Emission Strength','Strength')]:
   tree.links.new(bs.inputs[source].links[0].from_socket,emit.inputs[target])
  tree.links.new(emit.outputs[0],surface);links.append((tree,bs,surface,emit))
 sc.render.film_transparent=True;sc.cycles.samples=4;sc.cycles.use_denoising=False
 shoot(name+'-emission',w,h)
 sc.render.film_transparent=False;sc.cycles.samples=24;sc.cycles.use_denoising=True
 for tree,bs,surface,emit in links:
  tree.links.new(bs.outputs[0],surface);tree.nodes.remove(emit)
if 'meter' in sys.argv:
 rear();shoot('concept-rear',1400,920);sys.exit(0)
preview('hero',1672,941)
look((2.2,0,.7),(.5,0,.04));preview('chase',1280,720)
rear();preview('concept-rear',1400,920)
look((4,0,.033),(.5,0,.033));cam.data.type='ORTHO';cam.data.ortho_scale=1.01;shoot('back-straight',1500,390)
sun.rotation_euler=(2.53,0,.52);look((-.45,-1.05,-1.45),(.52,0,.05),51);shoot('under',2100,1390)
