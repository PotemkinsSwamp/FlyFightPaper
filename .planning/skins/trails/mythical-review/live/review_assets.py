"""Read the approved mesh, separating translucent wings when needed for Studio."""
from pathlib import Path
import sys
import bpy
import numpy as np

skin=sys.argv[-2]
folder=Path(__file__).resolve().parents[3]/{'bee':'bumblebee/build/whole-08','pirate':'pirate/build/r13'}[skin]
out=Path(sys.argv[-1])
with bpy.data.libraries.load(str(folder/'model.blend')) as (src,dst):
    dst.objects=['skin']
mesh=dst.objects[0].data
model=np.load(folder/'mesh.npz')
vertices=np.array([tuple(v.co) for v in mesh.vertices])
faces=np.array([tuple(f.vertices) for f in mesh.polygons])
assert np.allclose(vertices,model['V']) and np.array_equal(faces,model['T'])
uv=np.array([[tuple(mesh.uv_layers.active.data[i].uv) for i in f.loop_indices] for f in mesh.polygons])
labels=model['names'][model['part']]
if skin=='pirate':
    groups={'pirate':np.ones(len(faces),dtype=bool)}
else:
    right=vertices[faces,1].mean(axis=1)>0
    groups={'bee':~np.isin(labels,['forewing','hindwing'])}
    for wing in ('forewing','hindwing'):
        for suffix,mask in [('R',right),('L',~right)]:
            groups[wing+suffix]=(labels==wing)&mask
assert np.all(sum(groups.values())==1)
for name,mask in groups.items():
    ids,indices=np.unique(faces[mask],return_inverse=True)
    np.savez(out/(name+'.npz'),V=vertices[ids],T=indices.reshape(-1,3),uv=uv[mask])
    print(name,int(mask.sum()),'triangles')
