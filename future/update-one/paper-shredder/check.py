"""Check the saved files and sweep the cutting teeth against the lid."""
import json, math, struct
from shapely import Polygon, Point
import build as b

data=json.loads((b.out/'index.json').read_text())
total=0
for name,item in data['parts'].items():
    with (b.out/(name+'.mesh')).open('rb') as f:
        assert f.readline()==b'version 2.00\n'
        header,stride,width,n,t=struct.unpack('<HBBII',f.read(12))
        assert (header,stride,width)==(12,36,12)
        assert n==item['vertices'] and t==item['triangles']
        f.seek(stride*n,1)
        for _ in range(t):
            face=struct.unpack('<3I',f.read(12))
            assert max(face)<n and len(set(face))==3
        assert not f.read()
        if name=='TrailSample':assert t==180
        else:total+=t
assert total==data['triangles']
assert Polygon(b.wing).contains(Polygon(b.rim))
opening=Polygon(b.slot)
assert Polygon(b.rim).contains(opening)
for x,z in b.bolts:
    assert not opening.intersects(Point(x,z).buffer(.23))
inclination=.092
c,s=math.cos(inclination),math.sin(inclination)
import numpy as np
from shapely import contains_xy
# Check the inside of each actual triangular facet rather than an enclosing box.
def verify(points,tag):
    x,y,z=points.T
    below=(y<-.038)
    assert y.min()>-1.29,(tag,y.min())
    under=points[below]
    for loop,nextloop,high,low in [(b.pan,b.mid,-.036,-.73),(b.mid,b.floor,-.73,-1.29)]:
        q=under[(under[:,1]>=low)&(under[:,1]<=high)]
        if not len(q):continue
        for i in range(len(loop)):
            a,bx=loop[i-1],loop[i]
            cc,d=nextloop[i],nextloop[i-1]
            corners=np.array([(r,h,t) for (r,t),h in [(a,high),(bx,high),(cc,low),(d,low)]])
            for tri in (corners[[0,1,2]],corners[[0,2,3]]):
                normal=np.cross(tri[1]-tri[0],tri[2]-tri[0])
                lengths=np.sum((q-tri[0])*normal,axis=1)/np.linalg.norm(normal)
                # Only adjacent triangles spanning this X or Z range matter.
                axis=0 if abs(normal[2])>abs(normal[0]) else 2
                weights=(q[:,1]-low)/(high-low)
                l=(corners[0,axis]*weights+corners[3,axis]*(1-weights))
                r=(corners[1,axis]*weights+corners[2,axis]*(1-weights))
                mid=(corners[0,axis]*weights+corners[2,axis]*(1-weights))
                if tri[1,1]==high:l=mid
                else:r=mid
                v=lengths[(q[:,axis]-l)*(q[:,axis]-r)<=0]
                assert not len(v) or v.max()<=1e-6,(tag,i,v.max())
    slab=(y>=-.038)&(y<=.1015)
    bad=points[slab][~contains_xy(opening,x[slab],z[slab])]
    assert not len(bad),(tag,"top",len(bad),bad[0])
for sign in [-1,1]:
    stations=[(j-2-.25*sign,.12,.47) for j in range(5)]
    stations+=[(-2.52,.109,.35),(2.52,.109,.35),(0,2.73,.28)]
    for station,width,radius in stations:
        theta=np.arange(0,2*math.pi,.014)
        rows=[]
        for x in (station-width,station+width):
            h=radius*np.cos(theta)
            rows.extend(zip(c*x-s*h,-.317+s*x+c*h,sign*.42+radius*np.sin(theta)))
        verify(np.array(rows),(sign,station))
    high=.239 if sign>0 else -.199
    verify(np.array([(sign*x,y,z) for x in (2.61,2.78) for z in (-.747,.755)
                     for y in np.linspace(high-.727,high,48)]),'bearings')
    for j in range(5):
        station=j-2-.25*sign
        clashes=[]
        for step in range(360):
            angle=math.radians(step)
            for x in (station-.12,station+.12):
                for r in (.33,.40,.47):
                    h=r*math.cos(angle)
                    y=-.317+s*x+c*h
                    if -.038<=y<=.1015:
                        p=Point(c*x-s*h,sign*.42+r*math.sin(angle))
                        if not opening.contains(p):clashes.append(p)
        if clashes: print('Clashes',sign,j,len(clashes),clashes[0])
        assert not clashes
print(f'Checked all ten cutter stations and {total} triangles. {8000-2*total} left for center and tail.')
