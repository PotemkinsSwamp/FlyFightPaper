"""North workbenches, measured from Tripo GLBs. Local dimensions are percent of each model's height."""
from math import atan2, cos, hypot, pi, sin, tan, tau
import numpy as np
from parts import I, V, yaw, basis
from layout import BEAKER


KRAFT, EDGE, LIP, TAPE = 'DB9453', '935027', 'F5BD78', 'FFDBA8'
GLAZE, RIM, SHINE = 'C5EDF3', '89C4D6', 'FFFBE2'
INK, STEEL, BLACK = '162956', 'B9C3CB', '27212A'
MINT, LEMON, FIRE = '11C6B9', 'FFE143', 'EC3034'


def pitch(t):
    return V([[1,0,0], [0,cos(t),-sin(t)], [0,sin(t),cos(t)]])


def roll(t):
    return V([[cos(t),-sin(t),0], [sin(t),cos(t),0], [0,0,1]])


class Project:
    """Each landmark stays on its own local grid with one uniform scale set by the bench."""
    def __init__(self, m, label, x, z, h, turn=0):
        self.m, self.scale, self.origin, self.axes = m, h/100, V([x,108,z]), yaw(turn)
        m.group(label)

    def draw(self, name, pt, dims, color, orient=I, kind=1, solid=False, fade=0, metal=False):
        obj = self.m.part(name, self.origin + self.scale*(self.axes@V(pt)), self.scale*V(dims),
                          color, self.axes@orient, shape=kind if kind!=3 else 1, alpha=fade,
                          solid=solid, material=1088 if metal else 272)
        if kind==3:
            obj.set('class','WedgePart')
            props=obj.find('Properties')
            props.remove(props.find('*[@name="shape"]'))

    def disc(self, name, x, y, z, r, h, color, **kw):
        self.draw(name, (x,y+h/2,z), (h,2*r,2*r), color, basis((0,1,0)), 2, **kw)

    def ball(self, name, pt, r, color, **kw):
        self.draw(name,pt,(r*2,)*3,color,kind=0,**kw)

    def bar(self,name,a,b,width,color,depth=None,round=False,**kw):
        a,b=V(a),V(b)
        self.draw(name,(a+b)/2,(np.linalg.norm(b-a),width,depth or width),
                  color,basis(b-a),2 if round else 1,**kw)

    def radial(self,name,angle,r,y,size,color,slope=0,offset=0,**kw):
        rot=yaw(angle)
        self.draw(name,rot@V((offset,y,r)),size,color,rot@pitch(slope),**kw)

    def taper(self,name,x,y,z,r1,r2,h,color,segments=14,fade=0,solid=False):
        """Faceted frustum. Each face uses a narrow flat strip flanked by two right triangles."""
        assert r1>r2>=0
        half=pi/segments
        length=hypot(h,(r1-r2)*cos(half))
        wide,thin=r1*sin(half),r2*sin(half)
        for j in range(segments):
            az=yaw(j*tau/segments)
            tilt=az@pitch(-atan2((r1-r2)*cos(half),h))
            mid=V((x,y+h/2,z))+az@V((0,0,(r1+r2)*cos(half)/2))
            if thin>0:
                self.draw(name,mid,(thin*2,length,.28),color,tilt,solid=solid,fade=fade)
            # The high end of Roblox's wedge is at local +Z. Point both right angles down.
            for sign in (-1,1):
                axes=np.column_stack((-sign*tilt[:,2],sign*tilt[:,0],-tilt[:,1]))
                self.draw(name,mid+tilt[:,0]*sign*(wide+thin)/2,
                          (.28,wide-thin,length),color,axes,3,solid=solid,fade=fade)


def windows(p,r0,r1,y0,y1,n,which=None,door=None):
    """Real projecting paper mullions and an inset warm pane on a cardboard backing."""
    slope=-atan2(r0-r1,y1-y0)
    mid=(y0+y1)/2
    ht=y1-y0
    radius=(r0+r1)/2
    width=2*radius*tan(pi/n)
    for i in (range(n) if which is None else which):
        t=(i+.5)*tau/n
        frame=width*.67
        p.radial('Cutout',t,radius,mid,(frame,ht*.74,.85),EDGE,slope)
        pane='7FAA55' if i==door else ['F5B947','F59326','FFD776','FCAC32'][i%4]
        p.radial('Pane',t,radius+.47,mid,(frame-.9,ht*.74-.9,.3),pane,slope)
        p.radial('Wood stile',t,radius+.76,mid,(.54,ht*.74,.43),EDGE,slope)
        p.radial('Crossbar',t,radius+.76,mid,(frame,.56,.45),EDGE,slope)
        if i%3==0:
            p.radial('Window box',t,radius+.84-(ht*.24)*sin(slope),mid-ht*.24,
                     (frame*.77,1.55,1.4),'7B9B41',slope)


def lip(p,h,r,t):
    # Leave the rim open so the meniscus is visible from above.
    for i in range(20):
        a,b=pi*i/10,pi*(i+1)/10
        p.bar('Glass lip',yaw(a)@V((0,h,r)),yaw(b)@V((0,h,r)),t,
              RIM if i%7==0 else SHINE,round=True,fade=.26)


def beaker(m):
    p=Project(m,'Beaker tower',*BEAKER,180)
    for y,r,n in [(0,34,14),(22,30.5,13)]:
        p.disc('Corrugated sleeve',0,y,0,r,22,KRAFT,solid=True)
        for h in [y,y+20.9]:
            p.disc('Card seam',0,h,0,r+.6,.85,EDGE)
            p.disc('Rolled edge',0,h+.73,0,r+.8,.42,LIP)
        windows(p,r,r,y+1,y+21,n)
        for i in range(2*n):
            a=i*tau/(2*n)
            b=(i+1)*tau/(2*n)
            p.radial('Rail post',a,r+.15,y+24.1,(.56,4.4,.6),EDGE)
            p.bar('Handrail',yaw(a)@V((0,y+26.2,r+.15)),yaw(b)@V((0,y+26.2,r+.15)),.73,KRAFT)
        for a in (.54+y*.12,3.65+y*.1):
            p.radial('Masking tape',a,r+.93,y+19.5,(4,6,.35),TAPE)
    # The upper story is wrapped around only the left half, leaving the glass exposed.
    for j in range(7):
        angle=-(j+.5)*pi/7
        height=19.6 if j<5 else 13.2
        p.radial('Partial story',angle,24.7,44+height/2,(12.35,height,5.4),KRAFT,solid=True)
        p.radial('Cut edge',angle,24.7,44+height,(12.45,.7,5.5),EDGE)
    windows(p,27.35,27.35,45,62.3,14,range(9,14))
    windows(p,27.35,27.35,44,57,14,range(7,9))
    p.disc('Borosilicate',0,44,0,18.55,49.8,GLAZE,solid=True,fade=.79)
    p.disc('Acid green',0,44.1,0,17.8,32,'91CD09')
    p.disc('Meniscus',0,76,0,18.2,.55,'D2EC46')
    p.disc('Flared glass',0,93.6,0,19.5,3.1,GLAZE,fade=.85)
    p.disc('Beaded lip',0,96.7,0,21,2.1,RIM,fade=.78)
    lip(p,99,21.25,1.85)
    p.draw('Pouring lip',(-21.8,96.25,0),(8.4,1.5,9),GLAZE,roll(-.61),solid=True,fade=.35)
    for i in range(7):
        p.radial('Calibration',.35,18.7,53+4.3*i,(6 if not i%2 else 4,.55,.44),SHINE)
    for i in range(13):
        t=i*2.4
        r=1.35 if i%3==0 else .67
        p.ball('Effervescence',(sin(t)*13,72+i*1.45,cos(t)*10),r,'B8DC22',fade=.17)
    for i in range(6):
        a=.05+i*.43
        p.ball('Glass bubble',(17.7*sin(a),50+4.1*i,17.7*cos(a)),.9,'D9F86C')
    for a in (.95,2.12,-.98):
        p.radial('Glass glint',a,18.6,82,(.65,17,.27),SHINE,fade=.22)


def rack(m):
    p=Project(m,'Rocket test tubes',-430,-470,102)
    p.draw('Foot',(0,5.35,-4.6),(144,10.7,34),KRAFT,solid=True)
    p.draw('Deck',(0,10.6,-4.6),(130,1.1,34),LIP)
    p.draw('Rear stripe',(0,4,-21.75),(134,1.7,.5),INK)
    for i in range(7):
        p.draw('Painted stripe',(-53+17*i,5.24,12.58),(6.5,8.2,.52),'CF3F36',roll(-.59))
    for sign in (-1,1):
        x=sign*66.9
        p.draw('Box end',(x,32,-4.5),(11.5,64,34.5),KRAFT,solid=True)
        p.draw('Turned top',(x,64,-4.5),(11.5,3.5,30),LIP)
        p.draw('Cellophane wrap',(x,49,13),(11.6,4,.55),TAPE,roll(.17*sign))
        p.draw('Paper frame',(x,36.8,13.1),(10.3,13,.64),LEMON)
        for xo in (-2.2,2.2):
            for yo in (-2.8,2.8):
                p.draw('Pane',(x+xo,36.8+yo,13.6),(3.24,4.4,.6),INK)
        p.draw('Corner guard',(x,4.7,-22),(10.6,9,1.3),INK)
        for y in (3,6):
            p.draw('Vent',(x,y,-22.9),(6,.88,.62),LIP)
        for y in (7,47):
            p.draw('Tape',(sign*72.9,y,-4),(.46,4.5,30),TAPE,pitch(.25))
    p.draw('Tube holder',(0,50.6,-4.5),(124,3.4,31),LIP,solid=True)
    p.draw('Cut edge',(0,49.2,11.1),(124,.66,.6),EDGE)
    p.draw('Brick step',(0,2.75,17.2),(18,5.5,12.2),'1163BA',solid=True)
    p.draw('Brick step',(0,7.5,16.8),(14,4,8.6),LEMON)
    for x in (-3.4,3.4):
        p.disc('Stud',x,9.5,16.8,1.8,1.4,LEMON)
    colors=['EA2326','FF7B14','FFCD14','4BC834','168BE6','AE39D2']
    for i,color in enumerate(colors):
        x,z=(i-2.5)*20.4,-4.6
        p.ball('Rounded bottom',(x,18.3,z),6.95,color,solid=True)
        p.disc('Dye',x,18.3,z,6.95,38.6,color,solid=True)
        p.disc('Test tube',x,56.9,z,6.93,21.6,GLAZE,solid=True,fade=.64)
        p.disc('Meniscus',x,55.6,z,7,1.2,SHINE,fade=.56)
        for h,length in [(36,21),(67,18)]:
            p.draw('Glass glint',(x-3.6,h,z+6.04),(.68,length,.33),SHINE,fade=.29)
        p.taper('Folded nose',x,78,z,10,0,22,color,segments=5,solid=True)
        p.disc('Cone tab',x,77.5,z,8,.92,color)
        p.draw('Masking tape',(x-.64,77.7,z+8.05),(8.3,3.7,.55),TAPE,roll(.14))
        for j in range(3):
            a=yaw(tau*j/3)
            # Wide end down, the root held flush to the lower glass.
            p.draw('Paper fin',V((x,0,z))+a@V((0,22,7.99)),(1.45,5.22,12.7),
                   color,a@pitch(pi/2),kind=3)



def dishes(m):
    # The base moves north to clear the sloping ruler next to the volcano.
    p=Project(m,'Cress greenhouse',-310,-492,200)
    for y in [0,11,19,27,35,43,51,59,67]:
        p.disc('Petri rim',0,y,0,18.1,.78,RIM,solid=True,fade=.12)
        p.disc('Polished edge',0,y+.76,0,18.23,.29,SHINE,fade=.3)
    for y in [0,11,19,27,35,43,51,59]:
        p.disc('Petri dish',0,y+.96,0,17.61,10.04 if y==0 else 7.04,GLAZE,solid=True,fade=.83)
    for i,y in enumerate((11,27,43,59,68)):
        p.disc('Potting bed',0,y+1,0,16.2,.9,'7C9934')
        for j in range(11):
            angle=(j+i*.4)*tau/11
            r=14.09 if i<4 else (2.5+j%4*1.53)
            x,z=r*sin(angle),r*cos(angle)
            h=2.2+(j*13+i*3)%3 if i<4 else 4+(j*5)%9
            p.disc('Seedling',x,y+1.84,z,.25,h,'5E9823')
            for s in (-1,1):
                axes=yaw(angle)@roll(s*.5)
                pt=V((x,y+1.84+h,z))+axes@V((s*1.03,0,0))
                p.draw('Leaf',pt,(3.4,1.48,2.41),
                       ['A6CE18','7DBE25','BCE131','6CBA16'][(j+i+s)%4],axes,kind=0)
        if i==4:continue
        trim=['03C5C8','FFAB17'][i%2]
        p.draw('Paper frame',(0,y+4.25,17.3),(11.2,6.6,1.88),trim)
        for x in (-2.54,2.54):
            p.draw('Window',(x,y+4.25,18.32),(4.24,4.4,.36),INK)
        p.draw('Vent plate',(0,y+4.25,-17.4),(9.8,6.2,1.96),trim)
        for k in (-1,0,1):
            p.draw('Slat',(0,y+4.25+1.38*k,-18.52),(5,.62,.42),INK)
    # The Tripo side faces of the inverted cup are missing. Close them to match the drawings.
    p.disc('Foil seal',0,67.95,0,17.96,1.24,STEEL,metal=True)
    p.taper('Inverted cup',0,69,0,16.75,8.1,19,GLAZE,segments=12,fade=.75,solid=True)
    p.disc('Cup base',0,88,0,8.15,.8,GLAZE,solid=True,fade=.38)
    p.disc('Flag straw',0,88.2,0,.84,11.8,MINT)
    for j in range(3):p.disc('Straw wrap',0,89.6+j*3.5,0,.89,1.52,SHINE)
    # Taper the pennant in actual stripes, on one straw.
    for j,c in enumerate((FIRE,LEMON,MINT,FIRE)):
        x=.77+2.86*j
        h=(3-j)*.99
        if h>0:
            p.draw('Pennant',(x+1.43,95.7,0),(2.86,2*h,.59),c)
        for sign in (-1,1):
            axes=np.column_stack(((0,0,sign),(0,sign,0),(-1,0,0)))
            p.draw('Pennant edge',(x+1.43,95.7+sign*(h+.495),0),(.59,.99,2.86),c,axes,kind=3)
    for s in (-1,1):
        p.draw('Door jamb',(s*4.63,4.02,17.56),(2.48,8.04,4.6),MINT)
        p.draw('Brick',(s*4.63,1.8,-17.0),(4.4,3.6,4.82),MINT)
    p.draw('Lintel',(0,8.9,17.6),(11.86,1.8,4.65),FIRE)
    for x in (-4.3,-1.44,1.44,4.3):p.disc('Stud',x,9.8,17.6,1.03,.83,FIRE)
    p.draw('Door',(0,4.12,18.5),(7.1,8.23,2),LEMON)
    p.ball('Knob',(2.28,3.91,19.79),.82,'FF8513')
    p.draw('Doorstep',(0,.64,19.9),(8,1.28,3.24),LEMON)
    p.draw('Air inlet',(0,3.5,-17.7),(6,7,3.55),'FFAB17')
    for k in range(3):
        p.draw('Grille',(0,2.5+k*1.5,-19.68),(4,.76,.5),INK)
    for i,t in enumerate((.94,-1.12,.8)):
        p.draw('Tape',yaw(t)@V((0,[6,21,65][i],17.96)),(5.67,2.64,.38),TAPE,yaw(t)@roll(.4))



def flask(m):
    p=Project(m,'Flask tower',320,-470,190)
    # Base modeled from sampled radius pairs at h=0, 24 and 47.
    p.taper('Tapered cardboard body',0,.2,0,33.4,26.4,46.8,KRAFT,segments=16,solid=True)
    p.disc('Cardboard underside',0,0,0,33.1,1.82,EDGE,solid=True)
    p.disc('Upper floor',0,46.3,0,26.24,1.3,EDGE,solid=True)
    for h,r in [(1.8,33.36),(23.63,30.33),(45.54,26.99)]:
        p.disc('Kraft band',0,h-1.7,0,r,3.4,'E3A361')
        p.disc('Paper joint',0,h+1.52,0,r,.36,EDGE)
        p.disc('Lip',0,h-1.92 if h>2 else 0,0,r,.46,LIP)
    windows(p,32.8,30.10,3.1,22.6,16,door=0)
    windows(p,29.52,26.46,24.5,44.65,16)
    for a,h in [(0,24),(-.8,3.1),(.77,5),(1.55,24),(pi,7),(pi,46),(-1.57,26),(-.17,45)]:
        p.radial('Tape join',a,34.18-.148*h,h,(5.7,5.1,.5),TAPE,-.154)
    # Separate blue volume, glass and real lip. The tube tapers to 17% of model height.
    p.taper('Flask glass',0,47,0,22.8,8.25,37,GLAZE,segments=16,fade=.76,solid=True)
    p.taper('Blue solution',0,47,0,21.99,14.06,20,'03ADC7',segments=14,fade=.07)
    p.disc('Surface',0,66.85,0,14.14,.37,'31DCE7')
    p.disc('Neck',0,83.79,0,8.28,14.26,GLAZE,solid=True,fade=.75)
    p.disc('Flare',0,97,0,9.69,2.1,RIM,solid=True,fade=.72)
    lip(p,99.15,9.92,1.68)
    for i in range(8):
        h=50+i*3.72
        p.radial('Graduation',.12,22.84-(h-47)*.392,h,
                 (5.83 if i%2 else 3.64,.48,.41),SHINE,-.375)
    for a in (-.77,1.15,2.82):
        p.radial('Highlight',a,15.74,65,(.73,35,.37),SHINE,-.378,fade=.24)
    for i in range(15):
        h=50+(13*i)%21
        a=i*2.4
        r=21.9-(h-47)*.392
        p.ball('Bubble',(r*sin(a),h,r*cos(a)),.62+.25*(i%3),'A8FBFF',fade=.29)


def microscope(m):
    p=Project(m,'Microscope',470,-470,180)
    ivory,cream,shadow='F6D4B2','FFE1BE','D9B18B'
    rubber,graphite,silver='352F2F','4B4140','BEAFA0'
    # Two skids and a rounded centre foot, with a separate plate under the illuminator.
    for s in (-1,1):
        for z in (-15.7,15.4):
            p.draw('Rubber foot',(s*19.3,2.89,z),(11,5.78,11.1),rubber,solid=True)
        p.draw('Rail',(s*17.25,7.35,0),(13.14,7.2,41.2),ivory,solid=True)
        p.draw('Rail shoulder',(s*17.25,10.46,1),(13.15,3,30),ivory,pitch(.076))
        p.draw('Front trim',(s*17.25,9.54,18),(13.15,2.3,5.87),ivory,pitch(.22))
    p.draw('Stand',(0,7.21,-7),(34,10.25,26),ivory,solid=True)
    p.disc('Round toe',0,2.16,7.7,13.98,11.5,ivory,solid=True)
    p.draw('Stand trim',(0,6.98,21.67),(7.38,3.94,.28),cream)
    # Spine sampled in the side view. Centreline bows toward the back, then curves forward.
    spine=[(9,-11,17.7,18),(16,-13,17,14),(31,-16.13,15,7.7),
           (43,-15.9,14.6,6.7),(53,-13.97,14.25,7.8),(62,-10.25,13.85,8.7),
           (69,-5.9,13.5,8.6),(72,-2.2,13.11,8.25)]
    for (y,z,w,d),(ny,nz,nw,nd) in zip(spine,spine[1:]):
        a=atan2(nz-z,ny-y)
        p.draw('Bowed arm',(0,(y+ny)/2,(z+nz)/2),((w+nw)/2,hypot(ny-y,nz-z)+1.82,(d+nd)/2),
               ivory,pitch(a),solid=True)
    p.draw('Heel',(0,13.6,-19.82),(17.52,6.55,1.48),cream)
    p.draw('Serial plate',(0,52.82,-17.98),(7.5,4.5,.58),cream,pitch(.28))
    p.draw('Carrier',(0,23.37,-10.86),(22.07,22.22,10.33),ivory,solid=True)
    p.bar('Focusing shaft',(-21,27.3,-7.04),(21,27.3,-7.04),6.76,BLACK,round=True)
    for s in (-1,1):
        for off,thick,r,c in [(17.5,2,6.04,graphite),(19.5,4.88,7.17,rubber),
                              (24.38,1.13,6.59,graphite),(25.49,.39,4.58,rubber)]:
            p.bar('Focus dial',(off*s,27.3,-7.04),((off+thick)*s,27.3,-7.04),2*r,c,round=True,solid=True)
        for i in range(16):
            rot=pitch(i*tau/16)
            p.draw('Knurl',V((22*s,27.3,-7.04))+rot@V((0,7.17,0)),(4.26,.43,1.21),graphite,rot)
    # Illuminator stack is centred under a genuine round opening through the black stage.
    for y,r,h,c in [(13.62,10.23,3.87,rubber),(17.49,6.82,3.04,graphite),
                    (20.53,3.27,5.15,rubber),(25.67,4.68,4.53,BLACK),(30.2,2.67,.42,GLAZE)]:
        p.disc('Illuminator',0,y,7.4,r,h,c)
    incline=pitch(.146)
    pivot=V((0,32.31,7.07))
    for s in (-1,1):
        p.draw('Stage',pivot+incline@V((s*11.55,0,0)),(14,4.68,27.17),rubber,incline,solid=True)
        p.draw('Stage',pivot+incline@V((0,0,s*9.05)),(9.13,4.68,9.07),rubber,incline,solid=True)
        p.draw('Spring clip',pivot+incline@V((s*12.68,2.83,-2.46)),(2.65,.87,18.8),STEEL,
               incline@pitch(.046),metal=True)
        p.disc('Clip rivet',s*12.68,36.11,-2.15,2.04,1.84,silver,metal=True)
    for i in range(12):
        a=incline@yaw(i*pi/6)
        p.draw('Aperture',pivot+a@V((0,0,4.69)),(3.11,4.66,3.29),rubber,a)
    # Objective turret, with the coloured bands and recessed glass at the end of each lens.
    def stack(anchor,axis,rows):
        pt=V(anchor)
        direction=V(axis)/np.linalg.norm(axis)
        for name,h,r,c in rows:
            e=pt+direction*h
            p.bar(name,pt,e,2*r,c,round=True,metal=c in (STEEL,silver),solid=h>4)
            pt=e
    stack((0,59.33,3.55),(0,-1,.315),[
        ('Turret',3.21,11.34,graphite),('Retainer',1.39,11.6,STEEL)])
    for s in (-1,1):
        stack((4.18*s,56.5,4.49),(.237*s,-1,.32),[
            ('Mount',2.81,4.13,silver),('Objective',5.4,3.74,STEEL),('Gold band',.91,3.89,'E9AD3B'),
            ('Objective',4.22,3.54,STEEL),('Bezel',.69,3.55,silver),('Glass',.2,2.51,'283549')])
    for i in range(24):
        rot=pitch(-.305)@yaw(i*tau/24)
        p.draw('Turret groove',V((0,57.8,4.03))+rot@V((0,0,11.34)),(.85,2.81,.36),rubber,rot)
    p.draw('Head block',(0,63.27,.74),(15.41,12.81,11.7),ivory,solid=True)
    p.disc('Pivot',0,69.37,1,9,3.13,graphite,solid=True)
    stack((0,70.1,.27),(0,.824,.567),[
        ('Lower housing',2.6,8.36,shadow),('Inclined head',11.5,9.7,ivory),('Rim',.8,9.77,cream),
        ('Eyepiece mount',1.83,7.39,graphite),('Barrel',10.36,6.49,rubber),
        ('Eyecup',3.9,6.95,graphite),('Recess',.31,5.35,BLACK),('Lens',.19,3.5,'474254'),
        ('Reflection',.08,1.55,'8494AB')])


def graduates(m):
    # Orient the long axis along the desk depth. These three share one sightline down the aisle.
    p=Project(m,'Measuring cylinders',575,-470,192,pi/2)
    blue,pink,lime='0172D6','FA6E83','86DF36'
    tubes=[
        (-24.7,80.47,50.5,'0DD2B8','40BF14',LEMON,blue,21.9,-1,29.5,MINT),
        (0,100,71.7,'CB39DE','F32322','40C2F7',LEMON,21.2,1,57.6,FIRE),
        (24.7,57.95,31.7,'FF9511','0070E8',pink,lime,15.66,1,19.24,blue)]
    for x,H,level,dye,cap,ring,door,belt,s,fin,stripe in tubes:
        # The plinth has a bevelled, six-sided outline and a raised centre boss.
        for i in range(3):
            p.draw('Hex foot',(x,.88,0),(11.68,1.76,19.52),RIM,yaw(i*pi/3),solid=True,fade=.51)
        p.disc('Glass foot',x,1.57,0,8.57,1.34,GLAZE,solid=True,fade=.31)
        p.disc('Toe',x,2.9,0,7.91,1.22,RIM,fade=.36)
        p.disc('Glass',x,3.5,0,7.66,H-10.42,GLAZE,solid=True,fade=.79)
        p.disc('Dye',x,3.08,0,7.27,level-3.08,dye,fade=.035)
        p.disc('Meniscus',x,level-.29,0,7.48,.59,dye)
        for a in (-1.23,1.01):
            p.draw('Reflection',V((x,H/2-2,0))+yaw(a)@V((0,0,7.66)),
                   (.41,H-14,.17),SHINE,yaw(a),fade=.38)
        # Crimped metallic foil under the cap. The alternating angles catch broken highlights.
        for i in range(16):
            a=yaw(i*pi/8)
            slope=-.31-.082*(i%3)
            p.draw('Foil skirt',V((x,H-7.69,0))+a@V((0,0,9.17)),(4.08,5.38+.51*(i%2),.46),
                   ['CCD0D3','A8B6C4','EBE7DE','B3B3AC'][i%4],a@pitch(slope)@roll(.107*(-1)**i),metal=True)
        p.disc('Seal',x,H-5.72,0,8.5,.84,STEEL,metal=True)
        p.disc('Screw cap',x,H-5.05,0,8.24,5.05,cap,solid=True)
        for i in range(18):
            a=yaw(i*pi/9)
            p.draw('Rib',V((x,H-2.63,0))+a@V((0,0,8.18)),(.79,4.38,.69),cap,a)
        for a in (-.62,0,.62):
            axis=yaw(a)@V((0,0,1))
            mid=V((x,H-15.53,0))
            p.bar('Porthole ring',mid+axis*7.26,mid+axis*8.13,4.3,ring,round=True)
            p.bar('Porthole',mid+axis*8.11,mid+axis*8.35,2.93,INK,round=True)
        for i in range(int((H-30)/1.58)+1):
            h=H-19.33-i*1.58
            if abs(h-belt+2.05)<2.77:continue
            p.draw('Graduation',(x,h,7.73),(4.6 if i%5==0 else 2.28,.41,.26),INK)
        # Double diagonal stripe, bent around the tube, also continued behind the tower.
        for i in range(12):
            t=tau*i/12
            a=yaw(t)
            for off,c in [(0,TAPE),(-2.32,stripe)]:
                p.draw('Wrap',V((x,belt+off+2.65*sin(t),0))+a@V((0,0,7.59)),
                       (4.44,1.91,.42),c,a@roll(.317*cos(t)))
        # Kite fins and small joining feet. Each fin has a short flat bottom and a long rake.
        ax=np.column_stack((V((0,0,-s)),V((s,0,0)),V((0,-1,0))))
        p.draw('Card fin',(x+s*11.14,fin+7.94,0),(.97,8.08,15.88),TAPE,ax,kind=3,solid=True)
        for j in range(2):
            for k in (-1,1):
                p.draw('Fin stripe',(x+s*(10.24-.71*j),fin+4.83+3.42*j,.54*k),
                       (6.46-1.17*j,1.62,.2),stripe,roll(-s*.51))
        p.draw('Fin tape',(x+7.68*s,fin+8,0),(.79,3.99,4.26),LIP)
        trim=LEMON if x<0 else FIRE if x==0 else blue
        p.draw('Portal',(x,7.88,7.53),(8.05,8.9,3.02),trim)
        p.draw('Door',(x,7.15,9.13),(4.82,7.43,.75),door)
        p.ball('Knob',(x+1.63,6.67,9.64),.35,INK)
        for side in (-1,1):
            p.disc('Stud',x+side*1.69,12.34,7.66,.97,.86,trim)
        # Both rear blocks have four studs, plus a pair of clipped pipes running toward each other.
        for y,col in [(7.61,trim),(H-17.39,cap)]:
            p.draw('Tape',(x,y,-7.77),(10.21,2.87,.62),TAPE)
            p.draw('Brick',(x,y,-8.27),(5.65,5.67,2.24),col)
            for dx in (-1.39,1.39):
                for dy in (-1.42,1.42):
                    p.bar('Stud',(x+dx,y+dy,-9.3),(x+dx,y+dy,-10.29),1.85,col,round=True)
            direction=1 if y<10 else -1
            length=6.61 if y<10 else min(20,H*.234)
            for dx in (-1.26,1.26):
                p.bar('Pipe',(x+dx,y,-8.29),(x+dx,y+direction*length,-8.29),
                      1.08,LEMON if x==0 else blue,round=True)
            for d in ([.76] if y<10 else [.42,.92]):
                p.draw('Tie',(x,y+direction*length*d,-8.66),(4.02,1.67,1.19),TAPE)
    for x,h,c in [(-12.35,56.34,FIRE),(12.35,30.17,blue)]:
        p.bar('Paper bridge',(x-5.16,h,0),(x+5.16,h,0),2.07,TAPE,round=True,solid=True)
        for k in (-1,1):
            p.draw('Bridge anchor',(x+4.92*k,h,0),(2.08,4.26,4.11),LIP)
            for j in (-1,0,1):
                p.draw('Stripe',(x+2.81*j,h,.95*k),(1.1,2.04,.37),c,roll(-.51))


def north(m):
    for build in (beaker,rack,dishes,flask,microscope,graduates):
        build(m)
