"""Check swept boxes against authored parts before exporting the place."""
from parts import *
from habitat import EXITS, UP, unit
from room import SEATS

def check(m):
    names,centers,extents,axes=zip(*m.solids)
    centers,axes=np.array(centers),np.array(axes)
    extents=np.array(extents)
    tests=[]
    world=np.einsum('jik,jk->ji',abs(axes),extents)
    def corridor(label,start,end,pad):
        # Conservative in part space. An empty result guarantees clearance.
        a,b=V(start),V(end)
        mid=(a+b)*.5
        half=abs(b-a)*.5+V(pad)
        local=np.einsum('ji,jik->jk',centers-mid,axes)
        margin=np.einsum('i,jik->jk',half,abs(axes))
        blocked=np.where((abs(local)<extents+margin-1e-5).all(axis=1) &
                         (abs(centers-mid)<world+half-1e-5).all(axis=1))[0]
        overlaps=[]
        for k in blocked:
            dirs=np.cross(I[:,None,:],axes[k].T).reshape(9,3)
            if not (abs(dirs@(centers[k]-mid))>abs(dirs)@half+abs(dirs@axes[k])@extents[k]+1e-6).any():
                overlaps.append(k)
        assert not overlaps,(label,[(names[k],centers[k].tolist()) for k in overlaps[:4]])
        tests.append(label)
    for x in SEATS:
        for s in [-1,1]:
            corridor('runway',(x,110.8,s*900),(x,110.8,s*771),(16,2,0))
            corridor('climb',(x,128,s*771),(x,128,s*570),(16,15,0))
    # Check the complete plane at each position. A banked or diving plane
    # cannot be represented by a line through the centers of the elbows.
    poses=0
    for a,b,start,end in m.paths:
        vertical=max(start[1],end[1])>.001
        cross=unit(np.cross(start,UP))
        count=max(1,math.ceil(np.linalg.norm(b-a)/2))
        ids=np.where((abs(centers-(a+b)*.5)<world+abs(b-a)*.5+35).all(axis=1))[0]
        localAxes,scales=axes[ids],extents[ids]
        for t in np.linspace(0,1,count+1):
            f=unit(start*(1-t)+end*t)
            side=cross if vertical else unit(np.cross(f,UP))
            rot=np.column_stack([side,np.cross(side,f),f])
            p=a*(1-t)+b*t
            # Test the wide plane in either lane and both ways around every fork.
            for offset,half in ([(0,(16,6,14))] if vertical else
                               [(-8,(16,6,14)),(8,(16,6,14)),(-16,(6.5,4,10)),(16,(6.5,4,10))]):
                gap=centers[ids]-(p+side*offset)
                local=np.einsum('ji,jik->jk',gap,localAxes)
                relative=rot.T@localAxes
                proj=abs(relative)
                hits=(abs(local)<scales+np.einsum('i,jik->jk',half,proj)).all(axis=1)
                hits&=(abs(gap@rot)<half+np.einsum('jik,jk->ji',proj,scales)).all(axis=1)
                # The nine edge cross products complete the separating-axis test.
                blocked=[]
                for k in np.flatnonzero(hits):
                    dirs=np.cross(rot.T[:,None,:],localAxes[k].T).reshape(9,3)
                    spans=abs(dirs@rot)@half+abs(dirs@localAxes[k])@scales[k]
                    if not (abs(dirs@gap[k])>spans+1e-6).any():
                        blocked.append(ids[k])
                assert not len(blocked),('bend',p,offset,[(names[k],centers[k]) for k in blocked[:3]])
                poses+=1
        tests.append('tube')
    print(poses,'plane clearance samples')
    for x,z in EXITS:
        corridor('exit',(x,72,z),(x,260,z),(16,0,6))
    corridor('volcano',( -335,133,0),(335,133,0),(0,11,13))
    corridor('underpass',(-335,79,0),(335,79,0),(0,14,13))
    corridor('magnet',(-550,180,410),(-550,180,522),(13,10,0))
    corridor('magnifier',(740,300,-84),(895,300,-84),(0,11,16))
    corridor('tape',(-808,335,-145),(-808,335,-78),(16,8,0))
    for z in (-560,540):
        corridor('cart',(0,82,z-85),(0,82,z+85),(16,12,0))
    corridor('cart',(-1280,82,520),(-1120,82,520),(0,12,16))
    for s in [-1,1]:
        corridor('books',(530*s,82,-270*s),(675*s,82,-270*s),(0,12,13))
    for h in (143,243,343):
        corridor('ring',(-360,h-22,760),(-360,h+22,760),(13,0,13))
    print(len(tests),'clear corridors, incl. 12 launches and 6 tube openings')
