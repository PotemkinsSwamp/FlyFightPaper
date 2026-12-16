"""Cursed Plush. Pattern coordinates are in plan pixels from map.json.
X aft, Y right in overhead view (opposite map Y), Z up. Never modifies the plan.
"""
import json,sys,math
from pathlib import Path
import numpy as np
from scipy.interpolate import PchipInterpolator
from scipy.spatial.transform import Rotation
from shapely import Polygon,constrained_delaunay_triangles
here=Path(__file__).resolve().parent
out=here.parents[3]/'Vault'/'PlushReview'
out.mkdir(parents=True,exist_ok=True)
sheet=json.loads((here/'map.json').read_text())
S=sheet['scale']['length']/sheet['length_px']
pieces=[]
PI=math.pi
def unit(v):
    return np.array(v)/np.maximum(1e-10,np.linalg.norm(v,axis=-1,keepdims=True))
def V(*a):return np.array(a,dtype=float)
def signpow(x,p):return np.sign(x)*abs(x)**p
def loop(n):return np.arange(n)*math.tau/n
def add(key,mat,v,t,bone='body'):
    v=np.asarray(v,dtype=float).reshape(-1,3)
    t=np.asarray(t,dtype=int)
    A,B,C=v[t].transpose(1,0,2)
    area=np.cross(B-A,C-A)
    assert np.linalg.norm(area,axis=1).min()>1e-6,(key,mat,'degenerate')
    if np.sum(area*A)<0:t=t[:,::-1]
    edges={(int(a),int(b)) for tri in t for a,b in zip(tri,np.roll(tri,1))}
    assert len(edges)==3*len(t) and all((b,a) in edges for a,b in edges),(key,mat)
    pieces.append((key,mat,v,t,bone))
def strip(rows,wrap=False):
    n=len(rows[0]);t=[]
    for i in range(len(rows) if wrap else len(rows)-1):
        for j in range(n):
            a,b=i*n+j,i*n+(j+1)%n
            c,d=(a+n)%(n*len(rows)),(b+n)%(n*len(rows))
            t.extend([[a,b,d],[a,d,c]])
    return t
def loft(key,mat,rows,bone='body',wrap=False):
    t=strip(rows,wrap);n=len(rows[0]);b=n*(len(rows)-1)
    if not wrap:
        for j in range(1,n-1):t.extend([[0,j+1,j],[b,b+j,b+j+1]])
    add(key,mat,rows,t,bone)
def tube(key,mat,path,r=1,n=5,bone='body',wrap=False):
    path=np.array(path,float)
    axis=np.roll(path,-1,0)-np.roll(path,1,0)
    if not wrap:axis[0]=path[1]-path[0];axis[-1]=path[-1]-path[-2]
    a=unit(axis)
    q=np.eye(3)[np.argmin(abs(a[0]))]
    rows=[]
    for i,(w,c) in enumerate(zip(a,path)):
        q=unit(q-w*(q@w))
        u=np.cross(q,w)
        rad=r if np.isscalar(r) else r[i]
        rows.append([c+rad*(q*math.cos(o)+u*math.sin(o)) for o in loop(n)])
    loft(key,mat,rows,bone,wrap)
def ball(key,mat,center,rad,n=9,rings=5,bone='body',fuzz=0):
    rows=[]
    for a in np.linspace(-1.27,1.27,rings):
        rows.append([np.array(center)+np.array(rad)*V(math.cos(a)*math.cos(o),math.cos(a)*math.sin(o),math.sin(a))*(1+fuzz*math.sin(3*o+5*a)) for o in loop(n)])
    loft(key,mat,rows,bone)
def patch(key,mat,poly,put,h=3,bone='body',inset=1.2):
    poly=np.array(poly,float)
    if not Polygon(poly).exterior.is_ccw:poly=poly[::-1]
    n=len(poly);c=poly.mean(0)
    rows=[[put(*(c+(p-c)*scale),z) for p in poly] for scale,z in [(.955,-inset),(1,h*.5),(.865,h)]]
    if key==21:
        # Each ring follows the hood. Do not bridge the convex crown with a flat chord.
        rows.extend([[put(*(c+(point-c)*fraction),h+lift) for point in poly] for fraction,lift in [(.64,.8),(.34,.8),(.095,.1)]])
    t=strip(rows)
    lut={tuple(p):i for i,p in enumerate(poly)}
    for tri in constrained_delaunay_triangles(Polygon(poly)).geoms:
        a,b,d=[lut[p] for p in list(tri.exterior.coords)[:3]]
        if not tri.exterior.is_ccw:b,d=d,b
        t.extend([[a,d,b],[k+(len(rows)-1)*n for k in (a,b,d)]])
    add(key,mat,rows,t,bone)
def oval(rx,ry,n=12,p=.54):
    return [(rx*signpow(math.cos(a),p),ry*signpow(math.sin(a),p)) for a in loop(n)]
def heart(L,W):
    return [(L*x,W*y) for x,y in [(-.31,0),(-.46,-.17),(-.48,-.32),(-.39,-.46),(-.19,-.50),(.02,-.46),(.24,-.27),(.51,0),(.24,.27),(.02,.46),(-.19,.50),(-.39,.46),(-.48,.32),(-.46,.17)]]
def sew(key,poly,put,z,n,reach=3.2,r=.93,bone='body'):
    p=np.array(poly);b=np.vstack([p,p[0]])
    dist=np.r_[0,np.cumsum(np.linalg.norm(np.diff(b,axis=0),axis=1))]
    for j in range(n):
        d=(j+.33)*dist[-1]/n
        i=np.searchsorted(dist,d)-1
        v=unit(b[i+1]-b[i]);normal=V(-v[1],v[0])
        a=b[i]+v*(d-dist[i]);f=reach*normal
        tube(key,'thread',[put(*(a+f),z-.4),put(*(a+.22*f),z+1.35),put(*(a-f),-3 if key==21 else -.5)],r,3,bone)
# Wing contour sections measured along the span.
span=np.array([27,42,64,89,118,148,174,197,213,221,222.5])
wing=PchipInterpolator(span,np.array([[196,316,6.6],[204,323,6.6],[214,330,6.35],[240,339,6.05],[270,350,5.7],[300,361,5.1],[328,370,4.5],[351,378,3.8],[367,383,3.1],[375,383,2.2],[378,381,1.1]]))
def wbase(y):
    return 1.5+.00015*(abs(y)-85)**2
def wz(x,y):
    a,b,r=wing(np.clip(abs(y),27,222.5))
    return wbase(y)+r*max(0,1-abs((2*x-a-b)/(b-a))**3)**.41
def wingpanels():
    for s in [-1,1]:
        rows=[]
        for y in span:
            a,b,r=wing(y)
            rows.append([V((a+b+(b-a)*signpow(math.cos(o),.72))*.5,s*y,wbase(y)+r*signpow(math.sin(o),.72)) for o in loop(12)])
        loft(16,'velvet',rows)
        for j,y in enumerate(np.linspace(53,205,9)):
            for m in [1,-1]:
                path=[]
                for t in [-1,-.42,.48,1]:
                    yy=y+t*m*5.2
                    a,b,r=wing(yy)
                    xx=b-(4.45-t*4.78)
                    path.append(V(xx,yy*s,(wbase(yy)-.52 if t==1 else wz(xx,yy)+(-1.2 if abs(t)>.9 else 1.35+.43*m))))
                tube(20,'thread',path,1.52,3)
        # Small escaping cotton clusters straddle the opening on opposite edges.
        y=175 if s==-1 else 151
        a,b,r=wing(y)
        for j,(dy,dx,z,r) in enumerate([(-6,-1,5,7.8),(-4,5,9,8.2),(0,-5,7,7.6),(4,3,6.7,8.2),(8,-1,4.6,6.6)]):
            xx=(b-3 if s<0 else a+3)+dx+dy*(.35 if s<0 else 1)
            ball(19,'cotton',[xx,(y+dy)*s,z+wbase(y)],[r,r*.93,r],8,5,fuzz=.035)
    def onto(x,y,r):
        c,s=math.cos(r),math.sin(r)
        def place(u,v,h):
            X=x+c*u-s*v;Y=y+s*u+c*v
            return V(X,Y,wz(X,Y)+h)
        return place
    for k,m,x,y,a,outline,h,stitches in [
        (17,'pink',304,-111,-.4,heart(48,53),3.9,11),
        (18,'aqua',285,83,-.02,oval(14,16,12,.36),3,10),
        (18,'aqua',312,108,-.12,oval(14,16,12,.36),3,10)]:
        put=onto(x,y,a)
        patch(k,m,outline,put,h)
        sew(k,outline,put,h,stitches,3.6,1.11)

# Bridge and hood. A recess is cut into the upper edge for the lining.
stations=[[136,24,-15,6],[145,30,-20,4],[170,41,-24,4],[207,48,-25,21],[245,45,-25,23],[270,42,-25,28],[310,41.5,-25,29],[365,41,-24,29],[408,40,-24,28],[445,40,-23,26],[457,37,-21,22],[461,32,-18,19]]
core=PchipInterpolator(*[np.array(stations)[:,i] for i in [0,slice(1,None)]])
def roof(x,y):
    r,b,t=core(x)
    return b+(t-b)*(.5+.5*max(0,1-abs(y/r)**3)**(1/3))
def inset(x):return np.clip((x-251)/35,0,1)*np.clip((413-x)/40,0,1)
def shell():
    rows=[]
    for x,r,b,t in (stations[:5]+stations[7:8]+stations[-1:]):
        pts=[]
        for o in loop(12):
            y=r*signpow(math.cos(o),.68)
            z=(b+t)/2+(t-b)*.5*signpow(math.sin(o),.68)
            if x>=245:
                y*=.946
                z=min(z,1.8+z*.18)
            pts.append(V(x,y,z))
        rows.append(pts)
    loft(1,'velvet',rows)
    rows=[]
    for x,r,b,t in [(0,.88,-4.4,-2.8),(9,2.9,-5.8,-1.7),(44,10.3,-10,3.3),(79,17.6,-14.6,8),(111,25.4,-18.3,10.8),(142,31.7,-22,9),(158,35,-22,4.5)]:
        rows.append([V(x,r*signpow(math.cos(o),.81),(t+b)/2+(t-b)*.5*signpow(math.sin(o),.85)) for o in loop(12)])
    loft(2,'velvet',rows)
    def nose(x,y,h):
        x+=81
        return V(x,y,8.3+.125*(x-81)-.021*y*y+h)
    patch(4,'aqua',oval(13,16,12,.66),nose,2.2,inset=3.7)
    sew(4,oval(13,16,12,.66),nose,2.2,9,2.5,.91)
    # The two arcs are the cut edges of one stuffed hood, with no cheek insert.
    for upper in [True,False]:
        rows=[]
        for scl,z in ([(.92,19),(1,22),(1,27),(.96,37),(.84,49),(.64,55),(.38,59),(.14,60)] if upper else
                      [(.1,-20),(.63,-18),(.88,-11),(.98,-1),(1,5),(.91,8)]):
            row=[]
            for a in loop(24):
                q=math.cos(a);b=math.sin(a)
                k=np.clip((-q-.29)*5.3,0,1)
                Z=z
                mid,gap=grin(b)
                if upper and z<=27:
                    Z=k*(mid+gap+(z-22))+(1-k)*(z-14 if z<=22 else 21)
                if not upper and z>=0:
                    Z=k*(mid-gap+(z-5))+(1-k)*(z+13)
                X=208+66*q*scl
                Y=61*b*scl
                row.append(V(X,Y,Z))
            rows.append(row)
        loft(3,'velvet',rows,'crown' if upper else 'jaw')
def ears():
    for s in [-1,1]:
        rows=[]
        for y,z,x,w,h,theta in [(17,48,196,9,4,18),(22,55,194,15,6,30),(32,61,192,18,8.2,20),(41,64,192,18.3,8.4,-2),(51,62,193,18.5,8.6,-24),(65,56,197,17,7.6,-37),(79,42,202,17,7.1,-55),(86,31,207,18,8,-60),(90,25,208,14,6.5,-64),(92,22,208,7,4,-65)]:
            d=math.radians(theta)
            rows.append([V(x-16+w*math.cos(a),s*(y-h*math.sin(a)*math.sin(d)),z+h*math.sin(a)*math.cos(d)) for a in loop(10)])
        loft(14 if s<0 else 15,'pink' if s<0 else 'aqua',rows,'earL' if s<0 else 'earR')
def fin_y(z,leaf):
    return 21+.115*(z-16)+leaf*np.interp(z,[16,28,55,64,69],[9.6,8.05,4.3,3.6,2.25])
def tail():
    # Each upright folds back on itself. The two padded leaves share a rolled
    # crest, then splay to separate feet. Stitch paths follow the rounded ends.
    for s in [-1,1]:
        key,mat=(25,'pink') if s<0 else (26,'aqua')
        for leaf in [-1,1]:
            rows=[]
            for z,fx,bx,r in [(16,363,456,4.1),(28,368,459,5.45),(55,390,457,5),(64,397,455,4.4),(69,403,451,2.65)]:
                cy=fin_y(z,leaf)
                outline=[(bx,0),(bx-2,.79),(bx-12,1),(fx+6,.9),(fx,.37),(fx,-.47),(fx+6,-.9),(bx-10,-1),(bx-2,-.78)]
                rows.append([V(x,s*(cy+r*u),z-.047*(bx-x)) for x,u in outline])
            loft(key,mat,rows)
            for height in [43,60]:
                bow=[]
                for t,dx,dz in [(-1,-4,1),(-.52,.35,-2.1),(.37,.85,-2.2),(1,-4,1.4)]:
                    z=height+dz
                    back=np.interp(z,[28,55,64],[459,457,455])
                    bow.append(V(back+dx,s*(fin_y(z,leaf)+t*4.5),z))
                tube(key,'thread',bow,1.16,3)
        # Hollow cuffs, one on either side of the cloth spine.
        rows=[]
        for x,w,h in [(456,14,7.1),(463,16,8),(465,14.8,7),(465,11,4.6),(461,11,4.6)]:
            rows.append([V(x,s*16.6+w*signpow(math.cos(a),.74),-6+h*signpow(math.sin(a),.74)) for a in loop(10)])
        loft(27,'velvet',rows,wrap=True)
def panel(x,t):
    # One continuous panel from belly to ridge. The fabric is fullest on either
    # side of the lacing. Its inner hem rolls DOWN into the centre seam.
    r,b,h=core(x)
    scallop=.5+.5*math.cos((x-276)*math.tau/24)
    tuck=np.exp(-((x-332)/73)**6)
    if t>0:
        h+=1.7*tuck-2.7*scallop*tuck*np.exp(-((t-.327)/.19)**2)
        h-=5.2*np.exp(-(t/.104)**2)
    return r*t,h
def spine():
    xs=[235,256,268]+list(range(276,401,12))+[426,446,457,461]
    for s in [-1,1]:
        rows=[]
        for x in xs:
            r,b,h=core(x)
            row=[]
            for t,d in [(.012,-4),(.108,0),(.329,0),(.585,-1),(.828,-4),(.967,-11)]:
                y,z=panel(x,t)
                row.append(V(x,s*y,z+d))
            for t,z in [(1,1),(.84,-15),(.016,-11)]:
                row.append(V(x,s*r*t,z))
            rows.append(row)
        loft(22,'velvet',rows,'leftLip' if s<0 else 'rightLip')
    for i in range(5):
        for s in [-1,1]:
            path=[]
            for f,h in [(0,-4),(.105,1.15),(.5,2.25+1.58*s),(.895,1.15),(1,-4)]:
                x=276+24*(i+f)
                y=s*(1-2*f)*(14.7-(i+f)*.94)
                path.append(V(x,y,core(x)[2]+h))
            tube(23,'thread',path,1.57,5)
    patch(24,'light',oval(60,8,10),lambda u,v,h:V(335+u,v,core(335+u)[2]-8+h),2,'lining')
    # Sample the actual triangulated crown in a tilted frame. A shallow applique follows
    # every change of slope, including the valleys at the base of each lobe.
    _,_,hood,T,_=next(o for o in pieces if o[0]==3 and o[4]=='crown')
    tri=hood[T]
    # Cast onto the hood along its local normal. The applique follows the curved
    # surface even where the rear edge is nearly vertical in plan.
    center=V(240,0,54)
    cs,sn=math.cos(.64),math.sin(.64)
    frame=np.array([[cs,0,-sn],[0,1,0],[sn,0,cs]])
    A,B,C=((tri-center)@frame.T).transpose(1,0,2)
    U,VV=B-A,C-A
    det=U[:,0]*VV[:,1]-U[:,1]*VV[:,0]
    valid=abs(det)>1.e-8
    def seat(u,v,h):
        x=u*1.035
        y=v
        P=x-A[:,0];Q=y-A[:,1]
        alpha=(P*VV[:,1]-Q*VV[:,0])/np.where(valid,det,1)
        beta=(Q*U[:,0]-P*U[:,1])/np.where(valid,det,1)
        inside=valid&(alpha>=-1e-6)&(beta>=-1e-6)&(alpha+beta<=1.000001)
        assert inside.any(),(x,y)
        z=(A[:,2]+alpha*U[:,2]+beta*VV[:,2])[inside].max()
        return center+V(x,y,z+h)@frame
    design=heart(76,82)
    patch(21,'pink',design,seat,3.95,'heart',2.4)
    sew(21,design,seat,3.95,16,3.25,1.08,'heart')
    for i in [-1,1]:
        for u,v in [(-1,0),(9,0)]:
            tube(21,'thread',[seat(u+3.2*i,v-4,3.92),seat(u,v,5.6),seat(u-3.2*i,v+4,3.92)],1.1,4,'heart')

def grin(sine):
    mid=16.4+3.8*sine*sine
    # At the corners only the two interlocking zip tapes remain.
    u=np.clip((abs(sine)-.43)/.28,0,1)
    return mid,7.7-6.7*u*u*(3-2*u)

def face():
    # Button banks with the forward curve of the upper hood.
    c=V(154.9,24.5,39.6)
    a=unit(V(-1,.39,.72))
    e=unit(V(.39,1,0));d=np.cross(e,a)
    def facept(u,v,z):return c+e*u+d*v+a*z
    loft(5,'button',[[facept(r*math.cos(o),r*math.sin(o),z) for o in loop(16)] for r,z in [(16,-4),(18,1),(17.6,4),(15.5,5.4),(13,3),(10,2.6)]],'button')
    for j in [-1,1]:
        tube(6,'pink',[facept(w,j*w,2.6+(.83*j+3.5)*(1-(w/7.6)**2)) for w in [-8,-4,1,5,8]],1.67,6,'button')
    for j in [-1,1]:
        line=[]
        for i in [-1,-.83,-.43,0,.43,.83,1]:
            y=-23+i*10;z=39.7+i*j*9.35
            rr=np.interp(z,[27,37,49,55],[1,.96,.84,.64])
            x=208-66*np.sqrt(rr*rr-(y/61)**2)
            line.append(V(x+(-1.25-.83*j if abs(i)<.9 else 2.3),y,z))
        tube(7,'green',line,2.54,6,'crown')
    def lip(b,upper,q=0):
        return V(208-(66+q)*math.cos(b),(61+q)*math.sin(b),
                 grin(math.sin(b))[0]+(1 if upper else -1)*grin(math.sin(b))[1])
    for upper in [False,True]:
        tube(8,'gold',[lip(b,upper,.55) for b in np.linspace(-.78,.78,15)],2.16,5,'grin' if upper else 'jaw')
    # Both rows meet at the ends of a single closed, stationary chain. Only the
    # upper arc and felt teeth hinge at those two stops.
    for sign in [-1,1]:
        tube(8,'gold',[(lip(sign*b,True,.4)+lip(sign*b,False,.4))/2 for b in np.linspace(.755,1.035,4)],2.54,5,'jaw')
    loft(8,'velvet',[[lip(b,True,q)+[0,0,z] for q,z in [(-2,0),(-.5,1),(-2,10),(-6,6)]] for b in np.linspace(-.815,.815,13)],'grin')
    loft(11,'lining',[[lip(b,u,-delta)+[0,0,h] for delta,u,h in [(6.2,0,-2),(6.2,1,3),(17,1,2),(17,0,-2)]] for b in np.linspace(-1.09,1.09,10)],'jaw')
    for i,b in enumerate(np.linspace(-.484,.484,6)):
        X=lip(b,True,-3.74)
        rows=[]
        for dz,r in [(1.0,5.05),(-4.4,4.75),(-11.84 if i in [1,4] else -10.24,.87)]:
            rows.append([X+V(-math.cos(b)*r*.49*math.cos(t)+math.sin(b)*r*math.sin(t),math.sin(b)*r*.49*math.cos(t)+math.cos(b)*r*math.sin(t),dz) for t in loop(6)])
        loft(12,'tooth',rows,'grin')
    b=-.744
    origin=lip(b,False,2.95)+[0,0,1.15]
    def metal(u,v,h):
        return origin+V(.70*u-.71*h,-.71*u-.70*h,-v)
    patch(9,'gold',oval(6.7,6,10),metal,3.6,'jaw',inset=4)
    outside=[(-3,0),(3,0),(3.9,8),(6.8,22),(5,27),(0,29),(-5,27),(-6.8,22),(-3.9,8)]
    inside=[(-1,16),(1,16),(3.7,18),(4.9,22),(3.4,25.3),(0,26.6),(-3.4,25.3),(-4.9,22),(-3.7,18)]
    loft(10,'gold',[[metal(u,v,2.4+z+.22*v) for u,v in shape] for shape,z in [(outside,0),(outside,3),(inside,3),(inside,0)]],'pull',True)
    rows=[]
    for t,w,r in [(-22,8,1),(-14,13,3.2),(-5,15,3.6),(10,15.5,3.4),(18,13,3),(23,8,2),(25,2,1)]:
        rows.append([V(183-t,w*math.cos(o),16+r*math.sin(o)-.016*max(t-13,0)**2) for o in loop(8)])
    loft(13,'tongue',rows,'tongue')

def build():
    pieces.clear()
    for func in (shell,ears,face,wingpanels,spine,tail):func()
    assert {r[0] for r in pieces}==set(range(1,28))
    assert sum(len(r[3]) for r in pieces)<=8000
    return pieces
