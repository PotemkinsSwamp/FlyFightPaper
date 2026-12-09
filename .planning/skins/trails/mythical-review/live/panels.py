"""Select moving surfaces from the approved mesh, in mesh.lua insertion order."""
import numpy as np

def groups(skin, original, exported):
    a,b=np.load(original),np.load(exported)
    # Blender may reorder faces. Match by their actual corners.
    def key(t):
        return tuple(sorted(tuple(row) for row in t.round(5)))
    triangles=a['V'][a['T']]
    names=a['names'][a['part']]
    if original!=exported:
        lookup={key(t):s for t,s in zip(triangles,names)}
        triangles=b['V'][b['T']]
        names=np.array([lookup[key(t)] for t in triangles])
    x,y,z=triangles.mean(1).T
    out={}
    def add(label,mask,vertices=False):
        indices=np.unique(b['T'][mask]) if vertices else np.flatnonzero(mask)
        assert len(indices),label
        out[label]=(indices+1).tolist()
    if skin=='mech':
        for sign,side in [(-1,'L'),(1,'R')]:
            for i in range(1,6):
                add(side+str(i),(names=='vent_slat'+str(i))&(sign*y>0),True)
            add(side+'ram',(names=='pod_band')&(sign*y>0),True)
    elif skin=='pixel':
        for label,prefix in [('left','18'),('right','20'),('middle','19'),('pads','13'),('tips','12')]:
            add(label,np.char.startswith(names,'part_'+prefix+'_'))
    elif skin=='ufo':
        u,v=a['uv'].mean(1).T
        lens=(abs(u-.625)<.11)&(abs(v-.125)<.11)
        for sign,side in [(-1,'L'),(1,'R')]:
            add(side,lens&(sign*y>0))
        for i in range(4):
            add(str(i+1),np.isin([s.split()[0] for s in names],[str(16+i),str(22+i)]))
    elif skin=='crystal':
        add('core',names=='Outlet crystal')
    return out
