"""Run in the reopened round 9 file. Match all retained triangle corners to round 4."""
import bpy,numpy as np
from pathlib import Path
D=Path(__file__).resolve().parent
new=bpy.data.objects['Phantom']
with bpy.data.libraries.load(str(D.parent/'r04/model.blend')) as (src,dst):dst.objects=['Phantom']
old=dst.objects[0]
def corners(o,path,original):
 m=np.load(path/'mesh.npz');v=m['V'][m['T']]
 keep=~np.char.startswith(m['tags'],'Eye')&~np.char.startswith(m['tags'],'NoseFold')
 keep[m['tags']=='Shroud']=v[m['tags']=='Shroud',:,0].max(1)>191
 keep[m['tags']=='Keel']=v[m['tags']=='Keel',:,0].min(1)>=175
 if not original:keep=((m['uv'][:,:,1]*1024).min(1)>=124)|((m['uv'][:,:,1]*1024).max(1)<49)
 weights=[tuple(sorted((o.vertex_groups[g.group].name,g.weight) for g in p.groups)) for p in o.data.vertices]
 return [(tuple(o.data.vertices[i].co),weights[i],tuple(o.data.uv_layers.active.data[j].uv)) for f in o.data.polygons if keep[f.index] for i,j in zip(f.vertices,f.loop_indices)]
a=corners(old,D.parent/'r04',True);b=corners(new,D,False)
assert a==b and len(a)==15600
print('All retained positions, UVs and weights match in the saved files')
