"""Room envelope, fixed furnishings and both launch rows. Y up, dimensions in layout.py."""
from layout import *
from graphics import decal
from math import sin, cos, pi, tau
from parts import I, V, yaw, TOP, WHITE, GLASS, INK, RED, BLUE, METAL

SEATS=(-1070,-730,-170,170,730,1070)
SIDES=(-1,1)
OAK, HONEY, BIRCH, SHADE = 'AA602F','DA8C44','F2AC5F','6F442E'
CHROME, STEEL, CHARCOAL = 'D1DCE7','7991A2','323337'


def bench(m,x,z,w,d,sink=False):
    """The recessed plinth and handles remain entirely inside the slab footprint."""
    # Add a low bank of doors and extend the structure down to the floor.
    cut=22 if sink else 0
    center=z-(1 if z>0 else -1)*cut/2
    m.part('Kickboard',(x,5-RISE,center),(w-23,10,d-23-cut),CHARCOAL)
    m.part('Oak carcass',(x,54-RISE/2,center),(w-14,88+RISE,d-14-cut),OAK,material=512)
    m.part('Worktop edge',(x,100,z),(w-2,4,d-2),'161F2A')
    if sink:
        # Leave a pocket in the slab for the steel bowl.
        for s in SIDES:
            m.part('Worktop',(x+s*(w+60)/4,105,z),((w-60)/2,6,d),TOP)
            m.part('Worktop',(x,105,z+s*(d+40)/4),(60,6,(d-40)/2),TOP)
        faucet(m,x,z)
    else:
        m.part('Worktop',(x,105,z),(w,6,d),TOP)
    # Side-on stations face the room across X.
    rot = yaw(pi/2) if d>w else I
    width,depth = max(w,d),min(w,d)
    count = max(2,round((width-24)/100))
    span = (width-24)/count
    for s in SIDES:
        def front(name,u,y,b,size,col):
            m.part(name,V((x,y,center))+rot@V((u,0,s*((depth-cut)/2-b))),size,col,rot,solid=False)
        for j in range(count):
            a=(j-(count-1)/2)*span
            front('Lower door',a,11-RISE/2,5,(span-2,RISE-2,4),'C88039')
            front('Lower pull',a,2,1.7,(25,3,3),STEEL)
            front('Drawer',a,84,5,(span-2,22,4),BIRCH)
            front('Cupboard',a,42,5,(span-2,58,4),HONEY if j%2 else 'E59B52')
            front('Drawer pull',a,84,1.7,(26,2.7,3),CHROME)
            front('Door pull',a+(1 if j%2==0 else -1)*(span/2-11),55,1.7,(2.7,16,3),CHROME)
        front('Shadow reveal',0,96.6,5,(width-16,2,4),SHADE)
        # An outlet plate like the paired sockets below the museum exhibits.
        if not sink:
            outlet = span/2 if count%2 else 0
            front('Socket plate',outlet,84,2.6,(15,12,1.35),WHITE)
            for j in SIDES:
                front('Socket slot',outlet+j*2.5,85,1.65,(1.3,4.6,.8),INK)


def faucet(m,x,z):
    m.part('Recessed sink',(x,102.2,z),(60,.3,40),'415264',solid=False)
    for s in SIDES:
        m.part('Rim',(x+31.1*s,108.5,z),(2.2,1.2,44.4),CHROME,solid=False)
        m.part('Rim',(x,108.5,z+21.1*s),(60,1.2,2.2),CHROME,solid=False)
        m.part('Bowl side',(x+29.4*s,105,z),(1.2,6,40),STEEL,solid=False)
        m.part('Bowl side',(x,105,z+19.4*s),(58,6,1.2),STEEL,solid=False)
    m.cyl('Drain',x,102.4,z,5,.4,CHROME,solid=False)
    m.cyl('Strainer',x,102.8,z,3.6,.2,INK,solid=False)
    for n in range(6):
        m.cyl('Drain hole',x+2.45*cos(n*pi/3),103,z+2.45*sin(n*pi/3),.66,.18,STEEL,solid=False)
    for y,r,h,c in [(108,8.2,2.5,STEEL),(110.5,6.6,12,CHROME),(122.5,4.4,3,STEEL),(125.5,3,52.5,CHROME)]:
        m.cyl('Tap',x,y,z-31,r,h,c,material=1088)
    # The spout starts on the deck and ends over the drain.
    def arc(j):
        return (x,178+15.5*sin(pi*j/12),z-15.5-15.5*cos(pi*j/12))
    for i in range(12):
        m.beam('Gooseneck',arc(i-.11),arc(i+1.11),6,6,CHROME,round=True,material=1088)
    m.cyl('Spout',x,159,z,3,19,CHROME,material=1088)
    m.cyl('Aerator',x,155,z,4.4,6,STEEL)
    m.beam('Mixer',(x-19,115,z-31),(x+19,115,z-31),6,6,CHROME,round=True)
    for s in SIDES:
        a=x+s*19
        m.cyl('Valve',a,108,z-31,4.6,12,STEEL)
        m.part('Lever',(a,121,z-31),(12.8,3,3),CHROME)
        m.cyl('Temperature',a,122.5,z-31,2.5,1.4,RED if s<0 else BLUE,solid=False)


def windows(m):
    for s in SIDES:
        m.part('Spandrel',(800*s,115,-1304),(1600,230,8),'F4E4CA')
        m.part('Lintel',(800*s,842,-1304),(1600,236,8),'F4E4CA')
        m.part('Reveal',(1530*s,477,-1304),(140,494,8),'F4E4CA')
    for x in range(-1000,1001,500):
        m.part('Pier',(x,477,-1304),(80,494,8),'F4E4CA')
    for x in range(-1250,1251,500):
        m.part('Pane',(x,477,-1303),(420,494,3),'D1EFFF',alpha=.88)
        for k in (-210,-70,70,210):
            m.part('Mullion',(x+k,477,-1298),(10 if abs(k)==210 else 7,504,15),WHITE)
            m.part('Glazing bead',(x+k,477,-1290),(3,484,1.4),'F4DCB3',solid=False)
        for y in (230,550,724):
            m.part('Rail',(x,y,-1298),(434,10,16),WHITE)
        m.part('Window stool',(x,224,-1288),(448,9,32),BIRCH)
        m.part('Apron',(x,214,-1295),(432,11,10),HONEY)
        for k in (-140,0,140):
            m.part('Latch',(x+k,556,-1290),(15,4,7),STEEL,solid=False)
        for s in SIDES:
            m.part('Sill plate',(x+12*s,230,-1279),(12,3,11),OAK,solid=False)
        m.part('Sash lift',(x,234,-1278),(30,5,4),'B38532',material=1088,solid=False)
    # Trees are outside the playable wall. Gaps in the branches show the game's sky.
    m.group('North courtyard')
    for j,x in enumerate((-1330,-920,-550,-25,410,935,1300)):
        z = -1480-(j%3)*77
        height = 136+(351,245,412,285,372,295,420)[j]
        m.beam('Trunk',(x,0,z),(x+20,height,z),36,36,'895A3E',round=True,solid=False)
        for i in range(5):
            a = i*tau/5+j*.45
            end = (x+123*cos(a),height+36+44*sin(3*a),z+68*sin(a))
            m.beam('Branch',(x+15,height-119,z),end,13,13,'906441',round=True,solid=False)
            m.sphere('Leaves',end,68+7*(i%3),('77A443','649950','B4BD34','88B143','A6BD42')[i],solid=False)
            m.sphere('Sunlit crown',(end[0]+21,end[1]+47,end[2]+16),48+3*(i%4),
                     ('B1CF4E','9FCA4F','E5CE46','C3D957','D1CC38')[i],solid=False)
            if i<3:
                twig = (end[0]+80*cos(a),end[1]-92,end[2]+25)
                m.beam('Branch tip',end,twig,7,7,'755137',round=True,solid=False)
                for k in range(3):
                    m.sphere('Leaf cluster',(twig[0]+32*sin(a+k*2),twig[1]+28*k-20,twig[2]),
                             27+k*4,('A4BC3D','BCD245','E5D754')[k],solid=False)
    # Layered foliage covers the gap below the sky without changing the skybox.
    for j in range(24):
        x=-2300+j*200
        m.sphere('Hedgerow',(x,140+42*sin(j*2),-2060),170,
                 ['579554','77AA42','6EA14D'][j%3],solid=False)
    for x in (-1100,0,1100):
        m.part('Distant lawn',(x,2,-2000),(1100,4,1400),'81B960',solid=False)


def lights(m):
    for x in (-700,0,700):
        for z in (-450,730 if x==0 else 450):
            for s in SIDES:
                m.cyl('Ceiling boss',x+85*s,615,z,6,5,STEEL)
                m.cyl('Hanger',x+85*s,530,z,1.8,85,CHARCOAL)
                m.part('End cap',(x+118*s,523,z),(4,15,40),'B3B3AE')
                m.part('Side flange',(x,518,z+18*s),(234,6,4),WHITE)
                m.beam('Fluorescent tube',(x-115,517,z+s*8),(x+115,517,z+s*8),6,6,
                       'FFFCE6',round=True,material=288,solid=False)
                m.part('Ceiling shoe',(x+85*s,618,z),(24,4,20),CHROME,solid=False)
                for k in SIDES:
                    m.cyl('Screw head',x+85*s+8*k,613,z,1.8,3,CHARCOAL,solid=False)
            m.part('Housing',(x,525,z),(232,10,40),'E3DBD2')
            m.part('Reflector',(x,519.5,z),(232,1,34),'FFF8DD',solid=False)
            m.part('Diffuser',(x,513,z),(232,2,34),'FFF5CF',material=288,solid=False)


def shell(m):
    m.group('Lab shell')
    a,b=WIDTH/4,DEPTH/4
    for s in SIDES:
        for j in SIDES:
            m.part('Floor',(a*s,-2,b*j),(2*a,4,2*b),'DFD5C3')
            m.part('Ceiling',(a*s,CEILING+3,b*j),(2*a,6,2*b),'FFF3E5')
            m.part('Wall',((2*a+4)*s,CEILING/2,b*j),(8,CEILING,2*b),'F4E4CA')
            for y,h,d,c in [(11,22,5,'806958'),(CEILING-22,44,32,'F0D9BD'),(762,14,10,'E8C898')]:
                m.part('Side trim',((2*a-d/2)*s,y,b*j),(d,h,2*b),c)
                m.part('End trim',(a*s,y,(2*b-d/2)*j),(2*a,h,d),c)
        m.part('South wall',(a*s,CEILING/2,2*b+4),(2*a,CEILING,8),'F4E4CA')
    for y,c in [(.04,'C2B399'),(CEILING-.05,'E3D5C7')]:
        for x in range(-1500,1600,100):
            for s in SIDES:m.part('Tile trim',(x,y,b*s),(1,.08,2*b),c,solid=False)
        for z in range(-1200,1300,100):
            for s in SIDES:m.part('Tile trim',(a*s,y+.012,z),(2*a,.08,1),c,solid=False)
    windows(m)
    m.group('Strip lights')
    with m.raised(LIFT_LIGHTS):
        lights(m)


def blackboard(m):
    m.group('Blackboard')
    m.part('Frame',(-1595,320,0),(10,324,926),OAK,material=512)
    slate=m.part('Slate',(-1588,320,0),(6,300,900),'245747')
    decal(slate,SLATE,0)
    m.part('Tray',(-1582,161,0),(20,6,924),BIRCH)
    m.part('Tray lip',(-1574,165,0),(4,4,924),OAK)
    m.part('Eraser',(-1581,168,152),(9,8,36),INK,solid=False)
    for i,c in enumerate([WHITE,'FCDE6E','F9AF91']):
        m.beam('Chalk stick',(-1579,168,-92+i*42),(-1579,168,-57+i*42),7.5,7.5,c,round=True,solid=False)
    for s in SIDES:
        m.part('Maple edge',(-1586,320+s*157,0),(9,10,928),HONEY,solid=False)
        m.part('Maple edge',(-1586,320,s*458),(9,305,10),HONEY,solid=False)
        m.part('Inside bead',(-1583,320+s*151,0),(4,3,906),SHADE,solid=False)
    m.part('Felt',(-1581,165,152),(10,3,37),CHARCOAL,solid=False)
    m.part('Grip',(-1581,173,152),(10,3,37),BIRCH,solid=False)
    # Wall clock mounted flush above the frame.
    def disk(name,x,r,d,col):
        m.part(name,(x,530,0),(d,r*2,r*2),col,shape=2)
    disk('Clock',-1593,45.5,14,CHARCOAL)
    disk('Clock face',-1585.5,40,1.8,WHITE)
    for i in range(12):
        a=i*tau/12
        m.beam('Clock tick',(-1584,530+31*cos(a),-31*sin(a)),
               (-1584,530+37*cos(a),-37*sin(a)),2.1,2.1,INK,solid=False)
    for t,r in ((-.93,20),(.69,31)):
        m.beam('Clock hand',(-1583,530,0),(-1583,530+r*cos(t),-r*sin(t)),
               3.4,3.4,CHARCOAL,solid=False)
    disk('Spindle',-1581.5,3.4,4,RED)


def cabinet(m,x,z,w,d,side):
    """A double glass cupboard, with all handles inside the reserved footprint."""
    def pos(a,y,b):
        return (x+b,y,z+a) if side else (x+a,y,z+b)
    def board(name,a,y,b,u,h,v,c,alpha=0,solid=True):
        m.part(name,pos(a,y,b),(v,h,u) if side else (u,h,v),c,alpha=alpha,solid=solid)
    front = 8-d/2
    board('Back',0,209,d/2-4,w,418,8,SHADE)
    for a in (-w/2+6,0,w/2-6):
        board('Stile',a,209,3,12,418,d-6,HONEY)
    for h in range(8,417,100):
        board('Shelf',0,h,4,w,14,d-12,BIRCH)
    for s in SIDES:
        a = w/4*s
        board('Glass',a,208,front,w/2-14,388,3,'C6EAF8',.83)
        for k in SIDES:
            board('Door rail',a,209+195*k,front-2,w/2-3,21,7,HONEY)
            board('Door stile',a+k*(w/4-10),209,front-2,16,370,7,HONEY)
        board('Pull',s*14,256,front-10,7,78,7,CHROME,solid=False)
        board('Frame bead',a,392,front-6,w/2-27,3,2,BIRCH,solid=False)
        for y in (220,292):
            board('Pull mount',s*14,y,front-6,7,7,11,STEEL,solid=False)
        for y in (180,336):
            board('Hinge',s*(w/2-5),y,front-5,5,20,4,STEEL,solid=False)
    for i in range(4):
        y=15+100*i
        if not side and i>=2:
            for s in SIDES:
                board('Folded note',w*s*.25,y+6,-9,33,12,1.3,WHITE,solid=False)
                board('Note foot',w*s*.25,y+.6,-6,33,1.2,7,WHITE,solid=False)
        for j,k in enumerate((-.35,-.155,.155,.35)):
            # Give each pair of shelves one related group of samples.
            key=int(z/400)+int(x/100)+i*2+j
            if i>=2 and side and key%4==0:
                center=w*k
                for rise in (2,27):
                    board('Rack',center,y+rise,0,61,4,28,BIRCH,solid=False)
                for u in (-26,26):board('Support',center+u,y+14,0,4,24,22,HONEY,solid=False)
                for u in range(3):
                    px,_,pz=pos(center+(u-1)*16,y,0)
                    m.cyl('Sample',px,y+4,pz,5,28,['44B8DD','E36E9A','F0BC24'][u],solid=False)
                    m.cyl('Tube neck',px,y+32,pz,5,20,GLASS,alpha=.45,solid=False)
                    m.cyl('Lip',px,y+52,pz,6,3,WHITE,solid=False)
                continue
            idx=(i*5+j+int(x/75)+z//400)%6
            col=('48A9D7','EC8553','AD77C0','6CB88B','EFBA52','8ACFD4')[idx]
            a=w*k
            xx,_,zz=pos(a,y,1 if side else 0)
            r=(17 if side else 13)+idx%3
            if key%3==0:
                # Round flask and short stopper.
                m.cyl('Flat base',xx,y,zz,r*.69,5.5,col,solid=False)
                m.sphere('Flask',(xx,y+r+1.8,zz),r+1,col,alpha=.15,solid=False)
                m.cyl('Neck',xx,y+r*2,zz,5.5,16,GLASS,alpha=.22,solid=False)
                m.cyl('Stopper',xx,y+r*2+15,zz,6.9,5,HONEY,solid=False)
            else:
                h=38+idx*5
                sample=i>=2 and key%2
                m.cyl('Bottle',xx,y,zz,r,h,GLASS if sample else col,alpha=.67 if sample else .11,solid=False)
                m.cyl('Shoulder',xx,y+h,zz,r*.8,4,GLASS,alpha=.21,solid=False)
                m.cyl('Cap',xx,y+h+4,zz,r*.66,6,HONEY if key%2 else CHARCOAL,solid=False)
                if sample:
                    for n in range(10):
                        a0=n*2.4
                        m.part('Sample chip',(xx+r*.45*cos(a0),y+6+n*h*.069,zz+r*.45*sin(a0)),
                               (r*.71,h*.25,r*.71),col if n%3 else ('BEE87A','C59CEE','FFE285')[idx%3],
                               yaw(a0),solid=False)
                    m.cyl('Glass foot',xx,y,zz,r+.3,2,GLASS,alpha=.29,solid=False)
                    board('Highlight',a-r*.43,y+h*.6,-r,r*.14,h*.45,1,'FEFFFF',alpha=.32,solid=False)
                else:
                    board('Paper label',a,y+h*.49,1-r,r,12,2,WHITE,solid=False)


def stool(m,x,z):
    m.cyl('Seat',x,80,z,22,6,BIRCH,material=512)
    m.cyl('Seat rim',x,78,z,21.5,2,OAK)
    m.cyl('Underside',x,75,z,17,3,STEEL)
    for i in range(4):
        a=pi/4+i*pi/2
        def at(y,r):
            return (x+r*cos(a),y,z+r*sin(a))
        m.beam('Leg',at(3-RISE,23),at(76,14),3.4,3.4,CHROME,round=True,material=1088)
        m.cyl('Rubber foot',at(0,23)[0],-RISE,at(0,23)[2],2.7,4,INK)
    m.ring('Foot rail',(x,8,z),19,2.4,STEEL,n=12,solid=False)


def room(m):
    shell(m)
    with m.raised(135):blackboard(m)
    m.group('Glass cabinets')
    for z in (-800,0,800):
        cabinet(m,1540,z,380,110,True)
    for x,w in [(-900,500),(900,500)]:
        cabinet(m,x,1273,w,54,False)
    from classroom import furnish
    furnish(m)
    with m.raised(RISE):
        m.group('Outer workstations')
        for s in SIDES:
            for x in (-900,0,900):
                bench(m,x,COUNTER*s,600,228,True)
            bench(m,(SIDE_DESK+10)*s,0,250,420)
        m.group('Interior benches')
        for s in SIDES:
            for z in (-470,470):
                bench(m,450*s,z,400,160)
            bench(m,720*s,0,300,300)
        m.part('Volcano table',(0,103,0),(640,10,400),TOP)
        for x in (-300,300):
            for z in (-180,180):
                m.part('Volcano table post',(x,53-RISE/2,z),(28,90+RISE,28),HONEY,material=512)
                m.part('Foot',(x,4-RISE,z),(28,8,28),CHARCOAL)
        for z in (-180,180):
            m.part('Brace',(0,43,z),(600,6,6),METAL)
            m.part('Fascia',(0,91,z),(600,14,10),HONEY)
        m.group('Stools')
        for x in (-520,-380,380,520):
            for z in (-360,360):
                stool(m,x,z)
