"""Room 14 boost lanes. Each opening has a clear axis and a physical support."""
from math import cos, sin, pi, tau, sqrt
from parts import V, I, yaw, basis, WHITE, GOLD, BLUE, RED, GREEN, INK
from layout import CEILING, TABLE, MAGNET

# World coordinates, direction along the flight lane, advertised clear run.
LOW=[
    ('Crater tunnel',0,201,0,'x',335,22),
    ('Maple ruler',-297,204,-290,'x',88,26),
    ('Magnet',MAGNET[0],248,MAGNET[1],'z',115,23),
    ('Rubber arch',295,251,-290,'x',102,30),
    ('Magnifier',828,368,-84,'x',68,30),
    ('Tape core',-808,403,-111,'z',33,19)]
# The two long runs across the room turn into the side runs on the outside.
HIGH=[
    ('Reel',-830,656,-701,'x',194,56),
    ('Pencils',0,656,-701,'x',194,56),
    ('Orbit',830,656,-701,'x',194,56),
    ('Orbit',-830,680,690,'x',194,56),
    ('Reel',0,680,690,'x',194,56),
    ('Pencils',830,680,690,'x',194,56),
    ('Pencils',-1030,612,-256,'z',172,56),
    ('Orbit',-1030,612,213,'z',172,56),
    ('Reel',1030,626,-256,'z',172,56),
    ('Orbit',1030,626,213,'z',172,56)]
BRIDGES=[('Truss',722*s,260,-418 if s<0 and t<0 else 466*t,'z',147,52) for s in [-1,1] for t in [-1,1]]
LANES=LOW+BRIDGES+HIGH

def spots():
    rows=[]
    for label,x,y,z,axis,run,clear in LANES:
        w=min(80,clear*2)
        rows.append(dict(at=[x,y,z],box=([18,w,w] if axis=='x' else [w,w,18])))
    return rows

def hanging(m,row,accent):
    label,x,y,z,axis,*_=row
    m.group(f'{label} mobile {x} {z}')
    origin=V((x,y,z))
    rot=yaw(pi/2) if axis=='x' else I
    def pt(u,h,d):return origin+rot@(u,h,d)
    def stick(name,a,b,w,c,depth=None,solid=True):
        m.beam(name,pt(*a),pt(*b),w,depth or w,c,round=not depth,solid=solid)
    def bead(name,a,r,c,solid=False):
        m.sphere(name,pt(*a),r,c,solid=solid)
    def wire(u,h,d):
        top=pt(u,CEILING-y,d)
        stick('Twine',(u,h,d),(u,CEILING-y,d),2,'69442D',solid=False)
        m.cyl('Anchor',top[0],CEILING-4,top[2],6,4,'5D5549',solid=False)
        bead('Knot',(u,h,d),5,'FFDA8D')
    if label=='Pencils':
        # Six pencils end to end, ferrules and pink erasers bound in tape.
        points=[V((108*cos(i*pi/3),108*sin(i*pi/3),0)) for i in range(6)]
        for i,a in enumerate(points):
            b=points[(i+1)%6]
            def t(v):return a+(b-a)*v
            for start,end,w,c in [(0,.12,16,'F67588'),(.12,.21,17,'A7B6B9'),(.21,.84,16,(accent,'FFA413')[i%2]),(.84,.91,13,'FBD49C'),(.91,.97,8,'F4C98E'),(.97,1,5,INK)]:
                stick('Pencil',t(start),t(end),w,c)
            for side in (-1,1):
                stick('Lacquer stripe',t(.23)+[0,0,7.8*side],t(.81)+[0,0,7.8*side],1.1,'FFF38B',solid=False)
            bead('Putty',a,7,WHITE)
        for u in (-50,50):wire(u,94,0)
    elif label=='Reel':
        # Faceted cardboard tube, paper inner lining and bright end bands.
        for i in range(20):
            a=tau*i/20
            r=97
            tangent=V((-sin(a),cos(a),0))
            radial=V((cos(a),sin(a),0))
            frame=rot@V([tangent,[-cos(a),-sin(a),0],[0,0,1]]).T
            def panel(name,d,rad,thick,length,c,solid=False):
                pos=radial*rad+[0,0,d]
                m.part(name,pt(*pos),(2*rad*.1586+.25,thick,length),c,frame,solid=solid)
            panel('Cardboard',0,r,10,148,'BE7436',True)
            panel('Paper lining',0,r-5.3,.8,147,'FFDFAC')
            panel('Wrapper',0,r+5.3,.8,110,accent)
            for side in (-1,1):
                panel('Folded rim',side*72,r,13,6,'FFE8BD')
                panel('Tape',side*54,r+5.8,1.8,9,'FFF2C1')
                panel('Stripe',side*37,r+5.8,1.2,12,'FCB927')
                if i%2==0:panel('Card edge',side*75.4,r,3,.65,'A0592B')
        for d in (-48,48):wire(0,103,d)
    else:
        # Two offset hoops like a hanging atomic model, with clay electrons.
        for side in (-1,1):
            def at(a):return (102*cos(a),102*sin(a),side*(16+37*cos(a)))
            for i in range(22):
                a=i*tau/22
                stick('Orbit hoop',at(a),at((i+1)*tau/22),9,accent if side==1 else 'FFD13F')
                if i in ((0,8,15) if side==1 else (3,11,18)):
                    bead('Electron',at(a),13,RED if side==1 else BLUE,True)
                    bead('Highlight',V(at(a))+[-4,5,10],3,WHITE)
            wire(0,102,side*16)

def truss(m,row,col):
    _,x,_,z,*_=row
    m.group(f'Craft stick bridge {x} {z}')
    # Each shoe rests on a bench, on the narrow margins outside the exhibits.
    span=18 if z==-418 else 27
    for s in (-1,1):
        u=x+s*78
        for d in (-span,span):
            m.cyl('Glue foot',u,TABLE,z+d,4.6,5,'EEE0A9')
            m.cyl('Paper straw',u,TABLE+5,z+d,4,142,col)
            for j in range(6):m.cyl('Straw band',u,TABLE+9+j*24,z+d,4.12,6,WHITE,solid=False)
        m.part('Cap',(u,TABLE+149,z),(9.5,5,span*2+8),'A06032')
    for d in (-span-3,span+3):
        for h in (TABLE+154,TABLE+192):
            m.part('Craft stick',(x,h,z+d),(176,6,4),'EDB161')
        for i in range(6):
            u=x-82+i*164/6
            y=TABLE+154
            m.beam('Truss',(u,y+(i%2)*38,z+d),(u+164/6,y+(1-i%2)*38,z+d),5,4,'FAC87C')
        for i in range(7):
            m.sphere('Paper fastener',(x-82+i*164/6,TABLE+154+i%2*38,z+d),4,col,solid=False)
    for i in range(12):
        m.part('Plank',(x+(i-5.5)*14,TABLE+153,z),(13.6,3,span*2+2),'CC8338' if i%2 else 'DB9B52')

def routes(m):
    for i,row in enumerate(HIGH):hanging(m,row,('269AD4','FB6846','19B693','8751D4','EB605F')[i%5])
    for i,row in enumerate(BRIDGES):truss(m,row,(BLUE,RED,GREEN,'894AC2')[i])
