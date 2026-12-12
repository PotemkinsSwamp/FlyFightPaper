"""Science Lab south projects. Source dimensions live in south-measurements.md.

Local +Z is the facade, Y is height above the tabletop. Tripo objects use 100
units from foot to aerial. The two town projects keep their measured kit units.
All finished geometry is native Roblox, with no external asset or Lua dependency.
"""
from math import pi, sin, cos, tau
import numpy as np
from parts import I, V, basis, yaw
from layout import MAGNET

CARD, TAPE, PAPER = 'E59C50','FFE19D','FFF3D9'
NAVY, BLACK, BLUE, AQUA = '132856','282333','1545B6','08CDD2'
GOLD, SCARLET, ORANGE, GREEN = 'FFCE18','E52F20','FA7715','37B345'
GLASS, SKY, SILVER = 'B5E4F2','80DEF5','C1CED3'


def turn(t):
    return V([[cos(t),-sin(t),0],[sin(t),cos(t),0],[0,0,1]])


def tilt(t):
    return V([[1,0,0],[0,cos(t),-sin(t)],[0,sin(t),cos(t)]])


class Project:
    """Scale the same part design for a bench or a cart without duplicating it."""
    def __init__(self,m,label,x,y,z,scale,heading):
        m.group(label)
        self.m,self.base,self.scale,self.rot=m,V((x,y,z)),scale,yaw(heading)

    def part(self,label,p,size,c,r=I,shape=1,solid=False,alpha=0):
        return self.m.part(label,self.base+self.scale*(self.rot@p),
                           np.maximum(V(size)*self.scale,.05),c,self.rot@r,
                           shape=shape,solid=solid,alpha=alpha)

    def tube(self,label,p,r,h,c,solid=False,alpha=0):
        return self.part(label,p,(h,r*2,r*2),c,basis([0,1,0]),2,solid,alpha)

    def ball(self,label,p,r,c,solid=False):
        return self.part(label,p,(2*r,)*3,c,I,0,solid)

    def rod(self,label,a,b,d,c,square=False,solid=False):
        v=V(b)-a
        self.part(label,(V(b)+a)*.5,(np.linalg.norm(v),d,d),c,basis(v),
                  1 if square else 2,solid)

    def face(self,label,p,w,h,d,c,r=I,round=False,alpha=0):
        if round:
            return self.part(label,p,(d,h,w),c,r@yaw(-pi/2),2,alpha=alpha)
        return self.part(label,p,(w,h,d),c,r,alpha=alpha)

    def ring(self,label,p,radius,d,c,n=12,r=I):
        points=[V(p)+r@V((cos(t)*radius,0,sin(t)*radius)) for t in np.arange(n)*tau/n]
        for a,b in zip(points,points[1:]+points[:1]):
            self.rod(label,a,b,d,c)

    def pane(self,p,w,h,border,r=I,cross=True,round=False):
        def layer(k,u,v,depth,c):
            self.face(k,V(p)+r@V([0,0,depth]),u,v,.6,c,r,round)
        layer('Frame',w,h,0,border)
        layer('Dark glass',w*.81,h*.81,.38,NAVY)
        if cross:
            self.face('Sash',V(p)+r[:,2]*.73,w*.81,h*.055,.23,PAPER,r)
            self.face('Sash',V(p)+r[:,2]*.73,w*.055,h*.81,.23,PAPER,r)

    def brick(self,p,w,h,d,c,studs=2,rows=1):
        self.part('Toy brick',p,(w,h,d),c)
        if not studs: return
        dia=min(w/studs,d/rows)*.61
        for i in range(studs):
            for j in range(rows):
                off=((i+.5)/studs-.5)*w,h/2+dia*.14,((j+.5)/rows-.5)*d
                self.tube('Stud',V(p)+off,dia/2,dia*.33,c)

    def triangle(self,label,p0,p1,p2,c,thickness=.2,solid=False,alpha=0):
        # Two complementary right wedges form an arbitrary planar triangle.
        pts=list(map(lambda q:V(q,dtype=float),(p0,p1,p2)))
        k=max(range(3),key=lambda i:np.linalg.norm(pts[i-1]-pts[i-2]))
        a,b,d=pts[k],pts[k-1],pts[k-2]
        back=(d-b)/np.linalg.norm(d-b)
        foot=b+back*((a-b)@back)
        h=np.linalg.norm(a-foot)
        if h<.01: return
        up=(a-foot)/h
        for point in (b,d):
            length=np.linalg.norm(point-foot)
            if length<.01: continue
            z=(foot-point)/length
            rot=np.column_stack([np.cross(up,z),up,z])
            w=self.part(label,(a+point)/2,(thickness,h,length),c,rot,solid=solid,alpha=alpha)
            w.set('class','WedgePart')
            props=w.find('Properties')
            props.remove(props.find("token[@name='shape']"))

    def door(self,x,y,z,s=1):
        self.face('Door',(x,y+s*4,z),6*s,8*s,.7*s,NAVY)
        for side in (-1,1):
            for j in range(2):
                self.part('Brick jamb',(x+side*4*s,y+(2+4*j)*s,z),(2.6*s,4*s,2.2*s),
                          SCARLET if j else BLUE)
        self.brick((x,y+8.7*s,z),11*s,2.4*s,2.5*s,GOLD,3)
        self.brick((x,y+.8*s,z+1.1*s),6.4*s,1.7*s,3.2*s,GOLD,2)

    def panel(self,p,w,h,trim,bolts,vent=False):
        x,y,z=p
        self.face('Service panel',p,w,h,1.2,trim)
        self.face('Plate',(x,y,z-.68),w*.83,h*.84,.42,NAVY)
        if vent:
            for i in (-1,0,1):
                self.face('Vent slit',(x,y+i*h*.22,z-1),w*.72,.7,.4,PAPER)
        else:
            for dx in (-1,1):
                for dy in (-1,1):
                    self.ball('Panel rivet',(x+dx*w*.33,y+dy*h*.33,z-1),w*.054,bolts)


def magnet(m,x=MAGNET[0],z=MAGNET[1],h=176,y=108,heading=0):
    p=Project(m,'S1 Horseshoe magnet',x,y,z,h/176,heading)
    # The square pole faces retain the full 72-stud clear central opening.
    for s in (-1,1):
        p.part('Bare pole',(s*52,12,0),(32,24,40),SILVER,solid=True)
        p.part('Red arm',(s*52,70,0),(32,92,40),SCARLET,solid=True)
        p.part('Enamel glint',(s*62,68,20.2),(2,85,.5),'FA644F')
    for i in range(12):
        a,b=i*pi/12,(i+1)*pi/12
        def end(t,r):
            return (cos(t)*r,116+sin(t)*(r-8),0)
        p.triangle('Magnet bend',end(a,36),end(b,36),end(a,68),SCARLET,40,True)
        p.triangle('Magnet bend',end(b,68),end(b,36),end(a,68),SCARLET,40,True)


def battery(m,x=-420,z=470,h=180,y=108,heading=0):
    p=Project(m,'S2 Power tower',x,y,z,h/100,heading)
    p.tube('Copper cells',(0,40.5,-.5),9.25,77.8,'EF771B',True)
    for a,d in [(2.4,3.4),(26.8,2.6),(60.9,2.6),(76.9,3.4)]:
        p.tube('Black ends',(0,a,-.5),9.37,d,BLACK)
    p.tube('Foil',(0,44.1,-.5),9.8,4.5,SILVER)
    for k in range(12):
        t=k*tau/12
        p.face('Foil crease',(9.78*sin(t),44,-.5+9.78*cos(t)),.65,4.1,.18,
               ('E8E6DD','9D9EAB')[k%2],yaw(t)@turn(.24 if k%2 else -.26))
    for a,c in [(17.8,'F66077'),(35.4,GOLD),(53.2,GREEN),(69.3,SCARLET)]:
        p.pane((0,a,8.88),9.8,9.8,c,round=True)
    for a in (26.8,60.9):
        p.face('Masking tape',(0,a,9.01),6.6,3.7,.28,TAPE)
    p.brick((0,1.1,9.4),13.4,2.2,5.5,GREEN,4)
    p.face('Red door',(0,6.3,9.38),5.8,8.6,1.3,SCARLET)
    p.ball('Knob',(1.55,5.9,10.1),.75,GOLD)
    for s in (-1,1):
        p.part('Door jamb',(s*4.1,6.3,9.35),(2.2,8.6,3.2),BLUE)
    p.brick((0,11.6,9.35),11,2.3,3.3,GOLD,4)
    p.panel((0,12,-10.1),11,14,'FC6278',SILVER)
    p.panel((0,35,-10.1),9,8,GOLD,GOLD,True)
    p.panel((0,69,-10.1),11,7.9,SCARLET,SILVER)
    for s in (-1,1):
        p.ball('Socket',(4*s,56,-10),1,SILVER)
        p.rod('Jumper',(4*s,56,-10.7),(2.5*s,51,-11.5),.9,GREEN)
    p.face('Tape',(0,51,-11.2),6,3,.75,TAPE)
    p.tube('Terminal',(0,79.1,-.5),2.8,3.2,SILVER)
    points=[(0,80.6,-.5),(-.8,83.3,-.5),(4.6,90.6,-.5),(-4.9,90.6,-.5),(1.4,98.6,-.5)]
    for a,b in zip(points,points[1:]):
        p.rod('Lightning',a,b,2.8,GOLD)
    for a in points[1:]:
        p.ball('Lightning bend',a,1.4,GOLD)



def notebook(m,x=-340,z=470,h=180,y=108,heading=0):
    p=Project(m,'S3 Wirebound notebook',x,y,z,h/270,heading)
    p.part('Paper stack',(0,124.5,0),(141,249,125),'FFF8E8',solid=True)
    for i in range(36):
        # A shallow band shows the ruling continuing round all four edges.
        p.part('Ruling',(0,15+6.52*i,0),(141.22,.76,125.25),'A3C1E3')
    for r in [I,yaw(pi)]:
        p.face('Margin',r@(-49,125,62.8),.92,246,.46,'DA7479',r)
        for u in (-23,10,43):
            for v in (87,148,209):
                p.pane(r@(u,v,63),29,38,TAPE,r,False)
        for u in (-29,45):
            p.pane(r@(u,40,63),25,32,TAPE,r,False)
    for r in [yaw(pi/2),yaw(-pi/2)]:
        for u in (-25,25):
            for v in (148,209):
                p.pane(r@(u,v,71),25,37,TAPE,r,False)
    for i in range(10):
        cy=55+20*i
        # A partial coil with its ends buried in the page, never a solid disc.
        p.face('Punch',(-58,cy,63),10,10,1,BLACK,round=True)
        a=(-58,cy,62.5)
        for t in np.arange(1,8)*pi/7:
            b=(-70+12*cos(t),cy-2*t/pi,62.5+12*sin(t))
            p.rod('Loop',a,b,4.6,'797A86')
            a=b
        p.rod('Loop',a,(-70,cy-2,51),4.6,'797A86')
    p.part('Chipboard lid',(0,253,0),(144,8,128),'AC6F36',solid=True)
    p.part('Kraft cover',(0,256.3,0),(144.5,1.55,128.5),CARD)
    for i in range(17):
        for s in (-1,1):
            p.rod('Fluting',(-68+8*i+s*4,250,64.2),(-68+8*i,256.2,64.2),1.3,TAPE,True)
    for i,(a,b) in enumerate([(-1,1),(1,1),(-1,-1),(1,-1)]):
        p.part('Brace',(a*64,231,b*63),(14,33,1.4),TAPE)
        p.part('Brace',(a*71,231,b*56),(1.8,33,14),TAPE)
        p.part('Corner brick',(a*64,10.5,b*57),(24,21,24),[SCARLET,BLUE,BLUE,GREEN][i])
        p.brick((a*59,262,b*53),24,10,18,[SCARLET,BLUE,GOLD,GREEN][i],2,2)
    p.face('Front door',(9,34,63.3),27,42,2,SCARLET)
    p.ball('Knob',(17,34,65.5),3,GOLD)
    for i,c in enumerate([BLUE,GOLD,SCARLET]):
        p.brick((9,3.7+i*7.4,72-2*i),44-5*i,7.4,21-4*i,c,3 if i==2 else 0)


# Single stroke symbols on the cardboard chemistry set. (0,0) is bottom left.
_LETTER = {
    'H':'0009 8980 0585', '1':'174940 1070', '2':'07296987860080',
    '6':'7969290702206082846604','8':'256585876929070525 250402206082846525',
    'C':'8769290702206082','O':'296987826020020729','N':'00098089',
    'a':'1626668580 833302106081','F':'000989 0575','e':'03838466260402206081',
}


def label(p,x,y,z,text,size,c):
    start=x-(len(text)-.2)*size/2
    for n,key in enumerate(text):
        height=size*(1.13 if key.islower() else 1)
        for path in _LETTER[key].split():
            prev=None
            for a,b in zip(path[::2],path[1::2]):
                pos=(start+n*size+int(a)*size*.085,y+int(b)*height*.1,z)
                if prev is not None:
                    p.rod('Ink',prev,pos,size*.154,c,True)
                prev=pos


def elements(m,x=320,z=470,h=200,y=108,heading=0):
    p=Project(m,'S4 Element blocks',x,y,z,h/100,heading)
    for i,(u,v,w,hue,symbol,no) in enumerate([
          (-22,0,22,'2CC9B1','Na','11'),(0,0,22,'FF8633','Fe','26'),(22,0,22,'ACD86E','O','8'),
          (-12.3,29,24.6,'FFD02C','C','6'),(12.3,29,24.6,'63BFE9','He','2'),(0,53,25.8,'E9392B','H','1')]):
        height=29 if v==0 else 24
        p.part('Cardboard '+symbol,(u,v+height/2,0),(w-.16,height,25.4),hue,solid=True)
        top=v+height
        bottom=v+(10 if v==0 else 7.5)
        for sign in (-1,1):
            p.face('Border',(u+sign*(w/2-1.65),(top+bottom-1.5)/2,12.8),.25,top-bottom-1.5,.25,NAVY)
        for line_y in (top-1.5,bottom):
            p.face('Border',(u,line_y,12.8),w-3.25,.25,.25,NAVY)
        label(p,u+.58,bottom+1.95,12.92,symbol,8.45,NAVY)
        label(p,u-w/2+(6.5 if u<0 else 4.7),top-5.68,12.9,no,3.1,NAVY)
        if symbol=='Fe':
            p.face('Entry',(u,2.8,12.86),8.8,5.6,.8,NAVY)
            for a in (-1,1):
                for j in range(3):
                    p.part('Entry bricks',(5.88*a,1+2*j,13.5),(3.6,2,3.2),GOLD if j!=1 else BLUE)
            p.brick((0,7,13.6),11,2.1,3.35,SCARLET,4)
        else:
            for a in (-1,0,1):
                p.pane((u+a*6.2,v+(5.5 if v==0 else 3.88),12.89),5.75,5,GOLD,cross=False)
        # Tape spans the box seam and folds over the lid.
        sign=-1 if u<0 else 1
        for a in (-1,1):
            p.face('Tape',(u+sign*(w*.5-3),top-2.9,a*13.05),7.4,2.8,.46,TAPE,turn(-sign*pi/4))
        p.face('Lid flap',(u,top-2.35,-12.88),w-2.4,4,.55,hue)
        p.face('Tab',(u,top-5,-13.13),4.85,2.7,.48,hue)
        if symbol!='Fe':
            p.panel((u-4.85,v+9,-13.1),7.4,6.8,'144D75',GOLD)
            for j in range(2+i%3):
                p.face('Vent',(u+5.2,v+5.75+j*2.2,-13.14),7.5,.84,1.02,TAPE)
            if v<53:
                for j in range(3):
                    p.face('Port',(u-8+2.65*j,v+2,-12.92),1.25,1.35,.7,NAVY)
    p.tube('Cap',(0,79.4,0),9.45,4.8,'E8A111')
    for j in range(20):
        t=j*tau/20
        p.part('Crimp',yaw(t)@(0,79.27,9.4),(1.35,4.5,1.2),GOLD,yaw(t)@tilt(-.18))
    p.tube('Aerial',(0,90,0),1.05,17,'8F2195')
    for v,c in [(86.4,BLUE),(91.6,SCARLET)]:
        p.ring('Orbit',(0,v,0),6.4,1.36,c)
    p.ball('Finial',(0,97.88,0),2.12,GOLD)



def funnel(m,x=460,z=470,h=220,y=108,heading=0):
    p=Project(m,'S5 Rainbow funnel',x,y,z,h/100,heading)
    p.tube('Clay base',(0,3,0),15.5,6,'EC3266',True)
    for i in range(13):
        a=i*tau/13
        p.ball('Pink clay',(13*sin(a),3.6,12*cos(a)),3.59,'F53275')
    for s,col in [(-1,'1373DF'),(1,'61BA1C')]:
        p.ball('Clay mound',(s*7.1,8.5,-.6),8.45,col)
        p.ball('Clay mound',(s*8.75,7,4),6.9,col)
    p.ball('Yellow clay',(0,10.9,0),9.1,GOLD)
    p.ball('Yellow clay',(0,9,6),6.85,GOLD)
    p.part('Door',(0,4.2,15.8),(5.5,8.4,2.5),NAVY)
    for s in (-1,1):
        p.part('Jamb',(s*4.25,4.2,15.7),(3.6,8.4,3),GOLD)
    p.brick((0,9.2,15.8),9.6,2.55,3.3,SCARLET)
    p.tube('Spout',(0,31,0),3.06,26.7,ORANGE,True)
    # The funnel flares 22.6 units in 32. Unlike a stack of discs it is hollow.
    def wall(t,v,offset=0):
        d=3+(v-44)*.707+offset
        return V((sin(t)*d,v,cos(t)*d))
    for j in range(16):
        a,b=j*tau/16,(j+1)*tau/16
        def strip(name,v1,v2,width,depth,color,level=0,body=False):
            aa,ab=wall(a,v1,level),wall(b,v2,level)
            ba,bb=wall(a,v1+width,level),wall(b,v2+width,level)
            p.triangle(name,aa,ab,ba,color,depth,body)
            p.triangle(name,ba,bb,ab,color,depth,body)
        strip('Funnel',44,44,32.4,1.4,'FF6718',body=True)
        for v,c in [(51,BLUE),(59,GOLD),(69,SCARLET)]:
            strip('Stripe',v+3.3*sin(a),v+3.3*sin(b),2.45,.43,c,.98)
        p.part('Rolled rim',yaw((a+b)*.5)@(0,77.9,25.38),(11,4.1,4.5),'FF7314',yaw((a+b)*.5))
    for t in (-.38,.38):
        p.pane(wall(t,65,1.34),8.4,8.4,GOLD,yaw(t)@tilt(.615))
    mat=yaw(pi)@tilt(.615)
    rear=wall(pi,66.1,1.35)
    p.pane(rear,11.8,9.8,GOLD,mat,False)
    for i in (-1,0,1):
        p.face('Slat',rear+mat@(0,i*2.34,.81),8.75,.82,.42,'527AC2',mat)
    p.tube('Screw',(0,69.5,0),1.54,50,'7129AF')
    for v in np.arange(78,94,1.54):
        p.tube('Thread',(0,v,0),1.92,.72,'9634CA')
    p.tube('Soda cap',(0,97,0),5.87,6,'168AFF',True)
    for j in range(18):
        r=yaw(j*tau/18)
        p.part('Grip',r@(0,97,5.9),(.6,5,.55),'0870D3',r)


def pencilcup(m,x=580,z=470,h=192,y=108,heading=0):
    p=Project(m,'S6 Pencil cup',x,y,z,h/185,heading)
    p.part('Carton',(0,46,0),(100,92,91),CARD,solid=True)
    p.part('Dark interior',(0,92,0),(96,1,87),'805024')
    for i in range(4):
        r=yaw(i*pi/2)
        d,w=(45.5,100) if i%2==0 else (50,91)
        p.part('Card wall',r@(0,101.5,d-2.5),(w if i%2==0 else w-10,19,5),CARD,r,solid=True)
        p.part('Paper edge',r@(0,111,d-2.5),(w if i%2==0 else w-10,.55,5),TAPE,r)
        for side in (-1,1):
            for v in (7,104):
                p.face('Tape',r@(side*(w/2-4.7),v,d+.3),10,14,.82,'FFD99D',r)
        for u in (-28,0,28):
            for v in (27,65,87):
                p.pane(r@(u,v,d+.35),18,16.75,PAPER,r,False)
        for k,color in enumerate([SCARLET,GOLD,'008F4C',ORANGE,BLUE]):
            step=(w+2)/5
            u=(k-2)*step
            p.part('Brick girdle',r@(u,48,d+1.5),(step-.28,12,4),color,r)
            for t in (-4.5,4.5):
                p.face('Stud',r@(u+t,48,d+4),5.7,5.7,2.5,color,r,True)
    p.brick((0,2.9,49),19,5.8,9,BLUE)
    p.face('Door',(0,11.2,46.3),15,13,2.2,'AC6B34')
    p.ball('Knob',(4,11.2,48),2.65,GOLD)
    for a,b,top,color in [(-4.5,-25,185,SCARLET),(19,-23,178,ORANGE),
                          (-25,-3,156,BLUE),(-1,-3,156,GOLD),(23,-2,152,GREEN)]:
        length=top-26-92
        for j in range(3):
            p.part('Painted pencil',(a,92+length*.5,b),(10.4,length,18),color,yaw(pi*j/3),solid=j==0)
        for j in range(6):
            start=V((a,top-26,b))
            tip=V((a,top,b))
            u=start+yaw((j+.5)*pi/3)@(0,0,10.39)
            v=start+yaw((j+1.5)*pi/3)@(0,0,10.39)
            p.triangle('Cedar',u,v,tip,'FFD19B',.34)
            p.triangle('Graphite',tip+(u-tip)*.34,tip+(v-tip)*.34,tip,BLACK,.91)



def shell(p,v0,r0,v1,r1,opacity,n=12,ratio=1,offset=0):
    # Four native wedges per panel leave the glass continuous and transparent.
    for i in range(n):
        scale=np.diag([1,1,ratio])
        a,b=scale@yaw(tau*i/n),scale@yaw(tau*(i+1)/n)
        low,high=(0,v0,r0),(0,v1,r1)
        d=V((0,0,offset))
        p.triangle('Glass',d+a@low,d+b@low,d+a@high,GLASS,.46,True,1-opacity)
        p.triangle('Glass',d+b@high,d+b@low,d+a@high,GLASS,.46,True,1-opacity)


def hut(m,x=-255,z=-150,h=90,y=108,heading=0):
    p=Project(m,'V1 Star beaker',x,y,z,h/100,heading)
    for t,c,dist in [(-pi/2,SCARLET,34),(0,BLUE,31),(pi/2,GREEN,34),(pi,BLUE,31)]:
        r=yaw(t)
        p.tube('Foot',r@(0,1.5,dist),5.45,3,GOLD)
        for i in range(7):
            p.tube('Pipe cleaner',r@(0,4+i*2,dist-.42*i),3.25,2.22,c)
            p.tube('Thread',r@(0,4.7+i*2,dist-.42*i),3.69,.83,c)
    p.tube('Coaster',(0,22.4,0),44.1,11.2,'04A9A9',True)
    p.tube('Ribbon',(0,22.8,0),44.5,3.5,'FF971B')
    p.tube('Glass foot',(0,29.43,0),41,3.1,'D3F5F8',alpha=.25)
    shell(p,30,37.6,95,32.6,.47,16,.695)
    shell(p,95,32.6,99,27.5,.52,16,.695)
    for i in range(16):
        def oval(v,r,j):
            return (r*sin(tau*j/16),v,r*.695*cos(tau*j/16))
        p.triangle('Beaker crown',(0,99.3,0),oval(99.3,27.5,i),oval(99.3,27.5,i+1),GLASS,1.4,True,.38)
        p.rod('Lip',oval(32,37.7,i),oval(32,37.7,i+1),1.4,PAPER)
    for sign in (-1,1):
        r=yaw(sign*.73)
        p.pane((sign*23,54,19.95),15,18,AQUA,yaw(sign*.52)@tilt(-.054))
        for i in range(3):
            p.part('Brick jamb',(9*sign,32+7.3*i,28),(5.8,7.3,9),SCARLET)
    p.face('Door',(0,40,26),13.2,22,3.2,'3B6578')
    p.brick((0,54.4,28),24,7.2,10,SCARLET,3)
    p.brick((0,33.44,33.4),16.8,5.3,14.5,GOLD)
    for v in [54,69,82]:
        r=yaw(-1.21 if v==54 else -.94)
        p.face('Measure',(r@(0,v,37.7-.074*(v-30)))*(1,1,.695),10,1.85,1.28,PAPER,r)
    for j in range(5):
        a,b=(j-.5)*tau/5,j*tau/5
        pt=lambda t,r: V((0,81,23.7))+tilt(-.08)@(sin(t)*r,cos(t)*r,0)
        p.triangle('Gold star',pt(a,6),pt(a+tau/5,6),pt(b,13.5),GOLD,1.9)
    p.face('Star centre',(0,81,23.7),11.1,11.1,1.8,GOLD,tilt(-.08),True)
    p.panel((0,49,-25.4),37,21,AQUA,SCARLET,True)
    for i in (-1,1):
        for j in (-1,1):
            p.ball('Indicator',(22*i,51+j*4,-20),2.61,GOLD if i*j>0 else SCARLET)
    p.face('Planet',(0,79,-24.05),19,19,2.5,ORANGE,tilt(.071),True)
    for j in range(14):
        def orbit(t):
            return V((0,79,-24.05))+turn(-.32)@(14.5*cos(t),3.95*sin(t),2.5*sin(t))
        p.rod('Saturn ring',orbit(j*tau/14),orbit((j+1)*tau/14),2.8,GOLD)


def sprout(p,point,length,leaf='6FB928'):
    origin=V(point)
    p.rod('Shoot',origin,origin+(0,length,0),.145*length,'548E25')
    for s in (-1,1):
        a=origin+(0,length*(.49+.11*s),0)
        b=a+(length*s*.35,length*.3,.1*length)
        p.rod('Leaf',a,b,.32*length,leaf)
        p.ball('Leaf end',b,.16*length,leaf)


def petri(m,x=255,z=-150,h=98,y=108,heading=0):
    p=Project(m,'V2 Cress laboratory',x,y,z,h/100,heading)
    for i,(v,top) in enumerate(zip((0,12,20,27,35,42,50,57,65),(12,20,27,35,42,50,57,65,66))):
        p.tube('Petri dish',(0,(v+top)*.5,0),17.4,top-v,GLASS,True,.82 if i%2 else .62)
        p.tube('Rim',(0,v+.48,0),17.94,.96,'86CEDD')
        if i%2 or i==8:
            p.tube('Seedbed',(0,v+1.2,0),16.4,.55,'758D25')
            for j in range(10):
                r=yaw((j+.5)*tau/10)
                sprout(p,r@(0,v+1.3,7.1 if i==8 else 14.2),(4.2,5.1,4.7)[j%3]*(1.98 if i==8 else 1),
                       'ACD723' if j%2 else '69BA21')
            if i==8: break
            c=AQUA if i in [1,5] else ORANGE
            p.face('Frame',(0,v+4.31,17.6),11,6.5,.85,c)
            for s in (-1,1):
                p.face('Window',(s*2.5,v+4.31,18.08),4.25,4.18,.25,NAVY)
            p.panel((0,v+4.3,-17.6),9,6,c,GOLD,True)
    for t,v in [(1,6),(-1,23),(.83,64)]:
        r=yaw(t)
        p.face('Tape',r@(0,v,17.81),6.4,2.7,.65,TAPE,r@turn(.42))
    p.face('Door',(0,4.7,17.5),7,9.2,.94,GOLD)
    for s in (-1,1):
        p.part('Post',(s*4.55,4.4,17.2),(2.28,8.8,2),AQUA)
    p.ball('Knob',(2,4.5,18.3),.85,ORANGE)
    p.brick((0,9.9,17.25),11.2,2.45,3.9,SCARLET,4)
    p.brick((0,.9,19.4),7.2,1.8,4.3,GOLD,2)
    p.panel((0,4.5,-17.6),10,7,GOLD,GOLD,True)
    shell(p,66,15.5,87,8.4,.18)
    p.tube('Dome cap',(0,87,0),8.5,1.5,GLASS,True,.31)
    p.tube('Mast',(0,93,0),.89,14,AQUA)
    for i in range(5):
        p.tube('Stripe',(0,89+i*2.3,0),.94,1.22,PAPER)
    for i,c in enumerate([SCARLET,GOLD,AQUA,SCARLET]):
        p.triangle('Pennant',(i*2.8,99.8-i,0),(i*2.8,91.8+i,0),(11.2,95.8,0),c,.47+.11*i)



def cork(p,v,u,z,r,h):
    p.tube('Stopper',(u,v+h*.36,z),r*.92,h*.72,'BE7839')
    p.tube('Stopper top',(u,v+h*.77,z),r,h*.46,'D68D43')
    for i in range(7):
        a=i*tau/7
        p.face('Pore',(u+sin(a)*r,v+h*(.67+.1*sin(i*5)),z+cos(a)*r),
               .13*r,.12*h,.12,'975B2F',yaw(a)@turn(i),True)


def fin(p,a,b,c,d):
    a,b,c,d=map(V,(a,b,c,d))
    for f0,f1,col in [(0,.19,PAPER),(.19,.38,BLUE),(.38,.49,PAPER),(.49,.69,SCARLET),(.69,1,PAPER)]:
        u,v=a+(d-a)*f0,b+(c-b)*f0
        w,q=a+(d-a)*f1,b+(c-b)*f1
        p.triangle('Paper fin',u,v,w,col,.57)
        p.triangle('Paper fin',w,v,q,col,.57)


def trio(m,x=-255,z=150,h=140,y=108,heading=0):
    p=Project(m,'V3 Test tube rocket',x,y,z,h/100,heading)
    p.tube('Clay',(0,3,-6),15.8,6,'AB42A1',True)
    for j in range(12):
        t=j*tau/12
        p.ball('Clay',(16.4*sin(t),3.8,-6+11*cos(t)),3.76,'BD4AA7')
    for u,r,top,col,frames in [(-15.5,7.05,75,'E82518',(SKY,PAPER)),
                               (0,8.14,92.7,'017DDC',(GOLD,GOLD)),(15.5,7.05,64,GOLD,(SCARLET,SCARLET))]:
        p.ball('Rounded base',(u,13,-6),r,col,True)
        p.tube('Solution',(u,(top+2)*.5,-6),r,top-24,col,True)
        p.tube('Glass',(u,top-5.55,-6),r,11.1,GLASS,True,.82)
        p.tube('Rolled mouth',(u,top,-6),r+.74,1.64,PAPER,alpha=.32)
        p.tube('Meniscus',(u,top-11.6,-6),r+.09,1.08,col)
        for s in (-1,1):
            p.face('Light catch',(u+s*r*.81,top-5.9,-6+.588*r),.39,8.9,.32,PAPER)
        cork(p,top+.1,u,-6,r*.92,99.9-top if not u else 6.74)
        for j,v in enumerate((55,72) if u==0 else ((32.5,53.7) if u<0 else (31.6,46.8))):
            p.pane((u,v,r-5.7),r*1.26,r*1.26,frames[j],round=False)
            p.panel((u,v,-6-r),r*1.24,r*1.22,frames[j],GOLD)
    for v in (41.25,42.65):
        for s in (-1,1):
            p.rod('Rubber band',(-15.5,v,-6+s*8.15),(15.5,v,-6+s*8.15),1.7,'EE9B38')
            for i in range(6):
                def around(j):
                    return (s*(15.5+8.15*sin(j*pi/6)),v,-6+8.15*cos(j*pi/6))
                p.rod('Band loop',around(i),around(i+1),1.7,'EE9B38')
    p.face('Tape',(0,42,3.34),18,5.85,.66,TAPE,turn(.07))
    for u,c in [(-5,SCARLET),(0,GOLD),(5,AQUA)]:
        p.triangle('Bunting',(u-2.45,35,2.44),(u+2.45,35,2.44),(u,29+.28*abs(u),2.44),c,.53)
    p.rod('String',(-8,36.5,2.45),(0,34.84,2.45),.45,PAPER)
    p.rod('String',(8,36.5,2.45),(0,34.84,2.45),.45,PAPER)
    # The miniature brick portals stand proud on both sides of the glass.
    for side in [1,-1]:
        p.part('Portico',(0,17,-6+10.3*side),(11,14,6),BLUE)
        p.rot=p.rot@yaw(pi if side<0 else 0)
        p.door(0,10,13.5-6*side,1.31)
        p.rot=p.rot@yaw(pi if side<0 else 0)
    for s in (-1,1):
        fin(p,(21*s,10,-6),(34*s,6,-6),(30*s,19,-6),(21*s,28,-6))
        p.face('Tape',(21.5*s,19,-5.7),8,7,.56,TAPE,yaw(s*pi/2))
        fin(p,(0,2.2,23.7),(s*7.5,.28,19.84),(s*6.4,12.7,10.3),(0,15,10.3))
        p.rod('Crease',(0,15,10.3),(6.4*s,11,9),.51,PAPER)



def jar(m,x=255,z=150,h=98,y=108,heading=0):
    p=Project(m,'V4 Cork garden',x,y,z,h/100,heading)
    for i in range(18):
        def base(t):
            return V((39.6*sin(t),4.9,33.8*cos(t)))
        p.triangle('Foot',(0,4.9,0),base(i*tau/18),base((i+1)*tau/18),'FFDFB3',9.8,True)
    for i in range(18):
        r=yaw(i*tau/18)
        p.face('Stripe',(r@(0,5,39.47))*(1,1,.856),6.81,7.32,1.12,'287BD6',r@turn(-.5))
    profile=[(9.8,40),(23,43.5),(36,42),(47,37.1),(57,29),(65,16)]
    for (lo,a),(hi,b) in zip(profile,profile[1:]):
        shell(p,lo,a,hi,b,.31,16,.795)
    for v,r,c in [(46.6,37.5,SCARLET),(51.3,33.9,GOLD)]:
        for j in range(16):
            rot=yaw((j+.5)*tau/16)
            p.part('Ribbon',(rot@(0,v,r*.981))*(1,1,.795),(r*.391,3.11,1.29),c,rot@tilt(-.68))
    p.tube('Neck',(0,68,0),16.2,7.2,GLASS,True,.31)
    p.tube('Lip',(0,71.5,0),18.25,3.5,PAPER,alpha=.32)
    cork(p,72,0,0,15.5,12)
    p.tube('Aerial',(0,90,0),1.66,12,'7C2697')
    p.ball('Tip',(0,96.6,0),3.4,GOLD)
    for sign,color in [(-1,'1385C4'),(1,'FA4788')]:
        r=yaw(.76*sign)
        window=(r@(0,24.8,43.18))*(1,1,.795)
        r=yaw(.65*sign)
        p.pane(window,21,21,color,r)
        for a in (-1,1):
            for b in (-1,1):
                p.face('Tape',window+r@(a*9.4,b*9.4,.55),6,2.4,.47,TAPE,r@turn(-a*b*.75))
        p.part('Entry post',(14*sign,5,31),(8,10,9),BLUE)
        p.part('Entry post',(14*sign,15.2,31),(8,10.5,9),GOLD)
        p.triangle('Arch',(18*sign,20,31),(13.5*sign,28,31),(7*sign,20,31),SCARLET,9)
    p.part('Header',(0,24.65,31),(26,6.8,9),SCARLET)
    for a in (-8,8):
        p.tube('Stud',(a,28.9,31),2.72,2.38,SCARLET)
    p.face('Door',(0,11.43,34.95),20,22,2.32,'42687E')
    p.part('Stair',(0,1.85,37.8),(27,3.7,10.8),GOLD)
    p.part('Step',(0,5.47,35.87),(24,3.6,7.15),GOLD)
    p.tube('Pot',(0,32,31),5.73,8,GOLD)
    p.tube('Planter lip',(0,36.7,31),6.89,2.1,ORANGE)
    sprout(p,(0,37,31),15.6,'78BE28')
    p.rod('Leaf',(0,44.5,31),(0,53.7,31.7),5.2,'76BB23')
    p.ball('Leaf tip',(0,53.7,31.7),2.6,'76BB23')
    p.pane((0,26,-34.5),38,24,'24BCAD',yaw(pi))
    p.part('Sill',(0,13.5,-37.7),(34,3,10.3),GOLD)
    for s,c in [(-1,'C779DD'),(1,'FF54A2')]:
        r=np.diag([1,1,.795])@yaw(pi+s*.79)
        p.rod('Stem',r@(0,15.8,42),r@(0,25,43.8),.93,GREEN)
        for a in (-1,1):
            p.rod('Leaf',r@(0,17,42.5),r@(a*3,20,42.5),2.16,GREEN)
        for j in range(5):
            t=j*tau/5
            p.face('Petal',r@(3.4*cos(t),26+3.4*sin(t),43.36),4.68,4.68,1,c,yaw(pi+s*.65),True)
        p.face('Centre',r@(0,26,44.12),4.45,4.45,1.23,GOLD,yaw(pi+s*.65),True)
    p.ring('Twine',(0,66.4,0),16.8,1.26,TAPE,16)
    r=yaw(.77)@tilt(-.83)@turn(.42)
    tag=V((20.8,55.5,19.6))
    pt=lambda x,y,z=0:tag+r@(x,y,z)
    p.face('Tag',tag,13,21,1.21,TAPE,r)
    p.rod('String',(10,66.5,13),pt(0,8,1.2),1.09,TAPE)
    p.face('Eyelet',pt(0,8,.74),2.6,2.6,.56,'915331',r,True)
    p.face('Rocket',pt(0,0,.72),4.4,7.8,.43,SCARLET,r)
    p.triangle('Cone',pt(-2.21,3.8,.72),pt(2.21,3.8,.72),pt(0,6.1,.72),SCARLET,.45)
    p.face('Porthole',pt(0,1,1.1),2.7,2.7,.39,TAPE,r,True)
    for sign in (-1,1):
        p.triangle('Fin',pt(0,1,.75),pt(4*sign,-5.2,.75),pt(0,-3.3,.75),SCARLET,.49)
    p.triangle('Flame',pt(0,-8,.81),pt(-1.5,-5,.81),pt(1.5,-5,.81),SCARLET,.5)


def south(m):
    for model in (magnet,battery,notebook,elements,funnel,pencilcup):
        model(m)


def corners(m):
    for model in (hut,petri,trio,jar):
        model(m)
