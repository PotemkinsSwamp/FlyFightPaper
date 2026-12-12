"""Classroom display cases, hanging science mobiles and tabletop experiments."""
from math import pi, tau, cos, sin
from parts import V, yaw, item, prop, ET
from north import pitch, roll
from classroom import mount, DYES, CREAM, BLUE, TEAL, GOLD, DARK, RED, EDGE, MAPLE, STEEL
from layout import TABLE, CEILING
import numpy as np

MINT, WHITE, HONEY, PURPLE = '80DFB2','FFF9E5','F19730','8039A9'


def label(p,name,pt,width,height,text,back,ink):
    board=p.m.part(name,p.origin+p.axes@V(pt),(width,height,1.5),back,p.axes,solid=False)
    gui=item(board,'SurfaceGui','Printing')
    g=gui.find('Properties')
    prop(g,'token','Face',2)
    prop(g,'token','SizingMode',1)
    prop(g,'float','PixelsPerStud',min(4,110/height))
    prop(g,'float','LightInfluence',.12)
    field=item(gui,'TextLabel','Type').find('Properties')
    prop(field,'string','Text',text)
    prop(field,'token','Font',4)
    prop(field,'bool','TextScaled','true')
    prop(field,'float','BackgroundTransparency',1)
    prop(field,'Color3uint8','TextColor3',0xff000000+int(ink,16))
    for key,w,h in [('Position',.06,.12),('Size',.88,.76)]:
        node=ET.SubElement(field,'UDim2',name=key)
        for k,v in zip(('XS','XO','YS','YO'),(w,0,h,0)):
            ET.SubElement(node,k).text=str(v)


def room_sign(m):
    # Face over the donor's baked lettering. The new sign remains editable.
    p=mount(m,'Room sign',-1600,584,875,pi/2)
    p.draw('Frame',(0,0,31),(176,39,26),DARK)
    label(p,'Number plate',(0,0,44.5),169,34,'Room 14',CREAM,DARK)
    for s in (-1,1):p.ball('Screw',(s*78,0,45.2),2.4,'C69248')


def walls(m):
    # A ribbon of atomic symbols follows the window header, with warm and
    # cool paper cards separating chemical families. Keep the glazing clear.
    p=mount(m,'Elements',0,844,-1300,0)
    symbols='H He Li Be B C N O F Ne Na Mg Al Si P S Cl Ar'.split()
    for i,s in enumerate(symbols):
        x=(i-8.5)*161
        col=(TEAL,PURPLE,RED,BLUE,GOLD,TEAL,TEAL,TEAL,'84AD37',PURPLE,RED,BLUE,
             'CE6939',GOLD,TEAL,TEAL,'84AD37',PURPLE)[i]
        p.draw('Mount',(x,0,3),(137,131,6),DARK)
        p.draw('Border',(x,0,7),(131,125,3),CREAM)
        label(p,'Element',(x,-7,9),118,89,s,col,DARK if col==GOLD else WHITE)
        label(p,'Atomic number',(x-41,47,9),35,20,str(i+1),CREAM,DARK)
        p.ball('Pin',(x,49,11),4.1,RED)
    # Physical pin-and-thread diagrams stand away from felt backing.
    for i,(x,z,a,title,points) in enumerate([
        (-1599,-1142,pi/2,'Cassiopeia',[(-92,51),(-49,-19),(-6,16),(44,-41),(91,35)]),
        (-1599,1179,pi/2,'The Dipper',[(-86,55),(-57,51),(-27,27),(-8,-14),(12,-73),(74,-60),(84,2),(-8,-14)]),
        (1599,1122,-pi/2,'Orion',[(-55,67),(52,88),(13,8),(0,0),(-14,-8),(-62,-85),(60,-68),(13,8)]),
        (1599,-1122,-pi/2,'Leo',[(-91,-51),(-48,11),(9,5),(8,51),(40,88),(78,65),(48,46),(56,-42),(-91,-51)])]):
        p=mount(m,'Star board '+str(i),x,526,z,a)
        width=208 if i==1 else 234
        p.draw('Oak frame',(0,0,5),(width,339,10),EDGE)
        p.draw('Felt',(0,0,12),(width-16,322,5),'1D325A')
        label(p,'Name',(0,127,16),width-40,41,title,CREAM,DARK)
        for j,(u,v) in enumerate(points):
            if j:p.bar('Thread',(*points[j-1],19),(u,v,19),3.4,'84D1F9',round=True)
            p.ball('Brass pin',(u,v,19),6.3,GOLD)
            p.ball('Highlight',(u,v,24),3.1,WHITE)
        for j in range(18):
            p.ball('Star',((j*79)%176-88,(j*51)%235-136,15),1.1+j%3,'BED9FF')
    # Relief cases above the two banks of glass cabinets.
    for side in (-1,1):
        p=mount(m,'Collection '+str(side),side*900,516,1300,pi)
        p.draw('Box',(0,0,7),(513,233,14),EDGE)
        p.draw('Lining',(0,0,15),(500,220,4),'214259')
        label(p,'Header',(0,84,19),462,37,'Mineral collection' if side==1 else 'Pollinator collection',CREAM,DARK)
        for j in range(5):
            x=(j-2)*97
            p.draw('Card',(x,-21,19),(88,146,3),'FFF2CA')
            if side==1:
                for k in range(3):
                    r=roll((1-k)*.32)
                    start=V((x+(k-1)*11,-65,31))
                    h=(53,88,42)[k]
                    p.draw('Crystal',start+r@(0,h/2,0),(18,h,17),DYES[(j+k)%6],r@yaw(.46))
                    for s in (-1,1):
                        p.draw('Tip',start+r@(s*4.5,h+8,0),(16,17,9),DYES[(j+k)%6],r@yaw(-s*pi/2),3)
            else:
                for s in (-1,1):
                    for h in (0,1):
                        c=DYES[(j+h*2)%6]
                        p.draw('Specimen',(x+s*(20-4*h),-7-32*h,25),(5,36-h*6,36-h*6),c,yaw(pi/2),2)
                        p.draw('Spot',(x+s*23,-4-32*h,28),(2,15,15),DARK,yaw(pi/2),2)
                        p.ball('Eye spot',(x+s*23,-4-32*h,29),4,WHITE)
                    p.bar('Antenna',(x,-4,27),(x+s*10,20,27),2,DARK)
                p.bar('Body',(x,-48,29),(x,3,29),7,DARK,round=True)
                p.ball('Head',(x,4,29),5,DARK)
            p.draw('Specimen pin',(x,-82,22),(42,5,2),HONEY)
    # Mark the teaching wall with a long color spectrum on either side of the clock.
    p=mount(m,'Spectrum',-1600,840,0,pi/2)
    label(p,'Title',(0,0,6),426,84,'FLIGHT LAB',DARK,WHITE)
    for s in (-1,1):
        for j,c in enumerate([RED,HONEY,GOLD,'7BAF37',TEAL,BLUE,PURPLE]):
            p.draw('Band',(s*(301+155*j),0,4),(148,64,8),c)
            for k in (-1,1):p.ball('Tack',(s*(301+155*j)+k*63,0,9),4,CREAM)


def mobile(m,x,z,n):
    # Three crossing rings of coloured wire on a common pin.
    p=mount(m,'Atom mobile '+str(n),x,746+(n%2)*47,z,.27+n*.71)
    bottom=CEILING-p.origin[1]
    p.disc('Ceiling plate',0,bottom-5,0,12,5,STEEL)
    p.disc('Cord',0,0,0,1.25,bottom-3,DARK)
    for j in range(9):
        p.ball('Nucleus',(12*cos(2.4*j),j*4-16,12*sin(2.4*j)),15,[RED,BLUE,HONEY][j%3])
    for k,col in enumerate([TEAL,RED,BLUE]):
        r=roll(k*pi/3)@pitch(.39)
        def pos(a):
            return r@(114*cos(a),46*sin(a),0)
        for j in range(24):
            p.bar('Wire',pos(j*tau/24),pos((j+1)*tau/24),4.8,col,round=True)
        for j in range(2):
            u=pos(.44+n*.43+k*.7+j*pi)
            p.ball('Electron',u,12,GOLD)
            p.ball('Gleam',u+r@(2,4,8),4.5,CREAM)


def stars(m):
    # Hanging constellations trace the outside flight lanes, clear of the central plume.
    for i,(x,z,a) in enumerate([(-902,-896,.05),(686,-908,-.3),(-913,913,.27),(820,917,-.2)]):
        p=mount(m,'Sky mobile '+str(i),x,CEILING,z,a)
        def point(j):
            return V(((j-3)*99,-41-72*sin(j*pi/6),0))
        for j in (0,6):
            p.disc('Wire',point(j)[0],-41,0,1.5,41,DARK)
            p.disc('Hook',point(j)[0],-5,0,9,5,STEEL)
        for j in range(7):
            if j:p.bar('Garland',point(j-1),point(j),3.2,EDGE,round=True)
            d=37+((i+j)*37)%80
            at=point(j)-V((0,d,0))
            p.bar('String',point(j),at,1.5,EDGE,round=True)
            size=22+10*(j%3)
            col=[GOLD,TEAL,RED,HONEY,BLUE,CREAM][(i+j)%6]
            if (j+i)%3:
                p.draw('Coin',at,(4,size*.96,size*.96),col,yaw(pi/2),2)
                for k in range(5):
                    r=roll(k*tau/5+.2*j)
                    for s in (-1,1):
                        axes=np.column_stack((-s*r[:,2],s*r[:,0],-r[:,1]))
                        p.draw('Star',at+r@(size*.13*s,size*.645,0),(4.25,size*.26,size*.71),col,axes,3)
            else:
                p.ball('Planet',at,size*.74,col)
                p.draw('Rings',at,(4,size*2.4,size*2.4),DYES[(2+i+j)%6],roll(pi*.59),2)


def desktop(m):
    for side in (-1,1):
        for column,x in enumerate((-900,0,900)):
            for end in (-1,1):
                # Separate stations either side of the sink, outside runway footprints.
                p=mount(m,'Desk kit '+str((side,column,end)),x,TABLE,side*1000+end*72,0 if side<0 else pi)
                j=column+(side>0)*3+(end>0)
                col=DYES[j%6]
                if j%3==0:
                    for k in range(3):
                        r=yaw((k-1)*.19)
                        p.draw('Notebook',(0,3+k*6,0),(61,5.3,38),CREAM,r)
                        for y in (.45,5.55):p.draw('Cover',(0,y+6*k,0),(63,.8,39),DYES[(k+j)%6],r)
                        p.draw('Binding',V((0,3+6*k,0))+r@(-30,0,0),(4,6,39),DARK,r)
                    p.draw('Bookplate',V((0,18.4,0))+r@(3,0,1),(29,.8,15),CREAM,r)
                    for v in (-2,2):p.draw('Ruled',V((0,18.95,0))+r@(3,0,v),(21,.4,.65),TEAL,r)
                elif j%3==1:
                    p.disc('Cup',-12,0,0,14,32,col)
                    p.disc('Rim',-12,30,0,15,3,CREAM)
                    p.disc('Inside',-12,33,0,12,.8,DARK)
                    for k in range(5):
                        a=tau*k/5
                        b=V((-12+cos(a)*7,29,sin(a)*7))
                        t=b+V((cos(a)*7,22+k*3,sin(a)*7))
                        p.bar('Marker',b,t,5.7,WHITE,round=True)
                        p.bar('Cap',t,t+(t-b)*.27,6.05,DYES[(j+k)%6],round=True)
                    p.draw('Rubber',(21,4,0),(25,8,14),'FF8870',yaw(.25))
                    p.draw('Sleeve',(21,4,0),(14,8.8,14.8),BLUE,yaw(.25))
                else:
                    p.draw('Slide box',(0,3,0),(66,6,28),MAPLE)
                    for k in range(4):
                        u=15*k-22.5
                        h=14+(k*11+j)%15
                        p.disc('Sample',u,6,0,6,h,DYES[(j+k)%6])
                        p.disc('Glass',u,h+6,0,6,6,'ADE7EE',fade=.53)
                        p.disc('Stopper',u,h+12,0,6.5,5,STEEL)
                        p.draw('Identification',(u,14,5.85),(8,7,.67),WHITE)
                    for s in (-1,1):p.draw('Lip',(0,8,13*s),(66,4,2),EDGE)


def kites(m):
    # Folded classroom flight experiments. Use open air between the lights,
    # leaving the crater, the fan columns and the moving planets clear.
    for i,(x,y,z) in enumerate([(-446,810,-686),(-291,855,-795),(-174,801,-902),
                                (491,796,260),(612,852,91),(823,794,-170)]):
        p=mount(m,'Kite '+str(i),x,y,z,.47 if x<0 else -2.67)
        size=(1,.68,.84)[i%3]
        r=roll(.39 if i%2 else -.42)@pitch(-.54)
        top=r@(0,54*size,0)
        p.bar('Thread',top,(top[0],CEILING-y,top[2]),1.7,DARK,round=True)
        p.disc('Clip',top[0],CEILING-y-3,top[2],6,3,STEEL)
        for s in (-1,1):
            for t,length in [(1,54),(-1,91)]:
                axes=np.column_stack((-s*t*r[:,2],s*r[:,0],-t*r[:,1]))
                p.draw('Sail',r@(s*31*size,t*length*.5*size,0),(2,62*size,length*size),
                       DYES[(i+(0 if t*s>0 else 2))%6],axes,3)
        p.bar('Bow',r@(-62*size,0,1),r@(62*size,0,1),3,CREAM,round=True)
        p.bar('Spine',top,r@(0,-91*size,0),3,EDGE,round=True)
        last=r@(0,-91*size,0)
        for j in range(1,11):
            pt=r@(17*sin(j*.69)*size,(-91-12*j)*size,-j*6*size)
            p.bar('Tail',last,pt,3.4,CREAM,round=True)
            if j%3==2:
                for s in (-1,1):
                    p.draw('Ribbon',pt+r@(s*9,0,0),(17,9,2.8),DYES[(i+j)%6],r@roll(s*.31))
            last=pt


def dress(m):
    room_sign(m)
    walls(m)
    for i,(x,z) in enumerate([(-1210,-361),(1170,384),(-1190,363),(1195,-403)]):
        mobile(m,x,z,i)
    stars(m)
    kites(m)
    desktop(m)
