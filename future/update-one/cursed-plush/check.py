"""Measure closed parts, joins and overhead plan against the approved pattern."""
from look import *
def inspect(items):
    v,t,n,g,m=collect(items)
    links=[set() for _ in items]
    objids=np.repeat(np.arange(len(items)),[len(q[3]) for q in items])
    scene=EmbreeScene();obj=TriangleMesh(scene,v,t)
    a,b,c=v[t].transpose(1,0,2)
    for A,B in [(a,b),(b,c),(c,a)]:
        offset=.0001
        D=unit(B-A)
        hit=scene.run(A+offset*D,D,output=True)
        targets=hit['primID']
        for i in np.where((targets>=0)&(hit['tfar']<=np.linalg.norm(B-A,axis=1)-offset))[0]:
            j,k=objids[i],objids[targets[i]]
            if j!=k:links[j].add(k);links[k].add(j)
    seen=set();groups=[]
    for j in range(len(items)):
        if j in seen:continue
        visit=[j];group=set()
        while visit:
            i=visit.pop()
            if i not in group:
                group.add(i);visit.extend(links[i])
        seen.update(group)
        groups.append(group)
        if len(group)<60:
            print('Check inset',[(i,items[i][0],items[i][1],np.round(items[i][2].mean(0),1).tolist()) for i in group][:4])
    assert len(groups)==1, "A part is disconnected"
    # The two full panels must reach from below the wing up to the central fold.
    panels=[a[2] for a in items if a[0]==22]
    assert len(panels)==2
    for side,q in zip((-1,1),panels):
        assert (q[:,1]*side).min()<1 and (q[:,1]*side).max()>39
        assert q[:,2].min()<-12 and q[:,2].max()>28
    for k in [25,26]:
        leaves=[a[2] for a in items if a[0]==k and a[1]!='thread']
        loops=[a[2] for a in items if a[0]==k and a[1]=='thread']
        assert len(leaves)==2 and len(loops)==4
        # Both feet should separate below a narrow folded crest.
        gap=np.abs(leaves[0].reshape(5,9,3)[:,:,1].mean(1)-leaves[1].reshape(5,9,3)[:,:,1].mean(1))
        assert gap[0]>15 and gap[-1]<5 and np.all(np.diff(gap)<0)
        assert all(w[:,0].max()>455 for w in loops)
    assert all(a[4]=='jaw' for a in items if a[0] in (9,11))
    assert {r[4] for r in items if r[0]==3}=={'crown','jaw'}
    # Closed corners stay put for both the short lick and the full grin.
    upper=next(a[2] for a in items if a[0]==8 and a[4]=='grin' and a[1]=='gold')
    ends=upper.reshape(-1,5,3)[[0,-1]].mean(axis=1)
    for turn in np.linspace(0,.465,25):
        pivot=np.array([160.68,0,19.4])
        posed=(ends-pivot)@Rotation.from_rotvec([0,turn,0]).as_matrix().T+pivot
        assert np.max(np.linalg.norm(posed-ends,axis=1))<.65
    assert sum(a[0]==12 and a[4]=='grin' for a in items)==6
    print('Bounds in studs',np.ptp(v,axis=0)*S)
    print('Triangles',len(t))
    assert abs(np.ptp(v[:,0])-465)<.02 and abs(np.ptp(v[:,1])-445)<.02
    ref=np.array(Image.open('../concepts/cursed-plush.png').convert('RGB'))[20:510,1015:1495].astype('f')
    # Blue background, keep the largest connected material region and fill stitch holes.
    mask=((ref[:,:,0]-ref[:,:,1]>9)|((ref[:,:,1]-ref[:,:,0]>42)&(ref[:,:,2]-ref[:,:,1]<19))|((ref.mean(2)<73)&(ref[:,:,0]-ref[:,:,1]>-15))|(ref.mean(2)>211)).astype('uint8')
    contours,_=cv2.findContours(cv2.morphologyEx(mask,cv2.MORPH_CLOSE,np.ones((5,5),'uint8')),cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_SIMPLE)
    mask=cv2.drawContours(mask*0,[max(contours,key=cv2.contourArea)],0,1,-1).astype(bool)
    proj=v[:,[1,0]]+[239,13]
    drawn=np.zeros_like(mask,dtype='uint8')
    for f in t:cv2.fillConvexPoly(drawn,np.int32(np.rint(proj[f])),1)
    drawn=drawn.astype(bool)
    print('Overhead area overlap',np.sum(drawn&mask)/np.sum(drawn|mask))
    ref[mask&~drawn]=[213,49,59];ref[drawn&~mask]=[29,99,220]
    Image.fromarray(np.uint8(ref)).save(out/'Outline.png')
if __name__=='__main__': inspect(build())
