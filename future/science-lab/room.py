"""Room envelope, fixed furnishings and both launch rows. Y up, table tops at 108."""
from math import sin, cos, pi, tau
from parts import I, V, yaw, TOP, WHITE, GLASS, INK, RED, BLUE, METAL

SEATS=(-1070,-730,-170,170,730,1070)
SIDES=(-1,1)
OAK, HONEY, BIRCH, SHADE = 'AA602F','DA8C44','F2AC5F','6F442E'
CHROME, STEEL, CHARCOAL = 'D1DCE7','7991A2','323337'


def bench(m,x,z,w,d,sink=False):
    """The recessed plinth and handles remain entirely inside the slab footprint."""
    # Both rows of school chairs tuck twenty studs under the outside edge.
    cut = 22 if sink else 0
    center = z-cut/2 if z>0 else z+cut/2
    m.part('Kickboard',(x,5,center),(w-23,10,d-23-cut),CHARCOAL)
    m.part('Oak carcass',(x,54,center),(w-14,88,d-14-cut),OAK,material=512)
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
    # Continuous collision at the wall plane. Set the glass behind real openings.
    for s in SIDES:
        m.part('Spandrel',(700*s,84,-1104),(1400,168,8),'F4E4CA')
        m.part('Lintel',(700*s,560,-1104),(1400,120,8),'F4E4CA')
        m.part('Reveal',(1340*s,334,-1104),(120,332,8),'F4E4CA')
    for x in range(-880,881,440):
        m.part('Pier',(x,334,-1104),(80,332,8),'F4E4CA')
    for x in range(-1100,1101,440):
        m.part('Pane',(x,334,-1103),(360,332,3),'D1EFFF',alpha=.88)
        for k in (-180,-60,60,180):
            m.part('Mullion',(x+k,335,-1098),(10 if abs(k)==180 else 7,340,15),WHITE)
            m.part('Glazing bead',(x+k,335,-1090),(3,326,1.4),'F4DCB3',solid=False)
        for y in (168,390,500):
            m.part('Rail',(x,y,-1098),(374,10,16),WHITE)
        m.part('Window stool',(x,161,-1088),(394,9,32),BIRCH)
        m.part('Apron',(x,151,-1095),(372,11,10),HONEY)
        for k in (-120,0,120):
            m.part('Latch',(x+k,396,-1090),(15,4,7),STEEL,solid=False)
    # Trees are outside the playable wall. Gaps in the branches show the game's sky.
    m.group('North courtyard')
    for j,x in enumerate((-1330,-920,-550,-25,410,935,1300)):
        z = -1280-(j%3)*77
        height = (351,245,412,285,372,295,420)[j]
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
    for x in (-950,0,950):
        m.part('Distant lawn',(x,2,-1800),(950,4,1400),'81B960',solid=False)


def lights(m):
    for x in (-700,0,700):
        for z in (-450,450):
            for s in SIDES:
                m.cyl('Ceiling boss',x+85*s,615,z,6,5,STEEL)
                m.cyl('Hanger',x+85*s,530,z,1.8,85,CHARCOAL)
                m.part('End cap',(x+118*s,523,z),(4,15,40),'B3B3AE')
                m.part('Side flange',(x,518,z+18*s),(234,6,4),WHITE)
                m.beam('Fluorescent tube',(x-115,517,z+s*8),(x+115,517,z+s*8),6,6,
                       'FFFCE6',round=True,material=288,solid=False)
            m.part('Housing',(x,525,z),(232,10,40),'E3DBD2')
            m.part('Reflector',(x,519.5,z),(232,1,34),'FFF8DD',solid=False)
            m.part('Diffuser',(x,513,z),(232,2,34),'FFF5CF',material=288,solid=False)


def shell(m):
    m.group('Lab shell')
    for s in SIDES:
        for j in SIDES:
            m.part('Floor',(700*s,-2,550*j),(1400,4,1100),'DFD5C3')
            m.part('Ceiling',(700*s,623,550*j),(1400,6,1100),'FFF3E5')
            m.part('Wall',(1404*s,310,550*j),(8,620,1100),'F4E4CA')
            for y,h,d,c in [(11,22,5,'806958'),(598,44,32,'F0D9BD')]:
                m.part('Side trim',((1400-d/2)*s,y,550*j),(d,h,1100),c)
                m.part('End trim',(700*s,y,(1100-d/2)*j),(1400,h,d),c)
        m.part('South wall',(700*s,310,1104),(1400,620,8),'F4E4CA')
    for y,c in [(.04,'C2B399'),(619.95,'E3D5C7')]:
        for a in range(-1300,1400,100):
            for s in SIDES:
                m.part('Tile trim',(a,y,550*s),(1,.08,1100),c,solid=False)
        for b in range(-1000,1100,100):
            for s in SIDES:
                m.part('Tile trim',(700*s,y+.012,b),(1400,.08,1),c,solid=False)
    windows(m)
    m.group('Strip lights')
    lights(m)


def blackboard(m):
    m.group('Blackboard')
    m.part('Frame',(-1395,320,0),(10,324,926),OAK,material=512)
    m.part('Slate',(-1388,320,0),(6,300,900),'245747')
    m.part('Tray',(-1382,161,0),(20,6,924),BIRCH)
    m.part('Tray lip',(-1374,165,0),(4,4,924),OAK)
    m.part('Eraser',(-1381,168,152),(9,8,36),INK,solid=False)
    for i,c in enumerate([WHITE,'FCDE6E','F9AF91']):
        m.beam('Chalk stick',(-1380,166,62+i*20),(-1380,166,78+i*20),3.7,3.7,c,round=True,solid=False)
    for i in range(3):
        a=i*pi/3+pi/2
        pts=[]
        for t in range(25):
            u,v=101*cos(t*tau/24),39*sin(t*tau/24)
            pts.append((-1383.5,320+u*sin(a)+v*cos(a),217+u*cos(a)-v*sin(a)))
        for start,end in zip(pts,pts[1:]):
            m.beam('Chalk',start,end,3.4,3.4,WHITE,solid=False)
        for idx in (2,14):
            m.sphere('Electron',pts[idx],5.6,WHITE,solid=False)
    m.sphere('Nucleus',(-1383,320,217),12,WHITE,solid=False)
    # The 18-column chart faces the room, as in the drawing.
    for row in range(7):
        for col in range(18):
            if row==0 and 0<col<17 or row in (1,2) and 1<col<12:
                continue
            if col<2:
                c = 'ED806A'
            elif col>=12:
                c = ('A5C884','9EC985','8AD0D5','86CBD9','8FA4DB','B79BCC')[col-12]
            else:
                c = ('F7C349','F3B644','A8C668','90BBA9')[row-3]
            m.part('Element',(-1383,420-row*29,-24-col*21),(4,26,18.5),c,solid=False)
    for row in range(2):
        for col in range(14):
            m.part('Element',(-1383,213-row*24,-87-col*21),(4,21,18.5),
                   '9FB5C7' if row==0 else 'CBA9BF',solid=False)
    # Wall clock mounted flush above the frame.
    def disk(name,x,r,d,col):
        m.part(name,(x,530,-118),(d,r*2,r*2),col,shape=2)
    disk('Clock',-1393,45.5,14,CHARCOAL)
    disk('Clock face',-1385.5,40,1.8,WHITE)
    for i in range(12):
        a=i*tau/12
        m.beam('Clock tick',(-1384,530+31*cos(a),-118-31*sin(a)),
               (-1384,530+37*cos(a),-118-37*sin(a)),2.1,2.1,INK,solid=False)
    for t,r in ((-.93,20),(.69,31)):
        m.beam('Clock hand',(-1383,530,-118),(-1383,530+r*cos(t),-118-r*sin(t)),
               3.4,3.4,CHARCOAL,solid=False)
    disk('Spindle',-1381.5,3.4,4,RED)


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
        board('Pull',s*12,184,front-6,4,42,4,CHROME,solid=False)
        for y in (165,203):
            board('Pull mount',s*12,y,front-4,5,5,6,STEEL,solid=False)
        for y in (81,336):
            board('Hinge',s*(w/2-5),y,front-5,5,20,4,STEEL,solid=False)
    for i in range(4):
        y=15+100*i
        for j,k in enumerate((-.35,-.155,.155,.35)):
            idx=(i*5+j+int(x/75))%6
            col=('48A9D7','EC8553','AD77C0','6CB88B','EFBA52','8ACFD4')[idx]
            a=w*k
            xx,_,zz=pos(a,y,1)
            r=(12 if side else 7)+idx%3
            if (i+j)%3==0:
                # Round flask and short stopper.
                m.cyl('Flat base',xx,y,zz,r*.69,5.5,col,solid=False)
                m.sphere('Flask',(xx,y+r+.8,zz),r+2,col,alpha=.15,solid=False)
                m.cyl('Neck',xx,y+r*2,zz,5.5,16,GLASS,alpha=.22,solid=False)
                m.cyl('Stopper',xx,y+r*2+15,zz,6.9,5,HONEY,solid=False)
            else:
                h=30+idx*4
                m.cyl('Bottle',xx,y,zz,r,h,col,alpha=.16,solid=False)
                m.cyl('Shoulder',xx,y+h,zz,r*.8,4,GLASS,alpha=.21,solid=False)
                m.cyl('Cap',xx,y+h+4,zz,r*.6,5,CHARCOAL,solid=False)
                board('Paper label',a,y+h*.49,1-r,r,12,2,WHITE,solid=False)


def stool(m,x,z):
    m.cyl('Seat',x,80,z,22,6,BIRCH,material=512)
    m.cyl('Seat rim',x,78,z,21.5,2,OAK)
    m.cyl('Underside',x,75,z,17,3,STEEL)
    for i in range(4):
        a=pi/4+i*pi/2
        def at(y,r):
            return (x+r*cos(a),y,z+r*sin(a))
        m.beam('Leg',at(3,23),at(76,14),3.4,3.4,CHROME,round=True,material=1088)
        m.cyl('Rubber foot',at(0,23)[0],0,at(0,23)[2],2.7,4,INK)
    m.ring('Foot rail',(x,28,z),20,2.4,STEEL,n=12,solid=False)


def room(m):
    shell(m)
    blackboard(m)
    m.group('Glass cabinets')
    for z in range(-800,801,400):
        cabinet(m,1340,z,380,110,True)
    for x,w in [(-900,500),(-180,220),(300,500),(900,500)]:
        # Chair backs reach 1049.65. Start this shallower run at 1056.
        cabinet(m,x,1078,w,44,False)
    m.group('Outer workstations')
    for s in SIDES:
        for x in (-900,0,900):
            bench(m,x,880*s,600,150,True)
        bench(m,1180*s,0,150,420)
    m.group('Interior benches')
    for s in SIDES:
        for z in (-470,470):
            bench(m,450*s,z,400,160)
        bench(m,720*s,0,300,300)
    m.part('Volcano table',(0,103,0),(640,10,400),TOP)
    for x in (-300,300):
        for z in (-180,180):
            m.part('Volcano table post',(x,53,z),(28,90,28),HONEY,material=512)
            m.part('Foot',(x,4,z),(28,8,28),CHARCOAL)
    for z in (-180,180):
        m.part('Brace',(0,43,z),(600,6,6),METAL)
        m.part('Fascia',(0,91,z),(600,14,10),HONEY)
    m.group('Stools')
    for x in (-520,-380,380,520):
        for z in (-360,360):
            stool(m,x,z)
