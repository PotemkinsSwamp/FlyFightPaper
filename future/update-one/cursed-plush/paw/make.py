"""Generate local-only, articulated plush components in Roblox XYZ."""
import sys,struct,json,math
from pathlib import Path
import numpy as np
from scipy.ndimage import distance_transform_edt
from scipy.spatial.transform import Rotation
import xatlas
from PIL import Image
here=Path(__file__).resolve().parent
sys.path.insert(0,str(here.parent))
import look as L
import finish
D=json.loads((here/'dimensions.json').read_text())
K=.00307
out=L.out/'Paw'
out.mkdir(exist_ok=True)
# Author in sheet pixels. Roblox local forward is -Z. All pose rotations
# are around the palm center, independent of the individual mesh centers.
def ringpart(i,mat,bone,rows,n,tilt=0,origin=(0,0,0)):
    a=L.loop(n)
    rot=Rotation.from_euler('z',tilt,degrees=True).as_matrix()
    r=[]
    for y,width,thick,z in rows:
        v=np.stack([np.cos(a)*width,0*a+y,z+thick*np.sin(a)],1)
        r.append(v@rot.T+origin)
    L.loft(i,mat,r,bone)
sys.path.insert(0,str(here.parents[4]/'Vault'/'plush-tools'))
from skimage.measure import marching_cubes
from fast_simplification import simplify
def cuff():
    ringpart(1,'aqua','Cuff',[(13,74,56,0),(-11,93,70,0),(-60,88,68,0),(-75,76,59,0)],8)
    ringpart(2,'velvet','Cuff',[(-53,58,45,0),(-89,69,51,0),(-135,56,43,-3),(-204,40,30,-21)],7)
def union(a,b,d):
    return np.minimum(a,b)-np.maximum(0,d-abs(a-b))**2/(4*d)
def patch(x,y):
    outside=((abs(x)-112-.14*(y-37))/31)**2+((y-37)/32)**2
    inside=((abs(x)-39)/32)**2+((y-93)/36)**2
    return np.sqrt(np.minimum(outside,inside))
# The digit surfaces stay welded to the palm and share the same UVs
# for every pose. Open state is the bind pose, with the tips nearly flat.
POSES=['Paw','Tucked','Loose','Turning','Reaching','Fanned','Open']
def smooth(x):
    x=np.clip(x,0,1)
    return x*x*(3-2*x)
def seam(y):
    return np.interp(y,[-166,-132,-88,-41,2,48],[-10,-25,-32,-22,0,0])
def sculpt(x,y,z):
    dz=z-(.04*y-.0011*np.maximum(0,y-55)**2)
    def egg(cx,cy,cz,w,h,d):
        return (np.sqrt(((abs(x)-cx)/w)**2+((y-cy)/h)**2+((dz-cz)/d)**2)-1)*d
    palm=egg(0,-28,0,133,121,52)
    palm=union(palm,egg(0,-112,0,79,60,42),23)
    # The smaller outer fingers end well before the long inner pair.
    outer=egg(108+.12*(y-31),32,-2,46,66,46)
    middle=egg(39+.03*(y-69),68,2,46,83,52)
    field=union(union(palm,outer,15),middle,9)
    field=union(field,egg(0,46,7,56,64,28),10)
    return field-11*np.exp(-patch(x,y)**4)*np.clip((-dz-9)/18,0,1)
def bend(v,opened):
    # Shorter outer pair rotates farther sideways. Curl the pads under,
    # keep the fingertip arcs long and close the space between the two
    # center tips. The cuff-facing side uses the measured width stations.
    x,y,z=v.T
    outer=smooth((abs(x)-72)/44)
    travel=smooth((y+80)/136)
    k=1-opened
    degree=(.63+.20*outer)*k
    dist=np.maximum(0,y-(38-outer*48))
    theta=degree*smooth(dist/111)
    # Integrate the curved center line. Rotate the thickness about that
    # line so the ends round under without crushing the knuckles.
    spine_y=spine_z=0
    for f in (np.arange(12)+.5)/12:
        a=degree*smooth(dist*f/111)
        spine_y=spine_y+(np.cos(a)-1)*dist/12
        spine_z=spine_z-np.sin(a)*dist/12
    Y=y+spine_y+z*np.sin(theta)
    Z=spine_z+z*np.cos(theta)
    X=x-k*np.sign(x)*(outer*(16+.061*dist)+3)*travel
    # Tuck the inner pair together, lengthening the web between them.
    X-=k*2.5*np.tanh(x/18)*smooth((y-88)/50)*(1-outer)
    X+=k*np.sign(x)*12*smooth((abs(x)-30)/35)*smooth((Y-66)/46)*(1-outer)
    Y+=k*14*np.exp(-(x/20)**2)*smooth((y-75)/32)
    # The palm heel curves in earlier when raised, clear of the heart.
    Y+=opened*28*smooth((-y-84)/90)
    Y+=k*17*smooth((-y-100)/70)
    X*=1-.052*k*smooth((-y-95)/56)
    Z+=k*9*smooth((-y-85)/62)
    # Left/right outline traced in study/sections.csv. Use exact widths
    # for the palm, leaving the lower valleys free to curl independently.
    import csv
    with (here/'study/sections.csv').open() as src:
        rows=list(csv.DictReader(src))
    widths=np.array([float(q['ref_width']) for q in rows])
    stations=np.array([float(q['percent'])*2.95-150 for q in rows])
    goal=np.interp(Y,stations,widths)/2
    radius=np.zeros(len(Y))
    for j,h in enumerate(Y):
        radius[j]=max(abs(X)-np.abs(Y-h)*.82)
    blend=k*smooth((Y+162)/50)*smooth((88-Y)/33)
    X=X*(1+blend*(1.029*goal/np.maximum(1,radius)-1))
    return np.stack([X,Y,Z],1)
def palm():
    xyz=np.mgrid[-177:179:3,-183:161:3,-126:94:3].astype('f')
    field=sculpt(*xyz)
    assert all(np.min(np.take(field,[0,-1],axis=i))>0 for i in range(3))
    v,t,*_=marching_cubes(field,0,allow_degenerate=False)
    v=np.array(v*3+[-177,-183,-126],float)
    # Retain the pad relief and finger valleys without hidden intersecting pieces.
    v[:,2]*=.49
    v,t=simplify(v,t,target_count=402,agg=8)
    v[:,2]/=.49
    v[:,1]-=np.maximum(v[:,1]-100,0)**2*.0023
    # Pull the sewn valleys inward on the knuckle side.
    gap=np.minimum(abs(v[:,0]),abs(abs(v[:,0])-76))
    v[:,2]-=16*np.exp(-(gap/14)**2)*np.clip((v[:,1]+15)/70,0,1)*np.clip(v[:,2]/18,0,1)
    # Smooth the decimator's uneven edge spacing without shrinking the silhouette.
    adjacent=np.zeros((len(v),len(v)))
    for a,b in zip(t.T,np.roll(t,1,axis=1).T):adjacent[a,b]=1
    adjacent/=adjacent.sum(1,keepdims=True)
    for step in [.42,-.43,.4,-.42]:
        v+=step*(adjacent@v-v)
    L.add(3,'velvet',v,t,'Paw')
def face_z(x,y):
    v,t=L.pieces[-1][2:4]
    ans=[]
    for tri in v[t]:
        if not (min(tri[:,0])<=x<=max(tri[:,0]) and min(tri[:,1])<=y<=max(tri[:,1])):continue
        bc=np.linalg.solve(np.vstack([tri[:,:2].T,np.ones(3)]),[x,y,1])
        if min(bc)>=-1e-6:ans.append(bc@tri[:,2])
    return min(ans)
def heart():
    # Conform the applique to the final triangulated palm, including its sides.
    pts=np.array([[0,39],[-16,53],[-36,55],[-54,44],[-62,22],[-55,-1],[-31,-29],[0,-53],[31,-29],[55,-1],[62,22],[54,44],[36,55],[16,53]])
    rows=[]
    for r,lift in [(.94,9),(1,-3),(.78,-10)]:
        row=[]
        for px,py in pts:
            x,y=px*1.19*r,py*1.17*r-42
            row.append([x,y,face_z(x,y)+lift])
        rows.append(row)
    # Concave caps triangulate about the interior, away from the notch.
    t=L.strip(rows)
    v=np.vstack([*rows,[0,-42,-22],[0,-42,face_z(0,-42)-14]])
    for j in range(14):
        t.extend([[42,(j+1)%14,j],[43,28+j,28+(j+1)%14]])
    L.add(8,'pink',v,t,'Pulse')
def create():
    L.pieces.clear()
    for func in (cuff,palm,heart):func()
    assert [p[0] for p in L.pieces]==[1,2,3,8]
    for i,m,v,t,b in L.pieces:
        print(i,b,len(t),np.ptp(v,axis=0).round(1))
    assert sum(len(t) for i,m,v,t,b in L.pieces)<=600
    return L.pieces
def texture(items):
    v,f,n,g,m=L.collect(items)
    atlas=xatlas.Atlas()
    atlas.add_mesh(v,f.astype('uint32'))
    opt=xatlas.PackOptions()
    opt.resolution=1024;opt.padding=4
    atlas.generate(pack_options=opt)
    remap,tri,uv=atlas[0]
    assert np.array_equal(remap[tri],f)
    st=uv[tri]*968
    finish.N=1024
    mask,ids,bc,*_=finish.surfaces(v,f,st)
    pts=np.einsum('ij,ijk->ik',bc,v[f[ids]])
    norms=L.unit(np.einsum('ij,ijk->ik',bc,n[f[ids]]))
    a,b,c=v[f[ids]].transpose(1,0,2)
    fn=L.unit(np.cross(b-a,c-a))
    x,y,z=pts.T
    key=g[ids]
    # Use the same swatch as the aircraft. Keep occultation local to the
    # moving group, so the cuff never paints a shadow over the toes.
    cloth=L.nap[(y*1.25-z*.9).astype(int)%L.nap.shape[0],(x*1.27+z*.76).astype(int)%L.nap.shape[1]]
    color=np.array(list(L.palette.values()),float)[m[ids]]
    color[key==8]=[255,88,188]
    occ=np.zeros(len(pts))
    for q in [key<3,key>=3]:
        occ[q]=finish.shadows(v,f[(g<3) if key[q][0]<3 else (g>=3)],pts[q],fn[q])
    color*=((1-.66*occ)*(1.16+.126*cloth+.045*np.sin((x+y+z)*.23)))[:,None]
    # Thread with rounded tips, contact darkening and light on its top.
    u=92*np.arctan2(x/94,abs(z)/72)
    d=np.full_like(x,1e3)
    highlight=np.zeros_like(x)
    def stitch(mask,u,v,cx,cy,dx,dy,r):
        f=np.clip(((u-cx)*dx+(v-cy)*dy)/(dx*dx+dy*dy),-1,1)
        dist=np.hypot(u-cx-f*dx,v-cy-f*dy)-r
        on=mask & (dist<d)
        d[on]=dist[on]
        highlight[on]=np.exp(-((dist[on]+.64*r)/(.44*r))**2)
    for slope in [-1,1]:
        stitch(key==1,np.abs(u),y,41,-51,16,16*slope,4.6)
        stitch(key==1,np.abs(u),y,109,-50,11,17*slope,4.2)
    pads=(key==3)&(z<0)&(norms[:,2]<-.18)
    rad=patch(x,y)
    color[pads]*=1-.38*np.exp(-((rad[pads]-1.04)/.13)**2)[:,None]
    strength=np.clip((1.025-rad)*17,0,1)*pads
    color+=strength[:,None]*(np.array([253,62,142])*(1+.11*cloth[:,None])-color)
    # Recess the curved seam under five visible bridges in the back.
    ga=np.minimum(abs(x),abs(abs(x)-76))
    color*=1-(.33*(key==3)*np.exp(-(ga/6.5)**2)*smooth((y+20)/44))[:,None]
    off=x-seam(y)
    back=(z>0)&(key==3)
    color[back]*=(1-.64*np.exp(-abs(off[back])/4.8)+.13*np.exp(-((off[back]-6)/3)**2))[:,None]
    for cy,w,slant in [(-126,15,4),(-85,15,4),(-40,16,4),(2,16,2),(47,8,-3)]:
        stitch(back,x,y,seam(cy),cy,w,-slant,4)
    color*=1-.32*np.exp(-np.maximum(d,0)/3)[:,None]
    thread=np.array([31,14,42])+highlight[:,None]*[60,41,68]
    color+=np.clip(.5-d*.85,0,1)[:,None]*(thread-color)
    pad=tuple(distance_transform_edt(~mask,return_indices=True,return_distances=False))
    img=np.zeros((1024,1024,3),dtype='uint8')
    img[mask]=np.uint8(np.clip(color,0,255))
    img=img[pad]
    Image.fromarray(img).save(here/'Fleece.png')
    return st,img
def export(items,st):
    data={};packet=[]
    start=0
    groups={}
    for i,m,v,t,b in items:
        uv=st[start:start+len(t)]/1024
        start+=len(t)
        for j,name in enumerate(POSES if b=='Paw' else [b]):
            positions=bend(v,j/(len(POSES)-1)) if b=='Paw' else v
            groups.setdefault(name,[]).append((i,m,positions,t,b,uv))
            packet.append([i,name,(positions*K).tolist(),t.tolist(),uv.tolist()])
    (out/'parts.json').write_text(json.dumps(packet))
    for name,group in groups.items():
        v,f,n,_,_=L.collect([q[:5] for q in group])
        v*=K
        lo,hi=v.min(0),v.max(0)
        data[name]=dict(center=((lo+hi)*.5).tolist(),size=(hi-lo).tolist(),triangles=len(f))
        v-=(lo+hi)*.5
        with (here/(name+'.mesh')).open('wb') as file:
            file.write(b'version 2.00\n'+struct.pack('<HBBII',12,36,12,len(f)*3,len(f)))
            for tri,uv in zip(f,np.vstack([q[-1] for q in group])):
                for j,coord in zip(tri,uv):
                    tangent=L.unit(np.cross(n[j],np.eye(3)[np.argmin(abs(n[j]))]))
                    file.write(struct.pack('<8f4b',*v[j],*n[j],*coord,*np.int32(np.round(tangent*127)),127))
            file.write(np.arange(len(f)*3,dtype='<u4').tobytes())
    assert all(sum(data[n]['triangles'] for n in ('Cuff','Pulse',name))<=600 for name in POSES)
    data['poses']=POSES
    (here/'pieces.json').write_text(json.dumps(data,indent=2)+'\n')
def flex(items,a):
    return [(i,m,bend(v,a) if b=='Paw' else v,t,b) for i,m,v,t,b in items]
def pose(items,a):
    r=Rotation.from_euler('x',-(math.pi+.065)*(1-a)).as_matrix()
    return [(i,m,v if b=='Cuff' else v@r.T+[0,-(.704+.009*a)/K,(-.064-.105*a)/K],t,b) for i,m,v,t,b in flex(items,a)]
def render(items,tex,angle=0,scale=1.35,center=(0,-180,0),size=(512,552)):
    # proper XYZ conversion into the plane renderer's aft, right, up axes
    group=[(i,m,v[:,[2,0,1]],t,b) for i,m,v,t,b in items]
    return L.render(group,angle,-3,*size,zoom=scale,center=None if center is None else np.array(center)[[2,0,1]],tex=tex)
if __name__=='__main__':
    items=create()
    tex=texture(items)
    for name,idx in [('cuff',[1,2]),('palm',[3]),('heart',[8])]:
        group=[q for q in items if q[0] in idx]
        uv=tex[0][np.isin(L.collect(items)[3],idx)]
        render(group,(uv,tex[1]),scale=None,center=None,size=(310,290)).save(out/(name+'.png'))
    if '--parts' not in sys.argv:
        export(items,tex[0])
        for name,a in [('rest',0),('lift',.44),('raised',1)]:
            render(pose(items,a),tex).save(out/(name+'.png'))
