"""Read back the local draft. No Studio connection, uploads or place writes."""
import sys
import hashlib
from collections import Counter
import numpy as np
from build import assemble,out,root,growth,span,slope,hull,template

# Position and normal triples from the approved, unpainted FlightTest build.
# Index expansion makes this insensitive to seams in texture coordinates.
APPROVED={
    "body":"5e94dcc321250412496c0050a760f6ef3e45d9e69f002c00b35659c66d8da012",
    "Arc":"fe832b3c673c000da5d81c4480786a88d59cbd280e461709b45e0227a6198cf4",
    "Disk":"fa7da042a81aeffd7e808a81c2127ae40a31bea1cf0cceba9f5363540c06181f",
    "Iris":"f4e1c196ebfad9fabfe08122c4a5d54487ec15d17b1052e1884f9ba42bc8bffc",
    "Core":"80db57fd462d7ddd74d15371f3fb0230982c002e9eb68b0b3abbc0c2b0b383d9",
}

sys.path.insert(0,str(root.parent/'assets'))
from pack import read_piece

def check():
    data=assemble()
    parts=data['pieces']
    bounds={}
    assert set(parts)=={'body','Disk','Iris','Arc','Core'}
    count=0
    for k,p in parts.items():
        v,n,uv,_,faces=read_piece((out/(k+'.mesh')).read_bytes())
        assert hashlib.sha256(v[faces].tobytes()+n[faces].tobytes()).hexdigest()==APPROVED[k],k
        count+=len(faces)
        assert np.isfinite(v).all() and uv.min()>0 and uv.max()<1
        edges=Counter((tuple(a),tuple(b)) for t in v[faces] for a,b in zip(t,np.roll(t,-1,axis=0)))
        assert all(freq==1 and edges[(b,a)]==1 for (a,b),freq in edges.items()),k
        # A closed single genus-zero airframe. Only the annular pieces
        # have a through hole. This catches loose caps and extra shells.
        characteristic=len(np.unique(v,axis=0))-len(edges)//2+len(faces)
        assert characteristic==(0 if k in ('Iris','Disk') else 2),k
        assert np.allclose(np.ptp(v,axis=0),p['size'],atol=1e-5),k
        assert abs(np.linalg.norm(n,axis=1)-1).max()<1e-5
        bounds[k]=(v.min(0)+p['center'],v.max(0)+p['center'])
    shell=hull()
    positions=np.array(list(shell.verts))
    for d in (-1,1):
        # Read each actual wing patch, including its seam with the base.
        for i in range(3):
            ids={v for f,g in zip(shell.faces,shell.groups)
                 if g[:3]==('crescent',d,i) for v in f}
            x,y,z=positions[list(ids)].T
            rise=y-.17+slope*(abs(x)-.8)
            assert abs(rise.min())<1e-6 and .18<rise.max()<.225
            assert sum(abs(rise)<1e-6)==16
        ids={v for f,g in zip(shell.faces,shell.groups)
             if g[:2]==('sail',d) for v in f}
        x,y,z=positions[list(ids)].T
        root=abs(y-.17+slope*(abs(x)-.8))<1e-6
        assert root.sum()==10 and np.isclose(z[root].min(),growth['fin_start'])
        assert np.max(abs(x[y>1.4]))>np.max(abs(x[root]))+.5
    # One welded nose point and a pair of real raised creases ahead of the core.
    assert sum(positions[:,2]==0)==1
    across=positions[positions[:,2]==7.65]
    assert np.min(across[abs(across[:,0])<.001,1])<0
    assert across[:,1].max()-across[abs(across[:,0])<.001,1].max()>.28
    lo,hi=bounds['body']
    assert np.allclose([lo[2],hi[2],hi[0],lo[0],hi[1],lo[1]],[0,16.83,span,-span,1.9,-.62],atol=1e-6)
    assert count<=6000
    for k in ('Disk','Iris','Core'):
        assert np.isclose(parts[k]['center'][2],growth['station'])
    assert np.isclose(bounds['Arc'][1][1],growth['arc_top'][0])
    assert np.isclose(bounds['Core'][0][1],growth['seat_floor'])
    assert growth['midpoint']<growth['station']<(growth['midpoint']+growth['fin_start'])/2
    for a in np.linspace(0,1,101):
        r=1+a*.5
        y=.55+.36*a
        outer=1.81+.59*a
        assert np.isclose(y-.72*r,growth['seat_floor'])
        assert growth['fin_start']-growth['station']-outer>=.97-1e-6
        assert y+.94*(1+.45/.94*a)<=growth['arc_top'][1]+1e-6
        # Even the closest approach keeps the two concentric lips apart.
        assert 1.23*outer/1.81*np.cos(np.pi/48)-1.04*r>.06
        assert y+.04-.035-outer*np.sin(np.deg2rad(5))>.30
    xml=template()
    assert xml.count('rbxassetid://'+data['texture'])==5 and xml.count('TextureContent')==5
    assert '.mesh' not in xml and 'rbxasset://' not in xml
    for p in parts.values():
        assert xml.count('rbxassetid://'+p['id'])==1
    print('Seam checks, approved surfaces and moving lens clearance passed.',count,'triangles.')

if __name__=='__main__':
    check()
