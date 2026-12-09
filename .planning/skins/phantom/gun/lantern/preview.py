# Preview only. Load the finished Phantom and keep all four independent wisps.
b.ops.wm.open_mainfile(filepath=str(R/'model.blend'));s=b.context.scene;cam=s.camera
def bring(file,names):
 with b.data.libraries.load(str(file),link=False) as (src,dst):dst.objects=names
 return dst.objects
lamp=bring(D/'lantern.blend',['Phantom lantern'])[0]
wisp=bring(P/'floaters/flame.blend',['Ghost flame'])[0]
for i in range(4):
 w=wisp.copy();s.collection.objects.link(w);w.parent=b.data.objects['Float'+str(i+1)];w.location=(0,0,0)
body=b.data.objects['Phantom'];mesh=body.data
tree=BVHTree.FromPolygons([a.co for a in mesh.vertices],[list(f.vertices) for f in mesh.polygons],all_triangles=True)
tags=np.load(R/'mesh.npz')['tags']
def shoot(name,at,to,width,height,ortho=None):
 cam.location=at;cam.rotation_euler=(Vector(to)-Vector(at)).to_track_quat('-Z','Y').to_euler();cam.data.type='ORTHO' if ortho else 'PERSP';cam.data.lens=37.77 if name=='hero' else 50;cam.data.shift_x=cam.data.shift_y=0;cam.data.clip_start=.0001
 if ortho:cam.data.ortho_scale=ortho
 s.render.resolution_x=width;s.render.resolution_y=height;s.render.resolution_percentage=100;s.render.film_transparent=True;s.render.filepath=str(D/(name+'.png'));b.ops.render.render(write_still=True)
group=[];positions=[]
for j,p in enumerate([(443,-170.7),(443,170.7),(451,-274.5),(451,274.5)]):
 x,y=p[:2];hit,n,i,_=tree.ray_cast(Vector((x,y,-500))/1040,Vector((0,0,1)))
 assert hit is not None
 a=lamp.copy();s.collection.objects.link(a);a.location=hit;group.append(a)
 top=tree.ray_cast(Vector((x,y,500))/1040,Vector((0,0,-1)))
 assert str(tags[top[2]]).startswith('Spar')
 views={}
 for label,eye in [('chase',Vector((2.2,0,.7))),('rear',Vector((4.5,0,2.0))),('straight',Vector((4,0,0)))]:
  seen=0
  for dy in np.linspace(-13,13,21):
   for dz in np.linspace(-53,-30,21):
    target=hit+Vector((15.71,dy,dz))/1040
    origin=eye if label=='chase' else target+eye-Vector((.5,0,0))
    seen+=int(tree.ray_cast(origin,target-origin,(target-origin).length)[0] is None)
  views[label]=round(seen/441,4)
 positions.append(dict(x=x,y=y,z=hit.z*1040,cloth=str(tags[i]),above=str(tags[top[2]]),visible=views))
(D/'fit.json').write_text(json.dumps(positions,indent=2))
shoot('chase',(2.2,0,.7),(.5,0,.04),1600,900)
# Save a separate fitted review scene. The original Phantom stays untouched.
for j,a in enumerate(group):
 marker=b.data.objects['Gun'+str(j+1)];marker.location=a.location.copy()
 a.parent=marker;a.location=(0,0,0);a.name='Hanging lantern '+str(j+1)
s.render.filepath='//chase.png'
b.ops.wm.save_as_mainfile(filepath=str(D/'fitted-preview.blend'),compress=True)
for a in group:
 pos=a.parent.location.copy();a.parent=None;a.location=pos
shoot('rear',(4.5,0,2.0),(.5,0,0),1680,1200,1.01)
shoot('straight',(4,0,0),(.5,0,0),1800,460,1.01)
shoot('front',(-1.5,-.41,-.27),(.47,0,-.012),1800,840,1.04)
shoot('hero',(-.381135,-.532759,.619787),(.47,0,0),1920,1440)
shoot('front-low',(-2,0,-.13),(.49,0,-.018),1800,520,1.02)
shoot('side',(.5,-2,-.005),(.5,0,-.005),1760,410,1.09)
c=group[2].location.copy()+Vector((0,0,-.025))
shoot('attachment',c+Vector((.18,-.08,-.038)),c,1100,930,.126)
for a in s.objects:
 if a.type=='MESH':a.hide_render=True
solo=group[0];solo.hide_render=False;solo.location=(0,0,0)
shoot('detail',(-.21,-.015,.004),(0,0,-.029),1024,1152,.075)
shoot('links',(-.22,0,.01),(0,0,-.007),960,760,.033)
shoot('profile',(0,-.22,-.029),(0,0,-.029),920,1050,.071)
for a in group:a.hide_render=False
for a,scale,y in zip(group[:3],[.65,.82,1],[-.066,0,.066]):
 a.location=(0,y,0);a.scale=(scale,)*3
group[3].hide_render=True
shoot('sizes',(.32,-.035,-.022),(0,0,-.028),1520,650,.21)
