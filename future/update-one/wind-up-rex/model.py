"""Wind-Up Rex in the approved plan coordinates. X aft, Y port, Z up.
python model.py [group] writes closed, textured meshes for the local Studio cache.
"""
import math,struct,json,re,sys
from pathlib import Path
import numpy as np
from shapely import Polygon,constrained_delaunay_triangles
from collections import Counter

here=Path(__file__).resolve().parent
sheet=json.loads(re.search(r'application/json">([^<]+)</script>',(here/'measure.html').read_text('utf8'))[1])
out=here.parents[3]/'Vault'/'RexCheck'
out.mkdir(exist_ok=True)
S=16.83/479
objects=[]
def press_joints(num,verts,faces):
    # Split the original faces on both lips and the valley. The two adjacent
    # panels share the new vertices, so a joint can't flicker or float.
    cuts={
        1:[(0,74),(1,0)],
        2:[(1,0)],
        13:[(0,x) for x in (175,245,320,374,410)],
        19:[(1,71)],
        29:[(0,431)],
    }.get(num)
    if not cuts:return verts,faces
    v=list(np.array(verts,dtype=float))
    side=1 if np.mean(np.array(v)[:,1])>0 else -1
    planes=[]
    for axis,value in cuts:
        if num==29:
            # The fin join follows the rake of the nose of the fin.
            direction=np.array([1.,0.,-.54])
        else:
            direction=np.eye(3)[axis]
            if num==19:direction*=side
        planes.append((direction,value,axis))
    for direction,value,axis in planes:
        half=.70 if num in (1,2) else .83
        limits=(-half,0,half,half+.65)
        regions=[None,16,16,17,None]
        signed=[a@direction-value for a in v]
        for level in limits:
            cache={}
            pieces=[]
            for loop,mat in faces:
                below,above=[],[]
                if min(signed[i] for i in loop)>=level-1e-7 or max(signed[i] for i in loop)<=level+1e-7:
                    pieces.append((loop,mat));continue
                for i,j in zip(loop,loop[1:]+loop[:1]):
                    a,b=signed[i]-level,signed[j]-level
                    if a<=1e-7:below.append(i)
                    if a>=-1e-7:above.append(i)
                    if a*b<0 and min(abs(a),abs(b))>1e-7:
                        key=(min(i,j),max(i,j))
                        if key not in cache:
                            cache[key]=len(v)
                            v.append(v[i]+a/(a-b)*(v[j]-v[i]))
                            signed.append(level)
                        below.append(cache[key]);above.append(cache[key])
                for sub in (below,above):pieces.append((sub,mat))
            faces=pieces
        result=[]
        for loop,material in faces:
            loc=np.mean([signed[j] for j in loop])
            mid=np.mean([v[j] for j in loop],axis=0)
            tag=regions[np.searchsorted(limits,loc)]
            if (num in (1,2) and axis==1 and mid[2]<1) or (num==19 and mid[2]<-2):
                tag=None
            if tag and material!=16:material=tag
            result.append((loop,material))
        faces=result
        for i,x in enumerate(signed):
            if abs(x)>1e-6:continue
            q=v[i]
            if num in (1,2) and axis==1:
                if q[2]>1:q[2]-=.58
            elif num==19:
                if q[2]>-2:q[2]-=.52
            elif num==29:
                q[1]-=side*np.sign(abs(q[1])-37.5)*.46
            else:
                d=q[1:]-[0,14 if num==1 else 1]
                q[1:]-=.63*d/max(np.linalg.norm(d),1)
    return v,faces

def add(num,verts,faces):
    verts,faces=press_joints(num,verts,faces)
    v=np.array(verts,float)
    triangles=[]; uv=[]
    for idx,tex in faces:
        for k in range(1,len(idx)-1):
            t=[idx[j] for j in (0,k,k+1)]
            triangles.append(t)
            corners=v[t]
            if callable(tex): coords=[tex(*p) for p in corners]
            else: coords=[(tex*64+32,989)]*3
            uv.append(np.array(coords)/1024)
    t=np.array(triangles)
    check=Counter((a,b) for f in t for a,b in zip(f,np.roll(f,1)))
    assert all(count==1 and check[(j,i)]==1 for (i,j),count in check.items()),num
    vol=np.linalg.det(v[t]).sum()/6
    assert abs(vol)>.01,num
    uv=np.array(uv)
    if vol<0: t=t[:,::-1];uv=uv[:,::-1]
    assert np.min(np.linalg.norm(np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]),axis=1))>1e-7,num
    objects.append((num,v,t,uv))
def stamp(rect,axes,limits):
    u,v,w,h=rect
    a,b,c,d=limits
    def f(*p):
        s,t=[q(p) if callable(q) else p[q] for q in axes]
        return u+(w-u)*min(1,max(0,(s-a)/(b-a))),v+(h-v)*min(1,max(0,(t-c)/(d-c)))
    return f
def rings(num,rows,cap,paint,other=None):
    v=np.array(rows);n=len(v[0])
    f=[(list(range(n))[::-1],cap),(list(range(v.size//3-n,v.size//3)),other if other!=None else cap)]
    for k in range(len(rows)-1):
        for j in range(n):
            a=k*n+j;b=k*n+(j+1)%n
            f.append(([a,b,b+n,a+n],paint(k,j) if callable(paint) else paint))
    add(num,v.reshape(-1,3),f)
def circle(num,axis,center,steps,sides,cap,skin,face=None):
    def row(d,r):
        pts=[]
        for i in range(sides):
            a=2*math.pi*i/sides
            p=list(center)
            p[axis]+=d
            p[(axis+1)%3]+=math.cos(a)*r
            p[(axis+2)%3]+=math.sin(a)*r
            pts.append(p)
        return pts
    rings(num,[row(*k) for k in steps],cap,lambda k,j:skin[k],face)
def plate(num,pts,xyz,tex,skin,bevel=.0,holes=()):
    poly=Polygon(pts,holes)
    assert poly.is_valid,num
    if not poly.exterior.is_ccw: poly=poly.reverse()
    pts=[list(z.coords)[:-1] for z in [poly.exterior,*poly.interiors]]
    f=[];v=[];idx={}
    for h in [-1,1]:
        for loop in pts:
            for x,y in loop:
                idx[x,y,h]=len(v);v.append(xyz(x,y,h))
        for tri in constrained_delaunay_triangles(poly).geoms:
            q=tri.exterior
            t=[idx[x,y,h] for x,y in list(q.coords)[:-1]]
            if q.is_ccw!=(h>0): t.reverse()
            f.append((t,tex))
    for loop in pts:
        for i,(x,y) in enumerate(loop):
            a,b=loop[(i+1)%len(loop)]
            f.append(([idx[x,y,-1],idx[a,b,-1],idx[a,b,1],idx[x,y,1]],skin))
    add(num,v,f)
def octagon(x,w,b,t,k):
    a=min(w*.45,k)
    return [(x,-w+a,t),(x,w-a,t),(x,w,t-a),(x,w,b+a),(x,w-a,b),(x,-w+a,b),(x,-w,b+a),(x,-w,t-a)]
def hull(num,sections,roof,flank,base,bevel=1,end=2):
    rings(num,[octagon(*s) for s in sections],end,lambda k,j:[roof,bevel,flank,base,base,base,flank,bevel][j])
def rolled(num,sections,top,side,base,edge):
    # Curved shoulder about a crisp, folded return. Retain the broad flat centre.
    rows=[]
    for x,w,b,t,a in sections:
        a=min(a,w*.55,(t-b)*.43)
        row=[(w-a,t),(w-a*.58,t-.38),(w-a*.24,t-a*.23),(w-.35,t-a*.64),
             (w,t-a),(w-.7,b+1.2*a),(w-a*.28,b+a*.46),(w-a*.74,b+.6),(w-a,b)]
        rows.append([(x,y,z) for y,z in row]+[(x,-y,z) for y,z in row[::-1]])
    colors=[top,edge,side,side,side,side,base,base]
    rings(num,rows,base,lambda k,j:(colors+[base]+colors[::-1]+[top])[j])
def rolled_plate(num,outline,point,face,edge,rise=.67,shrink=.955):
    # Rounded stamping with actual metal returns on both faces.
    p=np.array(outline,float);c=p.mean(0)
    rows=[[point(x,y,h) for x,y in c+(p-c)*k] for h,k in [(-1,shrink),(-rise,1),(rise,1),(1,shrink)]]
    rings(num,rows,face,lambda k,j:edge[k])
def loop(x,y,a,b,n=16,turn=0):
    return [(x+a*math.cos(turn+2*i*math.pi/n),y+b*math.sin(turn+2*i*math.pi/n)) for i in range(n)]
def head():
    sections=[(0,3,-8,-3,1.1),(3,4.6,-8,3,1.5),(15,8,-7,20,2.5),(39,14,-7,26,2.8),(68,23,-6,31,3.4),
              (99,34.5,-5,38,4),(127,42.5,-5,41,4),(137,43,-5,40,4),(145,41,-6,36,4),(149,38,-6,32,5)]
    def coord(x,i):return np.interp(x,[p[0] for p in sections],[p[i] for p in sections])
    def side(x,y,z):
        return (8+x*2.9,483+138*(coord(x,3)-z)/(coord(x,3)-coord(x,2)))
    def roof(x,y,z):
        return (8+x*2.89,846+75*y/max(1,coord(x,1)-coord(x,4)))
    rolled(1,sections,roof,side,2,7)
    hull(2,[(73,17,28,33,1),(101,26,34,39.6,1.5),(131,28,36,42.2,1.4),(142,25,34,39.4,1.4),(145,22,33,37,1)],roof,0,2)
    hull(3,[(0,3,-12,-7,1),(15,8,-12,-6,1),(39,14.6,-11,-6,1),(68,23.4,-10,-5,1),(99,35,-10,-4,1),(128,42,-9,-4,1)],7,3,12,13,3)
    for sign in [-1,1]:
        # Follow the sloping cheek so the rear edge cannot stand off the sheet.
        def cheek(x,z,h):
            return (x,sign*(35.9+(x-103)*.323+h),z)
        eye=stamp((732,625,870,763),(0,2),(89,118,27,1))
        plate(4,loop(103.5,14,14.5,13,20),lambda x,z,h:cheek(x,z,.4+1.55*h),eye,10)
        rolled_plate(5,[(82,22),(84,19),(90,18.8),(115,27),(120,28),(120,30),(117,32),(112,33),(90,26),(85,25.2)],
              lambda x,z,h:cheek(x,z,2.05+2.55*h),10,[10,10,10],.55,.88)
def jaw():
    lower=[(2,5,-48,-42,2),(7,8,-48,-36,2),(23,14,-48,-34,2),(77,30,-44,-27,2.5),(119,39,-36,-16,3),(132,41,-30,-7,3),(141,40,-28,-8,3),(146,36,-24,-10,2)]
    def jawPaint(x,y,z):
        b,t=[np.interp(x,[p[0] for p in lower],[p[k] for p in lower]) for k in [2,3]]
        return (9+2.95*x,651+83*(t-z)/(t-b))
    hull(7,lower,8,jawPaint,12,13,3)
    hull(8,[(8,4,-41,-36,1),(74,22,-31,-26,1),(121,34,-21,-16,1),(134,33,-16,-11,1)],8,8,8,8,8)
    for s in (-1,1):
        for num,starts in [(9,[8,31,54,77,100]),(10,[19,42,65,88])]:
            for x in starts:
                upper=num==9
                base=(-10.8+.025*x if upper else -36.4+x*.139)
                d=-1 if upper else 1
                def tooth(u,v,h):
                    # Interleave in depth as the lower row passes the upper row.
                    w=max(2,min(37,2+u*.315)-(3.6 if upper else 6.5))
                    return (u,s*(w+h*min(4,1.15+u*.083)),base+d*v*(1-.0032*x))
                plate(num,[(x,-2.8),(x+17,-2.8),(x+10,12),(x+8,12)],tooth,9,9)
        circle(11,1,(132,s*41,-10),[(s*d,r) for d,r in [(-3,14),(1.5,15),(3.5,13.7)]],16,12,[12,13],stamp((651,789,822,944),(0,2),(118,146,4,-24)))
        steel=stamp((478,790,630,942),(0,2),(124.5,139.5,-2.5,-17.5))
        circle(12,1,(132,s*44,-10),[(s*d,r) for d,r in [(-1,7.5),(1,7.5),(2.3,6)]],12,10,[10,14],steel)

def body():
    sections=[(145,37,-24,29,9),(149,42,-27,33,10),(156,46,-30,35,11),(172,49,-32,36,12),
              (210,50,-33,37,12),(251,49,-32,37,13),(277,48,-31,37,13),(317,45,-29,36,13),
              (357,43,-25,35,13),(390,41,-22,34,12),(418,38,-19,31,11),(427,35,-16,26,10)]
    def top(x,y,z):
        w=np.interp(x,[p[0] for p in sections],[p[1]-p[4] for p in sections])
        return (478+(x-145)*1.91,266+84*y/w)
    def side(x,y,z):
        b,t=[np.interp(x,[p[0] for p in sections],[p[k] for p in sections]) for k in [2,3]]
        return (478+(x-145)*1.91,8+146*(t-z)/(t-b))
    rolled(13,sections,top,side,2,1)
    hull(14,[(149,32,-30,-17,5),(173,38,-35,-20,6),(277,36,-34,-19,6),(347,32,-28,-13,5),(420,28,-18,-6,5)],2,2,2,2)
    for x in [145,178,317,342,367,392]:
        a=x<300; b=29 if a else 22; w=11.2 if a else 10.8
        z=32.5 if x==145 else 34 if x<365 else (32 if x<390 else 30)
        h=27 if a else 25
        def blade(u,v,hz):
            return (x+u*b,v*w,z+hz*h)
        paint=stamp((891,626,1016,766),(0,2),(x,x+b,z+h,z))
        # A folded spine has a pointed apex and slim flank, not a flat pyramid.
        pts=[(0,0),(.99,0),(1,.08),(.69,.96),(.61,1),(.56,.96),(.01,.09)]
        rolled_plate(15 if a else 16,pts,lambda u,v,j:blade(u,j*(1-v*.85),v),paint,[4,paint,4],.84,.94)
    for s in [-1,1]:
        circle(18,1,(359,s*43,1),[(s*d,r) for d,r in [(-1.6,11.3),(1.4,11.5),(3.1,9.4)]],12,12,[12,13],stamp((645,786,823,944),(0,2),(348,370,12,-10)))
def screw(axis,c,s,r,height=2.95):
    a=(axis+1)%3;b=(axis+2)%3
    # Cross recesses are painted on a domed centre with a relief rim and dark seat.
    tex=stamp((503,816,605,918),(a,b),(c[a]-r,c[a]+r,c[b]+r,c[b]-r))
    circle(33,axis,c,[(s*z,r*k) for z,k in [(-.91,.91),(.45,1),(.71*height,.96),(height,.78)]],10,10,[10,14,9],tex)
def wings():
    wing=[(156,41),(167,55),(204,84),(267,132),(344,191),(365,207),(370,210),(373,210.5),(376,209),(377,206),(375,195),(361,126),(345,38)]
    for s in [-1,1]:
        top=stamp((8,9,455,457),(lambda p:abs(p[1]),0),(45,211,156,377))
        rolled_plate(19,wing,lambda x,y,h:(x,y*s,-3.5+(4.2-.014*(y-45))*h),top,[2,top,1],.63,.967)
        # Over the leading edge, under it, then up against the flank.
        red=stamp((478,629,710,772),(0,lambda p:abs(p[1])),(182,231,48,87))
        def fold(b,z,u):
            return (182+b, s*(65+.77*b+u*.6),z)
        # The front edge of the clip wraps the exact sweep of the wing.
        rolled_plate(20,[(181,46),(181,69),(202,85),(226,85),(230,81),(230,46)],
            lambda x,y,h:(x,y*s,1.55+h*1.65),red,[5,5,6],.55,.92)
        # Folded front return with a small lip below the wing.
        plate(34,[(-5,3),(3,3),(5,1),(5,-8),(3,-10),(-6,-10),(-6,-7),(1,-7),(1,0),(-5,0)],
              lambda y,z,h:fold(10+10.4*h,z,y),6,5)
        rolled_plate(35,[(182,1),(182,7),(185,10),(225,10),(229,7),(229,1)],
              lambda x,z,h:(x,s*(50+h*1.9),z),6,[5,5,6])
        screw(2,(209,s*66,3.2),1,6.6,3.6)
        # A bent stamped L bracket, vertical with twin fasteners, plus its two toes.
        clip=stamp((479,628,707,772),(0,2),(249,306,26,1))
        rolled_plate(21,[(249,1),(249,23),(253,26),(302,26),(306,22),(306,1)],
              lambda x,z,h:(x,(48.3+4.1*h-(x-249)*.036)*s,z),clip,[5,5,6],.62,.9)
        for x in (262,294):
            shoe=[(x-13,48),(x-13,58),(x-12,60),(x+12,60),(x+13,58),(x+13,48)]
            rolled_plate(36,shoe,lambda u,v,h:(u,v*s,1.4+1.75*h),6,[5,5,6],.58,.93)
            screw(1,(x,(52.2-(x-249)*.036)*s,14),s,6.3)
        for x,y,r in [(237,61,5.8),(327,62,5.7),(359,190,5.55)]:
            screw(2,(x,y*s,.7-.014*(y-45)),1,r)
def mechanism():
    circle(24,2,(262,0,37),[(-1,15),(3,16),(5,14.5)],16,12,[12,13],11)
    circle(25,2,(262,0,37),[(4,8.5),(22,8.5)],12,12,[11],11)
    circle(26,2,(262,0,37),[(10,11),(11,11.5),(21,11.5),(23,10)],16,12,[13,11,13],11)
    # Rounded waist, open through both sides, key axis falls midway between lobes.
    right=[(28+23*math.cos(math.radians(a)),75+23*math.sin(math.radians(a))) for a in range(-135,136,15)]
    outline=right+[(6,88),(0,87),(-6,88)]+[(-y,z) for y,z in right[::-1]]+[(-7,58),(0,57),(7,58)]
    holes=[loop(y,75,11,11,16)[::-1] for y in [-28,28]]
    plate(27,outline,lambda y,z,h:(262+7*h,y,z),stamp((747,377,1011,608),(1,2),(-51,51,98,52)),12,holes=holes)
def tail():
    rolled(28,[(367,42,-23,19,6),(393,39,-22,21,7),(424,36,-19,23,9),(427,32,-17,19,9)],0,0,2,1)
    for s in [-1,1]:
        fin=[(356,22),(411,84),(416,88),(474,88),(479,84),(467,17),(464,0),(460,-5),(421,-4),(393,8)]
        rolled_plate(29,fin,lambda x,z,h:(x,(37.5+h*(5.3-.021*z))*s,z),stamp((474,376,726,608),(0,2),(356,479,88,-6)),[2,0,1],.58,.958)
        screw(1,(455,41*s,68),s,6.8,3.4)
    circle(31,0,(427,0,-2),[(-2,17),(4,20),(12,20),(15,17),(16,14)],16,2,[12,11,13,11],12)
    circle(32,0,(439,0,-2),[(0,9.5),(7.4,9.5),(7.4,7),(6.2,6.7)],12,12,[12,13,12],10)
groups=[head,jaw,body,wings,mechanism,tail]
def part(n):
    return 'Jaw' if n in (7,8,10) else 'Key' if n in (25,26,27) else 'Body'
def export(name,subset):
    vertices=[];tri=[]
    for n,v,t,uv in subset:
        points=v[:,[1,2,0]]*[-S,S,S]
        faces=t[:,::-1]
        fn=np.cross(points[faces[:,1]]-points[faces[:,0]],points[faces[:,2]]-points[faces[:,0]])
        fn/=np.linalg.norm(fn,axis=1)[:,None]
        near=[set() for p in points]
        for i,face in enumerate(faces):
            for j in face: near[j].add(tuple(fn[i].round(5)))
        for face,tex in zip(faces,uv[:,::-1]):
            pts=v[face][:,[1,2,0]]*[-S,S,S]
            norm=np.cross(pts[1]-pts[0],pts[2]-pts[0]);norm/=np.linalg.norm(norm)
            tri.append(tuple(range(len(vertices),len(vertices)+3)))
            du,dv=tex[1]-tex[0],tex[2]-tex[0]
            det=du[0]*dv[1]-dv[0]*du[1]
            for j,p,q in zip(face,pts,tex):
                # Smooth rolled enamel, preserve panel breaks and tooth edges.
                normal=np.sum([w for w in near[j] if np.dot(w,norm)>(.61 if n in (1,11,12,13,18,24,25,26,27,28,31,32,33) else .86)],axis=0)
                normal/=np.linalg.norm(normal)
                tang=(dv[1]*(pts[1]-pts[0])-du[1]*(pts[2]-pts[0]))*(1 if det>0 else -1)
                tang-=normal*np.dot(tang,normal)
                if np.linalg.norm(tang)<1e-6: tang=np.cross(normal,[1,0,0] if abs(normal[0])<.9 else [0,1,0])
                tang/=np.linalg.norm(tang)
                vertices.append((*p,*normal,*q,*np.round(127*tang),127 if det>0 else -127))
    vs=np.array(vertices)
    lo=vs[:,:3].min(0);hi=vs[:,:3].max(0)
    vs[:,:3]-=(hi+lo)/2
    with (here/(name+'.mesh')).open('wb') as f:
        f.write(b'version 2.00\n'+struct.pack('<HBBII',12,36,12,len(vs),len(tri)))
        for v in vs:f.write(struct.pack('<8f4b',*v[:8],*map(int,v[8:])))
        for t in tri:f.write(struct.pack('<3I',*t))
    return dict(min=lo.round(6).tolist(),max=hi.round(6).tolist(),mesh='Rex'+name)
def check():
    for p in sheet['pieces']:
        copies=[v for n,v,t,u in objects if n==p['id']]
        if not copies or p['kind']=='paint':continue
        assert len(copies)==p['count'],p['id']
        got=np.ptp(copies[0],axis=0)
        # Several thicknesses are local sections on a sloped part.
        k=p['id']
        if k in [2,3,7,8,14]:
            got[2]=np.median([np.ptp(section[:,2]) for section in copies[0][:40 if k==2 else None].reshape(-1,8,3)])
        if k in [4,9,10]:
            got[1]=np.median([np.median(abs(half[:len(half)//2,1]-half[len(half)//2:,1])) for half in copies])
        if k==20: # total height includes its folded return around the wing
            got[2]=np.ptp(np.concatenate([v[:,2] for n,v,t,u in objects if n in (20,34)]))
        if k==21: got[1]=np.ptp(copies[0][:,1]+copies[0][:,0]*.036)
        if k==4: got[1]=np.ptp(copies[0][:,1]+copies[0][:,0]*.323)
        if k==5:
            # Height normal to the sloping brow, measured at the widest corner.
            got[2]=np.ptp(copies[0][:,2]-copies[0][:,0]*.285)
            got[1]=np.ptp(copies[0][:,1]+copies[0][:,0]*.323)
        assert max(abs(got/p['size']-1))<=.2,(p['name'],got.round(2),p['size'])
    print(len(objects),'solids',sum(len(t) for n,v,t,u in objects),'triangles')
def build(only):
    objects.clear()
    for j,g in enumerate(groups,1):
        if not only or j==only:g()
    check()
    if not only:
        assert sum(len(t) for n,v,t,u in objects)<=8000
        for p in sheet['pieces']:
            if p['kind']!='paint': assert sum(n==p['id'] for n,v,t,u in objects)==p['count']
        from finish import coat
        coat(objects,here,out)
        spec={k.lower():export(k,[o for o in objects if part(o[0])==k]) for k in ('Body','Jaw','Key')}
        (here/'fit.json').write_text(json.dumps(spec,indent=2)+'\n')
        (out/'parts.json').write_text(json.dumps([[n,part(n),v.tolist(),t.tolist(),u.tolist()] for n,v,t,u in objects]))
if __name__=='__main__':build(int(sys.argv[1]) if len(sys.argv)>1 else 0)
