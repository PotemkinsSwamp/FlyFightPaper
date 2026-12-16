"""Pack every Rex surface, then sample the existing solids for a tin finish.
This stage only computes UVs, ray hits and surface attributes. No vertex moves.
"""
import numpy as np
import xatlas
from embreex.rtcore_scene import EmbreeScene
from embreex.mesh_construction import TriangleMesh
from scipy.ndimage import distance_transform_edt, gaussian_filter
import subprocess

N=1024

def unit(a):
    return a/np.maximum(1.e-9,np.linalg.norm(a,axis=-1,keepdims=True))

def pack(objects):
    v=[];f=[];weight=[]
    for n,pts,tris,_ in objects:
        f.append(tris+len(v))
        v.extend(pts)
        gain=1.45 if n in (4,5,12,20,21,24,25,26,27,31,32,33,34,35,36) else 1
        weight.extend([gain]*len(pts))
    v=np.array(v,dtype='f');f=np.vstack(f).astype('i')
    a=xatlas.Atlas()
    # Joint faces use two uniform enamel samples outside the packed print.
    # Their borders are triangle edges, independent of texel coverage.
    ids=(np.vstack([o[3] for o in objects])[:,0,0]*16).astype(int)
    ordinary=ids<16
    a.add_mesh(v*np.array(weight,dtype='f')[:,None],f[ordinary].astype('uint32'))
    opt=xatlas.PackOptions()
    opt.resolution=N;opt.padding=4
    a.generate(pack_options=opt)
    remap,tri,st=a[0]
    assert np.array_equal(remap[tri],f[ordinary])
    uv=np.empty((len(f),3,2),'f')
    uv[ordinary]=st[tri]*[N,970]
    uv[ids==16]=[[212,991],[216,991],[212,995]]
    uv[ids==17]=[[788,991],[792,991],[788,995]]
    return v,f,uv

def surfaces(v,f,st):
    # Barycentric distances to sharp folds only. Do not light internal diagonals.
    A,B,C=v[f].transpose(1,0,2)
    normal=unit(np.cross(B-A,C-A))
    edges={};edge=np.zeros(f.shape,'f')
    for i,face in enumerate(f):
        for j in range(3):
            a,b=face[(j+1)%3],face[(j+2)%3]
            k,l=edges.get((b,a),(None,None))
            if k is None:
                edges[a,b]=(i,j)
            else:
                if st[i,0,1]>970 or st[k,0,1]>970:continue
                amount=np.clip((1-normal[i]@normal[k])/.28,0,1)
                if amount<.05:continue
                away=v[face[j]]-v[a]
                if away@normal[k]>0:amount*=-1
                edge[k,l]=edge[i,j]=amount
    heights=np.linalg.norm(np.cross(B-A,C-A),axis=1)[:,None]/np.linalg.norm(v[f[:,[1,2,0]]]-v[f[:,[2,0,1]]],axis=2)
    index=np.full((N,N),-1,'i')
    weights=np.zeros((N,N,3),'f')
    for i,(a,b,c) in enumerate(st):
        if a[1]>970:continue
        x,y=st[i].min(0).astype(int)
        X,Y=np.minimum(N,st[i].max(0).astype(int)+1)
        dy,dx=np.mgrid[y:Y,x:X]
        u,vv=(np.linalg.inv(np.stack([b-a,c-a]).T)@np.stack([(dx+.5-a[0]).ravel(),(dy+.5-a[1]).ravel()])).reshape(2,Y-y,X-x)
        mask=(u>=-1e-5)&(vv>=-1e-5)&(u+vv<=1.00001)
        index[y:Y,x:X][mask]=i
        weights[y:Y,x:X][mask]=np.stack([1-u-vv,u,vv],axis=-1)[mask]
    keep=index>=0
    ids=index[keep];bc=weights[keep]
    distance=bc*heights[ids]
    rim=np.max(np.maximum(0,edge[ids])*np.exp(-distance/1.22),axis=1)
    groove=np.max(np.maximum(0,-edge[ids])*np.exp(-distance/2.5),axis=1)
    return keep,ids,bc,normal[ids],rim,groove

def shadows(v,f,pos,n):
    scene=EmbreeScene()
    triangles=TriangleMesh(scene,v,f)
    origin=pos+n*.07
    # Short-range visibility gives the contact band. Wider rays pick up the
    # colour falloff below the brow, wing clips, spindle and stacked fittings.
    axis=np.where(abs(n[:,2:])<.85,[0.,0.,1.],[0.,1.,0.]).astype('f')
    u=unit(np.cross(n,axis));w=np.cross(n,u)
    ao=np.zeros(len(pos),'f')
    samples=64
    for j in range(samples):
        h=(j+.5)/samples
        d=n*np.sqrt(1-h)+(u*np.cos(j*2.3999632)+w*np.sin(j*2.3999632))*np.sqrt(h)
        dist=scene.run(origin,d.astype('f'),output=True)['tfar']
        ao+=.52*np.exp(-dist/6)+.48*np.exp(-dist/27)
    return ao/samples

def coat(objects,here,out):
    v,f,st=pack(objects)
    keep,ids,bc,n,rim,corner=surfaces(v,f,st)
    points=np.einsum('ij,ijk->ik',bc,v[f[ids]])
    colorUV=np.einsum('ij,ijk->ik',bc,np.vstack([o[3] for o in objects])[ids])
    numbers=np.repeat([o[0] for o in objects],[len(o[2]) for o in objects])[ids]
    ao=shadows(v,f,points,n)
    # Feather occlusion within the UV chart and copy the nearest painted
    # sample out to the gutter for texture filtering in the distance.
    nearest=tuple(distance_transform_edt(~keep,return_distances=False,return_indices=True))
    a=np.zeros((N,N),'f');a[keep]=ao
    ao=.48*ao+.52*gaussian_filter(a[nearest],1.05)[keep]
    data=np.zeros((N,N,13),'f')
    data[keep]=np.column_stack([numbers,points,n,colorUV,ao,rim,corner,ids])
    data[nearest].tofile(out/'samples.bin')
    subprocess.run(['node','tin.cjs'],cwd=here,check=True)
    (out/'samples.bin').unlink()
    start=0
    for i,(num,vs,ts,uv) in enumerate(objects):
        end=start+len(ts)
        objects[i]=(num,vs,ts,st[start:end]/N)
        start=end
    print('Painted texels',keep.sum(),'contact occlusion',np.percentile(ao,[50,90,99]))
