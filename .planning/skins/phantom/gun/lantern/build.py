import bpy as b,bmesh,numpy as np,math,json
from pathlib import Path
from mathutils import Vector
from mathutils.bvhtree import BVHTree
D=Path(__file__).resolve().parent;P=D.parents[1];R=P/'build/r11'
b.ops.wm.read_factory_settings(use_empty=True);s=b.context.scene
V=[];T=[];U=[];parts=[]
iron=[(182,10),(246,10),(246,153),(182,153)]
glass=[(8,8),(160,8),(160,160),(8,160)]
def ring(points):
 a=len(V);V.extend(points);return list(range(a,len(V)))
def face(f,uv=iron):
 for j in range(2,len(f)):
  T.append([f[0],f[j-1],f[j]]);U.append([(uv[i][0]/256,1-uv[i][1]/256) for i in [0,j-1,j]])
def bridge(a,c,uv=iron):
 for j in range(len(a)):
  i=j-1;face([a[i],a[j],c[j],c[i]],uv)
def cap(a):
 for j in range(2,len(a)):face([a[0],a[j-1],a[j]])
def square(x,y,z,r):return ring([(x+r*i,y+r*j,z) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]])
def end(name):parts.append((name,len(T)))
# A thin octagonal seat and two perpendicular oval links. The exposed drop is 14 units.
rings=[ring([(4.4*math.cos(j*math.pi/4),4.4*math.sin(j*math.pi/4),z) for j in range(8)]) for z in [.65,-1.65]]
bridge(*rings);cap(rings[0]);cap(rings[1]);end('seat')
for k,cz in enumerate([-4.6,-10.6]):
 a=math.radians(45+90*k);along=np.array([math.cos(a),math.sin(a),0]);across=np.array([-math.sin(a),math.cos(a),0]);up=np.array([0,0,1]);rows=[]
 for j in range(10):
  t=math.tau*j/10;rad=along*math.sin(t)+up*math.cos(t)
  c=along*3.14*math.sin(t)+up*(cz+4.16*math.cos(t))
  rows.append(ring([c+1.01*(rad*math.cos(q)+across*math.sin(q)) for q in [0,math.pi/2,math.pi,1.5*math.pi]]))
 for j in range(10):bridge(rows[j-1],rows[j])
 end('link'+str(k+1))
rows=[square(0,0,z,r) for z,r in [(-14,2),(-26,19),(-28,19),(-29,15.7),(-54,15.7),(-55,18),(-58,18),(-59,16)]]
cap(rows[0]);cap(rows[-1])
for i in range(7):
 uv=[(73,186),(87,186),(146,244),(14,244)] if i==0 else glass if i==3 else iron
 bridge(rows[i],rows[i+1],uv)
end('cage')
for x in [-15.5,15.5]:
 for y in [-15.5,15.5]:
  a=square(x,y,-27.6,1.57);c=square(x,y,-55.4,1.57);bridge(a,c);cap(a);cap(c);end('post')
m=b.data.meshes.new('Phantom lantern');m.from_pydata(np.array(V)/1040,[],T);m.update()
o=b.data.objects.new('Phantom lantern',m);s.collection.objects.link(o)
m.uv_layers.new().data.foreach_set('uv',np.float32(U).ravel())
bm=bmesh.new();bm.from_mesh(m);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(m);bm.free();m.update()
assert len(T)<300
mat=b.data.materials.new('Iron and ghost glass');mat.use_nodes=True;m.materials.append(mat)
nt=mat.node_tree;bs=nt.nodes.get('Principled BSDF');bs.inputs['Roughness'].default_value=.54;bs.inputs['Specular IOR Level'].default_value=.21
def tex(name,y):
 a=nt.nodes.new('ShaderNodeTexImage');a.image=b.data.images.load(str(D/(name+'.png')));a.image.pack();a.location=(-690,y);return a
a=tex('color',320);g=tex('glow',-110);g.image.colorspace_settings.name='Non-Color'
nt.links.new(a.outputs[0],bs.inputs['Base Color']);nt.links.new(a.outputs[0],bs.inputs['Emission Color'])
mul=nt.nodes.new('ShaderNodeMath');mul.operation='MULTIPLY';mul.inputs[1].default_value=1.8;mul.location=(-320,-110);nt.links.new(g.outputs[0],mul.inputs[0]);nt.links.new(mul.outputs[0],bs.inputs['Emission Strength'])
b.context.view_layer.objects.active=o;o.select_set(True)
for area in b.context.screen.areas:
 if area.type=='VIEW_3D':
  sp=area.spaces.active;sp.region_3d.view_distance=.115;sp.region_3d.view_location=(0,0,-.028);sp.region_3d.view_rotation=Vector((1,.33,-.16)).to_track_quat('-Z','Y');sp.shading.color_type='TEXTURE';sp.clip_start=.0001;sp.overlay.show_overlays=False
b.ops.export_scene.fbx(filepath=str(D/'lantern.fbx'),use_selection=True,object_types={'MESH'},bake_anim=False,add_leaf_bones=False,path_mode='RELATIVE',mesh_smooth_type='FACE')
for im in [a.image,g.image]:im.filepath='//'+Path(im.filepath).name
b.ops.wm.save_as_mainfile(filepath=str(D/'lantern.blend'),compress=True)
(D/'parts.json').write_text(json.dumps(parts))
exec((D/'preview.py').read_text())
