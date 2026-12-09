# Separate collection per fit and opening stage. Only the starter full bloom is visible on open.
asset=b.data.scenes.new('Paper blossoms')
for im in b.data.images:
 if im.name in ['color.png','glow.png']:im.filepath='//'+im.name
for (kind,stage),group in sets.items():
 col=b.data.collections.new(kind+' / '+names[stage]);asset.collection.children.link(col)
 col.hide_viewport=col.hide_render=(kind,stage)!=('starter',2)
 for a in group:
  cp=a.copy();cp.name=kind+' / '+a.name.removeprefix(kind+'-');cp.location.x-={'starter':0,'heavy':70,'swept':140}[kind];col.objects.link(cp)
  if kind!='starter':continue
  folder=D/'fbx';folder.mkdir(exist_ok=True)
  pos=a.location.copy();a.location=(0,0,0);b.ops.object.select_all(action='DESELECT');a.select_set(True);b.context.view_layer.objects.active=a
  b.ops.export_scene.fbx(filepath=str(folder/(a.name.removeprefix('starter-')+'.fbx')),use_selection=True,object_types={'MESH'},bake_anim=False,add_leaf_bones=False,path_mode='RELATIVE',mesh_smooth_type='FACE')
  a.location=pos

s.render.engine='CYCLES';s.cycles.samples=8;s.cycles.max_bounces=2;s.cycles.use_denoising=True;s.view_settings.view_transform='Standard';s.render.film_transparent=True;s.render.image_settings.color_mode='RGBA'
s.world=b.data.worlds.new('Sky');s.world.use_nodes=True;s.world.node_tree.nodes['Background'].inputs[0].default_value=(.68,.75,.91,1)
for rot,power in [((-.55,-.48,.3),2.0),((2.45,.22,.13),1.6),((1.3,-.32,0),.8)]:
 b.ops.object.light_add(type='SUN',rotation=rot);b.context.object.data.energy=power;b.context.object.data.angle=.42
b.ops.object.camera_add();cam=b.context.object;s.camera=cam;cam.data.clip_start=.002;cam.data.clip_end=500
def show(objs):
 for o in s.objects:
  if o.type=='MESH':o.hide_render=o not in objs
def shoot(name,at,to,w,h,ortho=None):
 cam.location=at;cam.rotation_euler=(Vector(to)-Vector(at)).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO' if ortho else 'PERSP';cam.data.lens=50
 if ortho:cam.data.ortho_scale=ortho
 s.render.resolution_x=w;s.render.resolution_y=h;s.render.resolution_percentage=100;s.render.filepath=str(D/(name+'.png'));b.ops.render.render(write_still=True)
for bird in birds:
 kind=bird.name.split('-')[1];mid={'starter':0,'heavy':70,'swept':140}[kind];size={'starter':1,'heavy':1.44,'swept':.85}[kind]
 show([bird]+sets[kind,2])
 shoot(kind+'-rear',(mid,-35,8*size),(mid,0,1.9*size),1800,860,18.6*size)
 if kind!='starter':continue
 shoot('low-front',(0,34,-1),(0,0,1.9),1800,990,19.2)
 shoot('front',(-6,34,8),(0,0,1.9),1800,990,19.2)
 shoot('straight',(0,-35,1.9),(0,0,1.9),1800,860,18.6)
 shoot('side',(-35,0,1.5),(0,0,1.5),1800,800,22.7)
 shoot('chase',(0,-34,13),(0,.7,1.1),1600,900)
 shoot('under',(-13,19,-24),(0,0,1.5),1600,1150,23)
 shoot('fit',(-13,-7,-2),(-3.95,-2.82,1.92),1400,900,6.8)
for stage,label in enumerate(names):
 a=sets['starter',stage][2];show([a]);pos=a.location.copy();a.location=(0,0,0)
 drop=next(r['drop'] for r in report if r['crane']=='starter' and r['model']==label+'-right-inner')
 to=(0,.41,-drop+.14)
 for tag,at in [('face',(0,6,to[2])),('back',(0,-6,to[2])),('profile',(-6,1.45,to[2]+.3))]:
  shoot(label+'-'+tag,at,to,900,900,1.92)
 a.location=pos


b.context.window.scene=asset
b.data.scenes.remove(s)
b.data.orphans_purge(do_recursive=True)
b.ops.wm.save_as_mainfile(filepath=str(D/'blossoms.blend'),compress=True)
