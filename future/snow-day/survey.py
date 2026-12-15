"""Convert local Studio measurements of upward faces to compact surface heights.
Usage: python -B survey.py DIRECTORY. Input rows hold three XYZ points in
sixteenths of a stud (signed little-endian short), grouped by building.
Only heights of exposed surfaces are kept in the vault, never source meshes.
"""
import sys
from pathlib import Path
import numpy as np

def sample(f):
    tri=np.fromfile(f,'<i2').reshape(-1,3,3).astype(float)/16
    lo=np.floor(tri.min((0,1))[[0,2]]).astype(int)
    hi=np.ceil(tri.max((0,1))[[0,2]]).astype(int)
    grid=np.full(hi-lo+1,-1000.)
    for runs in np.array_split(tri,1+len(tri)//1800):
        a,b,c=runs.transpose(1,0,2)
        v=b-a
        w=c-a
        norm=np.cross(v,w)
        first=np.ceil(runs.min(1)[:,[0,2]]).astype(int)
        size=np.floor(runs.max(1)[:,[0,2]]).astype(int)+1-first
        area=size[:,0]*size[:,1]*(norm[:,1]>.02)
        idx=np.repeat(np.arange(len(runs)),area)
        offset=np.arange(len(idx))-(np.cumsum(area)-area)[idx]
        x=first[idx,0]+offset%size[idx,0]
        z=first[idx,1]+offset//size[idx,0]
        dx=x-a[idx,0]
        dz=z-a[idx,2]
        p=(dz*w[idx,0]-dx*w[idx,2])/norm[idx,1]
        q=(dx*v[idx,2]-dz*v[idx,0])/norm[idx,1]
        valid=(p>=-1e-6)&(q>=-1e-6)&(p+q<=1.000001)
        h=a[idx,1]+p*v[idx,1]+q*w[idx,1]
        np.maximum.at(grid,(x[valid]-lo[0],z[valid]-lo[1]),h[valid])
    return lo,np.rint(grid*16).astype('<i2')

if __name__=='__main__':
    data={}
    for f in sorted(Path(sys.argv[1]).glob('*.bin')):
        # The distant scenery through the windows lies outside the room.
        if f.stem=='house':continue
        loc,heights=sample(f)
        data[f.stem]=heights
        data[f.stem+'_origin']=loc
    np.savez_compressed(Path(__file__).with_name('surfaces.npz'),**data)
    print(len(data)//2,'measured height fields')
