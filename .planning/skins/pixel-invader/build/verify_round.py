"""Independent round-three regression checks. Run with Blender in background."""
from pathlib import Path
import bpy,bmesh,numpy as np,json
B=Path(__file__).resolve().parent
rounds=[B/('r0'+str(i)) for i in (1,2,3)]
meshes=[np.load(r/'mesh.npz') for r in rounds]
def part(m,i):
    return m['V'][m['T'][m['map'][m['part']]==i]].reshape(-1,3)*480
def high(m,i):return part(m,i)[:,2].max()
a,b,c=meshes
# Wing tiles retain the round-two relief above the new wing surface.
assert abs((high(c,13)-high(c,11))-(high(b,13)-high(b,11)))<.001
for i in [2,3,4,5,6,7,8,9,10,11,12]:
    assert abs(high(c,i)-(high(a,i)+high(b,i))/2)<.01,i
for i in range(2,25):
    for op in [np.min,np.max]:
        assert np.allclose(op(part(b,i),axis=0)[:2],op(part(c,i),axis=0)[:2]),i
for i in range(18,25):assert np.array_equal(part(b,i),part(c,i))
assert [round(high(c,i)) for i in (15,16,17)]==[75,61,49]
assert abs(high(c,15)-high(c,9)-16)<.001
assert len(c['T'])<=len(b['T'])<4000
assert json.loads((rounds[1]/'spec.json').read_text())['mounts']==json.loads((rounds[2]/'spec.json').read_text())['mounts']
for folder,count,empties in [(rounds[2],3588,4),(B.parent/'gun',24,0)]:
    bpy.ops.wm.open_mainfile(filepath=str(folder/'model.blend'))
    scene=bpy.context.scene
    objects=[o for o in scene.objects if o.type=='MESH']
    assert len(objects)==1 and sum(o.type=='EMPTY' for o in scene.objects)==empties
    m=objects[0].data
    assert len(m.loop_triangles)==count and len(m.materials)==1 and len(m.uv_layers)==1
    bm=bmesh.new();bm.from_mesh(m)
    assert all(e.is_manifold and e.is_contiguous for e in bm.edges)
    bm.free()
    images=[i for i in bpy.data.images if i.packed_file]
    assert len(images)==3 and all(tuple(i.size)==(1024,1024) for i in images)
    if empties:
        assert np.allclose(np.array([v.co[:] for v in m.vertices]),c['V'])
        for j,xyz in enumerate(json.loads((folder/'spec.json').read_text())['mounts'],1):
            assert np.allclose(np.array(scene.objects['Gun'+str(j)].location)*480,xyz)
    print(folder.name,count,'triangles, packed maps and closed geometry verified')
