"""Orthographic projections of the actual triangles, with UVs and occlusion.
Run from wind-up-rex with the Node art dependencies available. This rebuilds Tin.png.
"""
from model import *
import cv2
tex=None
def render(name,ang,elev,w,h,zoom=None,pose=(0,0)):
    a,b=np.deg2rad([ang,elev])
    right=np.array([np.cos(a),-np.sin(a),0])
    up=np.array([np.sin(a)*np.sin(b),np.cos(a)*np.sin(b),np.cos(b)])
    view=np.cross(right,up)
    proj=np.stack([right,-up,view]).T
    verts=[];tris=[];uv=[]
    for n,V,T,U in objects:
        v=V.copy()
        if n in [7,8,10]:
            r=np.deg2rad(pose[0]);p=np.array([132,-10])
            v[:,[0,2]]=(v[:,[0,2]]-p)@np.array([[np.cos(r),np.sin(r)],[-np.sin(r),np.cos(r)]])+p
        if n in [25,26,27]:
            r=np.deg2rad(pose[1]);p=np.array([262,0])
            v[:,:2]=(v[:,:2]-p)@np.array([[np.cos(r),np.sin(r)],[-np.sin(r),np.cos(r)]])+p
        tris.extend(T+len(verts));verts.extend(v);uv.extend(U)
    V=np.array(verts);T=np.array(tris)
    p=V@proj
    mid=(p.max(0)+p.min(0))/2
    k=zoom or min((w-30)/np.ptp(p[:,0]),(h-30)/np.ptp(p[:,1]))
    p[:,:2]=(p[:,:2]-mid[:2])*k+[w/2,h/2]
    depth=np.full((h,w),-1e5)
    im=np.zeros((h,w,4))
    lamp=np.array([-.4,-.5,.77])
    normals=np.cross(V[T[:,1]]-V[T[:,0]],V[T[:,2]]-V[T[:,0]])
    normals/=np.linalg.norm(normals,axis=1)[:,None]
    half=view+lamp;half/=np.linalg.norm(half)
    for face,n,st in zip(T,normals,uv):
        if n@view<1e-6:continue
        tri=p[face];(x,y)=np.maximum(0,tri[:,:2].min(0).astype(int));X,Y=np.minimum([w,h],tri[:,:2].max(0).astype(int)+1)
        if X<=x or Y<=y:continue
        A,B,C=tri
        dy,dx=np.mgrid[y:Y,x:X]
        u,v=(np.linalg.inv(np.stack([B[:2]-A[:2],C[:2]-A[:2]]).T)@np.stack([(dx-A[0]).ravel(),(dy-A[1]).ravel()])).reshape(2,Y-y,X-x)
        d=A[2]+u*(B[2]-A[2])+v*(C[2]-A[2])
        mask=(u>=-1e-6)&(v>=-1e-6)&(u+v<=1.000001)&(d>depth[y:Y,x:X])
        if not mask.any():continue
        depth[y:Y,x:X][mask]=d[mask]
        coords=((st[0]+u[mask,None]*(st[1]-st[0])+v[mask,None]*(st[2]-st[0]))*1024).astype(int)
        rgb=tex[coords[:,1],coords[:,0]]
        light=.61+.45*max(0,n@lamp)+.13*max(0,n[2])
        im[y:Y,x:X,:3][mask]=rgb*light+48*max(0,n@half)**20
        im[y:Y,x:X,3][mask]=255
    edge=np.zeros((h,w))
    for s in [1,3,7,13]:
        for ax in (0,1):
            for di in [-s,s]:
                diff=np.roll(depth,di,ax)-depth
                edge+=((diff>s/k)&(diff<30))*.023
    im[:,:,:3]*=(1-edge[:,:,None])
    cv2.imwrite(str(out/(name+'.png')),np.clip(im[:,:,[2,1,0,3]],0,255).astype('uint8'))
def validate():
    from shapely import union_all
    sys.path.insert(0,str(here.parents[2]/'.claude/skills/concept-to-blender'))
    from sheet_tools import _inside
    # Every separate solid intersects a neighbour, even when the rivet head is tiny.
    for i,(n,v,t,uv) in enumerate(objects):
        pts=np.concatenate([v,v[t].mean(1),(v[t[:,0]]+v[t[:,1]])/2])
        hits=[k for j,(k,q,r,u) in enumerate(objects)
              if i!=j and np.all(v.max(0)>q.min(0)) and np.all(v.min(0)<q.max(0))
              and _inside(pts,q,r).any()]
        assert hits,(n,v.mean(0))
    assert sum(n==33 for n,*_ in objects)==14
    handle=next(v for n,v,t,u in objects if n==27)
    rad=np.linalg.norm(handle[:,:2]-[262,0],axis=1).max()
    assert rad<55
    # Overhead comparison uses the actual outline traces, including the mirrored tail.
    trace=sheet['traces']['top']
    expected=[Polygon(loop) for loop in trace.values()]
    expected.append(Polygon([(2487-x,y) for x,y in trace['fins']]))
    ref=union_all(expected)
    projected=union_all([Polygon([(1243.5-y,32+x) for x,y,z in v[tri]])
                         for n,v,t,u in objects for tri in t if abs(np.cross(v[tri[1]]-v[tri[0]],v[tri[2]]-v[tri[0]])[2])>1e-6])
    overlap=(projected & ref).area/(projected | ref).area
    print('plan overlap',round(overlap,4),'crank gap',round(S*(55-rad),3))
    assert overlap>=.90

if __name__=='__main__':
    build(0)
    tex=cv2.imread(str(here/'Tin.png'))[:,:,::-1].astype(float)
    complete=objects[:]
    start=0
    for i,g in enumerate(groups,1):
        objects.clear()
        g()
        end=start+len(objects)
        objects[:]=complete[start:end]
        render('module'+str(i),48,31,520,330)
        start=end
    objects[:]=complete
    if '--whole' in sys.argv:
        validate()
        render('hero',48,31,1160,828)
        render('top',-90,90,560,600)
        render('chase',-90,19,960,480)
        render('bite',8,6,1200,410,pose=(10,90))
        render('side',0,0,1100,408,pose=(-6,0))
