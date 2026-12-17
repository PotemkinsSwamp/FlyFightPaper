"""Generate local-only, rigidly animated plush components in Roblox XYZ."""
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
K=D['studPerPixel']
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
    ringpart(1,'aqua','Cuff',[(13,74,56,0),(-11,93,70,0),(-60,88,68,0),(-79,73,54,0)],8)
    ringpart(2,'velvet','Cuff',[(-53,58,45,0),(-90,63,49,0),(-133,55,44,2),(-203,41,34,-17)],7)
def union(a,b,d):
    return np.minimum(a,b)-np.maximum(0,d-abs(a-b))**2/(4*d)
def patch(x,y):
    outside=((abs(x)-99+.18*(y-34))/23)**2+((y-34)/25)**2
    inside=((abs(x)-37)/29)**2+((y-89)/32)**2
    return np.sqrt(np.minimum(outside,inside))
def sculpt(x,y,z):
    # A single surface with a narrow heel, curving knuckles and a soft bend
    # from the back of the wrist through the tips. Each digit grows out of it.
    dz=z-(2+.046*y-.0019*np.maximum(0,y-25)**2)
    def egg(cx,cy,cz,w,h,d):
        return (np.sqrt(((abs(x)-cx)/w)**2+((y-cy)/h)**2+((dz-cz)/d)**2)-1)*d
    broad=np.clip(1+(y+32)*.0035,.63,1.035)
    palm=egg(0,-41,0,102*broad,96,47)
    heel=egg(0,-86,4,60,44,38)
    palm=union(palm,heel,16)
    # Offset and tilt the far pair. A short web blends the three valleys.
    outer=egg(95-.063*(y-25),27,-1,34,81,41)
    middle=egg(37+.005*(y-70),70,1,39,84,49)
    field=union(union(palm,outer,12),middle,10)
    field=union(field,egg(0,13,1,65,30,32),11)
    # Smooth raised pad relief, continuous with the cloth right around each rim.
    return field-9*np.exp(-patch(x,y)**4)*np.clip((-dz-9)/18,0,1)
def palm():
    xyz=np.mgrid[-144:146:3,-183:158:3,-126:94:3].astype('f')
    field=sculpt(*xyz)
    assert all(np.min(np.take(field,[0,-1],axis=i))>0 for i in range(3))
    v,t,*_=marching_cubes(field,0,allow_degenerate=False)
    v=np.array(v*3+[-144,-183,-126],float)
    # Curl the tips toward the palm and blunt the ends of the center toes.
    high=np.maximum(v[:,1]-78,0)
    v[:,1]-=.0036*high*high
    v[:,2]-=.0021*high*high
    # Retain the pad relief and finger valleys without hidden intersecting pieces.
    v[:,2]*=.49
    v,t=simplify(v,t,target_count=402,agg=8)
    v[:,2]/=.49
    v[:,1]+=np.clip((v[:,1]-65)/60,0,1)*6
    # Pull the sewn valleys inward on the knuckle side.
    gap=np.minimum(abs(v[:,0]),abs(abs(v[:,0])-67))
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
            x,y=px*r,py*r-42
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
    opt.resolution=512;opt.padding=4
    atlas.generate(pack_options=opt)
    remap,tri,uv=atlas[0]
    assert np.array_equal(remap[tri],f)
    st=uv[tri]*512
    finish.N=512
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
    color[key==8]=[255,87,174]
    occ=np.zeros(len(pts))
    for q in [key<3,key>=3]:
        occ[q]=finish.shadows(v,f[(g<3) if key[q][0]<3 else (g>=3)],pts[q],fn[q])
    color*=((1-.66*occ)*(1.12+.085*cloth+.045*np.sin((x+y+z)*.23)))[:,None]
    # The thread is baked. Wrap the cuff crosses around both sides.
    u=92*np.arctan2(x/94,abs(z)/72)
    distance=np.abs(np.abs(u)-39)
    d=np.maximum(abs(distance-abs(y+37)*.95)-3.4,np.maximum(abs(y+37)-21,distance-21))
    d=np.where(key==1,d,100.)
    pads=(key==3)&(z<0)&(norms[:,2]<-.18)
    rad=patch(x,y)
    color[pads]*=1-.38*np.exp(-((rad[pads]-1.04)/.13)**2)[:,None]
    strength=np.clip((1.025-rad)*17,0,1)*pads
    color+=strength[:,None]*(np.array([253,62,142])*(1+.11*cloth[:,None])-color)
    # Finger creases run up into the back of the hand.
    gap=np.minimum(abs(x),abs(abs(x)-69))
    color*=1-(.57*(key==3)*np.exp(-(gap/6.5)**2)*np.clip((y+16)/48,0,1))[:,None]
    off=x-9*np.sin(.027*(y+56))
    seam=(z>0)&(key==3)&(y<58)
    color[seam]*=(1-.64*np.exp(-abs(off[seam])/6))[:,None]
    ticks=np.maximum(abs(off)-17,abs((y+.29*x+21)%42-21)-3.4)
    d=np.where(seam,ticks,d)
    color*=1-.28*np.exp(-np.maximum(d,0)/3)[:,None]
    color+=(np.clip(.75-d*.5,0,1)[:,None])*(np.array([26,11,37])-color)
    pad=tuple(distance_transform_edt(~mask,return_indices=True,return_distances=False))
    img=np.zeros((512,512,3),dtype='uint8')
    img[mask]=np.uint8(np.clip(color,0,255))
    img=img[pad]
    Image.fromarray(img).save(here/'Fleece.png')
    return st,img
def export(items,st):
    data={};packet=[]
    start=0
    groups={}
    for i,m,v,t,b in items:
        uv=st[start:start+len(t)]/512
        start+=len(t)
        groups.setdefault(b,[]).append((i,m,v,t,b,uv))
        packet.append([i,b,(v*K).tolist(),t.tolist(),uv.tolist()])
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
    assert sum(q['triangles'] for q in data.values())<=600
    (here/'pieces.json').write_text(json.dumps(data,indent=2)+'\n')
def pose(items,a):
    r=Rotation.from_euler('x',-(math.pi+.18)*(1-a)).as_matrix()
    return [(i,m,v if b=='Cuff' else v@r.T+[0,-.752/K,(-.084-.10*a)/K],t,b) for i,m,v,t,b in items]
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
