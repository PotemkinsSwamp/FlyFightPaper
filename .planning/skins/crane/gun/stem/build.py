import bpy as b,bmesh,numpy as np,math,json,sys
from pathlib import Path
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=Path(__file__).resolve().parent;P=D.parents[1]
outline=json.loads((D/'petal.json').read_text())
b.ops.wm.read_factory_settings(use_empty=True);s=b.context.scene
with b.data.libraries.load(str(P/'crane.blend'),link=False) as (src,dst):dst.objects=['Crane-starter','Crane-swept','Crane-heavy']
birds=dst.objects
for o in birds:s.collection.objects.link(o)
b.context.view_layer.update()
def material(name,path,glow=False):
 m=b.data.materials.new(name);m.use_nodes=True;nt=m.node_tree;bs=nt.nodes.get('Principled BSDF');bs.inputs['Roughness'].default_value=.79;bs.inputs['Specular IOR Level'].default_value=.12
 def tex(f):
  a=nt.nodes.new('ShaderNodeTexImage');a.image=b.data.images.load(str(f));a.image.pack();return a
 a=tex(path);a.location=(-650,290);nt.links.new(a.outputs[0],bs.inputs['Base Color'])
 if glow:
  g=tex(D/'glow.png');g.location=(-650,-90);g.image.colorspace_settings.name='Non-Color';mul=nt.nodes.new('ShaderNodeMath');mul.operation='MULTIPLY';mul.inputs[1].default_value=1.35;nt.links.new(g.outputs[0],mul.inputs[0]);nt.links.new(mul.outputs[0],bs.inputs['Emission Strength']);nt.links.new(a.outputs[0],bs.inputs['Emission Color'])
 return m
paper=material('Indigo paper',D/'color.png',True)
crane=material('Original crane',P/'crane-color.png')
for o in birds:o.data.materials.clear();o.data.materials.append(crane)
def surface(o,x,y):
 ok,p,n,i=o.ray_cast((x,y,-50),(0,0,1))
 if not ok:raise ValueError((o.name,x,y))
 return p.z,np.array(n)
def shape(stage,slope):
 V=[];T=[];U=[]
 def point(q):V.append(np.array(q,float));return len(V)-1
 def face(f,uv):T.append(f);U.append([(x/512,1-y/512) for x,y in uv])
 def diamond(points,front,back,uv,uv2):
  ring=[point(p) for p in points];a=point(front);c=point(back)
  for j in range(len(ring)):
   i=j-1;face([a,ring[i],ring[j]],[uv[-1],uv[i%len(ring)],uv[j]]);face([c,ring[j],ring[i]],[uv2[-1],uv2[j],uv2[i%len(ring)]])
 def tube(rows,rect):
  rings=[[point(p) for p in r] for r in rows]
  x,y,w,h=rect;uv=[(x,y),(x+w,y),(x+w,y+h),(x,y+h)]
  for a,c in zip(rings,rings[1:]):
   for j in range(4):
    i=j-1;face([a[i],a[j],c[j]],uv[:3]);face([a[i],c[j],c[i]],[uv[0],uv[2],uv[3]])
  for a in [rings[0],rings[-1]]:
   face(a[:3],uv[:3]);face([a[0],a[2],a[3]],[uv[0],uv[2],uv[3]])
 def dark(n):
  return [(425+25*math.sin(j*2*math.pi/n),461+21*math.cos(j*2*math.pi/n)) for j in range(n)]+[(425,461)]
 R=.753;Y=.465
 def polar(a,h,r,d):return np.array([(r*math.sin(a)+h*math.cos(a))*R,Y+d*R,(r*math.cos(a)-h*math.sin(a))*R])
 for j in range(5):
  a=j*math.tau/5
  def petal(h,r,fold=0):
   if stage==0:
    rad=.026+.31*math.sin(math.pi*r)+.025*r
    return polar(a,h*rad*(1.47 if r>.35 else 2.2),rad-fold*.68,.87*r+fold*.14)
   rad=r*(.67 if stage==1 else 1)
   depth=(.65 if stage==1 else .245)*r+.12*r*r
   return polar(a,h*(.69 if stage==1 else 1),rad-fold*(.54 if stage==1 else .24),depth+fold)
  def petuv(x):return [(x+220*h,244-224*r) for h,r in outline]+[(x,145)]
  if stage:diamond([petal(h,r) for h,r in outline],petal(0,.44,.044),petal(0,.44,-.108),petuv(115 if stage else 349),petuv(349))
  a+=math.pi/5
  # The five rear folds sit between the flower lobes and rise off the reverse.
  length=[.29,.47,.69][stage];depth=[.39,.24,.095][stage];w=[.11,.14,.17][stage]
  p=[polar(a,0,.015,-.095),polar(a,-w,length*.42,-.045),polar(a,0,length,depth),polar(a,w,length*.42,-.045)]
  uv=[(77,486),(18,415),(77,274),(136,415),(77,403)]
  diamond(p,polar(a,0,length*.45,.025),polar(a,0,length*.45,-.145),uv,uv)
 if not stage:
  # A closed pleated bud with five long seams and a tucked tip.
  rings=[]
  for r,d in [(.155,.015),(.354,.36),(.266,.655)]:
   rings.append([point(polar(j*math.tau/10,0,r*(1 if j%2==0 else .91),d)) for j in range(10)])
  ends=[point(polar(0,0,0,-.105)),point(polar(0,0,0,.86))]
  for j in range(10):
   k=(j+1)%10
   def uv(i,h):return (486 if i%2==0 else 506,h)
   face([ends[0],rings[0][j],rings[0][k]],[(486,482),uv(j,437),uv(k,437)])
   for a,c,h,g in [(rings[0],rings[1],437,400),(rings[1],rings[2],400,351)]:
    face([a[j],a[k],c[k]],[uv(j,h),uv(k,h),uv(k,g)])
    face([a[j],c[k],c[j]],[uv(j,h),uv(k,g),uv(j,g)])
   face([ends[1],rings[2][k],rings[2][j]],[(486,279),uv(k,351),uv(j,351)])
 # Small folded heart. The bud stays closed and dark.
 ring=[polar(j*math.tau/10,0,.112,.105 if stage else .045) for j in range(10)]
 uv=[(415+49*math.sin(j*math.tau/10),353+49*math.cos(j*math.tau/10)) for j in range(10)]+[(415,353)]
 if stage:diamond(ring,polar(0,0,0,.17 if stage else .06),polar(0,0,0,-.158),uv if stage else dark(10),dark(10))
 # The highest petal clears the sloping sheet by the same perpendicular distance at every stage.
 sx,sy=slope;gap=.103
 drop=max(p[2]-sx*p[0]-sy*p[1] for p in V)+gap*math.sqrt(1+sx*sx+sy*sy)
 for p in V:p[2]-=drop
 bloom=len(V)
 # Mitred elbow, a continuous narrow folded strip from the tab to the flower.
 w=.048;h=.034
 pairs=[(-w,-1),(w,-1),(w,1),(-w,1)]
 tube([[(x,k*h,sx*x+sy*k*h-.012) for x,k in pairs],[(x,k*h,-drop+k*h) for x,k in pairs],[(x,Y-.024,-drop+k*h) for x,k in pairs]],(165,271,57,211))
 tab=.137;corners=[(-tab,-tab),(tab,-tab),(tab,tab),(-tab,tab)]
 tube([[(x,y,sx*x+sy*y+z) for x,y in corners] for z in [-.033,0]],(244,271,94,94))
 return np.array(V),T,U,drop,bloom
def make(name,V,T,U):
 m=b.data.meshes.new(name);m.from_pydata(V,[],T);m.update();o=b.data.objects.new(name,m);s.collection.objects.link(o);m.materials.append(paper)
 m.uv_layers.new().data.foreach_set('uv',np.float32(U).ravel())
 bm=bmesh.new();bm.from_mesh(m);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
 assert all(e.is_manifold and e.is_contiguous for e in bm.edges) and all(f.calc_area()>1e-9 for f in bm.faces)
 assert len(bm.faces)<300 and bm.calc_volume(signed=True)>0
 bm.to_mesh(m);bm.free();m.update();return o
names=['bud','half','bloom'];sets={};report=[]
for bird in birds:
 xs=[a.co.x for a in bird.data.vertices];mid=(min(xs)+max(xs))/2;w=max(xs)-mid;scale=w/8.46508
 kind=bird.name.split('-')[1]
 for stage,label in enumerate(names):
  group=[]
  for side in [-1,1]:
   for slot,f in [('inner',.345),('outer',.57)]:
    x=mid+side*w*f;y={'starter':[-3.6,-2.82],'swept':[-3.2,-2.32],'heavy':[-3.6,-2.52]}[kind][int(slot=='outer')]*scale;z,n=surface(bird,x,y);slope=-n[:2]/n[2]
    V,T,U,drop,count=shape(stage,slope)
    name=label+'-'+('left' if side<0 else 'right')+'-'+slot
    obj=make(kind+'-'+name,V*scale,T,U);obj.location=(x,y,z);group.append(obj)
    foot=[];clear=[]
    for j,p in enumerate(V*scale):
     try:height,_=surface(bird,x+p[0],y+p[1])
     except ValueError:continue
     delta=height-z-p[2]
     if j>=len(V)-4:foot.append(delta)
     if j<count:clear.append(delta*abs(n[2]))
    assert len(foot)==4 and min(clear)>0 and max(map(abs,foot))<.001
    # Exclude the glued tab itself. No other triangle may cut through the crane.
    tree=BVHTree.FromPolygons([p.co for p in bird.data.vertices],[list(f.vertices) for f in bird.data.polygons])
    flower=BVHTree.FromPolygons(V*scale+[x,y,z],T[:-12],all_triangles=True)
    assert not tree.overlap(flower),(kind,name,tree.overlap(flower)[:3])
    report.append(dict(crane=kind,model=name,triangles=len(T),tab=[x-mid,y,z],slope=slope.tolist(),drop=drop*scale,clearance=min(clear),tab_error=max(map(abs,foot)),width=float(np.ptp(V[:count,0])*scale)))
  sets[kind,stage]=group
(D/'measurements.json').write_text(json.dumps(report,indent=2))
print('max foot error',max(r['tab_error'] for r in report),'min gap',min(r['clearance'] for r in report),len(T))
exec((D/'render.py').read_text())
