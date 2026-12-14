"""Clear loop with tangent elbows, flared three-way joins and open vertical mouths."""
from parts import *
from cage import cage
from layout import CAGE_Z, CAGE_RISE, FOG, PORT_Y, MIST
from graphics import decal

EXITS=[(-440,30),(460,-10),(-1300,-600),(450,-900),(1110,745),(-450,CAGE_Z)]
UP=V([0.,1.,0.])
X,Z=V([1.,0.,0.]),V([0.,0.,1.])
CLEAR='84CCE3'
FROST='9CC9D6'
N=14
R=27.5/math.cos(math.pi/N) # 54 clear between opposite walls, plus one stud wall
J=106.
LIFT=42.
def at(x,z):return V([float(x),30.,float(z)])
def unit(v):return v/np.linalg.norm(v)

def wall(m,a,b,c,d):
    # Staves on the outside of an elbow are longer than on the inside.
    f=unit(b+c-a-d)
    n=unit(np.cross(f,d+c-a-b))
    span=unit(np.cross(f,n))
    v=V([a,b,c,d])
    length,width=np.ptp(v@f),np.ptp(v@span)
    center=(a+b+c+d)/4
    # Bake the dense mist behind the plastic into its submerged surface.
    # There must be no line of sight through to the ground, even at a bend.
    clear=center[1]>FOG
    tone=FROST if abs(n[1])<.5 else ('BDDCE5' if center[1]>30 else '81B8CB')
    obj=m.part('Polycarbonate',center,(length+.24,1,width+.14),CLEAR if clear else tone,
               np.column_stack([f,n,span]),alpha=.75 if clear else 0)
    if length>37 and not clear:
        for face in (1,4):
            decal(obj,MIST,face,94,(center@f,center@span))

def hoop(m,p,f,color='E4F0EC',r=R):
    across=unit(np.cross(f,UP))
    for j in range(N):
        t=(j+.5)*math.tau/N
        n=UP*math.cos(t)+across*math.sin(t)
        rot=np.column_stack([f,n,np.cross(f,n)])
        m.part('White cuff',p+n*27.4,(6,1.5,12.6),color,rot,solid=False)
        m.part('Rubber seal',p+n*26.7,(2,.6,12.4),'508EB2',rot,solid=False)

def section(p,side,top=UP,r=R):
    return [p+r*(math.sin(t)*side+math.cos(t)*top) for t in np.arange(N+1)*math.tau/N]

def join(m,a,b,half=0):
    for i in range(0 if half>=0 else N//2,N if half<=0 else N//2):
        wall(m,a[i],b[i],b[i+1],a[i+1])

def straight(m,a,b,paths,half=0):
    f=unit(b-a)
    side=unit(np.cross(f,UP))
    join(m,section(a,side),section(b,side),half)
    if half:return
    paths.append((a,b,f,f))
    length=np.linalg.norm(b-a)
    if length>34:
        count=math.ceil(length/215)
        for j in range(count):hoop(m,a+(b-a)*((j+.5)/count),f)

def turn(m,origin,radial,tangent,r,angle,paths,inner=False):
    # Origin is the center of curvature. All joins meet on radial planes.
    count=math.ceil(angle/math.radians(12))
    prev=None
    edge=[]
    for t in np.linspace(0,angle,count+1):
        s=radial*math.cos(t)+tangent*math.sin(t)
        f=tangent*math.cos(t)-radial*math.sin(t)
        p=origin+r*s
        q=section(p,-s)
        edge.append(p)
        if prev is not None:
            a,g,last=prev
            join(m,last,q,1 if inner else 0)
            paths.append((a,p,g,f))
        prev=p,f,q
    if not inner:
        hoop(m,edge[0],tangent)
        hoop(m,p,f)
    return edge

def cover(m,o,s,b,edge):
    # The small triangular web between three half pipes. Each quadrant is
    # a series of trapezoids cut exactly to the rounded walls.
    for p,q in zip(edge,edge[1:]):
        x0,x1=(p-o)@s,(q-o)@s
        z0,z1=(p-o)@b,(q-o)@b
        for y in [-R,R]:
            a=o+UP*y
            if z1>.01:
                m.part('Junction',a+s*((x1+x0)/2)+b*(z1/2),(x1-x0,1,z1),FROST,
                       np.column_stack([s,UP,np.cross(s,UP)]))
            obj=m.part('Gusset',a+s*((x1+x0)/2)+b*((z1+z0)/2),
                       (1,z0-z1,x1-x0),FROST,np.column_stack([np.cross(b,-s),b,-s]))
            obj.set('class','WedgePart')
            props=obj.find('Properties')
            props.remove(props.find('token[@name="shape"]'))

def junction(m,o,f,b,paths):
    # f along the loop, b along the branch. No side panel across any throat.
    side=np.cross(f,UP)
    straight(m,o-f*J,o+f*J,paths,1 if side@b<0 else -1)
    paths.append((o-f*J,o+f*J,f,f))
    for s in [f,-f]:
        edge=turn(m,o+(s+b)*J,-s,-b,J,math.pi/2,paths,True)
        cover(m,o,s,b,edge)
        hoop(m,o+s*J,f)
    hoop(m,o+b*J,b)

def mouth(m,pos,f,paths,cage_end):
    start=pos-f*LIFT
    r_end=20.1 if cage_end else R
    for j in range(11):
        t=j*math.pi/20
        p=start+LIFT*(f*math.sin(t)+UP*(1-math.cos(t)))
        g=f*math.cos(t)+UP*math.sin(t)
        top=UP*math.cos(t)-f*math.sin(t)
        r=R+(r_end-R)*(.5-.5*math.cos(2*t))
        q=section(p,np.cross(f,UP),top,r)
        if j:
            join(m,last,q)
            paths.append((old,p,axis,g))
        last,old,axis=q,p,g
    # Extend all six shafts up through the fog, exposing only the top collars.
    high=p[1]+CAGE_RISE if cage_end else PORT_Y
    for height in (FOG,high):
        end=p+UP*(height-p[1])
        current=section(end,np.cross(f,UP),-f,r_end)
        join(m,last,current)
        paths.append((p,end,UP,UP))
        last,p=current,end
    for height in (80,106,131):
        m.ring('Collar',p+UP*(height-high),r_end-.3,2.4,'E6F4F3',n=24,solid=False)
    for h,d,c in [(-4,3,'E9F1F0'),(0,4.5,'F49424'),(2.7,1.8,'FFBC42')]:
        m.ring('Open lip',p+UP*h,r_end+1.8,d,c,n=24)
    for i in range(16):
        a=i*math.pi/8
        m.part('Knurled grip',p+(X*math.sin(a)+Z*math.cos(a))*(r_end+4),
               (2.5,4,2),'FFB449',yaw(a),solid=False)

def tubes(m):
    m.group('Clear tubes')
    paths=[]
    def line(a,b):straight(m,a,b,paths)
    def elbow(a,f,b,r):
        t=math.acos(np.clip(f@b,-1,1))
        inset=r*math.tan(t*.5)
        n=unit(b-f*math.cos(t))
        return turn(m,a-f*inset+n*r,-n,f,r,t,paths)
    # Leave a short tangent into the new fork under the observatory.
    nw=elbow(at(-990,-680),-Z,X,96)
    ne=elbow(at(990,-680),X,Z,140)
    sw=elbow(at(-990,670),-X,-Z,140)
    # Offset the SE fork onto a tangent common to both 45 degree arcs.
    b=unit(X+Z)
    f=V([-b[2],0,b[0]])
    o=at(990,670)-161*b
    se1=elbow(o-f*161,Z,f,118)
    se2=elbow(o+f*161,f,-X,118)
    # The two west turnouts face opposite ways and have separate throats.
    forks=[(at(-990,-250),Z,X),(at(990,270),Z,-X),(at(-990,-476),Z,-X),
           (at(450,-680),X,-Z),(o,f,b),(at(-450,670),X,Z)]
    m.forks=[[p[0],p[1],p[2],h[0],h[2],J] for p,_,h in forks]
    for i,(p,g,h) in enumerate(forks):
        junction(m,p,g,h,paths)
        a=p+h*J
        end=at(*EXITS[i])
        if i<2:
            corner=elbow(at(end[0],p[2]),h,Z if i==0 else -Z,126)
            line(a,corner[0])
            a=corner[-1]
            h=Z if i==0 else -Z
        if i in (2,4):
            # Arc from the tangent at this fork to the start of the vertical elbow.
            u,w=(end-a)@h,-(end-a)@g
            angle=2*math.atan(w/(u+LIFT))
            radius=(u-LIFT*math.cos(angle))/math.sin(angle)
            assert radius>J
            bend=turn(m,a-g*radius,g,h,radius,angle,paths)
            h=h*math.cos(angle)-g*math.sin(angle)
            # A straight approach precedes the climb.
            assert np.linalg.norm(end-bend[-1]-h*LIFT)<.001
        else:
            line(a,end-h*LIFT)
        mouth(m,end,h,paths,i==5)
    def thru(a,b,order):
        g=unit(b-a)
        for i in order:
            p=forks[i][0]
            assert np.linalg.norm(np.cross(p-a,g))<1e-4 and (p-a)@g>J
            line(a,p-g*J)
            a=p+g*J
        assert (b-a)@g>0
        line(a,b)
    thru(sw[-1],nw[0],[0,2])
    thru(nw[-1],ne[0],[3])
    thru(ne[-1],se1[0],[1])
    thru(se1[-1],se2[0],[4])
    thru(se2[-1],sw[0],[5])
    cage(m)
    return paths
