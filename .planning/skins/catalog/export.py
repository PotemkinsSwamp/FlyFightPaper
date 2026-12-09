"""Blender export from approved NPZ and the live review's UV/cloth extractors."""
import sys,json,bpy,numpy as np
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from catalog_data import *
sys.path.insert(0,str(live))
from panels import groups
out=Path(sys.argv[-1])
bpy.ops.wm.read_factory_settings(use_empty=True)
spec={}
def add(name,v,t,uv,mask=None,smooth=False):
 if mask is None:mask=np.ones(len(t),bool)
 ids,ft=np.unique(t[mask],return_inverse=True)
 pts=v[ids]
 lo,hi=pts.min(0),pts.max(0)
 assert np.all(hi-lo>.00001),(k,name,hi-lo)
 tag=k+'__'+name
 mesh=bpy.data.meshes.new(tag)
 # Compensate for the half turn on FBX import. Each piece is centred locally.
 q=(pts-(lo+hi)/2)[:,[0,2,1]]*[-1,1,1]
 mesh.from_pydata(q.tolist(),[],ft.reshape(-1,3).tolist())
 layer=mesh.uv_layers.new()
 layer.data.foreach_set('uv',np.ascontiguousarray(uv[mask],dtype=np.float32).ravel())
 if smooth:
  for f in mesh.polygons:f.use_smooth=True
 mesh.update()
 obj=bpy.data.objects.new(tag,mesh)
 bpy.context.scene.collection.objects.link(obj)
 i=len(bpy.context.scene.objects)
 obj.location=(12*(i%8),12*(i//8),0)
 pieces[name]=dict(min=lo.round(7).tolist(),max=hi.round(7).tolist())
def points(a,scale=1):
 return (a['V'][:,[1,2,0]]*scale-[0,0,centre])*8.4
for k,(_,_,trail,centre,tail) in rows.items():
 d=folder(k);orig=d/'mesh.npz'
 path=out/({'bumblebee':'bee'}.get(k,k)+'.npz') if k in ('bumblebee','pirate','mech','rocket') else orig
 a=np.load(path);v=points(a,1/1040 if k=='phantom' else 1);t=a['T'];uv=a['uv']
 pieces={};kind={'bumblebee':'bee','pixel_invader':'pixel','crystal_jet':'crystal'}.get(k,k)
 labels=np.full(len(t),'body',dtype='<U24')
 for name,indices in (groups(kind,orig,path) if kind in ("mech","pixel","ufo","crystal") else {}).items():
  if k=='mech':mask=np.isin(t,np.array(indices)-1).all(1)
  else:mask=np.isin(np.arange(len(t)),np.array(indices)-1)
  assert np.all(labels[mask]=='body')
  labels[mask]='panel'+name
 for name in np.unique(labels):add(str(name),v,t,uv,labels==name,k=='phantom')
 if k=='bumblebee':
  for name in ('forewingR','forewingL','hindwingR','hindwingL'):
   b=np.load(out/(name+'.npz'));add(name,points(b),b['T'],b['uv'])
 if k in ('phantom','crystal_jet'):
  b=np.load(out/('flames.npz' if k=='phantom' else 'stones.npz'))
  if k=='phantom':add('flames',points(b),b['T'],b['uv'])
  else:
   for i in range(6):add('stone'+str(i+1),points(b),b['T'],b['uv'],b['T'][:,0]//(len(b['V'])//6)==i)
 if k in ('pirate','phantom'):
  rig=read(out/('cloth.json' if k=='pirate' else 'motion.json'))
  rig['rest']=(v/8.4*16.83).round(5).tolist()
  if k=='phantom':rig['fireRest']=(points(b)/8.4*16.83).round(5).tolist()
  (here/(k+'-cloth.json')).write_text(json.dumps(rig,separators=(',',':')))
 # Measure the span, wing plane, root chord and centreline underside from the original.
 x,y,z=v.T;half=float(max(abs(x)));outer=abs(x)>.53*half
 wy=float(np.median(y[outer]));rootX=half*.26
 chord=(abs(x)>.20*half)&(abs(x)<.54*half)&(abs(y-wy)<.45)
 tip=abs(x)>.95*half
 keel=[]
 for low in np.linspace(z.min(),z.max(),14)[:-1]:
  band=(z>=low)&(z<=low+np.ptp(z)/13+.00001)&(abs(x)<half*.26)
  if band.any():
   ix=np.flatnonzero(band)[y[band].argmin()];keel.append([float(y[ix]),float(z[ix])])
 keel.sort(key=lambda p:p[1])
 even=dict(wing_y=wy,half_span=half,body_x=rootX,wing=dict(root_x=rootX,front_z=float(z[chord].min()),back_z=float(z[chord].max()),tip_x=half,tip_z=float(np.mean(z[tip])),under_y=float(np.percentile(y[outer],15))),keel=keel)
 # Keep decorative pieces out of the collision silhouette. The query copy is never drawn.
 hit=np.ones(len(t),bool)
 if k in ('pirate','rocket','mech','bumblebee'):
  h=np.load(orig);names=h['names'][h['part']]
  # Blender's exported face order can differ. Select by original labels on original triangles.
  keep=np.array([not any(s.lower().startswith(q) for q in ('flag','sail','mast','antenna','forewing','hindwing')) for s in names])
  add('hullHit',points(h),h['T'],np.zeros((len(names),3,2)),keep)
 else:add('hullHit',v,t,uv,hit)
 spec[k]=dict(hitPiece='hullHit',even=even,pieces=pieces,motionKind=kind)
 print(k,len(pieces),len(keel))
write(out/'bounds.json',spec)
bpy.ops.export_scene.fbx(filepath=str(out/'fold_hulls.fbx'),object_types={'MESH'},global_scale=.01,apply_unit_scale=False,apply_scale_options='FBX_SCALE_NONE',axis_forward='-Z',axis_up='Y',use_mesh_modifiers=False,use_triangles=True,mesh_smooth_type='FACE',bake_anim=False,path_mode='STRIP',embed_textures=False)

