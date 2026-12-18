"""Sample the actual R09 wings where a packaging envelope spans open air."""
from pathlib import Path
import json
import numpy as np

HERE=Path(__file__).resolve().parent
mesh=np.load(HERE.parents[2]/'.planning/skins/crystal-jet/build/r09/mesh.npz')
vertices=mesh['V'].copy()
vertices[:,0]=(vertices[:,0]-vertices[:,0].min())/np.ptp(vertices[:,0])
vertices[:,1]/=vertices[:,1].max()
vertices[:,2]=(vertices[:,2]-vertices[:,2].min())/np.ptp(vertices[:,2])
# The wing is mirrored. Use barycentric intersections in the top projection.
a,b,c=vertices[mesh['T']].transpose(1,0,2)
x,y,z=a.T
dx,dy,dz=(b-a).T
ex,ey,ez=(c-a).T
det=dx*ey-dy*ex
widths=json.loads((HERE/'mint/widths.json').read_text())['crystal_jet']

def thickness(u,w):
    with np.errstate(all='ignore'):
        r=((u-x)*ey-(w-y)*ex)/det
        t=(dx*(w-y)-dy*(u-x))/det
        h=(z+dz*r+ez*t)[(r>=0)&(t>=0)&(r+t<=1)]
    if not len(h):
        return False
    return [round(h.min()*100),round(h.max()*100)]

rows=[]
# No roots in the last two sections where the split exhaust leaves gaps.
for u in np.arange(1,31)/32:
    half=np.interp(u,np.linspace(0,1,17),widths)
    rows.append([thickness(u,frac*half) for frac in np.arange(10)/10])
assert all(any(row) for row in rows)
(HERE/'crystal-surface.json').write_text('[\n'+',\n'.join(json.dumps(row,separators=(',',':')) for row in rows)+'\n]\n',encoding='utf8')
