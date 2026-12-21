"""Read back the local draft. No Studio connection, uploads or place writes."""
import sys
from collections import Counter
import numpy as np
from build import assemble,out,root,growth,span

sys.path.insert(0,str(root.parent/'assets'))
from pack import read_piece

def check():
    data=assemble()
    parts=data['pieces']
    bounds={}
    assert len(parts)==12
    count=0
    for k,p in parts.items():
        v,n,uv,_,faces=read_piece((out/(k+'.mesh')).read_bytes())
        count+=len(faces)
        assert np.isfinite(v).all() and uv.min()>0 and uv.max()<1
        edges=Counter((tuple(a),tuple(b)) for t in v[faces] for a,b in zip(t,np.roll(t,-1,axis=0)))
        assert all(freq==edges[(b,a)] for (a,b),freq in edges.items()),k
        assert np.allclose(np.ptp(v,axis=0),p['size'],atol=1e-5),k
        assert abs(np.linalg.norm(n,axis=1)-1).max()<1e-5
        bounds[k]=(v.min(0)+p['center'],v.max(0)+p['center'])
        if k.startswith('Plate'):
            # The light strip intersects the sloping deck and tapers at
            # both ends. A block floating above the wing cannot pass.
            x,y,z=(v+p['center']).T
            height=y-.17+.51*(np.abs(x)-.8)/(span-.8)
            assert -.025<height.min()<0 and .15<height.max()<.18
            # The outer crescents turn back at their tips. Their farthest
            # aft vertex is mid-curve, so use the longitudinal texture axis.
            t=(uv[:,1]*1024-217)/197
            for end in (0,.976):
                h=height[np.isclose(t,end,atol=.001)]
                assert len(h)>=3 and h.min()<0 and .01<h.max()<.02
    lo,hi=bounds['body']
    assert np.allclose([lo[2],hi[2],hi[0],lo[0],hi[1],lo[1]],[0,16.83,span,-span,1.9,-.62],atol=1e-6)
    for i in (1,3,5):
        a,b=[parts['Plate'+str(j)] for j in [i,i+1]]
        assert np.allclose(np.array(a['center'])*[-1,1,1],b['center'])
        assert np.allclose(a['size'],b['size'])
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
        assert 1.04*r>1.01*outer/1.81
        assert y+.04-.035-outer*np.sin(np.deg2rad(5))>.30
    print('Closed meshes, folded silhouette, plate pairs, moving lens and clearance verified.',count,'triangles.')

if __name__=='__main__':
    check()
