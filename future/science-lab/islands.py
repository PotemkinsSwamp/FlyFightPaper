"""Island tabletop exhibits. Heights are local to Y=108, faces look along +Z."""
from math import sin, cos, pi, tau, tan
import numpy as np
from parts import V, I, yaw, basis
from north import Project, pitch, roll


RED, ORANGE, GOLD, GREEN, BLUE, PURPLE = RAINBOW = (
    'E32A14', 'FF7211', 'FFD023', '4AA81D', '0873CE', '873BB8')
WHITE, INK, TAPE, CARD = 'FFF5DE', '0D2962', 'EEC78A', 'D3A068'


def triangle(p, name, a, b, c, color, depth=.65, solid=False):
    """Fill a face with two wedges sharing an altitude."""
    pts = V((a,b,c),float)
    i = int(np.argmax(np.linalg.norm(pts-np.roll(pts,-1,axis=0),axis=1)))
    a,b,c = np.roll(pts,-i,axis=0)
    q = a+(b-a)*((c-a)@(b-a))/((b-a)@(b-a))
    h = np.linalg.norm(c-q)
    y = (c-q)/h
    for end in (a,b):
        d = np.linalg.norm(q-end)
        if d > .05:
            z = (q-end)/d
            p.draw(name,(end+c)/2,(depth,h,d),color,
                   np.column_stack((np.cross(y,z),y,z)),3,solid=solid)


def roundel(p, name, center, radius, depth, color, axis=(0,0,1)):
    p.draw(name,center,(depth,radius*2,radius*2),color,basis(axis),2)


def hoop(p, name, origin, inner, outer, depth, color, segments, rotation=I):
    """Tangent boxes with a guaranteed free inner radius and no invisible blocker."""
    for j in range(segments):
        a = rotation @ roll(j*tau/segments)
        p.draw(name,V(origin)+a[:,0]*(inner+outer)/2,
               (outer-inner,2*outer*tan(pi/segments)+.05,depth),color,a,solid=True)


def studs(p,x,y,z,n,step,r,color):
    for i in range(n):
        p.disc('Stud',x+(i-(n-1)/2)*step,y,z,r,r,color)


def thermometer(m):
    p = Project(m,'E1 Thermometer Spire',613,-83,100)
    # Modelled clay foot, built around the lower half of the thermometer.
    p.disc('Play dough',0,0,0,27,17,'159581',solid=True)
    for i in range(14):
        t = (i+.5)*tau/14
        if cos(t)>.86:
            continue
        r = 8+i*3%5
        x,z = 20*sin(t),20*cos(t)
        col = ('1BBFA2','1CAD95','23C2AB')[i%3]
        p.ball('Thumb print',(x,r,z),r,col,solid=True)
        p.ball('Clay fold',(x*.87,15+i*4%7,z*.87),r*.86,col)
    # Toy blocks frame the yellow door.
    p.draw('Threshold',(0,2,33),(19,4,12),GOLD,solid=True)
    studs(p,0,4,35,3,6,1.55,GOLD)
    p.draw('Door',(0,12,26),(15,16,7),GOLD)
    p.ball('Knob',(3.7,11,30),1.8,'F4AC1B')
    for s in (-1,1):
        p.draw('Post',(s*9.3,10,25),(5,20,11),BLUE)
    p.draw('Lintel',(0,22,25),(24,4,12),RED)
    studs(p,0,24,28,4,6,1.75,RED)
    # Thermometer casting and paired red reservoirs, visible from both approaches.
    p.draw('Ivory scale',(0,126,0),(14,182,10),'F2EBDE',solid=True)
    p.draw('Stem backing',(0,109,0),(8,141,18),'F7F0E6')
    roundel(p,'Round base',(0,35,0),17.4,10,WHITE)
    for s in (-1,1):
        p.disc('Glass edge',8*s,47,0,1.25,143,'CDE3EA',fade=.19)
        p.ball('Mercury bulb',(0,35,6.3*s),13,'EE2404',solid=True)
        p.disc('Mercury column',0,35,11*s,2.55,126,'F22C0B')
        p.ball('Meniscus',(0,161,s*11),2.54,'F22C0B')
        p.disc('Capillary',0,47,11*s,3.05,117,'B7DAE6',fade=.77)
    for y in (78,109,140,175):
        p.draw('Scale tick',(0,y,12),(10,2,5),'18243A')
    # Small blue striped plate, then the larger red fluted observation deck.
    p.origin[1] += 3
    p.disc('Saucer',0,186,0,26.8,1.9,WHITE,solid=True)
    p.taper('Flare',0,187,0,27,21,7,WHITE,16,solid=True)
    for i in range(12):
        p.radial('Blue inset',i*tau/12,23.9,190.6,(7.6,8,.45),BLUE,-.708)
    p.disc('Plate top',0,194,0,21,1.2,WHITE)
    p.disc('Neck',0,195,0,8.6,22,'F3F2ED',solid=True)
    for y,r,h,c in [(209,31,2,WHITE),(211,29,10,'142843'),(220,39.8,2.4,WHITE),
                    (222.4,38,3,RED),(225.4,35.5,2.8,RED),(228.2,33,3.6,WHITE)]:
        p.disc('Lookout',0,y,0,r,h,c,solid=True)
    for i in range(12):
        a = (i+.5)*tau/12
        p.radial('Ticket frame',a,29.3,215.5,(14.6,9.4,2),RED if i in (0,11) else GOLD)
        p.radial('Pane',a,30.4,215.5,(12.1,6.4,.4),'112442')
        p.radial('Light',a,30.67,217.15,(9,.52,.2),'5A87A6')
    for i in range(42):
        a = i*tau/42
        p.radial('Red flute',a,36.6,225,(3.6,9,2.7),'ED3015',-.71)
        p.radial('Folded rim',a,32.4,230,(3.5,6.4,2.5),WHITE,-.92)
    p.origin[1] -= 3
    p.disc('Stem',0,230,0,9.7,31,'ECEFF2',solid=True)
    p.ball('Dome',(0,260,0),9.7,'ECEFF2',solid=True)
    p.disc('Glass',0,230,0,10.6,32,'DEE9F0',fade=.63)
    for s in (-1,1):
        p.draw('Star tape',(s*5,267,0),(12,6,8),TAPE,roll(-s*.8))
    star = [(r*sin(j*pi/5),278.5+r*cos(j*pi/5),0) for j in range(10)
            for r in (6.6 if j%2 else 13.5,)]
    for i,v in enumerate(star):
        triangle(p,'Gold star',v,star[(i+1)%10],(0,278.5,0),
                 'FFCD23' if i%2 else 'FFE157',1.65,True)


def dropper(m):
    p = Project(m,'E3 Dropper Tower',620,101,100)
    p.disc('Nozzle tip',0,0,0,3.25,12,'C05F0C',solid=True)
    for y,r in [(10,5),(12,7),(14,9),(16,11)]:
        p.disc('Nozzle taper',0,y,0,r,2.1,'E97505',solid=True)
    p.disc('Juice',0,18,0,12.3,80,'FC8008',solid=True)
    p.disc('Pipette',0,98,0,12.3,42,'F8F6F2',solid=True)
    p.disc('Meniscus',0,97,0,12.45,1.1,'AF510D')
    p.disc('Clear sleeve',0,48,0,12.7,89,'D7ECF1',fade=.83)
    # Four paper fins. Each has two sloping faces and a long ridge on the fold.
    for i,(color,shade) in enumerate([(RED,'BA101A'),(GREEN,'2B9618'),(RED,'BF0E19'),(BLUE,'0998E5')]):
        turn = yaw(i*pi/2)
        if i%2:
            a,b,c,d = [turn@V(v) for v in [(0,14,10),(0,14,42),(0,25,41),(0,61,10)]]
            triangle(p,'Side fin',a,b,c,color,3.8,True)
            triangle(p,'Fold',a,c,d,shade,3.8,True)
            p.radial('Fin tape',i*pi/2,16.2,47,(6,15,6),TAPE,-.2)
            continue
        tip = turn@V((0,12.8,40.2))
        knee = turn@V((0,28,30.2))
        root = turn@V((0,51,12))
        for s,ink in [(-1,shade),(1,color)]:
            low = turn@V((s*20.2,13,16.8))
            inner = turn@V((s*10.3,18,6.9))
            triangle(p,'Foot',low,tip,inner,ink,1.2,True)
            triangle(p,'Snapped corner',low,tip,knee,ink,1.2,True)
            triangle(p,'Paper wing',knee,low,root,ink,1.2,True)
            triangle(p,'Return',root,low,inner,ink,1.2,True)
        p.radial('Fin tape',i*pi/2,18.3,44,(14,13,1.5),TAPE,-.66)
    p.disc('Masking tape',0,39,0,13,13,TAPE)
    # Rear blocks and front door.
    p.draw('Blue block',(0,58,-12.2),(19,15,4),BLUE)
    studs(p,0,65.5,-12,4,4.4,1.37,BLUE)
    p.draw('Yellow block',(0,57,-14.5),(12,6.5,2),GOLD)
    for x in (-7,7):
        for y in (52,57,62):
            roundel(p,'Fastener',(x,y,-14.5),1.8,2,ORANGE if y==57 else RED)
    for x in (-4,0,4):
        roundel(p,'Button',(x,57,-16),1.4,1.25,GOLD)
    for i,col in enumerate((BLUE,GREEN,GOLD,RED)):
        y = 74+i*18.5
        roundel(p,'Porthole',(0,y,11.7),6.8,2.6,col)
        roundel(p,'Pane',(0,y,13),5.15,.48,INK)
        for j in (0,1):
            p.draw('Crosspiece',(0,y,13.5),(11,1.28,.75),col,roll(j*pi/2))
        p.draw('Level marker',(5.4-i*3.6,108+i*6.6,-12),(6.4,2.5,2.6),col)
    p.draw('Landing',(0,48,13.5),(20.5,3.2,9.5),RED)
    for s in (-1,1):
        p.draw('Post',(s*8.1,52,11.8),(4.3,7,6.1),BLUE)
        studs(p,s*8.1,55.5,12,1,0,1.4,BLUE)
    p.draw('Arch block',(0,54,12.5),(13.6,13,5.5),GOLD)
    studs(p,0,60.5,13,3,4,1.35,GOLD)
    p.draw('Entry',(0,50.9,15.3),(7,6.8,.6),INK)
    roundel(p,'Arch',(0,54,15.3),3.5,.6,INK)
    # Rubber collar with rolled edges and a widening squeeze bulb.
    for y,r,h,col in [(137,15,2,'CA184F'),(139,16,6,'D51954'),(145,15,2,'E32D64'),
                      (147,14,5,'D51954')]:
        p.disc('Squeezer',0,y,0,r,h,col,solid=True)
    for i in range(12):
        p.disc('Rubber bulb',0,150+2*i,0,14.2+min(3.77,.46*i),2,'DF1E57',solid=True)
    p.ball('Bulb',(0,174,0),18,'DF1E57',solid=True)


def pipettes(m):
    p = Project(m,'W4 Pipette Rack',-640,108,100)
    # Plastic case, overhanging lid and torn strips of masking tape.
    for y,w,h,d,col in [(3,127.2,6,27,'045CC3'),(17,123,22.5,25,BLUE),(30.6,125,6.8,26,'0462CA')]:
        p.draw('Rack',(0,y,-3),(w,h,d),col,solid=True)
    for x in (-44,0,44):
        p.draw('Tape top',(x,34,-1),(14,.24,22),TAPE,yaw(.05))
        p.draw('Tape tab',(x,30.5,10.23),(14,7.4,.49),TAPE,roll(-.068))
    for x,col in zip((-44,-21.5,21.5,44),(RED,GOLD,GOLD,GREEN)):
        p.draw('Frame',(x,16,9.65),(17.5,17,.6),col)
        p.draw('Pane',(x,16,10.04),(11.5,11,.25),INK)
    roundel(p,'Planet',(0,20,10),6.5,1.8,GOLD)
    # Tilted orbital ring, the back arc passes behind the gold disk.
    for i in range(16):
        def at(j):
            a = tau*j/16
            return V((0,20,11.5))+roll(.375)@V((10*cos(a),2.4*sin(a),-2*sin(a)))
        p.bar('Orbit',at(i),at(i+1),1.8,RED,round=True)
    p.draw('Step',(0,4,13.5),(20,8,8.6),RED,solid=True)
    studs(p,0,8,13.5,2,10,3.1,RED)
    p.draw('Access panel',(0,14,-15.55),(101,19,1.05),INK)
    for s in (-1,1):
        p.draw('Latch',(s*38,21,-16),(7.5,8,2.6),BLUE)
        p.draw('Hinge',(s*38,24,-16.5),(9,3,3),BLUE,kind=2)
    roundel(p,'Release',(23.5,13,-16.55),5.2,1,GOLD)
    p.draw('Switch',(-23,13,-16.3),(13,8,.65),RED,roll(.19))
    for y in (8,13,18):
        p.draw('Vent',(0,y,-16.17),(15,2.1,.45),'031843')
    for i,col in enumerate(RAINBOW):
        x = (i-2.5)*20.6
        for y,r,h,c in [(34,5.8,2.4,BLUE),(36.4,4.3,.28,INK),(36.5,1.75,60,WHITE),
                        (96,2.1,4,WHITE),(99,2.45,1,'DEDBD4'),(104.4,4.45,8,WHITE),
                        (115,3,9,WHITE),(123.5,4.4,6,col),(129.5,4.15,1.1,col),
                        (130.6,3.35,.83,col),(131.4,2.35,.6,col)]:
            p.disc('Pipette',x,y,0,r,h,c,solid=h>=4)
        for y in (104.4,112.4):
            p.ball('Squeeze bulb',(x,y,0),4.45,WHITE,solid=True)
        for j in range(12):
            t = j*pi/6
            p.draw('Cap grip',(x+4.4*sin(t),126.8,4.4*cos(t)),(.52,4.6,.71),col,yaw(t))
        p.disc('String knot',x,118,0,3.8,2.2,'E9D8BD')
        if i==5:
            break
        for j in range(4):
            def at(k):
                return x+k*5.15,119-.65*k*(4-k),0
            p.bar('String',at(j),at(j+1),1.05,'E9D8BD',round=True)
        triangle(p,'Bunting',(x+5.5,116.7,0),(x+15.1,116.7,0),(x+10.3,108,0),col)


def gem(p,base,shoulder,tip,r,colors):
    """Hexagonal prism tilted in 3D with a distinct, off-axis point."""
    pole = V(shoulder)-base
    h = np.linalg.norm(pole)
    x,y,z = basis(pole,(0,0,1)).T
    for i in range(6):
        a = (i+.5)*pi/3
        normal = cos(a)*z+sin(a)*y
        across = np.cross(x,normal)
        p.draw('Facet',V(base)+pole/2+normal*r*.866,(h,.82,r+.23),colors[i%3],
               np.column_stack((x,normal,across)),solid=True)
        end = V(shoulder)+r*.866*normal
        triangle(p,'Termination',end+r*.5*across,end-r*.5*across,tip,colors[(i+1)%3],.76,True)


def crystal(m):
    p = Project(m,'W3 Crystal Tower',-797,114,100)
    violet = ('62168A','883FB5','461166')
    teal = ('039F9E','27DCCB','067A7C')
    # Hemmed and crumpled foil tray. Rock faces are offset cuts around three tiers.
    p.draw('Foil pan',(0,5,0),(124,10,60),'A6ABB4',solid=True)
    for i in range(28):
        a = i*tau/28
        x,z = 64.5*sin(a),31*cos(a)
        angle = np.arctan2(31*sin(a),64.5*cos(a))
        length = tau/28*np.hypot(64.5*cos(a),31*sin(a))
        p.draw('Folded foil',(x,5.56,z),(length+1.15,10.7,4.25),
               ['D1CFCA','BCBEC4','E5DFD6','C6CBCF'][i%4],yaw(angle)@pitch(.11*(i%3-1)),metal=True)
    stone = ['635854','8F7C69','776661','574946','73605A']
    for y,w,h,d in [(27,120,34,51),(45,95,33,49),(66,44,43,48)]:
        p.draw('Rock core',(0,y,0),(w,h,d),stone[2],solid=True)
    for i in range(12):
        a = tau*i/12
        for j,(rx,rz,y,w,h) in enumerate([(56,23,28,26,34),(45,20,45,24,26),(18,16,75,21,26)]):
            t = np.arctan2(rz*sin(a),rx*cos(a))
            p.draw('Rough stone',(rx*sin(a),y+sin(i*2.3)*4,rz*cos(a)),
                   (w,h,12),stone[(i+2*j)%5],yaw(t)@roll(.31*cos(i*2.1+j))@pitch(.11),solid=True)
    p.draw('Gable',(0,84,0),(30,25,41),stone[0],roll(.57),solid=True)
    p.draw('Entry rock',(0,29,0),(46,42,55),stone[0])
    p.draw('Arch backing',(0,45,0),(34,19,55),stone[0])
    gem(p,(0,72,0),(0,135,0),(0,157,0),18.7,violet)
    for s in (-1,1):
        gem(p,(s*20,45,-3),(s*29,114-3*s,-3),(s*32,132-3*s,-3),13.4,teal)
        gem(p,(s*38,40,1),(s*46,91,1),(s*53,113-s,1),15,violet)
        gem(p,(s*45,35,10),(s*54,65,12),(s*58,74,13),6.9,teal)
        for j in (-1,1):
            gem(p,(s*27,51,15*j),(s*33,69-s*4,16*j),(s*34,75-s*4,17*j),6.1,violet)
    gem(p,(22,53,10),(25,78,12),(26,86,13),5.7,teal)
    # Double door and the three round-topped windows, each with a projecting frame.
    def arch(x,y,z,w,h,c):
        p.draw('Arch base',(x,y+h/2,z),(w,h,4.4),c)
        roundel(p,'Arch head',(x,y+h,z),w*.5,4.4,c)
    arch(0,10,29,46,28,GOLD)
    arch(0,10,29.8,42,27,'3C2C32')
    arch(0,10,30.45,38,26,'E76789')
    arch(0,10,31.15,31,26,INK)
    p.draw('Door seam',(0,30,33.4),(2.65,41,.39),'E76789')
    for s in (-1,1):
        roundel(p,'Knob',(s*5.4,27,33.7),2.9,1.48,GOLD)
    for x,y,z,w in [(-38,27,25,18),(38,27,25,18),(0,69,24,22)]:
        arch(x,y,z,w,11,GOLD)
        arch(x,y+2,z+.56,w-4,9,INK)
        p.draw('Mullion',(x,y+10,z+3.1),(2.1,18,1),GOLD)
        p.draw('Crossbar',(x,y+10,z+3.1),(w,2.1,1),GOLD)
    roundel(p,'Round window',(0,74,-24),9.6,4.5,GOLD)
    roundel(p,'Pane',(0,74,-25),6.45,3.5,INK)
    for x,y,r in [(-29,34,5),(-19,53,9),(17,53,7),(32,40,6)]:
        p.draw('Stone chip',(x,y,-27.2),(2*r+.4,2*r+.4,5),stone[2],roll(.06*x))
        for j in range(4):
            a=roll(j*pi/2)
            point=V((x,y,-29.8))
            triangle(p,'Sparkle',point+a[:,0]*r,point+a[:,1]*r,
                     point+(a[:,0]+a[:,1])*.28*r,GOLD,1.1)
    p.disc('Straw',0,153,0,2.3,39,WHITE,solid=True)
    for i in range(3):
        for j in range(8):
            a = tau*j/8
            p.radial('Straw spiral',a,2.18,157+11.25*i+11.25*j/8,(2,6,.33),GOLD)
    triangle(p,'Red flag',(1,189,0),(1,166,0),(35,176,0),RED,1.3,True)


def magnifier(m):
    p = Project(m,'E2 Magnifier',828,-84,100)
    # The open hoop is perpendicular to the flight lane.
    for y,r,h,col in [(0,26,4,'75422B'),(4,23,3,'935637'),(7,19,2.5,'B07B46'),
                      (9.5,14,4,'63381F'),(13.5,13,12,'754428'),(25.5,14.4,10,'714025'),
                      (35.5,15.7,14,'78492D'),(49.5,16.7,19,'714329'),(68.5,16,12,'77472B'),
                      (80.5,14.5,9,'71432C'),(89.5,13,8,'6F4026'),(97.5,11.4,8,'74472E'),
                      (105.5,10,12,'724128'),(117.5,10.8,4,'AF7F4D'),(121.5,8.1,9,'795E42'),
                      (130.5,10,2,'BF945D')]:
        p.disc('Turned handle',0,y,0,r,h,col,solid=True)
    hoop(p,'Bronze hoop',(0,192,0),54,62.8,10,'77583C',40,yaw(pi/2))
    hoop(p,'Bezel',(0,192,0),52,54.5,10.65,'C79C65',40,yaw(pi/2))


def globe(m):
    p = Project(m,'W1 Globe',-620,-98,100)
    for y,r,h,col in [(0,36,4,'9F572D'),(4,35,3,'CD7636'),(7,33,3,'D88240'),
                      (10,29,3,'DF904B'),(13,22,3,'E29147'),(16,16,4,'D37D39'),
                      (20,10,5,'CD7834'),(25,6,25,'BC7032')]:
        p.disc('Varnished stand',0,y,0,r,h,col,solid=True)
    o = V((0,100,0))
    tilt = roll(-.32)
    meridian = tilt@yaw(1.09)
    hoop(p,'Meridian',o,46,50.1,5.7,'B96B34',32,meridian)
    p.bar('Cradle',(0,42,0),o-48*tilt[:,1],9,'BC7032',round=True,solid=True)
    p.bar('Pole',o-49*tilt[:,1],o+49*tilt[:,1],3.3,'FFC972',round=True)
    p.ball('Ocean',o,43,'167BAB',solid=True)
    # Rows of overlapping tangent patches follow the sphere. Longitude runs east.
    # The outlines narrow towards the poles and leave open ocean between continents.
    def patch(lat,lon,dlon,dlat,col):
        frame = tilt@yaw((lon-5)*pi/180)@pitch(-lat*pi/180)
        w = 86*tan(dlon*pi/360)*cos(lat*pi/180)
        h = 86*tan(dlat*pi/360)
        p.draw('Atlas',o+frame[:,2]*42.45,(w+1.5,h+.58,1.74),col,frame)
    forest,grass,sand,snow = '438643','7EB455','DFBD67','EEEAD9'
    for lat,regions in [
        (75,[(-66,-24,snow),(-121,-78,grass),(66,143,grass)]),
        (63,[(-165,-135,forest),(-132,-65,forest),(-55,-39,snow),(3,31,forest),(33,171,forest)]),
        (51,[(-130,-57,grass),(-8,41,forest),(41,95,grass),(95,147,forest)]),
        (39,[(-123,-72,grass),(-10,5,grass),(8,17,grass),(22,55,grass),(55,97,sand),(97,125,forest),(136,143,forest)]),
        (27,[(-111,-96,sand),(-84,-80,forest),(-11,60,sand),(63,89,grass),(89,121,forest)]),
        (15,[(-102,-82,grass),(-18,41,sand),(43,54,sand),(73,84,grass),(96,109,forest),(120,125,forest)]),
        (3,[(-79,-51,forest),(-8,46,forest),(98,106,forest),(109,119,grass),(133,150,forest)]),
        (-9,[(-81,-35,forest),(11,41,forest),(104,137,forest)]),
        (-21,[(-72,-42,grass),(13,35,sand),(44,50,grass),(114,152,sand)]),
        (-33,[(-73,-56,grass),(17,30,grass),(118,149,grass)]),
        (-45,[(-75,-64,sand),(165,176,forest)]),(-55,[(-73,-66,grass)]),
        (-73,[(-180,180,snow)]),(-85,[(-180,180,snow)])]:
        for start,end,col in regions:
            n = max(1,round((end-start)*max(.42,cos(lat*pi/180))/14))
            for i in range(n):
                patch(lat,start+(i+.5)*(end-start)/n,(end-start)/n,12,col)


def window(p,pt,angle,w,h,tape=False,port=False):
    rot = yaw(angle)
    forward = rot[:,2]
    if port:
        roundel(p,'Porthole',V(pt)+forward,9.5,2.2,'EBE6D7',forward)
        roundel(p,'Glass',V(pt)+1.2*forward,7,2.3,'053485',forward)
    else:
        frame = '1467D5' if tape else 'EBE6D7'
        p.draw('Frame',V(pt)+forward*.5,(w,h,2),frame,rot)
        p.draw('Glass',V(pt)+forward*1.6,(w-5,h-5,.32),'021679' if tape else '053485',rot)
    if tape:
        for dims in [(w-5,2.4,.45),(2.4,h-5,.45)]:
            p.draw('Bar',V(pt)+forward*1.93,dims,'1467D5',rot)
    else:
        p.draw('Glint',V(pt)+forward*(2.42 if port else 1.86),
               (10 if port else 6.2,1,.14),'649BE6',rot@roll(pi/4))


def tape(m):
    # Town's measured tape-roll tower. Its wall center is Z=-12 in the source.
    p = Project(m,'W2 Tape Roll Tower',-808,-111,100)
    p.draw('Kraft box',(0,96,0),(100.6,192,58.2),CARD,solid=True)
    for y in (17,58,72,99,112,138,152,178):
        p.draw('Card seam',(0,y,0),(100.8,.4,58.4),'9E784E')
    for y,end in [(0,17),(58,72),(99,112),(138,152),(178,192.1)]:
        for x in (-44.55,44.55):
            for z in (-23.35,23.35):
                p.draw('Quoin',(x,(y+end)/2,z),(12.5,end-y,12.5),'CDB98F')
    for y in (85.5,125.3,165.3):
        for s in (-1,1):
            for x in (-29.3,-.3,28.7):
                window(p,(s*x,y,29.1*s),(1-s)*pi/2,18,20.5,True)
            window(p,(s*50.3,y,0),s*pi/2,22,21,True)
    p.draw('Door frame',(-.3,37.5,29.6),(30,41,1),'DA1912')
    p.draw('Door',(-.8,36,30.25),(23,38,.5),'FF0A08')
    p.draw('Panel',(-.8,36,30.7),(17,30,.44),'DC0907')
    for x in (-13.8,12.7):
        p.ball('Knob',(x,36,30.5),1.15,GOLD)
    for y,h,z,c in [(0,4,54.6,GREEN),(4,6,47.6,GOLD),(10,4.5,39.6,'0C69CE')]:
        p.draw('Brick',(-.8,y+h/2,(29.1+z)/2),(35,h,z-29.1),c,solid=True)
        studs(p,-.8,y+h,z-3.5,5,7,2.15,c)
    for z in (-13.4,13.4):
        p.draw('Slot',(0,192.03,z),(72,.06,2),'695034')
    hoop(p,'Tape',(0,227,0),26.6,43,24.8,'F1DAA6',40)
    hoop(p,'Core',(0,227,0),23,27.2,24.4,'CB9765',24)


def books(m):
    p = Project(m,'E4 Book Stack Spire',810,103,90)
    red,blue,green,gold = 'C8160E','034CA2','19652A','EEBE0A'
    levels = [0,27.5,52,76,100,124,148,171,194]
    for i,c in enumerate([red,blue,green,gold,red,green,gold,red]):
        y,end = levels[i:i+2]
        mid = (y+end)/2
        for cover in (y+1.125,end-1.125):
            p.draw('Cover',(0,cover,-9.85),(85.6,2.25,69.7),c,solid=True)
        p.draw('Paper',(0,mid,-8.6),(81.6,end-y-4.5,66.2),'E4CDA0',solid=True)
        for j in (1,2):
            p.draw('Page line',(0,y+2.25+j*(end-y-4.5)/3,-8.88),(81.72,.3,65.76),'D6C195')
        p.draw('Spine',(0,mid,26.5),(81.2,end-y-16,5),c,solid=True)
        for yc in (y+8,end-8):
            p.draw('Rounded spine',(0,yc,21),(81.2,16,16),c,kind=2,solid=True)
        for s in (-1,1):
            p.draw('Fold',(s*41.7,mid,25.75),(2.2,end-y-4.5,3.5),c)
            window(p,(22*s if i==0 else 18*s-.5,17 if i==0 else mid+.5,28.5),0,13,12 if i==0 else 11)
            cy = 16 if i==0 else mid+.5
            for z in (1.5,-18.75):
                window(p,(40.8*s,cy,z),s*pi/2,12,11)
            window(p,(18*s,cy,-41.7),pi,13,11)
    p.draw('Entrance',(-1.15,21,27),(21.5,20,7),'EBE6D7')
    p.draw('Red door',(-1.15,19.5,30.6),(15.5,17,.65),red)
    p.ball('Knob',(3,18,31),1.5,gold)
    for y,h,w,z,c in [(0,4,30,46,blue),(4,4,25,40.5,gold),(8,3,21,38,red)]:
        p.draw('Step',(-.5,y+h/2,(29+z)/2),(w,h,z-29),c,solid=True)
    p.draw('Cardboard',(-.2,196.75,-8.45),(85.6,5.5,74.5),CARD,solid=True)
    p.draw('Gold edge',(-.2,196.75,-8.45),(85.85,4,74.75),'E6B964')
    p.draw('Turret',(0,211.75,-7.55),(44.8,24.5,40.3),CARD,solid=True)
    for x,z,a in [(0,12.6,0),(-2.5,-27.7,pi),(22.4,-7.55,pi/2),(-22.4,-7.55,-pi/2)]:
        window(p,(x,211,z),a,19,19,port=True)
    panels = [(0,30.5),(30.5,23),(30.5,0),(30.5,-23.5),(0,-30),(-30.5,-23.5),(-30.5,0),(-30.5,23)]
    for i,(x,z) in enumerate(panels):
        u,v = panels[(i+1)%8]
        triangle(p,'Roof',(x,223.5,z-7.5),(u,223.5,v-7.5),(0,256,-7.5),
                 'DDD1B6' if i in (4,7) else '033696',.8,True)
    p.disc('Eave',0,223.5,-7.5,29.5,1,'033696')
    p.disc('Pole',.8,254,-7.5,.8,16,red,solid=True)
    triangle(p,'Pennant',(1.6,270,-7.5),(1.6,262,-7.5),(27.6,266.5,-7.5),red,.6,True)


def islands(m):
    for build in (thermometer,magnifier,dropper,books,globe,tape,crystal,pipettes):
        build(m)
