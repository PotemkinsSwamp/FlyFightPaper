"""Inspect closed pieces and render smooth, true orthographic views from the pattern."""
from plush import *
from embreex.rtcore_scene import EmbreeScene
from embreex.mesh_construction import TriangleMesh
from PIL import Image,ImageDraw,ImageFont
import cv2
sys.path.insert(0,str(here.parent/'wind-up-rex'))
from finish import shadows
palette=dict(velvet=(108,46,129),pink=(240,60,128),aqua=(59,193,211),cotton=(248,237,226),thread=(27,15,34),gold=(221,146,44),button=(40,29,42),green=(150,216,80),lining=(49,15,43),tooth=(244,224,195),light=(254,140,245),hem=(70,26,88),tongue=(238,68,133),darkgold=(130,68,14))
nap=cv2.imread(str(here/'nap.png'),0).astype('f')
nap=(nap-nap.mean())/nap.std()
def collect(items):
    vs=[];ts=[];norm=[];group=[];mat=[];num=0
    for k,m,v,t,b in items:
        vs.append(v);ts.append(t+num);num+=len(v);group.extend([k]*len(t));mat.extend([list(palette).index(m)]*len(t))
        a,d,c=v[t].transpose(1,0,2)
        area=unit(np.cross(d-a,c-a))
        vn=np.zeros_like(v)
        for i in range(3):
            weight=np.arccos(np.clip((unit(v[t[:,i-2]]-v[t[:,i]])*unit(v[t[:,i-1]]-v[t[:,i]])).sum(1),-1,1))
            np.add.at(vn,t[:,i],area*weight[:,None])
        norm.append(unit(vn))
    return np.vstack(vs).astype('f'),np.vstack(ts).astype('i'),np.vstack(norm).astype('f'),np.array(group),np.array(mat)
def sample(pos,n,g,m):
    x,y,z=pos.T
    u=x*6.5+y*1.3+z*4.4;v=y*6.1-x*1.6+z*3.79
    pile=nap[np.int32(v)%nap.shape[0],np.int32(u)%nap.shape[1]]
    fine=np.sin(x*12+z*4)*np.sin(y*10-z*6)
    color=np.array(list(palette.values()),'f')[m]
    color[(g==16)] += [4,5,2]
    fabrics=np.isin(m,[0,1,2,3,11,12])
    shade=1+fabrics*(.076*pile+.02*fine+.045*np.sin(x*.36-y*.4)*np.sin(y*.37+z*.2))
    # Worn pile. Large tufts and short pale scratches follow the grain on either side of the seam.
    A=nap[np.int32(.31*v-z*1.5+124)%len(nap),np.int32(.29*u+95)%len(nap)]
    B=nap[np.int32(.16*v+.5*A+27)%len(nap),np.int32(.119*u+60)%len(nap)]
    fray=np.clip(.67*A+.46*B+.31*pile-.51,0,1)
    rubbed=np.clip((A-.37)*.75,0,1)**2
    cloth=(m==0)|(m==1)|(m==2)
    shade+=cloth*(.023*B+.036*A+.05*fray)
    color+=((.42*fray+.26*rubbed)*cloth)[:,None]*[18,13,17]
    shade+=.055*np.sin((x+y+z)*3.3)*(m==4)
    zip=(g==8)&(m==5)
    zt=np.arctan2(y[zip],208-x[zip])*63
    color[zip]*=(.38+.77*np.clip(np.cos(zt*2.41)*2+.79,0,1))[:,None]
    # Short blanket stitches along the leading seam, indented piping and stitch holes.
    for k,d,travel,w in seams(pos,g):
        idx=np.flatnonzero(g==k)
        depth=np.exp(-abs(d)/2.4)
        tick=np.maximum(0,1-abs((travel+5.5)%11-5.5)/1.65)
        shade[idx]*=1-.44*depth+.11*np.exp(-((d-2.4)/1.2)**2)
        mask=np.minimum(1,2*tick)*np.clip((w-abs(d))*1.6,0,1)
        color[idx]+=mask[:,None]*(np.array(palette['thread'])-color[idx])
    for k in (16,17,18,21,14,15):
        idx=g==k
        if np.any(idx):
            shade[idx]*=.97+.13*np.maximum(n[idx,2],0)
            if k==16:shade[idx]*=1+.48*np.exp(-((abs(y[idx])-116)/86)**2)-.19*(abs(y[idx])>205)
    return color*shade[:,None],pile
def seams(pos,g):
    for k in np.unique(g):
        x,y,z=pos[g==k].T
        if k==16:
            a,b,r=wing(np.clip(abs(y),27,222.5)).T
            yield k,(x-a-2.8)*.70,(abs(y)+x)*.62+(x-a-2.8)*.46,4.5
            yield k,(x-a-2.8)*.70,(abs(y)+x)*.62-(x-a-2.8)*.46,4.5
            yield k,x-b+4,abs(y),0
            yield k,x+.13*abs(y)-260,abs(y),np.where(abs(y)<95,3,0)
            yield k,x-.59*abs(y)-249,abs(y),0
            yield k,x+abs(y)*.55-489,abs(y),2.7
        if k in [14,15]:
            yield k,x-170-.16*abs(y),abs(y)*1.2-z*.55,2
            if k==15:yield k,z-42+.35*(x-184),x,3.8
        if k in [25,26]:
            # A single crossed repair sits just behind the forward fold.
            d=x-np.interp(z,[16,28,55,64,69],[363,368,390,397,403])
            yield k,d-4.3,z,0
            yield k,z-63+.047*(455-x),x,0
            for sign in (1,-1):
                yield k,np.where((abs(z-50)<8)&(d<15)&(d>1),(d-7+sign*(z-50)*.70)*.8,40),np.zeros_like(d),1.16
        if k==22:
            yield k,abs(y)-2,x,0
            yield k,abs(y)-35.7,x,0
            yield k,np.hypot(x-np.clip(np.rint((x-276)/24),0,5)*24-276,abs(y)-(14.7-(x-276)*.039)),np.zeros_like(x),np.where(z>16,2.7,0)
        if k==21:yield k,y,x,0
        if k==1:
            yield k,y,x,0
            yield k,z+6,x,0
            yield k,y,x,0
        if k==2:
            yield k,x-116+.019*y*y,y,3.8
            yield k,y,x,0
        if k==3:
            yield k,y,x+z,0
        if k==13:yield k,y,x+z,2.3
def render(items,ang,el,w,h,zoom=None,center=None,tex=None,cutout=False):
    V,F,N,G,M=collect(items)
    ang,el=np.deg2rad([ang,el])
    front=np.array([-np.cos(ang),np.sin(ang),0])
    right=np.array([-np.sin(ang),-np.cos(ang),0])
    up=Vup=np.array([0,0,1])
    view=front*np.cos(el)+up*np.sin(el)
    vertical=up*np.cos(el)-front*np.sin(el)
    # angle -90 looks at the starboard outline of the drawing from the pilot's left.
    axis=np.stack([right,vertical,view])
    P=V@axis.T
    mid=(P.min(0)+P.max(0))/2
    scale=zoom or min((w-26)/np.ptp(P[:,0]),(h-26)/np.ptp(P[:,1]))
    if center is not None:mid=np.array(center)@axis.T
    y,x=np.indices((h,w),dtype='f')
    origins=((x.reshape(-1,1)-w/2)/scale*right-(y.reshape(-1,1)-h/2)/scale*vertical+mid@axis+view*900).astype('f')
    scene=EmbreeScene();obj=TriangleMesh(scene,V,F)
    hit=scene.run(origins,np.tile(-view.astype('f'),(len(origins),1)),output=True)
    mask=hit['primID']>=0
    ids=hit['primID'][mask]
    bc=np.column_stack((1-hit['u'][mask]-hit['v'][mask],hit['u'][mask],hit['v'][mask]))
    typ=M[ids]
    n=unit(np.einsum('ij,ijk->ik',bc,N[F[ids]]))
    pts=np.einsum('ij,ijk->ik',bc,V[F[ids]])
    fn=unit(hit['Ng'][mask])
    if tex is None:
        col,pile=sample(pts,n,G[ids],typ)
        ao=np.zeros(len(pts))
        for j in range(14):
            q=(j+.5)/14
            tangent=unit(np.cross(fn,np.where(abs(fn[:,2:])>.9,[0.,1.,0.],[0.,0.,1.])))
            d=fn*np.sqrt(1-q)+(tangent*math.cos(2.4*j)+np.cross(fn,tangent)*math.sin(2.4*j))*np.sqrt(q)
            dist=scene.run(pts+fn*.035,d.astype('f'),output=True)['tfar']
            ao+=np.exp(-dist/15)/14
        col*=1-.81*ao[:,None]
    else:
        coords=np.einsum('ij,ijk->ik',bc,tex[0][ids])
        col=tex[1][np.int32(coords[:,1]),np.int32(coords[:,0])].astype('f')
    sun=unit(view*.5+vertical*.86-right*.45)
    spec=np.clip(n@unit(sun+view),0,1)
    ndv=np.maximum(n@view,0)
    rim=(1-ndv)**3
    dif=.45+.62*np.clip(n@sun,0,1)+.095*np.clip(n@vertical,0,1)+.12*rim
    shine=np.where(np.isin(typ,[5,6,13]),125*spec**42+36*rim,8*spec**6+33*rim)
    rgb=col*dif[:,None]+shine[:,None]
    im=np.zeros((h,w,3),'f')
    im[:]=np.array([168,191,218])+((y/h-.5)*20)[:,:,None]
    im.reshape(-1,3)[mask]=rgb
    pic=Image.fromarray(np.uint8(np.clip(im,0,255)))
    if cutout:pic.putalpha(Image.fromarray(mask.reshape((h,w)).astype('uint8')*255))
    return pic
def comparison(name,crop,im,src='../concepts/cursed-plush.png'):
    a=Image.open(src).convert('RGB').crop(crop)
    w,h=im.size
    a.thumbnail((w,h),Image.Resampling.LANCZOS)
    a=a.resize((int(a.width*min(w/a.width,h/a.height)),int(a.height*min(w/a.width,h/a.height))),Image.Resampling.LANCZOS)
    p=Image.new('RGB',(2*w+12,h+56),'#251c3e')
    p.paste(a,((w-a.width)//2,56+(h-a.height)//2));p.paste(im,(w+12,56))
    d=ImageDraw.Draw(p)
    font=ImageFont.truetype('C:/Windows/Fonts/trebucbd.ttf',21)
    for x,s in [(21,'CONCEPT'),(w+32,'3D    /    '+name.upper())]:d.text((x,14),s,font=font)
    p.save(out/(name+'.jpg'),quality=96,subsampling=0)
def check(name,group,ang,el,w,h,crop):
    print(name,len(group),sum(len(p[3]) for p in group))
    im=render(group,ang,el,w,h)
    comparison(name,crop,im)
if __name__=='__main__':
    wingpanels()
    check('Wing',[p for p in pieces if p[2][:,1].mean()>0],180,90,550,570,(1292,213,1484,422))
