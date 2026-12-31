import os, sys, json, math
from math import sin,cos,pi,radians,sqrt
import bpy
from mathutils import Vector as V
bpy.ops.wm.read_factory_settings(use_empty=True)
S=bpy.context.scene
root=os.path.abspath('out')
def collection(n,visible=True):
    c=bpy.data.collections.new(n)
    if visible:S.collection.children.link(c)
    return c
body=collection('01 | Envelope and airframe')
plates=collection('02 | Removable armor')
mount=collection('03 | Mount master - port bow')
engine=collection('04 | Motor master')
points=collection('05 | Attachment points')
light=collection('06 | Light version')
end=collection('07 | Deflated')
studio=collection('08 | Studio')
def material(name,file,rough):
    m=bpy.data.materials.new(name)
    m.use_nodes=True
    bs=m.node_tree.nodes.get('Principled BSDF')
    t=m.node_tree.nodes.new('ShaderNodeTexImage')
    t.image=bpy.data.images.load(os.path.join(root,file))
    t.location=(-430,230)
    m.node_tree.links.new(t.outputs[0],bs.inputs['Base Color'])
    bs.inputs['Roughness'].default_value=rough
    bs.inputs['Specular IOR Level'].default_value=.23 if rough>.4 else .38
    return m
card=material('Craft paper, wood and hardware','atlas-color.png',.56)
latex=material('Violet latex','balloon-color.png',.245)
regions={'skin':(4,4,754,436),'flute':(4,738,1016,34),'wood':(4,780,750,86),'tape':(4,874,750,64),'nose':(4,946,750,74),
'board':(768,4,252,151),'blue':(768,163,252,105),'rim':(768,276,252,109),'inner':(768,393,252,94),'black':(768,495,252,93),'red':(768,596,252,58),'craft':(768,662,252,65),'gold':(768,780,118,118),'steel':(894,780,126,118),'patch':(768,906,252,114)}
for i in range(4):regions[i]=4+i%2*375,450+i//2*141,366,133
def uv(k,u,v):
    if k=='latex':return (.008+.984*u,.992-.984*v)
    x,y,w,h=regions[k]
    return ((x+1.5+(w-3)*u)/1024,1-(y+1.5+(h-3)*v)/1024)
def P(s,r,z,side=-1):return V((side*r,200-s,z))
def lerp(a,b,t):return a+(b-a)*t
def unit(v):return V(v).normalized()
X,Y,Z=V((1,0,0)),V((0,1,0)),V((0,0,1))
objs={}
class Geo:
    def __init__(self):
        self.verts=[];self.ids={};self.faces=[];self.data=[]
    def face(self,vs,k,coords=None,normal=None,smooth=False,grp=0):
        vs=list(map(V,vs))
        if coords is None:coords=[(0,0),(1,0),(1,1),(0,1)][:len(vs)]
        keys=[(grp,)+tuple(round(f,4) for f in v) for v in vs]
        keep=[j for j,key in enumerate(keys) if key not in keys[:j]]
        if len(keep)<3:return
        if normal is not None and (vs[keep[1]]-vs[keep[0]]).cross(vs[keep[2]]-vs[keep[0]]).dot(V(normal))<0:keep.reverse()
        ids=[]
        for i in keep:
            if keys[i] not in self.ids:self.ids[keys[i]]=len(self.verts);self.verts.append(vs[i])
            ids.append(self.ids[keys[i]])
        self.faces.append(ids)
        self.data.append((k,[uv(k,*coords[i]) for i in keep],smooth))
    def build(self,n,c,origin=None):
        if origin is None:origin=V([(min(v[i] for v in self.verts)+max(v[i] for v in self.verts))/2 for i in range(3)])
        mesh=bpy.data.meshes.new(n)
        mesh.from_pydata([v-origin for v in self.verts],[],self.faces)
        ob=bpy.data.objects.new(n,mesh);c.objects.link(ob);ob.location=origin
        mats=[]
        for k,_,_ in self.data:
            mat=latex if k=='latex' else card
            if mat not in mats:mats.append(mat);mesh.materials.append(mat)
        layer=mesh.uv_layers.new(name='UVMap')
        for f,(k,uvs,sm) in zip(mesh.polygons,self.data):
            f.material_index=mats.index(latex if k=='latex' else card);f.use_smooth=sm
            for l,co in zip(f.loop_indices,uvs):layer.data[l].uv=co
        mesh.update()
        objs[n]=ob
        return ob
def quad(g,aa,bb,cc,dd,k,no,u0=0,u1=1,v0=0,v1=1,sm=False,grp=0):
    g.face([aa,bb,cc,dd],k,[(u0,v0),(u1,v0),(u1,v1),(u0,v1)],no,sm,grp)
def prism(g,ctr,u,v,thick,pts,k,edge=None,back=None):
    # plane basis, counterclockwise outline
    if sum(pts[i-1][0]*p[1]-pts[i-1][1]*p[0] for i,p in enumerate(pts))<0:
        pts=list(reversed(pts))
    n=unit(u.cross(v));a=[ctr+u*x+v*y for x,y in pts];lo=[p-n*thick/2 for p in a];hi=[p+n*thick/2 for p in a]
    xmin,xmax=min(x for x,y in pts),max(x for x,y in pts)
    ymin,ymax=min(y for x,y in pts),max(y for x,y in pts)
    cu=[((x-xmin)/(xmax-xmin)*(.115 if k=='flute' else 1),(y-ymin)/(ymax-ymin)) for x,y in pts]
    g.face(hi,k,cu,n);g.face(lo,back or k,cu,-n)
    for i in range(len(pts)):
        e=(edge[i] if type(edge)==list else edge) or k
        quad(g,lo[i-1],lo[i],hi[i],hi[i-1],e,(a[i]-a[i-1]).cross(n),0,min(1,(a[i]-a[i-1]).length/(thick*26 if e=='flute' else 50)))
def box(g,ctr,u,v,h,w,d,k,edge=None):
    prism(g,ctr,u,v,h,[(-w/2,-d/2),(w/2,-d/2),(w/2,d/2),(-w/2,d/2)],k,edge)
def basis(axis):
    n=unit(axis);a=unit((X if abs(n.x)<.8 else Y).cross(n));return a,n.cross(a)
def ring(g,o,n,r,t,N,k,edge=None,caps=2):
    n=unit(n);u,v=basis(n)
    dirs=[u*cos(2*pi*j/N)+v*sin(2*pi*j/N) for j in range(N)]
    hi=[o+d*r+n*t/2 for d in dirs];lo=[q-n*t for q in hi]
    cu=[(.5+.495*d.dot(u),.5+.495*d.dot(v)) for d in dirs]
    if caps:g.face(hi,k,cu,n)
    if caps==2:g.face(lo,k,cu,-n)
    for j in range(N):
        e=edge or k;length=min(1,2*pi*r/N/(26*t)) if e=='flute' else 1/N
        start=0 if e=='flute' else j/N
        quad(g,lo[j-1],lo[j],hi[j],hi[j-1],e,dirs[j-1]+dirs[j],start,start+length,0,1,True,'edge')
def pin(g,o,n,r,h,N=8):
    n=unit(n);a,b=basis(n)
    N={10:9,6:5,9:7}[N]
    dirs=[a*cos(i*2*pi/N)+b*sin(i*2*pi/N) for i in range(N)]
    for i,d in enumerate(dirs):
        p=dirs[i-1]
        for fr,to,z1,z2 in [(1,.77,0,.72),(.77,0,.72,1)]:
            rays=[p*fr,d*fr,d*to,p*to]
            g.face([o+q*r+n*z*h for q,z in zip(rays,[z1,z1,z2,z2])],'gold',[(.5+.49*q.dot(a),.5+.49*q.dot(b)) for q in rays],n,True,'pin')
def shape(s):
    if s<125:r=sqrt(max(0,1-((125-s)/125)**2.25))
    elif s<=237:r=1
    else:r=sqrt(max(0,1-((s-237)/137)**2.38))
    return r,5*(s/374)**3
def hull(s,a,side,ofs=0):
    r,z=shape(s);t=radians(a)
    return P(s,(67*r+ofs)*cos(t),z+(68*r+ofs)*sin(t),side)
def outward(s,a,side):
    return unit((hull(s+.05,a,side)-hull(s-.05,a,side)).cross(hull(s,a+.05,side)-hull(s,a-.05,side))*(-side))
def radial(a,side):return V((side*cos(radians(a)),0,sin(radians(a))))
def coords(s,a):return (s/374,.5+a/180)
def grid(g,n,m,fn,k,side,grp=0,rev=False):
    cache={(i,j):fn(i,j) for j in range(m+1) for i in range(n+1)}
    for i in range(n):
        for j in range(m):
            cells=[cache[t] for t in [(i,j),(i+1,j),(i+1,j+1),(i,j+1)]]
            no=radial(sum(q[2] for q in cells)/4,side)
            g.face([q[0] for q in cells],k,[q[1] for q in cells],-no if rev else no,True,grp)
    return cache
def perimeter(n,m):return [(i,0) for i in range(n)]+[(n,j) for j in range(m)]+[(i,m) for i in range(n,0,-1)]+[(0,j) for j in range(m,0,-1)]
def edgewall(g,cache,inner,n,m,opening=False):
    per=perimeter(n,m)
    for j,key in enumerate(per):
        prev=per[j-1];a,b=cache[prev][0],cache[key][0];c,d=inner[key][0],inner[prev][0]
        u,v=key;uu,vv=prev
        inside=(1 if u==uu==0 else -1 if u==uu==n else 0,1 if v==vv==0 else -1 if v==vv==m else 0)
        ref=cache[u+inside[0],v+inside[1]][0]-b
        quad(g,a,b,c,d,'flute',ref if opening else -ref,0,min(1,(a-b).length/67),0,1,False,'edges')
def pos(idx,u,v,cut=False,rounded=True):
    # station and latitude of each surface point
    corner=(u==0 or u==1) and (v==0 or v==1) and rounded
    if corner:v=.07 if v==0 else .93
    s0,s1=[(25+28*v,208-15*v*v),(222-21*v,352-24*v),(44+25*v,187-11*v),(205-11*v,346-31*v)][idx]
    low=[26+6*u,33+9*u**5,24+2*u,26+8*u**5][idx]
    high=[72,73,62,63][idx]
    if cut:s0+=4.1;s1-=4.1;low+=3.2;high-=3.2
    s=lerp(s0,s1,u);a=lerp(low,high,v)
    if corner:s+=3.9 if u==0 else -3.9
    return s,a if idx<2 else -a
def vals(n):
    return {6:[0,.075,.26,.5,.74,.925,1],5:[0,.105,.37,.63,.895,1],4:[0,.20,.5,.8,1],3:[0,.3,.7,1],2:[0,.5,1]}[n]
def airframe(lod=False):
    sh=Geo();fr=Geo()
    N,M,B=(5,2,1) if lod else (6,4,2)
    for side in [-1,1]:
        for idx in range(4):
            pg=Geo();sg=1 if idx<2 else -1
            st=[23,197,358][idx%2];en=[197,358][idx%2]
            def param(i,j,cut=True):return pos(idx,vals(N)[i],vals(M)[j],cut)
            def skin(s,a):
                if s==23:s+=11*(a/90)**2
                return (hull(s,a,side),coords(s,a),a)
            def pane(i,j,off):
                s,a=param(i,j,False)
                return hull(s,a,side,off),(vals(N)[i],vals(M)[j]),a
            top=grid(pg,N,M,lambda i,j:pane(i,j,3.65 if not lod else 4.3),idx,side)
            if not lod:
                base=grid(pg,N,M,lambda i,j:pane(i,j,.75),'board',side,1,True)
                edgewall(pg,top,base,N,M)
                for u in ([.152,.868] if idx==1 else [.09,.91]):
                    s,a=pos(idx,u,.23)
                    no=outward(s,a,side)
                    col=next(i for i in range(N) if vals(N)[i+1]>=u)
                    t=(u-vals(N)[col])/(vals(N)[col+1]-vals(N)[col])
                    loc=lerp(*[lerp(top[col,j][0],top[col+1,j][0],t) for j in (1,2)],.1)
                    pin(pg,loc-no*.32,no,5.2,3.2,10)
            else:
                base={key:pane(*key,.5) for key in perimeter(N,M)}
                edgewall(pg,top,base,N,M)
            pg.build(('light_' if lod else '')+'plate'+str(1+idx+(4 if side==1 else 0)),light if lod else plates)
            for edge in range(4):
                n=N if edge%2==0 else M
                def bridge(i,j):
                    x,y=[(i,0),(N,i),(i,M),(0,i)][edge]
                    s,a=param(x,y)
                    alt=lerp(st,en,max(0,min(1,(x-1)/(N-2))))
                    if x==0 or x==N:
                        angle=sg*([15,32,47,61,76][y] if M==4 else [20,45,70][y])
                    else:angle=0 if y==0 else sg*90
                    if alt==197 and angle==0:alt=209
                    if alt==197 and angle!=0:
                        alt=(215-18*(angle/90)**2) if angle>0 else 196+11*angle/90
                    return skin(lerp(s,alt,j/B),lerp(a,angle,j/B))
                grid(sh,n,B,bridge,'skin',side)
            per=perimeter(N,M)
            if not lod:
                op={(i,j):skin(*param(i,j)) for i in range(N+1) for j in range(M+1)}
                back={key:(hull(*param(*key),side,-3),) for key in per}
                edgewall(sh,op,back,N,M,True)
                for u in [.23,.5,.785]:
                    ribs=[]
                    for j in range(4):
                        s,a=pos(idx,u+.005*j/3,j/3,False)
                        ribs.append([hull(s+dx,a,side,of) for dx,of in [(-3.6,-2.04),(3.6,-2.04),(3.6,-4.2),(-3.6,-4.2)]])
                    for j in range(3):
                        for b in [0,1,3]:
                            d=(b+1)%4
                            quad(fr,ribs[j][b],ribs[j+1][b],ribs[j+1][d],ribs[j][d],'wood',[radial(a,side),-Y,None,Y][b],j/3,(j+1)/3,0,.5)
            else:
                def latexpanel(i,j):
                    s,a=param(i,j)
                    return hull(s,a,side,-.06),coords(s,a),a
                grid(sh,N,M,latexpanel,'latex',side,3)
        # end sections
        for seq in (([0,5,23] if lod else [0,1.5,6,13,23]),([358,370,374] if lod else [358,368,372,374])):
            alts=[0,20,45,70,90] if lod else [0,15,32,47,61,76,90]
            alts=[-a for a in alts[:0:-1]]+alts
            cap=seq[0]==0
            def point(i,j):
                s,a=seq[i],alts[j]
                return hull(s+11*(a/90)**2*(s/23) if cap else s,a,side),((a+90)/180,s/23) if cap else coords(s,a),a
            grid(sh,len(seq)-1,len(alts)-1,point,'nose' if cap else 'skin',side)
    if not lod:
        fr.build('frame',body)
        sh.build('shell',body)
    else:
        tail(sh,True)
        sh.build('light_shell',light)
def balloon():
    g=Geo()
    ss=[3,7,16,29,45,66,90,117,152,192,232,263,287,310,331,348,360,367,371]
    for side in [-1,1]:
        def pt(i,j):
            a=j*15-90;s=ss[i];r,z=shape(s)
            return P(s,(r*67-5.2)*cos(radians(a)) if i not in (0,len(ss)-1) else 0,z+((r*68-5.2)*sin(radians(a)) if i not in (0,len(ss)-1) else 0),side),coords(s,a),a
        grid(g,len(ss)-1,12,pt,'latex',side)
    g.build('balloon',body)
    g=Geo()
    def limp(i,j):
        u=i/14;v=j/6;s=65+233*u+4*sin(14*v+u*6)
        w=sin(u*pi)**.55
        x=(v-.5)*80*w+6*sin(7*u)
        z=-51+13*(1-w)+10*(2*v-1)**2+3*sin(13*v+21*u)+4*cos(32*u-4*v)+6*sin(12*u)
        return V((x,200-s,z)),(u,.22+v*.57),90
    grid(g,14,6,limp,'latex',1)
    g.build('burst',end)
def tail(g,lod=False):
    up=[(314,36),(369,96),(400,96),(373,39)] if lod else [(311,35),(364,94),(369,96),(398,96),(400,94),(376,41),(362,27)]
    down=[(333,-15),(373,-12),(397,-47),(332,-47)] if lod else [(333,-17),(368,-10),(397,-44),(395,-47),(343,-47),(329,-35)]
    for pts in [up,down]:
        prism(g,P(0,0,0),-Y,Z,4.2,pts,'craft','flute')
    if not lod:g.build('fins',body)
airframe()
balloon()
tail(Geo())
airframe(True)
def stats():
    total=lt=0
    for n,ob in objs.items():
        t=len(ob.data.loop_triangles)
        print(n,t,flush=True)
        if n.startswith('light'):lt+=t
        else:total+=t*(6 if n.startswith('mount') else 2 if n in ['prop','motor'] else 1)
    print('TRIS',total,lt,flush=True)
# One port-side master and five collection instances.
def empty(n,o,col=None,ang=0):
    ob=bpy.data.objects.new(n,None);points.objects.link(ob);ob.location=o;ob.empty_display_size=4;ob.empty_display_type='ARROWS'
    if col:ob.instance_type='COLLECTION';ob.instance_collection=col
    ob.rotation_euler.z=ang
    return ob
stations=[92,197,303]
def stand(i,side=-1):return P(stations[i],67*shape(stations[i])[0]+15,-15,side)
O=stand(0)
mount.instance_offset=O
for j,side in enumerate([-1,1]):
    for i in range(3):
        empty('gun'+str(3*j+i+1),stand(i,side),mount if i+j else None,pi*j)
def m(x,y,z):return O-Y*x-X*y+Z*z
def make_mount():
    g=Geo()
    prism(g,m(0,0,-1.5),-Y,-X,3,[(-26,-28),(26,-28),(26,16),(24,18),(-24,18),(-26,16)],'craft','flute')
    for a in [-16,16]:
        prism(g,m(a,0,0),-X,Z,3.1,[(-27,-3), (12,-3),(-26,-13)],'board','flute')
    prism(g,m(0,0,.77),-Y,-X,1.54,[(-14,-13),(14,-13),(17,-10),(17,10),(13,13),(-13,13),(-17,10),(-17,-10)],'board','flute')
    ring(g,m(0,0,2.34),Z,14,1.6,14,'craft','flute',1)
    for j in range(6):
        t=2*pi*(j+.5)/6
        pin(g,m(12.32*sin(t),12.32*cos(t),3.1),Z,1.33,1.26,6)
    g.build('mountFoot',mount)
    g=Geo()
    N=16
    for i in range(N):
        aa,bb=2*pi*i/N,2*pi*(i+1)/N
        def q(t,r,z):return m(sin(t)*r,cos(t)*r,z)
        for r,h,rr,hh,k in [(10.75,3.12,10.75,8.5,'tape'),(10.75,8.5,5.76,8.5,'rim'),(5.76,8.5,5.76,3.12,'inner')]:
            a=q(aa,r,h);b=q(bb,r,h);c=q(bb,rr,hh);d=q(aa,rr,hh)
            no=Z if r!=rr else (a-m(0,0,h))*(1 if r>6 else -1)
            quad(g,a,b,c,d,k,no,i/N,(i+1)/N,0,1,r==rr,k)
    quad(g,m(-1.5,10.86,8.51),m(1.5,10.86,8.51),m(1.65,11.02,3.3),m(-1.5,11.02,3.3),'rim',-X)
    quad(g,m(-1.5,11.02,3.3),m(1.65,11.02,3.3),m(1.58,12.32,3.19),m(-1.35,12.52,3.22),'rim',Z)
    g.build('mountRoll',mount,m(0,0,5.8))
    g=Geo()
    for sign in [-1,1]:
        prism(g,m(7.9*sign,0,8.4),Z,-X,2.9,[(0,-2.55),(14.2,-2.55),(15.95,-1.78),(16.55,0),(15.95,1.78),(14.2,2.55),(0,2.55)],'wood','wood')
        pin(g,m(sign*9.31,0,22.5),-Y*sign,1.76,1.45,9)
    g.build('mountFork',mount,m(0,0,15.9))
    g=Geo()
    prism(g,m(0,0,22.54),-X,Z,12.95,[(-3.68,-2.35),(-2.76,-3.27),(2.76,-3.27),(3.68,-2.35),(3.68,2.35),(2.76,3.27),(-2.76,3.27),(-3.68,2.35)],'flute','blue')
    box(g,m(0,0,26.34),-Y,-X,1.1,15,12.1,'blue','flute')
    prism(g,m(0,-6.2,25.9),-Y,Z,1.18,[(-7.2,-1),(7.2,-1),(7.2,7),(6.7,9.1),(5.3,10.8),(3,11.86),(-3,11.86),(-5.3,10.8),(-6.7,9.1),(-7.2,7)],'board','flute')
    # Suspended band leaves room above the saddle.
    arr=[(-3.78,20.1),(-3.78,24),(-5.22,26.3),(-5.11,29.5),(-4.1,31.5),(3.9,31.5),(5.3,30.34),(6.38,27.05),(6.4,25.57),(3.82,24),(3.82,20.1)]
    for j,(y,z) in enumerate(arr):
        b,c=arr[j-1]
        quad(g,m(-.83,b,c),m(.83,b,c),m(.83,y,z),m(-.83,y,z),'tape',m(0,y,z)-m(0,0,25),0,.09,0,1,False,'band')
    g.build('mountHolder',mount,m(0,0,22.5))
make_mount()
def cable(g,pts,k,r):
    coords=[]
    for i,p in enumerate(pts):
        a=unit(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)])
        b=unit(X.cross(a));c=b.cross(a)
        coords.append([p+(b*cos(j*pi/2)+c*sin(j*pi/2))*r for j in range(4)])
        if i:
            for j in range(4):
                q=coords[i];p0=coords[i-1]
                quad(g,p0[j-1],p0[j],q[j],q[j-1],k,q[j]-p,0,1,0,1,True)
def drive():
    g=Geo()
    hub=P(400,0,52)
    engine.instance_offset=hub
    empty('prop1',hub);empty('prop2',P(400,0,-5),engine)
    def h(s,z=0,x=0):return P(s,x,52+z)
    ring(g,h(380),-Y,9.15,16.5,12,'black','steel')
    ring(g,h(372),Y,9.95,3.6,12,'steel','black')
    ring(g,h(389.4),-Y,8.32,3.2,10,'steel','steel',1)
    ring(g,h(395),-Y,3.8,9,8,'steel','black',0)
    for sign in [-1,1]:
        for i,k in enumerate(['black','red']):
            cable(g,[h(337,-17-3*i,12*sign),h(358,-12-3*i,11*sign),h(371,-10-3*i,9*sign),h(376,-7-2*i,7.9*sign),h(377,-2-2*i,7.85*sign)],k,1.12)
    g.build('motor',engine)
    g=Geo()
    ring(g,hub,-Y,5,5.5,10,'steel','steel')
    ring(g,h(403.4),-Y,2.05,1.55,6,'black','black',1)
    axis=unit(Z+.34*X)
    for sign in [-1,1]:
        up=axis*sign;right=unit(up.cross(Y)+.38*Y)
        prism(g,hub,up,right,1.6,[(3,-1.45),(16,-3.72),(23,-3.76),(26,-2.9),(27.1,-1),(27.1,1),(26,2.9),(23,3.76),(16,3.72),(3,1.45)],'wood','wood')
    g.build('prop',engine,hub)
drive()
stats()
# Neutral studio, no procedural surface effects
S.render.engine='CYCLES'
S.cycles.samples=20
S.cycles.use_denoising=True
S.cycles.max_bounces=4
try:
    prefs=bpy.context.preferences.addons['cycles'].preferences
    prefs.compute_device_type='OPTIX';prefs.refresh_devices()
    for d in prefs.devices:d.use=d.type=='OPTIX'
    if any(d.use for d in prefs.devices):S.cycles.device='GPU'
except Exception as e:print(e)
S.render.resolution_x=1600;S.render.resolution_y=900
S.render.resolution_percentage=100
S.render.image_settings.file_format='PNG'
S.render.film_transparent=True
S.view_settings.view_transform='Standard'
S.view_settings.exposure=-1.37
S.view_settings.look='None'
S.world=bpy.data.worlds.new('Warm studio');S.world.use_nodes=True
S.world.node_tree.nodes.get('Background').inputs[0].default_value=(.9,.94,1,1)
S.world.node_tree.nodes.get('Background').inputs[1].default_value=.74
def area(n,o,energy,w,color):
    lamp=bpy.data.lights.new(n,'AREA');lamp.energy=energy;lamp.shape='DISK';lamp.size=w;lamp.color=color
    ob=bpy.data.objects.new(n,lamp);studio.objects.link(ob);ob.location=o;ob.rotation_euler=(-V(o)).to_track_quat('-Z','Y').to_euler()
area('Large softbox',(-240,186,340),2540000,235,(1,.87,.73))
area('Edge light',(120,-222,180),2400000,180,(1,.85,.72))
area('Front fill',(-265,-153,15),1080000,260,(.77,.87,1))
area('Bounce',(-85,110,-280),815000,240,(1,.88,.76))
cam=bpy.data.objects.new('Camera',bpy.data.cameras.new('Camera'));studio.objects.link(cam);S.camera=cam;cam.data.clip_end=5000
def view(d,scale,target=(0,0,4)):
    cam.data.type='ORTHO';cam.data.ortho_scale=scale
    cam.location=V(target)+unit(d)*800
    cam.rotation_euler=(-V(d)).to_track_quat('-Z','Y').to_euler()
def state(mode):
    for c in (body,plates,mount,engine,points,light,end):
        show=(c==light if mode=='light' else c==mount if mode=='mount' else c!=light and c!=end and (c!=plates or mode!='bare'))
        c.hide_render=not show
        c.hide_viewport=not show
    view((-1,-.009,.097),461,(0,0,5))
def render(mode):
    state(mode)
    S.render.resolution_y=900
    if mode=='mount':
        view((-.87,-1,.44),85,O+Z*5)
        S.render.resolution_x=1080;S.render.resolution_y=1152
    if mode=='three-quarter':view((-.85,-1,-.45),490,(0,-9,27))
    if mode=='under':view((-.12,0,-1),463,(0,0,0))
    S.render.filepath=os.path.abspath('work/'+mode+'.png')
    bpy.ops.render.render(write_still=True)
    S.render.resolution_x=1600;S.render.resolution_y=900
args=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else ['side','bare','three-quarter','under','mount','light','export']
for mode in args:
    if mode!='export':render(mode)
state('side')

if 'export' in args:exec(open('export.py').read())


