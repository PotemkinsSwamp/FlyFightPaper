"""Bake the already-approved ten rock panels directly from ThreeMaps. Do not touch the core."""
from pathlib import Path
import sys
import json
import numpy as np
import xml.etree.ElementTree as ET

here=Path(__file__).resolve().parent
sys.path.insert(0,str(here.parent/'assets'))
from pack import pack
place=here.parents[4]/'science-lab/FlightTest/ThreeMaps-FlightTest.rbxlx'

def panels():
    raw=place.read_bytes()
    key=b'name="Name">Eruption kit<'
    assert raw.count(key)==1
    i=raw.index(key)
    start=raw.rindex(b'<Item class=',0,i)
    import re
    level=1
    for m in re.finditer(b'<Item |</Item>',raw[i:]):
        level+=1 if m[0]==b'<Item ' else -1
        if not level:break
    kit=ET.fromstring(raw[start:i+m.end()])
    core=None
    parts=[]
    for obj in kit.findall('Item'):
        prop={p.get('name'):p for p in obj.find('Properties')}
        name=prop['Name'].text
        def vector(key):return np.array([float(prop[key].findtext(a)) for a in 'XYZ'])
        pos=vector('CFrame')
        rot=np.array([[float(prop['CFrame'].findtext('R%d%d'%(i,j))) for j in range(3)] for i in range(3)])
        if name=='Core':
            assert np.allclose(rot,np.eye(3))
            core=pos
            continue
        assert name in ('Crust','Basalt') and prop['Material'].text=='272'
        color=int(prop['Color3uint8'].text)
        parts.append((pos,rot,vector('size')/2,[(color>>s)&255 for s in (16,8,0)]))
    assert len(parts)==10 and core is not None
    return [(p-core,r,d,c) for p,r,d,c in parts]

def geometry():
    verts,normals,colors,faces=[],[],[],[]
    for center,rot,half,tint in panels():
        for axis in range(3):
            for sign in (-1,1):
                normal=rot[:,axis]*sign
                base=center+normal*half[axis]
                a,b=(axis+1)%3,(axis+2)%3
                u,v=rot[:,a]*half[a],sign*rot[:,b]*half[b]
                index=len(verts)
                for x,y in [(-1,-1),(1,-1),(1,1),(-1,1)]:
                    verts.append(base+x*u+y*v)
                    normals.append(normal)
                    colors.append(tint)
                faces.extend([[index,index+1,index+2],[index,index+2,index+3]])
    v,n,c,f=map(np.array,(verts,normals,colors,faces))
    assert v.shape==(240,3) and f.shape==(120,3)
    a,b,d=v[f].transpose(1,0,2)
    assert np.all((np.cross(b-a,d-a)*n[f[:,0]]).sum(axis=1)>0)
    return v,n,None,c,f

if __name__=='__main__':
    out=here.parents[3]/'Vault'/'Approved'/'Clinker.glb'
    piece=geometry()
    pack(out,{'BasaltShell':piece})
    v=piece[0]
    print(json.dumps(dict(size=(v.max(0)-v.min(0)).tolist(),center=((v.max(0)+v.min(0))/2).tolist())))
