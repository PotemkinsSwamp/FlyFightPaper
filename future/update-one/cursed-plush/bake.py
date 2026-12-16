"""Render the review and export local Roblox meshes and a Blender input packet."""
from look import *
import xatlas,struct
from scipy.ndimage import distance_transform_edt, gaussian_filter
from finish import surfaces
from collections import defaultdict
def bake(items):
    v,f,n,g,m=collect(items)
    atlas=xatlas.Atlas()
    # Large shared panels, finer zip and embroidery, closed backs throughout.
    wt=np.concatenate([np.full(len(a),1.36 if j in (5,6,7,8,9,10,12,21) else 1) for j,_,a,_,_ in items])
    atlas.add_mesh((v*wt[:,None]).astype('f'),f.astype('uint32'))
    opt=xatlas.PackOptions()
    opt.resolution=1024;opt.padding=3
    atlas.generate(pack_options=opt)
    remap,tri,uv=atlas[0]
    assert np.array_equal(remap[tri],f)
    st=uv[tri]*[1024,969]
    mask,ids,bc,_,_,_=surfaces(v,f,st)
    pts=np.einsum('ij,ijk->ik',bc,v[f[ids]])
    normals=unit(np.einsum('ij,ijk->ik',bc,n[f[ids]]))
    a,b,c=v[f[ids]].transpose(1,0,2)
    fn=unit(np.cross(b-a,c-a))
    color,pile=sample(pts,normals,g[ids],m[ids])
    occ=shadows(v,f,pts,fn)
    close=tuple(distance_transform_edt(~mask,return_indices=True,return_distances=False))
    def pad(vals):
        im=np.zeros(mask.shape+vals.shape[1:],dtype='f')
        im[mask]=vals
        return im[close]
    occ=.54*occ+.46*gaussian_filter(pad(occ),.95)[mask]
    # Limit occlusion in the folded parts that will come out during a gesture.
    movable=np.isin(g[ids],[13,24])
    color*=1-np.where(movable,.19,.73)[:,None]*occ[:,None]
    cloth=np.isin(m[ids],[0,1,2,3,11,12])
    brass=m[ids]==5
    color[brass]*=(.96+.2*normals[brass,2:3])
    color*=np.where(cloth,1.07,1)[:,None]
    # Keep the black embroidery dark. Only the pink heart fabric and lime yarn
    # emit light, with the strongest area in the padded centre of the heart.
    falloff=np.exp(-((pts[:,1]/32.)**2+((pts[:,0]-239)/33.)**2))
    emission=np.where((g[ids]==21)&(m[ids]==1),105+150*falloff,np.where(g[ids]==7,210,0))
    metal=np.where(brass,180,0)
    rough=np.where(brass,90,np.where(m[ids]==6,80,np.where(cloth,207+pile*8,135)))
    dy,dx=np.gradient(gaussian_filter(pad(np.where(cloth,pile*.15,0)),.57))
    bump=unit(np.dstack([-dx,dy,np.ones_like(dx)]))
    rgb=np.uint8(np.clip(pad(color),0,255))
    for name,data in [('Plush',rgb),('Metal',pad(metal)),('Pile',(bump+1)*127.5),('Soft',pad(rough)),('Pulse',pad(emission))]:
        Image.fromarray(np.uint8(np.clip(data,0,255))).save(here/(name+'.png'))
    return st,rgb
def save(items,st):
    packets=[];start=0
    by=defaultdict(list)
    for k,mat,v,t,b in items:
        u=st[start:start+len(t)]/1024
        packets.append([k,b,v.tolist(),t.tolist(),u.tolist()])
        by[b].append((k,mat,v,t,b,u))
        start+=len(t)
    (out/'parts.json').write_text(json.dumps(packets))
    fit={}
    # Reuse a small bundle from the real wing tear with its original colour UVs.
    # A particle is never a permanent fitted body piece.
    by["tuft"]=[q for q in by["body"] if q[0]==19][1:4]
    assert len(by["tuft"])==3
    for name,group in by.items():
        v,t,n,_,_=collect([q[:5] for q in group])
        xyz=v[:,[1,2,0]]*S
        n=n[:,[1,2,0]]
        lo,hi=xyz.min(0),xyz.max(0)
        xyz-=(lo+hi)/2
        if name!="tuft":fit[name]=dict(min=lo.tolist(),max=hi.tolist(),mesh='Plush_'+name)
        st=np.vstack([q[5] for q in group])
        with (here/(name+'.mesh')).open('wb') as fp:
            fp.write(b'version 2.00\n'+struct.pack('<HBBII',12,36,12,len(t)*3,len(t)))
            for face,tex in zip(t,st):
                a,b,c=xyz[face]
                d,e=tex[1:]-tex[0]
                det=np.linalg.det([d,e])
                tangent=(e[1]*(b-a)-d[1]*(c-a))*np.sign(det)
                for j,u in zip(face,tex):
                    normal=n[j]
                    side=tangent-(tangent@normal)*normal
                    if np.linalg.norm(side)<1e-8:side=np.cross(normal,np.eye(3)[np.argmin(abs(normal))])
                    fp.write(struct.pack('<8f4b',*xyz[j],*normal,*u,*np.int32(np.round(unit(side)*127)),127 if det>0 else -127))
            fp.write(np.arange(len(t)*3,dtype='<u4').tobytes())
    (here/'fit.json').write_text(json.dumps(fit,indent=2)+'\n')
if __name__=='__main__':
    group=build()
    tex=bake(group)
    save(group,tex[0])
    for name,a,e,w,h,crop in [('Hero',-42,35,1000,840,(24,66,1035,952)),('Chase',180,37,852,570,(858,560,1508,973)),('Top',180,90,612,644,(1021,24,1483,508))]:
        im=render(group,a,e,w*2,h*2,tex=tex).resize((w,h),Image.Resampling.LANCZOS)
        im.save(out/(name+'.png'))
        comparison(name,crop,im)
    print(len(group),'solids',sum(len(q[3]) for q in group),'triangles')
