"""Check the saved Blender geometry, shared boundary, texture coordinates and light copy."""
from pathlib import Path
import numpy as np
D=Path(__file__).resolve().parent
a=np.load(D/'wing.npz');o=np.load(D/'../../r01/mesh.npz')
v,t,k=a['V'],a['T'],a['tags']
def triangles(v,t):
 return {tuple(sorted(tuple(row) for row in q)) for q in v[t]}
orig=o['T'][o['tags']=='WingL']-782
walls=orig[np.all(np.isin(orig,list(range(28,35))+list(range(103,110))),axis=1)&(orig.min(1)<75)&(orig.max(1)>=75)]
assert len(walls)==14 and triangles(o['V'],walls+782)<=triangles(v,t[k=='Cloth'])
assert np.array_equal(v[t[k=='Light']],o['V'][o['T'][o['tags']=='WingLightL']])
print('14 tear walls and 24 luminous triangles match exactly')
if __name__=='__main__':
 try:import bpy
 except ImportError:bpy=None
 if bpy:
  import bmesh
  from mathutils.bvhtree import BVHTree
  ob=bpy.data.objects['Phantom left wing study'];m=ob.data
  assert len([x for x in bpy.context.scene.objects if x.type=='MESH'])==1
  assert np.allclose(np.array([tuple(p.co) for p in m.vertices])*1040,v,atol=.00005)
  assert np.array_equal([tuple(f.vertices) for f in m.polygons],t)
  assert np.allclose([tuple(q.uv) for q in m.uv_layers['Baked'].data],a['uv'].reshape(-1,2))
  assert m.uv_layers['Baked'].active_render
  bm=bmesh.new();bm.from_mesh(m);bm.verts.ensure_lookup_table()
  assert all(e.is_manifold and e.is_contiguous for e in bm.edges)
  assert min(f.calc_area() for f in bm.faces)>0
  for tag in set(k):
   f=t[k==tag];tree=BVHTree.FromPolygons(v.tolist(),f.tolist(),all_triangles=True)
   bad=[(i,j) for i,j in tree.overlap(tree) if i<j and not set(f[i])&set(f[j])]
   assert not bad,(tag,bad[:4])
  # Root vertices are shared by both sides of the cloth. There is no cap or seam here.
  n=len(a['root']);assert np.allclose(v[:n],a['root'][::-1]*[1,-1,1])
  hard=[]
  for i in range(n-1):
   e=bm.edges.get((bm.verts[i],bm.verts[i+1]));assert e and len(e.link_faces)==2
   if not e.smooth:hard.append(i)
  print('Shared root edges',n-1,'sharp',hard);assert not hard
  print('Saved mesh, winding, self-intersections and atlas verified')
 else:
  from PIL import Image
  from wing import sample,hv,ht
  for p,q in zip(a['root'],a['root'][1:]):
   for x,y,z in np.linspace(p,q,15):assert abs(sample(hv,ht,x,y)-z)<.0001
  old=o['uv'][o['tags']=='WingLightL']*1024;new=a['uv'][k=='Light']*1024
  for key in ['color','glow']:
   src=np.array(Image.open(D/'../../r01'/('skin-'+key+'.png')))[::-1];dst=np.array(Image.open(D/(key+'.png')))[::-1]
   for x,y in zip(old,new):
    delta=y-x;dx,dy=np.rint(delta[0]).astype(int);assert np.allclose(delta,[dx,dy])
    l,b=np.maximum(0,np.floor(x.min(0)).astype(int)-2);r,h=np.minimum(1024,np.ceil(x.max(0)).astype(int)+2)
    assert np.array_equal(src[b:h,l:r],dst[b+dy:h+dy,l+dx:r+dx])
  for name in ['rear','chase','top','checker-top','checker-rear']:
   im=Image.open(D/(name+'.png'));l,b,r,h=im.getbbox();assert l*b>0 and r<im.width and h<im.height
  print('Original colour and glow pixels, fitted shoulder and render margins verified')
