import bpy as b,bmesh,numpy as np,math,json
from pathlib import Path
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=Path(__file__).resolve().parent
b.ops.wm.read_factory_settings(use_empty=True);s=b.context.scene
d=np.load(D/'source.npz');l=np.load(D/'low.npz');v=l['v'];t=l['t'];u=np.load(D/'atlas.npz')['u']
span=np.ptp(d['v'],axis=0);scale=.2*span[0]/np.ptp(v[:,0]);centre=(v.max(0)+v.min(0))/2
def material(name,path,glow=None):
 m=b.data.materials.new(name);m.use_nodes=True;nt=m.node_tree;bs=nt.nodes.get('Principled BSDF');bs.inputs['Roughness'].default_value=.68;bs.inputs['Specular IOR Level'].default_value=.16
 def tex(f):
  a=nt.nodes.new('ShaderNodeTexImage');a.image=b.data.images.load(str(f));a.image.pack();return a
 a=tex(path);a.location=(-650,300);nt.links.new(a.outputs[0],bs.inputs['Base Color'])
 if glow:
  g=tex(glow);g.location=(-650,-100);g.image.colorspace_settings.name='Non-Color';mul=nt.nodes.new('ShaderNodeMath');mul.operation='MULTIPLY';mul.inputs[1].default_value=2.3;nt.links.new(g.outputs[0],mul.inputs[0]);nt.links.new(mul.outputs[0],bs.inputs['Emission Strength']);nt.links.new(a.outputs[0],bs.inputs['Emission Color'])
 return m
def obj(name,V,T,U):
 m=b.data.meshes.new(name);m.from_pydata(V,[],T);m.update();o=b.data.objects.new(name,m);s.collection.objects.link(o)
 bm=bmesh.new();bm.from_mesh(m)
 for f in bm.faces:f.smooth=True
 for e in bm.edges:e.smooth=e.is_manifold and e.calc_face_angle()<1.12
 bm.to_mesh(m);bm.free();m.uv_layers.new().data.foreach_set('uv',U.astype('f').ravel());m.update();return o
def check(o):
 m=o.data;bm=bmesh.new();bm.from_mesh(m)
 assert 400<=len(bm.faces)<=600 and all(e.is_manifold and e.is_contiguous for e in bm.edges) and all(a.is_manifold for a in bm.verts)
 assert bm.calc_volume(signed=True)>0 and min(f.calc_area() for f in bm.faces)>0
 seen=set();todo=[next(iter(bm.faces))]
 while todo:
  f=todo.pop()
  if f in seen:continue
  seen.add(f);todo.extend(g for e in f.edges for g in e.link_faces if g not in seen)
 assert len(seen)==len(bm.faces)
 tree=BVHTree.FromBMesh(bm);bm.faces.ensure_lookup_table()
 assert not [(i,j) for i,j in tree.overlap(tree) if i<j and not set(bm.faces[i].verts)&set(bm.faces[j].verts)]
 assert not o.modifiers and not o.parent
 print('Closed, connected, outward, no crossings',len(seen));bm.free()
# Match imported parent world axes and units. The review cameras use the drawing frame.
local=(v-centre)*scale
world=local[:,[1,0,2]]*[-.084,.084,.084]
mini=obj('Hatchling',world[:,[0,2,1]]*[100,100,-100],t,u);mini.rotation_euler.x=math.pi/2;mini.scale=(.01,)*3;mini.data.materials.append(material('Hatchling',D/'color.png',D/'glow.png'));check(mini)
mini.select_set(True);b.context.view_layer.objects.active=mini
for im in b.data.images:
 if im.packed_file:im.filepath='//'+Path(im.filepath).name
s.unit_settings.system='METRIC'
b.ops.wm.save_as_mainfile(filepath=str(D/'hatchling.blend'))
b.ops.export_scene.fbx(filepath=str(D/'hatchling.fbx'),use_selection=True,object_types={'MESH'},bake_anim=False,add_leaf_bones=False,path_mode='RELATIVE',mesh_smooth_type='EDGE')
b.ops.object.select_all(action='DESELECT');b.ops.import_scene.fbx(filepath=str(D/'hatchling.fbx'))
o=b.context.selected_objects[0];check(o)
actual=np.array([o.matrix_world@a.co for a in o.data.vertices]);assert np.allclose(actual,world,atol=1e-6)
o_scale=tuple(o.scale);b.data.objects.remove(o,do_unlink=True)
assert np.allclose(o_scale,[.01]*3)
mini.rotation_euler=(0,0,0);mini.scale=(1,1,1)
for a,p in zip(mini.data.vertices,local):a.co=p/scale
mini.data.update()
full=obj('Dragon',d['v'],d['t'],d['u']);up=D.parents[1]/'roblox/up'
keys=['body','head','leg','wing','fins','tail']
for key in keys:full.data.materials.append(material(key,up/(key+'-color.png'),up/'head-glow.png' if key=='head' else None))
for f,k in zip(full.data.polygons,d['k']):f.material_index=keys.index('leg' if k.startswith('leg') else k.rstrip('M'))
s.render.engine='CYCLES';s.cycles.samples=8;s.cycles.max_bounces=2;s.cycles.use_denoising=True;s.view_settings.view_transform='Standard';s.render.film_transparent=True;s.render.image_settings.color_mode='RGBA'
s.world=b.data.worlds.new('Sky');s.world.use_nodes=True;s.world.node_tree.nodes['Background'].inputs[0].default_value=(.72,.79,.9,1)
for rot,power in [((.45,-.55,.3),2.1),((2.55,.4,.1),1.1)]:
 b.ops.object.light_add(type='SUN',rotation=rot);b.context.object.data.energy=power;b.context.object.data.angle=.35
b.ops.object.camera_add();cam=b.context.object;s.camera=cam;cam.data.clip_start=.005
def shoot(name,at,to,w,h,ortho=None):
 cam.location=at;cam.rotation_euler=(Vector(to)-Vector(at)).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO' if ortho else 'PERSP';cam.data.lens=50
 if ortho:cam.data.ortho_scale=ortho
 s.render.resolution_x=w;s.render.resolution_y=h;s.render.resolution_percentage=100;s.render.filepath=str(D/(name+'.png'));b.ops.render.render(write_still=True)
mini.location=(d["v"].min(0)+d["v"].max(0))/2;mini.scale=(scale*5,)*3
for name,hide in [('dragon',True),('copy',False)]:
 mini.hide_render=hide;full.hide_render=not hide
 shoot(name,(-.64,-1.64,1.35),(.5,0,-.01),1400,980,1.14)
 shoot(name+'-side',(.5,-2,0),(.5,0,0),1440,390,1.09)
 shoot(name+'-rear',(2,0,0),(.5,0,0),1440,440,.92)
# The saved mesh stays unlit inside the jaw. The amber light exists only in the review.
def mouth():
 shoot('jaw-side',(.117,-1,-.045),(.117,0,-.045),1300,690,.28)
 shoot('jaw-angle',(-.58,-.88,-.17),(.109,0,-.043),1300,690,.29)
 b.ops.object.light_add(type='POINT',location=(.021,0,-.0765))
 lamp=b.context.object;lamp.data.energy=.95;lamp.data.color=(1,.35,.025);lamp.data.shadow_soft_size=.003
 shoot('lit-profile',(.5,-2,0),(.5,0,0),1440,390,1.09)
 shoot('jaw-lit',(-.58,-.88,-.17),(.109,0,-.043),1300,690,.29)
 b.data.objects.remove(lamp,do_unlink=True)
mouth()
full.hide_render=False;mini.hide_render=True
places=[]
for side in [-1,1]:
 for f in [.30,.72]:
  a=mini.copy();s.collection.objects.link(a);a.hide_render=False;a.scale=(scale,)*3;a.location=(.745,side*f*span[1]/2,-.104);places.append(list(a.location))
print('Size at 16.8',np.ptp(local,axis=0)*16.8/span[0],places)
shoot('front',(-1.45,0,-.12),(.5,0,-.043),1920,750,1.03)
shoot('side',(.5,-2,0),(.5,0,-.02),1920,540,1.08)
shoot('chase',(2.2,0,.7),(.5,0,.04),1600,900)
shoot('quarter',(1.32,-2,-.78),(.5,0,-.025),1920,910,1.16)
shoot('below',(-.35,-.82,-1.6),(.5,0,-.03),1600,1100,1.18)
