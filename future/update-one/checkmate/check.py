"""Read back the local draft. No Studio connection, uploads or place writes."""
import sys
from collections import Counter
import numpy as np
from build import assemble,out,root

sys.path.insert(0,str(root.parent/'assets'))
from pack import read_piece

def check():
    data=assemble()
    parts=data['pieces']
    bounds={}
    assert len(parts)==14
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
    lo,hi=bounds['body']
    assert np.allclose([lo[2],hi[2],hi[0]-lo[0]],[0,16.83,14.968276],rtol=0,atol=1e-6)
    assert 2.03<hi[1]<2.05
    foot,pearl=bounds['Queen1']
    assert .33<foot[1]<.345 and 2.52<pearl[1]<2.54
    assert all(bounds['Jewel'+str(i)][1][1]<pearl[1] for i in range(1,5))
    assert np.isclose(parts['Queen1']['center'][2],11.27)
    print('Closed surfaces and footprint verified.',count,'triangles.',data['folder'])

if __name__=='__main__':
    check()
