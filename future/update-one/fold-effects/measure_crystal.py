"""Measure the upper and lower skin for the roots and fissures of Crystallized."""
from pathlib import Path
import json
import struct
import numpy as np

HERE=Path(__file__).resolve().parent
widths=json.loads((HERE/'mint/widths.json').read_text())

def sample(vertices,triangles,skin):
    # Coordinates are nose-to-tail, across the wings and up.
    vertices=vertices.astype(float)
    vertices[:,0]=(vertices[:,0]-vertices[:,0].min())/np.ptp(vertices[:,0])
    vertices[:,1]/=vertices[:,1].max()
    vertices[:,2]=(vertices[:,2]-vertices[:,2].min())/np.ptp(vertices[:,2])
    a,b,c=vertices[triangles].transpose(1,0,2)
    x,y,z=a.T
    dx,dy,dz=(b-a).T
    ex,ey,ez=(c-a).T
    det=dx*ey-dy*ex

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
    end=30 if skin=='toybox_wind_up_rex' else 31
    for u in np.arange(1,end)/32:
        half=np.interp(u,np.linspace(0,1,17),widths[skin])
        rows.append([thickness(u,frac*half) for frac in np.arange(10)/10])
    assert all(row[0] for row in rows)
    return '[\n'+',\n'.join(json.dumps(row,separators=(',',':')) for row in rows)+'\n]'

jet=np.load(HERE.parents[2]/'.planning/skins/crystal-jet/build/r09/mesh.npz')
# Use the enamel body itself. Moving jaw and winding key are separate pieces.
data=(HERE.parent/'wind-up-rex/Body.mesh').read_bytes()
version,raw=data.split(b'\n',1)
header,stride,face,n,m=struct.unpack_from('<HBBII',raw)
assert version==b'version 2.00' and (header,stride,face)==(12,36,12)
points=np.frombuffer(raw,'<f4',count=n*9,offset=header).reshape(n,9)
indices=np.frombuffer(raw,'<u4',count=m*3,offset=header+n*stride).reshape(m,3)
jet_rows=sample(jet['V'],jet['T'],'crystal_jet')
rex_rows=sample(points[:,[2,0,1]],indices,'toybox_wind_up_rex')
(HERE/'crystal-surface.json').write_text(
    '{"crystal_jet":'+jet_rows+',\n"toybox_wind_up_rex":'+rex_rows+'}\n',encoding='utf8')
